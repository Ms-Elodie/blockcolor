-- Blockcolor carts: colored rails and rideable carts.
--
-- A cart follows the rails cell by cell. Inside a cell it is described by the
-- cell it occupies, its heading (a horizontal unit vector) and `t`, the signed
-- distance from the cell center along the heading (-0.5 .. 0.5). When it passes
-- a cell center it picks where to go next; at the cell edge it enters the next
-- cell, which may be one node higher or lower.

carts = {}

-- Maximal speed of the cart in m/s.
carts.speed_max = 7
-- Speed that punching the cart from the inside can reach.
carts.punch_speed_max = 5

local SLOPE_ACCEL = 4 -- m/s^2 gained or lost on a slope
local BRAKE_DECEL = 10 -- m/s^2 while holding the back key
local PUSH_SPEED = 3 -- m/s added by a punch
local MIN_SPEED = 0.1

local HORIZONTAL = {
	{x = 1, y = 0, z = 0},
	{x = -1, y = 0, z = 0},
	{x = 0, y = 0, z = 1},
	{x = 0, y = 0, z = -1},
}
local UP = {x = 0, y = 1, z = 0}
local DOWN = {x = 0, y = -1, z = 0}

local RAIL_GROUP = core.raillike_group("rail")

--
-- Rails
--

function carts.is_rail(pos)
	return core.get_item_group(core.get_node(pos).name, "rail") > 0
end

local function rail_acceleration(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	return def and def._cart_acceleration or 0
end

function carts.register_rail(name, def, acceleration)
	local rail = {
		drawtype = "raillike",
		paramtype = "light",
		sunlight_propagates = true,
		is_ground_content = false,
		walkable = false,
		selection_box = {
			type = "fixed",
			fixed = {-1/2, -1/2, -1/2, 1/2, -1/2 + 1/16, 1/2},
		},
		sounds = bc_core.sound_metal(),
		groups = {dig_immediate = 2, attached_node = 1, rail = 1,
			connect_to_raillike = RAIL_GROUP},
		_cart_acceleration = acceleration or 0,
	}
	for key, value in pairs(def) do
		rail[key] = value
	end
	core.register_node(name, rail)
end

--
-- Path finding
--

local function same_dir(a, b)
	return a.x == b.x and a.z == b.z
end

local function negate(dir)
	return {x = -dir.x, y = 0, z = -dir.z}
end

-- The horizontal direction in which this rail climbs, if it is a slope.
local function slope_direction(cell)
	for _, dir in ipairs(HORIZONTAL) do
		if carts.is_rail(vector.add(vector.add(cell, dir), UP)) then
			return dir
		end
	end
end

-- Returns a list of {dir = horizontal direction, delta = vector to the next cell}.
local function exits(cell)
	local slope = slope_direction(cell)
	local result = {}
	for _, dir in ipairs(HORIZONTAL) do
		local ahead = vector.add(cell, dir)
		if slope and same_dir(dir, slope) then
			result[#result + 1] = {dir = dir, delta = vector.add(dir, UP)}
		elseif not slope or same_dir(dir, negate(slope)) then
			if carts.is_rail(ahead) then
				result[#result + 1] = {dir = dir, delta = dir}
			elseif carts.is_rail(vector.add(ahead, DOWN)) then
				result[#result + 1] = {dir = dir, delta = vector.add(dir, DOWN)}
			end
		end
	end
	return result
end

-- Chooses how to continue from the center of `cell` while heading `heading`.
-- Returns an exit entry, or nil when the cart has to turn around.
local function choose_exit(cell, heading, control)
	local options = {}
	local straight
	for _, option in ipairs(exits(cell)) do
		if not same_dir(option.dir, negate(heading)) then
			options[#options + 1] = option
			if same_dir(option.dir, heading) then
				straight = option
			end
		end
	end

	if control then
		local wanted
		if control.left then
			wanted = {x = -heading.z, z = heading.x}
		elseif control.right then
			wanted = {x = heading.z, z = -heading.x}
		end
		if wanted then
			for _, option in ipairs(options) do
				if same_dir(option.dir, wanted) then
					return option
				end
			end
		end
	end
	return straight or options[1]
end

--
-- Cart entity
--

local function set_driver(self, player)
	local name = player:get_player_name()
	self.driver = name
	bc_core.player_attached[name] = true
	player:set_attach(self.object, "", {x = 0, y = -3, z = 0}, {x = 0, y = 0, z = 0})
	player:set_eye_offset({x = 0, y = -4, z = 0}, {x = 0, y = -4, z = 0})
	bc_core.player_set_animation(player, "sit", 30)
end

local function release_driver(self)
	local player = self.driver and core.get_player_by_name(self.driver)
	if player then
		bc_core.player_attached[self.driver] = false
		player:set_detach()
		player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
		bc_core.player_set_animation(player, "stand", 30)
		player:set_pos(vector.offset(self.object:get_pos(), 0, 0.5, 0))
	end
	self.driver = nil
end

local function update_visuals(self)
	local heading = self.heading
	local yaw = 0
	if heading.x < 0 then
		yaw = 0.5
	elseif heading.x > 0 then
		yaw = 1.5
	elseif heading.z < 0 then
		yaw = 1
	end
	self.object:set_yaw(yaw * math.pi)

	local frame = 0
	if self.climb > 0 then
		frame = 2
	elseif self.climb < 0 then
		frame = 1
	end
	self.object:set_animation({x = frame, y = frame}, 1, 0)
end

-- Position of the cart derived from its path state.
local function path_position(self)
	local pos = vector.add(self.cell, vector.multiply(self.heading, self.t))
	-- On a slope the rail surface runs from the bottom edge to the top edge of
	-- the node, so the cart rides half a node higher than on a flat rail.
	if self.climb ~= 0 then
		pos.y = self.cell.y + 0.5 + self.climb * self.t
	else
		pos.y = self.cell.y
	end
	return pos
end

-- Whether the current cell is a slope and which way the heading goes on it
-- (1 climbing, -1 descending, 0 flat).
local function climb_of(cell, heading)
	local slope = slope_direction(cell)
	if not slope then
		return 0
	end
	return same_dir(slope, heading) and 1 or -1
end

-- Picks where to go from the cell center; returns false when stuck.
local function decide(self, control)
	local option = choose_exit(self.cell, self.heading, control)
	if not option then
		-- Dead end: turn around if the way back exists.
		local back = negate(self.heading)
		for _, candidate in ipairs(exits(self.cell)) do
			if same_dir(candidate.dir, back) then
				option = candidate
			end
		end
	end
	if not option then
		return false
	end
	self.heading = option.dir
	self.next_delta = option.delta
	self.climb = climb_of(self.cell, self.heading)
	return true
end

local function advance(self, distance, control)
	for _ = 1, 32 do
		if distance <= 0 then
			return
		end

		if self.t < 0 or (self.t == 0 and not self.next_delta) then
			local need = -self.t
			if distance < need then
				self.t = self.t + distance
				return
			end
			distance = distance - need
			self.t = 0
			if not decide(self, control) then
				self.speed = 0
				return
			end
		end

		local need = 0.5 - self.t
		if distance < need then
			self.t = self.t + distance
			return
		end
		distance = distance - need

		local target = vector.add(self.cell, self.next_delta)
		self.next_delta = nil
		self.t = -0.5
		if carts.is_rail(target) then
			self.cell = target
		else
			-- The rail ended: bounce back.
			self.heading = negate(self.heading)
			self.speed = self.speed * 0.5
		end
		self.climb = climb_of(self.cell, self.heading)
	end
end

local function give_back(player, stack)
	local leftover = player:get_inventory():add_item("main", stack)
	if not leftover:is_empty() then
		core.add_item(player:get_pos(), leftover)
	end
end

local function register_cart(color, desc, html)
	local item_name = "bc_carts:cart" .. color
	local tint = "^[colorize:#" .. html .. ":70"

	local cart = {
		initial_properties = {
			physical = false,
			collisionbox = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5},
			visual = "mesh",
			mesh = "carts_cart.obj",
			visual_size = {x = 1, y = 1},
			textures = bc_core.vehicle_textures(html),
		},
		driver = nil,
		speed = 0,
		heading = {x = 0, y = 0, z = 1},
		climb = 0,
		t = 0,
		sound_timer = 0,
	}

	function cart:on_activate(staticdata)
		local saved = staticdata ~= "" and core.deserialize(staticdata) or nil
		self.cell = vector.round(self.object:get_pos())
		if saved then
			self.heading = saved.heading or self.heading
		end
		self.climb = climb_of(self.cell, self.heading)
		self.object:set_armor_groups({immortal = 1})
	end

	function cart:get_staticdata()
		return core.serialize({heading = self.heading})
	end

	function cart:on_deactivate()
		release_driver(self)
	end

	function cart:on_detach_child(child)
		if child and child:is_player() and child:get_player_name() == self.driver then
			self.driver = nil
			bc_core.player_attached[child:get_player_name()] = false
		end
	end

	function cart:on_rightclick(clicker)
		if not clicker or not clicker:is_player() then
			return
		end
		if self.driver == clicker:get_player_name() then
			release_driver(self)
		elseif not self.driver then
			set_driver(self, clicker)
		end
	end

	function cart:on_punch(puncher, _, _, dir)
		if not puncher or not puncher:is_player() then
			return
		end
		if puncher:get_player_control().sneak then
			release_driver(self)
			self.object:remove()
			if not core.is_creative_enabled(puncher:get_player_name()) then
				give_back(puncher, item_name)
			end
			return
		end

		-- Choose the way along the rail that best matches the punch.
		local best, best_dot = nil, 0
		for _, option in ipairs(exits(self.cell)) do
			local dot = option.dir.x * dir.x + option.dir.z * dir.z
			if dot > best_dot then
				best, best_dot = option, dot
			end
		end
		if not best then
			return
		end
		local limit = carts.speed_max
		if self.driver == puncher:get_player_name() then
			limit = carts.punch_speed_max
		end
		if same_dir(best.dir, self.heading) then
			self.speed = math.min(limit, self.speed + PUSH_SPEED)
		elseif same_dir(best.dir, negate(self.heading)) then
			-- Same physical spot, opposite heading.
			self.heading = best.dir
			self.t = -self.t
			self.next_delta = nil
			self.climb = climb_of(self.cell, self.heading)
			self.speed = math.min(limit, PUSH_SPEED)
		elseif self.t == 0 then
			self.heading = best.dir
			self.next_delta = best.delta
			self.climb = climb_of(self.cell, self.heading)
			self.speed = math.min(limit, PUSH_SPEED)
		end
	end

	function cart:on_step(dtime)
		local driver = self.driver and core.get_player_by_name(self.driver)
		local control = driver and driver:get_player_control() or nil

		if not carts.is_rail(self.cell) then
			self.speed = 0
			self.object:set_velocity({x = 0, y = 0, z = 0})
			return
		end

		if self.speed > 0 then
			local accel = 0
			if self.speed > MIN_SPEED then
				accel = rail_acceleration(self.cell)
			end
			accel = accel - self.climb * SLOPE_ACCEL
			if control and control.down then
				accel = accel - BRAKE_DECEL
			end
			self.speed = math.max(0, math.min(carts.speed_max, self.speed + accel * dtime))
			if self.speed < MIN_SPEED and (accel <= 0) then
				self.speed = 0
			end
		end

		advance(self, self.speed * dtime, control)

		local velocity = vector.multiply(self.heading, self.speed)
		velocity.y = self.climb * self.speed
		self.object:set_pos(path_position(self))
		self.object:set_velocity(self.speed > 0 and velocity or {x = 0, y = 0, z = 0})
		update_visuals(self)

		self.sound_timer = self.sound_timer - dtime
		if self.speed > 1 and self.sound_timer <= 0 then
			self.sound_timer = 0.6
			core.sound_play("carts_cart_moving", {
				pos = self.object:get_pos(),
				gain = math.min(self.speed / carts.speed_max, 1) * 0.5,
				max_hear_distance = 16,
			}, true)
		end
	end

	core.register_entity(item_name, cart)

	core.register_craftitem(item_name, {
		description = desc .. " cart (Sneak+Click to pick up)",
		inventory_image = "cart.png" .. tint,
		wield_image = "blank.png",
		wield_scale = {x = 1, y = 1, z = 0.5},
		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then
				return itemstack
			end
			local under = pointed_thing.under
			local node = core.get_node(under)
			local under_def = core.registered_nodes[node.name]
			if under_def and under_def.on_rightclick
					and not (placer and placer:get_player_control().sneak) then
				return under_def.on_rightclick(under, node, placer, itemstack,
					pointed_thing) or itemstack
			end

			local pos
			if carts.is_rail(under) then
				pos = under
			elseif carts.is_rail(pointed_thing.above) then
				pos = pointed_thing.above
			else
				return itemstack
			end
			core.add_entity(pos, item_name)
			if not core.is_creative_enabled(placer and placer:get_player_name() or "") then
				itemstack:take_item()
			end
			return itemstack
		end,
	})
end

for _, entry in ipairs(source_list) do
	local color, desc, html = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. html .. ":70"

	carts.register_rail("bc_carts:rail" .. color, {
		description = desc .. " rail",
		inventory_image = "carts_rail_straight_pwr.png" .. tint,
		wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
		wield_scale = {x = 1, y = 1, z = 0.5},
		tiles = {
			"carts_rail_straight_pwr.png" .. tint,
			"carts_rail_curved_pwr.png" .. tint,
			"carts_rail_t_junction_pwr.png" .. tint,
			"carts_rail_crossing_pwr.png" .. tint,
		},
	}, 5)

	register_cart(color, desc, html)
end

core.register_alias("bc_carts:rail", "bc_carts:railwhite")
