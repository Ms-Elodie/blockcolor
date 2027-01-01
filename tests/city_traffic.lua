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

print("City traffic checks passed")
