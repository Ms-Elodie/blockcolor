-- Run from the repository root with: lua tests/city_generation.lua
local function V(x, y, z)
	return {x = x, y = y, z = z}
end

vector = {new = V}

local node_names = {
	"air",
	"color:black",
	"color:orange",
	"comboblock:slab_green_onc_slab_orange",
	"comboblock:slab_white_onc_slab_orange",
	"player:building_block",
}
local content_ids = {}
for index, name in ipairs(node_names) do
	content_ids[name] = index
end

local sampled_content_id = content_ids["comboblock:slab_green_onc_slab_orange"]
local protected = false
core = {
	registered_nodes = {
		air = {walkable = false},
		["color:black"] = {walkable = true},
		["color:orange"] = {walkable = true},
		["comboblock:slab_green_onc_slab_orange"] = {walkable = true},
		["comboblock:slab_white_onc_slab_orange"] = {walkable = true},
		["player:building_block"] = {walkable = true},
	},
	get_content_id = function(name) return content_ids[name] or 999 end,
	get_voxel_manip = function()
		return {
			read_from_map = function(_, minp, maxp) return minp, maxp end,
			get_data = function()
				return setmetatable({}, {
					__index = function() return sampled_content_id end,
				})
			end,
		}
	end,
	is_protected = function() return protected end,
}

VoxelArea = {
	new = function()
		return {index = function() return 1 end}
	end,
}

local city = {
	V = V,
	plot_width = 180,
	plot_depth = 176,
}
dofile("mods/city/environment.lua")(city)

local origin = V(0, 9, 0)
assert(city.can_build_at(origin, "player"),
	"BlockColor mapgen terrain must allow automatic city generation")

sampled_content_id = content_ids["color:black"]
assert(city.can_build_at(origin, "player"),
	"natural BlockColor stone must allow automatic city generation")

sampled_content_id = content_ids["player:building_block"]
assert(not city.can_build_at(origin, "player"),
	"player construction must not be overwritten by city generation")

sampled_content_id = content_ids["air"]
protected = true
assert(not city.can_build_at(origin, "player"),
	"protected areas must reject city generation")

print("automatic city terrain validation passed")
