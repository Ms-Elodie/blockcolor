--
-- Aliases for map generators
--

minetest.register_alias("mapgen_stone", "bc_color:black")

minetest.register_alias("mapgen_dirt", "bc_comboblock:slab_orange_onc_slab_orange")

minetest.register_alias("mapgen_dirt_with_grass", "bc_comboblock:slab_green_onc_slab_orange")

minetest.register_alias("mapgen_sand", "bc_comboblock:slab_yellow_onc_slab_yellow")

minetest.register_alias("mapgen_water_source", "bc_water:blue_water_source")

minetest.register_alias("mapgen_river_water_source", "bc_water:blue_water_source")

minetest.register_alias("mapgen_lava_source", "bc_water:red_water_source")

minetest.register_alias("mapgen_gravel", "bc_comboblock:slab_black_onc_slab_black")

minetest.register_alias("mapgen_desert_stone", "bc_comboblock:slab_black_onc_slab_black")

minetest.register_alias("mapgen_desert_sand", "bc_comboblock:slab_yellow_onc_slab_yellow")

minetest.register_alias("mapgen_dirt_with_snow", "bc_comboblock:slab_white_onc_slab_orange")

minetest.register_alias("mapgen_snowblock", "bc_comboblock:slab_white_onc_slab_white")

minetest.register_alias("mapgen_snow", "bc_comboblock:slab_white_onc_slab_white")

minetest.register_alias("mapgen_ice", "bc_comboblock:slab_blue_onc_slab_blue")

minetest.register_alias("mapgen_sandstone", "bc_comboblock:slab_orange_onc_slab_orange")

-- Flora

minetest.register_alias("mapgen_tree", "bc_color:orange")
minetest.register_alias("mapgen_leaves", "bc_color:green")
minetest.register_alias("mapgen_apple", "bc_color:red")
minetest.register_alias("mapgen_jungletree", "bc_color:orange")
minetest.register_alias("mapgen_jungleleaves", "bc_color:green")
minetest.register_alias("mapgen_junglegrass", "bc_color:green")
minetest.register_alias("mapgen_pine_tree", "bc_color:orange")
minetest.register_alias("mapgen_pine_needles", "bc_color:green")

-- Dungeons

minetest.register_alias("mapgen_cobble", "bc_color:black")
minetest.register_alias("mapgen_stair_cobble", "bc_stairs:stair_white")
minetest.register_alias("mapgen_mossycobble", "bc_color:white")
minetest.register_alias("mapgen_stair_desert_stone", "bc_stairs:stair_white")
minetest.register_alias("mapgen_sandstonebrick", "bc_color:orange")
minetest.register_alias("mapgen_stair_sandstone_block", "bc_stairs:stair_white")

--
-- Register biomes
--

-- All mapgens except mgv6

local function register_biomes(upper_limit)
	-- White Biome (Cold)

	minetest.register_biome({
		name = "white",
		node_top = "bc_comboblock:slab_white_onc_slab_orange",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_orange_onc_slab_orange",
		depth_filler = 1,
		node_stone = "bc_comboblock:slab_black_onc_slab_black",
		--node_water_top = "",
		--depth_water_top = ,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = 5,
		y_max = upper_limit,
		heat_point = 20,
		humidity_point = 35,
	})

	minetest.register_biome({
		name = "white_ocean",
		--node_dust = "",
		node_top = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_filler = 3,
		node_stone = "bc_comboblock:slab_black_onc_slab_black",
		node_water_top = "bc_water:blue_water_source",
		depth_water_top = 10,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = -112,
		y_max = 4,
		heat_point = 20,
		humidity_point = 35,
	})

	-- Green Biome (Neutral)

	minetest.register_biome({
		name = "green",
		--node_dust = "",
		node_top = "bc_comboblock:slab_green_onc_slab_orange",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_orange_onc_slab_orange",
		depth_filler = 1,
		node_stone = "bc_comboblock:slab_black_onc_slab_black",
		--node_water_top = "",
		--depth_water_top = ,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = 6,
		y_max = upper_limit,
		heat_point = 50,
		humidity_point = 35,
	})

	minetest.register_biome({
		name = "green_ocean",
		--node_dust = "",
		node_top = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_filler = 3,
		node_stone = "bc_comboblock:slab_black_onc_slab_black",
		node_water_top = "bc_water:blue_water_source",
		depth_water_top = 10,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = -112,
		y_max = 4,
		heat_point = 50,
		humidity_point = 35,
	})

	-- Yellow Biome (Hot)

	minetest.register_biome({
		name = "yellow",
		--node_dust = "",
		node_top = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_filler = 1,
		node_stone = "bc_comboblock:slab_orange_onc_slab_orange",
		--node_water_top = "" ,
		--depth_water_top = ,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = 5,
		y_max = upper_limit,
		heat_point = 92,
		humidity_point = 16,
	})

	minetest.register_biome({
		name = "yellow_ocean",
		--node_dust = "",
		node_top = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_top = 1,
		node_filler = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_filler = 3,
		node_stone = "bc_comboblock:slab_orange_onc_slab_orange",
		node_water_top = "bc_water:blue_water_source",
		depth_water_top = 10,
		--node_water = "",
		--node_river_water = "",
		node_riverbed = "bc_comboblock:slab_yellow_onc_slab_yellow",
		depth_riverbed = 2,
		y_min = -112,
		y_max = 4,
		heat_point = 92,
		humidity_point = 16,
	})
end


local function register_decorations()
	-- Green Biome (Neutral)

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_green_onc_slab_orange" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "green" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:big_green",

	})

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_green_onc_slab_orange" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "green" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:normal_red",

	})

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_green_onc_slab_orange" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "green" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:small_yellow",

	})

	-- White Biome (Cold)

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_white_onc_slab_orange" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "white" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:big_blue",

	})

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_white_onc_slab_orange" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "white" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:normal_pink",

	})

	-- Yellow Biome (Hot)

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_yellow_onc_slab_yellow" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "yellow" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:normal_black",
	})

	minetest.register_decoration({
		deco_type = "simple",
		place_on = { "bc_comboblock:slab_yellow_onc_slab_yellow" },
		sidelen = 16,
		noise_params = {
			offset = 0,
			scale = 0.002,
			spread = { x = 250, y = 250, z = 250 },
			seed = 2,
			octaves = 3,
			persist = 0.66
		},
		biomes = { "yellow" },
		y_min = 1,
		y_max = 31000,
		decoration = "bc_trees:small_white",

	})
end

--
-- Detect mapgen, flags and parameters to select functions
--

-- Get setting or default
local mgv7_spflags = minetest.get_mapgen_setting("mgv7_spflags") or
	"mountains, ridges, nofloatlands"
local captures_float = string.match(mgv7_spflags, "floatlands")
local captures_nofloat = string.match(mgv7_spflags, "nofloatlands")

local mgv7_floatland_level = minetest.get_mapgen_setting("mgv7_floatland_level") or 1280
local mgv7_shadow_limit = minetest.get_mapgen_setting("mgv7_shadow_limit") or 1024

local mg_name = minetest.get_mapgen_setting("mg_name")

if mg_name == "v7" and captures_float == "floatlands" and
	captures_nofloat ~= "nofloatlands" then
	-- Mgv7 with floatlands
	register_biomes(mgv7_shadow_limit - 1)
	--register_floatland_biomes(mgv7_floatland_level, mgv7_shadow_limit)
	register_decorations()
else
	register_biomes(31000)
	register_decorations()
end

local water_level = tonumber(minetest.get_mapgen_setting("water_level")) or 1
local sea_floor = water_level - 12
local city_flat_radius = 160
local air = minetest.CONTENT_AIR
local island_nodes
local islands = {
	{x = 0, z = 0, radius = 300, shore = 64, peak = 18, drop = 12, main = true},
	{x = 340, z = 0, radius = 30, shore = 12, peak = 12, drop = 8},
	{x = -340, z = 0, radius = 30, shore = 12, peak = 12, drop = 8},
	{x = 34, z = -340, radius = 30, shore = 12, peak = 12, drop = 8},
	{x = 34, z = 340, radius = 30, shore = 12, peak = 12, drop = 8},
}

bc_core.island_worldgen_enabled = false
minetest.register_on_mods_loaded(function()
	island_nodes = {
		beach = minetest.get_content_id("bc_comboblock:slab_yellow_onc_slab_yellow"),
		grass = minetest.get_content_id("bc_color:green"),
		rock = minetest.get_content_id("bc_color:black"),
		water = minetest.get_content_id("bc_water:blue_water_source"),
		road = minetest.get_content_id("bc_color:black"),
		road_edge = minetest.get_content_id("bc_color:white"),
	}
end)

minetest.register_on_generated(function(minp, maxp)
	if not bc_core.island_worldgen_enabled or not island_nodes
			or maxp.y < sea_floor - 8 then
		return
	end

	local relevant = false
	for _, island in ipairs(islands) do
		local nearest_x = math.max(island.x - maxp.x, minp.x - island.x, 0)
		local nearest_z = math.max(island.z - maxp.z, minp.z - island.z, 0)
		if math.sqrt(nearest_x * nearest_x + nearest_z * nearest_z) < island.radius then
			relevant = true
			break
		end
	end
	if not relevant then
		return
	end

	local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
	if not vm then return end
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local changed = false
	for x = math.max(minp.x, emin.x), math.min(maxp.x, emax.x) do
		for z = math.max(minp.z, emin.z), math.min(maxp.z, emax.z) do
			local top, grassy = nil, false
			for _, island in ipairs(islands) do
				local dx, dz = x - island.x, z - island.z
				local radius = math.sqrt(dx * dx + dz * dz)
				local inner_radius = island.radius - island.shore
				if island.main and radius >= inner_radius then
					top = sea_floor
				elseif not island.main and radius < island.radius then
					local progress = math.max(0, (radius - inner_radius) / island.shore)
					progress = progress * progress * (3 - 2 * progress)
					local noise = 2 * math.sin(x * 0.02) + 2 * math.cos(z * 0.02)
					local candidate = math.floor(water_level
						+ island.peak * (1 - progress)
						- island.drop * progress + noise * (1 - progress))
					if not top or candidate > top then
						top = candidate
						grassy = candidate > water_level + 4
					end
				elseif island.main and radius < island.radius then
					local progress = math.max(0, math.min(1,
						(radius - city_flat_radius)
							/ (inner_radius - city_flat_radius)))
					progress = progress * progress * (3 - 2 * progress)
					local noise = 2 * math.sin(x * 0.02) + 2 * math.cos(z * 0.02)
					local candidate = math.floor(water_level + 18
						- 12 * progress + noise * progress * (1 - progress))
					if not top or candidate > top then
						top = candidate
						grassy = candidate > water_level + 4
					end
				end
			end
			if top then
				for y = minp.y, maxp.y do
					local index = area:index(x, y, z)
					local content
					if y <= top then
						if y >= top - 2 then
							content = grassy and island_nodes.grass or island_nodes.beach
						elseif y >= sea_floor - 8 then
							content = island_nodes.rock
						end
					elseif y <= water_level then
						content = island_nodes.water
					else
						content = air
					end

					if content and data[index] ~= content then
						data[index] = content
						changed = true
					end
				end
			end
		end
	end

	for x = math.max(minp.x, emin.x), math.min(maxp.x, emax.x) do
		for z = math.max(minp.z, emin.z), math.min(maxp.z, emax.z) do
			local bridge_offset, bridge_axis
			if math.abs(z) <= 3 and math.abs(x) >= 268 and math.abs(x) <= 316 then
				bridge_offset, bridge_axis = math.abs(z), "x"
			elseif math.abs(x - 34) <= 3
					and math.abs(z) >= 268 and math.abs(z) <= 316 then
				bridge_offset, bridge_axis = math.abs(x - 34), "z"
			end
			if bridge_offset then
				for y = math.max(minp.y, water_level - 12),
						math.min(maxp.y, water_level + 3) do
					local index = area:index(x, y, z)
					local content
					if y == water_level + 2 then
						content = bridge_offset == 3 and island_nodes.road_edge
							or island_nodes.road
					elseif y == water_level + 3 and bridge_offset == 3 then
						content = island_nodes.road_edge
					elseif bridge_offset == 3 and y <= water_level + 1
							and math.abs((bridge_axis == "x" and x or z) % 8) <= 1 then
						content = island_nodes.rock
					end
					if content and data[index] ~= content then
						data[index] = content
						changed = true
					end
				end
			end
		end
	end

	if changed then
		vm:set_data(data)
		vm:write_to_map(true)
	end
end)
