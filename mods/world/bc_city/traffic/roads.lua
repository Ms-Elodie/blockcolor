-- The roads outside the neighbourhood loops, where through traffic drives.
return function(city)
	-- The blocks vehicles drive on, including those of the road kit.
	city.road_surfaces = {
		["bc_color:black"] = true,
		["bc_color:white"] = true,
		["bc_city:road"] = true,
		["bc_city:road_line"] = true,
		["bc_city:road_crosswalk"] = true,
		["bc_city:road_stopline"] = true,
		["bc_city:road_paint_st"] = true,
		["bc_city:road_paint_op"] = true,
		["bc_city:pavement"] = true,
	}
	-- The kit block each road kit node is a variant of, filled by blocks.lua.
	city.road_kind = {}

	-- Lines along the middle of the roads, as {x, z} from the village origin.
	-- They follow the paving done in world/environment.lua.
	local layouts = {
		classic = {
			{{1, 24}, {122, 24}},
			{{1, 80}, {122, 80}},
			{{28, 24}, {28, 80}},
			{{92, 24}, {92, 80}},
			{{178, 0}, {122, 0}, {122, 139}, {1, 139}},
			{{131, 22}, {122, 22}, {122, 46}, {131, 46}},
			{{131, 70}, {122, 70}, {122, 94}, {131, 94}},
		},
		island = {
			{{1, 88}, {178, 88}},
			{{122, 1}, {122, 174}},
			{{29, 88}, {29, 173}},
			{{59, 88}, {59, 173}},
			{{89, 88}, {89, 173}},
			{{1, 114}, {122, 114}},
			{{1, 155}, {122, 155}},
			{{131, 21}, {122, 21}, {122, 45}, {149, 45}},
			{{131, 69}, {122, 69}, {122, 107}, {149, 107}},
			{{149, 125}, {122, 125}, {122, 139}, {149, 139}},
			{{79, 74}, {117, 74}},
			{{113, 54}, {122, 54}, {122, 68}, {113, 68}},
			{{127, 144}, {141, 144}, {141, 148}},
			{{166, 11}, {166, 72}},
			{{153, 41}, {178, 41}},
		},
	}
	-- World positions: the bridges to the small islands (see bc_core/mapgen.lua).
	local bridges = {
		{{268, 0}, {316, 0}}, {{-268, 0}, {-316, 0}},
		{{34, 268}, {34, 316}}, {{34, -268}, {34, -316}},
	}

	-- Crossing point of two lines, if they cross or touch.
	local function crossing(a, b, c, d)
		local rx, rz, sx, sz = b[1] - a[1], b[2] - a[2], d[1] - c[1], d[2] - c[2]
		local det = rx * sz - rz * sx
		if det == 0 then return end
		local t = ((c[1] - a[1]) * sz - (c[2] - a[2]) * sx) / det
		local u = ((c[1] - a[1]) * rz - (c[2] - a[2]) * rx) / det
		if t >= 0 and t <= 1 and u >= 0 and u <= 1 then
			return {a[1] + rx * t, a[2] + rz * t}
		end
	end

	-- Turns road lines into a network of junctions and the links between them.
	local function network(lines)
		local segments, points = {}, {}
		local function add_point(p)
			for _, q in ipairs(points) do
				if math.abs(p[1] - q[1]) < 0.01 and math.abs(p[2] - q[2]) < 0.01 then
					return
				end
			end
			points[#points + 1] = p
		end
		for _, line in ipairs(lines) do
			for i = 2, #line do segments[#segments + 1] = {line[i - 1], line[i]} end
			for _, p in ipairs(line) do add_point(p) end
		end
		for i, s in ipairs(segments) do
			for j = i + 1, #segments do
				local p = crossing(s[1], s[2], segments[j][1], segments[j][2])
				if p then add_point(p) end
			end
		end
		local links, length = {}, 0
		for _, s in ipairs(segments) do
			local a, b = s[1], s[2]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local size = dx * dx + dz * dz
			local on = {}
			for i, p in ipairs(points) do
				local t = ((p[1] - a[1]) * dx + (p[2] - a[2]) * dz) / size
				if t > -0.001 and t < 1.001 and math.abs((p[1] - a[1]) * dz
						- (p[2] - a[2]) * dx) / math.sqrt(size) < 0.01 then
					on[#on + 1] = {index = i, t = t}
				end
			end
			table.sort(on, function(u, v) return u.t < v.t end)
			for i = 2, #on do
				local u, v = on[i - 1].index, on[i].index
				links[u], links[v] = links[u] or {}, links[v] or {}
				local known
				for _, other in ipairs(links[u]) do
					if other == v then known = true end
				end
				if not known then
					links[u][#links[u] + 1], links[v][#links[v] + 1] = v, u
					length = length + (on[i].t - on[i - 1].t) * math.sqrt(size)
				end
			end
		end
		return points, links, length
	end

	-- A junction to drive to after the link from one junction to another:
	-- any of the others, and back only at a dead end.
	function city.next_node(route, from, to)
		local choices = {}
		for _, node in ipairs(route.links[to]) do
			if node ~= from then choices[#choices + 1] = node end
		end
		if #choices == 0 then return from end
		return choices[math.random(#choices)]
	end

	-- The points of the right lane to pass at junction "to".
	function city.lane_points(route, from, to, after)
		local a, b, c = route.nodes[from], route.nodes[to], route.nodes[after]
		if from == after then
			return {city.keep_right({a, b}, 1.5)[2], city.keep_right({b, a}, 1.5)[1]}
		end
		return {city.keep_right({a, b, c}, 1.5)[2]}
	end

	local cache = {}

	-- Each route is a road network. "terrain" routes follow the ground,
	-- the others stay at village level.
	function city.road_routes(site)
		if cache[site] then return cache[site] end
		local island = site.island_world
		if island == nil then island = city.island_world end
		local routes = {}
		local function add(lines, dx, dz, spacing, terrain)
			local moved = {}
			for i, line in ipairs(lines) do
				moved[i] = {}
				for j, p in ipairs(line) do moved[i][j] = {p[1] + dx, p[2] + dz} end
			end
			local nodes, links, length = network(moved)
			routes[#routes + 1] = {nodes = nodes, links = links, terrain = terrain,
				cars = math.max(1, math.floor(length / spacing))}
		end
		add(layouts[island and "island" or "classic"], site.origin.x, site.origin.z, 30)
		if island and site.rural_enabled ~= false then
			local center_x = site.origin.x + math.floor(city.plot_width / 2)
			local center_z = site.origin.z + math.floor(city.plot_depth / 2)
			for _, road in ipairs(city.rural_routes or {}) do
				local points = {}
				for i, point in ipairs(road) do points[i] = {point.x, point.z} end
				add({points}, center_x, center_z, 50, true)
			end
			for _, bridge in ipairs(bridges) do add({bridge}, 0, 0, 50, true) end
		end
		cache[site] = routes
		return routes
	end
end
