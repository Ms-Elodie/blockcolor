-- Run from the repository root with: lua tests/city_access.lua
local receive_fields, globalstep
local commands = {}
local time_changes, weather_changes, opened, closed = 0, 0, 0, 0
local protected, upper_protected, owner, legacy_owner = false, false, "", ""
local door_open = false
local players = {}
local player = {
	get_player_name = function() return "guest" end,
	get_pos = function() return {x = 0, y = 0, z = 0} end,
	get_luaentity = function() return nil end,
	is_player = function() return true end,
}
local door_pos = {x = 0, y = 0, z = 0}
players[1] = player
core = {
	register_craftitem = function() end,
	register_chatcommand = function(name, def) commands[name] = def end,
	register_on_player_receive_fields = function(cb) receive_fields = cb end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function(cb) globalstep = cb end,
	register_entity = function() end,
	get_connected_players = function() return players end,
	find_nodes_in_area = function() return {door_pos} end,
	get_objects_inside_radius = function() return players end,
	is_protected = function(pos) return protected or (pos.y == 1 and upper_protected) end,
	get_meta = function()
		return {get_string = function(_, key)
			return key == "owner" and owner or key == "doors_owner" and legacy_owner or ""
		end}
	end,
	pos_to_string = function() return "door" end,
	set_timeofday = function() time_changes = time_changes + 1 end,
	get_timeofday = function() return 0.3 end,
	formspec_escape = function(value) return value end,
	show_formspec = function() end,
	get_player_by_name = function() end,
	chat_send_player = function() end,
}
vector = {
	round = function(pos) return pos end,
	offset = function(pos, x, y, z)
		return {x = pos.x + x, y = pos.y + y, z = pos.z + z}
	end,
}
doors = {get = function()
	return {
		state = function() return door_open end,
		open = function() opened = opened + 1 door_open = true return true end,
		close = function() closed = closed + 1 door_open = false return true end,
	}
end}
bc_core = {
	character_models = {female = "f.b3d", male = "m.b3d"},
	registered_player_models = {["m.b3d"] = {textures = {}}},
	gui_base = function() return "" end,
	gui_phone = function() return "" end,
	gui_phone_end = function() return "" end,
	phone_layout = function() end,
	gui_caption = function() return "" end,
	gui_panel_color = "#000",
	gui_accent_color = "#fff",
}
local allowed = false
local city = {
	V = function(x, y, z) return {x = x, y = y, z = z} end,
	S = function(message) return message end,
	sites = {}, selected = {}, target = {}, bonds = {},
	can_change_world_settings = function() return allowed end,
	set_weather = function() weather_changes = weather_changes + 1 return true end,
}
local page = ""
player.set_inventory_formspec = function(_, form) page = form end
inventory_plus = {
	set_inventory_formspec = function(target, form) target:set_inventory_formspec(form) end,
	get_formspec = function(_, name) return "page:" .. name end,
}
dofile("mods/world/bc_city/life/residents.lua")(city)
dofile("mods/world/bc_city/ui/interface.lua")(city)

-- The village screen opened from the phone is a phone page leading back to it.
inventory_plus.open_city_menu(player)
assert(page:find(";main;Back to menu]", 1, true), "the village page needs a menu button")
page, allowed = "", true
receive_fields(player, "", {night = true})
assert(time_changes == 1 and page:find(";main;", 1, true),
	"the village buttons must work inside the phone")
receive_fields(player, "", {quit = true})
assert(page == "page:main", "closing the phone returns to its home screen")
receive_fields(player, "", {night = true})
assert(time_changes == 1, "the buttons only count while the village page is open")
time_changes, allowed = 0, false

receive_fields(player, "bc_city:menu", {day = true, rain = true})
assert(time_changes == 0 and weather_changes == 0,
	"unauthorized formspec submissions must not change world settings")
allowed = true
receive_fields(player, "bc_city:menu", {night = true, sunny = true})
assert(time_changes == 1 and weather_changes == 1,
	"authorized players must still be able to change world settings")

protected = true
globalstep(0.2)
assert(opened == 0, "protected doors must not open automatically")
protected, upper_protected = false, true
globalstep(0.2)
assert(opened == 0, "doors with a protected upper half must not open automatically")
upper_protected = false
protected, owner = false, "owner"
globalstep(0.2)
assert(opened == 0, "owned doors must not open automatically")
owner, legacy_owner = "", "owner"
globalstep(0.2)
assert(opened == 0, "legacy owned doors must not open automatically")
legacy_owner = ""
globalstep(0.2)
assert(opened == 1, "unprotected doors must still open automatically")
players[1], protected = nil, true
globalstep(0.2)
assert(closed == 0, "doors protected after opening must not close automatically")
protected, door_open, players[1] = false, false, player
globalstep(0.2)
players[1] = nil
globalstep(0.2)
assert(closed == 1, "unprotected automatic doors must still close")
print("City access checks passed")