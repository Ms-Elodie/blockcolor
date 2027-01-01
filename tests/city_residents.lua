-- Run from the repository root with: lua tests/city_residents.lua
local function V(x, y, z) return {x = x, y = y, z = z} end

vector = {
	round = function(p)
		return V(math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5))
	end,
	offset = function(p, x, y, z) return V(p.x + x, p.y + y, p.z + z) end,
	distance = function(a, b)
		return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
	end,
	equals = function(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end,
}
bc_core = {
	character_models = {female = "f.b3d", male = "m.b3d"},
	registered_player_models = {["m.b3d"] = {textures = {}, animations = {}}},
	furniture_tiles = function() return {} end,
}
-- The real layout of a double bed, without the rest of the bed mod.
bc_beds = {double_parts = function(pos, param2, color)
	local dx, dz = ({0, 1, 0, -1})[param2 + 1], ({1, 0, -1, 0})[param2 + 1]
	local function part(name, x, z)
		return {pos = V(pos.x + x, pos.y, pos.z + z),
			name = "bc_beds:double_" .. name .. "_" .. color}
	end
	return {part("foot", 0, 0), part("footr", dz, -dx), part("head", dx, dz),
		part("headr", dx + dz, dz - dx)}
end}

local entities, placed, goal = {}, {}, nil
core = {
	register_chatcommand = function() end,
	register_on_player_receive_fields = function() end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	register_node = function() end,
	register_entity = function(name, def) entities[name] = def end,
	registered_nodes = setmetatable({
		air = {walkable = false}, solid = {walkable = true},
	}, {__index = function() return {walkable = true} end}),
	-- Two floors of a standard house: walkable space at y = 0 and y = 3.
	get_node = function(pos)
		return {name = (pos.y == 0 or pos.y == 3) and "air" or "solid"}
	end,
	set_node = function(pos, node)
		placed[pos.x .. "," .. pos.y .. "," .. pos.z] = node
	end,
	get_objects_inside_radius = function() return {} end,
	find_nodes_in_area = function() return {} end,
	find_path = function(_, to) goal = to return {to} end,
}

local site = {id = 1, origin = V(0, 0, 0), houses = {
	{x = 0, y = 0, z = 0, s = 1, plan = "standard"},
}}
local city = {
	V = V, S = function(message) return message end,
	sites = {site}, bonds = {},
	get_site = function() return site end,
}
dofile("mods/world/bc_city/life/residents.lua")(city)
dofile("mods/world/bc_city/world/layout.lua")(city)

local function resident(y)
	local half = 0.95
	local pos = V(5, y - 0.5 + half, 5)
	return {
		object = {
			get_pos = function() return pos end,
			set_pos = function(_, p) pos = p end,
			get_rotation = function() return V(0, 0, 0) end,
			set_rotation = function() end,
			set_properties = function() end,
		},
		city_id = 1, house = 1, role = 1, half = half,
		needs = {energy = 10, hunger = 80, hygiene = 50, social = 50},
		needs_timer = 0, emotion_timer = 0, voice_timer = 100,
		emotion = "content", queue = {}, wait = 0, pause = 0,
	}
end

for _, action in ipairs({"sleep", "eat", "wash"}) do
	local walker = resident(0)
	walker.task, walker.started = {action = action, pos = V(9, 0, 9)}, false
	city.stop_resident(walker)
	assert(walker.needs.energy == 10 and walker.needs.hunger == 80
			and walker.needs.hygiene == 50,
		"an activity cancelled before it starts must not satisfy needs: " .. action)
end
local eater = resident(0)
eater.task, eater.started = {action = "eat", pos = V(9, 0, 9)}, true
city.stop_resident(eater)
assert(eater.needs.hunger == 35, "a started activity must still satisfy its need")

local function walk_goal(from_y, target_y)
	local walker = resident(from_y)
	walker.queue = {{action = "eat", pos = V(10, target_y, 3)}}
	goal = nil
	entities["bc_city:resident"].on_step(walker, 0.1)
	return goal
end
assert(walk_goal(3, 0).y == 0, "an upstairs resident must walk down to the object")
assert(walk_goal(0, 3).y == 3, "a downstairs resident must walk up to the object")

for _, plan in ipairs({"cabin", "bungalow"}) do
	for _, s in ipairs({1, -1}) do
		placed = {}
		local house = {x = 0, y = 0, z = 0, s = s, plan = plan,
			width = plan == "cabin" and 12 or 18, depth = plan == "cabin" and 10 or 14,
			color = "red", roof = "black", door = "white"}
		city.build_house(house, true)
		local beds, doubles = 0, 0
		for x = 0, house.width do
			for z = -house.depth, house.depth do
				local node = placed[x .. ",0," .. z]
				-- facedir 0 points to +z and 2 points to -z
				local ahead = node and node.param2 == 2 and -1 or 1
				if node and node.name == "bc_beds:bed_bottom_yellow" then
					beds = beds + 1
					local head = placed[x .. ",0," .. (z + ahead)]
					assert(head and head.name == "bc_beds:bed_top_yellow",
						"bed halves must line up in a " .. plan .. " with s=" .. s)
				elseif node and node.name == "bc_beds:double_foot_red" then
					doubles = doubles + 1
					for part, offset in pairs({footr = {ahead, 0}, head = {0, ahead},
							headr = {ahead, ahead}}) do
						local other = placed[(x + offset[1]) .. ",0," .. (z + offset[2])]
						assert(other and other.name == "bc_beds:double_" .. part .. "_red",
							"the double bed must be whole in a " .. plan .. " with s=" .. s)
					end
				end
			end
		end
		assert(beds == 1 and doubles == 1,
			"expected the parents' double bed and the child's bed in a " .. plan)
	end
end

-- The double bed must not go through a wall or a piece of furniture.
local record = core.set_node
for _, plan in ipairs({{name = "cabin", width = 12, depth = 10},
		{name = "bungalow", width = 18, depth = 14},
		{name = "standard", width = 24, depth = 16}}) do
	for _, s in ipairs({1, -1}) do
		local history = {}
		core.set_node = function(pos, node)
			local key = pos.x .. "," .. pos.y .. "," .. pos.z
			history[key] = history[key] or {}
			if node.name ~= "air" then table.insert(history[key], node.name) end
		end
		city.build_house({x = 0, y = 0, z = 0, s = s, plan = plan.name,
			width = plan.width, depth = plan.depth,
			color = "red", roof = "black", door = "white"}, true)
		local parts = 0
		for key, names in pairs(history) do
			for _, name in ipairs(names) do
				if name:find("^bc_beds:double_") then
					parts = parts + 1
					assert(#names == 1, "the double bed of a " .. plan.name .. " with s=" .. s
						.. " overlaps " .. table.concat(names, " and ") .. " at " .. key)
				end
			end
		end
		assert(parts == 4, "expected one whole double bed in a " .. plan.name)
	end
end
core.set_node = record

-- A villager called from the phone joins the player, then follows them.
dofile("mods/world/bc_city/life/phonebook.lua")(city)
local numbers = {}
for house_index = 1, 200 do
	for role = 1, 4 do
		local number = city.phone_number(1, house_index, role)
		assert(number:match("^00 00 00 %d%d %d%d$") and not numbers[number],
			"every villager has their own number, which cannot exist in real life")
		numbers[number] = true
	end
end
core.get_player_by_name = function(name) return name == "other" or name == "me" end
local caller = {
	get_player_name = function() return "me" end,
	get_pos = function() return V(200, 0, 200) end,
	get_look_horizontal = function() return 0 end,
}
local called = resident(0)
assert(city.call_resident(caller, called) and called.following_player == "me")
assert(vector.distance(called.object:get_pos(), caller:get_pos()) < 4,
	"a far villager is brought next to the player")
called.following_player = "other"
assert(not city.call_resident(caller, called), "a villager follows one player at a time")

-- A villager saved with a numbered name gets a new one and keeps their friends.
city.resident_name = function() return "Louis" end
city.bonds["1:Alex 2+1:Sam"] = 20
city.rename_resident({name = "Alex 2", city_id = 1, house = 5, role = 1})
assert(city.bonds["1:Louis+1:Sam"] == 20 and city.bonds["1:Alex 2+1:Sam"] == nil)

-- A villager whose house changed takes the new name and gender, and keeps the
-- name the player chose.
local stored = {["name:1:Nina"] = "Bob"}
local saved_storage = city.storage
city.storage = {
	get_string = function(_, key) return stored[key] or "" end,
	set_string = function(_, key, value) stored[key] = value end,
}
city.resident_name = function() return "Marc" end
city.resident_gender = function() return "Male" end
local moved = {name = "Nina", city_id = 1, house = 2, role = 2, gender = "Female"}
city.rename_resident(moved)
assert(moved.name == "Marc" and moved.gender == "Male")
assert(stored["name:1:Marc"] == "Bob" and stored["name:1:Nina"] == "")
city.storage, city.resident_gender = saved_storage, nil
city.resident_name = function() return "Louis" end

-- A villager rides in the back while somebody drives, then steps out.
bc_core.island_worldgen_enabled = false
core.get_node = function() return {name = "air"} end
local driven = {passenger_seat = {y = 1.2, z = -9}, driver = "me"}
local car = {
	get_pos = function() return V(5, 0.25, 6) end,
	get_yaw = function() return 0 end,
	get_luaentity = function() return driven end,
}
local driving_player = {
	get_player_name = function() return "me" end,
	get_attach = function() return car end,
}
local rider = resident(0)
local attached = false
rider.object.set_attach = function() attached = true end
rider.object.set_detach = function() attached = false end
rider.object.get_attach = function() return attached and car or nil end
assert(city.board_passenger(rider, driving_player) and attached)
assert(not city.board_passenger(resident(0), driving_player), "only one passenger")
entities["bc_city:resident"].on_step(rider, 0.1)
assert(rider.riding, "the passenger stays while the car is driven")
driven.driver = nil
entities["bc_city:resident"].on_step(rider, 0.1)
assert(not rider.riding and not attached and not driven.passenger)
assert(rider.object.get_pos().x ~= 5, "the passenger steps out beside the car")

driven = {passenger_seat = {y = 9, x = 3, yaw = 90}, player = driving_player}
rider = resident(0)
rider.object.set_attach = function() attached = true end
rider.object.set_detach = function() attached = false end
rider.object.get_attach = function() return attached and car or nil end
rider.object.get_pos = function() return V(5, 1, 6) end
assert(city.board_passenger(rider, driving_player), "hovercraft driver is 'player'")
entities["bc_city:resident"].on_step(rider, 0.1)
assert(rider.riding)

-- A second copy of a villager who is already here removes itself.
city.live["1:Louis"] = resident(0)
core.deserialize = function()
	return {name = "Louis", city_id = 1, house = 1, role = 1, texture = "t.png"}
end
local removed = false
entities["bc_city:resident"].on_activate(
	{object = {remove = function() removed = true end}}, "data")
assert(removed, "a villager saved twice comes back only once")

-- In an older mirrored house, the computer had its screen against the wall.
local world = {}
local function at(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
core.get_node = function(pos) return world[at(pos)] or {name = "air", param2 = 0} end
core.set_node = function(pos, node) world[at(pos)] = node end
world["22,0,-1"] = {name = "bc_home_furniture:deskblack", param2 = 3}
world["22,1,-1"] = {name = "bc_home_furniture:computerred", param2 = 3}
city.upgrade_furniture({x = 0, y = 0, z = 0, s = -1, plan = "standard"})
assert(world["23,1,-1"].param2 == 1, "computer now faces its chair, against the wall")
assert(world["23,0,-1"].param2 == 1, "desk turned with it")
assert(not world["22,1,-1"] or world["22,1,-1"].name == "air", "no computer left behind")

-- Every public service is furnished, with no piece on top of another, and the
-- way in left free.
core.registered_nodes = setmetatable({}, {__index = function() return {} end})
local sizes = {police = {18, 14}, hospital = {18, 14}, fire = {18, 14}, taxi = {18, 14},
	market = {12, 10}, cafe = {12, 10}, post = {12, 10}, school = {12, 10},
	library = {12, 10}, cityhall = {24, 16}}
for key, size in pairs(sizes) do
	local taken, count = {}, 0
	local function take(pos, name)
		assert(not taken[at(pos)], key .. " has two pieces in one place: " .. name)
		assert(pos.x > 0 and pos.x < size[1] and -pos.z > 0 and -pos.z < size[2],
			key .. " has a piece in a wall: " .. name)
		assert(pos.y > 0 or not (pos.x == size[1] / 2 and -pos.z <= 2),
			key .. " has a piece in the way: " .. name)
		taken[at(pos)] = true
	end
	core.set_node = function(pos, node)
		take(pos, node.name)
		count = count + 1
		if node.name:find("^bc_home_furniture:desk") then
			assert(node.param2 == 2, "desks of public services face the back")
			take(V(pos.x - 1, pos.y, pos.z), node.name)
		end
	end
	city.furnish_public({key = key, x = 0, y = 0, z = 0, s = -1})
	assert(count >= 7, key .. " needs furniture")
end
-- An older empty building gets the same furniture, once.
world = {}
core.set_node = function(pos, node) world[at(pos)] = node end
local school = {key = "school", x = 0, y = 0, z = 0, s = -1, plan = "cabin",
	width = 12, depth = 10}
assert(city.upgrade_furniture(school) > 0 and world["3,1,-8"], "the school gets a computer")
assert(city.upgrade_furniture(school) == 0, "nothing is added twice")
city.sites = {{public_buildings = {school}}}
assert(city.public_service_at(V(3, 1, -8)) == "school", "the computer belongs to the school")
assert(city.public_service_at(V(30, 1, -8)) == nil)

print("resident activity, floor and bed orientation checks passed")
