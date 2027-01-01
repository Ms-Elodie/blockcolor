-- Arcade cars and scooters: torque, drag, rolling resistance and lateral tyre
-- friction are summed into an acceleration every step.

local GRIP = 6 -- maximum traction and lateral acceleration, in nodes/s^2
local TOP_SPEED = 16 -- speed where the motor stops pushing, in nodes/s
local SCOOTER_TOP = 9
local DRAG = 0.03
local ROLLING = 0.3
local GRAVITY = 9.81
local LATERAL_GAIN = 32 -- lateral friction per unit of sideways speed
local FULL_TORQUE_SPEED = 4 -- torque fades above this speed, steering below
-- Turn rates, in radians/s (and radians/s per step for the acceleration)
local TURN_START = 0.36
local TURN_ACCEL = 0.12
local TURN_MAX = 2.4
local TURN_DECAY = 0.24

-- The vehicles of the village services, also parked in front of their buildings.
driftcar = {services = {}}
local SERVICES = {
	{"police", "Police car", "f5f5f5", "1e4fd8", "e53935"},
	{"ambulance", "Ambulance", "f5f5f5", "1e88e5", "e53935"},
	{"firetruck", "Fire truck", "d32f2f", "fdd835", "1e88e5"},
	{"taxi", "Taxi", "ffc400", "202020", "43a047"},
	{"post", "Post van", "ffcc00", "1e4fa0", "ff8c00"},
}
-- The other services only have a horn.
local SIRENS = {police = true, ambulance = true, firetruck = true}

local BACK_SEAT = {y = 1.2, z = -9}
-- On top of the cargo box or the ladder.
local SERVICE_SEATS = {
	ambulance = {y = 8, z = -10.5},
	post = {y = 8, z = -10.5},
	firetruck = {y = 6.2, z = -10},
}

local TAU = math.pi * 2

local function sign(n)
	return n > 0 and 1 or n < 0 and -1 or 0
end

local function clamp(n, limit)
	return math.max(-limit, math.min(limit, n))
end

-- Unit vector a car with this yaw drives along.
local function forward(yaw)
	return -math.sin(yaw), math.cos(yaw)
end

local function tyre_smoke(pos, yaw, driver)
	for _, angle in ipairs({0.25, 0.75}) do
		local dx, dz = forward(yaw + math.pi * angle)
		for _, side in ipairs({1, -1}) do
			core.add_particle({
				pos = {x = pos.x + dx * side, y = pos.y - 0.5, z = pos.z + dz * side},
				velocity = {x = 0, y = 0, z = 0},
				acceleration = {x = 0, y = 0, z = 0},
				expirationtime = 0.25,
				size = 2.8,
				texture = "driftcar_smoke.png",
				playername = driver,
			})
		end
	end
end

local function stop_siren(self)
	if self.siren then
		core.sound_stop(self.siren)
		self.siren = nil
	end
end

-- The jump key sounds the horn, or switches the siren on and off.
local function honk(self, has_siren)
	local player = self.driver and core.get_player_by_name(self.driver)
	if not player then
		stop_siren(self)
		self.jump_held = false
		return
	end
	local jump = player:get_player_control().jump
	if jump and not self.jump_held then
		if not has_siren then
			core.sound_play("driftcar_horn",
				{object = self.object, gain = 0.7, max_hear_distance = 32})
		elseif self.siren then
			stop_siren(self)
		else
			self.siren = core.sound_play("driftcar_siren",
				{object = self.object, gain = 0.5, max_hear_distance = 48, loop = true})
		end
	end
	self.jump_held = jump
end

local function halt(obj)
	obj:set_velocity({x = 0, y = 0, z = 0})
	obj:set_acceleration({x = 0, y = 0, z = 0})
end

-- The driver's controls, or nil (clearing the driver) if they left the game.
local function driver_controls(self)
	local player = self.driver and core.get_player_by_name(self.driver)
	if not player then
		if self.driver then
			self.driver = nil
			core.log("warning", "[driftcar] The driver left the game while driving")
		end
		return nil
	end
	return player:get_player_control()
end

-- options: siren, seat (where the passenger rides, in tenths of a node) and
-- scooter (ridden standing up).
local function register_vehicle(id, description, mesh, textures, icon, options)
	local width = options.scooter and 0.3 or 0.53
	local top = options.scooter and SCOOTER_TOP or TOP_SPEED

	local car = {
		initial_properties = {
			physical = true,
			collide_with_objects = false,
			collisionbox = {-width, -0.75, -width, width, 0.75, width},
			visual = "mesh",
			mesh = mesh,
			textures = textures,
			backface_culling = false,
			stepheight = 0.6,
		},
		driver = nil,
		removed = false,
		turn = 0,
		passenger_seat = options.seat,
	}

	function car.on_activate(self)
		self.object:set_armor_groups({immortal = 1})
	end

	car.on_deactivate = stop_siren

	function car.on_rightclick(self, clicker)
		if not (clicker and clicker:is_player()) then
			return
		end
		local name = clicker:get_player_name()

		if self.driver == name then
			self.driver = nil
			bc_core.player_unboard(clicker)
			local pos = clicker:get_pos()
			core.after(0.1, function()
				clicker:set_pos(pos)
			end)
		elseif not self.driver then
			-- leave any other vehicle first
			local parent = clicker:get_attach()
			local entity = parent and parent:get_luaentity()
			if entity then
				entity.driver = nil
				clicker:set_detach()
			end
			self.driver = name
			if options.scooter then
				bc_core.player_board(clicker, self.object, 4.7, "stand")
			else
				bc_core.player_board(clicker, self.object, 6)
			end
			clicker:set_look_horizontal(self.object:get_yaw())
		end
	end

	function car.on_punch(self, puncher)
		if not (puncher and puncher:is_player()) or self.removed then
			return
		end
		if self.driver == puncher:get_player_name() then
			self.driver = nil
			bc_core.player_unboard(puncher)
		end
		if not self.driver then
			stop_siren(self)
			self.removed = true
			core.after(0.1, function()
				self.object:remove()
			end)
		end
	end

	function car.on_step(self, dtime)
		local obj = self.object
		honk(self, options.siren)

		local vel = obj:get_velocity()
		local speed = math.sqrt(vel.x ^ 2 + vel.z ^ 2)
		if not self.driver and speed < 0.01 and vel.y == 0 then
			halt(obj)
			return
		end

		local pos = obj:get_pos()
		local yaw = obj:get_yaw()
		local fx, fz = forward(yaw)
		-- unit vector pointing out of the car's left-hand side
		local lx, lz = -math.cos(yaw), -math.sin(yaw)
		local along = vel.x * fx + vel.z * fz
		local side = vel.x * lx + vel.z * lz

		local below = core.registered_nodes[
			core.get_node({x = pos.x, y = pos.y - 1.4, z = pos.z}).name]
		local grounded = below and below.walkable

		local controls = grounded and driver_controls(self)

		-- throttle, weaker as the speed nears the top speed
		local thrust = 0
		if controls and (controls.up or controls.down) then
			local fade = 1
			if math.abs(along) > FULL_TORQUE_SPEED then
				fade = (top - math.abs(along)) / (top - FULL_TORQUE_SPEED)
			end
			thrust = (controls.up and GRIP or -GRIP) * fade
		end

		if thrust == 0 and speed < 0.01 and vel.y == 0 then
			halt(obj)
			return
		end

		-- steering builds up while held and decays otherwise
		local steer = controls and (controls.left and 1 or controls.right and -1) or 0
		if steer ~= 0 then
			self.turn = self.turn == 0 and steer * TURN_START or self.turn + steer * TURN_ACCEL
		elseif grounded then
			local before = sign(self.turn)
			self.turn = self.turn - TURN_DECAY * before
			if sign(self.turn) ~= before then
				self.turn = 0
			end
		end
		self.turn = clamp(self.turn, TURN_MAX)

		local resistance = 0
		if grounded then
			resistance = -ROLLING * sign(along)
		end
		local push = thrust + resistance

		-- tyres cancel sideways motion up to the grip limit
		local grip = 0
		if grounded then
			grip = clamp(side * LATERAL_GAIN, GRIP)
			if self.driver and not options.scooter
					and math.random() < -0.05 + math.abs(side) / 30 then
				tyre_smoke(pos, yaw, self.driver)
			end
		end

		obj:set_acceleration({
			x = fx * push - lx * grip - vel.x * DRAG,
			y = -vel.y * DRAG - GRAVITY,
			z = fz * push - lz * grip - vel.z * DRAG,
		})

		-- little steering at walking pace
		local steering = math.min(speed / FULL_TORQUE_SPEED, 1)
		obj:set_yaw((yaw + self.turn * math.min(dtime, 0.2) * steering) % TAU)
	end

	core.register_entity("bc_driftcar:" .. id, car)

	core.register_craftitem("bc_driftcar:" .. id, {
		description = description,
		inventory_image = icon,
		wield_image = "blank.png",
		wield_scale = {x = 2, y = 2, z = 2},

		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then
				return itemstack
			end
			local under = pointed_thing.under
			local node = core.get_node(under)
			local def = core.registered_nodes[node.name]

			-- right-click behaviour of the node wins unless sneaking
			if def and def.on_rightclick
					and not (placer and placer:is_player() and placer:get_player_control().sneak) then
				return def.on_rightclick(under, node, placer, itemstack, pointed_thing)
					or itemstack
			end

			local entity = core.add_entity({x = under.x, y = under.y + 1.25, z = under.z},
				"bc_driftcar:" .. id)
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
	local hex = color[3]
	register_vehicle("driftcar" .. color[1], "Drift Car" .. color[1], "driftcar.obj",
		bc_core.vehicle_textures(hex), "cars.png^[colorize:#" .. hex .. ":70",
		{seat = BACK_SEAT})
	register_vehicle("scooter" .. color[1], "Scooter " .. color[1], "driftcar_scooter.obj",
		bc_core.vehicle_textures(hex, "ffffff"),
		"driftcar_scooter.png^(driftcar_scooter_paint.png^[multiply:#" .. hex .. ")",
		{scooter = true, seat = {y = -4.8, z = -4.5, pose = "stand"}})
end

-- A free car or scooter takes the colour of the brush.
function driftcar.repaint(object, color)
	local entity = object:get_luaentity()
	local kind = entity and entity.name
		and (entity.name:match("^bc_driftcar:(driftcar)%a+$")
			or entity.name:match("^bc_driftcar:(scooter)%a+$"))
	if not kind or entity.driver or entity.removed then
		return false
	end
	local name = "bc_driftcar:" .. kind .. color
	if name == entity.name then
		return true
	end
	local car = core.add_entity(object:get_pos(), name)
	if not car then
		return false
	end
	car:set_yaw(object:get_yaw())
	entity.removed = true
	object:remove()
	return true
end

for _, service in ipairs(SERVICES) do
	local id = service[1]
	local def = {
		mesh = "driftcar_" .. id .. ".obj",
		textures = bc_core.vehicle_textures(service[3], service[4], service[5]),
	}
	driftcar.services[id] = def
	register_vehicle(id, service[2], def.mesh, def.textures, "driftcar_" .. id .. ".png",
		{siren = SIRENS[id], seat = SERVICE_SEATS[id] or BACK_SEAT})
end
