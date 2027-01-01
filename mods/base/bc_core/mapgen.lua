-- The lands of BlockColor: one country per colour, and the city island.

-- A ground block: a top colour over a bottom colour.
local function ground(top, bottom)
	return "bc_bicolor:slab_" .. top .. "_onc_slab_" .. (bottom or top)
end

-- The nodes the map generators of the engine ask for.
local mapgen_nodes = {
	stone = "bc_color:black",
	dirt = ground("orange"),
	dirt_with_grass = ground("green", "orange"),
	dirt_with_snow = ground("white", "orange"),
	sand = ground("yellow"),
	desert_sand = ground("yellow"),
	desert_stone = ground("black"),
	gravel = ground("black"),
	sandstone = ground("orange"),
	snow = ground("white"),
	snowblock = ground("white"),
	ice = ground("blue"),
	water_source = "bc_water:blue_water_source",
	river_water_source = "bc_water:blue_water_source",
	lava_source = "bc_water:red_water_source",
	tree = "bc_color:orange",
	jungletree = "bc_color:orange",
	pine_tree = "bc_color:orange",
	leaves = "bc_color:green",
	jungleleaves = "bc_color:green",
	junglegrass = "bc_color:green",
	pine_needles = "bc_color:green",
	apple = "bc_color:red",
	cobble = "bc_color:black",
	mossycobble = "bc_color:white",
	sandstonebrick = "bc_color:orange",
	stair_cobble = "bc_stairs:stair_white",
	stair_desert_stone = "bc_stairs:stair_white",
	stair_sandstone_block = "bc_stairs:stair_white",
}
for name, node in pairs(mapgen_nodes) do
	minetest.register_alias("mapgen_" .. name, node)
end

-- heat and humidity decide where each country appears.
local countries = {
	{name = "green", heat = 50, humidity = 45, top = ground("green", "orange"),
		trees = {"big_green", "normal_red", "small_yellow"},
		flowers = {"red", "yellow", "blue"}},
	{name = "white", heat = 15, humidity = 40, top = ground("white", "orange"),
		trees = {"big_blue", "normal_blue", "small_white"},
		flowers = {"blue", "pink"}},
	{name = "yellow", heat = 85, humidity = 15, top = ground("yellow"),
		filler = ground("yellow"), stone = ground("orange"),
		trees = {"big_cactus_green"}, flowers = {"orange"}, rare = true},
	{name = "pink", heat = 45, humidity = 85, top = ground("pink", "orange"),
		trees = {"big_pink", "normal_white", "small_pink"},
		flowers = {"pink", "white", "red"}},
	{name = "orange", heat = 80, humidity = 65, top = ground("orange"),
		trees = {"big_orange", "normal_red", "small_yellow"},
		flowers = {"yellow", "red", "white"}},
}
bc_core.countries = countries

local function register_biome(country, suffix, values)
	values.name = country.name .. suffix
	values.depth_top = 1
	values.node_stone = country.stone or ground("black")
	values.node_riverbed = ground("yellow")
	values.depth_riverbed = 2
	values.heat_point = country.heat
	values.humidity_point = country.humidity
	minetest.register_biome(values)
end

-- On a country: its surface, and how much of it is covered.
local function decorate(country, names, density)
	minetest.register_decoration({
		deco_type = "simple",
		place_on = {country.top},
		biomes = {country.name},
		sidelen = 16,
		fill_ratio = density,
		y_min = 1,
		y_max = 31000,
		decoration = names,
	})
end

for _, country in ipairs(countries) do
	register_biome(country, "", {
		node_top = country.top,
		node_filler = country.filler or ground("orange"),
		depth_filler = 1,
		y_min = 5,
		y_max = 31000,
	})
	register_biome(country, "_ocean", {
		node_top = ground("yellow"),
		node_filler = ground("yellow"),
		depth_filler = 3,
		node_water_top = "bc_water:blue_water_source",
		depth_water_top = 10,
		y_min = -112,
		y_max = 4,
	})
	for _, tree in ipairs(country.trees) do
		decorate(country, "bc_trees:" .. tree, country.rare and 0.0002 or 0.0007)
	end
	local flowers = {}
	for i, colour in ipairs(country.flowers) do
		flowers[i] = "bc_flowers:" .. colour
	end
	decorate(country, flowers, country.rare and 0.001 or 0.008)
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

function bc_core.on_city_island(pos)
	return bc_core.island_worldgen_enabled
		and math.sqrt(pos.x * pos.x + pos.z * pos.z) < islands[1].radius
end

-- The ground of the islands in a column, and whether it is covered in grass.
local function island_top(x, z)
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
	return top, grassy
end

-- Coloured palms around the islands, away from the bridges.
local palms = {}
local palm_colours = {"green", "pink", "orange", "blue", "red"}
for step = 0, 19 do
	local angle = math.rad(9 + step * 18)
	palms[#palms + 1] = {x = math.floor(225 * math.cos(angle) + 0.5),
		z = math.floor(225 * math.sin(angle) + 0.5)}
end
for i = 2, #islands do
	for _, offset in ipairs({{16, 16}, {-16, 16}, {16, -16}, {-16, -16}}) do
		palms[#palms + 1] = {x = islands[i].x + offset[1], z = islands[i].z + offset[2]}
	end
end

-- Calls `place(x, y, z, colour)` for every block of a palm standing on `top`.
local function palm_blocks(palm, top, colour, place)
	for y = 1, 4 do place(palm.x, top + y, palm.z, "orange") end
	place(palm.x, top + 5, palm.z, colour)
	for _, side in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
		place(palm.x + side[1], top + 5, palm.z + side[2], colour)
		place(palm.x + 2 * side[1], top + 4, palm.z + 2 * side[2], colour)
	end
end

minetest.register_on_mods_loaded(function()
	island_nodes = {
		beach = minetest.get_content_id("bc_color:yellow"),
		grass = minetest.get_content_id("bc_color:green"),
		rock = minetest.get_content_id("bc_color:black"),
		water = minetest.get_content_id("bc_water:blue_water_source"),
		road = minetest.get_content_id("bc_color:black"),
		road_edge = minetest.get_content_id("bc_color:white"),
	}
	for _, colour in ipairs({"green", "pink", "orange", "blue", "red"}) do
		island_nodes["palm_" .. colour] = minetest.get_content_id("bc_color:" .. colour)
	end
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
			local top, grassy = island_top(x, z)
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

	for i, palm in ipairs(palms) do
		local top = island_top(palm.x, palm.z)
		if top and top > water_level then
			palm_blocks(palm, top, palm_colours[(i - 1) % #palm_colours + 1],
				function(x, y, z, colour)
					local content = island_nodes["palm_" .. colour]
					if content and x >= minp.x and x <= maxp.x and y >= minp.y
							and y <= maxp.y and z >= minp.z and z <= maxp.z then
						data[area:index(x, y, z)] = content
						changed = true
					end
				end)
		end
	end

	if changed then
		vm:set_data(data)
		vm:write_to_map(true)
	end
end)
