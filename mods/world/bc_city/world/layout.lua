return function(city)
	local core, V = core, city.V
	local S = city.S
	local FRONT_X = {[0] = true, [8] = true, [16] = true, [24] = true}
	local BACK_X = {[0] = true, [7] = true, [13] = true, [17] = true, [20] = true, [24] = true}
	local doors = {
		{12, 0, "x"}, {4, 7, "x"}, {12, 7, "x"}, {20, 7, "x"},
		{3, 10, "x"}, {10, 10, "x"}, {15, 10, "x"}, {18, 10, "x"},
		{22, 10, "x"}, {0, 8, "z"},
	}

	local furniture = {
		{2, 3, 0, "bc_stairs:stair_blue", "front", "Sit down", "sit"},
		{3, 3, 0, "bc_stairs:stair_blue", "front", "Sit down", "sit"},
		{4, 3, 0, "bc_stairs:stair_blue", "front", "Sit down", "sit"},
		{3, 5, 0, "bc_home_furniture:deskblack", "back"},
		{3, 5, 1, "bc_home_furniture:computerblack", "back", "Play on the computer", "computer"},
		{1, 3, 0, "bc_stairs:stair_red", "left", "Sit down", "sit"},
		{1, 1, 0, "light:yellow"}, {7, 1, 0, "bc_flowers:red"},
		{7, 5, 0, "bc_home_furniture:armoirewhite", "right"},
		{14, 5, 0, "bc_city:sink", "right", "Wash hands", "wash"},
		{15, 5, 0, "bc_home_furniture:frigo" .. "white", "right", "Have a snack", "eat"},
		{14, 4, 0, "bc_city:cooktop", "right", "Cook a meal", "cook"},
		{15, 3, 0, "bc_stairs:slab_white"},
		{10, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{11, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{9, 3, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{10, 2, 0, "bc_furniture:chair_orange", "front", "Sit down", "sit"},
		{11, 4, 0, "bc_furniture:chair_orange", "back", "Sit down", "sit"},
		{9, 1, 0, "light:white"}, {15, 1, 0, "bc_flowers:yellow"},
		{22, 1, 0, "bc_home_furniture:deskblack", "right"},
		{22, 1, 1, "bc_home_furniture:computerred", "right", "Play a game on the computer", "computer"},
		{21, 1, 0, "bc_furniture:chair_black", "right", "Sit down", "sit"},
		{22, 5, 0, "bc_home_furniture:deskwhite", "right"},
		{22, 5, 1, "bc_home_furniture:computerblue", "right", "Play a game on the computer", "computer"},
		{21, 5, 0, "bc_stairs:stair_black", "left", "Sit down", "sit"},
		{17, 3, 0, "bc_color:green"}, {17, 4, 0, "bc_color:green"}, {17, 5, 0, "bc_color:green"},
		{17, 3, 1, "bc_color:green"}, {17, 4, 1, "bc_color:green"}, {17, 5, 1, "bc_color:green"},
		{19, 4, 0, "fence:black"}, {21, 2, 0, "bc_stairs:slab_green"},
		{22, 3, 0, "light:pink"}, {18, 1, 0, "bc_home_furniture:armoireblack", "front"},
		{4, 13, 3, "bc_beds:double_foot_red", "back", "Sleep", "sleep"},
		{12, 13, 3, "bc_beds:bed_bottom_yellow", "back", "Sleep", "sleep"},
		{12, 14, 3, "bc_beds:bed_top_yellow", "back"},
		{10, 14, 3, "bc_home_furniture:armoirewhite", "back"},
		{13, 14, 3, "bc_home_furniture:armoireorange", "back"},
		{15, 14, 3, "bc_city:sink", "back", "Wash hands", "wash"},
		{16, 14, 3, "bc_city:toilet", nil, "Use the bathroom", "wash"},
		{18, 13, 3, "bc_home_furniture:deskwhite", "right"},
		{18, 13, 4, "bc_home_furniture:computerwhite", "right", "Study on the computer", "computer"},
		{17, 13, 3, "bc_furniture:chair_blue", "right", "Sit down", "sit"},
		{20, 14, 3, "light:yellow"}, {22, 14, 3, "bc_flowers:pink"},
		{23, 9, 0, "bc_flowers:red"}, {1, 9, 0, "light:white"},
	}
	local compact_furniture = {
		{2, 7, 0, "bc_beds:double_foot_red", "back"},
		{10, 7, 0, "bc_beds:bed_bottom_yellow", "back"},
		{10, 8, 0, "bc_beds:bed_top_yellow", "back"},
		{8, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{7, 3, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{9, 3, 0, "bc_city:sink", "right", "Wash hands", "wash"},
	}
	local bungalow_furniture = {
		{2, 10, 0, "bc_beds:double_foot_red", "back"},
		{5, 10, 0, "bc_beds:bed_bottom_yellow", "back"},
		{5, 11, 0, "bc_beds:bed_top_yellow", "back"},
		{8, 4, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{7, 4, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{9, 4, 0, "bc_furniture:chair_orange", "right", "Sit down", "sit"},
		{15, 4, 0, "bc_city:sink", "right", "Wash hands", "wash"},
		{15, 3, 0, "bc_city:cooktop", "right", "Cook a meal", "cook"},
		{14, 10, 0, "bc_home_furniture:deskwhite"},
		{14, 10, 1, "bc_home_furniture:computerwhite", "right", "Study on the computer", "computer"},
		{13, 10, 0, "bc_furniture:chair_blue", "right", "Sit down", "sit"},
	}

	local function wall(x, d, h)
		if d == 0 or d == 7 or d == 10 or d == 16 or x == 0 or x == 24 then
			return true
		end
		return (d < 7 and FRONT_X[x]) or (d > 10 and BACK_X[x]) or false
	end

	local function window(x, d)
		if d == 0 or d == 16 then
			return (x % 4 == 2 or x % 4 == 3)
				and not FRONT_X[x] and not BACK_X[x]
				and not (d == 0 and x >= 10 and x <= 14)
		end
		return (x == 0 or x == 24) and (d == 3 or d == 4 or d == 13 or d == 14)
	end

	local function floor_color(x, d)
		if d >= 7 and d <= 10 then return "white" end
		if d < 7 then return x < 8 and "orange" or x < 16 and "white" or "black" end
		return x < 7 and "pink" or x < 13 and "yellow" or x < 17 and "blue" or x < 20 and "black" or "orange"
	end

	function city.at(h, x, d, y)
		return V(h.x + x, h.y + (y or 0), h.z + h.s * d)
	end

	function city.face(h, side)
		local back = h.s == 1 and 0 or 2
		local left, right = h.s == 1 and 3 or 1, h.s == 1 and 1 or 3
		return ({back = back, front = (back + 2) % 4, left = left, right = right})[side]
	end

	function city.put(pos, name, param2)
		if core.registered_nodes[name] then
			core.set_node(pos, {name = name, param2 = param2 or 0})
		end
	end

	local function make_walls(h, level, high)
		for x = 0, 24 do
			for d = 0, 16 do
				if wall(x, d) then
					local base = level == 0 and 0 or 3
					local current = core.get_node(city.at(h, x, d, base)).name
					if current == "bc_color:" .. h.color then
						for y = 1, 2 do
							local name = "air"
							if high then
								name = y == 1 and window(x, d) and "glass:blue" or "bc_color:" .. h.color
							end
							city.put(city.at(h, x, d, base + y), name)
						end
					end
				end
			end
		end
	end

	function city.set_walls(h, high)
		if h.plan == "cabin" or h.plan == "bungalow" then
			for x = 0, h.width do
				for d = 0, h.depth do
					if x == 0 or x == h.width or d == 0 or d == h.depth then
						for y = 1, 2 do
							local base = core.get_node(city.at(h, x, d, 0)).name
							if base == "bc_color:" .. h.color then
								local window = y == 1 and (x == 0 or x == h.width)
									and (d == math.floor(h.depth / 2)
										or d == math.floor(h.depth / 2) + 1)
								city.put(city.at(h, x, d, y), high and window
									and "glass:blue" or high and "bc_color:" .. h.color or "air")
							end
						end
					end
				end
			end
			if city.label_public_building then
				city.label_public_building(h)
			end
			return
		end
		make_walls(h, 0, high)
		make_walls(h, 1, high)
	end

	function city.roof(h, on)
		if h.plan == "cabin" or h.plan == "bungalow" then
			h.roofs = on
			for x = -1, h.width + 1 do
				for d = -1, h.depth + 1 do
					local rise = math.min(d + 1, h.depth + 1 - d)
					local y = 3 + math.floor(rise / 2)
					local roof = rise % 2 == 0 and "bc_stairs:slab_" .. h.roof
						or "bc_color:" .. h.roof
					city.put(city.at(h, x, d, y), on and roof or "air")
					if x == 0 or x == h.width then
						for yy = 3, y - 1 do
							city.put(city.at(h, x, d, yy), on and "bc_color:" .. h.color or "air")
						end
					end
				end
			end
			return
		end
		for x = -1, 25 do
			for d = -1, 17 do
				local rise = math.min(d + 1, 17 - d)
				local y = 6 + math.floor(rise / 2)
				local name = rise % 2 == 0 and "bc_stairs:slab_" .. h.roof or "bc_color:" .. h.roof
				city.put(city.at(h, x, d, y), on and name or "air")
				if x == 0 or x == 24 then
					for yy = 6, y - 1 do
						city.put(city.at(h, x, d, yy), on and "bc_color:" .. h.color or "air")
					end
				end
			end
		end
		for _, d in ipairs({12, 13}) do
			for y = 8, 10 do
				city.put(city.at(h, 5, d, y), on and "bc_color:black" or "air")
			end
		end
	end

	local function blocked_by_door(x, d, y)
		local floor_y = y == 1 and 0 or y == 4 and 3 or y
		for _, door in ipairs(doors) do
			local levels = {0}
			if door[2] == 7 or door[2] == 10 then levels[2] = 3 end
			for _, door_y in ipairs(levels) do
				if (floor_y == door_y or floor_y == door_y + 1)
						and math.abs(x - door[1]) <= 1
						and math.abs(d - door[2]) <= 1 then
					return true
				end
			end
		end
		return false
	end

	-- A double bed takes `x` and `x + 1`, whichever way the house faces.
	local function put_item(h, x, d, y, name, side)
		local facing = side and city.face(h, side) or 0
		local color = name:match("^bc_beds:double_foot_(%a+)$")
		if not color then
			city.put(city.at(h, x, d, y), name, facing)
			return
		end
		local left = city.at(h, h.s == 1 and x or x + 1, d, y)
		for _, part in ipairs(bc_beds.double_parts(left, facing, color)) do
			city.put(part.pos, part.name, facing)
		end
	end

	-- Swaps the parents' bed: double for a couple, single for someone alone.
	-- Only a red bed of ours is replaced.
	function city.set_parent_bed(h, double)
		local compact = h.plan == "cabin" or h.plan == "bungalow"
		local d = h.plan == "cabin" and 7 or compact and 10 or 13
		local y = compact and 0 or 3
		local x = compact and 2 or 4
		local cells, found = {}, false
		for px = x, x + 1 do
			for pd = d, d + 1 do
				local pos = city.at(h, px, pd, y)
				local name = core.get_node(pos).name
				if name:match("^bc_beds:.*red$") then
					found = true
					cells[#cells + 1] = pos
				elseif name ~= "air" then
					return false
				end
			end
		end
		if not found then return false end
		for _, pos in ipairs(cells) do core.set_node(pos, {name = "air"}) end
		if double then
			put_item(h, x, d, y, "bc_beds:double_foot_red", "back")
		else
			put_item(h, x, d, y, "bc_beds:bed_bottom_red", "back")
			put_item(h, x, d + 1, y, "bc_beds:bed_top_red", "back")
		end
		return true
	end

	-- A second child bed next to the first one, for a blended family.
	function city.add_child_bed(h)
		local compact = h.plan == "cabin" or h.plan == "bungalow"
		local d = h.plan == "cabin" and 7 or compact and 10 or 13
		local y = compact and 0 or 3
		local x = h.plan == "cabin" and 11 or compact and 6 or 11
		for pd = d, d + 1 do
			if core.get_node(city.at(h, x, pd, y)).name ~= "air" then return false end
		end
		put_item(h, x, d, y, "bc_beds:bed_bottom_yellow", "back")
		put_item(h, x, d + 1, y, "bc_beds:bed_top_yellow", "back")
		return true
	end

	-- Older houses had two single beds for the parents: give them a double one,
	-- and the child of a small house a bed. Only untouched rooms are changed.
	function city.upgrade_beds(h)
		local compact = h.plan == "cabin" or h.plan == "bungalow"
		local d = h.plan == "cabin" and 7 or compact and 10 or 13
		local y = compact and 0 or 3
		local x = compact and 2 or 6
		local back = city.face(h, "back")
		local function is(px, pd, name)
			local node = core.get_node(city.at(h, px, pd, y))
			return node.name == name and (name == "air" or node.param2 == back)
		end
		local function single(px)
			return is(px, d, "bc_beds:bed_bottom_red") and is(px, d + 1, "bc_beds:bed_top_red")
		end
		local function empty(px)
			return is(px, d, "air") and is(px, d + 1, "air")
		end
		local second = not compact and single(8)
		-- Upstairs in a big house, a wall stands next to the old bed: the double
		-- one goes further into the room.
		local target = compact and x or 4
		if not single(x) or not (compact or second) then return false end
		for _, px in ipairs({target, target + 1}) do
			if px ~= x and not empty(px) then return false end
		end
		for _, bed in ipairs({x, second and 8 or nil}) do
			core.set_node(city.at(h, bed, d + 1, y), {name = "air"})
			core.set_node(city.at(h, bed, d, y), {name = "air"})
		end
		put_item(h, target, d, y, "bc_beds:double_foot_red", "back")
		if compact then
			local child = h.plan == "cabin" and 10 or 5
			if empty(child) then
				put_item(h, child, d, y, "bc_beds:bed_bottom_yellow", "back")
				put_item(h, child, d + 1, y, "bc_beds:bed_top_yellow", "back")
			end
		end
		return true
	end

	local function place_furniture(h)
		for _, item in ipairs(furniture) do
			local x, d, y = item[1], item[2], item[3]
			if not blocked_by_door(x, d, y) then
				put_item(h, x, d, y, item[4], item[5])
			end
		end
	end

	local function place_compact_house(h)
		local furniture_set = h.plan == "cabin" and compact_furniture or bungalow_furniture
		for x = 0, h.width do
			for d = 0, h.depth do
				city.put(city.at(h, x, d, -1), "bc_color:" .. floor_color(x, d))
				if x == 0 or x == h.width or d == 0 or d == h.depth then
					for y = 0, 2 do
						local window = y == 1 and (x == 0 or x == h.width)
							and (d == math.floor(h.depth / 2) or d == math.floor(h.depth / 2) + 1)
						city.put(city.at(h, x, d, y),
							window and "glass:blue" or "bc_color:" .. h.color)
					end
				end
			end
		end

		local door_x = math.floor(h.width / 2)
		city.put(city.at(h, door_x, 0, 0), "bc_doors:door_" .. h.door .. "_a",
			city.face(h, "back"))
		city.put(city.at(h, door_x, 0, 1), "bc_doors:hidden", city.face(h, "back"))
		if not h.skip_furniture then
			for _, item in ipairs(furniture_set) do
				if item[1] < h.width and item[2] < h.depth
						and not (math.abs(item[1] - door_x) <= 1 and item[2] <= 1) then
					put_item(h, item[1], item[2], item[3], item[4], item[5])
				end
			end
		end

		for x = -1, h.width + 1 do
			for d = -1, h.depth + 1 do
				local rise = math.min(d + 1, h.depth + 1 - d)
				local y = 3 + math.floor(rise / 2)
				local roof = rise % 2 == 0 and "bc_stairs:slab_" .. h.roof
					or "bc_color:" .. h.roof
				city.put(city.at(h, x, d, y), h.roofs == false and "air" or roof)
				if x == 0 or x == h.width then
					for yy = 3, y - 1 do
						city.put(city.at(h, x, d, yy),
							h.roofs == false and "air" or "bc_color:" .. h.color)
					end
				end
			end
		end
	end

	function city.build_house(h, roofs)
		h.roofs = roofs
		if h.plan == "cabin" or h.plan == "bungalow" then
			place_compact_house(h)
			return
		end

		for x = 0, 24 do
			for d = 0, 16 do
				local base = "bc_color:" .. (wall(x, d) and "black" or floor_color(x, d))
				city.put(city.at(h, x, d, -1), base)
				if wall(x, d) then city.put(city.at(h, x, d), "bc_color:" .. h.color) end
				if x == 0 or x == 24 then
					for y = 0, 2 do city.put(city.at(h, x, d, y), "bc_color:" .. h.color) end
				end
				if d == 0 or d == 16 then
					for y = 0, 2 do city.put(city.at(h, x, d, y), "bc_color:" .. h.color) end
				end
				city.put(city.at(h, x, d, 2), "bc_color:" .. (wall(x, d) and h.color or "white"))
			end
		end

		-- The upper floor has a stairwell opening; the stairs climb three blocks.
		for x = 0, 24 do
			for d = 0, 16 do
				local stairwell = x == 7 and d >= 3 and d <= 5
				if not stairwell then
					city.put(city.at(h, x, d, 2), "bc_color:" .. (wall(x, d) and h.color or floor_color(x, d)))
				end
				if wall(x, d) then
					for y = 3, 5 do city.put(city.at(h, x, d, y), "bc_color:" .. h.color) end
				end
			end
		end
		make_walls(h, 0, true)
		make_walls(h, 1, true)

		for step = 0, 2 do
			local x, d = 7, 3 + step
			if step > 0 then city.put(city.at(h, x, d, step - 1), "bc_color:" .. h.color) end
			city.put(city.at(h, x, d, step), "bc_stairs:stair_" .. h.color, city.face(h, "back"))
		end

		for _, door in ipairs(doors) do
			local p2 = door[3] == "x" and city.face(h, "back") or 1
			city.put(city.at(h, door[1], door[2], 2), "bc_color:" .. h.color)
			city.put(city.at(h, door[1], door[2]), "bc_doors:door_" .. h.door .. "_a", p2)
			city.put(city.at(h, door[1], door[2], 1), "bc_doors:hidden", p2)
			if door[2] == 7 or door[2] == 10 then
				city.put(city.at(h, door[1], door[2], 5), "bc_color:" .. h.color)
				city.put(city.at(h, door[1], door[2], 3), "bc_doors:door_" .. h.door .. "_a", p2)
				city.put(city.at(h, door[1], door[2], 4), "bc_doors:hidden", p2)
			end
		end
		if not h.skip_furniture then
			place_furniture(h)
		end

		for d = -3, -1 do
			for x = 11, 13 do city.put(city.at(h, x, d, -1), "bc_color:white") end
		end
		for x = 1, 23 do
			if x < 10 or x > 14 then
				local colors = {"red", "yellow", "pink", "white"}
				city.put(city.at(h, x, -1), "bc_flowers:" .. colors[x % 4 + 1])
			end
		end
		-- No fence on the right side: the road to the next house runs there.
		for x = -2, 24 do
			if x < 11 or x > 13 then city.put(city.at(h, x, -3), "fence:white") end
		end
		for d = -2, 17 do
			city.put(city.at(h, -2, d), "fence:white")
		end
		city.roof(h, roofs)
	end

	local function label_for(name)
		if name == "bc_city:sink" then return S("Wash hands"), "wash" end
		if name == "bc_city:cooktop" then return S("Cook a meal"), "cook" end
		if name == "bc_city:toilet" then return S("Use the bathroom"), "wash" end
		if name:find("^bc_home_furniture:frigo") then return S("Have a snack"), "eat" end
		if name:find("^bc_furniture:table") then return S("Eat"), "eat" end
		if name:find("^bc_furniture:chair") or name:find("^bc_stairs:stair_") then
			return S("Sit down"), "sit"
		end
		if name:find("^bc_home_furniture:computer") then return S("Play on the computer"), "computer" end
		if name:find("^bc_home_furniture:armoire") then return S("Get changed"), "work" end
		if name:find("^bc_home_furniture:bench") then return S("Rest"), "sit" end
		if name:find("^bc_beds:bed_bottom") or name:find("^bc_beds:double_foot") then
			return S("Sleep"), "sleep"
		end
		if name:find("^bc_flowers:") then return S("Smell the flowers"), "smell" end
	end

	function city.house_objects(h)
		local result = {}
		local levels = (h.plan == "cabin" or h.plan == "bungalow") and {0} or {0, 3}
		local width, depth = h.width or 24, h.depth or 16
		for _, level in ipairs(levels) do
			for x = 1, width - 1 do
				for d = 1, depth - 1 do
					for y = level, level + 1 do
						local pos = city.at(h, x, d, y)
						local node = core.get_node(pos).name
						local label, action = label_for(node)
						local stairwell = h.plan ~= "cabin" and h.plan ~= "bungalow"
							and level == 0 and x == 7 and d >= 3 and d <= 5
						if label and not stairwell then
							result[#result + 1] = {pos = pos, label = label, action = action,
								double = node:find("^bc_beds:double_") ~= nil}
						end
					end
				end
			end
		end
		return result
	end

	function city.activity(pos)
		local name = core.get_node(pos).name
		local label, action = label_for(name)
		if label then return {label = label, action = action} end
	end

	local function register_fixture(name, description, mesh, colour, boxes)
		core.register_node(name, {
			description = description,
			drawtype = "mesh",
			mesh = mesh,
			tiles = bc_core.furniture_tiles(colour),
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			groups = {cracky = 2, oddly_breakable_by_hand = 2},
			collision_box = {type = "fixed", fixed = boxes},
			selection_box = {type = "fixed", fixed = boxes},
		})
	end

	register_fixture("bc_city:cooktop", S("City cooktop"), "bc_cooktop.obj", "red", {
		{-0.45, -0.5, -0.4, 0.45, 0.2, 0.4},
		{-0.5, 0.2, -0.5, 0.5, 0.3, 0.5},
	})
	register_fixture("bc_city:sink", S("City wash basin"), "bc_sink.obj", "blue", {
		{-0.45, -0.5, -0.4, 0.45, 0.2, 0.4},
		{-0.5, 0.2, -0.5, 0.5, 0.3, 0.5},
	})
	register_fixture("bc_city:toilet", S("City toilet"), "bc_toilet.obj", "blue", {
		{-0.35, -0.5, -0.35, 0.35, 0.15, 0.35},
		{-0.4, 0.15, 0.2, 0.4, 0.4, 0.5},
	})
end
