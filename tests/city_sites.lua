-- Run from the repository root with: lua tests/city_sites.lua
local function V(x, y, z) return {x = x, y = y, z = z} end
local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copy(item) end
	return result
end

local serialized = {}
local storage_data = {}
local messages = {}
local commands = {}
local real_dofile = dofile
local player_pos = V(1000, 10, 1000)
local player = {
	get_pos = function() return player_pos end,
	set_pos = function(_, pos) player_pos = pos end,
	set_velocity = function() end,
}

vector = {new = V}
bc_core = {vehicle_textures = function() return {} end}
core = {
	get_modpath = function() return "mods/world/bc_city" end,
	get_translator = function() return function(message) return message end end,
	get_mod_storage = function()
		return {
			get_string = function(_, key) return storage_data[key] or "" end,
			set_string = function(_, key, value) storage_data[key] = value end,
		}
	end,
	serialize = function(value)
		serialized[#serialized + 1] = copy(value)
		return tostring(#serialized)
	end,
	deserialize = function(value) return copy(serialized[tonumber(value)]) end,
	log = function() end,
	register_chatcommand = function(name, def) commands[name] = def end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	register_entity = function() end,
	registered_entities = {},
	registered_items = {},
	get_player_by_name = function() return player end,
	chat_send_player = function(_, message) messages[#messages + 1] = message end,
	emerge_area = function(_, _, callback) callback(nil, nil, 0) end,
	after = function(delay, callback) if delay == 0 then callback() end end,
	get_objects_inside_radius = function() return {} end,
	add_entity = function() return {} end,
}

local function load_city()
	dofile = function(path)
		if path == "mods/world/bc_city/world/town.lua" or path == "mods/world/bc_city/world/world_state.lua"
				or path == "mods/world/bc_city/world/households.lua" then
			return real_dofile(path)
		end
		return function() end
	end
	real_dofile("mods/world/bc_city/init.lua")
	dofile = real_dofile
	local city = blockcolor_city
	city.terrain_padding = 8
	city.terrain_clearance = 128
	city.get_ground_level = function(_, _, y) return y end
	city.build_environment = function() end
	city.build_house = function() end
	city.furnish_public = function() end
	city.decorate_public = function() end
	city.put = function() end
	city.put_letters = function() end
	city.at = function(h, x, d, y) return V(h.x + x, h.y + (y or 0), h.z + d) end
	return city
end

storage_data.city = core.serialize({
	island_world = true,
	sites = {{
		id = 5,
		origin = V(-90, 10, -88),
		houses = {{}},
		plot_width = 180,
		plot_depth = 176,
		rural_homes = {{x = 500, z = 500, width = 12, depth = 10}},
	}},
})
local city = load_city()

local requested
local command_city = {
	S = city.S,
	create = function(_, pos, options)
		requested = {pos = pos, options = options}
		return true
	end,
}
local allowed = false
core.is_singleplayer = function() return false end
core.check_player_privs = function() return allowed end
bc_core.gui_base = function() return "" end
bc_core.gui_panel_color, bc_core.gui_accent_color = "#000", "#fff"
core.register_craftitem = function() end
core.register_on_player_receive_fields = function() end
core.get_timeofday = function() return 0.3 end
core.formspec_escape = function(value) return value end
core.show_formspec = function() end
player.get_inventory = function()
	return {contains_item = function() return true end}
end
real_dofile("mods/world/bc_city/ui/interface.lua")(command_city)
assert(not commands.city.func("guest", "create") and not requested,
	"multiplayer users without the server privilege must not create cities")
allowed = true
assert(commands.city.func("admin", "create") and requested.options.additional,
	"server administrators must use the explicit additional-city flow")
assert(requested.pos == player_pos,
	"additional cities must be centered on the caller's current position")

local built = 0
city.can_build_at = function(origin) return origin.x ~= 3000 end
local build_site = city.build_site
city.build_site = function(...)
	built = built + 1
	return build_site(...)
end

assert(not city.create("admin", V(0, 10, 0), {additional = true}),
	"additional cities must not overlap existing city sites")
assert(not city.create("admin", V(506, 10, 505), {additional = true}),
	"additional cities must not overlap existing rural homes")
assert(city.create("admin", V(3090, 10, 3088), {additional = true}))
assert(#city.sites == 1 and built == 0,
	"protected or non-natural locations must reject additional cities")

player_pos = V(1, 2, 3)
assert(city.create("admin", V(1000, 10, 1000), {additional = true}))
assert(city.create("admin", V(2000, 10, 2000), {additional = true}))
assert(#city.sites == 3 and city.sites[2].id == 6 and city.sites[3].id == 7,
	"additional cities must receive unique IDs")
assert(city.sites[2].origin.x == 910 and city.sites[2].origin.z == 912,
	"additional cities must be centered on the requested position")
assert(city.sites[2].rural_enabled == false and city.sites[2].rural_homes == nil,
	"additional cities must not build unchecked rural areas")
assert(player_pos.x == 1 and player_pos.y == 2 and player_pos.z == 3,
	"manually requested additional cities must not teleport the caller")

city = load_city()
assert(#city.sites == 3 and city.sites[2].id == 6 and city.sites[3].id == 7,
	"additional city sites and IDs must persist across reloads")
assert(city.sites[2].rural_enabled == false,
	"additional city rural settings must persist across reloads")
print("City site creation checks passed")
