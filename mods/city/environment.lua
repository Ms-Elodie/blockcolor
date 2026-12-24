return function(city)
	local core, V = core, city.V
	local MARGIN, CLEAR_MARGIN, RING = 8, 12, 26
	city.terrain_clearance = 512
	city.terrain_padding = CLEAR_MARGIN + RING
	city.terrain_shape_padding = MARGIN + RING

	local function ground_node(pos)
		local name = core.get_node(pos).name
		local def = core.registered_nodes[name]
		local is_liquid = def and def.liquidtype and def.liquidtype ~= "none"
		local is_ground = def and def.walkable and name ~= "color:orange" and name ~= "color:green"
		local green_over_cave = name == "color:green"
			and core.get_node(V(pos.x, pos.y - 4, pos.z)).name ~= "air"
		return is_ground or is_liquid or green_over_cave, is_liquid, name
	end

	local function ground_level(cx, cz, start)
		local heights = {}
		for x = 0, city.width, 8 do
			for z = 0, city.depth, 8 do
				for y = start + 40, start - 40, -1 do
					local pos = V(cx + x, y, cz + z)
					if ground_node(pos) then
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

	local function house_safe_put(houses, pos, name)
		if not protected_y(protected_column(houses, pos.x, pos.z), pos.y) then
			city.put(pos, name)
		end
	end

	local function shape_terrain(o)
		local pad = MARGIN + RING
		local protected_houses = house_bounds()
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
				local protected = protected_column(protected_houses, x, z)
				local dx = math.max(o.x - MARGIN - x, x - (o.x + city.width + MARGIN), 0)
				local dz = math.max(o.z - MARGIN - z, z - (o.z + city.depth + MARGIN), 0)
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
					local shape = math.sin(math.min(1, distance / RING) * math.pi)
					local top = o.y - 1 + math.floor(shape
						* (11 + 4 * math.sin(x * 0.17) + 3 * math.cos(z * 0.21)))
					for y = minp.y, top do
						local i = area:index(x, y, z)
						if not protected_y(protected, y) and (data[i] == air or y >= o.y - 1) then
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

		local clear_min = V(o.x - CLEAR_MARGIN, o.y, o.z - CLEAR_MARGIN)
		local clear_max = V(o.x + city.width + CLEAR_MARGIN,
			o.y + city.terrain_clearance, o.z + city.depth + CLEAR_MARGIN)
		local clear_vm = core.get_voxel_manip()
		local clear_emin, clear_emax = clear_vm:read_from_map(clear_min, clear_max)
		local clear_area = VoxelArea:new({MinEdge = clear_emin, MaxEdge = clear_emax})
		local clear_data = clear_vm:get_data()
		for x = clear_min.x, clear_max.x do
			for z = clear_min.z, clear_max.z do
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

	local function pave_road(o, put)
		for x = 0, city.width do
			for z = 21, 27 do
				local stripe = z == 24 and x % 4 < 2
				local pavement = z == 21 or z == 27
				put(V(o.x + x, o.y - 1, o.z + z),
					(pavement or stripe) and "color:white" or "color:black")
			end
		end
	end

	local function decorate(o)
		local houses = house_bounds()
		local function put(pos, name)
			house_safe_put(houses, pos, name)
		end
		for x = -6, city.width + 6 do
			for z = 21, 27 do
				local stripe = z == 24 and x % 4 < 2
				local pavement = z == 21 or z == 27
				put(V(o.x + x, o.y - 1, o.z + z),
					(pavement or stripe) and "color:white" or "color:black")
			end
		end

		for x = 2, city.width, 13 do
			for _, z in ipairs({20, 28}) do
				if x ~= 15 and x ~= 41 then
					put(V(o.x + x, o.y, o.z + z), "fence:black")
					put(V(o.x + x, o.y + 1, o.z + z), "fence:black")
					put(V(o.x + x, o.y + 2, o.z + z), "light:yellow")
				end
			end
		end

		-- A small green square, paths, trees and seating give the street a public space.
		for x = 26, 30 do
			for z = 30, 34 do
				put(V(o.x + x, o.y - 1, o.z + z), "color:green")
			end
		end
		for x = 26, 30 do
			put(V(o.x + x, o.y - 1, o.z + 32), "color:white")
		end
		for _, pos in ipairs({{27, 31}, {29, 31}, {27, 33}, {29, 33}}) do
			local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
				or "flowers:yellow"
			put(V(o.x + pos[1], o.y, o.z + pos[2]), tree)
		end
		put(V(o.x + 28, o.y, o.z + 30), "hdb:benchorange")
		put(V(o.x + 28, o.y, o.z + 34), "hdb:benchorange")

		for _, x in ipairs({-5, 28, city.width + 5}) do
			for _, z in ipairs({2, 10, 38, 46}) do
				local tree = core.registered_nodes["trees:normal_green"] and "trees:normal_green"
					or "flowers:yellow"
				put(V(o.x + x, o.y, o.z + z), tree)
			end
			put(V(o.x + x, o.y, o.z + 19), "hdb:benchorange")
		end
	end

	function city.build_environment(o)
		shape_terrain(o)
		decorate(o)
	end

	function city.build_extension_environment(o, anchor)
		shape_terrain(o)
		local houses = house_bounds()
		local function put(pos, name)
			house_safe_put(houses, pos, name)
		end
		pave_road(o, put)

		if o.z == anchor.z then
			local first = math.min(o.x, anchor.x) + city.width + 1
			local last = math.max(o.x, anchor.x) - 1
			for x = first, last do
				for z = 21, 27 do
					put(V(x, o.y - 1, o.z + z), (z == 21 or z == 27)
						and "color:white" or "color:black")
					put(V(x, o.y, o.z + z), "air")
					put(V(x, o.y + 1, o.z + z), "air")
				end
			end
		else
			local first = math.min(o.z, anchor.z) + 27
			local last = math.max(o.z, anchor.z) + 21
			for z = first, last do
				for x = 25, 31 do
					local shoulder = x == 25 or x == 31
					local lane_marking = x == 28 and z % 4 < 2
					put(V(o.x + x, o.y - 1, z),
						(shoulder or lane_marking) and "color:white" or "color:black")
					put(V(o.x + x, o.y, z), "air")
					put(V(o.x + x, o.y + 1, z), "air")
				end
			end
		end
	end

	function city.get_ground_level(x, z, start)
		return ground_level(x, z, start)
	end

	function city.extension_terrain_valid(origin, blocks, max_delta)
		local samples = 0
		for x = 4, city.width - 4, 8 do
			for z = 4, city.depth - 4, 8 do
				local px, pz = origin.x + x, origin.z + z
				local shaped = false
				for _, block in ipairs(blocks) do
					local b = block.origin
					local pad = city.terrain_shape_padding
					if px >= b.x - pad and px <= b.x + city.width + pad
							and pz >= b.z - pad and pz <= b.z + city.depth + pad then
						shaped = true
						break
					end
				end
				if not shaped then
					samples = samples + 1
					local found = false
					for y = origin.y + city.terrain_clearance, origin.y - 1 - max_delta, -1 do
						local ground, liquid, name = ground_node(V(px, y, pz))
						if name == "ignore" then return false end
						if ground then
							if liquid or math.abs(y - (origin.y - 1)) > max_delta then
								return false
							end
							found = true
							break
						end
					end
					if not found then return false end
				end
			end
		end
		return samples >= 6
	end
end
