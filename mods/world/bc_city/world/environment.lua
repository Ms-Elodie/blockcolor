return function(city)
	local core, V = core, city.V
	local MARGIN, CLEAR_MARGIN = 8, 12
	city.terrain_clearance = 128
	city.terrain_padding = CLEAR_MARGIN + MARGIN

	local function build_cube_tree(x, y, z, leaf_color, put_node)
		put_node = put_node or function(px, py, pz, node)
			city.put(V(px, py, pz), node)
		end
		put_node(x, y, z, "bc_color:orange")
		for height = 1, 5 do
			local radius = height <= 3 and 2 or height == 4 and 1 or 0
			for dx = -radius, radius do
				for dz = -radius, radius do
					if math.abs(dx) + math.abs(dz) <= radius + 1
							and not (dx == 0 and dz == 0 and height <= 3) then
						put_node(x + dx, y + height, z + dz, "bc_color:" .. leaf_color)
					end
				end
			end
		end
		for height = 1, 3 do
			put_node(x, y + height, z, "bc_color:orange")
		end
	end

	city.build_cube_tree = build_cube_tree

	local function replace_legacy_city_trees(site)
		local function replace_if_mesh_tree(x, y, z)
			local pos = V(x, y, z)
			local name = core.get_node(pos).name
			if name:match("^bc_trees:") or name == "bc_flowers:yellow" then
				build_cube_tree(x, y, z, "green")
			end
		end

		local neighborhood_trees = {
			{27, 31}, {29, 31}, {27, 33}, {29, 33},
			{-5, 2}, {-5, 10}, {-5, 38}, {-5, 46},
			{28, 2}, {28, 10}, {28, 38}, {28, 46},
		}
		for _, block in ipairs(site.blocks or {site.origin}) do
			for _, offset in ipairs(neighborhood_trees) do
				replace_if_mesh_tree(block.x + offset[1], block.y,
					block.z + offset[2])
			end
		end

		local service_trees = {
			{155, 15}, {176, 15}, {155, 68}, {176, 68},
			{130, 148}, {146, 148}, {130, 168}, {146, 168},
		}
		for _, offset in ipairs(service_trees) do
			replace_if_mesh_tree(site.origin.x + offset[1], site.origin.y,
				site.origin.z + offset[2])
		end
	end

	local function ground_level(cx, cz, start, width, depth)
		local heights = {}
		local vertical_range = width and 160 or 40
		for x = 0, width or city.plot_width, 8 do
			for z = 0, depth or city.plot_depth, 8 do
				for y = start + vertical_range, start - vertical_range, -1 do
					local pos = V(cx + x, y, cz + z)
					local name = core.get_node(pos).name
					local def = core.registered_nodes[name]
					local is_liquid = def and def.liquidtype and def.liquidtype ~= "none"
					local groups = def and def.groups or {}
					local vegetation = groups.tree or groups.leaves
						or groups.sapling or groups.flora
					local is_ground = def and def.walkable and not vegetation
						and name ~= "bc_color:orange" and name ~= "bc_color:green"
					local green_over_cave = name == "bc_color:green"
						and core.get_node(V(pos.x, y - 4, pos.z)).name ~= "air"
					if is_ground or is_liquid or green_over_cave then
						heights[#heights + 1] = y
						break
					end
				end
			end
		end
		table.sort(heights)
		local level = heights[math.ceil(#heights / 2)] or start - 1
		local water = tonumber(core.get_mapgen_setting("water_level")) or 1
		return math.max(level, water + 1) + 1
	end

	local function house_bounds()
		local houses = {}
		for _, site in ipairs(city.sites) do
			for _, house in ipairs(site.houses or {}) do
				local other_z = house.z + (house.s or 1) * (house.depth or 16)
				houses[#houses + 1] = {
					min_x = house.x - 2,
					max_x = house.x + (house.width or 24) + 2,
					min_y = house.y - 2,
					max_y = house.y + 20,
					min_z = math.min(house.z, other_z) - 2,
					max_z = math.max(house.z, other_z) + 2,
				}
			end
			for _, house in ipairs(site.rural_homes or {}) do
				local other_z = house.z + (house.s or 1) * (house.depth or 10)
				houses[#houses + 1] = {
					min_x = house.x - 2,
					max_x = house.x + (house.width or 12) + 2,
					min_y = house.y - 2,
					max_y = house.y + 12,
					min_z = math.min(house.z, other_z) - 2,
					max_z = math.max(house.z, other_z) + 2,
				}
			end
		end
		return houses
	end

	city.house_bounds = house_bounds

	local function protected_column(houses, x, z)
		local result = {}
		for _, house in ipairs(houses) do
			if x >= house.min_x and x <= house.max_x
					and z >= house.min_z and z <= house.max_z then
				result[#result + 1] = house
			end
		end
		return result
	end

	local function protected_y(houses, y)
		for _, house in ipairs(houses) do
			if y >= house.min_y and y <= house.max_y then return true end
		end
		return false
	end

	local function tree_content_ids()
		local ids = {}
		for name in pairs(core.registered_nodes) do
			if name:find("^bc_trees:") then
				ids[core.get_content_id(name)] = true
			end
		end
		return ids
	end

	city.tree_content_ids = tree_content_ids

	local function shape_terrain(o)
		local pad = MARGIN
		local protected_houses = house_bounds()
		local trees = tree_content_ids()
		-- Deep enough that no buried tree still reaches the new ground.
		local minp = V(o.x - pad, o.y - 24, o.z - pad)
		local maxp = V(o.x + city.plot_width + pad, o.y + 48,
			o.z + city.plot_depth + pad)
		local air = core.CONTENT_AIR
		local grass = core.get_content_id("bc_color:green")
		local rock = core.get_content_id("bc_color:black")
		local chunk_size = 16
		local first_x = math.floor(minp.x / chunk_size) * chunk_size
		local first_z = math.floor(minp.z / chunk_size) * chunk_size
		for chunk_x = first_x, maxp.x, chunk_size do
			for chunk_z = first_z, maxp.z, chunk_size do
				local vm = core.get_voxel_manip()
				local emin, emax = vm:read_from_map(
					V(chunk_x, minp.y, chunk_z),
					V(chunk_x + chunk_size - 1, maxp.y, chunk_z + chunk_size - 1))
				local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
				local data = vm:get_data()
				for x = math.max(minp.x, chunk_x),
						math.min(maxp.x, chunk_x + chunk_size - 1) do
					for z = math.max(minp.z, chunk_z),
							math.min(maxp.z, chunk_z + chunk_size - 1) do
						local protected = protected_column(protected_houses, x, z)
						local dx = math.max(o.x - MARGIN - x,
							x - (o.x + city.plot_width - 1 + MARGIN), 0)
						local dz = math.max(o.z - MARGIN - z,
							z - (o.z + city.plot_depth - 1 + MARGIN), 0)
						local distance = math.sqrt(dx * dx + dz * dz)
						if distance == 0 then
							for y = minp.y, maxp.y do
								local i = area:index(x, y, z)
								if not protected_y(protected, y) then
									if y >= o.y then
										data[i] = air
									elseif y == o.y - 1 then
										data[i] = grass
									elseif trees[data[i]] or y >= o.y - 12
											and (data[i] == air or y > o.y - 5) then
										data[i] = rock
									end
								end
							end
						end
					end
				end
				vm:set_data(data)
				vm:write_to_map(true)
			end
		end

		local clear_min = V(o.x - CLEAR_MARGIN, o.y, o.z - CLEAR_MARGIN)
		local clear_max = V(o.x + city.plot_width - 1 + CLEAR_MARGIN,
			o.y + city.terrain_clearance,
			o.z + city.plot_depth - 1 + CLEAR_MARGIN)
		first_x = math.floor(clear_min.x / chunk_size) * chunk_size
		first_z = math.floor(clear_min.z / chunk_size) * chunk_size
		for chunk_x = first_x, clear_max.x, chunk_size do
			for chunk_z = first_z, clear_max.z, chunk_size do
				local tile_min = V(chunk_x, clear_min.y, chunk_z)
				local tile_max = V(chunk_x + chunk_size - 1,
					clear_max.y, chunk_z + chunk_size - 1)
				local clear_vm = core.get_voxel_manip()
				local clear_emin, clear_emax = clear_vm:read_from_map(tile_min, tile_max)
				local clear_area = VoxelArea:new({MinEdge = clear_emin, MaxEdge = clear_emax})
				local clear_data = clear_vm:get_data()
				for x = math.max(clear_min.x, chunk_x),
						math.min(clear_max.x, chunk_x + chunk_size - 1) do
					for z = math.max(clear_min.z, chunk_z),
							math.min(clear_max.z, chunk_z + chunk_size - 1) do
						local protected = protected_column(protected_houses, x, z)
						for y = clear_min.y, clear_max.y do
							if not protected_y(protected, y) then
								clear_data[clear_area:index(x, y, z)] = air
							end
						end
					end
				end
				clear_vm:set_data(clear_data)
				clear_vm:write_to_map(true)
			end
		end
	end

	-- The seven block roads painted by city.lay_roads, in world coordinates.
	local laid = {}

	local function record(along_x, y, first, last, side)
		laid[#laid + 1] = {along_x = along_x, y = y, first = first, last = last,
			side = side}
	end

	local function road_block(shoulder)
		return shoulder and "bc_city:pavement" or "bc_city:road"
	end

	local function covers(road, x, z)
		local along, across = x, z
		if not road.along_x then along, across = z, x end
		return along >= road.first and along <= road.last
			and across >= road.side and across <= road.side + 6
	end

	-- A pavement must not cross another road: cars would drive over it.
	local function open_junctions()
		local function put(road, along, across, name, param2)
			local x, z = along, road.side + across
			if not road.along_x then x, z = z, x end
			city.put(V(x, road.y, z), name, param2 or road.along_x and 1 or 0)
		end
		for _, road in ipairs(laid) do
			for along = road.first, road.last do
				for across = 1, 5 do put(road, along, across, "bc_city:road") end
			end
		end
		for index, road in ipairs(laid) do
			for along = road.first, road.last do
				local x, z = along, road.side + 3
				if not road.along_x then x, z = z, x end
				local junction = false
				for other_index, other in ipairs(laid) do
					junction = junction or other_index ~= index and covers(other, x, z)
				end
				if not junction then put(road, along, 3, "bc_city:road_line") end
			end
		end
		local function paved(x, z)
			for _, road in ipairs(laid) do
				if covers(road, x, z) then return true end
			end
			return false
		end
		-- Each arm of a crossroads has a crosswalk, level with the pavement of
		-- the other road, and a stop line before it on the arriving lane.
		for _, road in ipairs(laid) do
			-- Two stretches ending a block apart make one crossroads, not two.
			local handled = {}
			for _, other in ipairs(laid) do
				if other.along_x ~= road.along_x then
					local middle, across = other.side + 3, road.side + 3
					local arms = 0
					for _, step in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
						local x = (road.along_x and middle or across) + step[1] * 5
						local z = (road.along_x and across or middle) + step[2] * 5
						if paved(x, z) then arms = arms + 1 end
					end
					local crossed = middle >= road.first - 4 and middle <= road.last + 4
						and across >= other.first - 4 and across <= other.last + 4
					for _, done in ipairs(handled) do
						crossed = crossed and math.abs(done - middle) > 3
					end
					if crossed and arms >= 3 then handled[#handled + 1] = middle end
					for _, sign in ipairs(crossed and arms >= 3 and {1, -1} or {}) do
						local along = middle - sign * 4
						local x, z = along, across
						if not road.along_x then x, z = z, x end
						local bx, bz = middle - sign * 5, across
						if not road.along_x then bx, bz = bz, bx end
						-- Not in the middle of this or a nearby crossroads. Roads that
						-- stop at this one reach it from a few blocks away.
						local inside = false
						for _, crossing_road in ipairs(laid) do
							local at, reach = x, z
							if crossing_road.along_x then at, reach = z, x end
							inside = inside or crossing_road.along_x ~= road.along_x
								and at > crossing_road.side and at < crossing_road.side + 6
								and reach >= crossing_road.first - 4
								and reach <= crossing_road.last + 4
						end
						-- No line where there is no arm to come from.
						if along >= road.first and along <= road.last
								and paved(bx, bz) and not inside then
							-- Vehicles keep to the right.
							local right = road.along_x and -sign or sign
							local heading = road.along_x and (sign > 0 and 1 or 3)
								or (sign > 0 and 0 or 2)
							for lane = 1, 5 do
								put(road, along + sign, lane, "bc_city:road_crosswalk")
							end
							-- Lights at a four way crossroads. At a T, the road which
							-- ends stops at a stop sign and the other one has priority.
							local ox, oz = middle + sign * 5, across
							if not road.along_x then ox, oz = oz, ox end
							local control = arms == 4 and "bc_city:traffic_light"
								or not paved(ox, oz) and "bc_city:road_stop" or nil
							if control then
								for lane = 1, 2 do
									put(road, along, 3 + right * lane, "bc_city:road_stopline")
								end
							end
							local word = middle - sign * 5
							-- "STOP" before the line, unless another crossroads is there.
							local clear = control == "bc_city:road_stop"
								and word >= road.first and word <= road.last
							for _, crossing_road in ipairs(laid) do
								if crossing_road ~= other and crossing_road.along_x ~= road.along_x
										and word >= crossing_road.side - 1
										and word <= crossing_road.side + 7
										and across >= crossing_road.first - 4
										and across <= crossing_road.last + 4 then
									clear = false
								end
							end
							if clear then
								-- The driver reads "ST" in the middle, "OP" near the kerb.
								put(road, word, 3 + right, "bc_city:road_paint_st", heading)
								put(road, word, 3 + right * 2, "bc_city:road_paint_op", heading)
							end
							-- The light or the sign is on the right-hand pavement.
							local px, pz = word, across + right * 3
							if not road.along_x then px, pz = pz, px end
							local found = core.get_node(V(px, road.y + 1, pz)).name
							local occupied = false
							for _, crossing_road in ipairs(laid) do
								occupied = occupied or crossing_road ~= road
									and covers(crossing_road, px, pz)
							end
							if control and not occupied and (found == "air" or found == "ignore"
									or found:find("traffic_light") or found == "bc_city:road_stop") then
								city.put(V(px, road.y + 1, pz), control, heading)
							end
						end
					end
				end
			end
		end
	end

	local function pave_road(o)
		record(true, o.y - 1, o.x, o.x + city.width, o.z + 21)
		for x = 0, city.width do
			for z = 21, 27 do
				city.put(V(o.x + x, o.y - 1, o.z + z), road_block(z == 21 or z == 27))
			end
		end
	end

	local function pave_connector_x(o, first, last, road_z)
		record(true, o.y - 1, o.x + first, o.x + last, o.z + road_z)
		for x = first, last do
			for z = road_z, road_z + 6 do
				city.put(V(o.x + x, o.y - 1, o.z + z),
					road_block(z == road_z or z == road_z + 6))
				city.put(V(o.x + x, o.y, o.z + z), "air")
				city.put(V(o.x + x, o.y + 1, o.z + z), "air")
			end
		end
	end

	local function pave_connector_z(o, road_x, first, last)
		record(false, o.y - 1, o.z + first, o.z + last, o.x + road_x)
		for z = first, last do
			for x = road_x, road_x + 6 do
				city.put(V(o.x + x, o.y - 1, o.z + z),
					road_block(x == road_x or x == road_x + 6))
				-- clear whole park trees, not only their trunks
				for height = 0, 5 do
					city.put(V(o.x + x, o.y + height, o.z + z), "air")
				end
			end
		end
	end

	-- Worlds built before the fix above kept the foliage of those trees
	-- floating over the road. Overlapping trees have no reliable trunk left,
	-- so clear the whole space above both connectors.
	function city.repair_road_trees(site)
		for _, road_x in ipairs({25, 89}) do
			for x = road_x, road_x + 6 do
				for z = 27, 76 do
					for height = 1, 5 do
						local pos = V(site.origin.x + x, site.origin.y + height,
							site.origin.z + z)
						local name = core.get_node(pos).name
						if name == "bc_color:green" or name == "bc_color:orange" then
							core.set_node(pos, {name = "air"})
						end
					end
				end
			end
		end
	end

	local function decorate_neighborhood(o)
		for x = 2, city.width, 13 do
			for _, z in ipairs({20, 28}) do
				if x ~= 15 and x ~= 41 then
					-- The bench at x = 28 looks at the street: its lamp stands beside it.
					local lamp_x = x == 28 and z == 20 and 27 or x
					city.put(V(o.x + lamp_x, o.y, o.z + z), "fence:black")
					city.put(V(o.x + lamp_x, o.y + 1, o.z + z), "fence:black")
					city.put(V(o.x + lamp_x, o.y + 2, o.z + z), "light:yellow")
				end
			end
		end

		for x = 26, 30 do
			for z = 30, 34 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:green")
			end
		end
		for x = 26, 30 do
			city.put(V(o.x + x, o.y - 1, o.z + 32), "bc_color:white")
		end
		for _, pos in ipairs({{27, 31}, {29, 31}, {27, 33}, {29, 33}}) do
			build_cube_tree(o.x + pos[1], o.y, o.z + pos[2], "green")
		end
		city.put(V(o.x + 28, o.y, o.z + 30), "bc_home_furniture:benchorange")
		city.put(V(o.x + 28, o.y, o.z + 34), "bc_home_furniture:benchorange")

		for _, x in ipairs({-5, 28}) do
			for _, z in ipairs({2, 10, 38, 46}) do
				build_cube_tree(o.x + x, o.y, o.z + z, "green")
			end
			city.put(V(o.x + x, o.y, o.z + 19), "bc_home_furniture:benchorange")
		end
	end

	local function pave_city_grid_x(o, first_x, last_x, first_z, width)
		record(true, o.y - 1, o.x + first_x, o.x + last_x, o.z + first_z)
		for x = first_x, last_x do
			for lane = 0, width - 1 do
				city.put(V(o.x + x, o.y - 1, o.z + first_z + lane),
					road_block(lane == 0 or lane == width - 1))
				city.put(V(o.x + x, o.y, o.z + first_z + lane), "air")
				city.put(V(o.x + x, o.y + 1, o.z + first_z + lane), "air")
			end
		end
	end

	local function pave_city_grid_z(o, first_x, first_z, last_z, width)
		record(false, o.y - 1, o.z + first_z, o.z + last_z, o.x + first_x)
		for z = first_z, last_z do
			for lane = 0, width - 1 do
				city.put(V(o.x + first_x + lane, o.y - 1, o.z + z),
					road_block(lane == 0 or lane == width - 1))
				city.put(V(o.x + first_x + lane, o.y, o.z + z), "air")
				city.put(V(o.x + first_x + lane, o.y + 1, o.z + z), "air")
			end
		end
	end

	local function pave_driveway(o)
		local lot = city.player_lot
		local front = lot.z
		for x = lot.x + 11, lot.x + 16 do
			for z = front - 4, front - 1 do
				city.put(V(o.x + x, o.y - 1, o.z + z),
					road_block(z == front - 4 or z == front - 1))
			end
		end
	end

	local function decorate_player_lot(o)
		local lot = city.player_lot
		local left, right = lot.x, lot.x + lot.width - 1
		local front, back = lot.z, lot.z + lot.depth - 1
		for x = left, right do
			if x < left + 11 or x > left + 16 then
				city.put(V(o.x + x, o.y - 1, o.z + front), "bc_color:white")
			end
			city.put(V(o.x + x, o.y - 1, o.z + back), "bc_color:white")
		end
		for z = front + 1, back - 1 do
			city.put(V(o.x + left, o.y - 1, o.z + z), "bc_color:white")
			city.put(V(o.x + right, o.y - 1, o.z + z), "bc_color:white")
		end
		pave_driveway(o)
		local label = "YOUR HOME"
		local label_x = left + math.floor((lot.width - #label) / 2)
		city.put_letters(V(o.x + label_x, o.y - 1, o.z + front + 5),
			label, "white")
	end

	-- Pedestrian crossings, {x, z, road direction} in front of the district paths.
	local function crosswalk(o, x, z, along_x)
		for across = -3, 3 do
			for width = -1, 1 do
				local px = along_x and x + width or x + across
				local pz = along_x and z + across or z + width
				-- The stripes of a crossing run along the road.
				city.put(V(o.x + px, o.y - 1, o.z + pz), "bc_city:road_crosswalk",
					along_x and 1 or 0)
			end
		end
	end

	local function lay_island_roads(o)
		pave_city_grid_x(o, 0, city.plot_width - 1, 85, 7)
		pave_city_grid_z(o, 119, 0, city.plot_depth - 1, 7)
		for _, x in ipairs({26, 56, 86}) do
			pave_city_grid_z(o, x, 87, city.plot_depth - 1, 7)
		end
		for _, z in ipairs({111, 152}) do
			pave_city_grid_x(o, 0, 125, z, 7)
		end
		for _, z in ipairs({18, 42, 66, 104, 122, 136}) do
			pave_city_grid_x(o, 120, 151, z, 7)
		end
		pave_city_grid_x(o, 78, 118, 71, 7)
		pave_city_grid_x(o, 112, 119, 51, 7)
		pave_city_grid_x(o, 112, 119, 65, 7)
		pave_city_grid_x(o, 126, 138, 141, 7)
		pave_city_grid_z(o, 138, 141, 148, 7)
		pave_city_grid_z(o, 163, 10, 73, 7)
		pave_city_grid_x(o, 152, 179, 38, 7)
		open_junctions()
		for _, z in ipairs({111, 152}) do
			for _, x in ipairs({44, 74}) do crosswalk(o, x, z + 3, true) end
		end
	end

	-- Every road is seven blocks wide: three, a middle line and three again.
	local function lay_classic_roads(o)
		for _, offset in ipairs(city.neighborhood_offsets) do
			pave_road(V(o.x + offset.x, o.y, o.z + offset.z))
		end
		for _, z in ipairs({21, 77}) do
			pave_connector_x(o, 56, 63, z)
		end
		pave_city_grid_x(o, 119, city.plot_width - 1, -3, 7)
		for _, x in ipairs({25, 89}) do
			pave_connector_z(o, x, 27, 77)
		end
		pave_city_grid_z(o, 119, 0, 142, 7)
		for _, z in ipairs({19, 43, 67, 91}) do
			pave_connector_x(o, 125, 135, z)
		end
		-- The street of the market, cafe, post office, school and library.
		pave_city_grid_x(o, 0, 125, 136, 7)
		open_junctions()
		for _, x in ipairs({48, 96}) do
			crosswalk(o, x, 139, true)
		end
		for _, offset in ipairs(city.neighborhood_offsets) do
			for _, x in ipairs({15, 41}) do
				crosswalk(o, offset.x + x, offset.z + 24, true)
			end
		end
		for _, z in ipairs({14, 56}) do
			crosswalk(o, 122, z, false)
		end
	end

	function city.lay_roads(o)
		laid = {}
		if city.island_world then
			lay_island_roads(o)
		else
			lay_classic_roads(o)
		end
	end

	-- Repaints the roads of a city that is already built. Above the road, only
	-- air and park plants are cleared, so that player builds stay.
	function city.upgrade_roads(o)
		local put = city.put
		city.put = function(pos, name, param2)
			if name == "air" then
				local found = core.get_node(pos).name
				if found ~= "bc_color:green" and found ~= "bc_color:orange"
						and found:sub(1, 11) ~= "bc_flowers:" then
					return
				end
			end
			put(pos, name, param2)
		end
		local ok, err = pcall(function()
			city.lay_roads(o)
			pave_driveway(o)
		end)
		city.put = put
		if not ok then error(err, 0) end
	end

	local function decorate_island_services(o)
		for x = 152, 179 do
			for z = 10, 73 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:green")
			end
		end
		for x = 164, 168 do
			for z = 74, 84 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:white")
			end
		end
		for x = 170, 176 do
			for z = 23, 30 do
				local edge = x == 170 or x == 176 or z == 23 or z == 30
				local water = core.registered_nodes["bc_water:blue_water_source"]
				city.put(V(o.x + x, o.y - 1, o.z + z),
					edge and "bc_color:white" or water and "bc_water:blue_water_source"
						or "bc_color:blue")
			end
		end
		for _, pos in ipairs({{155, 15}, {176, 15}, {155, 68}, {176, 68}}) do
			build_cube_tree(o.x + pos[1], o.y, o.z + pos[2], "green")
		end
		for _, pos in ipairs({{160, 33}, {172, 33}, {160, 55}, {172, 55}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "bc_home_furniture:benchorange")
		end
		for _, pos in ipairs({{154, 22}, {177, 22}, {154, 61}, {177, 61}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "light:yellow")
		end
	end

	local function decorate_services(o)
		if city.island_world then
			decorate_island_services(o)
			decorate_player_lot(o)
			return
		end

		for x = 126, 151 do
			for z = 144, 175 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:green")
			end
		end
		for x = 127, 150 do
			for z = 157, 159 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:white")
			end
		end
		for z = 144, 175 do
			for x = 137, 139 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:white")
			end
		end
		for _, pos in ipairs({{130, 148}, {146, 148}, {130, 168}, {146, 168}}) do
			build_cube_tree(o.x + pos[1], o.y, o.z + pos[2], "green")
		end
		for _, pos in ipairs({{134, 152}, {142, 152}, {134, 164}, {142, 164}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "bc_home_furniture:benchorange")
		end
		for x = 143, 147 do
			for z = 162, 166 do
				local edge = x == 143 or x == 147 or z == 162 or z == 166
				city.put(V(o.x + x, o.y - 1, o.z + z),
					edge and "bc_color:white" or "bc_color:blue")
			end
		end
		for _, pos in ipairs({{128, 145}, {149, 145}, {128, 172}, {149, 172}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "light:yellow")
		end
		for x = 128, 149, 4 do
			city.put(V(o.x + x, o.y, o.z + 144), "bc_flowers:pink")
			city.put(V(o.x + x, o.y, o.z + 173), "bc_flowers:yellow")
		end

		decorate_player_lot(o)
	end

	function city.build_environment(o)
		shape_terrain(o)
		if not city.island_world then
			for _, offset in ipairs(city.neighborhood_offsets) do
				decorate_neighborhood(V(o.x + offset.x, o.y, o.z + offset.z))
			end
		end
		decorate_services(o)
		city.lay_roads(o)
	end

	local mapgen_terrain_nodes = {
		"bc_color:black", "bc_color:blue", "bc_color:green", "bc_color:orange",
		"bc_color:red", "bc_color:white", "bc_color:yellow",
		"bc_bicolor:slab_orange_onc_slab_orange",
		"bc_bicolor:slab_green_onc_slab_orange",
		"bc_bicolor:slab_yellow_onc_slab_yellow",
		"bc_bicolor:slab_black_onc_slab_black",
		"bc_bicolor:slab_white_onc_slab_orange",
		"bc_bicolor:slab_white_onc_slab_white",
		"bc_bicolor:slab_blue_onc_slab_blue",
		"bc_stairs:stair_white",
		"bc_trees:big_green", "bc_trees:normal_red", "bc_trees:small_yellow",
		"bc_trees:big_blue", "bc_trees:normal_pink", "bc_trees:normal_black",
		"bc_trees:small_white",
		"bc_water:blue_water_source", "bc_water:blue_water_flowing",
		"bc_water:red_water_source", "bc_water:red_water_flowing",
		-- The other countries and their curiosities.
		"bc_color:pink",
		"bc_bicolor:slab_pink_onc_slab_orange",
		"bc_bicolor:slab_green_onc_slab_yellow",
		"bc_bicolor:slab_white_onc_slab_pink",
	}
	local function natural_content_ids()
		local ids = {[core.get_content_id("air")] = true}
		if core.CONTENT_IGNORE then
			ids[core.CONTENT_IGNORE] = true
		end
		for _, name in ipairs(mapgen_terrain_nodes) do
			if core.registered_nodes[name] then
				ids[core.get_content_id(name)] = true
			end
		end
		for name in pairs(core.registered_nodes) do
			if name:find("^bc_trees:") or name:find("^bc_flowers:") then
				ids[core.get_content_id(name)] = true
			end
		end
		return ids
	end

	local function region_is_natural(minp, maxp, allowed_content)
		local chunk_size = 16
		local first_x = math.floor(minp.x / chunk_size) * chunk_size
		local first_z = math.floor(minp.z / chunk_size) * chunk_size
		for chunk_x = first_x, maxp.x, chunk_size do
			for chunk_z = first_z, maxp.z, chunk_size do
				local vm = core.get_voxel_manip()
				local emin, emax = vm:read_from_map(
					V(chunk_x, minp.y, chunk_z),
					V(chunk_x + chunk_size - 1, maxp.y, chunk_z + chunk_size - 1))
				local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
				local data = vm:get_data()
				for x = math.max(minp.x, chunk_x),
						math.min(maxp.x, chunk_x + chunk_size - 1) do
					for z = math.max(minp.z, chunk_z),
							math.min(maxp.z, chunk_z + chunk_size - 1) do
						for y = minp.y, maxp.y do
							if not allowed_content[data[area:index(x, y, z)]] then
								return false
							end
						end
					end
				end
			end
		end
		return true
	end

	function city.can_build_at(o, player_name)
		local allowed_content = natural_content_ids()
		if core.is_protected then
			for x = o.x - city.terrain_padding, o.x + city.plot_width
					+ city.terrain_padding, 8 do
				for z = o.z - city.terrain_padding, o.z + city.plot_depth
						+ city.terrain_padding, 8 do
					for y = o.y - 12, o.y + city.terrain_clearance, 16 do
						if core.is_protected(V(x, y, z), player_name) then
							return false
						end
					end
				end
			end
		end
		local clear_min = V(o.x - CLEAR_MARGIN, o.y,
			o.z - CLEAR_MARGIN)
		local clear_max = V(o.x + city.plot_width - 1 + CLEAR_MARGIN,
			o.y + city.terrain_clearance,
			o.z + city.plot_depth - 1 + CLEAR_MARGIN)
		if not region_is_natural(clear_min, clear_max, allowed_content) then
			return false
		end
		local ring_min = V(o.x - city.terrain_padding, o.y - 12,
			o.z - city.terrain_padding)
		local ring_max = V(o.x + city.plot_width - 1 + city.terrain_padding,
			o.y + 48, o.z + city.plot_depth - 1 + city.terrain_padding)
		return region_is_natural(ring_min, ring_max, allowed_content)
	end

	function city.get_ground_level(x, z, start, width, depth)
		return ground_level(x, z, start, width, depth)
	end

	local rural_routes = {
		{
			{x = 34, z = 88}, {x = 22, z = 120}, {x = 8, z = 154},
			{x = 0, z = 173},
		},
		{
			{x = -90, z = 0}, {x = -104, z = 24}, {x = -130, z = 62},
			{x = -150, z = 100}, {x = -175, z = 130},
		},
		{
			{x = 34, z = 88}, {x = 70, z = 103}, {x = 108, z = 125},
			{x = 140, z = 150}, {x = 150, z = 163},
		},
		{
			{x = 90, z = 0}, {x = 145, z = 0}, {x = 210, z = 0},
			{x = 268, z = 0},
		},
		{
			{x = -90, z = 0}, {x = -120, z = -45}, {x = -175, z = -55},
			{x = -225, z = -35}, {x = -268, z = 0},
		},
		{
			{x = 34, z = -88}, {x = 34, z = -135}, {x = 34, z = -200},
			{x = 34, z = -268},
		},
		{
			{x = 34, z = 88}, {x = 34, z = 135}, {x = 34, z = 200},
			{x = 34, z = 268},
		},
	}
	city.rural_routes = rural_routes
	local groves = {
		{x = -125, z = 140},
		{x = -135, z = -45},
		{x = 210, z = 30},
	}
	local grove_offsets = {
		{-18, -7}, {-12, -15}, {-4, -19}, {5, -16}, {14, -12},
		{19, -4}, {12, 4}, {4, 9}, {-5, 14}, {-14, 10},
		{-21, 2}, {-8, -3}, {5, -6}, {13, 14},
	}
	local tree_leaf_colors = {"green", "red", "yellow", "blue", "pink", "black", "white"}
	local ponds = {
		{x = 55, z = 145, radius_x = 8, radius_z = 6},
		{x = -200, z = 60, radius_x = 7, radius_z = 5},
		{x = 175, z = 70, radius_x = 7, radius_z = 5},
	}

	local function round(value)
		return math.floor(value + 0.5)
	end

	local function rural_put(x, y, z, node, param2)
		local pos = V(x, y, z)
		if core.is_protected and core.is_protected(pos, "") then return end
		city.put(pos, node, param2)
	end

	local function build_rural_road(site, points)
		local center_x = site.origin.x + math.floor(city.plot_width / 2)
		local center_z = site.origin.z + math.floor(city.plot_depth / 2)
		for segment = 1, #points - 1 do
			local first, last = points[segment], points[segment + 1]
			local dx, dz = last.x - first.x, last.z - first.z
			local length = math.sqrt(dx * dx + dz * dz)
			local steps = math.max(math.abs(dx), math.abs(dz))
			if steps > 0 then
				local side_x, side_z = -dz / length, dx / length
				local first_step = segment == 1 and 0 or 1
				for step = first_step, steps do
					local x = center_x + round(first.x + dx * step / steps)
					local z = center_z + round(first.z + dz * step / steps)
					local surface = city.get_ground_level(x, z, site.origin.y, 0, 0)
					for lane = -3, 3 do
						local road_x = x + round(side_x * lane)
						local road_z = z + round(side_z * lane)
						rural_put(road_x, surface - 1, road_z,
							math.abs(lane) == 3 and "bc_city:pavement"
							or lane == 0 and "bc_city:road_line" or "bc_city:road",
							math.abs(dx) > math.abs(dz) and 1 or 0)
						for height = 0, 5 do
							rural_put(road_x, surface + height, road_z, "air")
						end
					end
				end
			end
		end
	end

	local function build_rural_pond(site, pond, water_node, beach_node)
		local center_x = site.origin.x + math.floor(city.plot_width / 2) + pond.x
		local center_z = site.origin.z + math.floor(city.plot_depth / 2) + pond.z
		local surface = city.get_ground_level(center_x, center_z, site.origin.y, 0, 0)
		local water_level = tonumber(core.get_mapgen_setting("water_level")) or 1
		local water_y = math.max(water_level + 1, surface - 3)

		for dx = -pond.radius_x, pond.radius_x do
			for dz = -pond.radius_z, pond.radius_z do
				local distance = (dx / pond.radius_x) ^ 2
					+ (dz / pond.radius_z) ^ 2
				if distance <= 1 then
					local x, z = center_x + dx, center_z + dz
					local ground = city.get_ground_level(x, z, site.origin.y, 0, 0)
					local top = ground - 1
					if distance <= 0.62 then
						local bottom = math.min(top, water_y) - 2
						rural_put(x, bottom, z, "bc_color:black")
						for y = bottom + 1, water_y do
							rural_put(x, y, z, water_node)
						end
						for y = water_y + 1, math.max(water_y + 4, top + 5) do
							rural_put(x, y, z, "air")
						end
					else
						rural_put(x, top, z, beach_node)
						for y = top + 1, top + 5 do
							rural_put(x, y, z, "air")
						end
					end
				end
			end
		end

		local bench = core.registered_nodes["bc_home_furniture:benchorange"] and "bc_home_furniture:benchorange"
		if bench then
			local bench_x = center_x + pond.radius_x + 2
			local bench_z = center_z
			local bench_y = city.get_ground_level(bench_x, bench_z, site.origin.y, 0, 0)
			-- Its back away from the pond.
			rural_put(bench_x, bench_y, bench_z, bench, 1)
		end
	end

	local rural_road_segments = {}
	for _, route in ipairs(rural_routes) do
		for index = 1, #route - 1 do
			local first, last = route[index], route[index + 1]
			local dx, dz = last.x - first.x, last.z - first.z
			rural_road_segments[#rural_road_segments + 1] = {
				x = first.x, z = first.z, dx = dx, dz = dz,
				length_squared = dx * dx + dz * dz,
			}
		end
	end

	local function near_rural_road(x, z)
		for _, segment in ipairs(rural_road_segments) do
			local progress = 0
			if segment.length_squared > 0 then
				progress = ((x - segment.x) * segment.dx
					+ (z - segment.z) * segment.dz) / segment.length_squared
				progress = math.max(0, math.min(1, progress))
			end
			local dx = x - segment.x - progress * segment.dx
			local dz = z - segment.z - progress * segment.dz
			if dx * dx + dz * dz <= 12 * 12 then return true end
		end
		return false
	end

	local function build_mountain_ring(site)
		local center_x = site.origin.x + math.floor(city.plot_width / 2)
		local center_z = site.origin.z + math.floor(city.plot_depth / 2)
		local radius, thickness = 150, 18
		local columns = {}
		local min_y, max_y = math.huge, -math.huge
		for dx = -radius - thickness, radius + thickness do
			for dz = -radius - thickness, radius + thickness do
				local roughness = math.sin(dx * 0.07 + dz * 0.11) * 6
					+ math.cos(dx * 0.12 - dz * 0.03) * 5
				local ridge_distance = math.sqrt(dx * dx + dz * dz)
				local offset = math.abs(ridge_distance - (radius + roughness))
				if offset <= thickness and not near_rural_road(dx, dz) then
					local slope = 1 - offset / thickness
					local height = math.floor(24 * slope ^ 0.8)
					if height > 0 then
						local x, z = center_x + dx, center_z + dz
						local base_y = city.get_ground_level(x, z,
							site.origin.y, 0, 0) - 1
						columns[#columns + 1] = {
							x = x, z = z, base_y = base_y, height = height,
						}
						min_y = math.min(min_y, base_y)
						max_y = math.max(max_y, base_y + height)
					end
				end
			end
		end
		if #columns == 0 then return end

		local vm = core.get_voxel_manip()
		local emin, emax = vm:read_from_map(
			V(center_x - radius - thickness, min_y, center_z - radius - thickness),
			V(center_x + radius + thickness, max_y, center_z + radius + thickness))
		local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
		local data = vm:get_data()
		local rock = core.get_content_id("bc_color:black")
		local snow = core.get_content_id("bc_color:white")
		for _, column in ipairs(columns) do
			for y = 0, column.height do
				local world_y = column.base_y + y
				local pos = V(column.x, world_y, column.z)
				if not core.is_protected or not core.is_protected(pos, "") then
					local content = column.height >= 19 and y >= column.height - 2
						and snow or rock
					data[area:index(column.x, world_y, column.z)] = content
				end
			end
		end
		vm:set_data(data)
		vm:write_to_map(true)
	end

	function city.build_rural_landscape(site)
		local water_node = core.registered_nodes["bc_water:blue_water_source"]
				and "bc_water:blue_water_source" or nil
		if not water_node then return false end
		local beach_node = core.registered_nodes["bc_bicolor:slab_yellow_onc_slab_yellow"]
				and "bc_bicolor:slab_yellow_onc_slab_yellow" or "bc_color:yellow"

		replace_legacy_city_trees(site)
		build_mountain_ring(site)
		for _, route in ipairs(rural_routes) do
			build_rural_road(site, route)
		end

		local center_x = site.origin.x + math.floor(city.plot_width / 2)
		local center_z = site.origin.z + math.floor(city.plot_depth / 2)
		for grove_index, grove in ipairs(groves) do
			for tree_index, offset in ipairs(grove_offsets) do
				local x = center_x + grove.x + offset[1]
				local z = center_z + grove.z + offset[2]
				local surface = city.get_ground_level(x, z, site.origin.y, 0, 0)
				local leaf_color = tree_leaf_colors[(tree_index + grove_index - 2)
					% #tree_leaf_colors + 1]
				build_cube_tree(x, surface, z, leaf_color, rural_put)
			end
		end

		for _, pond in ipairs(ponds) do
			build_rural_pond(site, pond, water_node, beach_node)
		end
		return true
	end
end
