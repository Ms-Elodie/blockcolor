-- Run from the repository root with: lua tests/city_traffic.lua
local function V(x, y, z) return {x = x, y = y, z = z} end

bc_core = {vehicle_textures = function(colour) return {colour} end}
driftcar = {services = {}}
for _, name in ipairs({"police", "taxi", "ambulance", "post", "firetruck"}) do
	driftcar.services[name] = {mesh = name .. ".obj", textures = {name}}
end

local entities, spawned, existing, saved = {}, {}, {}, {}
core = {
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

local seen = {}
for block = 1, 2 do
	spawned = {}
	assert(city.spawn_cars(site, block, true))
	assert(#spawned == 6, "six vehicles drive around each district")
	local scooters, services = 0, 0
	for _, data in ipairs(spawned) do
		local car = activate(data)
		assert(not car.removed, "traffic must be accepted: " .. tostring(data.kind))
		if data.kind == "scooter" then
			scooters = scooters + 1
			assert(car.properties.mesh == "driftcar_scooter.obj")
		elseif data.kind then
			services, seen[data.kind] = services + 1, true
			assert(car.properties.mesh == data.kind .. ".obj")
		end
		assert(saved[tonumber(car.entity:get_staticdata())].kind == data.kind,
			"the kind is saved")
	end
	assert(scooters > 0 and services > 0, "each district mixes its vehicles")
end
for name in pairs(driftcar.services) do
	assert(seen[name], "every service drives: " .. name)
end

-- Vehicles already driving are not added twice.
for slot = 1, 5 do
	existing[slot] = {get_luaentity = function()
		return {name = "bc_city:car", city_id = 1, block_index = 1, slot = slot}
	end}
end
spawned = {}
assert(city.spawn_cars(site, 1, true))
assert(#spawned == 1 and spawned[1].slot == 6, "only the missing vehicle comes back")

assert(activate({city_id = 1, block_index = 1, color = "red", step = 2}).removed,
	"traffic saved without a slot is replaced")

local copy = {city_id = 1, block_index = 1, slot = 1, color = "red", step = 2}
assert(activate(copy).removed, "a vehicle saved twice comes back only once")

-- Every road outside the neighbourhoods gets vehicles near a player.
city.plot_width, city.plot_depth, city.width = 180, 176, 56
dofile("mods/world/bc_city/traffic/driving.lua")(city)
dofile("mods/world/bc_city/traffic/roads.lua")(city)

local classic = city.road_routes(site)
for _, route in ipairs(classic) do
	assert(#route.loop >= 4 and route.cars >= 1 and not route.terrain)
end
city.rural_routes = {{{x = 34, z = 88}, {x = 22, z = 120}}}
assert(#city.road_routes({id = 2, origin = V(0, 0, 0), island_world = true})
	== 15 + 1 + 4, "island cities have city roads, country roads and bridges")

local player = V(28, 0, 40)
core.get_connected_players = function()
	return {{get_pos = function() return player end}}
end
core.get_node = function() return {name = "bc_color:black"} end
existing, spawned = {}, {}
city.update_road_traffic()
assert(#spawned > 0, "traffic appears on the roads near the player")
for _, data in ipairs(spawned) do
	assert(classic[data.road].loop[data.step], "each vehicle follows its road")
end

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
	local nodes, turned = {}, {}
	city.put = function(pos, name, param2)
		if pos.y == -1 then
			nodes[pos.x .. "," .. pos.z], turned[pos.x .. "," .. pos.z] = name, param2
		end
	end
	city.island_world, city.neighborhood_offsets = island, default_offsets
	city.lay_roads(V(0, 0, 0))
	if not island then
		-- Stripes run along the road: east-west and north-south streets.
		assert(nodes["48,139"] == "bc_city:road_crosswalk" and turned["48,139"] == 1)
		assert(nodes["122,14"] == "bc_city:road_crosswalk" and turned["122,14"] == 0)
	end
	local function drivable(x, z)
		local name = nodes[x .. "," .. z]
		return name == "bc_city:road" or name == "bc_city:road_line"
			or name == "bc_city:road_crosswalk"
	end
	local on_road = drivable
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
	for _, route in ipairs(city.road_routes({origin = V(0, 0, 0),
			island_world = island, rural_enabled = false})) do
		for i, point in ipairs(route.loop) do
			check_segment(point, route.loop[i % #route.loop + 1])
		end
	end
	if not island then
		for _, o in ipairs(default_offsets) do
			check_segment({o.x + 1, o.z + 22.5}, {o.x + city.width - 1, o.z + 22.5})
			check_segment({o.x + city.width - 1, o.z + 25.5}, {o.x + 1, o.z + 25.5})
		end
	end
	-- The whole width of a vehicle fits, even when it turns round at the end.
	for _, route in ipairs(city.road_routes({origin = V(0, 0, 0),
			island_world = island, rural_enabled = false})) do
		for _, point in ipairs(route.loop) do
			assert(nodes[math.floor(point[1] - 0.78 + 0.5) .. ","
				.. math.floor(point[2] + 0.5)], "route ends beside the road")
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

print("City traffic checks passed")
