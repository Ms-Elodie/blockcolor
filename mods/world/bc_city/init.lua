local path = core.get_modpath("bc_city")
local storage = core.get_mod_storage()
local S = core.get_translator("bc_city")

local city = {
	V = vector.new,
	S = S,
	sites = {},
	bonds = {},
	selected = {},
	target = {},
	building = false,
	width = 56,
	depth = 48,
	plot_width = 180,
	plot_depth = 176,
	player_lot = {x = 152, z = 4, width = 28, depth = 28},
	neighborhood_offsets = {
		{x = 0, z = 0},
		{x = 64, z = 0},
		{x = 0, z = 56},
		{x = 64, z = 56},
	},
}

function city.can_change_world_settings(player)
	if not player or not player:is_player() then return false end
	return core.is_singleplayer()
		or core.check_player_privs(player:get_player_name(), {server = true})
end

function city.put_letters(pos, text, color, direction)
	direction = direction or 1
	for index = 1, #text do
		local letter = text:sub(index, index)
		if letter ~= " " then
			city.put(vector.new(pos.x + (index - 1) * direction, pos.y, pos.z),
				"bc_letters:" .. letter:lower() .. "_" .. color)
		end
	end
end

local load_city_state = dofile(path .. "/world/world_state.lua")
local saved, island_world = load_city_state(
	storage,
	core.deserialize,
	core.serialize)
local function valid_site(site)
	return type(site) == "table"
		and type(site.origin) == "table"
		and type(site.origin.x) == "number"
		and type(site.origin.y) == "number"
		and type(site.origin.z) == "number"
		and type(site.houses) == "table"
		and type(site.houses[1]) == "table"
end
if type(saved) == "table" then
	if type(saved.sites) == "table" then
		for _, site in ipairs(saved.sites) do
			if valid_site(site) then
				site.id = tonumber(site.id) or (#city.sites + 1)
				site.blocks = type(site.blocks) == "table" and site.blocks or {site.origin}
				city.sites[#city.sites + 1] = site
			end
		end
	elseif valid_site(saved) then
		saved.id = 1
		saved.blocks = {saved.origin}
		city.sites[1] = saved
	end
end
city.island_world = island_world
bc_core.island_worldgen_enabled = city.island_world
if city.island_world then
	city.player_lot = {x = 128, z = 148, width = 28, depth = 28}
	city.neighborhood_offsets = {
		{x = 0, z = 90},
		{x = 60, z = 90},
		{x = 0, z = 131},
		{x = 60, z = 131},
	}
end
local saved_bonds = core.deserialize(storage:get_string("bonds"))
if type(saved_bonds) == "table" then
	for key, value in pairs(saved_bonds) do
		if type(key) == "string" and type(value) == "number" then
			city.bonds[key] = value
		end
	end
end

function city.save()
	storage:set_string("city", core.serialize({
		sites = city.sites,
		island_world = city.island_world,
	}))
	storage:set_string("bonds", core.serialize(city.bonds))
end

function city.log(level, message)
	core.log(level, "[city] " .. message)
end

dofile(path .. "/world/layout.lua")(city)
dofile(path .. "/world/environment.lua")(city)
dofile(path .. "/world/forest.lua")(city)
dofile(path .. "/world/mountain.lua")(city)
dofile(path .. "/life/dialogue.lua")(city)
dofile(path .. "/life/walking.lua")(city)
dofile(path .. "/life/residents.lua")(city)
dofile(path .. "/life/schedule.lua")(city)
dofile(path .. "/life/friends.lua")(city)
dofile(path .. "/life/uniforms.lua")(city)
dofile(path .. "/world/lights.lua")(city)
dofile(path .. "/traffic/driving.lua")(city)
dofile(path .. "/traffic/roads.lua")(city)
dofile(path .. "/traffic/blocks.lua")(city)
dofile(path .. "/world/town.lua")(city)
city.storage = storage

-- The town where players first appear is BlockCity.
function bc_core.in_first_town(pos)
	local site = city.sites[1]
	if not site then return false end
	local dx, dz = pos.x - site.origin.x, pos.z - site.origin.z
	return dx >= 0 and dx < city.plot_width and dz >= 0 and dz < city.plot_depth
end

dofile(path .. "/life/dialogue_editor.lua")(city)
dofile(path .. "/life/phonebook.lua")(city)
dofile(path .. "/life/ambience.lua")(city)
dofile(path .. "/ui/interface.lua")(city)

blockcolor_city = city
