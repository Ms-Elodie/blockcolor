-- Parking lots, and adult villagers who drive between them.
return function(city)
	local core, V = core, city.V

	local WALK_SPEED, DRIVE_SPEED = 2.2, 5
	local MAX_TRIPS = 2
	local TRIP_CHANCE = 0.2
	local PARKING_VERSION = 2
	-- Height of the car above the feet level, and of the driver in the car.
	local CAR_LIFT, SEAT_HEIGHT = 0.25, 6
	local colours = {"e53935", "1e88e5", "fdd835", "43a047", "8e24aa", "fb8c00"}

	-- Positions are {x, z}, relative to the village origin. Cars enter a lot from
	-- its road "entry", follow the aisle at the "gate" depth and back into a slot.
	-- The first "cars" slots belong to resident cars; the others are for visits.
	local layouts = {
		classic = {
			roads = {
				{0, 24, 123, 24}, {0, 80, 123, 80}, {28, 24, 28, 80},
				{92, 24, 92, 80}, {122, 0, 122, 139}, {0, 139, 122, 139},
				{122, 46, 153, 46},
			},
			lots = {
				{name = "home_a", area = {32, 49, 55, 55}, entry = {28, 54},
					gate = {33, 54}, cars = 3,
					slots = {{38, 50}, {43, 50}, {48, 50}, {53, 50}}},
				{name = "home_c", area = {96, 49, 118, 55}, entry = {92, 54},
					gate = {97, 54}, cars = 3,
					slots = {{101, 50}, {105, 50}, {109, 50}, {114, 50}}},
				{name = "services", area = {154, 38, 178, 56}, entry = {153, 46},
					gate = {155, 46}, cars = 0, road = {136, 43, 153, 49},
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
					gate = {45, 83}, cars = 3,
					slots = {{37, 78}, {41, 78}, {49, 78}, {53, 78}}},
				{name = "home_c", area = {60, 76, 76, 84}, entry = {68, 88},
					gate = {68, 83}, cars = 3,
					slots = {{62, 78}, {66, 78}, {70, 78}, {74, 78}}},
				{name = "services", area = {154, 92, 176, 101}, entry = {165, 88},
					gate = {165, 99}, cars = 0,
					slots = {{158, 94}, {162, 94}, {168, 94}, {172, 94}}},
			},
		},
	}

	local function layout_of(site)
		local island = site.island_world
		if island == nil then island = city.island_world end
		return island and layouts.island or layouts.classic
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

	local function drive_path(layout, lot, slot, goal_lot, goal)
		local road = road_path(layout, lot.entry, goal_lot.entry)
		if not road then return nil end
		local path = {slot, {slot[1], lot.gate[2]}, lot.gate}
		append(path, keep_right(road, 1.5))
		return append(path, {goal_lot.gate, {goal[1], goal_lot.gate[2]}, goal})
	end

	local function reversed(path)
		local result = {}
		for i = #path, 1, -1 do result[#result + 1] = path[i] end
		return result
	end

	-- The whole outing, as a list of steps.
	function city.plan_trip(site, house, lot, slot_index, goal_lot, goal_index)
		local layout = layout_of(site)
		local door = city.at(house, math.floor(house.width / 2), -1)
		local door_point = {door.x - site.origin.x, door.z - site.origin.z}
		local access = road_access(layout, door_point)
		if not access then return nil end
		local slot, goal = lot.slots[slot_index], goal_lot.slots[goal_index]
		local to_car = walk_path(layout, access, lot, slot)
		local drive = drive_path(layout, lot, slot, goal_lot, goal)
		if not to_car or not drive then return nil end
		table.insert(to_car, 1, door_point)
		local beside = to_car[#to_car]
		local stroll = {goal_lot.gate[1], goal_lot.gate[2]}
		local parked = slot_side(goal_lot, goal, 2)
		return {
			{kind = "go", pos = door},
			{kind = "walk", path = to_car},
			{kind = "board", at = slot},
			{kind = "drive", path = drive},
			{kind = "leave", at = parked},
			{kind = "walk", path = {{goal[1], goal_lot.gate[2]}, stroll}},
			{kind = "wait", time = 25},
			{kind = "walk", path = {{goal[1], goal_lot.gate[2]}, parked}},
			{kind = "board", at = goal},
			{kind = "drive", path = reversed(drive)},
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
			"bc_city:village_car", colour)
		if object then
			-- parked cars face away from the aisle
			object:set_yaw(lot.gate[2] > lot.slots[index][2] and math.pi or 0)
		end
		return object
	end

	local function slot_key(site, lot, index)
		return site.id .. ":" .. lot.name .. ":" .. index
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
			self.object:set_armor_groups({immortal = 1})
			self.object:set_properties({textures =
				bc_core.vehicle_textures(self.colour)})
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
		if not key or not city.give_car(object,
				"bc_cars:driftcar" .. drive_colours[colour], player) then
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
					for index = 1, lot.cars do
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
	end)

	-- Trips.

	local function finish_trip(self)
		local trip = self.trip
		self.trip = nil
		city.trips[trip.car_key] = nil
		city.trips[trip.goal_key] = nil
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

	local function active_trips(site)
		local drivers, count = {}, 0
		for _, resident in pairs(city.trips) do
			if resident.city_id == site.id and not drivers[resident] then
				drivers[resident], count = true, count + 1
			end
		end
		return count
	end

	function city.start_trip(self, site)
		local house = site.houses[self.house]
		if not house or not site.parking then return false end
		local lots = layout_of(site).lots
		local car_lot, car_index, best
		for _, lot in ipairs(lots) do
			if site.parking[lot.name] then
				for index = 1, lot.cars do
					local slot = lot.slots[index]
					local distance = math.abs(site.origin.x + slot[1] - house.x)
						+ math.abs(site.origin.z + slot[2] - house.z)
					local key = slot_key(site, lot, index)
					if not city.trips[key] and not taken[key]
							and not occupied(car_position(site, slot))
							and (not best or distance < best) then
						car_lot, car_index, best = lot, index, distance
					end
				end
			end
		end
		if not car_lot then return false end
		local goals = {}
		for _, lot in ipairs(lots) do
			if lot ~= car_lot and site.parking[lot.name] then
				for index = lot.cars + 1, #lot.slots do
					if not city.trips[slot_key(site, lot, index)]
							and not occupied(car_position(site, lot.slots[index])) then
						goals[#goals + 1] = {lot, index}
					end
				end
			end
		end
		if #goals == 0 then return false end
		local goal = goals[math.random(#goals)]
		local steps, door = city.plan_trip(site, house, car_lot, car_index,
			goal[1], goal[2])
		if not steps then return false end
		local car_key = slot_key(site, car_lot, car_index)
		local goal_key = slot_key(site, goal[1], goal[2])
		self.trip = {steps = steps, index = 1, door = door, lot = car_lot,
			slot = car_index, car_key = car_key, goal_key = goal_key}
		city.trips[car_key], city.trips[goal_key] = self, self
		return true
	end

	function city.maybe_start_trip(self, site)
		if not city.traffic_enabled or (self.role ~= 1 and self.role ~= 2)
				or self.following_player or #self.queue > 0
				or active_trips(site) >= MAX_TRIPS then
			return false
		end
		local hour = core.get_timeofday()
		if hour < 0.25 or hour > 0.75 or math.random() > TRIP_CHANCE then
			return false
		end
		return city.start_trip(self, site)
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
			city.resident_animate(self, "sit")
			advance()
		elseif step.kind == "drive" then
			if not alive(trip.car) then city.cancel_trip(self) return end
			if not trip.path then trip.path, trip.point = step.path, 2 end
			if follow(trip, trip.car, DRIVE_SPEED, dtime,
					function(point) return car_position(site, point) end,
					function(dx, dz)
						-- cars reverse out of their slot
						if trip.point > 2 then trip.car:set_yaw(yaw_of(dx, dz)) end
					end) then
				advance()
			end
		elseif step.kind == "leave" then
			self.object:set_detach()
			trip.riding = false
			self.object:set_pos(feet_position(site, step.at, self.half))
			city.resident_animate(self, "stand")
			-- Home again: the car stays in its slot for the next outing.
			if trip.steps[trip.index + 1].kind == "walk"
					and trip.steps[trip.index + 2].last then
				city.village_cars[trip.car_key] = trip.car
				trip.car = nil
			end
			advance()
		elseif step.kind == "wait" then
			trip.timer = (trip.timer or step.time) - dtime
			city.resident_animate(self, "stand")
			if trip.timer <= 0 then advance() end
		end
	end

	-- Construction.

	local function lot_areas(lot)
		return lot.road and {lot.area, lot.road} or {lot.area}
	end

	-- Old villages may have been built on by the player: only pave empty ground.
	local function empty_ground(site, lot)
		local ground = {["bc_color:green"] = true, ["bc_color:black"] = true,
			["bc_color:white"] = true, ["bc_city:road"] = true,
			["bc_city:road_line"] = true, ["bc_city:road_crosswalk"] = true,
			["bc_city:pavement"] = true}
		for _, area in ipairs(lot_areas(lot)) do
			for x = area[1], area[3] do
				for z = area[2], area[4] do
					local pos = V(site.origin.x + x, site.origin.y - 1, site.origin.z + z)
					if not ground[core.get_node(pos).name] then return false end
					for height = 0, 1 do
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
		for _, lot in ipairs(layout_of(site).lots) do
			if empty_ground(site, lot) then
				build_lot(site, lot)
				site.parking[lot.name] = true
			else
				city.log("warning", "No room for the parking lot " .. lot.name
					.. " in city " .. tostring(site.id))
			end
		end
		site.parking_version = PARKING_VERSION
		city.save()
	end

	city.parking_layout = layout_of
end
