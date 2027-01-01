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
		{2, 6, 0, "bc_home_furniture:deskblack", "back", prev = {x = 3, d = 5}},
		{2, 6, 1, "bc_home_furniture:computerblack", "back", "Play on the computer", "computer",
			prev = {x = 3, d = 5}},
		{1, 3, 0, "bc_stairs:stair_red", "left", "Sit down", "sit"},
		{1, 1, 0, "light:yellow"}, {7, 1, 0, "bc_flowers:red"},
		{7, 5, 0, "bc_home_furniture:armoirewhite", "right"},
		{15, 4, 0, "bc_city:sink", "right", "Wash hands", "wash", was = {x = 14, d = 5}},
		{15, 5, 0, "bc_home_furniture:frigo" .. "white", "right", "Have a snack", "eat"},
		{15, 3, 0, "bc_city:cooktop", "right", "Cook a meal", "cook", was = {x = 14, d = 4}},
		{15, 2, 0, "bc_stairs:slab_white", was = {d = 3}},
		{10, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{11, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{9, 3, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{10, 2, 0, "bc_furniture:chair_orange", "front", "Sit down", "sit"},
		{11, 4, 0, "bc_furniture:chair_orange", "back", "Sit down", "sit"},
		{9, 1, 0, "light:white"}, {15, 1, 0, "bc_flowers:yellow"},
		{23, 1, 0, "bc_home_furniture:deskblack", "right", prev = {x = 22}},
		{23, 1, 1, "bc_home_furniture:computerred", "right", "Play a game on the computer", "computer",
			prev = {x = 22}},
		{22, 1, 0, "bc_furniture:chair_black", "left", "Sit down", "sit",
			was = {x = 21, side = "right"}, prev = {x = 21}},
		{23, 5, 0, "bc_home_furniture:deskwhite", "right", prev = {x = 22}},
		{23, 5, 1, "bc_home_furniture:computerblue", "right", "Play a game on the computer", "computer",
			prev = {x = 22}},
		{22, 5, 0, "bc_stairs:stair_black", "left", "Sit down", "sit",
			was = {x = 21}, prev = {x = 21}},
		{17, 3, 0, "bc_color:green"}, {17, 4, 0, "bc_color:green"}, {17, 5, 0, "bc_color:green"},
		{17, 3, 1, "bc_color:green"}, {17, 4, 1, "bc_color:green"}, {17, 5, 1, "bc_color:green"},
		{19, 4, 0, "fence:black"}, {21, 2, 0, "bc_stairs:slab_green"},
		{22, 3, 0, "light:pink"}, {18, 1, 0, "bc_home_furniture:armoireblack", "front"},
		{4, 14, 3, "bc_beds:double_foot_red", "back", "Sleep", "sleep"},
		{12, 14, 3, "bc_beds:bed_bottom_yellow", "back", "Sleep", "sleep"},
		{12, 15, 3, "bc_beds:bed_top_yellow", "back"},
		{9, 15, 3, "bc_home_furniture:armoirewhite", "back", prev = {x = 10, d = 14}},
		{10, 15, 3, "bc_home_furniture:armoireorange", "back", prev = {x = 13, d = 14}},
		{14, 15, 3, "bc_city:sink", "back", "Wash hands", "wash", prev = {x = 15, d = 14}},
		{16, 15, 3, "bc_city:toilet", "back", "Use the bathroom", "wash",
			was = {d = 14, side = false}, prev = {d = 14}},
		{19, 13, 3, "bc_home_furniture:deskwhite", "right", prev = {x = 18}},
		{19, 13, 4, "bc_home_furniture:computerwhite", "right", "Study on the computer", "computer",
			prev = {x = 18}},
		{18, 13, 3, "bc_furniture:chair_blue", "left", "Sit down", "sit",
			was = {x = 17, side = "right"}, prev = {x = 17}},
		{19, 15, 3, "light:yellow", prev = {x = 20, d = 14}}, {22, 14, 3, "bc_flowers:pink"},
		{23, 9, 0, "bc_flowers:red"}, {1, 9, 0, "light:white"},
	}
	local compact_furniture = {
		{2, 8, 0, "bc_beds:double_foot_red", "back"},
		{10, 8, 0, "bc_beds:bed_bottom_yellow", "back"},
		{10, 9, 0, "bc_beds:bed_top_yellow", "back"},
		{8, 3, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{7, 3, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{11, 3, 0, "bc_city:sink", "right", "Wash hands", "wash", prev = {x = 9}},
	}
	local bungalow_furniture = {
		{2, 12, 0, "bc_beds:double_foot_red", "back"},
		{5, 12, 0, "bc_beds:bed_bottom_yellow", "back"},
		{5, 13, 0, "bc_beds:bed_top_yellow", "back"},
		{8, 4, 0, "bc_furniture:table_orange", nil, "Eat", "eat"},
		{7, 4, 0, "bc_furniture:chair_orange", "left", "Sit down", "sit"},
		{9, 4, 0, "bc_furniture:chair_orange", "right", "Sit down", "sit"},
		{17, 4, 0, "bc_city:sink", "right", "Wash hands", "wash", prev = {x = 15}},
		{17, 3, 0, "bc_city:cooktop", "right", "Cook a meal", "cook", prev = {x = 15}},
		{14, 13, 0, "bc_home_furniture:deskwhite", "back",
			was = {d = 10, side = false}, prev = {d = 10}},
		{14, 13, 1, "bc_home_furniture:computerwhite", "back", "Study on the computer", "computer",
			was = {d = 10, side = "right"}, prev = {d = 10}},
		{14, 12, 0, "bc_furniture:chair_blue", "front", "Sit down", "sit",
			was = {x = 13, d = 10, side = "right"}, prev = {d = 9}},
	}
	-- `was` and `prev` tell where and how older worlds had a piece.
	local public_furniture = {
		market = {
			{3, 3, 0, "bc_home_furniture:deskwhite", "back", was = {side = false}},
			{8, 9, 0, "bc_home_furniture:frigo" .. "white", "back",
				was = {x = 5, d = 3, side = false}, prev = {x = 5, d = 3}},
			{3, 4, 0, "bc_furniture:chair_orange", "back", was = {x = 4, side = false}},
		},
		cityhall = {
			{10, 4, 0, "bc_home_furniture:deskwhite", "back", was = {side = false}},
			{10, 4, 1, "bc_home_furniture:computerwhite", "back", was = {x = 11, y = 0, side = false}},
			{10, 3, 0, "bc_furniture:chair_blue", "front", was = {x = 9, d = 4, side = false}},
		},
		cafe = {
			{5, 4, 0, "bc_furniture:table_orange"},
			{4, 4, 0, "bc_furniture:chair_orange", "left", was = {side = false}},
			{6, 4, 0, "bc_furniture:chair_orange", "right", was = {side = false}},
			{5, 5, 0, "bc_furniture:chair_orange", "back", was = {side = false}},
		},
	}
	-- Each public service is furnished for its job. The way in and the middle of
	-- the room, where people go, stay free. A desk facing the back wall also
	-- covers the cell on its left.
	local function furnish(key, pieces)
		local list = public_furniture[key] or {}
		public_furniture[key] = list
		for _, piece in ipairs(pieces) do list[#list + 1] = piece end
	end
	local function place(node, side, cells, y)
		local pieces = {}
		for _, cell in ipairs(cells) do
			pieces[#pieces + 1] = {cell[1], cell[2], y or 0, node, side}
		end
		return pieces
	end
	local function office(x, d, color)
		return {
			{x, d, 0, "bc_home_furniture:desk" .. color, "back"},
			{x, d, 1, "bc_home_furniture:computer" .. color, "back"},
			{x, d - 1, 0, "bc_furniture:chair_" .. color, "front"},
		}
	end
	local function beds(color, cells)
		local pieces = {}
		for _, cell in ipairs(cells) do
			pieces[#pieces + 1] = {cell[1], cell[2], 0, "bc_beds:bed_bottom_" .. color, "back"}
			pieces[#pieces + 1] = {cell[1], cell[2] + 1, 0, "bc_beds:bed_top_" .. color, "back"}
		end
		return pieces
	end

	furnish("police", office(7, 5, "blue"))
	furnish("police", office(13, 5, "blue"))
	furnish("police", place("bc_furniture:chair_blue", "left", {{1, 3}, {1, 4}, {1, 5}}))
	furnish("police", place("fence:black", nil,
		{{1, 9}, {2, 9}, {3, 9}, {5, 9}, {5, 10}, {5, 11}, {5, 12}, {5, 13}}))
	furnish("police", beds("blue", {{2, 12}}))
	furnish("police", {{4, 13, 0, "bc_city:toilet", "back"}})
	furnish("police", place("bc_home_furniture:armoireblue", "back",
		{{14, 13}, {15, 13}, {16, 13}, {17, 13}}))

	furnish("hospital", office(5, 5, "white"))
	furnish("hospital", place("bc_furniture:chair_white", "right",
		{{17, 2}, {17, 3}, {17, 4}, {17, 5}}))
	furnish("hospital", beds("white", {{2, 12}, {5, 12}, {12, 12}, {15, 12}}))
	furnish("hospital", {
		{8, 13, 0, "bc_city:sink", "back"},
		{17, 13, 0, "bc_home_furniture:armoirewhite", "back"},
		{1, 1, 0, "bc_flowers:red"},
	})

	furnish("fire", office(5, 5, "red"))
	furnish("fire", place("bc_home_furniture:armoirered", "back",
		{{1, 13}, {2, 13}, {3, 13}, {4, 13}}))
	furnish("fire", beds("red", {{13, 12}, {16, 12}}))
	furnish("fire", {
		{13, 6, 0, "bc_furniture:table_red"},
		{12, 6, 0, "bc_furniture:chair_red", "left"},
		{14, 6, 0, "bc_furniture:chair_red", "right"},
		{17, 8, 0, "bc_city:cooktop", "right"},
		{17, 9, 0, "bc_home_furniture:frigored", "right"},
	})

	furnish("taxi", office(5, 5, "yellow"))
	furnish("taxi", place("bc_furniture:chair2_yellow", "left", {{1, 8}, {1, 9}, {1, 10}}))
	furnish("taxi", {
		{3, 9, 0, "bc_furniture:table_yellow"},
		{13, 9, 0, "bc_furniture:table_yellow"},
		{12, 9, 0, "bc_furniture:chair_yellow", "left"},
		{14, 9, 0, "bc_furniture:chair_yellow", "right"},
		{17, 8, 0, "bc_city:cooktop", "right"},
		{17, 9, 0, "bc_home_furniture:frigoyellow", "right"},
		{16, 13, 0, "bc_home_furniture:armoireyellow", "back"},
		{17, 13, 0, "bc_home_furniture:armoireyellow", "back"},
	})

	furnish("market", place("bc_home_furniture:armoiregreen", "back", {{1, 9}, {2, 9}, {3, 9}}))
	furnish("market", place("bc_home_furniture:frigowhite", "back", {{10, 9}, {11, 9}}))
	furnish("market", place("bc_furniture:table_green", nil, {{2, 6}, {3, 6}, {9, 6}, {10, 6}}))

	furnish("cafe", {
		{2, 7, 0, "bc_furniture:table_orange"},
		{1, 7, 0, "bc_furniture:chair_orange", "left"},
		{3, 7, 0, "bc_furniture:chair_orange", "right"},
		{10, 4, 0, "bc_furniture:table_orange"},
		{9, 4, 0, "bc_furniture:chair_orange", "left"},
		{11, 4, 0, "bc_furniture:chair_orange", "right"},
		{10, 7, 0, "bc_home_furniture:deskorange", "back"},
		{10, 9, 0, "bc_home_furniture:frigoorange", "back"},
		{11, 9, 0, "bc_city:cooktop", "back"},
	})

	furnish("post", office(4, 4, "yellow"))
	furnish("post", place("bc_home_furniture:armoireyellow", "back",
		{{1, 9}, {2, 9}, {3, 9}, {9, 9}, {10, 9}, {11, 9}}))
	furnish("post", place("bc_furniture:chair_red", "right", {{11, 3}, {11, 4}}))

	furnish("school", office(3, 8, "yellow"))
	furnish("school", place("bc_color:black", nil, {{5, 9}, {6, 9}, {7, 9}}, 1))
	furnish("school", place("bc_furniture:table_yellow", nil, {{2, 4}, {4, 4}, {8, 4}, {10, 4}}))
	furnish("school", place("bc_furniture:chair_blue", "front", {{2, 3}, {4, 3}, {8, 3}, {10, 3}}))

	furnish("library", office(10, 4, "pink"))
	furnish("library", place("bc_home_furniture:armoirepink", "back",
		{{1, 9}, {2, 9}, {4, 9}, {5, 9}, {7, 9}, {8, 9}, {10, 9}, {11, 9}}))
	furnish("library", place("bc_furniture:chair2_pink", "left", {{1, 2}, {1, 3}}))
	furnish("library", {
		{3, 5, 0, "bc_furniture:table_pink"},
		{2, 5, 0, "bc_furniture:chair_pink", "left"},
		{4, 5, 0, "bc_furniture:chair_pink", "right"},
	})

	furnish("cityhall", place("bc_furniture:chair_blue", "right", {{15, 2}, {15, 3}, {15, 4}}))
	furnish("cityhall", place("bc_home_furniture:armoireblue", "back", {{9, 6}, {10, 6}}))
	furnish("cityhall", {{15, 1, 0, "bc_flowers:yellow"}})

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

	-- The side is where the back of the furniture goes. Houses are only mirrored
	-- in depth, so left and right are the same for all of them.
	function city.face(h, side)
		local back = h.s == 1 and 0 or 2
		return ({back = back, front = (back + 2) % 4, left = 3, right = 1})[side]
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

	-- A desk covers two cells: turned sideways, it may have to start one cell
	-- further to stay where it is expected.
	local function depth_of(h, d, name, side)
		local step = side == "right" and -h.s or side == "left" and h.s
		if step == -1 and name:find("^bc_home_furniture:desk") then return d + 1 end
		return d
	end

	-- The row where beds start, their head against the back wall.
	local function bed_row(h)
		return h.plan == "cabin" and 8 or h.plan == "bungalow" and 12 or 14
	end

	-- Older houses had their beds away from the wall: move them whole.
	local function move_beds(h)
		local level = (h.plan == "cabin" or h.plan == "bungalow") and 0 or 3
		local old = h.plan == "cabin" and 7 or h.plan == "bungalow" and 10 or 13
		local shift = bed_row(h) - old
		local beds, moving = {}, {}
		for x = 1, (h.width or 24) - 1 do
			local first = city.at(h, x, old, level)
			local second = city.at(h, x, old + 1, level)
			local a, b = core.get_node(first), core.get_node(second)
			if a.name:find("^bc_beds:") and b.name:find("^bc_beds:") then
				for i, node in ipairs({a, b}) do
					local d = old + i - 1
					beds[#beds + 1] = {old = city.at(h, x, d, level),
						new = city.at(h, x, d + shift, level), node = node}
					moving[x .. ":" .. d] = true
				end
			end
		end
		for _, bed in ipairs(beds) do
			local d = (bed.new.z - h.z) * h.s
			if not moving[(bed.new.x - h.x) .. ":" .. d]
					and core.get_node(bed.new).name ~= "air" then
				return 0
			end
		end
		-- swap_node: removing a bed piece the usual way would take its other half.
		for _, bed in ipairs(beds) do core.swap_node(bed.old, {name = "air"}) end
		for _, bed in ipairs(beds) do core.swap_node(bed.new, bed.node) end
		return #beds
	end

	-- A double bed takes `x` and `x + 1`, whichever way the house faces.
	local function put_item(h, x, d, y, name, side)
		local facing = side and city.face(h, side) or 0
		d = depth_of(h, d, name, side)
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
		local d = bed_row(h)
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
		local d = bed_row(h)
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

	-- The key of the public building around a position, if any.
	function city.public_service_at(pos)
		for _, site in ipairs(city.sites or {}) do
			for _, h in ipairs(site.public_buildings or {}) do
				local d = (pos.z - h.z) * h.s
				if pos.x >= h.x and pos.x <= h.x + h.width and d >= 0 and d <= h.depth
						and pos.y >= h.y and pos.y <= h.y + 5 then
					return h.key
				end
			end
		end
	end

	function city.furnish_public(h)
		for _, item in ipairs(public_furniture[h.key] or {}) do
			put_item(h, item[1], item[2], item[3], item[4], item[5])
		end
		if city.place_locker then city.place_locker(h) end
	end

	-- The emblem of the service: a flag just past the front corner, so that it
	-- never hides the name of the building, and a picture on the back wall of
	-- the room. Only empty places are filled.
	function city.decorate_public(h)
		local door_x = math.floor(h.width / 2)
		local cityhall = h.plan == "standard"
		local back_wall = h.s == -1 and 5 or 4
		local pieces = {
			{"service_", -1, -1, 0, 0},
			{"frame_", cityhall and 14 or door_x, cityhall and 6 or h.depth - 1,
				cityhall and 1 or 2, back_wall},
		}
		local added = 0
		for _, piece in ipairs(pieces) do
			local pos = city.at(h, piece[2], piece[3], piece[4])
			local name = "bc_flags:" .. piece[1] .. h.key
			if core.registered_nodes[name] and core.get_node(pos).name == "air" then
				core.set_node(pos, {name = name, param2 = piece[5]})
				added = added + 1
			end
		end
		return added
	end

	-- Furnishes an older public building, filling only empty places. A computer
	-- needs its desk, and the top of a bed its bottom.
	local function add_missing(h)
		local added = 0
		for _, item in ipairs(public_furniture[h.key]) do
			local x, d, y, name, side = item[1], item[2], item[3], item[4], item[5]
			local pos = city.at(h, x, d, y)
			local fits = not item.was and core.get_node(pos).name == "air"
			if fits and name:find("^bc_home_furniture:desk") then
				local param2 = side and city.face(h, side) or 0
				local step = ({[0] = {1, 0}, {0, -1}, {-1, 0}, {0, 1}})[param2]
				fits = core.get_node(V(pos.x + step[1], pos.y, pos.z + step[2])).name == "air"
			elseif fits and name:find("^bc_home_furniture:computer") then
				fits = core.get_node(city.at(h, x, d, y - 1)).name
					:find("^bc_home_furniture:desk") ~= nil
			elseif fits and name:find("^bc_beds:bed_top_") then
				fits = core.get_node(city.at(h, x, d - 1, y)).name
					:find("^bc_beds:bed_bottom_") ~= nil
			end
			if fits then
				put_item(h, x, d, y, name, side)
				added = added + 1
			end
		end
		return added
	end

	-- Puts right the furniture of an older building. A piece is only moved or
	-- turned if it is still as the game had left it, and its new place is free.
	function city.upgrade_furniture(h)
		local items = public_furniture[h.key]
			or h.plan == "cabin" and compact_furniture
			or h.plan == "bungalow" and bungalow_furniture
			or furniture
		local function key(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
		local moved_beds = move_beds(h)
		local moves, vacated = {}, {}
		for _, item in ipairs(items) do
			local name, side = item[4], item[5]
			local new = city.at(h, item[1], depth_of(h, item[2], name, side), item[3])
			local param2 = side and city.face(h, side) or 0
			-- Beds are moved whole, above.
			local specs = name:find("^bc_beds:") and {} or {item.was or {}, item.prev}
			for _, spec in ipairs(specs) do
				local old_side = side
				if spec.side ~= nil then old_side = spec.side or nil end
				local plain = old_side and city.face(h, old_side) or 0
				local old_param2 = plain
				if h.s == -1 and (old_side == "left" or old_side == "right") then
					old_param2 = (old_param2 + 2) % 4
				end
				local old = city.at(h, spec.x or item[1], spec.d or item[2], spec.y or item[3])
				local node = core.get_node(old)
				local away = key(old) ~= key(new)
				if node.name == name and not vacated[key(old)]
						and (away and (node.param2 == old_param2 or node.param2 == plain)
							or not away and node.param2 == old_param2 and old_param2 ~= param2) then
					moves[#moves + 1] = {old = old, new = new, name = name, param2 = param2}
					vacated[key(old)] = true
					break
				end
			end
		end
		local kept = {}
		for _, move in ipairs(moves) do
			if vacated[key(move.new)] or core.get_node(move.new).name == "air" then
				kept[#kept + 1] = move
			end
		end
		for _, move in ipairs(kept) do core.set_node(move.old, {name = "air"}) end
		for _, move in ipairs(kept) do
			core.set_node(move.new, {name = move.name, param2 = move.param2})
		end
		-- Some pieces had taken the place of a piece of wall.
		if h.plan == "standard" and not h.key then
			for _, move in ipairs(kept) do
				local x, d = move.old.x - h.x, (move.old.z - h.z) * h.s
				if wall(x, d) and core.get_node(move.old).name == "air" then
					core.set_node(move.old, {name = "bc_color:" .. h.color})
				end
			end
		end
		local added = 0
		if public_furniture[h.key] then
			added = add_missing(h) + city.decorate_public(h)
		end
		return moved_beds + #kept + added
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
		if name:find("^bc_city:locker_") then return S("Change clothes"), "locker" end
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

	-- The direction of the back of a piece used from its front.
	function city.fixture_back(pos)
		local node = core.get_node(pos)
		local name = node.name
		if name == "bc_city:sink" or name == "bc_city:cooktop" or name == "bc_city:toilet"
				or name:find("^bc_city:locker_") or name:find("^bc_home_furniture:frigo")
				or name:find("^bc_home_furniture:armoire") then
			return core.facedir_to_dir(node.param2)
		end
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
