local path = core.get_modpath("city")
local storage = core.get_mod_storage()
local S = core.get_translator("city")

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
}

local saved = core.deserialize(storage:get_string("city"))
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
				site.traffic = type(site.traffic) == "table" and site.traffic or {}
				city.sites[#city.sites + 1] = site
			end
		end
	elseif valid_site(saved) then
		saved.id = 1
		saved.blocks = {saved.origin}
		saved.traffic = {}
		city.sites[1] = saved
	end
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
	storage:set_string("city", core.serialize({sites = city.sites}))
	storage:set_string("bonds", core.serialize(city.bonds))
end

function city.log(level, message)
	core.log(level, "[city] " .. message)
end

dofile(path .. "/layout.lua")(city)
dofile(path .. "/environment.lua")(city)
dofile(path .. "/residents.lua")(city)
dofile(path .. "/town.lua")(city)
dofile(path .. "/interface.lua")(city)
