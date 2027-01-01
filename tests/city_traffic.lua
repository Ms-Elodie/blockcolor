-- Run from the repository root with: lua tests/city_traffic.lua
local function V(x, y, z) return {x = x, y = y, z = z} end

bc_core = {vehicle_textures = function(colour) return {colour} end}
driftcar = {services = {}}
for _, name in ipairs({"police", "taxi", "ambulance", "post", "firetruck"}) do
	driftcar.services[name] = {mesh = name .. ".obj", textures = {name}}
end

local entities, spawned, existing, saved = {}, {}, {}, {}
core = {
	get_modpath = function() return "mods/world/bc_city" end,
	get_mod_storage = function() return {get_string = function() return "" end} end,
	register_chatcommand = function() end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	register_entity = function(name, def) entities[name] = def end,
	registered_entities = entities,
	deserialize = function(key) return saved[tonumber(key)] end,
	serialize = function(data)
		saved[#saved + 1] = data
		return tostring(#saved)
	end,
	add_entity = function(_, _, data)
		spawned[#spawned + 1] = saved[tonumber(data)]
		return {remove = function() end}
	end,
	get_objects_inside_radius = function() return existing end,
}
local site = {id = 1, origin = V(0, 0, 0), blocks = {V(0, 0, 0), V(0, 0, 50)}}
local city = {
	V = V, S = function(message) return message end,
	sites = {site}, get_site = function() return site end,
	save = function() end, neighborhood_offsets = {{x = 0, z = 0}},
}
dofile("mods/world/bc_city/world/town.lua")(city)

local function activate(data)
	local result = {}
	local entity = setmetatable({object = {
		set_properties = function(_, properties) result.properties = properties end,
		set_armor_groups = function() end,
		remove = function() result.removed = true end,
		get_pos = function() return not result.removed and V(0, 0, 0) or nil end,
	}}, {__index = entities["bc_city:car"]})
	entity:on_activate(core.serialize(data))
	result.entity = entity
	return result
end

-- Vehicles drive on every road near a player, including the district streets.
city.plot_width, city.plot_depth, city.width = 180, 176, 56
dofile("mods/world/bc_city/traffic/driving.lua")(city)
dofile("mods/world/bc_city/traffic/roads.lua")(city)

-- Traffic that looped around a district is replaced by road traffic.
assert(activate({city_id = 1, block_index = 1, slot = 1, color = "red", step = 2}).removed,
	"old district traffic is removed")

local classic = city.road_routes(site)
assert(#classic == 1 and classic[1].cars >= 20 and not classic[1].terrain)
do
	-- Vehicles turn at junctions and turn back only at dead ends.
	local route = classic[1]
	for from, targets in pairs(route.links) do
		for _, to in ipairs(targets) do
			local after = city.next_node(route, from, to)
			assert((after == from) == (#route.links[to] == 1),
				"U-turn only at a dead end")
		end
	end
end
city.rural_routes = {{{x = 34, z = 88}, {x = 22, z = 120}}}
assert(#city.road_routes({id = 2, origin = V(0, 0, 0), island_world = true})
	== 1 + 1 + 4, "island cities have city roads, country roads and bridges")

local player = V(28, 0, 40)
core.get_connected_players = function()
	return {{get_pos = function() return player end}}
end
core.get_node = function() return {name = "bc_color:black"} end
existing, spawned = {}, {}
city.update_road_traffic()
assert(#spawned > 0, "traffic appears on the roads near the player")
local cars_seen, seen = 0, {}
for _, data in ipairs(spawned) do
	local route = classic[data.road]
	assert(route.nodes[data.from] and route.nodes[data.to] and route.nodes[data.after],
		"each vehicle follows its road")
	local car = activate(data)
	assert(not car.removed, "traffic must be accepted: " .. tostring(data.kind))
	assert(driftcar.services[data.kind] and not seen[data.kind],
		"only one of each service, the other drivers are villagers")
	cars_seen, seen[data.kind] = cars_seen + 1, true
	assert(car.properties.mesh == data.kind .. ".obj")
	assert(saved[tonumber(car.entity:get_staticdata())].kind == data.kind,
		"the kind is saved")
end
for name in pairs(driftcar.services) do
	assert(seen[name], "every service drives: " .. name)
end
assert(activate(spawned[1]).removed, "a vehicle saved twice comes back only once")

player, spawned = V(1000, 0, 1000), {}
city.update_road_traffic()
assert(#spawned == 0, "no vehicle is created far from players")

player = V(28, 0, 40)
core.get_node = function() return {name = "air"} end
city.update_road_traffic()
assert(#spawned == 0, "no vehicle without a road under it")

-- A car is 1.56 blocks wide: its whole width stays on the carriageway.
core.register_node = core.register_node or function() end
dofile("mods/world/bc_city/world/environment.lua")(city)
local default_offsets = {{x = 0, z = 0}, {x = 64, z = 0}, {x = 0, z = 56}, {x = 64, z = 56}}
for _, island in ipairs({false, true}) do
	local nodes, turned, lights, stops, posts = {}, {}, 0, 0, {}
	city.put = function(pos, name, param2)
		if pos.y == -1 then
			nodes[pos.x .. "," .. pos.z], turned[pos.x .. "," .. pos.z] = name, param2
		elseif name == "bc_city:traffic_light" then
			lights = lights + 1
			posts[pos.x .. "," .. pos.z] = {pos = pos, name = name}
		elseif name == "bc_city:road_stop" then
			stops = stops + 1
			posts[pos.x .. "," .. pos.z] = {pos = pos, name = name}
		end
	end
	city.island_world, city.neighborhood_offsets = island, default_offsets
	city.lay_roads(V(0, 0, 0))
	for key, a in pairs(posts) do
		for other, b in pairs(posts) do
			assert(key == other or math.abs(a.pos.x - b.pos.x) > 2
				or math.abs(a.pos.z - b.pos.z) > 2,
				"two posts side by side: " .. a.name .. " " .. key
					.. " and " .. b.name .. " " .. other)
		end
	end
	assert(lights > 0, "four way crossroads have traffic lights")
	assert(stops > 0, "roads ending at a priority road have a stop sign")
	if not island then
		-- Stripes run along the road: east-west and north-south streets.
		assert(nodes["48,139"] == "bc_city:road_crosswalk" and turned["48,139"] == 1)
		assert(nodes["122,14"] == "bc_city:road_crosswalk" and turned["122,14"] == 0)
	end
	local function drivable(x, z)
		local name = nodes[x .. "," .. z]
		return name == "bc_city:road" or name == "bc_city:road_line"
			or name == "bc_city:road_crosswalk" or name == "bc_city:road_stopline"
			or name == "bc_city:road_paint_st" or name == "bc_city:road_paint_op"
	end
	local on_road = drivable
	-- A stop line is followed by the crosswalk of its crossroads.
	for key, name in pairs(nodes) do
		if name == "bc_city:road_stopline" then
			local x, z = key:match("([^,]+),([^,]+)")
			local function zebra(dx, dz)
				return nodes[(x + dx) .. "," .. (z + dz)] == "bc_city:road_crosswalk"
			end
			assert(zebra(1, 0) or zebra(-1, 0) or zebra(0, 1) or zebra(0, -1),
				"stop line without a crosswalk at " .. key)
		end
	end
	local function check_segment(from, to)
		local dx, dz = to[1] - from[1], to[2] - from[2]
		local length = math.sqrt(dx * dx + dz * dz)
		-- Vehicles cross the road when they turn round or turn at a corner.
		for along = 1.5, length > 4 and length - 1.5 or 0, 0.5 do
			for _, side in ipairs({-0.78, 0, 0.78}) do
				local x = math.floor(from[1] + (dx * along - dz * side) / length + 0.5)
				local z = math.floor(from[2] + (dz * along + dx * side) / length + 0.5)
				assert(on_road(x, z),
					(island and "island" or "classic") .. " vehicle off the road at "
					.. x .. "," .. z .. ": " .. tostring(nodes[x .. "," .. z]))
			end
		end
	end
	-- Every turn a vehicle can take, including at dead ends.
	for _, route in ipairs(city.road_routes({origin = V(0, 0, 0),
			island_world = island, rural_enabled = false})) do
		for from, targets in pairs(route.links) do
			for _, to in ipairs(targets) do
				for _, after in ipairs(route.links[to]) do
					if after ~= from or #route.links[to] == 1 then
						local path = city.lane_points(route, from, to, after)
						for _, beyond in ipairs(route.links[after]) do
							if beyond ~= to or #route.links[after] == 1 then
								local following = city.lane_points(route, to, after, beyond)
								for i = 2, #path do check_segment(path[i - 1], path[i]) end
								check_segment(path[#path], following[1])
							end
						end
						for _, point in ipairs(path) do
							assert(nodes[math.floor(point[1] - 0.78 + 0.5) .. ","
								.. math.floor(point[2] + 0.5)], "vehicle ends beside the road")
						end
					end
				end
			end
		end
	end
	-- The roads are one network, and none runs into a public building.
	local reached, todo = {}, {(next(nodes))}
	reached[todo[1]] = true
	while #todo > 0 do
		local x, z = table.remove(todo):match("([^,]+),([^,]+)")
		for _, step in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
			local key = (x + step[1]) .. "," .. (z + step[2])
			if nodes[key] and not reached[key] then
				reached[key], todo[#todo + 1] = true, key
			end
		end
	end
	for key in pairs(nodes) do
		assert(reached[key], (island and "island" or "classic")
			.. " road not joined at " .. key)
	end
end

-- No public building of the village stands on a road, and no road runs through one.
for _, island in ipairs({false}) do
	city.island_world = island
	city.neighborhood_offsets = default_offsets
	local nodes = {}
	city.put = function(pos, name)
		if pos.y == -1 then nodes[pos.x .. "," .. pos.z] = name end
	end
	dofile("mods/world/bc_city/world/town.lua")(city)
	city.lay_roads(V(0, 0, 0))
	for _, plan in ipairs(city.public_building_plans) do
		for x = plan.x, plan.x + plan.width do
			for z = plan.z - plan.depth + 1, plan.z do
				assert(not nodes[x .. "," .. z], (island and "island " or "classic ")
					.. plan.key .. " stands on the road at " .. x .. "," .. z)
			end
		end
	end
end

-- Vehicles going the same way queue instead of overlapping.
local function vehicle(x, z, heading)
	local object = {}
	local entity = {name = "bc_city:car", object = object, heading = heading}
	object.get_pos = function() return V(x, 0, z) end
	object.get_luaentity = function() return entity end
	return object, entity
end
local east, west, north = V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1)
local function waits(x, z, heading)
	local first, a = vehicle(0, 0, east)
	local second, b = vehicle(x, z, heading)
	existing = {first, second}
	return city.vehicle_ahead(a, V(0, 0, 0), east) ~= nil,
		city.vehicle_ahead(b, V(x, 0, z), heading) ~= nil
end
local behind, front = waits(2, 0, east)
assert(behind and not front, "only the one behind waits")
local a, b = waits(0, 0, east)
assert(a ~= b, "one of two stacked vehicles waits")
a, b = waits(2, 3, west)
assert(not a and not b, "the other lane is free")
a, b = waits(1.5, 0, north)
assert(a and not b, "a vehicle never drives into one crossing its way")

-- Vehicles waiting for each other in a circle: exactly one drives on.
do
	local first, one = vehicle(0, 0, east)
	local second, two = vehicle(1.5, 0, west)
	existing = {first, second}
	local w1 = city.vehicle_ahead(one, V(0, 0, 0), east)
	local w2 = city.vehicle_ahead(two, V(1.5, 0, 0), west)
	w1 = city.vehicle_ahead(one, V(0, 0, 0), east)
	assert((w1 == nil) ~= (w2 == nil), "a circle of waiting vehicles is broken")
end

-- At a crossroads, the vehicle coming from the right goes first.
local function meet(x, z, heading, stopped)
	local mine, me = vehicle(0, 0, east)
	local theirs, other = vehicle(x, z, heading)
	other.stopped = stopped
	existing = {mine, theirs}
	return city.gives_way(me, V(0, 0, 0), east)
end
local south = V(0, 0, -1)
assert(meet(2, -2, north), "gives way to the right")
assert(not meet(2, 2, south), "has priority over the left")
assert(not meet(2, -2, north, true), "a waiting vehicle is not waited for")

-- A crossroads is only entered when no vehicle is crossing it.
vector = vector or {}
vector.add = vector.add or function(a, b) return V(a.x + b.x, a.y + b.y, a.z + b.z) end
vector.multiply = vector.multiply or function(a, n) return V(a.x * n, a.y * n, a.z * n) end
local routes = {{nodes = {{100, 100}}, links = {{2, 3, 4}}}}
city.sites, city.road_routes = {{}}, function() return routes end
local function enter(x, z, heading)
	local object, entity = vehicle(x, z, heading)
	return city.enter_junction(entity, V(x, 0, z), heading)
end
assert(enter(94, 99, east), "an empty crossroads is free")
assert(not enter(101, 106, south), "crossing traffic waits at the line")
assert(enter(106, 101, west), "oncoming traffic passes")
assert(enter(94, 120, east), "away from crossroads, nothing is held")
do
	routes = {{nodes = {{200, 200}}, links = {{2, 3, 4}}}}
	local object, waiting = vehicle(194, 199, east)
	assert(city.enter_junction(waiting, V(194, 0, 199), east))
	waiting.stopped = true
	existing = {object}
	assert(enter(201, 206, south), "a vehicle waiting outside does not hold it")
end

print("City traffic checks passed")
