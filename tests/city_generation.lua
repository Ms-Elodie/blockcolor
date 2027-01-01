-- Run from the repository root with: lua tests/city_generation.lua
local function V(x, y, z)
	return {x = x, y = y, z = z}
end

vector = {new = V}

local node_names = {
	"air",
	"bc_color:black",
	"bc_color:blue",
	"bc_color:green",
	"bc_color:orange",
	"bc_color:red",
	"bc_color:white",
	"bc_color:yellow",
	"bc_comboblock:slab_orange_onc_slab_orange",
	"bc_comboblock:slab_green_onc_slab_orange",
	"bc_comboblock:slab_yellow_onc_slab_yellow",
	"bc_comboblock:slab_black_onc_slab_black",
	"bc_comboblock:slab_white_onc_slab_orange",
	"bc_comboblock:slab_white_onc_slab_white",
	"bc_comboblock:slab_blue_onc_slab_blue",
	"bc_stairs:stair_white",
	"bc_trees:big_green",
	"bc_trees:normal_red",
	"bc_trees:small_yellow",
	"bc_trees:big_blue",
	"bc_trees:normal_pink",
	"bc_trees:normal_black",
	"bc_trees:small_white",
	"bc_water:blue_water_source",
	"bc_water:blue_water_flowing",
	"bc_water:red_water_source",
	"bc_water:red_water_flowing",
	"default:stone",
	"player:building_block",
}
local content_ids = {}
for index, name in ipairs(node_names) do
	content_ids[name] = index
end

local sampled_content_id = content_ids["bc_comboblock:slab_green_onc_slab_orange"]
local protected = false
core = {
	registered_nodes = {
		air = {walkable = false},
		["bc_color:black"] = {walkable = true},
		["bc_color:blue"] = {walkable = true},
		["bc_color:green"] = {walkable = true},
		["bc_color:orange"] = {walkable = true},
		["bc_color:red"] = {walkable = true},
		["bc_color:white"] = {walkable = true},
		["bc_color:yellow"] = {walkable = true},
		["bc_comboblock:slab_orange_onc_slab_orange"] = {walkable = true},
		["bc_comboblock:slab_green_onc_slab_orange"] = {walkable = true},
		["bc_comboblock:slab_yellow_onc_slab_yellow"] = {walkable = true},
		["bc_comboblock:slab_black_onc_slab_black"] = {walkable = true},
		["bc_comboblock:slab_white_onc_slab_orange"] = {walkable = true},
		["bc_comboblock:slab_white_onc_slab_white"] = {walkable = true},
		["bc_comboblock:slab_blue_onc_slab_blue"] = {walkable = true},
		["bc_stairs:stair_white"] = {walkable = true},
		["bc_trees:big_green"] = {walkable = true},
		["bc_trees:normal_red"] = {walkable = true},
		["bc_trees:small_yellow"] = {walkable = true},
		["bc_trees:big_blue"] = {walkable = true},
		["bc_trees:normal_pink"] = {walkable = true},
		["bc_trees:normal_black"] = {walkable = true},
		["bc_trees:small_white"] = {walkable = true},
		["bc_water:blue_water_source"] = {walkable = false, groups = {water = 3}},
		["bc_water:blue_water_flowing"] = {walkable = false, groups = {water = 3}},
		["bc_water:red_water_source"] = {walkable = false, groups = {water = 3}},
		["bc_water:red_water_flowing"] = {walkable = false, groups = {water = 3}},
		["default:stone"] = {walkable = true, groups = {stone = 1}},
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
dofile("mods/bc_city/environment.lua")(city)

local origin = V(0, 9, 0)
for _, name in ipairs(node_names) do
	if name ~= "air" and name ~= "default:stone"
			and name ~= "player:building_block" then
		sampled_content_id = content_ids[name]
		assert(city.can_build_at(origin, "player"),
			name .. " must allow automatic city generation")
	end
end

sampled_content_id = content_ids["default:stone"]
assert(not city.can_build_at(origin, "player"),
	"Minetest terrain must not be used for automatic city generation")

sampled_content_id = content_ids["bc_color:black"]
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
