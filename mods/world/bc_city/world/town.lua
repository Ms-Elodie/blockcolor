return function(city)
	local core, V = core, city.V
	local S = city.S
	local traceback = debug and debug.traceback or function(err) return tostring(err) end
	local storage = core.get_mod_storage()
	local default_population_limit = 16
	local max_population_limit = 48
	local saved_traffic = storage:get_string("city_traffic_enabled")
	city.traffic_enabled = saved_traffic == "" or saved_traffic == "true"
	local saved_population = tonumber(storage:get_string("city_population_limit"))
	city.population_limit = math.floor(math.max(0, math.min(max_population_limit,
		saved_population or default_population_limit)))
	-- One list of first names per neighbourhood, so that no two villagers share one.
	local families = {
		{color = "white", roof = "red", door = "blue",
			names = {{"Alex", "Sam", "Lou"}, {"Louis", "Alice", "Chloe"},
				{"Adam", "Jade", "Lea"}, {"Jules", "Manon", "Rose"}},
			genders = {"Male", "Female", "Female"},
			shirts = {"blue", "green", "orange"}},
		{color = "yellow", roof = "black", door = "red",
			names = {{"Hugo", "Nina", "Tom"}, {"Leo", "Sarah", "Nathan"},
				{"Gabriel", "Julia", "Arthur"}, {"Raphael", "Eva", "Victor"}},
			genders = {"Male", "Female", "Male"},
			shirts = {"red", "pink", "green"}},
		{color = "pink", roof = "pink", door = "white",
			names = {{"Max", "Emma", "Zoe"}, {"Lucas", "Mila", "Anna"},
				{"Ethan", "Louise", "Ines"}, {"Oscar", "Clara", "Camille"}},
			genders = {"Male", "Female", "Female"},
			shirts = {"black", "yellow", "pink"}},
		{color = "orange", roof = "black", door = "white",
			names = {{"Paul", "Lina", "Noah"}, {"Liam", "Juliette", "Axel"},
				{"Theo", "Agathe", "Enzo"}, {"Nolan", "Lucie", "Gabin"}},
			genders = {"Male", "Female", "Male"},
			shirts = {"white", "blue", "red"}},
	}
	local resident_house_count = #families * #city.neighborhood_offsets

	function city.resident_population_index(house, role)
		return (role - 1) * resident_house_count + house
	end

	local plans = {
		{name = "cabin", width = 12, depth = 10, floors = 1},
		{name = "bungalow", width = 18, depth = 14, floors = 1},
		{name = "standard", width = 24, depth = 16, floors = 2},
	}
	local public_building_plans = {
		{key = "police", label = S("Police station"), color = "blue",
			roof = "black", door = "blue", x = 126, z = 18, width = 18,
			depth = 14, name = "POLICE STATION",
			vehicle_color = "blue"},
		{key = "hospital", label = S("Hospital"), color = "white",
			roof = "red", door = "blue", x = 126, z = 42, width = 18,
			depth = 14, name = "HOSPITAL",
			vehicle_color = "white"},
		{key = "fire", label = S("Fire station"), color = "red",
			roof = "black", door = "white", x = 126, z = 66, width = 18,
			depth = 14, name = "FIRE STATION",
			vehicle_color = "red"},
		{key = "taxi", label = S("Taxi company"), color = "yellow",
			roof = "black", door = "yellow", x = 126, z = 90, width = 18,
			depth = 14, name = "TAXI COMPANY",
			vehicle_color = "yellow"},
		{key = "market", label = S("Market"), color = "green",
			roof = "yellow", door = "white", x = 6, z = 132, width = 12,
			depth = 10, name = "MARKET"},
		{key = "cafe", label = S("Cafe"), color = "orange",
			roof = "pink", door = "white", x = 30, z = 132, width = 12,
			depth = 10, name = "CAFE"},
		{key = "post", label = S("Post office"), color = "white",
			roof = "blue", door = "red", x = 54, z = 132, width = 12,
			depth = 10, name = "POST OFFICE", vehicle_color = "yellow"},
		{key = "school", label = S("School"), color = "yellow",
			roof = "red", door = "blue", x = 78, z = 132, width = 12,
			depth = 10, name = "SCHOOL"},
		{key = "library", label = S("Library"), color = "pink",
			roof = "black", door = "white", x = 102, z = 132, width = 12,
			depth = 10, name = "LIBRARY"},
	}
	if city.island_world then
		table.insert(public_building_plans, 1, {
			key = "cityhall", label = S("City hall"), color = "white",
			roof = "blue", door = "blue", x = 78, z = 68, width = 24,
			depth = 16, house_plan = "standard", name = "CITY HALL",
		})
		for _, plan in ipairs(public_building_plans) do
			if plan.key == "post" then
				plan.x, plan.z = 106, 54
			elseif plan.key == "library" then
				plan.x, plan.z = 106, 68
			elseif plan.key == "taxi" then
				plan.x, plan.z = 126, 104
			elseif plan.key == "market" then
				plan.x, plan.z = 126, 122
			elseif plan.key == "cafe" then
				plan.x, plan.z = 139, 122
			elseif plan.key == "school" then
				plan.x, plan.z = 139, 136
			end
		end
	end
	city.public_building_plans = public_building_plans
	local public_buildings_by_key = {}
	for _, plan in ipairs(public_building_plans) do
		public_buildings_by_key[plan.key] = plan
	end
	local hair = {"black", "orange", "yellow"}
	local mayors_pending = {}

	function city.label_public_building(building)
		local letter_color = building.color or building.letter_color
		if not building.name or not letter_color then return end
		building.letter_color = letter_color
		local start = math.floor((building.width + 1 - #building.name) / 2)
		city.put_letters(city.at(building,
			start + #building.name - 1, 0, 2),
			building.name, letter_color, -1)
	end

	local function label_site_buildings(site)
		for _, building in ipairs(site.public_buildings or {}) do
			local plan = public_buildings_by_key[building.key]
			if plan then
				building.name = building.name or plan.name
				building.color = building.color or plan.color
				building.vehicle_color = building.vehicle_color or plan.vehicle_color
				city.label_public_building(building)
			end
		end
	end

	local function outfit(shirt, pants, hair_color, eyes)
		return "cc_skin_white.png^shirt_" .. shirt .. ".png^pants_" .. pants
			.. ".png^hair_" .. hair_color .. ".png^eyes_" .. eyes .. ".png"
	end

	local function resident_name(house_index, role)
		local block_number = math.floor((house_index - 1) / #families) + 1
		local names = families[(house_index - 1) % #families + 1].names
		return names[(block_number - 1) % #names + 1][role]
	end
	city.resident_name = resident_name

	-- The villagers who live in the village, whether or not they are loaded.
	function city.census()
		local list = {}
		for _, site in ipairs(city.sites) do
			local function add(name, house_index, role, gender)
				local house = site.houses[house_index]
				list[#list + 1] = {
					id = site.id .. ":" .. name,
					name = role == 4 and city.mayor_name and city.mayor_name() or name,
					role = role,
					gender = gender,
					home = city.at(house,
						math.floor(house.width / 2), math.floor(house.depth / 2)),
				}
			end
			if site.mayor_spawned and site.houses[3] then
				add("Elodie", 3, 4, "Female")
			end
			local houses = math.min(#site.houses,
				#(site.blocks or {site.origin}) * #families)
			for house_index = 1, houses do
				local family = families[(house_index - 1) % #families + 1]
				for role = 1, 3 do
					if city.resident_population_index(house_index, role)
							<= city.population_limit then
						add(resident_name(house_index, role), house_index, role,
							family.genders[role])
					end
				end
			end
		end
		return list
	end

	local function resident_exists(site, block_number, house_index, role)
		-- A villager called away from the village is still loaded elsewhere.
		if city.live and city.live_resident
				and city.live_resident(site.id .. ":" .. resident_name(house_index, role)) then
			return true
		end
		local origin = site.blocks[block_number]
		for _, object in ipairs(core.get_objects_inside_radius(origin, 110)) do
			local entity = object:get_luaentity()
			if entity and entity.name == "bc_city:resident" and entity.city_id == site.id
					and entity.house == house_index and entity.role == role then
				return true
			end
		end
		return false
	end

	local function ensure_mayor(site)
		local house = site.houses[3]
		if house and house.color == "pink" and house.roof ~= "pink" then
			house.roof = "pink"
			city.roof(house, site.roofs ~= false)
			city.save()
		end
		if site.mayor_home_version == 1 or mayors_pending[site.id] then return end
		if not house then
			city.log("warning", "Could not assign a home to mayor Elodie for city " .. site.id)
			return
		end
		local origin = (site.blocks or {site.origin})[1]
		local house_center = city.at(house,
			math.floor(house.width / 2), math.floor(house.depth / 2))
		local pos = V(house_center.x, house_center.y + 0.5, house_center.z)
		mayors_pending[site.id] = true

		local function spawn()
			mayors_pending[site.id] = nil
			for _, object in ipairs(core.get_objects_inside_radius(origin, 110)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "bc_city:resident" and entity.city_id == site.id
						and entity.role == 4 then
					city.stop_resident(entity)
					object:set_pos(pos)
					site.mayor_spawned, site.mayor_home_version = true, 1
					city.save()
					return
				end
			end
			local object = core.add_entity(pos, "bc_city:resident", core.serialize({
				name = "Elodie",
				city_id = site.id,
				house = 3,
				role = 4,
				gender = "Female",
				texture = outfit("pink", "white", "black", "green"),
				outfit_color = "pink",
				pants_color = "white",
				hair_color = "black",
			}))
			if object then
				site.mayor_spawned, site.mayor_home_version = true, 1
				city.save()
			else
				city.log("warning", "Could not spawn mayor Elodie for city " .. site.id)
			end
		end

		local ok, err = pcall(core.emerge_area,
			V(pos.x - 2, pos.y - 2, pos.z - 2),
			V(pos.x + 2, pos.y + 2, pos.z + 2),
			function(_, _, remaining)
				if remaining == 0 then core.after(0, spawn) end
			end)
		if not ok then
			mayors_pending[site.id] = nil
			city.log("warning", "Could not load mayor location: " .. tostring(err))
		end
	end

	-- What drives around each district: six vehicles taken in turn from this list.
	local fleet = {
		{color = "red"}, {kind = "police"}, {kind = "scooter", color = "blue"},
		{kind = "taxi"}, {color = "yellow"}, {kind = "scooter", color = "pink"},
		{color = "green"}, {kind = "ambulance"}, {kind = "scooter", color = "orange"},
		{kind = "post"}, {color = "white"}, {kind = "firetruck"},
	}
	-- {x, z, next corner of the loop} inside a district.
	local traffic_slots = {
		{4, 22.5, 2}, {22, 22.5, 2}, {40, 22.5, 2},
		{52, 25.5, 4}, {34, 25.5, 4}, {16, 25.5, 4},
	}

	function city.spawn_cars(site, block_index, automatic)
		if not city.traffic_enabled then return false end
		if not core.registered_entities["bc_city:car"] then return end
		local block = site.blocks[block_index]
		site.traffic = site.traffic or {}
		local found = {}
		if automatic then
			for _, object in ipairs(core.get_objects_inside_radius(block, 110)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "bc_city:car" and entity.city_id == site.id
						and not entity.parked and not entity.road and entity.slot
						and (entity.block_index or 1) == block_index then
					found[entity.slot] = true
				end
			end
		end
		local added = {}
		for slot, place in ipairs(traffic_slots) do
			if not found[slot] then
				local vehicle = fleet[((block_index - 1) * #traffic_slots + slot - 1)
					% #fleet + 1]
				local object = core.add_entity(V(block.x + place[1], block.y + 0.25,
					block.z + place[2]), "bc_city:car", core.serialize({
						city_id = site.id, block_index = block_index, slot = slot,
						kind = vehicle.kind, color = vehicle.color or "white",
						step = place[3],
					}))
				if not object then
					for _, other in ipairs(added) do other:remove() end
					city.log("warning", "Could not spawn traffic for city block "
						.. block_index)
					return false
				end
				added[#added + 1] = object
			end
		end
		if automatic then
			site.traffic[block_index] = true
			city.save()
		end
		return true
	end

	function city.spawn_service_vehicles(site, automatic)
		if not city.traffic_enabled then return false end
		if not core.registered_entities["bc_city:car"] then return false end
		local found = {}
		if automatic then
			for _, object in ipairs(core.get_objects_inside_radius(site.origin, 220)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "bc_city:car" and entity.city_id == site.id
						and entity.parked and entity.service then
					found[entity.service] = true
				end
			end
		end
		for _, building in ipairs(site.public_buildings or {}) do
			local pos = building.vehicle_color and V(
				building.x + math.floor(building.width / 2),
				building.y + 0.25, building.z + 2)
			-- A player may have left a car in the way.
			if pos and not found[building.key]
					and not (city.car_occupied and city.car_occupied(pos)) then
				local object = core.add_entity(pos, "bc_city:car", core.serialize({
					city_id = site.id,
					block_index = 1,
					color = building.vehicle_color,
					step = 1,
					parked = true,
					service = building.key,
				}))
				if not object then
					city.log("warning", "Could not park the service vehicle for "
						.. building.key)
				end
			end
		end
		return true
	end

	function city.get_traffic_enabled()
		return city.traffic_enabled
	end

	function city.set_traffic_enabled(player, enabled)
		if not city.can_change_world_settings(player) then
			return false, S("Only the host or a server administrator can change this.")
		end
		if type(enabled) ~= "boolean" then
			return false, S("Invalid city traffic setting.")
		end
		if city.traffic_enabled == enabled then return true end

		city.traffic_enabled = enabled
		storage:set_string("city_traffic_enabled", enabled and "true" or "false")
		if not enabled and city.disable_driving then city.disable_driving() end
		for _, site in ipairs(city.sites) do
			site.traffic = {}
			if not enabled then
				for _, object in ipairs(core.get_objects_inside_radius(site.origin, 300)) do
					local entity = object:get_luaentity()
					if entity and entity.name == "bc_city:car"
							and entity.city_id == site.id then
						object:remove()
					end
				end
			else
				site.blocks = site.blocks or {site.origin}
				for block_index, block in ipairs(site.blocks) do
					local index = block_index
					local minp = V(block.x - 2, block.y - 2, block.z - 2)
					local maxp = V(block.x + city.width + 2,
						block.y + 8, block.z + city.depth + 2)
					local ok, err = pcall(core.emerge_area, minp, maxp,
						function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function()
									if city.traffic_enabled then
										city.spawn_cars(site, index, true)
									end
								end)
							end
						end)
					if not ok then
						city.log("warning", "Could not load traffic for city block "
							.. index .. ": " .. tostring(err))
					end
				end
				if site.public_buildings and #site.public_buildings > 0 then
					local minp = V(site.origin.x + 120, site.origin.y - 2,
						site.origin.z)
					local maxp = V(site.origin.x + city.plot_width + 1,
						site.origin.y + 4, site.origin.z + city.plot_depth - 1)
					local ok, err = pcall(core.emerge_area, minp, maxp,
						function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function()
									if city.traffic_enabled then
										city.spawn_service_vehicles(site, true)
									end
								end)
							end
						end)
					if not ok then
						city.log("warning", "Could not load service vehicle parking: "
							.. tostring(err))
					end
				end
			end
		end
		city.save()
		return true
	end

	local function spawn_animal_group(site, block, animals)
		for _, animal in ipairs(animals) do
			local name = animal[1]
			if not core.registered_entities[name] then
				return false
			end
			local pos = city.island_world
				and V(site.origin.x + animal[2], site.origin.y, site.origin.z + animal[3])
				or V(block.x + animal[2], block.y, block.z + animal[3])
			local present = false
			for _, object in ipairs(core.get_objects_inside_radius(pos, 6)) do
				local entity = object:get_luaentity()
				if entity and entity.name == name then
					present = true
					break
				end
			end
			if not present and not core.add_entity(pos, name) then
				city.log("warning", "Could not spawn village animal " .. name)
				return false
			end
		end
		return true
	end

	function city.spawn_village_animals(site)
		local block = (site.blocks or {site.origin})[1]
		if not block then return false end
		local island = city.island_world
		local groups = {
			{"pets_spawned", {
				{"bc_animals:adultdog", island and 157 or 24, island and 48 or 30},
				{"bc_animals:babydog", island and 160 or 24, island and 48 or 34},
				{"bc_animals:adultcat", island and 175 or 32, island and 48 or 30},
				{"bc_animals:babycat", island and 172 or 32, island and 48 or 34},
			}},
		}
		for _, group in ipairs(groups) do
			local flag, animals = group[1], group[2]
			if not site[flag] then
				if not spawn_animal_group(site, block, animals) then return false end
				site[flag] = true
				city.save()
			end
		end
		return true
	end

	local function add_residents(site, first_house, block_number)
		local block = site.blocks[block_number]
		for _, object in ipairs(core.get_objects_inside_radius(block, 110)) do
			local entity = object:get_luaentity()
			if entity and entity.name == "bc_city:resident"
					and entity.city_id == site.id and entity.role ~= 4
					and city.resident_population_index(entity.house, entity.role)
						> city.population_limit then
				object:remove()
			end
		end

		for i, family in ipairs(families) do
			local house_index = first_house + i - 1
			local h = site.houses[house_index]
			for role = 1, 3 do
				local resident_index = city.resident_population_index(house_index, role)
				if resident_index <= city.population_limit
						and not resident_exists(site, block_number, house_index, role) then
					local x = h.plan == "standard" and 9 + role * 2
						or math.floor(h.width / 2) + (role - 2) * 2
					local d = h.plan == "standard" and 8 or math.floor(h.depth / 2)
					local p = city.at(h, x, d)
					local name = resident_name(house_index, role)
					local obj = core.add_entity(V(p.x,
						p.y - 0.5 + (role == 3 and 0.7 or 1), p.z),
						"bc_city:resident", core.serialize({
							name = name,
							city_id = site.id,
							house = house_index,
							role = role,
							gender = family.genders[role],
							texture = outfit(family.shirts[role],
								role == 2 and "white" or "blue",
								hair[(i + role) % #hair + 1],
								role == 2 and "green" or "black"),
							outfit_color = family.shirts[role],
							pants_color = role == 2 and "white" or "blue",
							hair_color = hair[(i + role) % #hair + 1],
						}))
					if not obj then
						city.log("warning", "Could not spawn resident " .. name)
					end
				end
			end
		end
	end

	function city.get_population_limit()
		return city.population_limit
	end

	function city.set_population_limit(player, count)
		if not city.can_change_world_settings(player) then
			return false, S("Only the host or a server administrator can change this.")
		end
		count = tonumber(count)
		if not count or count ~= count then
			return false, S("Invalid village population.")
		end
		count = math.floor(math.max(0, math.min(max_population_limit, count)))
		if city.population_limit == count then return true end
		city.population_limit = count
		storage:set_string("city_population_limit", tostring(count))

		for _, site in ipairs(city.sites) do
			site.blocks = site.blocks or {site.origin}
			for _, object in ipairs(core.get_objects_inside_radius(site.origin, 300)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "bc_city:resident"
						and entity.city_id == site.id and entity.role ~= 4
						and city.resident_population_index(entity.house, entity.role)
							> count then
					object:remove()
				end
			end
			for block_index, block in ipairs(site.blocks) do
				local index = block_index
				local minp = V(block.x - 2, block.y - 2, block.z - 2)
				local maxp = V(block.x + city.width + 2,
					block.y + 8, block.z + city.depth + 2)
				local ok, err = pcall(core.emerge_area, minp, maxp,
					function(_, _, remaining)
						if remaining == 0 then
							core.after(0, function()
								add_residents(site,
									(index - 1) * #families + 1, index)
							end)
						end
					end)
				if not ok then
					city.log("warning", "Could not load residents for city block "
						.. index .. ": " .. tostring(err))
				end
			end
		end
		city.save()
		return true
	end

	-- Where house i of a neighbourhood stands, from the neighbourhood origin.
	function city.house_place(block_number, i)
		local north = i > 2
		local plan_index = (i + block_number - 2) % #plans + 1
		local offset = city.neighborhood_offsets[block_number]
		-- The largest house would stand on a road there.
		local cramped = city.island_world and north
			or not city.island_world and i % 2 == 0 and offset and offset.x > 0
		if cramped and plan_index == #plans then plan_index = 2 end
		local place = {
			x = ((i - 1) % 2) * 32,
			z = north and 31 or 17,
			s = north and 1 or -1,
			plan = plans[plan_index],
		}
		if city.island_world then
			place.x = ((i - 1) % 2) * 30 + 2
			place.z = north and 29 or 4
			place.s = 1
		end
		return place
	end

	local function add_house_block(site, origin, block_number, register_site)
		local first_house = #site.houses + 1
		for i, family in ipairs(families) do
			local place = city.house_place(block_number, i)
			local plan = place.plan
			local h = {
				x = origin.x + place.x,
				y = origin.y,
				z = origin.z + place.z,
				s = place.s,
				plan = plan.name,
				width = plan.width,
				depth = plan.depth,
				floors = plan.floors,
				color = family.color,
				roof = family.roof,
				door = family.door,
			}
			site.houses[#site.houses + 1] = h
			city.build_house(h, site.roofs)
		end
		if register_site then
			city.sites[#city.sites + 1] = site
		end
		add_residents(site, first_house, block_number)
	end

	local function add_public_buildings(site)
		site.public_buildings = {}
		for _, plan in ipairs(public_building_plans) do
			local h = {
				key = plan.key,
				label = plan.label,
				x = site.origin.x + plan.x,
				y = site.origin.y,
				z = site.origin.z + plan.z,
				s = -1,
				plan = plan.house_plan
					or (plan.width > 12 and "bungalow" or "cabin"),
				width = plan.width,
				depth = plan.depth,
				floors = plan.house_plan == "standard" and 2 or 1,
				color = plan.color,
				roof = plan.roof,
				door = plan.door,
				name = plan.name,
				vehicle_color = plan.vehicle_color,
				skip_furniture = true,
			}
			site.public_buildings[#site.public_buildings + 1] = h
			city.build_house(h, site.roofs)
			city.label_public_building(h)
			if h.key == "market" then
				city.put(city.at(h, 3, 3), "bc_home_furniture:deskwhite")
				city.put(city.at(h, 5, 3), "bc_home_furniture:frigo" .. "white")
				city.put(city.at(h, 4, 4), "bc_furniture:chair_orange")
			elseif h.key == "cityhall" then
				city.put(city.at(h, 10, 4), "bc_home_furniture:deskwhite")
				city.put(city.at(h, 11, 4), "bc_home_furniture:computerwhite")
				city.put(city.at(h, 9, 4), "bc_furniture:chair_blue")
			elseif h.key == "cafe" then
				city.put(city.at(h, 5, 4), "bc_furniture:table_orange")
				city.put(city.at(h, 4, 4), "bc_furniture:chair_orange")
				city.put(city.at(h, 6, 4), "bc_furniture:chair_orange")
				city.put(city.at(h, 5, 5), "bc_furniture:chair_orange")
			elseif h.key == "post" then
				city.put(city.at(h, 2, -2), "bc_color:red")
			end
		end
	end

	local rural_home_offsets = {
		{{x = 0, z = 180}},
		{{x = -150, z = 110}, {x = -175, z = 130}},
		{{x = 150, z = 110}, {x = 175, z = 130}, {x = 150, z = 145}},
	}
	local rural_homes_pending = {}
	local rural_landscape_pending = {}

	local function build_rural_landscape_when_ready(site)
		if not site.island_world
				or (tonumber(site.rural_landscape_version) or 0) >= 2
				or rural_landscape_pending[site.id] then
			return
		end
		for group_index in ipairs(rural_home_offsets) do
			if not site.rural_groups_ready[group_index] then return end
		end
		rural_landscape_pending[site.id] = true

		local center_x = site.origin.x + math.floor(city.plot_width / 2)
		local center_z = site.origin.z + math.floor(city.plot_depth / 2)
		local water_level = tonumber(core.get_mapgen_setting("water_level")) or 1
		local min_y = math.min(site.origin.y - 40, water_level - 16)
		local max_y = math.max(site.origin.y + 48, water_level + 40)
		local areas = {
			{V(center_x - 235, min_y, center_z - 100),
				V(center_x + 240, max_y, center_z + 180)},
			{V(center_x - 130, min_y, center_z - 180),
				V(center_x + 130, max_y, center_z - 80)},
			{V(center_x - 130, min_y, center_z + 80),
				V(center_x + 130, max_y, center_z + 180)},
			{V(center_x - 180, min_y, center_z - 80),
				V(center_x - 80, max_y, center_z + 80)},
			{V(center_x + 80, min_y, center_z - 80),
				V(center_x + 180, max_y, center_z + 80)},
			{V(center_x - 320, min_y, center_z - 5),
				V(center_x + 320, max_y, center_z + 5)},
			{V(center_x + 29, min_y, center_z - 320),
				V(center_x + 39, max_y, center_z + 320)},
			{V(center_x + 305, min_y, center_z - 35),
				V(center_x + 375, max_y, center_z + 35)},
			{V(center_x - 375, min_y, center_z - 35),
				V(center_x - 305, max_y, center_z + 35)},
			{V(center_x - 1, min_y, center_z - 375),
				V(center_x + 69, max_y, center_z - 305)},
			{V(center_x - 1, min_y, center_z + 305),
				V(center_x + 69, max_y, center_z + 375)},
		}

		local function build_landscape()
			core.after(0, function()
				local build_ok, built = xpcall(function()
					return city.build_rural_landscape(site)
				end, traceback)
				rural_landscape_pending[site.id] = nil
				if not build_ok then
					city.log("warning", "Could not build rural roads and scenery: "
						.. tostring(built))
					return
				end
				if built then
					site.rural_landscape_version = 2
					city.save()
				else
					city.log("warning",
						"Could not build rural scenery because the water node is unavailable.")
				end
			end)
		end

		local function emerge_area(index)
			local area = areas[index]
			if not area then
				build_landscape()
				return
			end
			local ok, err = pcall(core.emerge_area, area[1], area[2],
				function(_, _, remaining)
					if remaining == 0 then
						core.after(0, function() emerge_area(index + 1) end)
					end
				end)
			if not ok then
				rural_landscape_pending[site.id] = nil
				city.log("warning", "Could not load rural roads and scenery: "
					.. tostring(err))
			end
		end
		emerge_area(1)
	end

	local function build_rural_homes(site)
		if not city.island_world or site.rural_enabled == false then return end
		if type(site.rural_homes) ~= "table" then
			local center_x = site.origin.x + math.floor(city.plot_width / 2)
			local center_z = site.origin.z + math.floor(city.plot_depth / 2)
			site.rural_homes = {}
			site.rural_groups_ready = {}
			for group_index, group_offsets in ipairs(rural_home_offsets) do
				site.rural_groups_ready[group_index] = false
				for _, offset in ipairs(group_offsets) do
					local color = ({"white", "yellow", "pink", "orange"})[
						(#site.rural_homes % 4) + 1]
					site.rural_homes[#site.rural_homes + 1] = {
						x = center_x + offset.x,
						y = site.origin.y,
						z = center_z + offset.z,
						s = 1,
						plan = "cabin",
						width = 12,
						depth = 10,
						floors = 1,
						color = color,
						roof = "black",
						door = "white",
						group = group_index,
					}
				end
			end
			city.save()
		end
		if type(site.rural_groups_ready) ~= "table" then
			site.rural_groups_ready = {}
		end

		for group_index in ipairs(rural_home_offsets) do
			local group_id = group_index
			local key = site.id .. ":" .. group_id
			if not site.rural_groups_ready[group_id] and not rural_homes_pending[key] then
				local homes, min_x, min_z, max_x, max_z = {}, math.huge,
					math.huge, -math.huge, -math.huge
				for _, home in ipairs(site.rural_homes) do
					if home.group == group_index then
						homes[#homes + 1] = home
						min_x = math.min(min_x, home.x)
						min_z = math.min(min_z, home.z)
						max_x = math.max(max_x, home.x + home.width)
						max_z = math.max(max_z, home.z + home.depth)
					end
				end
				if #homes == 0 then
					site.rural_groups_ready[group_index] = true
				else
					rural_homes_pending[key] = true
					local ok, err = pcall(core.emerge_area,
						V(min_x - 2, site.origin.y - 168, min_z - 2),
						V(max_x + 2, site.origin.y + 168, max_z + 2),
						function(_, _, remaining)
							if remaining ~= 0 then return end
							core.after(0, function()
								if not site.rural_groups_ready[group_id] then
									for _, home in ipairs(homes) do
										home.y = city.get_ground_level(home.x, home.z,
											site.origin.y, home.width, home.depth)
										city.build_house(home, site.roofs)
									end
									site.rural_groups_ready[group_id] = true
									city.save()
								end
								rural_homes_pending[key] = nil
								build_rural_landscape_when_ready(site)
							end)
						end)
					if not ok then
						rural_homes_pending[key] = nil
						city.log("warning", "Could not load rural homes: " .. tostring(err))
					end
				end
			end
		end
		build_rural_landscape_when_ready(site)
	end

	local ROAD_VERSION = 4
	city.road_version = ROAD_VERSION

	-- Where the market, cafe, post office, school and library were crowded
	-- together before road version 3.
	local function move_civic_buildings(site)
		local o = site.origin
		for _, object in ipairs(core.get_objects_inside_radius(
				V(o.x + 137, o.y, o.z + 118), 30)) do
			local entity = object:get_luaentity()
			if entity and entity.name == "bc_city:car" and entity.service == "post" then
				object:remove()
			end
		end
		for x = 120, 153 do
			for z = 95, 142 do
				city.put(V(o.x + x, o.y - 1, o.z + z), "bc_color:green")
				for y = 0, 8 do
					city.put(V(o.x + x, o.y + y, o.z + z), "air")
				end
			end
		end
	end

	local function upgrade_roads(site)
		local island = site.island_world
		if island == nil then island = city.island_world end
		if site.road_version == ROAD_VERSION or island ~= city.island_world then return end
		local ok, err = pcall(core.emerge_area,
			V(site.origin.x - 1, site.origin.y - 2, site.origin.z - 3),
			V(site.origin.x + city.plot_width, site.origin.y + 6,
				site.origin.z + city.plot_depth),
			function(_, _, remaining)
				if remaining == 0 then
					core.after(0, function()
						local move = not island and (site.road_version or 0) < 3
							and site.public_buildings and #site.public_buildings > 0
						if move then move_civic_buildings(site) end
						city.upgrade_roads(site.origin)
						if move then
							add_public_buildings(site)
							city.spawn_service_vehicles(site, true)
						end
						site.road_version = ROAD_VERSION
						city.save()
						if city.build_parks then city.build_parks(site) end
					end)
				end
			end)
		if not ok then
			city.log("warning", "Could not update the roads: " .. tostring(err))
		end
	end

	function city.build_site(origin, options)
		local additional = options and options.additional
		local id = 1
		for _, existing in ipairs(city.sites) do
			id = math.max(id, existing.id + 1)
		end
		local site = {
			id = id,
			origin = origin,
			houses = {},
			blocks = {},
			public_buildings = {},
			plot_width = city.plot_width,
			plot_depth = city.plot_depth,
			island_world = city.island_world,
			rural_enabled = not additional,
			rural_landscape_version = city.island_world and not additional and 0 or nil,
			roofs = true,
			road_version = ROAD_VERSION,
		}
		for index, offset in ipairs(city.neighborhood_offsets) do
			site.blocks[index] = V(origin.x + offset.x, origin.y, origin.z + offset.z)
		end
		city.build_environment(origin)
		for block_index, block in ipairs(site.blocks) do
			add_house_block(site, block, block_index, block_index == 1)
		end
		add_public_buildings(site)
		if city.build_parking then city.build_parking(site) end
		ensure_mayor(site)
		for block_index = 1, #site.blocks do
			city.spawn_cars(site, block_index, true)
		end
		city.spawn_service_vehicles(site, true)
		city.spawn_village_animals(site)
		build_rural_homes(site)
		if city.build_forest then city.build_forest(site) end
		if city.build_mountains then city.build_mountains(site) end
		if city.build_parks then city.build_parks(site) end
		city.save()
		return site
	end

	function city.get_site(id)
		for _, site in ipairs(city.sites) do
			if site.id == id then return site end
		end
	end

	function city.player_start_position(site)
		site = site or city.sites[1]
		if not site then return nil end
		local lot = city.player_lot
		return V(
			site.origin.x + lot.x + math.floor(lot.width / 2),
			site.origin.y + 0.5,
			site.origin.z + lot.z + math.floor(lot.depth / 2))
	end

	core.register_chatcommand("spawn", {
		description = S("Teleport to the city starting area"),
		func = function(name)
			local player = core.get_player_by_name(name)
			local position = city.player_start_position()
			if not player then
				return false, S("Player not found.")
			end
			if not position then
				return false, S("The city starting position is not available yet.")
			end
			player:set_pos(position)
			player:set_velocity(V(0, 0, 0))
			return true, S("Teleported to the city starting area.")
		end,
	})

	local function site_bounds(site)
		if tonumber(site.plot_width) and tonumber(site.plot_depth) then
			return site.origin.x, site.origin.x + site.plot_width,
				site.origin.z, site.origin.z + site.plot_depth
		end
		local blocks = site.blocks or {site.origin}
		local min_x, min_z = math.huge, math.huge
		local max_x, max_z = -math.huge, -math.huge
		for _, block in ipairs(blocks) do
			min_x, min_z = math.min(min_x, block.x), math.min(min_z, block.z)
			max_x = math.max(max_x, block.x + city.width)
			max_z = math.max(max_z, block.z + city.depth)
		end
		return min_x, max_x, min_z, max_z
	end

	local function close_site(origin)
		local padding = city.terrain_padding + 8
		local max_x = origin.x + city.plot_width
		local max_z = origin.z + city.plot_depth
		local function overlaps(min_x, area_max_x, min_z, area_max_z)
			return origin.x - padding < area_max_x
				and max_x + padding > min_x
				and origin.z - padding < area_max_z
				and max_z + padding > min_z
		end
		for _, site in ipairs(city.sites) do
			local min_x, site_max_x, min_z, site_max_z = site_bounds(site)
			if overlaps(min_x, site_max_x, min_z, site_max_z) then
				return site
			end
			for _, home in ipairs(site.rural_homes or {}) do
				if overlaps(home.x, home.x + home.width,
						home.z, home.z + home.depth) then
					return site
				end
			end
		end
	end

	local function location_available(origin)
		return not close_site(origin)
	end

	function city.create(name, pos, options)
		local additional = options and options.additional
		if additional and #city.sites == 0 then
			core.chat_send_player(name, S("The starter city is not ready yet."))
			return false
		end
		if not additional and #city.sites > 0 then
			core.chat_send_player(name, S("Additional cities are disabled."))
			return false
		end
		if city.building then
			core.chat_send_player(name, S("A city is already being generated."))
			return false
		end
		city.building = true
		if not additional and city.show_generation_screen then
			city.show_generation_screen(name)
		end
		local x = math.floor(pos.x) - math.floor(city.plot_width / 2)
		local z = math.floor(pos.z) - math.floor(city.plot_depth / 2)
		if city.island_world and not additional then
			x = -math.floor(city.plot_width / 2)
			z = -math.floor(city.plot_depth / 2)
		end
		local pad = city.terrain_padding
		local start = math.floor(pos.y)
		if not location_available({x = x, z = z}) then
			city.building = false
			if city.close_generation_screens then
				city.close_generation_screens()
			end
			core.chat_send_player(name, S(
				"Choose an open location with enough room for the complete city."))
			return false
		end
		core.chat_send_player(name, S("Building the city; this can take a moment..."))

		local function complete(ok, result)
			city.building = false
			if not ok then
				if city.close_generation_screens then
					city.close_generation_screens()
				end
				city.log("error", "City generation failed: " .. tostring(result))
				core.chat_send_player(name, S("City generation failed. Check the server log."))
				return
			end
			if not result then
				if city.close_generation_screens then
					city.close_generation_screens()
				end
				core.chat_send_player(name,
					S("Choose a clear, unprotected plot with natural terrain nodes."))
				return
			end

			if additional then
				core.chat_send_player(name, S("Additional city created."))
				return
			end

			local player = core.get_player_by_name(name)
			if player then
				player:set_pos(city.player_start_position(result.site))
				player:set_velocity(V(0, 0, 0))
				city.give_wand(player)
			end
			if city.close_generation_screens then
				city.close_generation_screens()
			end
			if player then
				core.chat_send_player(name, S("Welcome to your new city!"))
				core.after(5, function()
					if core.get_player_by_name(name) and city.greet_player then
						city.greet_player(name)
					end
				end)
			end
		end

		local ok, err = pcall(core.emerge_area,
			V(x - pad, start - 48, z - pad),
			V(x + city.plot_width + pad - 1,
				start + 48 + city.terrain_clearance,
				z + city.plot_depth + pad - 1),
			function(_, _, remaining)
				if remaining ~= 0 then return end
				core.after(0, function()
					local ok, result = xpcall(function()
						local origin = V(x, city.get_ground_level(x, z, start), z)
						if not location_available(origin)
								or not city.can_build_at(origin, name) then
							return nil
						end
						return city.build_site(origin, {additional = additional})
					end, traceback)
					if not ok then
						complete(false, result)
						return
					end
					complete(true, result and {site = result} or nil)
				end)
			end)
		if not ok then
			city.building = false
			if city.close_generation_screens then
				city.close_generation_screens()
			end
			city.log("error", "Could not emerge city area: " .. tostring(err))
			core.chat_send_player(name,
				S("City generation could not start. Check the server log."))
			return false
		end
		return true
	end

	core.register_on_joinplayer(function(player)
		local name = player:get_player_name()
		core.after(3, function()
			local current = core.get_player_by_name(name)
			if not current then return end
			if #city.sites == 0 then
				if city.building then
					if city.show_generation_screen then
						city.show_generation_screen(name)
					end
				else
					city.create(name, current:get_pos())
				end
				return
			end
			for _, site in ipairs(city.sites) do
				site.blocks = site.blocks or {site.origin}
				ensure_mayor(site)
				build_rural_homes(site)
				upgrade_roads(site)
				if city.build_forest then city.build_forest(site) end
				if city.build_mountains then city.build_mountains(site) end
				if city.build_parks then city.build_parks(site) end
				if city.build_parking and site.parking_version ~= 2 then
					local parking_ok, parking_err = pcall(core.emerge_area,
						V(site.origin.x, site.origin.y - 2, site.origin.z + 36),
						V(site.origin.x + city.plot_width, site.origin.y + 2,
							site.origin.z + 102),
						function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function() city.build_parking(site) end)
							end
						end)
					if not parking_ok then
						city.log("warning", "Could not load the parking lots: "
							.. tostring(parking_err))
					end
				end
				local emerge_ok, emerge_err = pcall(core.emerge_area,
					V(site.origin.x, site.origin.y - 2, site.origin.z),
					V(site.origin.x + city.plot_width, site.origin.y + 8,
						site.origin.z + 112),
					function(_, _, remaining)
						if remaining == 0 then
							core.after(2, function()
								if not site.island_world and not site.road_trees_repaired then
									city.repair_road_trees(site)
									site.road_trees_repaired = true
									city.save()
								end
								city.spawn_village_animals(site)
							end)
						end
					end)
				if not emerge_ok then
					city.log("warning", "Could not update the village: " .. tostring(emerge_err))
				end
				if site.public_buildings and #site.public_buildings > 0 then
					local service_min = V(site.origin.x + 120,
						site.origin.y - 2, site.origin.z)
					local service_max = V(site.origin.x + city.plot_width + 1,
						site.origin.y + 4, site.origin.z + city.plot_depth - 1)
					local service_ok, service_err = pcall(core.emerge_area,
						service_min, service_max, function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function()
									label_site_buildings(site)
									city.spawn_service_vehicles(site, true)
								end)
							end
						end)
					if not service_ok then
						city.log("warning", "Could not load service vehicle parking: "
							.. tostring(service_err))
					end
				end
				for block_index = 1, #site.blocks do
					city.spawn_cars(site, block_index, true)
					local current_block = block_index
					local origin = site.blocks[block_index]
					local first_house = (current_block - 1) * #families + 1
					local emerge_ok, emerge_err = pcall(core.emerge_area,
						V(origin.x - 2, origin.y - 2, origin.z - 2),
						V(origin.x + city.width + 2, origin.y + 8,
							origin.z + city.depth + 2),
						function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function()
									add_residents(site, first_house, current_block)
								end)
							end
						end)
					if not emerge_ok then
						city.log("warning", "Could not restore residents for city block "
							.. current_block .. ": " .. tostring(emerge_err))
					end
				end
			end
		end)
	end)

	do
		-- Paint of the traffic cars and scooters, as in mods/base/bc_color.
		local car_colours = {red = "FF0000", blue = "0000FF", white = "F5F5F5",
			yellow = "FFFF00", green = "00FF00", orange = "FF6103", pink = "FF69B4"}
		local loaded_cars = {}
		-- The vehicle of each public building.
		local service_vehicles = {police = "police", hospital = "ambulance",
			fire = "firetruck", taxi = "taxi", post = "post"}

		-- A moving car always has somebody at the wheel.
		core.register_entity("bc_city:car_driver", {
			initial_properties = {
				visual = "mesh",
				visual_size = {x = 3.8, y = 3.8, z = 3.8},
				physical = false,
				pointable = false,
				static_save = false,
			},
			on_step = function(self)
				if not self.object:get_attach() then self.object:remove() end
			end,
		})

		local function seat_driver(car)
			local driver = car.driver
			if driver and driver:get_attach() == car.object then return true end
			driver = core.add_entity(car.object:get_pos(), "bc_city:car_driver")
			if not driver then return false end
			local gender = math.random(2) == 1 and "Female" or "Male"
			local mesh = bc_core.character_models[gender:lower()]
			local colors = {"#e53935", "#1e88e5", "#43a047", "#8e24aa", "#fb8c00"}
			driver:set_properties({mesh = mesh, textures = {bc_core.character_texture(
				({"#f4d0ad", "#c98f65", "#7a4b32"})[math.random(3)],
				colors[math.random(#colors)], colors[math.random(#colors)],
				({"#2b201c", "#d99a3d", "#f5d76e"})[math.random(3)],
				bc_core.looks.villager(gender, tostring(math.random(1000000))))}})
			local scooter = car.kind == "scooter"
			driver:set_armor_groups({immortal = 1})
			driver:set_animation(bc_core.registered_player_models[mesh]
				.animations[scooter and "stand" or "sit"], 30, 0)
			driver:set_attach(car.object, "", {x = 0, y = scooter and 4.7 or 6, z = 0},
				{x = 0, y = 0, z = 0})
			car.driver = driver
			return true
		end

		-- The height of a vehicle standing on the road found in this column.
		local function road_height(x, z, top, bottom)
			x, z = math.floor(x + 0.5), math.floor(z + 0.5)
			for y = top, bottom, -1 do
				if city.road_surfaces[core.get_node(V(x, y, z)).name] then
					return y + 1.25
				end
			end
		end

		-- A free place on a loaded road near a player, preferably not too close.
		local function spawn_place(site, route, players)
			local near, far = {}, {}
			local loop = route.loop
			for i, from in ipairs(loop) do
				local step = i % #loop + 1
				local dx, dz = loop[step][1] - from[1], loop[step][2] - from[2]
				local samples = math.max(1,
					math.ceil(math.sqrt(dx * dx + dz * dz) / 8))
				for sample = 0, samples - 1 do
					local x = from[1] + dx * sample / samples
					local z = from[2] + dz * sample / samples
					local distance = math.huge
					for _, player in ipairs(players) do
						local p = player:get_pos()
						distance = math.min(distance,
							math.sqrt((p.x - x) ^ 2 + (p.z - z) ^ 2))
					end
					if distance <= 56 then
						local list = distance >= 20 and far or near
						list[#list + 1] = {x = x, z = z, step = step}
					end
				end
			end
			local list = #far > 0 and far or near
			if #list == 0 then return end
			local place = list[math.random(#list)]
			local level = site.origin.y - 1
			local y = road_height(place.x, place.z,
				route.terrain and level + 48 or level,
				route.terrain and level - 48 or level)
			if not y then return end
			local pos = V(place.x, y, place.z)
			if #core.get_objects_inside_radius(pos, 3) > 0 then return end
			return pos, place.step
		end

		function city.update_road_traffic()
			if not city.traffic_enabled then return end
			local players = core.get_connected_players()
			if #players == 0 then return end
			for _, site in ipairs(city.sites) do
				for road, route in ipairs(city.road_routes(site)) do
					for slot = 1, route.cars do
						local car = loaded_cars[site.id .. ":road:" .. road .. ":" .. slot]
						if not (car and car:get_pos()) then
							local pos, step = spawn_place(site, route, players)
							if pos then
								local vehicle = fleet[(road + slot - 2) % #fleet + 1]
								core.add_entity(pos, "bc_city:car", core.serialize({
									city_id = site.id, road = road, slot = slot,
									kind = vehicle.kind, color = vehicle.color or "white",
									step = step,
								}))
							end
						end
					end
				end
			end
		end

		local road_timer = 0
		core.register_globalstep(function(dtime)
			road_timer = road_timer + dtime
			if road_timer < 3 then return end
			road_timer = 0
			city.update_road_traffic()
		end)

		-- A vehicle for a starting point placed by a player, while one is near.
		function city.spawn_from_start(pos)
			if not city.traffic_enabled then return end
			local key = pos.x .. "," .. pos.y .. "," .. pos.z
			local car = loaded_cars["start:" .. key]
			if car and car:get_pos() then return end
			for _, player in ipairs(core.get_connected_players()) do
				if vector.distance(player:get_pos(), pos) <= 56 then
					local vehicle = fleet[(pos.x + pos.z) % #fleet + 1]
					core.add_entity(V(pos.x, pos.y + 0.25, pos.z), "bc_city:car",
						core.serialize({
							start = key, free = core.get_node(pos).param2 % 4,
							kind = vehicle.kind, color = vehicle.color or "white",
						}))
					return
				end
			end
		end

		core.register_entity("bc_city:car", {
			initial_properties = {
				visual = "mesh",
				mesh = "driftcar.obj",
				textures = bc_core.vehicle_textures(car_colours.red),
				backface_culling = false,
				physical = false,
				collisionbox = {-0.7, -0.6, -0.7, 0.7, 0.6, 0.7},
			},
			on_activate = function(self, data)
				local d = type(data) == "string" and core.deserialize(data)
				if type(d) ~= "table" then
					self.object:remove()
					return
				end
				local free = tonumber(d.free)
				local block_index = tonumber(d.block_index) or 1
				local key
				if d.start then
					-- Vehicles of starting points belong to no village.
					if not city.traffic_enabled or not free or not car_colours[d.color] then
						self.object:remove()
						return
					end
					key = "start:" .. d.start
				else
					local site = city.get_site(d.city_id)
					if not site or not city.traffic_enabled then
						self.object:remove()
						return
					end
					site.blocks = site.blocks or {site.origin}
					local service_valid = false
					for _, building in ipairs(site.public_buildings or {}) do
						if building.key == d.service
								and building.vehicle_color == d.color then
							-- A building that moved gets a new vehicle at its door.
							local pos = d.parked and self.object:get_pos()
							service_valid = not pos or not building.x
								or math.abs(pos.x - building.x - building.width / 2) < 8
									and math.abs(pos.z - building.z - 2) < 8
							break
						end
					end
					local route = d.road and city.road_routes(site)[d.road]
					-- Traffic saved before there were slots is replaced by spawn_cars.
					if not site.blocks[block_index]
							or not car_colours[d.color]
							or (d.road and not route)
							or (d.parked and not service_valid)
							or (not d.parked and (not d.slot
								or (d.kind and d.kind ~= "scooter" and not driftcar.services[d.kind])
								or not (route and route.loop
									or {true, true, true, true})[d.step])) then
						self.object:remove()
						return
					end
					key = d.city_id .. (d.parked and ":service:" .. d.service
						or d.road and ":road:" .. d.road .. ":" .. d.slot
						or ":" .. block_index .. ":" .. d.slot)
				end
				-- spawn_cars cannot see unloaded vehicles: drop the extra copy.
				local other = loaded_cars[key]
				if other and other:get_pos() then
					self.object:remove()
					return
				end
				loaded_cars[key] = self.object
				self.city_id, self.block_index, self.color, self.step =
					d.city_id, block_index, d.color, d.step
				self.parked, self.service = d.parked == true, d.service
				self.slot, self.kind, self.road = d.slot, d.kind, d.road
				self.free, self.start = free, d.start
				-- Road traffic is spawned again when a player comes back.
				if self.road or self.start then
					self.object:set_properties({static_save = false})
				end
				local livery = driftcar.services[self.parked
					and service_vehicles[self.service] or self.kind]
				local paint = car_colours[self.color]
				self.object:set_properties(livery
					and {mesh = livery.mesh, textures = livery.textures}
					or self.kind == "scooter" and {mesh = "driftcar_scooter.obj",
						textures = bc_core.vehicle_textures(paint, "ffffff")}
					or {textures = bc_core.vehicle_textures(paint)})
				self.object:set_armor_groups({immortal = 1})
				if self.parked then
					self.object:set_rotation(V(0, core.dir_to_yaw(V(-1, 0, 0)), 0))
				else
					self.sound_timer = math.random(4, 12)
				end
			end,
			on_rightclick = function(self, clicker)
				if self.parked then
					city.give_car(self.object,
						"bc_cars:" .. service_vehicles[self.service], clicker)
				end
			end,
			get_staticdata = function(self)
				return core.serialize({
					city_id = self.city_id,
					block_index = self.block_index,
					color = self.color,
					step = self.step,
					parked = self.parked,
					service = self.service,
					slot = self.slot,
					kind = self.kind,
					road = self.road,
					free = self.free,
					start = self.start,
				})
			end,
			on_step = function(self, dtime)
				local site = city.get_site(self.city_id)
				if not city.traffic_enabled or (not site and not self.start) then
					self.object:remove()
					return
				end
				if self.start then
					local x, y, z = self.start:match("([^,]+),([^,]+),([^,]+)")
					local name = core.get_node(V(tonumber(x), tonumber(y), tonumber(z))).name
					if city.road_kind[name] ~= "bc_city:road_start" and name ~= "ignore" then
						self.object:remove()
						return
					end
				end
				if self.parked then return end
				if not seat_driver(self) then return end
				local p = self.object:get_pos()
				local loop, goal
				if self.free then
					if not self.target then
						local target, heading = city.next_road(math.floor(p.x + 0.5),
							math.floor(p.y - 0.75), math.floor(p.z + 0.5), self.free)
						if not target then return end
						self.target, self.free = target, heading
					end
					goal = self.target
				elseif self.road then
					local route = city.road_routes(site)[self.road]
					loop = route.loop
					local y = site.origin.y + 0.25
					if route.terrain then
						local level = math.floor(p.y)
						y = road_height(p.x, p.z, level + 3, level - 8) or p.y
						p = V(p.x, y, p.z)
					end
					goal = loop[self.step] and V(loop[self.step][1], y, loop[self.step][2])
				else
					local o = site.blocks[self.block_index]
					if not o then self.object:remove() return end
					local y = o.y + 0.25
					loop = {
						V(o.x + 1, y, o.z + 22.5), V(o.x + city.width - 1, y, o.z + 22.5),
						V(o.x + city.width - 1, y, o.z + 25.5), V(o.x + 1, y, o.z + 25.5),
					}
					goal = loop[self.step]
				end
				if not goal then
					self.object:remove()
					return
				end
				local v = vector.subtract(goal, p)
				local free = self.free
				if city.obey_road and city.obey_road(self, p, v, dtime) then
					self.stopped = true
					return
				end
				-- An arrow or a barrier has just changed the way of this vehicle.
				if not free and self.free then return end
				local distance = vector.length(v)
				local length = ((self.slow or 0) > 0 and 2.5 or 5) * dtime
				self.sound_timer = self.sound_timer - dtime
				if self.sound_timer <= 0 and self.kind ~= "scooter" then
					self.sound_timer = math.random(10, 18)
					for _, player in ipairs(core.get_connected_players()) do
						if vector.distance(player:get_pos(), p) <= 18 then
							core.sound_play("city_car_pass", {
								object = self.object,
								gain = 0.08,
								max_hear_distance = 18,
							})
							break
						end
					end
				end
				if distance <= length then
					self.object:set_pos(goal)
					if self.free then
						self.target = nil
					else
						self.step = self.step % #loop + 1
					end
					return
				end
				local direction = vector.normalize(v)
				local blocked, only_traffic, queued = false, true, false
				for _, obj in ipairs(core.get_objects_inside_radius(
					vector.add(p, vector.multiply(direction, 2)), 1.3)) do
					if obj ~= self.object and obj ~= self.driver then
						blocked = true
						local other = obj:get_luaentity()
						if not other or (other.name ~= "bc_city:car"
								and other.name ~= "bc_city:car_driver") then
							only_traffic = false
						elseif other.stopped then
							queued = true
						end
					end
				end
				-- Vehicles waiting for each other at a crossing end up driving on,
				-- but not into a queue at a light or a stop sign.
				self.wait = blocked and (self.wait or 0) + dtime or 0
				queued = queued and self.wait < 20
				self.stopped = queued
				if blocked and (queued or not only_traffic or self.wait < 4) then return end
				self.object:set_rotation(V(0, core.dir_to_yaw(direction), 0))
				self.object:set_pos(vector.add(p, vector.multiply(direction, length)))
			end,
		})
	end
end
