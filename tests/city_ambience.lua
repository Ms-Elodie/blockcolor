-- Run from the repository root with: lua tests/city_ambience.lua
local values = {}
local storage = {
	get_string = function(_, key) return values[key] or "" end,
	set_string = function(_, key, value) values[key] = value end,
}

S = nil
core = {
	settings = {
		get = function() return nil end,
		get_bool = function() return true end,
	},
	get_mod_storage = function() return storage end,
	get_connected_players = function() return {} end,
	get_timeofday = function() return 0.5 end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	sound_stop = function() end,
	sound_play = function() return 1 end,
	add_particlespawner = function() return 1 end,
	delete_particlespawner = function() end,
}

local city = {
	sites = {},
	S = function(message) return "translated: " .. message end,
	can_change_world_settings = function() return false end,
	log = function() end,
}
dofile("mods/world/bc_city/life/ambience.lua")(city)

local ok, allowed, message = pcall(city.set_weather_enabled, {}, false)
assert(ok, allowed)
assert(not allowed and message ==
	"translated: Only the host or a server administrator can change this.")

city.can_change_world_settings = function() return true end
ok, allowed, message = pcall(city.set_weather_enabled, {}, "rain")
assert(ok, allowed)
assert(not allowed and message == "translated: Invalid weather setting.")

ok, allowed, message = pcall(city.set_ambience_gain, nil, 1)
assert(ok, allowed)
assert(not allowed and message == "translated: Invalid city ambience volume.")

print("city ambience error handling passed")
