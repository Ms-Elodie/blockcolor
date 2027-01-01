-- A forest all around the city, and paths and trees in its empty spaces. Both
-- only use free grass, so that roads, houses and player builds stay.
return function(city)
	local core, V = core, city.V
	local FOREST_VERSION = 1
	-- Trees start NEAR blocks outside the city plot and stop at a circle passing
	-- MARGIN blocks beyond its corners, give or take WAVE for a natural edge.
	local NEAR, MARGIN, WAVE = 5, 12, 4
	local SPACING, BATCH = 12, 20
	local pending = {}

	local function hash(x, z, n)
		return (x * 73 + z * 151 + (x * z) % 97) % n
	end

	-- Natural ground is grass over orange earth; flattened ground is plain green.
	local function is_grass(name)
		return name == "bc_color:green" or name:find("^bc_bicolor:slab_green_onc_") ~= nil
	end

	local function ground_of(x, z, level)
		for y = level + 24, level - 24, -1 do
			local name = core.get_node(V(x, y, z)).name
			if name ~= "air" then
				return is_grass(name) and y or nil
			end
		end
	end

	local function free(x, y, z)
		for dx = -2, 2 do
			for dz = -2, 2 do
				local below = core.get_node(V(x + dx, y - 1, z + dz)).name
				if not is_grass(below) and below ~= "air" then return false end
				for height = 0, 5 do
					local pos = V(x + dx, y + height, z + dz)
					-- Leaves of the neighbouring trees may touch.
					local name = core.get_node(pos).name
					if name ~= "air" or core.is_protected(pos, "") then return false end
				end
			end
		end
		return true
	end

	local function plant(site, spot)
		local x, z = spot[1], spot[2]
		local ground = ground_of(x, z, site.origin.y)
		if not ground or not free(x, ground + 1, z) then return end
		local kind = hash(x, z, 12)
		city.build_cube_tree(x, ground + 1, z,
			kind == 0 and "red" or kind == 1 and "yellow" or "green")
	end

	-- The four sides of the ring, as {min x, min z, max x, max z}.
	local function sides(site)
		local o = site.origin
		local width = site.plot_width or city.plot_width
		local depth = site.plot_depth or city.plot_depth
		local cx, cz = o.x + math.floor(width / 2), o.z + math.floor(depth / 2)
		local radius = math.sqrt((width / 2 + NEAR) ^ 2 + (depth / 2 + NEAR) ^ 2)
			+ MARGIN
		local reach = math.ceil(radius) + WAVE
		local x0, z0, x1, z1 = cx - reach, cz - reach, cx + reach, cz + reach
		local function round(x, z)
			local dx, dz = x - cx, z - cz
			local angle = (math.atan2 or math.atan)(dz, dx)
			local edge = radius + WAVE * math.sin(angle * 7)
			return dx * dx + dz * dz <= edge * edge
		end
		return {
			{x0, z0, x1, o.z - NEAR},
			{x0, o.z + depth + NEAR, x1, z1},
			{x0, o.z - NEAR + 1, o.x - NEAR, o.z + depth + NEAR - 1},
			{o.x + width + NEAR, o.z - NEAR + 1, x1, o.z + depth + NEAR - 1},
		}, round
	end

	-- The center of the round forest and how far it reaches.
	function city.forest_extent(site)
		local areas = sides(site)
		local first, second = areas[1], areas[2]
		return (first[1] + first[3]) / 2, (first[2] + second[4]) / 2,
			(first[3] - first[1]) / 2
	end

	local function spots_of(side, round)
		local spots = {}
		for x = side[1] + 2, side[3] - 2, SPACING do
			for z = side[2] + 2, side[4] - 2, SPACING do
				local px = math.min(x + hash(x, z, 4), side[3] - 2)
				local pz = math.min(z + hash(z, x, 4), side[4] - 2)
				if round(px, pz) then spots[#spots + 1] = {px, pz} end
			end
		end
		return spots
	end

	function city.build_forest(site)
		if site.forest_version == FOREST_VERSION or pending[site] then return end
		pending[site] = true
		local areas, round = sides(site)
		local index = 0

		local function next_side()
			index = index + 1
			local side = areas[index]
			if not side then
				pending[site] = nil
				site.forest_version = FOREST_VERSION
				city.save()
				return
			end
			local spots, planted = spots_of(side, round), 0
			local function batch()
				for _ = 1, BATCH do
					planted = planted + 1
					if not spots[planted] then return next_side() end
					plant(site, spots[planted])
				end
				core.after(0.1, batch)
			end
			local ok, err = pcall(core.emerge_area,
				V(side[1] - 2, site.origin.y - 24, side[2] - 2),
				V(side[3] + 2, site.origin.y + 32, side[4] + 2),
				function(_, _, remaining)
					if remaining == 0 then core.after(0, batch) end
				end)
			if not ok then
				pending[site] = nil
				city.log("warning", "Could not plant the forest: " .. tostring(err))
			end
		end

		next_side()
	end

	local PARKS_VERSION, CITY_SPACING = 1, 9
	-- The empty parts of the classic city, as {min x, min z, max x, max z}.
	local PARKS = {
		{2, 143, 118, 173},
		{2, 106, 118, 118},
		{146, 62, 177, 92},
		{126, 102, 177, 133},
		{154, 145, 177, 173},
	}
	local PARKING = {150, 34, 180, 60}

	local function open_grass(pos)
		return core.get_node(pos).name == "air" and not core.is_protected(pos, "")
			and is_grass(core.get_node(V(pos.x, pos.y - 1, pos.z)).name)
	end

	-- White paths like the ones of the north park, with benches, lamps and flowers.
	local function lay_paths(o, area)
		local x0, z0, x1, z1 = unpack(area)
		local middle = math.floor((z0 + z1) / 2)
		local function path(x, z)
			local pos = V(o.x + x, o.y, o.z + z)
			if open_grass(pos) then
				city.put(V(pos.x, pos.y - 1, pos.z), "bc_color:white")
			end
		end
		local function place(x, z, names)
			for height = 1, #names do
				if not open_grass(V(o.x + x, o.y, o.z + z)) then return end
				if core.get_node(V(o.x + x, o.y + height - 1, o.z + z)).name ~= "air" then
					return
				end
			end
			for height, name in ipairs(names) do
				city.put(V(o.x + x, o.y + height - 1, o.z + z), name)
			end
		end
		local crossings = {}
		for x = x0 + 13, x1 - 4, 28 do crossings[#crossings + 1] = x end

		for x = x0, x1 do
			for z = middle - 1, middle + 1 do path(x, z) end
		end
		for _, cross in ipairs(crossings) do
			for z = z0, z1 do
				for x = cross - 1, cross + 1 do path(x, z) end
			end
		end
		for index, cross in ipairs(crossings) do
			for _, z in ipairs({middle - 2, middle + 2}) do
				place(cross + 4, z, {"bc_home_furniture:benchorange"})
				place(cross - 2, z, {"fence:black", "fence:black", "light:yellow"})
			end
			for z = z0 + 2, z1 - 2, 4 do
				if math.abs(z - middle) > 3 then
					local colour = index % 2 == 0 and "yellow" or "pink"
					place(cross - 2, z, {"bc_flowers:" .. colour})
					place(cross + 2, z, {"bc_flowers:" .. colour})
				end
			end
		end
	end

	local function within(x, z, x0, z0, x1, z1)
		return x >= x0 and x <= x1 and z >= z0 and z <= z1
	end

	local function plant_city(site)
		local o = site.origin
		local lot, houses = city.player_lot, city.house_bounds()
		local function reserved(x, z)
			if within(x, z, lot.x - 3, lot.z - 3,
					lot.x + lot.width + 2, lot.z + lot.depth + 2)
					or within(x, z, unpack(PARKING)) then
				return true
			end
			for _, house in ipairs(houses) do
				if within(o.x + x, o.z + z, house.min_x - 1, house.min_z - 1,
						house.max_x + 1, house.max_z + 1) then
					return true
				end
			end
		end
		local width = site.plot_width or city.plot_width
		local depth = site.plot_depth or city.plot_depth
		for x = 3, width - 4, CITY_SPACING do
			for z = 3, depth - 4, CITY_SPACING do
				local px, pz = x + hash(x, z, 3), z + hash(z, x, 3)
				if not reserved(px, pz) then plant(site, {o.x + px, o.z + pz}) end
			end
		end
	end

	-- Island cities have their own layout. Older cities wait for their new roads.
	function city.build_parks(site)
		if site.island_world or city.island_world or pending[site.origin]
				or site.parks_version == PARKS_VERSION
				or site.road_version ~= city.road_version then
			return
		end
		local o = site.origin
		pending[site.origin] = true
		local ok, err = pcall(core.emerge_area,
			V(o.x - 1, o.y - 2, o.z - 1),
			V(o.x + (site.plot_width or city.plot_width), o.y + 8,
				o.z + (site.plot_depth or city.plot_depth)),
			function(_, _, remaining)
				if remaining ~= 0 then return end
				core.after(0, function()
					for _, area in ipairs(PARKS) do lay_paths(o, area) end
					plant_city(site)
					pending[site.origin] = nil
					site.parks_version = PARKS_VERSION
					city.save()
				end)
			end)
		if not ok then
			pending[site.origin] = nil
			city.log("warning", "Could not fill the city: " .. tostring(err))
		end
	end
end
