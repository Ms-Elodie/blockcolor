-- Run from the repository root with: lua tests/city_world_state.lua
local load_city_state = dofile("mods/city/world_state.lua")
local saved_values = {
	persisted_true = {island_world = true},
	persisted_false = {island_world = false},
	persisted_island_opt_in = {sites = {}, island_world = true},
}

local function deserialize(value)
	return saved_values[value]
end

local function serialize(value)
	assert(value.island_world == true)
	assert(type(value.sites) == "table" and #value.sites == 0)
	return "persisted_island_opt_in"
end

local function check_storage(raw, opt_in, expected, expected_raw)
	local storage = {
		value = raw,
		get_string = function(self) return self.value end,
		set_string = function(self, _, value) self.value = value end,
	}
	local saved, island_world = load_city_state(
		storage, deserialize, serialize, opt_in)
	assert(island_world == expected)
	assert(storage.value == expected_raw)
	return saved
end

assert(check_storage("persisted_true", false, true, "persisted_true").island_world)
assert(not check_storage("persisted_false", true, false, "persisted_false").island_world)
assert(not check_storage("", false, false, ""))
assert(check_storage("", true, true, "persisted_island_opt_in").island_world)
assert(check_storage("persisted_island_opt_in", false, true,
	"persisted_island_opt_in").island_world)
assert(not check_storage("malformed", true, false, "malformed"))

print("city world state validation passed")
