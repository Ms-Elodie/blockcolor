-- Parking lots, and the village rule: half of the adults drive, half walk.
return function(city)
	local core, V = core, city.V

	local WALK_SPEED = 2.2
	-- Seconds at the wheel before a walker may take over, and then on foot.
	local DRIVE_TIME = {60, 150}
	local REST_TIME = 60
	local DAY_START, DAY_END = 0.23, 0.78
	local PARKING_VERSION = 2
	-- Height of the car above the feet level, and of the driver in the car.
	local CAR_LIFT, SEAT_HEIGHT = 0.25, 6
	local colours = {"e53935", "1e88e5", "fdd835", "43a047", "8e24aa", "fb8c00"}

	-- Positions are {x, z}, relative to the village origin. Cars enter a lot from
	-- its road "entry", follow the aisle at the "gate" depth and back into a slot.
	-- Every slot holds a villager's car, waiting for its turn on the road.
	local layouts = {
		classic = {
			roads = {
				{0, 24, 123, 24}, {0, 80, 123, 80}, {28, 24, 28, 80},
				{92, 24, 92, 80}, {122, 0, 122, 139}, {0, 139, 122, 139},
				{122, 46, 153, 46},
			},
			lots = {
				{name = "home_a", area = {32, 49, 55, 55}, entry = {28, 54},
					gate = {33, 54},
					slots = {{38, 50}, {43, 50}, {48, 50}, {53, 50}}},
				{name = "home_c", area = {96, 49, 118, 55}, entry = {92, 54},
					gate = {97, 54},
					slots = {{101, 50}, {105, 50}, {109, 50}, {114, 50}}},
				{name = "services", area = {154, 38, 178, 56}, entry = {153, 46},
					gate = {155, 46}, road = {136, 43, 153, 49},
					slots = {{159, 40}, {165, 40}, {171, 40},
						{159, 53}, {165, 53}, {171, 53}}},
			},
		},
		island = {
			roads = {
				{0, 88, 179, 88}, {122, 0, 122, 175}, {29, 88, 29, 175},
				{59, 88, 59, 175}, {89, 88, 89, 175}, {0, 114, 125, 114},
				{0, 155, 125, 155},
			},
			lots = {
				{name = "home_a", area = {34, 76, 55, 84}, entry = {45, 88},
					gate = {45, 83},
					slots = {{37, 78}, {41, 78}, {49, 78}, {53, 78}}},
				{name = "home_c", area = {60, 76, 76, 84}, entry = {68, 88},
					gate = {68, 83},
					slots = {{62, 78}, {66, 78}, {70, 78}, {74, 78}}},
				{name = "services", area = {154, 92, 176, 101}, entry = {165, 88},
					gate = {165, 99},
					slots = {{158, 94}, {162, 94}, {168, 94}, {172, 94}}},
			},
		},
	}

	local GARAGE_VERSION = 1
	local services = {"police", "hospital", "fire", "taxi", "post"}
	local liveries = {police = "police", hospital = "ambulance",
		fire = "firetruck", taxi = "taxi", post = "post"}
	local service_colours = {police = "blue", hospital = "white", fire = "red",
		taxi = "yellow", post = "yellow"}

	-- A garage next to each public service: the vehicle players may borrow waits
	-- in the first slot, and the villagers working there park in the others.
	local function add_garage(layout, service, area, entry, gate, road, slots)
		layout.lots[#layout.lots + 1] = {name = "garage_" .. service,
			service = service, area = area, road = road, entry = entry,
			gate = gate, slots = slots}
	end

	for _, island in ipairs({false, true}) do
		local layout = island and layouts.island or layouts.classic
		local doors = {police = 18, hospital = 42, fire = 66,
			taxi = island and 104 or 90}
		for _, service in ipairs(services) do
			local z = doors[service]
			if z then
				-- Connector roads are centred three or four blocks past the doors.
				local middle = z + (island and 3 or 4)
				local right = island and 151 or 153
				-- Cars are 1.6 blocks wide: half blocks keep them clear of the walls.
				local slots = {{147.5, z - 4}, {149.5, z - 4}}
				if not island then slots[3] = {151.5, z - 4} end
				layout.roads[#layout.roads + 1] = {122, middle, right, middle}
				add_garage(layout, service, {146, z - 8, right, z},
					{149, middle}, {149, z + 2},
					{136, z + 1, right, z + (island and 6 or 7)}, slots)
			elseif service == "post" and not island then
				add_garage(layout, service, {68, 124, 76, 132}, {72, 139},
					{72, 134}, {68, 133, 76, 135},
					{{70, 128}, {72, 128}, {74, 128}})
			end
		end
	end

	-- Older villages have their post office in the column of the public services.
	layouts.old_classic = {roads = {}, lots = {}}
	for _, road in ipairs(layouts.classic.roads) do
		table.insert(layouts.old_classic.roads, road)
	end
	table.insert(layouts.old_classic.roads, {122, 139, 145, 139})
	for _, lot in ipairs(layouts.classic.lots) do
		if lot.service ~= "post" then
			table.insert(layouts.old_classic.lots, lot)
		end
	end
	add_garage(layouts.old_classic, "post", {141, 124, 149, 132}, {145, 139},
		{145, 134}, {141, 133, 149, 137}, {{143, 128}, {145, 128}, {147, 128}})

	local function layout_of(site)
		local island = site.island_world
		if island == nil then island = city.island_world end
		if island then return layouts.island end
		for _, building in ipairs(site.public_buildings or {}) do
			if building.key == "post" and building.x - site.origin.x >= 120 then
				return layouts.old_classic
			end
		end
		return layouts.classic
	end

	local function garage_of(site, service)
		for _, lot in ipairs(layout_of(site).lots) do
			if lot.service == service then return lot end
		end
	end

	-- The service a villager works for: the adults of the first houses.
	function city.job_of(site, house, role)
		local service = services[house]
		local lot = service and (role == 1 or role == 2) and garage_of(site, service)
		if lot and lot.slots[role + 1] then return service end
	end

	city.service_liveries = liveries

	-- Where the service vehicle of a public building waits.
	function city.service_spot(site, building)
		local lot = site.garages and site.garages[building.key]
			and garage_of(site, building.key)
		if lot then
			return V(site.origin.x + lot.slots[1][1], building.y + 0.25,
				site.origin.z + lot.slots[1][2]), math.pi
		end
		return V(building.x + math.floor(building.width / 2), building.y + 0.25,
			building.z + 2), nil
	end

	-- Road network.

	local function key_of(point)
		return point[1] .. "," .. point[2]
	end

	local function on_segment(point, road)
		return point[1] >= road[1] and point[1] <= road[3]
			and point[2] >= road[2] and point[2] <= road[4]
	end

	local function road_path(layout, from, to)
		local links, points = {}, {}
		local function add(list, point)
			points[key_of(point)] = point
			list[#list + 1] = point
		end
		for _, road in ipairs(layout.roads) do
			local horizontal = road[2] == road[4]
			local axis = horizontal and 1 or 2
			local list = {}
			add(list, {road[1], road[2]})
			add(list, {road[3], road[4]})
			for _, other in ipairs(layout.roads) do
				if (other[2] == other[4]) ~= horizontal then
					local cross = horizontal and {other[1], road[2]}
						or {road[1], other[2]}
					if on_segment(cross, road) and on_segment(cross, other) then
						add(list, cross)
					end
				end
			end
			if on_segment(from, road) then add(list, from) end
			if on_segment(to, road) then add(list, to) end
			table.sort(list, function(a, b) return a[axis] < b[axis] end)
			for i = 2, #list do
				local a, b = key_of(list[i - 1]), key_of(list[i])
				local length = list[i][axis] - list[i - 1][axis]
				if a ~= b then
					links[a], links[b] = links[a] or {}, links[b] or {}
					links[a][b], links[b][a] = length, length
				end
			end
		end

		local start, goal = key_of(from), key_of(to)
		local distance, previous, done = {[start] = 0}, {}, {}
		while true do
			local best
			for key, value in pairs(distance) do
				if not done[key] and (not best or value < distance[best]) then best = key end
			end
			if not best then return nil end
			if best == goal then break end
			done[best] = true
			for key, length in pairs(links[best] or {}) do
				local total = distance[best] + length
				if not distance[key] or total < distance[key] then
					distance[key], previous[key] = total, best
				end
			end
		end
		local path, key = {}, goal
		while key do
			table.insert(path, 1, points[key] or from)
			key = previous[key]
		end
		return path
	end

	-- Shifts a road path to the right hand side of the road.
	local function keep_right(path, offset)
		local function right(a, b)
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local length = math.sqrt(dx * dx + dz * dz)
			return dz / length, -dx / length
		end
		local result = {}
		for i, point in ipairs(path) do
			local x, z, ax, az = point[1], point[2], nil, nil
			if i > 1 then
				ax, az = right(path[i - 1], point)
				x, z = x + ax * offset, z + az * offset
			end
			if path[i + 1] then
				local bx, bz = right(point, path[i + 1])
				if not ax or math.abs(ax - bx) + math.abs(az - bz) > 0.01 then
					x, z = x + bx * offset, z + bz * offset
				end
			end
			result[i] = {x, z}
		end
		return result
	end

	city.keep_right = keep_right

	-- The point of the road a villager reaches in a straight line from their door.
	local function road_access(layout, point)
		local best, best_distance
		for _, road in ipairs(layout.roads) do
			local found, distance
			if road[2] == road[4] and point[1] >= road[1] and point[1] <= road[3] then
				found, distance = {point[1], road[2]}, math.abs(point[2] - road[2])
				-- walking far in depth would cross the neighbouring houses
				if distance > 8 then found = nil end
			elseif road[1] == road[3] and point[2] >= road[2] and point[2] <= road[4] then
				found, distance = {road[1], point[2]}, math.abs(point[1] - road[1])
			end
			if found and (not best_distance or distance < best_distance) then
				best, best_distance = found, distance
			end
		end
		return best
	end

	local function append(path, points)
		for _, point in ipairs(points) do path[#path + 1] = point end
		return path
	end

	local function slot_side(lot, slot, distance)
		local sign = lot.gate[2] > slot[2] and 1 or -1
		return {slot[1], slot[2] + sign * distance}
	end

	local function walk_path(layout, access, lot, slot)
		local road = road_path(layout, access, lot.entry)
		if not road then return nil end
		return append(keep_right(road, 3),
			{lot.gate, {slot[1], lot.gate[2]}, slot_side(lot, slot, 2)})
	end

	local function out_path(lot, slot)
		return {slot, {slot[1], lot.gate[2]}, lot.gate, lot.entry}
	end

	local function home_path(layout, from, lot, slot)
		local road = road_path(layout, from, lot.entry)
		if not road then return nil end
		return append(keep_right(road, 1.5),
			{lot.gate, {slot[1], lot.gate[2]}, slot})
	end

	-- Where a cruising driver may head: the parking entries and the road ends.
	local function destinations(layout)
		local list = {}
		for _, lot in ipairs(layout.lots) do list[#list + 1] = lot.entry end
		for _, road in ipairs(layout.roads) do
			list[#list + 1] = {road[1], road[2]}
			list[#list + 1] = {road[3], road[4]}
		end
		return list
	end

	-- A new stretch from the road point "from", avoiding U-turns when possible.
	local function cruise_leg(layout, from, heading)
		local list = destinations(layout)
		local fallback
		for _ = 1, 8 do
			local to = list[math.random(#list)]
			local road = key_of(to) ~= key_of(from) and road_path(layout, from, to)
			if road and #road > 1 then
				local dx, dz = road[2][1] - road[1][1], road[2][2] - road[1][2]
				local path = keep_right(road, 1.5)
				local leg = {path = path, road = road, node = to}
				if not heading or dx * heading[1] + dz * heading[2] >= 0 then
					return leg
				end
				fallback = leg
			end
		end
		return fallback
	end

	local function reversed(path)
		local result = {}
		for i = #path, 1, -1 do result[#result + 1] = path[i] end
		return result
	end

	-- A turn at the wheel, as a list of steps.
	function city.plan_trip(site, house, lot, slot_index)
		local layout = layout_of(site)
		local door = city.at(house, math.floor(house.width / 2), -1)
		local door_point = {door.x - site.origin.x, door.z - site.origin.z}
		local access = road_access(layout, door_point)
		if not access then return nil end
		local slot = lot.slots[slot_index]
		local to_car = walk_path(layout, access, lot, slot)
		if not to_car or not road_path(layout, lot.entry, lot.entry) then return nil end
		table.insert(to_car, 1, door_point)
		-- From the door to the lot, cross the roads on the crossings.
		local way = city.walk_route and city.walk_route(
			V(door.x, site.origin.y, door.z),
			V(site.origin.x + lot.gate[1], site.origin.y, site.origin.z + lot.gate[2]))
		if way then
			local walk = {}
			for i, pos in ipairs(way) do
				walk[i] = {pos.x - site.origin.x, pos.z - site.origin.z}
			end
			to_car = append(walk, {{slot[1], lot.gate[2]}, slot_side(lot, slot, 2)})
		end
		local beside = to_car[#to_car]
		return {
			{kind = "go", pos = door},
			{kind = "walk", path = to_car},
			{kind = "board", at = slot},
			{kind = "drive", path = out_path(lot, slot), reverse = true},
			{kind = "cruise"},
			{kind = "drive", home = true},
			{kind = "leave", at = beside},
			{kind = "walk", path = reversed(to_car)},
			{kind = "go", pos = city.at(house, math.floor(house.width / 2),
				math.floor(house.depth / 2)), last = true},
		}, door
	end

	-- Cars.

	city.village_cars, city.trips = {}, {}
	-- Slots whose car a player has taken.
	local taken = {}
	local drive_colours = {e53935 = "red", ["1e88e5"] = "blue",
		fdd835 = "yellow", ["43a047"] = "green", ["8e24aa"] = "pink",
		fb8c00 = "orange"}

	-- A player's car left in a slot keeps villagers' cars out of it.
	local function occupied(pos)
		for _, object in ipairs(core.get_objects_inside_radius(pos, 2.5)) do
			local entity = object:get_luaentity()
			if entity and entity.name and entity.name:find("^bc_cars:") then
				return true
			end
		end
		return false
	end
	city.car_occupied = occupied

	-- Swaps a parked car for one the player can drive, and seats them in it.
	function city.give_car(object, name, player)
		if not player or not player:is_player() or player:get_attach() then
			return false
		end
		local pos = object:get_pos()
		local car = core.add_entity(V(pos.x, pos.y + 0.5, pos.z), name)
		if not car then return false end
		car:set_yaw(object:get_yaw())
		object:remove()
		car:get_luaentity():on_rightclick(player)
		return true
	end

	local function alive(object)
		return object and object:get_pos() ~= nil
	end

	local function car_position(site, point)
		return V(site.origin.x + point[1], site.origin.y + CAR_LIFT,
			site.origin.z + point[2])
	end

	local function feet_position(site, point, half)
		return V(site.origin.x + point[1], site.origin.y - 0.5 + half,
			site.origin.z + point[2])
	end

	local function add_car(site, lot, index)
		local colour = colours[(index + (lot.name == "home_c" and 3 or 0) - 1)
			% #colours + 1]
		local object = core.add_entity(car_position(site, lot.slots[index]),
			"bc_city:village_car",
			lot.service and "service:" .. lot.service or colour)
		if object then
			-- parked cars face away from the aisle
			object:set_yaw(lot.gate[2] > lot.slots[index][2] and math.pi or 0)
		end
		return object
	end

	local function slot_key(site, lot, index)
		return site.id .. ":" .. lot.name .. ":" .. index
	end

	-- Whether this vehicle is the one to move when several wait for each other.
	local function breaks_circle(self, leader)
		local first, other = tostring(self.object), leader
		for _ = 1, 12 do
			if not other or not other.object then return false end
			if other.object == self.object then return first == tostring(self.object) end
			if tostring(other.object) < first then first = tostring(other.object) end
			other = other.leader
		end
		return false
	end

	-- Vehicles never drive into each other: the one behind, or the one whose way
	-- is crossed, waits. Returns the vehicle it waits for.
	function city.vehicle_ahead(self, pos, direction)
		self.heading, self.leader = direction, nil
		for _, obj in ipairs(core.get_objects_inside_radius(pos, 3)) do
			local other = obj:get_luaentity()
			if obj ~= self.object and other and other.heading
					and (other.name == "bc_city:car"
						or other.name == "bc_city:village_car") then
				local at = obj:get_pos()
				local dx, dz = at.x - pos.x, at.z - pos.z
				local ahead = dx * direction.x + dz * direction.z
				local side = math.abs(dx * direction.z - dz * direction.x)
				local in_the_way
				if direction.x * other.heading.x + direction.z * other.heading.z > 0.7 then
					-- Side by side, only one of the two waits.
					in_the_way = side < 1.2 and (ahead > 0.05 or ahead >= -0.05
						and tostring(obj) < tostring(self.object))
				else
					in_the_way = side < 1.4 and ahead > 0.3 and ahead < 2.4
				end
				if in_the_way and not breaks_circle(self, other) then
					self.leader = other
					return other
				end
			end
		end
	end

	-- At a crossroads without signs, give way to the vehicle coming from the
	-- right. A waiting vehicle counts as stopped, so nobody waits for ever.
	function city.gives_way(self, pos, direction)
		for _, obj in ipairs(core.get_objects_inside_radius(pos, 5)) do
			local other = obj:get_luaentity()
			if obj ~= self.object and other and other.heading and not other.stopped
					and (other.name == "bc_city:car"
						or other.name == "bc_city:village_car") then
				local at = obj:get_pos()
				local dx, dz = at.x - pos.x, at.z - pos.z
				local ahead = dx * direction.x + dz * direction.z
				local right = dx * direction.z - dz * direction.x
				local leftward = other.heading.z * direction.x
					- other.heading.x * direction.z
				if ahead > 0.5 and ahead < 4.5 and right > 0.5 and right < 4.5
						and leftward > 0.7 then
					return true
				end
			end
		end
		return false
	end

	local junction_lists = setmetatable({}, {__mode = "k"})

	-- The crossroads of the road network, as squares. Junctions close to each
	-- other are the same crossroads.
	local function junctions_of(site)
		local routes = city.road_routes(site)
		if junction_lists[routes] then return junction_lists[routes] end
		local list = {}
		for _, route in ipairs(routes) do
			for index, node in ipairs(route.nodes or {}) do
				if #(route.links[index] or {}) >= 3 then
					local found
					for _, junction in ipairs(list) do
						if math.abs(junction.x - node[1]) <= 8
								and math.abs(junction.z - node[2]) <= 8 then
							found = junction
						end
					end
					if found then
						found.min_x, found.max_x = math.min(found.min_x, node[1]),
							math.max(found.max_x, node[1])
						found.min_z, found.max_z = math.min(found.min_z, node[2]),
							math.max(found.max_z, node[2])
						found.x, found.z = (found.min_x + found.max_x) / 2,
							(found.min_z + found.max_z) / 2
					else
						list[#list + 1] = {x = node[1], z = node[2], cars = {},
							min_x = node[1], max_x = node[1], min_z = node[2], max_z = node[2]}
					end
				end
			end
		end
		junction_lists[routes] = list
		return list
	end

	local function inside(junction, pos, margin)
		return pos.x >= junction.min_x - 3.5 - margin
			and pos.x <= junction.max_x + 3.5 + margin
			and pos.z >= junction.min_z - 3.5 - margin
			and pos.z <= junction.max_z + 3.5 + margin
	end

	function city.junction_at(pos)
		if not city.road_routes then return nil end
		for _, site in ipairs(city.sites or {}) do
			for _, junction in ipairs(junctions_of(site)) do
				if inside(junction, pos, 0) then return junction end
			end
		end
	end

	-- A vehicle only enters a crossroads when nobody is crossing it from another
	-- direction, and never stops in the middle of it.
	function city.enter_junction(self, pos, direction)
		local junction = city.junction_at(pos)
		local entering = not junction
	junction = junction or city.junction_at(
			vector.add(pos, vector.multiply(direction, 3)))
		if not junction then return true end
		if entering then
			for object, heading in pairs(junction.cars) do
				local at = object:get_pos()
				local other = at and object:get_luaentity()
				if not at or not inside(junction, at, 2.5) then
					junction.cars[object] = nil
				elseif object ~= self.object and math.abs(heading.x * direction.x
						+ heading.z * direction.z) < 0.7
						-- A vehicle waiting before the crossroads does not hold it.
						and not (other and other.stopped and not inside(junction, at, 0)) then
					return false
				end
			end
		end
		junction.cars[self.object] = junction.cars[self.object] or direction
		return true
	end

	-- Whether a vehicle has not moved for so long that it should be taken away,
	-- sooner when no player is near enough to see it go.
	function city.is_gridlocked(self, dtime)
		local p = self.object:get_pos()
		if not self.anchor or vector.distance(p, self.anchor) > 1 then
			self.anchor, self.idle = p, 0
			return false
		end
		self.idle = self.idle + dtime
		if self.idle < 40 then return false end
		if self.idle > 90 then return true end
		for _, player in ipairs(core.get_connected_players()) do
			if vector.distance(player:get_pos(), p) < 12 then return false end
		end
		return true
	end

	-- The one way every city vehicle drives: road signs, lights, crossings,
	-- priority and queues. Moves towards the goal and returns true once there.
	function city.drive_car(self, p, goal, dtime)
		local v = vector.subtract(goal, p)
		local free = self.free
		if city.obey_road and city.obey_road(self, p, v, dtime) then
			self.stopped, self.leader = true, nil
			return false
		end
		-- An arrow or a barrier has just changed the way of this vehicle.
		if not free and self.free then return false end
		local length = ((self.slow or 0) > 0 and 2.5 or 5) * math.min(dtime, 0.5)
		if vector.length(v) <= length then
			self.object:set_pos(goal)
			return true
		end
		local direction = vector.normalize(v)
		local leader = city.vehicle_ahead(self, p, direction)
		if leader then
			self.stopped, self.wait = leader.stopped, 0
			return false
		end
		if self.yielding ~= false and not city.junction_at(p)
				and city.gives_way(self, p, direction) then
			self.yielding = (self.yielding or 0) + dtime
			if self.yielding < 4 then
				self.stopped = true
				return false
			end
		end
		self.yielding = nil
		local blocked, parked = false, false
		for _, obj in ipairs(core.get_objects_inside_radius(
				vector.add(p, vector.multiply(direction, 2)), 1.3)) do
			-- Drivers and passengers are part of their vehicle.
			if obj ~= self.object and not (obj.get_attach and obj:get_attach()) then
				local other = obj:get_luaentity()
				if not other or (other.name ~= "bc_city:car"
						and other.name ~= "bc_city:village_car") then
					blocked = true
				elseif not other.heading then
					parked = true
				end
			end
		end
		-- People are waited for; a vehicle parked in the way only for a while.
		self.wait = (blocked or parked) and (self.wait or 0) + dtime or 0
		self.stopped = false
		if blocked or parked and self.wait < 4 then
			return false
		end
		-- After a long wait, go in rather than keeping the town stuck. The wait
		-- is only forgotten once the crossroads is free again.
		if city.enter_junction(self, p, direction) then
			self.junction_wait = nil
		elseif (self.junction_wait or 0) < 12 then
			self.junction_wait = (self.junction_wait or 0) + dtime
			self.stopped = true
			return false
		end
		if not self.reversing then
			self.object:set_rotation(V(0, core.dir_to_yaw(direction), 0))
		end
		self.object:set_pos(vector.add(p, vector.multiply(direction, length)))
		return false
	end

	core.register_entity("bc_city:village_car", {
		initial_properties = {
			visual = "mesh",
			mesh = "driftcar.obj",
			backface_culling = false,
			physical = false,
			static_save = false,
			collisionbox = {-0.7, -0.6, -0.7, 0.7, 0.6, 0.7},
		},
		on_activate = function(self, colour)
			self.colour = colour ~= "" and colour or colours[1]
			self.service = self.colour:match("^service:(%a+)$")
			self.object:set_armor_groups({immortal = 1})
			local livery = self.service and driftcar
				and driftcar.services[liveries[self.service]]
			self.object:set_properties(livery
				and {mesh = livery.mesh, textures = livery.textures}
				or {textures = bc_core.vehicle_textures(self.colour)})
		end,
		on_rightclick = function(self, clicker)
			city.take_car(self.object, self.colour, clicker)
		end,
	})

	-- Swaps a parked car for one the player can drive, and seats them in it.
	function city.take_car(object, colour, player)
		local key
		for slot, car in pairs(city.village_cars) do
			if car == object then key = slot break end
		end
		local service = colour:match("^service:(%a+)$")
		if not key or not city.give_car(object, service
				and "bc_cars:" .. liveries[service]
				or "bc_cars:driftcar" .. drive_colours[colour], player) then
			return
		end
		-- Its owner may already be walking to it.
		if city.trips[key] then city.cancel_trip(city.trips[key]) end
		city.village_cars[key], taken[key] = nil, true
	end

	-- Puts a car back in every free resident slot near a player.
	function city.update_parked_cars()
		if not city.traffic_enabled then return end
		local players = core.get_connected_players()
		for _, site in ipairs(city.sites) do
			for _, lot in ipairs(layout_of(site).lots) do
				if site.parking and site.parking[lot.name] then
					-- The first slot of a garage is for the borrowable vehicle.
					for index = lot.service and 2 or 1, #lot.slots do
						local key = slot_key(site, lot, index)
						if not city.trips[key] and not alive(city.village_cars[key]) then
							local pos = car_position(site, lot.slots[index])
							local nearest = math.huge
							for _, player in ipairs(players) do
								nearest = math.min(nearest,
									vector.distance(player:get_pos(), pos))
							end
							-- A taken car is only replaced out of the player's sight.
							if nearest < 80 and (not taken[key] or nearest > 30)
									and not occupied(pos) then
								city.village_cars[key], taken[key] =
									add_car(site, lot, index), nil
							end
						end
					end
				end
			end
		end
	end

	local timer = 0
	core.register_globalstep(function(dtime)
		timer = timer + dtime
		if timer < 2 then return end
		timer = 0
		city.update_parked_cars()
		city.balance_drivers(2)
	end)

	-- Trips.

	local function finish_trip(self)
		local trip = self.trip
		self.trip = nil
		city.trips[trip.car_key] = nil
		self.rest = REST_TIME
	end

	function city.cancel_trip(self)
		local trip = self.trip
		if not trip then return end
		if trip.riding then self.object:set_detach() end
		-- Without their car, the villager goes back to their front door.
		if trip.away then
			self.object:set_pos(V(trip.door.x, trip.door.y - 0.5 + self.half,
				trip.door.z))
		end
		-- The car in use is removed; a free one reappears in its slot.
		if alive(trip.car) then trip.car:remove() end
		finish_trip(self)
		self.anim = nil
	end

	function city.forget_trip(self)
		local trip = self.trip
		if alive(trip.car) then trip.car:remove() end
		finish_trip(self)
	end

	function city.disable_driving()
		local drivers = {}
		for _, resident in pairs(city.trips) do drivers[resident] = true end
		for resident in pairs(drivers) do city.cancel_trip(resident) end
		for key, car in pairs(city.village_cars) do
			if alive(car) then car:remove() end
			city.village_cars[key] = nil
		end
	end

	function city.start_trip(self, site)
		local house = site.houses[city.home_of
			and city.home_of(site, self.house, self.role) or self.house]
		if not house or not site.parking then return false end
		local lots = layout_of(site).lots
		local car_lot, car_index, best
		-- Employees drive their service vehicle out of its garage.
		local job = city.job_of(site, self.house, self.role)
		if job and not site.parking["garage_" .. job] then job = nil end
		for _, lot in ipairs(lots) do
			if site.parking[lot.name] and lot.service == job then
				for index, slot in ipairs(lot.slots) do
					local distance = math.abs(site.origin.x + slot[1] - house.x)
						+ math.abs(site.origin.z + slot[2] - house.z)
					local key = slot_key(site, lot, index)
					-- Each employee has their own place in the garage.
					if (not job or index == self.role + 1)
							and not city.trips[key] and not taken[key]
							and not occupied(car_position(site, slot))
							and (not best or distance < best) then
						car_lot, car_index, best = lot, index, distance
					end
				end
			end
		end
		if not car_lot then return false end
		local steps, door = city.plan_trip(site, house, car_lot, car_index)
		if not steps then return false end
		local car_key = slot_key(site, car_lot, car_index)
		self.trip = {steps = steps, index = 1, door = door, lot = car_lot,
			slot = car_index, car_key = car_key, time = 0,
			limit = math.random(DRIVE_TIME[1], DRIVE_TIME[2])}
		city.trips[car_key] = self
		return true
	end

	-- Players at the wheel near the village take a driver's place.
	local function player_drivers(site)
		local count = 0
		for _, player in ipairs(core.get_connected_players()) do
			local parent = player.get_attach and player:get_attach()
			local entity = parent and parent:get_luaentity()
			if entity and entity.name and entity.name:find("^bc_cars:")
					and entity.driver == player:get_player_name()
					and vector.distance(player:get_pos(), site.origin) < 250 then
				count = count + 1
			end
		end
		return count
	end

	local function can_drive(resident)
		return not resident.trip and (resident.rest or 0) <= 0
			and not resident.task and #resident.queue == 0
			and not resident.following_player and not resident.riding
			-- Trips start at the front door.
			and not (city.is_away and city.is_away(resident))
	end

	-- Keeps half of the adults at the wheel. When a walker wants to drive, the
	-- driver who has driven the longest goes to park first.
	function city.balance_drivers(elapsed)
		if not city.traffic_enabled then return end
		local hour = core.get_timeofday()
		local day = hour > DAY_START and hour < DAY_END
		for _, site in ipairs(city.sites) do
			local adults, drivers, walkers, parking = 0, {}, {}, 0
			for _, resident in pairs(city.live or {}) do
				if resident.city_id == site.id and (resident.role == 1 or resident.role == 2)
						and resident.object:get_pos() then
					adults = adults + 1
					local trip = resident.trip
					if trip then
						trip.time = trip.time + elapsed
						if not trip.parked then
							if trip.park then parking = parking + 1
							else drivers[#drivers + 1] = resident end
						end
					else
						resident.rest = math.max(0, (resident.rest or 0) - elapsed)
						if can_drive(resident) then walkers[#walkers + 1] = resident end
					end
				end
			end
			local quota = day
				and math.max(0, math.floor(adults / 2) - player_drivers(site)) or 0
			table.sort(drivers, function(a, b) return a.trip.time > b.trip.time end)
			if #drivers > quota then
				for i = 1, #drivers - quota do drivers[i].trip.park = true end
			elseif #drivers + parking < quota then
				if #walkers > 0 then
					city.start_trip(walkers[math.random(#walkers)], site)
				end
			elseif parking == 0 and #walkers > 0 and drivers[1]
					and drivers[1].trip.time >= drivers[1].trip.limit then
				drivers[1].trip.park = true
			end
		end
	end

	-- Moves along the path; returns true once at its end.
	local function follow(trip, object, speed, dtime, position, turn)
		local path = trip.path
		local pos = object:get_pos()
		local budget = speed * math.min(dtime, 0.5)
		while path[trip.point] do
			local target = position(path[trip.point])
			local dx, dy, dz = target.x - pos.x, target.y - pos.y, target.z - pos.z
			local length = math.sqrt(dx * dx + dy * dy + dz * dz)
			if length > 0.01 then turn(dx, dz) end
			if length > budget then
				local ratio = budget / length
				object:set_pos(V(pos.x + dx * ratio, pos.y + dy * ratio,
					pos.z + dz * ratio))
				return false
			end
			pos, budget, trip.point = target, budget - length, trip.point + 1
		end
		object:set_pos(pos)
		return true
	end

	local function yaw_of(dx, dz)
		return core.dir_to_yaw(V(dx, 0, dz))
	end

	-- Called while the villager has no walking task of their own.
	function city.trip_step(self, dtime)
		local trip, site = self.trip, city.get_site(self.city_id)
		local step = trip.steps[trip.index]
		if not step then finish_trip(self) return end
		local function advance()
			trip.index, trip.path, trip.timer = trip.index + 1, nil, nil
			if not trip.steps[trip.index] then finish_trip(self) end
		end

		if step.kind == "go" then
			if not trip.going then
				trip.going = true
				if city.resident_go(self, {floor = true, pos = step.pos}) then return end
				if not step.last then city.cancel_trip(self) return end
			end
			trip.going = nil
			local pos = self.object:get_pos()
			if not step.last and (math.abs(pos.x - step.pos.x) > 2
					or math.abs(pos.z - step.pos.z) > 2) then
				city.cancel_trip(self)
				return
			end
			advance()
		elseif step.kind == "walk" then
			if not trip.path then
				trip.path, trip.point, trip.away = step.path, 1, true
			end
			city.resident_animate(self, "walk")
			if follow(trip, self.object, WALK_SPEED, dtime,
					function(point) return feet_position(site, point, self.half) end,
					function(dx, dz)
						self.object:set_rotation(V(0, yaw_of(dx, dz), 0))
					end) then
				-- The last walk ends at the front door.
				if trip.steps[trip.index + 1].last then trip.away = false end
				city.resident_animate(self, "stand")
				advance()
			end
		elseif step.kind == "board" then
			if not alive(trip.car) then
				local car = city.village_cars[trip.car_key]
				trip.car = alive(car) and car or add_car(site, trip.lot, trip.slot)
				city.village_cars[trip.car_key] = nil
			end
			if not trip.car then city.cancel_trip(self) return end
			self.object:set_attach(trip.car, "", {x = 0, y = SEAT_HEIGHT, z = 0},
				{x = 0, y = 0, z = 0})
			trip.riding = true
			-- Boarding a service vehicle is going on duty.
			if trip.lot.service and city.set_uniform then city.set_uniform(self, true) end
			city.resident_animate(self, "sit")
			advance()
		elseif step.kind == "drive" or step.kind == "cruise" then
			if not alive(trip.car) then city.cancel_trip(self) return end
			local layout = layout_of(site)
			local car = trip.car:get_luaentity()
			if not car then return end
			if step.kind == "cruise" then
				if trip.park and not trip.path then advance() return end
				if not trip.path then
					local leg = cruise_leg(layout, trip.node, trip.heading)
					if not leg then trip.park = true return end
					trip.leg, trip.path, trip.point = leg, leg.path, 1
				end
			elseif not trip.path then
				if step.home then
					trip.path = home_path(layout, trip.node, trip.lot,
						trip.lot.slots[trip.slot])
					trip.point = 1
					if not trip.path then city.cancel_trip(self) return end
				else
					trip.path, trip.point = step.path, 2
				end
			end
			-- The route to the destination is set: arrows do not change it.
			car.object, car.fixed = trip.car, true
			-- cars reverse out of their slot
			car.reversing = step.reverse and trip.point <= 2
			if city.drive_car(car, trip.car:get_pos(),
					car_position(site, trip.path[trip.point]), dtime) then
				local reached = trip.point
				trip.point = reached + 1
				if step.kind == "cruise" then
					local leg = trip.leg
					if reached > 1 then
						local a, b = leg.road[reached - 1], leg.road[reached]
						trip.heading = {b[1] - a[1], b[2] - a[2]}
					end
					-- Asked to park: head home from this corner.
					if trip.park or not trip.path[trip.point] then
						trip.node, trip.path = leg.road[reached], nil
						if trip.park then advance() end
					end
				elseif not trip.path[trip.point] then
					if step.home then
						-- A parked car is no longer traffic.
						car.heading, car.stopped, car.wait, car.cell = nil, nil, nil, nil
						car.slow, car.light, car.crossing, car.hold = nil, nil, nil, nil
						car.leader = nil
					else
						local lot = trip.lot
						trip.node = lot.entry
						trip.heading = {lot.entry[1] - lot.gate[1], lot.entry[2] - lot.gate[2]}
					end
					advance()
				end
			elseif city.is_gridlocked(car, dtime) then
				city.cancel_trip(self)
			end
		elseif step.kind == "leave" then
			self.object:set_detach()
			trip.riding, trip.parked = false, true
			if trip.lot.service and city.set_uniform then city.set_uniform(self, false) end
			self.object:set_pos(feet_position(site, step.at, self.half))
			city.resident_animate(self, "stand")
			-- The car stays in its slot for the next driver.
			city.village_cars[trip.car_key] = trip.car
			trip.car = nil
			advance()
		end
	end

	-- Construction.

	local function lot_areas(lot)
		return lot.road and {lot.area, lot.road} or {lot.area}
	end

	-- Old villages may have been built on by the player: only pave empty ground.
	local function empty_ground(site, lot, top)
		local ground = {["bc_color:green"] = true, ["bc_color:black"] = true,
			["bc_color:white"] = true, ["bc_city:road"] = true,
			["bc_city:road_line"] = true, ["bc_city:road_crosswalk"] = true,
			["bc_city:road_stopline"] = true,
			["bc_city:road_paint_st"] = true,
			["bc_city:road_paint_op"] = true,
			["bc_city:pavement"] = true}
		for index, area in ipairs(lot_areas(lot)) do
			-- Eaves above the apron of a garage do not matter.
			local height_limit = index == 1 and top or 1
			for x = area[1], area[3] do
				for z = area[2], area[4] do
					local pos = V(site.origin.x + x, site.origin.y - 1, site.origin.z + z)
					if not ground[core.get_node(pos).name] then return false end
					for height = 0, height_limit do
						local node = core.registered_nodes[core.get_node(
							V(pos.x, site.origin.y + height, pos.z)).name]
						if not node or node.walkable then return false end
					end
				end
			end
		end
		return true
	end

	local function pave(site, x, z, name)
		city.put(V(site.origin.x + x, site.origin.y - 1, site.origin.z + z), name)
		city.put(V(site.origin.x + x, site.origin.y, site.origin.z + z), "air")
		city.put(V(site.origin.x + x, site.origin.y + 1, site.origin.z + z), "air")
	end

	local function build_lot(site, lot)
		if lot.road then
			local road = lot.road
			for x = road[1], road[3] do
				for z = road[2], road[4] do
					pave(site, x, z, (z == road[2] or z == road[4])
						and "bc_city:pavement" or "bc_city:road")
				end
			end
		end
		local area = lot.area
		for x = area[1], area[3] do
			for z = area[2], area[4] do
				local border = x == area[1] or x == area[3]
					or z == area[2] or z == area[4]
				pave(site, x, z, border and "bc_color:white" or "bc_city:road")
			end
		end
		for _, slot in ipairs(lot.slots) do
			for depth = -1, 1 do
				pave(site, slot[1] - 2, slot[2] + depth, "bc_color:white")
				pave(site, slot[1] + 2, slot[2] + depth, "bc_color:white")
			end
		end
		local row = math.floor((lot.slots[1][2] + lot.gate[2]) / 2)
		city.put_letters(V(site.origin.x
			+ math.floor((area[1] + area[3] - 6) / 2),
			site.origin.y - 1, site.origin.z + row), "PARKING", "white")
	end

	function city.build_parking(site)
		if site.parking_version == PARKING_VERSION then return end
		site.parking = {}
		site.garage_version = nil
		for _, lot in ipairs(layout_of(site).lots) do
			-- Service lots are garages, built below.
			if not lot.service then
				if empty_ground(site, lot) then
					build_lot(site, lot)
					site.parking[lot.name] = true
				else
					city.log("warning", "No room for the parking lot " .. lot.name
						.. " in city " .. tostring(site.id))
				end
			end
		end
		site.parking_version = PARKING_VERSION
		city.build_garages(site)
		city.save()
	end

	local function build_garage(site, lot)
		local road, area = lot.road, lot.area
		for x = road[1], road[3] do
			for z = road[2], road[4] do
				pave(site, x, z, (z == road[4] and lot.service ~= "post")
					and "bc_city:pavement" or "bc_city:road")
			end
		end
		local colour = service_colours[lot.service]
		local o = site.origin
		for x = area[1], area[3] do
			for z = area[2], area[4] do
				pave(site, x, z, "bc_city:road")
				local wall = x == area[1] or x == area[3] or z == area[2]
				for y = 0, 2 do
					-- The front stays open under its beam.
					local solid = wall or (y == 2 and z == area[4])
					city.put(V(o.x + x, o.y + y, o.z + z),
						solid and "bc_color:" .. colour or "air")
				end
				city.put(V(o.x + x, o.y + 3, o.z + z), "bc_color:black")
			end
		end
		if city.put_letters then
			local start = area[1] + math.floor((area[3] - area[1] + 1 - 6) / 2)
			city.put_letters(V(o.x + start + 5, o.y + 2, o.z + area[4]),
				"GARAGE", colour == "white" and "red" or "white", -1)
		end
	end

	function city.build_garages(site)
		if site.garage_version == GARAGE_VERSION or not site.parking then return end
		site.garages = {}
		for _, lot in ipairs(layout_of(site).lots) do
			if lot.service then
				if empty_ground(site, lot, 3) then
					build_garage(site, lot)
					site.garages[lot.service], site.parking[lot.name] = true, true
				else
					city.log("warning", "No room for the garage " .. lot.service
						.. " in city " .. tostring(site.id))
				end
			end
		end
		site.garage_version = GARAGE_VERSION
		city.save()
	end

	city.parking_layout = layout_of
end
