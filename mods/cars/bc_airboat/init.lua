-- Airboat: a hovering boat steered with the movement keys.
-- up/down: throttle, up+down together: cruise control, left/right: turn,
-- jump/sneak: climb/descend.

local MAX_SPEED = 6
local MAX_CLIMB = 4
local MAX_TURN = 0.015
local THROTTLE = 0.1
local CLIMB_STEP = 0.075
local TURN_STEP = 0.001
local SPEED_LOSS, CLIMB_LOSS, TURN_LOSS = 0.02, 0.03, 0.0003
local BUOYANCY = 10

local function sign(n)
	return n > 0 and 1 or n < 0 and -1 or 0
end

-- Moves n towards zero by amount, without crossing it.
local function shrink(n, amount)
	local reduced = n - amount * sign(n)
	return sign(reduced) == sign(n) and reduced or 0
end

local function limit(n, max)
	return math.max(-max, math.min(max, n))
end

local function in_liquid(pos)
	local def = core.registered_nodes[core.get_node({x = pos.x, y = pos.y - 1.5, z = pos.z}).name]
	return def and (def.liquidtype == "source" or def.liquidtype == "flowing")
end

local function register_airboat(id, description, hex)
	local item = "bc_airboat:airboat" .. id
	local boat = {
		initial_properties = {
			physical = true,
			collide_with_objects = false,
			collisionbox = {-0.85, -1.5, -0.85, 0.85, 1.5, 0.85},
			visual = "mesh",
			mesh = "airboat.obj",
			textures = bc_core.vehicle_textures(hex),
			backface_culling = false,
		},
		driver = nil,
		removed = false,
		speed = 0,
		climb = 0,
		turn = 0,
		cruise = false,
		passenger_seat = {y = -7.8, z = -7.5},
	}

	function boat.on_activate(self)
		self.object:set_armor_groups({immortal = 1})
	end

	function boat.on_rightclick(self, clicker)
		if not (clicker and clicker:is_player()) then
			return
		end
		local name = clicker:get_player_name()
		if self.driver == name then
			self.driver = nil
			self.cruise = false
			bc_core.player_unboard(clicker)
			local pos = clicker:get_pos()
			core.after(0.1, function()
				clicker:set_pos(pos)
			end)
		elseif not self.driver then
			local parent = clicker:get_attach()
			local entity = parent and parent:get_luaentity()
			if entity then
				entity.driver = nil
				clicker:set_detach()
			end
			self.driver = name
			bc_core.player_board(clicker, self.object, -0.5)
			clicker:set_look_horizontal(self.object:get_yaw())
		end
	end

	function boat.on_punch(self, puncher)
		if not (puncher and puncher:is_player()) or self.removed then
			return
		end
		local name = puncher:get_player_name()
		if self.driver == name then
			self.driver = nil
			bc_core.player_unboard(puncher)
		end
		if self.driver then
			return
		end
		self.removed = true
		-- creative players only get one if they have none
		local inv = puncher:get_inventory()
		local creative_mode = creative and creative.is_enabled_for
			and creative.is_enabled_for(name)
		if not creative_mode or not inv:contains_item("main", item) then
			local leftover = inv:add_item("main", item)
			if not leftover:is_empty() then
				core.add_item(self.object:get_pos(), leftover)
			end
		end
		core.after(0.1, function()
			self.object:remove()
		end)
	end

	local function apply_controls(self)
		local player = core.get_player_by_name(self.driver)
		if not player then
			self.driver = nil
			self.cruise = false
			return
		end
		local ctrl = player:get_player_control()
		if ctrl.up and ctrl.down then
			if not self.cruise then
				self.cruise = true
				core.chat_send_player(self.driver, "[airboat] Cruise on")
			end
		elseif ctrl.down then
			self.speed = self.speed - THROTTLE
			if self.cruise then
				self.cruise = false
				core.chat_send_player(self.driver, "[airboat] Cruise off")
			end
		elseif ctrl.up or self.cruise then
			self.speed = self.speed + THROTTLE
		end
		if ctrl.left then
			self.turn = self.turn + TURN_STEP
		elseif ctrl.right then
			self.turn = self.turn - TURN_STEP
		end
		if ctrl.jump then
			self.climb = self.climb + CLIMB_STEP
		elseif ctrl.sneak then
			self.climb = self.climb - CLIMB_STEP
		end
	end

	function boat.on_step(self, dtime)
		local obj = self.object
		local vel = obj:get_velocity()
		-- keep the direction of travel (forward or backward) from the last step
		self.speed = math.sqrt(vel.x ^ 2 + vel.z ^ 2) * sign(self.speed)
		self.climb = vel.y

		if self.driver then
			apply_controls(self)
		end

		if self.speed == 0 and self.turn == 0 and self.climb == 0 then
			return
		end

		self.speed = limit(shrink(self.speed, SPEED_LOSS), MAX_SPEED)
		self.turn = limit(shrink(self.turn, TURN_LOSS), MAX_TURN)
		self.climb = limit(shrink(self.climb, CLIMB_LOSS), MAX_CLIMB)

		local yaw = obj:get_yaw()
		obj:set_velocity({
			x = -math.sin(yaw) * self.speed,
			y = self.climb,
			z = math.cos(yaw) * self.speed,
		})
		obj:set_acceleration({x = 0, y = in_liquid(obj:get_pos()) and BUOYANCY or 0, z = 0})
		obj:set_yaw(yaw + (1 + dtime) * self.turn)
	end

	core.register_entity(item, boat)

	core.register_craftitem(item, {
		description = "Airboat" .. id,
		inventory_image = "airboat_airboat_inv.png^[colorize:#" .. hex .. ":70",
		wield_image = "blank.png",
		wield_scale = {x = 4, y = 4, z = 4},
		liquids_pointable = true,

		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then
				return itemstack
			end
			local under = pointed_thing.under
			local node = core.get_node(under)
			local def = core.registered_nodes[node.name]
			if def and def.on_rightclick
					and not (placer and placer:is_player() and placer:get_player_control().sneak) then
				return def.on_rightclick(under, node, placer, itemstack, pointed_thing)
					or itemstack
			end

			local entity = core.add_entity({x = under.x, y = under.y + 2, z = under.z}, item)
			if entity then
				if placer then
					entity:set_yaw(placer:get_look_horizontal())
				end
				local name = placer and placer:get_player_name() or ""
				if not (creative and creative.is_enabled_for and creative.is_enabled_for(name)) then
					itemstack:take_item()
				end
			end
			return itemstack
		end,
	})
end

for _, color in ipairs(source_list) do
	register_airboat(color[1], color[2], color[3])
end
