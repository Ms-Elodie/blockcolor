-- Hovercraft: glides one node above the ground, steered by the look direction.
-- Forward: thrust, jump: hop, sneak: sit down.

local SETTINGS = {
	max_speed = 10,
	acceleration = 0.25,
	deceleration = 0.05,
	jump_velocity = 4,
	fall_velocity = 1,
	bounce = 0.5,
}

local function look_yaw(player)
	return player:get_look_horizontal() + math.pi / 2
end

-- Moves current towards target by at most step.
local function approach(current, target, step)
	if target < current - step then
		return current - step
	elseif target > current + step then
		return current + step
	end
	return current
end

-- Brakes current towards zero by step.
local function brake(current, step)
	if current > step then
		return current - step
	elseif current < -step then
		return current + step
	end
	return 0
end

local function stop_engine(self, fade)
	if self.sound then
		core.sound_stop(self.sound)
		if fade then
			core.sound_play("hovercraft_thrust_fade", {object = self.object})
		end
		self.sound = nil
	end
end

local function register_hovercraft(name, color_name, hex)
	local s = SETTINGS
	local tint = "^[colorize:#" .. hex .. ":70"

	local craft = {
		physical = true,
		collisionbox = {-0.8, 0, -0.8, 0.8, 1.2, 0.8},
		visual = "mesh",
		mesh = "hovercraft.x",
		textures = {"hovercraft.png" .. tint},
		player = nil, -- the driver
		passenger_seat = {x = -7, y = 9.2, z = 0, yaw = 90},
		sound = nil,
		thrust = 0,
		velocity = {x = 0, y = 0, z = 0},
		last_pos = {x = 0, y = 0, z = 0},
		timer = 0,
	}

	function craft.on_activate(self)
		self.object:set_armor_groups({immortal = 1})
		self.object:set_animation({x = 0, y = 24}, 30)
	end

	function craft.on_punch(self, puncher)
		if self.player then
			return
		end
		stop_engine(self)
		self.object:remove()
		if puncher and puncher:is_player() then
			puncher:get_inventory():add_item("main", name)
		end
	end

	function craft.on_rightclick(self, clicker)
		if not (clicker and clicker:is_player()) then
			return
		end
		local pos = self.object:get_pos()
		local player_name = clicker:get_player_name()
		if self.player and clicker == self.player then
			stop_engine(self, true)
			self.thrust = 0
			self.player = nil
			self.object:set_animation({x = 0, y = 0}, 30)
			bc_core.player_attached[player_name] = false
			bc_core.player_set_animation(clicker, "stand")
			clicker:set_detach()
		elseif not self.player then
			self.player = clicker
			clicker:set_attach(self.object, "", {x = -2, y = 16.5, z = 0}, {x = 0, y = 90, z = 0})
			bc_core.player_attached[player_name] = true
			bc_core.player_set_animation(clicker, "sit")
			self.object:set_yaw(look_yaw(clicker))
			pos.y = pos.y + 0.5
			core.sound_play("hovercraft_jump", {object = self.object})
			self.object:set_animation({x = 0, y = 0})
		end
		self.last_pos = vector.new(pos)
		self.object:set_pos(pos)
	end

	-- Driver input: thrust towards the look direction, hop, sit.
	local function drive(self)
		local yaw = look_yaw(self.player)
		self.object:set_yaw(yaw)
		local ctrl = self.player:get_player_control()
		local v = self.velocity

		if ctrl.up then
			if self.thrust < s.max_speed then
				self.thrust = self.thrust + s.acceleration
			end
			v.x = approach(v.x, math.cos(yaw) * self.thrust, s.acceleration)
			v.z = approach(v.z, math.sin(yaw) * self.thrust, s.acceleration)
			if not self.sound then
				self.object:set_animation({x = 25, y = 75}, 30)
				self.sound = core.sound_play("hovercraft_thrust_loop",
					{object = self.object, loop = true})
			end
		elseif self.thrust > 0 then
			self.thrust = self.thrust - 0.1
			stop_engine(self, true)
		else
			self.object:set_animation({x = 0, y = 0})
			self.thrust = 0
		end

		if ctrl.jump and v.y == 0 then
			v.y = s.jump_velocity
			self.timer = 0
			core.sound_play("hovercraft_jump", {object = self.object})
		end
		if ctrl.sneak then
			bc_core.player_set_animation(self.player, "sit")
		end
	end

	-- Every half second: hover over solid ground, fall over air.
	local function hover(self, pos)
		if self.timer <= 0.5 then
			return
		end
		local below = core.get_node({x = pos.x, y = pos.y - 0.5, z = pos.z}).name
		if below == "air" or below == "ignore" then
			self.velocity.y = -s.fall_velocity
		else
			self.velocity.y = 0
			pos.y = math.floor(pos.y) + 0.5
			self.object:set_pos(pos)
		end
		self.timer = 0
	end

	-- An axis that did not move while fast means a wall: bounce back.
	local function bounce(self, pos)
		for _, axis in ipairs({"x", "z"}) do
			if self.last_pos[axis] == pos[axis] and math.abs(self.velocity[axis]) > 0.5 then
				self.velocity[axis] = -self.velocity[axis] * s.bounce
				self.thrust = 0
				core.sound_play("hovercraft_bounce", {object = self.object})
			end
		end
	end

	function craft.on_step(self, dtime)
		self.timer = self.timer + dtime
		if self.player then
			drive(self)
		end

		local pos = self.object:get_pos()
		hover(self, pos)
		bounce(self, pos)
		self.last_pos = vector.new(pos)

		if self.thrust < 1 then
			self.velocity.x = brake(self.velocity.x, s.deceleration)
			self.velocity.z = brake(self.velocity.z, s.deceleration)
		end
		self.object:set_velocity(self.velocity)
	end

	core.register_entity(name, craft)

	core.register_craftitem(name, {
		description = color_name .. " Hovercraft",
		wield_image = "blank.png",
		inventory_image = "hovercraft_inv.png" .. tint,
		liquids_pointable = true,
		on_place = function(itemstack, _, pointed_thing)
			if pointed_thing.type ~= "node" then
				return
			end
			local under = pointed_thing.under
			core.add_entity({x = under.x, y = under.y + 0.5, z = under.z}, name)
			itemstack:take_item()
			return itemstack
		end,
	})
end

for _, color in ipairs(source_list) do
	register_hovercraft("bc_hovercraft:hover_" .. color[1], color[1], color[3])
end
