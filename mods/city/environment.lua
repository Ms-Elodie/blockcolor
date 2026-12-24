return function(city)
	local core, V = core, city.V
	local MARGIN, RING = 8, 26

	local function ground_level(cx, cz, start)
		local heights = {}
		for x = 0, city.width, 8 do
			for z = 0, city.depth, 8 do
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

	local function shape_terrain(o)
		local pad = MARGIN + RING
		local minp = V(o.x - pad, o.y - 12, o.z - pad)
		local maxp = V(o.x + city.width + pad, o.y + 30, o.z + city.depth + pad)
		local vm = core.get_voxel_manip()
		local emin, emax = vm:read_from_map(minp, maxp)
		local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
		local data = vm:get_data()
		local air = core.CONTENT_AIR
		local grass = core.get_content_id("color:green")
		local rock = core.get_content_id("color:black")
		local snow = core.get_content_id("color:white")

		for x = minp.x, maxp.x do
			for z = minp.z, maxp.z do
				local dx = math.max(o.x - MARGIN - x, x - (o.x + city.width + MARGIN), 0)
				local dz = math.max(o.z - MARGIN - z, z - (o.z + city.depth + MARGIN), 0)
				local distance = math.sqrt(dx * dx + dz * dz)
				if distance == 0 then
					for y = minp.y, maxp.y do
						local i = area:index(x, y, z)
						if y >= o.y then
							data[i] = air
						elseif y == o.y - 1 then
							data[i] = grass
						elseif data[i] == air or y > o.y - 5 then
							data[i] = rock
						end
					end
				elseif distance <= RING then
					local shape = math.sin(math.min(1, distance / RING) * math.pi)
					local top = o.y - 1 + math.floor(shape
						* (11 + 4 * math.sin(x * 0.17) + 3 * math.cos(z * 0.21)))
					for y = minp.y, top do
						local i = area:index(x, y, z)
						if data[i] == air or y >= o.y - 1 then
							if data[i] == air or y == top then
								data[i] = y >= o.y + 10 and snow
									or (y >= top - 2 and grass or rock)
							end
						end
					end
				end
			end
		end
		vm:set_data(data)
		vm:write_to_map(true)
	end

	local function shape_extension_plot(o)
		local minp = V(o.x, o.y - 12, o.z)
		local maxp = V(o.x + city.width, o.y + 30, o.z + city.depth)
		local vm = core.get_voxel_manip()
		local emin, emax = vm:read_from_map(minp, maxp)
		local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
		local air = core.CONTENT_AIR
		local grass = core.get_content_id("color:green")
		local rock = core.get_content_id("color:black")
		local data = vm:get_data()

		for x = o.x, o.x + city.width do
			for z = o.z, o.z + city.depth do
				for y = minp.y, maxp.y do
					local i = area:index(x, y, z)
					data[i] = y >= o.y and air or y == o.y - 1 and grass or rock
				end
			end
		end
		vm:set_data(data)
		vm:write_to_map(true)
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

	local function decorate(o)
		for x = -6, city.width + 6 do
			for z = 21, 27 do
				local stripe = z == 24 and x % 4 < 2
				local pavement = z == 21 or z == 27
				city.put(V(o.x + x, o.y - 1, o.z + z),
					(pavement or stripe) and "color:white" or "color:black")
			end
		end

		for x = 2, city.width, 13 do
			for _, z in ipairs({20, 28}) do
				if x ~= 15 and x ~= 41 then
					city.put(V(o.x + x, o.y, o.z + z), "fence:black")
					city.put(V(o.x + x, o.y + 1, o.z + z), "fence:black")
					city.put(V(o.x + x, o.y + 2, o.z + z), "light:yellow")
				end
			end
		end

		-- A small green square, paths, trees and seating give the street a public space.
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

		for _, x in ipairs({-5, 28, city.width + 5}) do
			for _, z in ipairs({2, 10, 38, 46}) do
				local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
					or "flowers:yellow"
				city.put(V(o.x + x, o.y, o.z + z), tree)
			end
			city.put(V(o.x + x, o.y, o.z + 19), "hdb:benchorange")
		end
	end

	function city.build_environment(o)
		shape_terrain(o)
		decorate(o)
	end

	function city.build_extension_environment(o, anchor)
		shape_extension_plot(o)
		pave_road(o)

		if o.z == anchor.z then
			local first = math.min(o.x, anchor.x) + city.width + 1
			local last = math.max(o.x, anchor.x) - 1
			for x = first, last do
				for z = 21, 27 do
					city.put(V(x, o.y - 1, o.z + z), (z == 21 or z == 27)
						and "color:white" or "color:black")
					city.put(V(x, o.y, o.z + z), "air")
					city.put(V(x, o.y + 1, o.z + z), "air")
				end
			end
		else
			local first = math.min(o.z, anchor.z) + city.depth + 1
			local last = math.max(o.z, anchor.z) - 1
			for z = first, last do
				for x = 25, 31 do
					city.put(V(o.x + x, o.y - 1, z), (x == 25 or x == 31)
						and "color:white" or "color:black")
					city.put(V(o.x + x, o.y, z), "air")
					city.put(V(o.x + x, o.y + 1, z), "air")
				end
			end
		end
	end

	function city.get_ground_level(x, z, start)
		return ground_level(x, z, start)
	end
end
