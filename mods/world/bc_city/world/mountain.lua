-- Mountains all around the forest. Island worlds already have their own ring.
-- They only fill air above grass, so builds and water stay.
return function(city)
	local core, V = core, city.V
	local MOUNTAIN_VERSION = 1
	local WIDTH, MAX_HEIGHT = 52, 44
	local TILE = 64
	local pending = {}

	-- Relative to the center of the city.
	local function height_at(dx, dz, reach)
		local angle = (math.atan2 or math.atan)(dz, dx)
		local inner = reach + 5 + 3 * math.sin(angle * 9)
		local across = (math.sqrt(dx * dx + dz * dz) - inner) / WIDTH
		if across <= 0 or across >= 1 then return 0 end
		local peak = 28 + 10 * math.sin(angle * 5) + 6 * math.cos(angle * 11)
		local slope = math.sin(math.pi * across)
		local bumps = math.sin(dx * 0.31) * math.cos(dz * 0.27) * 3 * slope
		return math.max(0, math.min(MAX_HEIGHT,
			math.floor(peak * slope ^ 1.3 + bumps + 0.5)))
	end

	local function write(site, cx, cz, reach, tile)
		local base = site.origin.y - 1
		local vm = core.get_voxel_manip()
		local emin, emax = vm:read_from_map(
			V(tile.x, base - 24, tile.z),
			V(tile.x + TILE - 1, base + MAX_HEIGHT, tile.z + TILE - 1))
		local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
		local data = vm:get_data()
		local air = core.CONTENT_AIR
		local grass = core.get_content_id("bc_color:green")
		local natural = core.get_content_id("bc_bicolor:slab_green_onc_slab_orange")
		local rock = core.get_content_id("bc_color:black")
		local snow = core.get_content_id("bc_color:white")
		local trees = city.tree_content_ids and city.tree_content_ids() or {}

		for x = tile.x, tile.x + TILE - 1 do
			for z = tile.z, tile.z + TILE - 1 do
				local height = height_at(x - cx, z - cz, reach)
				local ground
				if height > 0 then
					for y = base + 24, base - 24, -1 do
						local id = data[area:index(x, y, z)]
						if id ~= air and not trees[id] then
							if id == grass or id == natural then ground = y end
							break
						end
					end
				end
				for y = (ground or math.huge) + 1, base + height do
					local index = area:index(x, y, z)
					if (data[index] == air or trees[data[index]])
							and not core.is_protected(V(x, y, z), "") then
						local level = y - base
						data[index] = level <= 12 and grass or level <= 27 and rock or snow
					end
				end
			end
		end
		vm:set_data(data)
		vm:write_to_map(true)
	end

	-- Square pieces of the map crossed by the ring.
	local function tiles_of(cx, cz, reach)
		local tiles = {}
		local outer = math.ceil(reach + 8 + WIDTH)
		for x = cx - outer, cx + outer, TILE do
			for z = cz - outer, cz + outer, TILE do
				local near_x = math.max(x - cx, cx - (x + TILE - 1), 0)
				local near_z = math.max(z - cz, cz - (z + TILE - 1), 0)
				local far_x = math.max(cx - x, x + TILE - 1 - cx)
				local far_z = math.max(cz - z, z + TILE - 1 - cz)
				if near_x * near_x + near_z * near_z <= outer * outer
						and far_x * far_x + far_z * far_z >= reach * reach then
					tiles[#tiles + 1] = {x = x, z = z}
				end
			end
		end
		return tiles
	end

	function city.build_mountains(site)
		if site.island_world or site.mountain_version == MOUNTAIN_VERSION
				or pending[site] then
			return
		end
		pending[site] = true
		local cx, cz, reach = city.forest_extent(site)
		cx, cz, reach = math.floor(cx), math.floor(cz), math.ceil(reach)
		local base = site.origin.y - 1
		local tiles, index = tiles_of(cx, cz, reach), 0

		local function next_tile()
			index = index + 1
			local tile = tiles[index]
			if not tile then
				pending[site] = nil
				site.mountain_version = MOUNTAIN_VERSION
				city.save()
				return
			end
			local ok, err = pcall(core.emerge_area,
				V(tile.x, base - 24, tile.z),
				V(tile.x + TILE - 1, base + MAX_HEIGHT, tile.z + TILE - 1),
				function(_, _, remaining)
					if remaining ~= 0 then return end
					core.after(0, function()
						write(site, cx, cz, reach, tile)
						core.after(0.2, next_tile)
					end)
				end)
			if not ok then
				pending[site] = nil
				city.log("warning", "Could not raise the mountains: " .. tostring(err))
			end
		end

		next_tile()
	end
end
