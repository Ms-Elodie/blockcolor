-- Run from the repository root with: lua tests/island_worldgen.lua
local callbacks = {}
local content_ids = {
	air = 0,
	["bc_bicolor:slab_yellow_onc_slab_yellow"] = 1,
	["bc_color:green"] = 2,
	["bc_color:black"] = 3,
	["bc_water:blue_water_source"] = 4,
	["bc_color:white"] = 5,
	["bc_color:orange"] = 6,
}

local minp, maxp
local data
local voxelmanip = {
	get_data = function() return data end,
	set_data = function(_, updated) data = updated end,
	write_to_map = function() end,
}

minetest = {
	CONTENT_AIR = 0,
	registered_nodes = {},
	register_alias = function() end,
	register_biome = function() end,
	register_decoration = function() end,
	register_on_mods_loaded = function(callback)
		callbacks.mods_loaded = callback
	end,
	register_on_generated = function(callback)
		callbacks.generated = callback
	end,
	get_mapgen_setting = function(name)
		if name == "mg_name" then return "flat" end
		if name == "water_level" then return "1" end
	end,
	get_content_id = function(name) return content_ids[name] end,
	get_mapgen_object = function(name)
		if name == "voxelmanip" then return voxelmanip, minp, maxp end
	end,
}

VoxelArea = {
	new = function(_, bounds)
		local size_x = bounds.MaxEdge.x - bounds.MinEdge.x + 1
		local size_z = bounds.MaxEdge.z - bounds.MinEdge.z + 1
		return {
			index = function(_, x, y, z)
				return 1 + (x - bounds.MinEdge.x)
					+ size_x * ((z - bounds.MinEdge.z)
						+ size_z * (y - bounds.MinEdge.y))
			end,
		}
	end,
}

bc_core = {}
dofile("mods/base/bc_core/mapgen.lua")
assert(not bc_core.island_worldgen_enabled,
	"island mapgen should remain disabled until a world opts in")
callbacks.mods_loaded()

local function surface_at(x, z)
	local chunk_x = math.floor(x / 16) * 16
	local chunk_z = math.floor(z / 16) * 16
	minp = {x = chunk_x, y = -20, z = chunk_z}
	maxp = {x = chunk_x + 15, y = 30, z = chunk_z + 15}
	data = {}
	callbacks.generated(minp, maxp)

	local area = VoxelArea:new({MinEdge = minp, MaxEdge = maxp})
	for y = maxp.y, minp.y, -1 do
		local node = data[area:index(x, y, z)]
		if node and node ~= content_ids.air then return y end
	end
end

assert(surface_at(0, 0) == nil,
	"unmarked worlds should keep their existing mapgen terrain")
bc_core.island_worldgen_enabled = true

local center_height = surface_at(0, 0)
local plateau_height = surface_at(120, 100)
local slope_height = surface_at(200, 0)

assert(center_height == 19, "island center should have the fixed plateau height")
assert(plateau_height == center_height,
	"the full starting city footprint should remain level")
assert(slope_height < center_height and slope_height > 7,
	"the island should slope naturally beyond the city plateau")

-- A palm stands on the shore: leaves over an orange trunk.
local crown = surface_at(222, 35)
local area = VoxelArea:new({MinEdge = minp, MaxEdge = maxp})
assert(data[area:index(222, crown, 35)] == content_ids["bc_color:green"]
	and data[area:index(222, crown - 2, 35)] == content_ids["bc_color:orange"],
	"palms grow around the island")

print("flat starting island terrain validation passed")
