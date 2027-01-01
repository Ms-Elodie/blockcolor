local core = core

local FLOCK_SIZE = 4
local BIRDS_PER_PLAYER = 8
local KEEP_DISTANCE = 90
local COLORS = {"#ffffff", "#f4a6c6", "#8fb8f0", "#f6df7a"}

local birds = {}

local function is_daytime()
	local time = core.get_timeofday()
	return time > 0.22 and time < 0.78
end

local function solid(color)
	return "blank.png^[noalpha^[colorize:" .. color .. ":255"
end

local function orbit(flight, angle)
	return {
		x = flight.center.x + math.cos(angle) * flight.radius,
		y = flight.center.y + math.sin(angle * 3) * 1.5,
		z = flight.center.z + math.sin(angle) * flight.radius,
	}
end

core.register_entity("bc_mobs_animal:bird", {
	initial_properties = {
		physical = false,
		pointable = false,
		static_save = false,
		visual = "mesh",
		mesh = "mobs_animal_bird_up.obj",
		textures = {solid("#ffffff"), solid("#f29b38")},
		visual_size = {x = 1.2, y = 1.2},
		backface_culling = false,
	},

	on_activate = function(self, staticdata)
		local flight = core.deserialize(staticdata or "")
		if type(flight) ~= "table" or not flight.center then
			self.object:remove()
			return
		end
		self.flight = flight
		self.timer, self.flap, self.wings_up = 0, 0, true
		self.object:set_properties({textures = {solid(flight.color), solid("#f29b38")}})
		birds[self] = true
	end,

	on_deactivate = function(self)
		birds[self] = nil
	end,

	on_step = function(self, dtime)
		self.flap = self.flap + dtime
		if self.flap > 0.25 then
			self.flap = 0
			self.wings_up = not self.wings_up
			self.object:set_properties({mesh = self.wings_up
				and "mobs_animal_bird_up.obj" or "mobs_animal_bird_down.obj"})
		end
		self.timer = self.timer + dtime
		if self.timer < 0.2 then return end
		local flight, elapsed = self.flight, self.timer
		self.timer = 0
		flight.angle = flight.angle + flight.speed * elapsed / flight.radius
		local pos = self.object:get_pos()
		local target = orbit(flight, flight.angle + flight.speed * 0.5 / flight.radius)
		local velocity = vector.multiply(vector.subtract(target, pos), 2)
		self.object:set_velocity(velocity)
		self.object:set_yaw(core.dir_to_yaw(velocity))
	end,
})

local function spawn_flock(player)
	local origin = player:get_pos()
	local center = {
		x = origin.x + math.random(-25, 25),
		y = origin.y + math.random(14, 22),
		z = origin.z + math.random(-25, 25),
	}
	local color = COLORS[math.random(#COLORS)]
	local radius = math.random(10, 18)
	local angle = math.random() * math.pi * 2
	for index = 1, FLOCK_SIZE do
		local flight = {
			center = {x = center.x, y = center.y + (index % 3), z = center.z},
			radius = radius + (index % 2) * 2,
			angle = angle - index * 2 / radius,
			speed = 4,
			color = color,
		}
		local pos = orbit(flight, flight.angle)
		if core.get_node(vector.round(pos)).name == "air" then
			core.add_entity(pos, "bc_mobs_animal:bird", core.serialize(flight))
		end
	end
end

local function manage()
	local players = core.get_connected_players()
	local day = is_daytime()
	for bird in pairs(birds) do
		local pos = bird.object:get_pos()
		local near = false
		for _, player in ipairs(players) do
			if pos and vector.distance(pos, player:get_pos()) < KEEP_DISTANCE then
				near = true
				break
			end
		end
		if not day or not near then
			bird.object:remove()
			birds[bird] = nil
		end
	end
	if not day then return end
	for _, player in ipairs(players) do
		local count = 0
		for bird in pairs(birds) do
			local pos = bird.object:get_pos()
			if pos and vector.distance(pos, player:get_pos()) < KEEP_DISTANCE then
				count = count + 1
			end
		end
		if count + FLOCK_SIZE <= BIRDS_PER_PLAYER then spawn_flock(player) end
	end
end

local timer = 3
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 5 then return end
	timer = 0
	manage()
end)
