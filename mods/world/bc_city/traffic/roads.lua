-- The roads outside the neighbourhood loops, where through traffic drives.
return function(city)
	-- The blocks vehicles drive on, including those of the road kit.
	city.road_surfaces = {
		["bc_color:black"] = true,
		["bc_color:white"] = true,
		["bc_city:road"] = true,
		["bc_city:road_line"] = true,
		["bc_city:road_crosswalk"] = true,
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

	local function length_of(points)
		local total = 0
		for i = 2, #points do
			local dx = points[i][1] - points[i - 1][1]
			local dz = points[i][2] - points[i - 1][2]
			total = total + math.sqrt(dx * dx + dz * dz)
		end
		return total
	end

	local cache = {}

	-- Each route is a closed loop: one way in the right lane, then back.
	-- "terrain" routes follow the ground, the others stay at village level.
	function city.road_routes(site)
		if cache[site] then return cache[site] end
		local island = site.island_world
		if island == nil then island = city.island_world end
		local routes = {}
		local function add(points, dx, dz, lane, terrain)
			local forward, backward = {}, {}
			for i, point in ipairs(points) do
				forward[i] = {point[1] + dx, point[2] + dz}
				backward[#points + 1 - i] = forward[i]
			end
			local loop = city.keep_right(forward, lane)
			for _, point in ipairs(city.keep_right(backward, lane)) do
				loop[#loop + 1] = point
			end
			routes[#routes + 1] = {loop = loop, terrain = terrain,
				cars = math.max(1, math.floor(length_of(forward) / 50))}
		end
		for _, road in ipairs(layouts[island and "island" or "classic"]) do
			add(road, site.origin.x, site.origin.z, 1.5)
		end
		if island and site.rural_enabled ~= false then
			local center_x = site.origin.x + math.floor(city.plot_width / 2)
			local center_z = site.origin.z + math.floor(city.plot_depth / 2)
			for _, road in ipairs(city.rural_routes or {}) do
				local points = {}
				for i, point in ipairs(road) do points[i] = {point.x, point.z} end
				add(points, center_x, center_z, 1.5, true)
			end
			for _, bridge in ipairs(bridges) do add(bridge, 0, 0, 1.5, true) end
		end
		cache[site] = routes
		return routes
	end
end
