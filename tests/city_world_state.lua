-- Run from the repository root with: lua tests/city_world_state.lua
local load_city_state = dofile("mods/world/bc_city/world/world_state.lua")
local saved_values = {
	persisted_true = {island_world = true},
	persisted_false = {island_world = false},
	persisted_island_opt_in = {sites = {}, island_world = true},
}
local world_path = "test-world"
local world_values = {}
local settings_paths = {}
core = {
	get_worldpath = function() return world_path end,
	settings = {
		get_bool = function() return true end,
	},
}
Settings = function(path)
	settings_paths[#settings_paths + 1] = path
	return {
		get_bool = function(_, name) return world_values[name] end,
	}
end

local function deserialize(value)
	return saved_values[value]
end

local function serialize(value)
	assert(value.island_world == true)
	assert(type(value.sites) == "table" and #value.sites == 0)
	return "persisted_island_opt_in"
end

local function check_storage(raw, expected, expected_raw)
	local storage = {
		value = raw,
		get_string = function(self) return self.value end,
		set_string = function(self, _, value) self.value = value end,
	}
	local saved, island_world = load_city_state(
		storage, deserialize, serialize)
	assert(island_world == expected)
	assert(storage.value == expected_raw)
	return saved
end

assert(check_storage("persisted_true", true, "persisted_true").island_world)
world_values.blockcolor_city_island_world = true
assert(not check_storage("persisted_false", false,
	"persisted_false").island_world)
world_values.blockcolor_city_island_world = false
assert(not check_storage("", false, ""))
world_values.blockcolor_city_island_world = true
assert(check_storage("", true, "persisted_island_opt_in").island_world)
assert(check_storage("persisted_island_opt_in", true,
	"persisted_island_opt_in").island_world)
assert(not check_storage("malformed", false, "malformed"))
assert(#settings_paths == 2)
for _, path in ipairs(settings_paths) do
	assert(path == world_path .. "/world.mt",
		"island opt-in must be read from this world's settings file")
end

print("city world state validation passed")
