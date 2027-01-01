-- Run from the repository root with: lua tests/lands_and_prompts.lua
local function v(x, y, z) return {x = x, y = y, z = z} end
vector = {
	offset = function(p, x, y, z) return v(p.x + x, p.y + y, p.z + z) end,
	add = function(a, b) return v(a.x + b.x, a.y + b.y, a.z + b.z) end,
	multiply = function(a, s) return v(a.x * s, a.y * s, a.z * s) end,
	round = function(p) return p end,
	distance = function() return 1 end,
}
table.copy = function(t)
	local copy = {}
	for key, value in pairs(t) do copy[key] = value end
	return copy
end

local biomes, decorations = {}, {}
local steps, joins = {}, {}
local players, ray, node = {}, {}, nil
local function ignore() end
bc_core = {character_texture = function() return "t.png" end}
minetest = {
	register_alias = ignore,
	register_biome = function(def) biomes[def.name] = def end,
	register_decoration = function(def) decorations[#decorations + 1] = def end,
	get_mapgen_setting = function() return "1" end,
	register_on_generated = ignore,
	get_translator = function()
		return function(text, argument) return (text:gsub("@1", argument or "")) end
	end,
	register_on_mods_loaded = ignore,
	register_globalstep = function(step) steps[#steps + 1] = step end,
	register_on_joinplayer = function(join) joins[#joins + 1] = join end,
	register_on_leaveplayer = ignore,
	register_entity = ignore,
	get_connected_players = function() return players end,
	get_timeofday = function() return 0.2 end,
	raycast = function()
		local index = 0
		return function() index = index + 1 return ray[index] end
	end,
	registered_nodes = {
		door = {groups = {door = 1}, on_rightclick = ignore},
		chair = {groups = {seat = 1}},
		stone = {groups = {}},
	},
	get_node_or_nil = function() return node and {name = node} end,
	find_nodes_in_area = function() return {} end,
}

dofile("mods/base/bc_core/mapgen.lua")
for _, colour in ipairs({"green", "white", "yellow", "pink", "orange"}) do
	assert(biomes[colour] and biomes[colour .. "_ocean"], colour .. " country")
	local planted = 0
	for _, decoration in ipairs(decorations) do
		if decoration.biomes[1] == colour then
			assert(decoration.place_on[1] == biomes[colour].node_top,
				"plants grow on the ground of their country")
			planted = planted + 1
		end
	end
	assert(planted >= 2, colour .. " has trees and flowers")
end

dofile("mods/base/bc_core/player.lua")
local prompt
local player = setmetatable({
	get_player_name = function() return "Elodie" end,
	get_player_control = function() return {} end,
	get_pos = function() return v(0, 0, 0) end,
	get_look_dir = function() return v(0, 0, 1) end,
	get_wielded_item = function() return {get_name = function() return "" end} end,
	hud_add = function() return 1 end,
	hud_change = function(_, _, _, text) prompt = text end,
	set_sky = false,
}, {__index = function() return ignore end})
players = {player}
joins[1](player)
local function look(name, pointed)
	node, ray = name, pointed or {{type = "node", under = v(0, 0, 1)}}
	for _, step in ipairs(steps) do step(1) end
	return prompt
end

assert(look("door") == "Right click or tap: Open / close")
assert(look("chair") == "Right click or tap: Sit")
assert(look("stone") == "")
local villager = {type = "object", ref = {get_luaentity = function()
	return {name = "bc_city:resident"}
end}}
assert(look(nil, {villager}) == "Right click or tap: Talk")
assert(look(nil, {}) == "", "the prompt goes away")

local get_node_or_nil, find_nodes = minetest.get_node_or_nil, minetest.find_nodes_in_area
minetest.find_nodes_in_area = function() return {v(1, 0, 0)} end
minetest.get_node_or_nil = function(pos) return {name = pos.x == 1 and "chair" or node} end
assert(look(nil, {}) == "Right click or tap: Sit", "a seat close by")
assert(look("stone") == "", "no seat offered when aiming at something else")
minetest.get_node_or_nil, minetest.find_nodes_in_area = get_node_or_nil, find_nodes

-- Every country has its curiosity, standing on its own ground.
blockcolor_city = nil
local names = {}
minetest.register_on_mods_loaded = ignore
minetest.get_biome_data = function() return {biome = 1} end
minetest.get_biome_name = function() return "pink_ocean" end
dofile("mods/base/bc_core/lands.lua")
for _, country in ipairs(bc_core.countries) do
	local landmark = assert(bc_core.landmarks[country.name], country.name)
	assert(#landmark.data == landmark.size.x * landmark.size.y * landmark.size.z,
		"the schematic of " .. country.name .. " is complete")
end
assert(bc_core.country_at(v(0, 0, 0)) == "pink")
bc_core.island_worldgen_enabled = true
assert(bc_core.country_at(v(0, 0, 0)) == "city")
bc_core.island_worldgen_enabled = false

-- Sleeping: the night passes, and moving gets the player up.
local keys, time, animation, waved = {}, 0.9, nil, 0
bc_core.is_night = function() return time > 0.75 end
player.get_player_control = function() return keys end
player.set_animation = function(_, frames) animation = frames end
player.get_attribute = ignore
minetest.facedir_to_dir = function() return v(0, 0, 1) end
minetest.dir_to_yaw = function() return 0 end
minetest.add_entity = function() return {set_yaw = ignore, remove = ignore} end
minetest.get_objects_inside_radius = function() return {} end
minetest.set_timeofday = function(value) time = value end
minetest.after = ignore
vector.new = function(p) return p end

assert(bc_core.player_sleep(player, v(0, 0, 0), 0))
assert(bc_core.player_attached.Elodie, "a sleeper stays in bed")
assert(look("door") == "", "no prompt while sleeping")
for _ = 1, 4 do
	for _, step in ipairs(steps) do step(1) end
end
assert(time == 0.23, "the night passes")
keys = {jump = true}
for _, step in ipairs(steps) do step(1) end
assert(not bc_core.player_attached.Elodie, "jumping gets up")

keys = {}
local camera
player.set_camera = function(_, view) camera = view.mode end
bc_core.player_sleep(player, v(0, 0, 0), 0)
assert(camera == "third", "seen lying down")
bc_core.player_wake(player)
assert(camera == "first", "back to first person")
blockcolor_city = {wave_back = function() waved = waved + 1 end}
assert(bc_core.player_wave(player))
assert(waved == 1, "the villagers are told")

-- A seat can be taken with something in hand.
vector.new = function(x, y, z) return y and v(x, y, z) or x end
vector.equals = function() return false end
bc_core.player_interact_seat(player, {is_empty = function() return false end},
	v(0, 0, 0), {name = "bc_furniture:chair_red", param2 = 0})
assert(bc_core.player_attached.Elodie, "sitting down with something in hand")
assert(camera == "third", "seen sitting")
player.get_attribute = function() return "third" end
bc_core.player_stand_up(player)
assert(camera == "third", "third person chosen on the phone stays")

-- A bench has two places, shared with the villagers.
minetest.get_objects_inside_radius = function() return {} end
local bench = {name = "bc_home_furniture:benchorange", param2 = 0}
local first = bc_core.free_seat(v(0, 0, 0), bench, 0.95, v(0, 0, 0))
local second = bc_core.free_seat(v(0, 0, 0), bench, 0.95, v(1, 0, 0))
assert(first.x == 0 and second.x == 1, "the nearest end is taken")
bc_core.player_interact_seat(player, nil, v(0, 0, 0), bench)
assert(bc_core.player_attached.Elodie, "the player sits on a bench")
assert(bc_core.free_seat(v(0, 0, 0), bench, 0.95, v(0, 0, 0)).x == 1,
	"the other place stays free")
local sitting = {name = "bc_city:resident", started = true, task = {action = "sit"}}
minetest.get_objects_inside_radius = function()
	return {{get_luaentity = function() return sitting end,
		get_pos = function() return second end}}
end
assert(not bc_core.free_seat(v(0, 0, 0), bench, 0.95, v(0, 0, 0)), "the bench is full")

print("lands_and_prompts: ok")
