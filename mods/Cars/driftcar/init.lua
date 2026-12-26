-- Parameters

local AVIEW = false -- Autorotate view to velocity direction
local GRIP = 6 -- Maximum linear and lateral acceleration, in nodes/s^2
local SZTORQ = 16 -- Car speed where motor torque drops to zero, in nodes/s
local DRAG = 0.03 -- Air drag
local ROLRES = 0.3 -- Rolling resistence
local GRAV = 9.81 -- Acceleration of gravity, in nodes/s^2
-- Turn parameters, in radians/s or radians/s^2
local TINIT = 0.36 -- Initial turn speed on first control input
local TACC = 0.12 -- Turn acceleration on control input
local TMAX = 2.4 -- Maximum turn speed
local TDEC = 0.24 -- Turn deceleration on no control input

-- The vehicles of the village services, also parked in front of their buildings.
driftcar = {services = {}}
local SERVICES = {
	{"police", "Police car", "f5f5f5", "1e4fd8", "e53935"},
	{"ambulance", "Ambulance", "f5f5f5", "1e88e5", "e53935"},
	{"firetruck", "Fire truck", "d32f2f", "fdd835", "1e88e5"},
	{"taxi", "Taxi", "ffc400", "202020", "43a047"},
	{"post", "Post van", "ffcc00", "1e4fa0", "ff8c00"},
}

local SCOOTER_TOP = 9 -- Speed where the scooter motor stops pushing, in nodes/s
-- The other services only have a horn.
local SIRENS = {police = true, ambulance = true, firetruck = true}

local BACK_SEAT = {y = 1.2, z = -9}
-- On top of the cargo box or the ladder.
local SERVICE_SEATS = {
	ambulance = {y = 8, z = -10.5},
	post = {y = 8, z = -10.5},
	firetruck = {y = 6.2, z = -10},
}

-- Functions

local function get_sign(n)
	if n == 0 then
		return 0
	else
		return n / math.abs(n)
	end
end


local function get_vecmag(vec)
	return math.sqrt(vec.x ^ 2 + vec.z ^ 2)
end

local function get_theta(vec) -- returns 0 to PI * 2
	if vec.z == 0 then
		return 0
	end
	if vec.z < 0 then
		return math.atan(-vec.x / vec.z) + math.pi
	end
	if vec.x > 0 then
		return math.atan(-vec.x / vec.z) + math.pi * 2
	end
	return math.atan(-vec.x / vec.z)
end

local function get_veccomp(vecmag, theta, y)
	local x = -math.sin(theta) * vecmag
	local z =  math.cos(theta) * vecmag
	return {x = x, y = y, z = z}
end


local function wrap_yaw(yaw) -- wrap to 0 to PI * 2
	local fmod = math.fmod(yaw, math.pi * 2)
	if fmod < 0 then
		return fmod + math.pi * 2
	end
	return fmod
end

local function angbet(theta1, theta2) -- theta1 relative to theta2, -PI to PI
	local ang = theta1 - theta2
	if ang < -math.pi then
		return ang + math.pi * 2
	end
	if ang > math.pi then
		return ang - math.pi * 2
	end
	return ang
end

local function add_smoke_particle(pos, player_name)
	minetest.add_particle({
		pos = pos,
		velocity = {x = 0, y = 0, z = 0},
		acceleration = {x = 0, y = 0, z = 0},
		expirationtime = 0.25,
		size = 2.8,
		collisiondetection = false,
		collision_removal = false,
		vertical = false,
		texture = "driftcar_smoke.png",
		playername = player_name,
	})
end

-- Entity

local function stop_siren(self)
	if self.siren then
		minetest.sound_stop(self.siren)
		self.siren = nil
	end
end

-- The jump key sounds the horn, or switches the siren on and off.
local function honk(self, siren)
	local player = self.driver and minetest.get_player_by_name(self.driver)
	if not player then
		stop_siren(self)
		self.jump_held = false
		return
	end
	local jump = player:get_player_control().jump
	if jump and not self.jump_held then
		if not siren then
			minetest.sound_play("driftcar_horn",
				{object = self.object, gain = 0.7, max_hear_distance = 32})
		elseif self.siren then
			stop_siren(self)
		else
			self.siren = minetest.sound_play("driftcar_siren",
				{object = self.object, gain = 0.5, max_hear_distance = 48, loop = true})
		end
	end
	self.jump_held = jump
end

-- options: siren, seat (where the passenger rides, in tenths of a node) and
-- scooter (ridden standing up).
local function register_car(id, description, mesh, textures, icon, options)

local width = options.scooter and 0.3 or 0.53
local top = options.scooter and SCOOTER_TOP or SZTORQ

local car = {
	initial_properties = {
		physical = true,
		collide_with_objects = false, -- Fixes a MT 0.4.16 engine bug
		collisionbox = {-width, -0.75, -width, width, 0.75, width},
		visual = "mesh",
		mesh = mesh,
		textures = textures,
		backface_culling = false,
		stepheight = 0.6,
	},

	-- Custom fields
	driver = nil,
	removed = false,
	rot = 0,
	passenger_seat = options.seat,
}

function car.on_rightclick(self, clicker)
	if not clicker or not clicker:is_player() then
		return
	end
	local name = clicker:get_player_name()
	if self.driver and name == self.driver then
		-- Detach
		self.driver = nil
		bc_core.player_unboard(clicker)
		local pos = clicker:get_pos()
		minetest.after(0.1, function()
			clicker:set_pos(pos)
		end)
	elseif not self.driver then
		-- Attach
		local attach = clicker:get_attach()
		if attach and attach:get_luaentity() then
			local luaentity = attach:get_luaentity()
			if luaentity.driver then
				luaentity.driver = nil
			end
			clicker:set_detach()
		end
		self.driver = name
		if options.scooter then
			-- standing on the deck
			bc_core.player_board(clicker, self.object, 4.7, "stand")
		else
			bc_core.player_board(clicker, self.object, 6)
		end
		clicker:set_look_horizontal(self.object:get_yaw())
	end
end

function car.on_activate(self, staticdata, dtime_s)
	self.object:set_armor_groups({immortal = 1})
end

function car.on_punch(self, puncher)
	if not puncher or not puncher:is_player() or self.removed then
		return
	end

	local name = puncher:get_player_name()
	if self.driver and name == self.driver then
		-- Detach
		self.driver = nil
		bc_core.player_unboard(puncher)
	end
	if not self.driver then
		stop_siren(self)
		self.removed = true
		minetest.after(0.1, function()
			self.object:remove()
		end)
	end
end

car.on_deactivate = stop_siren

function car.on_step(self, dtime)
	honk(self, options.siren)
	local vel = self.object:get_velocity()
	local velmag = get_vecmag(vel)
	-- Early return for near-stationary vehicle with no driver
	if not self.driver and velmag < 0.01 and vel.y == 0 then
		self.object:set_pos(self.object:get_pos())
		self.object:set_velocity({x = 0, y = 0, z = 0})
		self.object:setacceleration({x = 0, y = 0, z = 0})
		return
	end

	-- Angle of yaw relative to velocity, -PI to PI
	local yawrtvel = angbet(
		wrap_yaw(self.object:get_yaw()),
		get_theta(vel)
	)
	-- Velocity component linear to car
	local linvel = math.cos(yawrtvel) * velmag
	-- Touch ground bool
	local under_pos = self.object:get_pos()
	under_pos.y = under_pos.y - 1.4
	local node_under = minetest.get_node(under_pos)
	local nodedef_under = minetest.registered_nodes[node_under.name]
	local touch = nodedef_under.walkable

	-- Torque acceleration applied linear to car
	local taccmag = 0

	-- Controls
	if self.driver and touch then
		local driver_objref = minetest.get_player_by_name(self.driver)
		if driver_objref then
			local ctrl = driver_objref:get_player_control()
			if ctrl.up or ctrl.down then
				-- Torque multiplier applied above 4nps to replicate reduction of
				-- motor torque with rotation speed.
				local torm = 1
				local abslinvel = math.abs(linvel)
				if abslinvel > 4 then
					torm = (top - abslinvel) / (top - 4)
				end

				if ctrl.up then
					taccmag = GRIP * torm
				elseif ctrl.down then
					taccmag = -GRIP * torm
				end
			end
		else
			-- Player left server while driving
			-- In MT 5.0.0 use 'airboat:on_detach_child()' to do this
			self.driver = nil
			minetest.log("warning", "[driftcar] Driver left server while" ..
				" driving. This may cause some 'Pushing ObjectRef to" ..
				" removed/deactivated object' warnings.")
 		end
	end

	-- Early return for near-stationary vehicle with driver
	if taccmag == 0 and velmag < 0.01 and vel.y == 0 then
		self.object:set_pos(self.object:get_pos())
		self.object:set_velocity({x = 0, y = 0, z = 0})
		self.object:setacceleration({x = 0, y = 0, z = 0})
		return
	end

	-- Allows fast reduction of turn when no turn control
	local noturnctrl = true

	if self.driver and touch then
		local driver_objref = minetest.get_player_by_name(self.driver)
		if driver_objref then
			local ctrl = driver_objref:get_player_control()
			if ctrl.left then
				if self.rot == 0 then
					self.rot = TINIT
				else
					self.rot = self.rot + TACC
				end
				noturnctrl = false
			elseif ctrl.right then
				if self.rot == 0 then
					self.rot = -TINIT
				else
					self.rot = self.rot - TACC
				end
				noturnctrl = false
			end

			if AVIEW then
				driver_objref:set_look_horizontal(get_theta(vel))
			end
		else
			-- Player left server while driving
			-- In MT 5.0.0 use 'airboat:on_detach_child()' to do this
			self.driver = nil
 		end
	end

	-- If no turn control adjust turn towards zero
	local sr = get_sign(self.rot)
	if noturnctrl and touch then
		self.rot = self.rot - TDEC * sr
		if sr ~= get_sign(self.rot) then
			self.rot = 0
		end
	end
	-- Limit turn
	if math.abs(self.rot) > TMAX then
		self.rot = TMAX * get_sign(self.rot)
	end

	-- Acceleration caused by 4 Forces

	-- 1. Drag is proportional to velocity, assuming laminar flow
	local dragacc = vector.multiply(vel, -DRAG)

	-- 2. Rolling resistence is constant
	local rraccmag = 0
	if touch then
		if linvel > 0 then
			rraccmag = -ROLRES
		elseif linvel < 0 then
			rraccmag = ROLRES
		end
	end
	--local rracc = get_veccomp(rraccmag, self.object:get_yaw(), 0)

	-- 3. Wheel torque acceleration
	--local tacc = get_veccomp(taccmag, self.object:get_yaw(), 0)

	-- Combine taccmag and rraccmag since same direction
	local trracc = get_veccomp(taccmag + rraccmag, self.object:get_yaw(), 0)

	-- 4. Tire lateral friction
	-- Velocity component lateral to car
	local tlfacc = {x = 0, y = 0, z = 0}
	if touch then
		local latvel = math.sin(yawrtvel) * velmag
		local tlfaccmag = math.min(math.max(latvel * 32, -GRIP), GRIP)
		tlfacc = get_veccomp(tlfaccmag, self.object:get_yaw() + math.pi / 2, 0)

		-- Tire smoke
		if self.driver and not options.scooter
				and math.random() < -0.05 + math.abs(latvel) / 30 then
			local opos = self.object:get_pos()
			opos.y = opos.y - 0.5
			local yaw = self.object:get_yaw()
			local yaw1 = yaw + math.pi * 0.25
			local yaw2 = yaw + math.pi * 0.75

			local srcomp1x = -math.sin(yaw1)
			local srcomp1z = math.cos(yaw1)
			local srcomp2x = -math.sin(yaw2)
			local srcomp2z = math.cos(yaw2)

			add_smoke_particle({
				x = opos.x + srcomp1x,
				y = opos.y,
				z = opos.z + srcomp1z
				}, self.driver)
			add_smoke_particle({
				x = opos.x - srcomp1x,
				y = opos.y,
				z = opos.z - srcomp1z
				}, self.driver)
			add_smoke_particle({
				x = opos.x + srcomp2x,
				y = opos.y,
				z = opos.z + srcomp2z
				}, self.driver)
			add_smoke_particle({
				x = opos.x - srcomp2x,
				y = opos.y,
				z = opos.z - srcomp2z
				}, self.driver)
		end
	end

	local new_acc = {
		x = trracc.x + dragacc.x + tlfacc.x,
		y = trracc.y + dragacc.y + tlfacc.y - GRAV,
		z = trracc.z + dragacc.z + tlfacc.z,
	}
	-- Turn multiplier
	local turm = 1
	-- Reduce turn below 4nps
	if velmag < 4 then
		turm = velmag / 4
	end
	-- Limit dtime to avoid too much turn
	dtime = math.min(dtime, 0.2)

	self.object:set_pos(self.object:get_pos())
	self.object:set_velocity(self.object:get_velocity())
	self.object:setacceleration(new_acc)
	self.object:set_yaw(wrap_yaw(self.object:get_yaw() + self.rot * dtime * turm))
end

-- Register entity

minetest.register_entity("driftcar:" .. id, car)

-- Craftitem

minetest.register_craftitem("driftcar:" .. id, {
	description = description,
	inventory_image = icon,
	wield_image = "blank.png",
	wield_scale = {x = 2, y = 2, z = 2},

	on_place = function(itemstack, placer, pointed_thing)
		local under = pointed_thing.under
		local node = minetest.get_node(under)
		local udef = minetest.registered_nodes[node.name]

		-- Run any on_rightclick function of pointed node instead
		if udef and udef.on_rightclick and
				not (placer and placer:is_player() and
				placer:get_player_control().sneak) then
			return udef.on_rightclick(under, node, placer, itemstack,
				pointed_thing) or itemstack
		end

		if pointed_thing.type ~= "node" then
			return itemstack
		end

		pointed_thing.under.y = pointed_thing.under.y + 1.25
		local car = minetest.add_entity(pointed_thing.under,
			"driftcar:" .. id)
		if car then
			if placer then
				car:set_yaw(placer:get_look_horizontal())
			end
			local player_name = placer and placer:get_player_name() or ""
			if not (creative and creative.is_enabled_for and
					creative.is_enabled_for(player_name)) then
				itemstack:take_item()
			end
		end
		return itemstack
	end,
})

end

for _, entry in ipairs(source_list) do
	local name, colour = entry[1], entry[3]
	register_car("driftcar" .. name, "Drift Car" .. name, "driftcar.obj",
		bc_core.vehicle_textures(colour), "cars.png^[colorize:#" .. colour .. ":70",
		{seat = BACK_SEAT})
	register_car("scooter" .. name, "Scooter " .. name, "driftcar_scooter.obj",
		bc_core.vehicle_textures(colour, "ffffff"), "driftcar_scooter.png^(driftcar_scooter_paint.png"
			.. "^[multiply:#" .. colour .. ")",
		{scooter = true, seat = {y = -4.8, z = -4.5, pose = "stand"}})
end

-- A free car or scooter takes the colour of the brush.
function driftcar.repaint(object, color)
	local entity = object:get_luaentity()
	local kind = entity and entity.name
		and (entity.name:match("^driftcar:(driftcar)%a+$")
			or entity.name:match("^driftcar:(scooter)%a+$"))
	if not kind or entity.driver or entity.removed then return false end
	local name = "driftcar:" .. kind .. color
	if name == entity.name then return true end
	local car = minetest.add_entity(object:get_pos(), name)
	if not car then return false end
	car:set_yaw(object:get_yaw())
	entity.removed = true
	object:remove()
	return true
end

for _, entry in ipairs(SERVICES) do
	local id, description, paint, accent, signal = entry[1], entry[2], entry[3],
		entry[4], entry[5]
	local service = {
		mesh = "driftcar_" .. id .. ".obj",
		textures = bc_core.vehicle_textures(paint, accent, signal),
	}
	driftcar.services[id] = service
	register_car(id, description, service.mesh, service.textures,
		"driftcar_" .. id .. ".png", {siren = SIRENS[id],
			seat = SERVICE_SEATS[id] or BACK_SEAT})
end
