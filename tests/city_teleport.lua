-- Run from the repository root with: lua tests/city_teleport.lua
local steps, commands = {}, {}
local pos = {x = 50, y = 10, z = 50}
local player = {
	get_player_name = function() return "player" end,
	get_player_control = function() return {up = true} end,
	get_pos = function() return pos end,
	set_pos = function(_, value) pos = value end,
	set_velocity = function() end,
}
local function V(x, y, z) return {x = x, y = y, z = z} end
bc_core = {vehicle_textures = function() return {} end}
core = {
	get_modpath = function() return "mods/world/bc_city" end,
	get_mod_storage = function() return {get_string = function() return "" end} end,
	register_chatcommand = function(name, def) commands[name] = def end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function(cb) steps[#steps + 1] = cb end,
	register_entity = function() end,
	get_connected_players = function() return {player} end,
	get_player_by_name = function() return player end,
	chat_send_player = function() end,
	registered_items = {},
}
local city = {
	V = V, S = function(message) return message end,
	neighborhood_offsets = {{x = 0, z = 0}},
	sites = {{origin = V(0, 0, 0)}},
	road_routes = function() return {} end,
	player_lot = {x = 0, z = 0, width = 10, depth = 10},
}
dofile("mods/world/bc_city/world/town.lua")(city)
for _ = 1, 12 do
	for _, step in ipairs(steps) do step(1) end
end
assert(pos.x == 50 and pos.y == 10 and pos.z == 50,
	"holding movement against an obstacle must not teleport the player")
assert(commands.spawn.func("player"), "the explicit spawn command must remain available")
assert(pos.x == 5 and pos.y == 0.5 and pos.z == 5,
	"the explicit spawn command must still teleport to the starting area")
print("City teleport checks passed")
