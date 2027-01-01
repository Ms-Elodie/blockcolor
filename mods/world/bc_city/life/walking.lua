-- Villagers on foot stay off the carriageway and cross it on pedestrian crossings.
return function(city)
	local core, V = core, city.V

	local MARGIN, LIMIT = 60, 20000
	-- Crossing elsewhere is only for places no crossing leads to.
	local CARRIAGEWAY_COST = 40
	local sidewalks = {["bc_city:pavement"] = true, ["bc_city:road_crosswalk"] = true}
	local steps = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}

	local function is_carriageway(x, y, z)
		local name = core.get_node(V(x, y, z)).name
		local kind = city.road_kind and city.road_kind[name] or name
		return not sidewalks[kind] and kind:find("^bc_city:road") ~= nil
	end
	city.is_carriageway = is_carriageway

	local function open(x, y, z)
		local name = core.get_node(V(x, y, z)).name
		if core.get_item_group(name, "door") > 0 then return true end
		local def = core.registered_nodes[name]
		return def ~= nil and def.walkable == false
	end

	local function push(heap, item)
		local i = #heap + 1
		while i > 1 do
			local parent = math.floor(i / 2)
			if heap[parent].f <= item.f then break end
			heap[i], i = heap[parent], parent
		end
		heap[i] = item
	end

	local function pop(heap)
		local top, item = heap[1], table.remove(heap)
		local size, i = #heap, 1
		if size == 0 then return top end
		while true do
			local child = i * 2
			if child > size then break end
			if child < size and heap[child + 1].f < heap[child].f then child = child + 1 end
			if item.f <= heap[child].f then break end
			heap[i], i = heap[child], child
		end
		heap[i] = item
		return top
	end

	-- The blocks to walk through from one place to another, at feet level.
	function city.walk_route(from, to)
		local y = math.floor(from.y + 0.5)
		local sx, sz = math.floor(from.x + 0.5), math.floor(from.z + 0.5)
		local gx, gz = math.floor(to.x + 0.5), math.floor(to.z + 0.5)
		local min_x, max_x = math.min(sx, gx) - MARGIN, math.max(sx, gx) + MARGIN
		local min_z, max_z = math.min(sz, gz) - MARGIN, math.max(sz, gz) + MARGIN
		if core.load_area then
			core.load_area(V(min_x, y - 1, min_z), V(max_x, y + 1, max_z))
		end
		local width = max_x - min_x + 1
		local function key(x, z) return (z - min_z) * width + x - min_x end

		local start, goal = key(sx, sz), key(gx, gz)
		local cost, previous, done, ground = {[start] = 0}, {}, {}, {}
		local heap = {{f = 0, x = sx, z = sz, k = start}}
		local visited = 0
		while heap[1] and visited < LIMIT do
			local node = pop(heap)
			if node.k == goal then
				local path, k = {}, goal
				while k do
					table.insert(path, 1,
						V(k % width + min_x, y, math.floor(k / width) + min_z))
					k = previous[k]
				end
				return path
			end
			if not done[node.k] then
				done[node.k], visited = true, visited + 1
				for _, step in ipairs(steps) do
					local x, z = node.x + step[1], node.z + step[2]
					if x >= min_x and x <= max_x and z >= min_z and z <= max_z then
						local k = key(x, z)
						if ground[k] == nil then
							ground[k] = (k == goal or open(x, y, z) and open(x, y + 1, z))
								and (is_carriageway(x, y - 1, z) and CARRIAGEWAY_COST
									or sidewalks[core.get_node(V(x, y - 1, z)).name] and 1
									or 1.2)
								or false
						end
						if ground[k] and not done[k] then
							-- A small price per turn keeps the way straight.
							local turn = node.dx and (node.dx ~= step[1]
								or node.dz ~= step[2]) and 0.01 or 0
							local total = cost[node.k] + ground[k] + turn
							if not cost[k] or total < cost[k] then
								cost[k], previous[k] = total, node.k
								push(heap, {f = total + math.abs(x - gx) + math.abs(z - gz),
									x = x, z = z, k = k, dx = step[1], dz = step[2]})
							end
						end
					end
				end
			end
		end
	end

	-- Whether a way steps on the road outside of a crossing.
	function city.jaywalks(path)
		for _, pos in ipairs(path) do
			if is_carriageway(pos.x, pos.y - 1, pos.z) then return true end
		end
		return false
	end
end
