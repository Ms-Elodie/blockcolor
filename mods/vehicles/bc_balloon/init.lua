-- Hot air balloon: steer with the look direction, jump to rise, sneak to sink.

local THRUST = 4.4 -- horizontal acceleration, nodes/s^2
local HORIZONTAL_DRAG = 0.22
local VERTICAL_DRAG = 0.11
local CLIMB = 3.3
local SINK = 6.6
local MAX_VERTICAL = 1.5
local TURN_RATE = 0.6 -- rad/s

local function toward_zero(value, amount)
	if math.abs(value) <= amount then
		return 0
	end
	return value - amount * (value > 0 and 1 or -1)
end

local function register_balloon(color, hex)
	local name = "bc_balloon:hotair" .. color

	local balloon = {
		initial_properties = {
			physical = true,
			collide_with_objects = true,
			collisionbox = {-0.99, -0.1, -0.99, 0.99, 0.5, 0.99},
			visual = "mesh",
			mesh = "hotair.b3d",
			textures = {"hotair_w.png^[colorize:#" .. hex .. ":70"},
		},
		-- The basket's second seat faces the driver.
		passenger_seat = {x = 4, y = 2.8, z = 0, yaw = -90},
	}

	function balloon:on_activate()
		self.object:set_armor_groups({immortal = 1})
	end

	function balloon:on_rightclick(clicker)
		if not clicker or not clicker:is_player() then
			return
		end
		local player_name = clicker:get_player_name()
		if self.driver == clicker then
			clicker:set_detach()
			bc_core.player_attached[player_name] = false
			bc_core.player_set_animation(clicker, "stand", 10)
			self.driver = nil
		elseif not self.driver then
			self.driver = clicker
			clicker:set_attach(self.object, "", {x = -4, y = 10.1, z = 0}, {x = 0, y = 90, z = 0})
			bc_core.player_attached[player_name] = true
			core.after(0.2, function()
				bc_core.player_set_animation(clicker, "sit", 10)
			end)
			self.object:set_yaw(clicker:get_look_horizontal())
		end
	end

	function balloon:on_punch(puncher)
		if self.driver then
			return
		end
		self.object:remove()
		if puncher and puncher:is_player() and not core.settings:get_bool("creative_mode") then
			puncher:get_inventory():add_item("main", name)
		end
	end

	function balloon:on_step(dtime)
		local velocity = self.object:get_velocity()
		if self.driver then
			local control = self.driver:get_player_control()
			local yaw = self.object:get_yaw()
			local push = (control.up and 1 or 0) - (control.down and 1 or 0)
			velocity.x = velocity.x + math.cos(yaw) * THRUST * push * dtime
			velocity.z = velocity.z + math.sin(yaw) * THRUST * push * dtime
			local turn = (control.left and 1 or 0) - (control.right and 1 or 0)
			self.object:set_yaw(yaw + turn * TURN_RATE * dtime)
			if control.jump and velocity.y < MAX_VERTICAL then
				velocity.y = velocity.y + CLIMB * dtime
			end
			if control.sneak and velocity.y > -MAX_VERTICAL then
				velocity.y = velocity.y - SINK * dtime
			end
		end
		velocity.x = toward_zero(velocity.x, HORIZONTAL_DRAG * dtime)
		velocity.z = toward_zero(velocity.z, HORIZONTAL_DRAG * dtime)
		velocity.y = toward_zero(velocity.y, VERTICAL_DRAG * dtime)
		self.object:set_velocity(velocity)
	end

	core.register_entity(name, balloon)

	core.register_craftitem(name, {
		description = color .. " Hot Air Balloon",
		inventory_image = "hotair_inv.png^[colorize:#" .. hex .. ":70",
		wield_image = "blank.png",
		on_place = function(itemstack, _, pointed_thing)
			if pointed_thing.type ~= "node"
					or core.get_node(pointed_thing.above).name ~= "air" then
				return
			end
			core.add_entity(vector.offset(pointed_thing.under, 0, 1, 0), name)
			if not core.settings:get_bool("creative_mode") then
				itemstack:take_item()
			end
			return itemstack
		end,
	})
end

for _, entry in ipairs(source_list) do
	register_balloon(entry[1], entry[3])
end
