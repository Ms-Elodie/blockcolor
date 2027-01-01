-- A board that glides on water, one per palette colour. Right-click to stand
-- on it, forward/back to speed up or slow down, left/right to steer, and punch
-- it to take it back.

local MAX_SPEED = 5
local MAX_REVERSE = 2
local ACCELERATION = 3
local DRAG = 1
local TURN_RATE = 1.2
local GRAVITY = 9.8
local FLOAT_RATE = 4
local MAX_RISE = 2
local SEAT = {x = 0, y = 10, z = 0}

local function is_water(pos)
	return core.get_item_group(core.get_node(pos).name, "water") ~= 0
end

local function is_solid(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	return not def or def.walkable
end

local function sign(x)
	return x > 0 and 1 or x < 0 and -1 or 0
end

local function release(self)
	local driver = self.driver
	self.driver = nil
	if not driver then
		return
	end
	bc_core.player_attached[driver:get_player_name()] = false
	driver:set_detach()
	bc_core.player_set_animation(driver, "stand", 30)
	-- Leaving the board puts the player right back on top of it.
	local pos = driver:get_pos()
	if pos then
		core.after(0.1, function()
			if driver:get_pos() then
				driver:set_pos({x = pos.x, y = pos.y + 0.2, z = pos.z})
			end
		end)
	end
end

local function board(name)
	local definition = {
		initial_properties = {
			physical = true,
			-- Do not raise the top of the box: a lower one lets a submerged
			-- board sink through the world.
			collisionbox = {-0.5, -0.35, -0.5, 0.5, 0.3, 0.5},
			visual = "mesh",
			mesh = "surfboard.obj",
			backface_culling = false,
		},
		speed = 0,
	}

	function definition:on_activate(staticdata)
		self.object:set_armor_groups({immortal = 1})
		self.speed = tonumber(staticdata) or 0
	end

	function definition:get_staticdata()
		return tostring(self.speed)
	end

	function definition:on_rightclick(clicker)
		if not clicker or not clicker:is_player() then
			return
		end
		if self.driver == clicker then
			release(self)
		elseif not self.driver then
			local parent = clicker:get_attach()
			local other = parent and parent:get_luaentity()
			if other and other.driver == clicker then
				other.driver = nil
			end
			clicker:set_detach()
			self.driver = clicker
			clicker:set_attach(self.object, "", SEAT, {x = 0, y = 0, z = 0})
			bc_core.player_attached[clicker:get_player_name()] = true
			core.after(0.2, function()
				if self.driver == clicker then
					bc_core.player_set_animation(clicker, "stand", 0)
				end
			end)
			clicker:set_look_horizontal(self.object:get_yaw())
		end
	end

	function definition:on_punch(puncher)
		if not puncher or not puncher:is_player() or self.removed then
			return
		end
		if self.driver == puncher then
			release(self)
		end
		if self.driver then
			return
		end
		self.removed = true
		if not core.is_creative_enabled(puncher:get_player_name()) then
			local inv = puncher:get_inventory()
			local left = inv:add_item("main", "bc_surfboard:board" .. name)
			if not left:is_empty() then
				core.add_item(self.object:get_pos(), left)
			end
		end
		-- removed a moment later so that the player is detached first
		core.after(0.1, function()
			self.object:remove()
		end)
	end

	function definition:on_step(dtime)
		local object = self.object
		-- A driver who left the game or was detached by something else.
		if self.driver and (not self.driver:get_pos()
				or self.driver:get_attach() ~= object) then
			release(self)
		end

		local yaw = object:get_yaw()
		if self.driver then
			local control = self.driver:get_player_control()
			if control.up then
				self.speed = self.speed + ACCELERATION * dtime
			elseif control.down then
				self.speed = self.speed - ACCELERATION * dtime
			end
			local turn = (control.left and 1 or 0) - (control.right and 1 or 0)
			-- Steering is mirrored while going backwards, like a car.
			if turn ~= 0 then
				yaw = yaw + turn * TURN_RATE * dtime * (self.speed < 0 and -1 or 1)
				object:set_yaw(yaw)
			end
		end

		local drag = DRAG * dtime
		if math.abs(self.speed) <= drag then
			self.speed = 0
		else
			self.speed = self.speed - sign(self.speed) * drag
		end
		self.speed = math.max(-MAX_REVERSE, math.min(MAX_SPEED, self.speed))

		local pos = object:get_pos()
		local below = {x = pos.x, y = pos.y - 0.5, z = pos.z}
		local rise = object:get_velocity().y
		local acceleration = 0
		if is_water(below) then
			local above = {x = pos.x, y = pos.y + 0.5, z = pos.z}
			if is_water(above) then
				rise = MAX_RISE
			else
				-- ride on the surface of the water node below
				local surface = math.floor(pos.y - 0.5 + 0.5) + 0.5
				rise = math.max(-MAX_RISE, math.min(MAX_RISE,
					(surface - pos.y) * FLOAT_RATE))
			end
		elseif is_solid(below) then
			self.speed = 0
			rise = 0
		else
			acceleration = -GRAVITY
		end

		object:set_velocity({x = -math.sin(yaw) * self.speed, y = rise,
			z = math.cos(yaw) * self.speed})
		object:set_acceleration({x = 0, y = acceleration, z = 0})
	end

	return definition
end

for _, entry in ipairs(source_list) do
	local name, desc, colour = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. colour .. ":70"
	local definition = board(name)
	definition.initial_properties.textures = {"color_white.png" .. tint}
	core.register_entity("bc_surfboard:board" .. name, definition)

	core.register_craftitem("bc_surfboard:board" .. name, {
		description = desc .. " Surfboard",
		inventory_image = "surfboard.png" .. tint,
		wield_image = "blank.png" .. tint,
		wield_scale = {x = 2, y = 2, z = 1},
		liquids_pointable = true,
		groups = {flammable = 2},

		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then
				return itemstack
			end
			local under = pointed_thing.under
			local node = core.get_node(under)
			local def = core.registered_nodes[node.name]
			if def and def.on_rightclick
					and not (placer and placer:get_player_control().sneak) then
				return def.on_rightclick(under, node, placer, itemstack,
					pointed_thing) or itemstack
			end
			if not is_water(under) then
				return itemstack
			end
			local spawned = core.add_entity({x = under.x, y = under.y + 0.5,
				z = under.z}, "bc_surfboard:board" .. name)
			if spawned then
				spawned:set_yaw(placer:get_look_horizontal())
				if not core.is_creative_enabled(placer:get_player_name()) then
					itemstack:take_item()
				end
			end
			return itemstack
		end,
	})
end
