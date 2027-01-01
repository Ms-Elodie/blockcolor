-- Run from the repository root with: lua tests/city_driving.lua
local function V(x, y, z) return {x = x, y = y, z = z} end

vector = {
	distance = function(a, b)
		return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
	end,
	add = function(a, b) return V(a.x + b.x, a.y + b.y, a.z + b.z) end,
	subtract = function(a, b) return V(a.x - b.x, a.y - b.y, a.z - b.z) end,
	multiply = function(a, n) return V(a.x * n, a.y * n, a.z * n) end,
	length = function(a) return math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2) end,
}
vector.normalize = function(a)
	return vector.multiply(a, 1 / vector.length(a))
end
bc_core = {vehicle_textures = function() return {} end}

local cars = {}
local viewer = V(60, 0, 80)
local function new_object(pos)
	local object = {pos = pos}
	function object:get_pos() return self.pos end
	function object:set_pos(p) self.pos = p end
	function object:set_yaw() end
	function object:set_rotation() end
	function object:set_attach(parent) self.parent = parent end
	function object:set_detach() self.parent = nil end
	function object:remove() self.pos = nil end
	return object
end

core = {
	register_entity = function() end,
	register_globalstep = function() end,
	add_entity = function(pos, name)
		local car = new_object(pos)
		car.name = name
		function car:get_yaw() return 0 end
		local entity = {name = name, object = car,
			on_rightclick = function(_, player) player.seat = car end}
		function car:get_luaentity() return entity end
		cars[#cars + 1] = car
		return car
	end,
	get_connected_players = function()
		return {{get_pos = function() return viewer end}}
	end,
	get_timeofday = function() return 0.5 end,
	get_objects_inside_radius = function(pos, radius)
		local found = {}
		for _, car in ipairs(cars) do
			if car.pos and vector.distance(car.pos, pos) <= radius then
				found[#found + 1] = {get_luaentity = function()
					return {name = car.name}
				end}
			end
		end
		return found
	end,
	dir_to_yaw = function() return 0 end,
}

local function build_city(island)
	local site = {id = 1, origin = V(0, 0, 0), island_world = island,
		houses = {}, parking = {home_a = true, home_c = true, services = true}}
	local city = {V = V, sites = {site}, traffic_enabled = true,
		island_world = island}
	function city.at(h, x, d, y) return V(h.x + x, h.y + (y or 0), h.z + h.s * d) end
	function city.get_site() return site end
	function city.resident_animate() end
	-- Walking inside the house is handled by the residents module.
	function city.resident_go(self, task)
		self.object:set_pos(V(task.pos.x, task.pos.y - 0.5 + self.half, task.pos.z))
		return true
	end
	dofile("mods/world/bc_city/traffic/driving.lua")(city)
	return city, site
end

local plans = {
	{"cabin", 12, 10}, {"bungalow", 18, 14}, {"standard", 24, 16},
}
local blocks = {
	[false] = {{0, 0}, {64, 0}, {0, 56}, {64, 56}},
	[true] = {{0, 90}, {60, 90}, {0, 131}, {60, 131}},
}

local function house_list(island)
	local houses = {}
	for block, origin in ipairs(blocks[island]) do
		for i = 1, 4 do
			local north = i > 2
			local plan = plans[(i + block - 2) % 3 + 1]
			local house = {y = 0, plan = plan[1], width = plan[2], depth = plan[3]}
			if island then
				if i > 2 and plan[1] == "standard" then
					house.plan, house.width, house.depth = "bungalow", 18, 14
				end
				house.x = origin[1] + ((i - 1) % 2) * 30 + 2
				house.z = origin[2] + (north and 29 or 4)
				house.s = 1
			else
				house.x = origin[1] + ((i - 1) % 2) * 32
				house.z = origin[2] + (north and 31 or 17)
				house.s = north and 1 or -1
			end
			houses[#houses + 1] = house
		end
	end
	return houses
end

local function footprint(x, z, house)
	local z2 = house.z + house.s * house.depth
	return x > house.x and x < house.x + house.width
		and z > math.min(house.z, z2) and z < math.max(house.z, z2)
end

local public = {
	{126, 18, 18, 14}, {126, 42, 18, 14}, {126, 66, 18, 14},
}
local classic_public = {
	{126, 90, 18, 14}, {126, 108, 12, 10}, {139, 108, 12, 10},
	{126, 122, 12, 10}, {139, 122, 12, 10}, {126, 136, 12, 10},
}
local island_public = {
	{78, 68, 24, 16}, {126, 104, 18, 14}, {126, 122, 12, 10},
	{139, 122, 12, 10}, {106, 54, 12, 10}, {139, 136, 12, 10},
	{106, 68, 12, 10},
}

local function buildings(island, houses)
	local list = {}
	for _, house in ipairs(houses) do list[#list + 1] = house end
	for _, extra in ipairs({public, island and island_public or classic_public}) do
		for _, b in ipairs(extra) do
			list[#list + 1] = {x = b[1], z = b[2], width = b[3], depth = b[4], s = -1}
		end
	end
	return list
end

local function check_path(path, solid, label)
	for i = 2, #path do
		local a, b = path[i - 1], path[i]
		local length = math.max(math.abs(b[1] - a[1]), math.abs(b[2] - a[2]), 1)
		for step = 0, length, 0.5 do
			local x = a[1] + (b[1] - a[1]) * step / length
			local z = a[2] + (b[2] - a[2]) * step / length
			for _, building in ipairs(solid) do
				assert(not footprint(x, z, building), label .. " crosses a building at "
					.. x .. "," .. z .. " (building at " .. building.x .. ","
					.. building.z .. ")")
			end
		end
	end
end

for _, island in ipairs({false, true}) do
	local city, site = build_city(island)
	site.houses = house_list(island)
	local solid = buildings(island, site.houses)
	local world = island and "island" or "classic"
	for number, house in ipairs(site.houses) do
		for turn = 1, 6 do
			math.randomseed(turn)
			local resident = {city_id = 1, house = number, role = 1, half = 0.95,
				queue = {}, object = new_object(V(house.x + 3, 0.45, house.z))}
			assert(city.start_trip(resident, site),
				world .. ": no trip for house " .. number)
			for _, step in ipairs(resident.trip.steps) do
				if step.path then
					check_path(step.path, solid, world .. " house " .. number
						.. " " .. step.kind)
				end
			end
			city.cancel_trip(resident)
		end
	end

	-- A turn at the wheel: drives until asked to park, then walks home.
	cars = {}
	local house = site.houses[1]
	local resident = {city_id = 1, house = 1, role = 1, half = 0.95, queue = {},
		object = new_object(V(house.x + 3, 0.45, house.z))}
	city.update_parked_cars()
	local parked = #cars
	assert(parked > 6, world .. ": residents' cars in the nearby slots: " .. parked)
	assert(city.start_trip(resident, site))
	local rode, car_key = false, resident.trip.car_key
	local car = city.village_cars[car_key]
	local home_slot = car:get_pos()
	for step = 1, 3000 do
		if not resident.trip then break end
		if step == 600 then
			assert(resident.trip.riding, world .. ": still at the wheel")
			resident.trip.park = true
		end
		city.trip_step(resident, 0.5)
		rode = rode or resident.object.parent == car
		city.update_parked_cars()
	end
	assert(not resident.trip, world .. ": the turn must finish")
	assert(rode and not resident.object.parent, "drives, then gets out")
	assert(not next(city.trips), "no reservation left")
	assert(city.village_cars[car_key] == car
			and vector.distance(car:get_pos(), home_slot) < 0.1,
		"the same car is parked in its own slot again")
	assert(#cars == parked, "no duplicate car")

	-- Interrupting the outing on the way brings the villager to their door.
	assert(city.start_trip(resident, site))
	for _ = 1, 2000 do
		if resident.object.parent then break end
		city.trip_step(resident, 0.5)
	end
	local door = resident.trip.door
	city.cancel_trip(resident)
	assert(not resident.trip and not resident.object.parent and not next(city.trips))
	local pos = resident.object:get_pos()
	assert(pos.x == door.x and pos.z == door.z, "back at the front door")

	-- A player takes a parked car, even one its owner is walking to.
	city.cancel_trip(resident)
	city.update_parked_cars()
	assert(city.start_trip(resident, site))
	local key = resident.trip.car_key
	local parked_car = city.village_cars[key]
	local player = {is_player = function() return true end,
		get_attach = function() end}
	viewer = parked_car:get_pos()
	city.take_car(parked_car, "e53935", player)
	assert(player.seat.name == "bc_cars:driftcarred", "seated in a real car")
	assert(not parked_car:get_pos() and not resident.trip and not next(city.trips))
	player.seat:set_pos(V(500, 0, 500))
	city.update_parked_cars()
	assert(not city.village_cars[key], "no car pops up in front of the player")

	city.disable_driving()
	player.seat:remove()
	for _, object in ipairs(cars) do assert(not object:get_pos(), "cars removed") end

	-- Half of the adults drive; a walker takes over only after a driver parks,
	-- and a player at the wheel takes a driver's place.
	city.live = {}
	for number = 1, 6 do
		local h = site.houses[number]
		city.live[number] = {city_id = 1, house = number, role = 1, half = 0.95,
			queue = {}, object = new_object(V(h.x + 3, 0.45, h.z))}
	end
	local function driving()
		local count, parking = 0, 0
		for _, r in pairs(city.live) do
			if r.trip and not r.trip.parked then
				count = count + 1
				if r.trip.park then parking = parking + 1 end
			end
		end
		return count, parking
	end
	viewer = V(60, 0, 80)
	for _ = 1, 10 do city.balance_drivers(2) end
	assert(driving() == 3, "half of the adults drive")
	city.balance_drivers(1000)
	local count, parking = driving()
	assert(count == 3 and parking == 1, "one driver leaves for a walker")

	local seat = {get_luaentity = function()
		return {name = "bc_cars:driftcarred", driver = "Ms"}
	end}
	core.get_connected_players = function()
		return {{get_player_name = function() return "Ms" end,
			get_attach = function() return seat end,
			get_pos = function() return V(10, 0, 10) end}}
	end
	city.balance_drivers(2)
	count, parking = driving()
	assert(count - parking == 2, "the player takes a driver's place")
	core.get_connected_players = function()
		return {{get_pos = function() return viewer end}}
	end
	city.disable_driving()
end

-- Villagers working for a public service drive out of its garage.
local services = {"police", "hospital", "fire", "taxi", "post"}
for _, case in ipairs({
	{name = "classic", post = {54, 132}},
	{name = "older classic", post = {126, 122}},
	{name = "island", island = true, post = {106, 54}},
}) do
	local city, site = build_city(case.island == true)
	site.houses = house_list(case.island == true)
	site.public_buildings = {{key = "post", x = case.post[1], z = case.post[2],
		y = 0, width = 12}}
	for _, service in ipairs(services) do
		site.parking["garage_" .. service] = true
	end
	local solid = buildings(case.island == true, site.houses)
	viewer = V(60, 0, 80)
	for number, service in ipairs(services) do
		for role = 1, 2 do
			local job = city.job_of(site, number, role)
			local house = site.houses[number]
			local resident = {city_id = 1, house = number, role = role, half = 0.95,
				queue = {}, object = new_object(V(house.x + 3, 0.45, house.z))}
			assert(city.start_trip(resident, site), case.name .. ": no trip")
			if job then
				assert(resident.trip.lot.name == "garage_" .. service
					and resident.trip.slot == role + 1,
					case.name .. ": " .. service .. " leaves from its own place")
			else
				assert(not resident.trip.lot.service,
					case.name .. ": no place left in the garage")
			end
			for _, step in ipairs(resident.trip.steps) do
				if step.path then
					check_path(step.path, solid, case.name .. " " .. service)
				end
			end
			city.cancel_trip(resident)
		end
		-- The island has no room for a post garage.
		local expected = (not case.island or service ~= "post") and service or nil
		assert(city.job_of(site, number, 1) == expected)
	end
	assert(not city.job_of(site, 6, 1) and not city.job_of(site, 1, 3))

	local building = {key = "post", x = case.post[1], z = case.post[2], y = 0,
		width = 12}
	local door = city.service_spot(site, building)
	site.garages = {post = true}
	local spot, yaw = city.service_spot(site, building)
	assert(door.z == case.post[2] + 2, "waits at the door without a garage")
	if case.island then
		assert(not yaw and spot.z == door.z)
	else
		assert(yaw == math.pi and spot.z ~= door.z, "waits in the garage")
	end
end
