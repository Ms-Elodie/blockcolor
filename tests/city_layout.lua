-- Run from the repository root with: lua tests/city_layout.lua
local function V(x, y, z)
	return {x = x, y = y, z = z}
end

local function key(pos)
	return pos.x .. ":" .. pos.y .. ":" .. pos.z
end

local nodes = {}
core = {
	registered_nodes = setmetatable({}, {
		__index = function() return {walkable = true} end,
	}),
	set_node = function(pos, node)
		nodes[key(pos)] = {name = node.name, param2 = node.param2 or 0}
	end,
	get_node = function(pos)
		return nodes[key(pos)] or {name = "air"}
	end,
	register_node = function(name, definition)
		core.registered_nodes[name] = definition
	end,
}

local city = {V = V, S = function(text) return text end}
dofile("mods/city/layout.lua")(city)

local function name_at(house, x, d, y)
	return core.get_node(city.at(house, x, d, y)).name
end

local function is_furniture(name)
	return name:find("^hdb:") ~= nil
		or name:find("^ma_pops_furniture:") ~= nil
		or name:find("^beds:") ~= nil
		or name:find("^stairs:stair_") ~= nil
		or name == "city:sink"
		or name == "city:cooktop"
		or name == "city:toilet"
		or name == "color:green"
		or name == "fence:black"
end

local function assert_door_clearance(house, doors)
	for _, door in ipairs(doors) do
		local levels = {0}
		if door[2] == 7 or door[2] == 10 then
			levels[2] = 3
		end
		for _, floor_y in ipairs(levels) do
			for x = door[1] - 1, door[1] + 1 do
				for d = door[2] - 1, door[2] + 1 do
					for y = floor_y, floor_y + 1 do
						local name = name_at(house, x, d, y)
						assert(not is_furniture(name),
							house.plan .. " furniture blocks door approach at "
								.. x .. "," .. d .. "," .. y .. ": " .. name)
					end
				end
			end
		end
	end
end

local function is_roof(name, roof_color)
	return name == "color:" .. roof_color
		or name == "stairs:slab_" .. roof_color
end

local function assert_roof(house)
	local min_x, max_x = -1, house.width + 1
	local min_d, max_d = -1, house.depth + 1
	for d = min_d, max_d do
		local has_left_roof, has_right_roof = false, false
		for y = 3, 20 do
			has_left_roof = has_left_roof or is_roof(name_at(house, min_x, d, y), house.roof)
			has_right_roof = has_right_roof or is_roof(name_at(house, max_x, d, y), house.roof)
		end
		assert(has_left_roof, house.plan .. " roof does not cover the left exterior edge")
		assert(has_right_roof, house.plan .. " roof does not cover the right exterior edge")
	end
	for x = min_x, max_x do
		local has_front_roof, has_back_roof = false, false
		for y = 3, 20 do
			has_front_roof = has_front_roof or is_roof(name_at(house, x, min_d, y), house.roof)
			has_back_roof = has_back_roof or is_roof(name_at(house, x, max_d, y), house.roof)
		end
		assert(has_front_roof, house.plan .. " roof does not cover the front exterior edge")
		assert(has_back_roof, house.plan .. " roof does not cover the back exterior edge")
	end

	local first_clear_y, last_clear_y = house.plan == "standard" and 4 or 1,
		house.plan == "standard" and 5 or 2
	for x = 1, house.width - 1 do
		for d = 1, house.depth - 1 do
			for y = first_clear_y, last_clear_y do
				assert(not is_roof(name_at(house, x, d, y), house.roof),
					house.plan .. " roof obstructs interior headroom at "
						.. x .. "," .. d .. "," .. y)
			end
		end
	end
end

local plans = {
	{name = "standard", width = 24, depth = 16},
	{name = "cabin", width = 12, depth = 10},
	{name = "bungalow", width = 18, depth = 14},
}
local standard_doors = {
	{12, 0}, {4, 7}, {12, 7}, {20, 7},
	{3, 10}, {10, 10}, {15, 10}, {18, 10}, {22, 10}, {0, 8},
}

for _, plan in ipairs(plans) do
	nodes = {}
	local house = {
		x = 100, y = 20, z = 300, s = 1,
		plan = plan.name, width = plan.width, depth = plan.depth,
		color = "red", roof = "blue", door = "red",
	}
	city.build_house(house, true)
	assert_roof(house)

	if house.plan == "standard" then
		assert_door_clearance(house, standard_doors)
		for step = 0, 2 do
			local d, y = 3 + step, step
			assert(name_at(house, 7, d, y) == "stairs:stair_red",
				"standard stair flight is missing step " .. step)
			for head_y = y + 1, y + 2 do
				assert(name_at(house, 7, d, head_y) == "air",
					"standard stair flight is blocked at depth " .. d)
			end
		end
		for d = 3, 5 do
			local name = name_at(house, 7, d, 2)
			assert(name == "air" or name == "stairs:stair_red",
				"standard stairwell opening is blocked at depth " .. d)
		end
		assert(name_at(house, 7, 6, 2) ~= "air",
			"standard upper-floor landing is missing")
		for y = 3, 4 do
			assert(name_at(house, 7, 6, y) == "air",
				"standard upper-floor landing is blocked at height " .. y)
		end
	else
		local door_x = math.floor(house.width / 2)
		assert(name_at(house, door_x, 0, 0) == "doors:door_red_a",
			house.plan .. " entrance door is missing")
		assert(name_at(house, door_x, 0, 1) == "doors:hidden",
			house.plan .. " entrance upper door is missing")
		assert_door_clearance(house, {{door_x, 0}})
	end
end

print("city furniture, roof, and stair access checks passed")
