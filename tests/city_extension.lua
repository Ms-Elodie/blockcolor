-- Run from the repository root with: lua tests/city_extension.lua
local function V(x, y, z) return {x = x, y = y, z = z} end
vector = {
	new = V,
	distance = function(a, b)
		return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
	end,
}

local surface = function() return 9, "stone" end
local messages, emerges = {}, {}
core = {
	EMERGE_CANCELLED = 0, EMERGE_ERRORED = 3,
	registered_items = {},
	registered_nodes = {
		air = {walkable = false}, stone = {walkable = true},
		water = {walkable = false, liquidtype = "source"},
	},
	get_node = function(p)
		local height, name = surface(p.x, p.z)
		return {name = p.y <= height and name or "air"}
	end,
	get_mapgen_setting = function() return "0" end,
	chat_send_player = function(_, message) messages[#messages + 1] = message end,
	log = function() end,
	after = function(_, fn) fn() end,
	emerge_area = function(minp, maxp, callback)
		emerges[#emerges + 1] = {minp = minp, maxp = maxp}
		callback(nil, 1, 0)
	end,
	get_player_by_name = function() return nil end,
	register_on_joinplayer = function() end,
	register_entity = function() end,
}

local city = {
	V = V, S = function(s) return s end, width = 56, depth = 48,
	sites = {}, log = function() end,
}
dofile("mods/city/environment.lua")(city)
dofile("mods/city/town.lua")(city)
local anchor = V(0, 10, 0)
local site = {id = 1, origin = anchor, blocks = {anchor}, houses = {}}
local blocks = {{site = site, origin = anchor}}
local east = V(64, 10, 0)

assert(city.extension_terrain_valid(east, blocks, 8), "flat terrain must be valid")
surface = function(x) return x < 90 and 100 or 9, "stone" end
assert(city.extension_terrain_valid(east, blocks, 8), "old shaped terrain must be ignored")
surface = function() return 18, "stone" end
assert(not city.extension_terrain_valid(east, blocks, 8), "high ground must be rejected")
surface = function() return 0, "stone" end
assert(not city.extension_terrain_valid(east, blocks, 8), "missing low ground must be rejected")
surface = function() return 9, "water" end
assert(not city.extension_terrain_valid(east, blocks, 8), "liquid must be rejected")
surface = function() return 520, "ignore" end
assert(not city.extension_terrain_valid(east, blocks, 8), "unloaded terrain must be rejected")

local built, expanded
city.build_site = function(origin)
	built = origin
	return {origin = origin, blocks = {origin}}
end
city.extend_site = function(_, origin, source)
	expanded = {origin = origin, anchor = source}
	return true
end
city.get_ground_level = function() return 10 end
local function create(x, y, z)
	city.sites, city.building = {site}, false
	built, expanded, messages, emerges = nil, nil, {}, {}
	assert(city.create("player", V(x + 28, y, z + 24)))
	assert(not city.building)
end

surface = function() return 9, "stone" end
create(64, 10, 0)
assert(expanded and expanded.origin.x == 64 and expanded.anchor == anchor,
	"flat adjacent plot must extend and keep the original road anchor")
assert(#emerges == 2, "candidate must be emerged before sampling")

surface = function(x) return x >= 90 and 30 or 9, "stone" end
create(32, 10, 28)
assert(expanded and expanded.origin.x == 0 and expanded.origin.z == 56,
	"an unsafe nearest candidate must be skipped for another side")

surface = function() return 30, "stone" end
create(64, 10, 0)
assert(built and not expanded and built.x == 64, "unsafe extension must fall back to requested plot")

surface = function() return 9, "stone" end
create(64, 25, 0)
assert(built and not expanded, "a different requested elevation must not attach to the old road")

surface = function() return 30, "stone" end
create(0, 10, 0)
assert(not built and not expanded, "fallback must not overlap an existing plot")
assert(messages[#messages] == "No clear space is available to expand the nearby village.")

local original_emerge = core.emerge_area
core.emerge_area = function(minp, maxp, callback)
	emerges[#emerges + 1] = {minp = minp, maxp = maxp}
	callback(nil, #emerges == 2 and core.EMERGE_ERRORED or 1, 0)
end
surface = function() return 9, "stone" end
create(64, 10, 0)
assert(not built and not expanded and messages[#messages]:find("failed"),
	"failed map emergence must not build")
core.emerge_area = function(_, _, callback) callback(nil, core.EMERGE_CANCELLED, 0) end
create(64, 10, 0)
assert(not built and not expanded and messages[#messages]:find("failed"),
	"failed requested-area emergence must not build")
core.emerge_area = original_emerge

local terrain_writes, road_writes, safe_road_writes = 0, 0, 0
city.width, city.depth = 2, 2
city.sites = {{houses = {
	{x = 0, y = 10, z = 0, width = 1, depth = 1},
	{x = -4, y = 10, z = 21, width = 1, depth = 1},
}}}
city.put = function(pos)
	if pos.x == -4 and pos.y == 10 and pos.z == 21 then road_writes = road_writes + 1 end
	if pos.x == -7 and pos.y == 10 and pos.z == 27 then safe_road_writes = safe_road_writes + 1 end
end
core.CONTENT_AIR = 0
core.get_content_id = function() return 1 end
VoxelArea = {
	new = function()
		return {index = function(_, x, y, z)
			if x == 0 and y == 10 and z == 0 then return "house" end
			return "other"
		end}
	end,
}
core.get_voxel_manip = function()
	local data = setmetatable({}, {
		__index = function() return 0 end,
		__newindex = function(_, key)
			if key == "house" then terrain_writes = terrain_writes + 1 end
		end,
	})
	return {
		read_from_map = function(_, minp, maxp) return minp, maxp end,
		get_data = function() return data end,
		set_data = function() end,
		write_to_map = function() end,
	}
end
city.build_extension_environment(V(0, 10, 0), V(-10, 10, 0))
assert(terrain_writes == 0, "both terrain passes must protect registered houses")
assert(road_writes == 0, "road connections must protect registered houses")
assert(safe_road_writes > 0, "the road connection must still be built")

print("city extension selection and terrain checks passed")
