-- Spaceship: a flying ship. up/down: throttle and brake, up+down together: cruise
-- control, left/right: turn, jump/sneak: climb/descend.

local TOP_SPEED, REVERSE_SPEED = 7, 3
local TOP_CLIMB = 4
local TOP_TURN = 0.9
local ACCELERATION = 4 -- nodes/s per second
local DRAG = 1.2
local CLIMB_RATE = 6
local TURN_RATE = 1.6
local BUOYANCY = 10
local BOARDING_HEIGHT = 5.5

-- Moves `value` towards `target` by at most `step`.
local function approach(value, target, step)
	if value < target then
		return math.min(value + step, target)
	end
	return math.max(value - step, target)
end

local function in_liquid(pos)
	local node = core.get_node({x = pos.x, y = pos.y - 1.5, z = pos.z})
	local def = core.registered_nodes[node.name]
	return def ~= nil and (def.liquidtype == "source" or def.liquidtype == "flowing")
end

local function is_creative(name)
	return creative and creative.is_enabled_for and creative.is_enabled_for(name)
end

local function leave(ship, player)
	ship.driver = nil
	ship.cruise = false
	bc_core.player_unboard(player)
end

local function register_spaceship(id, hex)
	local item = "bc_spaceship:spaceship" .. id

	local ship = {
		initial_properties = {
			physical = true,
			collide_with_objects = false,
			collisionbox = {-2, -1.5, -2.25, 2, 1.5, 3.5},
			visual = "mesh",
			mesh = "spaceship.obj",
			textures = bc_core.vehicle_textures(hex),
			backface_culling = false,
		},
		driver = nil,
		removed = false,
		cruise = false,
		forward = 0, -- signed speed along the heading
		turning = 0,
		passenger_seat = {y = -1.8, z = -8},
	}

	function ship.on_activate(self)
		self.object:set_armor_groups({immortal = 1})
	end

	function ship.on_rightclick(self, clicker)
		if not (clicker and clicker:is_player()) then
			return
		end
		local name = clicker:get_player_name()
		if self.driver == name then
			leave(self, clicker)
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
			bc_core.player_board(clicker, self.object, BOARDING_HEIGHT)
			clicker:set_look_horizontal(self.object:get_yaw())
		end
	end

	function ship.on_punch(self, puncher)
		if not (puncher and puncher:is_player()) or self.removed then
			return
		end
		local name = puncher:get_player_name()
		if self.driver == name then
			leave(self, puncher)
		end
		if self.driver then
			return
		end
		self.removed = true
		local inv = puncher:get_inventory()
		if not (is_creative(name) and inv:contains_item("main", item)) then
			local leftover = inv:add_item("main", item)
			if not leftover:is_empty() then
				core.add_item(self.object:get_pos(), leftover)
			end
		end
		core.after(0.1, function()
			self.object:remove()
		end)
	end

	-- Reads the keys of the driver: the wanted speed, climb and turning.
	local function wishes(self)
		local player = self.driver and core.get_player_by_name(self.driver)
		if not player then
			self.driver = nil
			self.cruise = false
			return 0, 0, 0, false
		end
		local ctrl = player:get_player_control()
		if ctrl.up and ctrl.down then
			if not self.cruise then
				core.chat_send_player(self.driver, "[spaceship] Cruise on")
			end
			self.cruise = true
		elseif ctrl.down and self.cruise then
			self.cruise = false
			core.chat_send_player(self.driver, "[spaceship] Cruise off")
		end
		local speed, throttle = 0, false
		if ctrl.down and not ctrl.up then
			speed, throttle = -REVERSE_SPEED, true
		elseif ctrl.up or self.cruise then
			speed, throttle = TOP_SPEED, true
		end
		local climb = (ctrl.jump and TOP_CLIMB) or (ctrl.sneak and -TOP_CLIMB) or 0
		local turn = (ctrl.left and TOP_TURN) or (ctrl.right and -TOP_TURN) or 0
		return speed, climb, turn, throttle
	end

	function ship.on_step(self, dtime)
		local obj = self.object
		local velocity = obj:get_velocity()
		local speed, climb, turn, throttle = wishes(self)

		local grip = throttle and ACCELERATION or DRAG
		self.forward = approach(self.forward, speed, grip * dtime)
		self.turning = approach(self.turning, turn, TURN_RATE * dtime)
		local rise = approach(velocity.y, climb, CLIMB_RATE * dtime)

		local yaw = obj:get_yaw()
		obj:set_velocity({
			x = -math.sin(yaw) * self.forward,
			y = rise,
			z = math.cos(yaw) * self.forward,
		})
		obj:set_acceleration({x = 0, y = in_liquid(obj:get_pos()) and BUOYANCY or 0, z = 0})
		obj:set_yaw(yaw + self.turning * dtime)
	end

	core.register_entity(item, ship)

	core.register_craftitem(item, {
		description = "spaceship " .. id,
		inventory_image = "spaceship_spaceship_inv.png^[colorize:#" .. hex .. ":70",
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
				if not is_creative(placer and placer:get_player_name() or "") then
					itemstack:take_item()
				end
			end
			return itemstack
		end,
	})
end

for _, entry in ipairs(source_list) do
	register_spaceship(entry[1], entry[3])
end
