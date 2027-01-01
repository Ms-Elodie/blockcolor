-- Lights inside the houses and public buildings: on at night, off in a room
-- where someone sleeps, and a button by the front door to decide otherwise.
return function(city)
	local core, V, S = core, city.V, city.S

	local LAMP, SWITCH = "bc_city:light", "bc_city:switch"
	local DAWN, DUSK = 0.23, 0.77
	-- Lamps further than this from every player are left as they are.
	local RANGE = 150
	local NEAR = {{0, 0}, {1, 0}, {-1, 0}, {0, 1}, {0, -1}}

	-- Rooms of the big house, per floor: columns, then rows.
	local STANDARD_ROOMS = {
		{1, 7, 1, 6}, {9, 15, 1, 6}, {17, 23, 1, 6}, {1, 23, 8, 9},
		{1, 6, 11, 15}, {8, 12, 11, 15}, {14, 16, 11, 15},
		{18, 19, 11, 15}, {21, 23, 11, 15},
	}

	local function is_compact(h)
		return h.plan == "cabin" or h.plan == "bungalow"
	end

	local function rooms(h)
		local result = {}
		if is_compact(h) then
			local middle = math.floor(h.depth / 2)
			local lamps = h.width <= 12 and {{math.floor(h.width / 2), middle}}
				or {{math.floor(h.width / 4), middle},
					{math.floor(h.width * 3 / 4), middle}}
			result[1] = {0, h.width, 0, h.depth, floor = 0, height = 2, lamps = lamps}
			return result
		end
		for _, floor in ipairs({0, 3}) do
			for _, room in ipairs(STANDARD_ROOMS) do
				local d = math.floor((room[3] + room[4]) / 2)
				local lamps = room[2] - room[1] > 12 and {{4, d}, {12, d}, {20, d}}
					or {{math.floor((room[1] + room[2]) / 2), d}}
				result[#result + 1] = {room[1], room[2], room[3], room[4],
					floor = floor, height = 1, lamps = lamps}
			end
		end
		return result
	end

	local function in_room(h, room, pos)
		local x, d, y = pos.x - h.x, (pos.z - h.z) * h.s, pos.y - h.y
		return x >= room[1] - 0.5 and x <= room[2] + 0.5
			and d >= room[3] - 0.5 and d <= room[4] + 0.5
			and y >= room.floor - 0.5 and y < room.floor + 2.5
	end

	local function set_lamp(h, room, lamp, on)
		for _, step in ipairs(NEAR) do
			local pos = city.at(h, lamp[1] + step[1], lamp[2] + step[2],
				room.floor + room.height)
			local name = core.get_node(pos).name
			if name == "ignore" then return end
			if on then
				if name == LAMP then return end
				if name == "air" then
					core.set_node(pos, {name = LAMP})
					return
				end
			elseif name == LAMP then
				core.set_node(pos, {name = "air"})
			end
		end
	end

	local function is_night()
		local hour = core.get_timeofday()
		return hour < DAWN or hour > DUSK
	end

	local function key_of(h)
		return "lights:" .. h.x .. "," .. h.y .. "," .. h.z
	end

	-- What the button asked for, until the next dawn or dusk.
	local function choice(h, night)
		local saved = city.storage and city.storage:get_string(key_of(h)) or ""
		if saved == "" then return end
		local value, period = saved:match("^(%a+):(%a+)$")
		if period ~= (night and "night" or "day") then
			city.storage:set_string(key_of(h), "")
			return
		end
		return value == "on"
	end

	local function sleepers()
		local list = {}
		for _, resident in pairs(city.live or {}) do
			local task = resident.task
			if task and task.action == "sleep" and resident.started then
				list[#list + 1] = task.pos
			end
		end
		for _, pos in ipairs(bc_core.sleeping_positions and bc_core.sleeping_positions()
				or {}) do
			list[#list + 1] = pos
		end
		return list
	end

	-- Lights one building as the hour, the sleepers and the button ask.
	function city.light_building(h, asleep)
		local night = is_night()
		local forced = choice(h, night)
		for _, room in ipairs(rooms(h)) do
			local on = forced
			if on == nil then
				on = night
				for _, pos in ipairs(on and asleep or {}) do
					if in_room(h, room, pos) then on = false break end
				end
			end
			for _, lamp in ipairs(room.lamps) do set_lamp(h, room, lamp, on) end
		end
	end

	local function door_x(h)
		return math.floor((h.width or 24) / 2)
	end

	local function built(h)
		return core.get_node(city.at(h, door_x(h), 0, 0)).name:find("^bc_doors:") ~= nil
	end

	-- The button is on the front wall, just beside the door.
	local function switch_pos(h)
		return city.at(h, door_x(h) + 1, 1, 1)
	end

	function city.place_switch(h)
		local pos = switch_pos(h)
		if core.get_node(pos).name ~= "air" then return end
		local wall = core.get_node(city.at(h, door_x(h) + 1, 0, 1)).name
		local def = core.registered_nodes[wall]
		if not def or wall == "air" or def.walkable == false then return end
		core.set_node(pos, {name = SWITCH,
			param2 = core.dir_to_wallmounted(V(0, 0, -h.s))})
	end

	local function each_building(run)
		for _, site in ipairs(city.sites or {}) do
			for _, list in ipairs({site.houses or {}, site.public_buildings or {}}) do
				for _, h in ipairs(list) do
					if run(h) then return h end
				end
			end
		end
	end

	function city.toggle_lights(pos, player)
		local h = each_building(function(h)
			return vector.equals(switch_pos(h), pos)
		end)
		if not h then return end
		local night = is_night()
		local asleep = sleepers()
		local on = choice(h, night)
		if on == nil then
			on = night
			for _, room in ipairs(rooms(h)) do
				-- A dark room at night: the button lights it.
				for _, sleeper in ipairs(asleep) do
					if in_room(h, room, sleeper) then on = false end
				end
			end
		end
		on = not on
		city.storage:set_string(key_of(h),
			(on and "on" or "off") .. ":" .. (night and "night" or "day"))
		city.light_building(h, asleep)
		core.chat_send_player(player:get_player_name(),
			on and S("The lights are on.") or S("The lights are off."))
	end

	function city.update_lights()
		local players = core.get_connected_players()
		if #players == 0 then return end
		local asleep = sleepers()
		each_building(function(h)
			for _, player in ipairs(players) do
				local pos = player:get_pos()
				if math.abs(pos.x - h.x) < RANGE and math.abs(pos.z - h.z) < RANGE then
					if built(h) then
						city.place_switch(h)
						city.light_building(h, asleep)
						if city.place_locker then city.place_locker(h) end
					end
					break
				end
			end
		end)
	end

	core.register_node(LAMP, {
		description = S("Indoor light"),
		drawtype = "airlike",
		paramtype = "light",
		sunlight_propagates = true,
		light_source = 12,
		walkable = false,
		pointable = false,
		buildable_to = true,
		drop = "",
		groups = {not_in_creative_inventory = 1},
	})

	local plate = "[fill:16x16:0,0:#eeeeee^[fill:6x8:5,4:#ffb300"
	core.register_node(SWITCH, {
		description = S("Light switch"),
		drawtype = "nodebox",
		node_box = {
			type = "wallmounted",
			wall_side = {-0.5, -0.18, -0.13, -0.4, 0.18, 0.13},
			wall_top = {-0.13, 0.4, -0.18, 0.13, 0.5, 0.18},
			wall_bottom = {-0.13, -0.5, -0.18, 0.13, -0.4, 0.18},
		},
		tiles = {plate},
		inventory_image = plate,
		paramtype = "light",
		paramtype2 = "wallmounted",
		sunlight_propagates = true,
		walkable = false,
		light_source = 3,
		groups = {cracky = 3, dig_immediate = 3},
		on_rightclick = function(pos, node, clicker)
			if clicker and clicker:is_player() then city.toggle_lights(pos, clicker) end
		end,
	})

	local timer = 0
	core.register_globalstep(function(dtime)
		timer = timer + dtime
		if timer < 2 then return end
		timer = 0
		city.update_lights()
	end)
end
