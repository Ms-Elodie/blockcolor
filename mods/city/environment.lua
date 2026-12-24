return function(city)
	local core, V = core, city.V
	local MARGIN, CLEAR_MARGIN, RING = 8, 12, 26
	city.terrain_clearance = 128
	city.terrain_padding = CLEAR_MARGIN + RING

	local function ground_level(cx, cz, start)
		local heights = {}
		for x = 0, city.plot_width, 8 do
			for z = 0, city.plot_depth, 8 do
				for y = start + 40, start - 40, -1 do
					local pos = V(cx + x, y, cz + z)
					local name = core.get_node(pos).name
					local def = core.registered_nodes[name]
					local is_liquid = def and def.liquidtype and def.liquidtype ~= "none"
					local is_ground = def and def.walkable and name ~= "color:orange" and name ~= "color:green"
					local green_over_cave = name == "color:green"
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
		end
		return houses
	end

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

	local function shape_terrain(o)
		local pad = MARGIN + RING
		local protected_houses = house_bounds()
		local minp = V(o.x - pad, o.y - 12, o.z - pad)
		local maxp = V(o.x + city.plot_width + pad, o.y + 48,
			o.z + city.plot_depth + pad)
		local air = core.CONTENT_AIR
		local grass = core.get_content_id("color:green")
		local rock = core.get_content_id("color:black")
		local snow = core.get_content_id("color:white")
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
									elseif data[i] == air or y > o.y - 5 then
										data[i] = rock
									end
								end
							end
						elseif distance <= RING then
							local noise = 3 * math.sin(x * 0.17) + 2 * math.cos(z * 0.21)
							local height = distance <= RING - 5
								and 38 + noise
								or (38 + noise) * (RING - distance) / 5
							local top = o.y - 1 + math.max(1, math.floor(height))
							for y = minp.y, top do
								local i = area:index(x, y, z)
								if not protected_y(protected, y) then
									if data[i] == air or y >= o.y - 1 then
										if data[i] == air or y == top then
											data[i] = y >= o.y + 28 and snow
												or (y >= top - 2 and grass or rock)
										end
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
		local chunk_size = 16
		local first_x = math.floor(clear_min.x / chunk_size) * chunk_size
		local first_z = math.floor(clear_min.z / chunk_size) * chunk_size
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

	local function pave_road(o)
		for x = 0, city.width do
			for z = 21, 27 do
				local stripe = z == 24 and x % 4 < 2
				local pavement = z == 21 or z == 27
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(pavement or stripe) and "color:white" or "color:black")
			end
		end
	end

	local function pave_connector_x(o, first, last, road_z)
		for x = first, last do
			for z = road_z, road_z + 6 do
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(z == road_z or z == road_z + 6) and "color:white" or "color:black")
				city.put(V(o.x + x, o.y, o.z + z), "air")
				city.put(V(o.x + x, o.y + 1, o.z + z), "air")
			end
		end
	end

	local function pave_connector_z(o, road_x, first, last)
		for z = first, last do
			for x = road_x, road_x + 6 do
				local shoulder = x == road_x or x == road_x + 6
				local marking = x == road_x + 3 and z % 4 < 2
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(shoulder or marking) and "color:white" or "color:black")
				city.put(V(o.x + x, o.y, o.z + z), "air")
				city.put(V(o.x + x, o.y + 1, o.z + z), "air")
			end
		end
	end

	local function decorate_neighborhood(o)
		pave_road(o)
		for x = 2, city.width, 13 do
			for _, z in ipairs({20, 28}) do
				if x ~= 15 and x ~= 41 then
					city.put(V(o.x + x, o.y, o.z + z), "fence:black")
					city.put(V(o.x + x, o.y + 1, o.z + z), "fence:black")
					city.put(V(o.x + x, o.y + 2, o.z + z), "light:yellow")
				end
			end
		end

		for x = 26, 30 do
			for z = 30, 34 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "color:green")
			end
		end
		for x = 26, 30 do
			city.put(V(o.x + x, o.y - 1, o.z + 32), "color:white")
		end
		for _, pos in ipairs({{27, 31}, {29, 31}, {27, 33}, {29, 33}}) do
			local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
				or "flowers:yellow"
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), tree)
		end
		city.put(V(o.x + 28, o.y, o.z + 30), "hdb:benchorange")
		city.put(V(o.x + 28, o.y, o.z + 34), "hdb:benchorange")

		local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
			or "flowers:yellow"
		for _, x in ipairs({-5, 28}) do
			for _, z in ipairs({2, 10, 38, 46}) do
				city.put(V(o.x + x, o.y, o.z + z), tree)
			end
			city.put(V(o.x + x, o.y, o.z + 19), "hdb:benchorange")
		end
	end

	local function decorate_services(o)
		for z = 0, 103 do
			for x = 120, 125 do
				local shoulder = x == 120 or x == 125
				local marking = x == 122 and z % 4 < 2
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(shoulder or marking) and "color:white" or "color:black")
			end
		end

		for _, z in ipairs({20, 44, 68, 92}) do
			pave_connector_x(o, 120, 135, z - 1)
		end
		pave_connector_x(o, 120, 140, 108)
		pave_connector_x(o, 120, 151, 123)
		pave_connector_x(o, 120, 151, 137)

		for x = 126, 151 do
			for z = 142, 175 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "color:green")
			end
		end
		for x = 127, 150 do
			for z = 157, 159 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "color:white")
			end
		end
		for z = 143, 175 do
			for x = 137, 139 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "color:white")
			end
		end
		for _, pos in ipairs({{130, 148}, {146, 148}, {130, 168}, {146, 168}}) do
			local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
				or "flowers:yellow"
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), tree)
		end
		for _, pos in ipairs({{134, 152}, {142, 152}, {134, 164}, {142, 164}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "hdb:benchorange")
		end
		for x = 143, 147 do
			for z = 162, 166 do
				local edge = x == 143 or x == 147 or z == 162 or z == 166
				city.put(V(o.x + x, o.y - 1, o.z + z),
					edge and "color:white" or "color:blue")
			end
		end
		for _, pos in ipairs({{128, 145}, {149, 145}, {128, 172}, {149, 172}}) do
			city.put(V(o.x + pos[1], o.y, o.z + pos[2]), "light:yellow")
		end
		for x = 128, 149, 4 do
			city.put(V(o.x + x, o.y, o.z + 144), "flowers:pink")
			city.put(V(o.x + x, o.y, o.z + 173), "flowers:yellow")
		end

		local lot = city.player_lot
		local left, right = lot.x, lot.x + lot.width - 1
		local front, back = lot.z, lot.z + lot.depth - 1
		for x = left, right do
			if x < left + 11 or x > left + 16 then
				city.put(V(o.x + x, o.y - 1, o.z + front), "color:white")
			end
			city.put(V(o.x + x, o.y - 1, o.z + back), "color:white")
		end
		for z = front + 1, back - 1 do
			city.put(V(o.x + left, o.y - 1, o.z + z), "color:white")
			city.put(V(o.x + right, o.y - 1, o.z + z), "color:white")
		end
		for x = left + 11, left + 16 do
			for z = front - 4, front - 1 do
				local shoulder = z == front - 4 or z == front - 1
				city.put(V(o.x + x, o.y - 1, o.z + z),
					shoulder and "color:white" or "color:black")
			end
		end
		local label = "YOUR HOME"
		local label_x = left + math.floor((lot.width - #label) / 2)
		city.put_letters(V(o.x + label_x, o.y - 1, o.z + front + 5),
			label, "white")
	end

	function city.build_environment(o)
		shape_terrain(o)
		for _, offset in ipairs(city.neighborhood_offsets) do
			decorate_neighborhood(V(o.x + offset.x, o.y, o.z + offset.z))
		end
		for _, z in ipairs({21, 77}) do
			pave_connector_x(o, 56, 63, z)
			pave_connector_x(o, 120, 125, z)
		end
		for x = 124, city.plot_width - 1 do
			for z = 0, 3 do
				local shoulder = z == 0 or z == 3
				local marking = z == 2 and x % 4 < 2
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(shoulder or marking) and "color:white" or "color:black")
				city.put(V(o.x + x, o.y, o.z + z), "air")
				city.put(V(o.x + x, o.y + 1, o.z + z), "air")
			end
		end
		for _, x in ipairs({25, 89}) do
			pave_connector_z(o, x, 27, 76)
		end
		decorate_services(o)
	end

	local mapgen_terrain_nodes = {
		"color:black", "color:blue", "color:green", "color:orange",
		"color:red", "color:white", "color:yellow",
		"comboblock:slab_orange_onc_slab_orange",
		"comboblock:slab_green_onc_slab_orange",
		"comboblock:slab_yellow_onc_slab_yellow",
		"comboblock:slab_black_onc_slab_black",
		"comboblock:slab_white_onc_slab_orange",
		"comboblock:slab_white_onc_slab_white",
		"comboblock:slab_blue_onc_slab_blue",
		"stairs:stair_white",
		"trees:big_green", "trees:normal_red", "trees:small_yellow",
		"trees:big_blue", "trees:normal_pink", "trees:normal_black",
		"trees:small_white",
		"water:blue_water_source", "water:blue_water_flowing",
		"water:red_water_source", "water:red_water_flowing",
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

	function city.get_ground_level(x, z, start)
		return ground_level(x, z, start)
	end
end
