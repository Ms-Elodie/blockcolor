-- Run from the repository root with: lua tests/road_blocks.lua
local nodes, world, objects = {}, {}, {}
local time = 0
local function V(x, y, z) return {x = x, y = y, z = z} end
local function key(p) return p.x .. "," .. p.y .. "," .. p.z end
local receivers = {}
core = {
	register_node = function(name, def) nodes[name] = def end,
	register_on_player_receive_fields = function(f) receivers[#receivers + 1] = f end,
	get_node = function(p) return world[key(p)] or {name = "air", param2 = 0} end,
	get_gametime = function() return time end,
	get_objects_inside_radius = function() return objects end,
}
local city = {V = V, S = function(text) return text end}
dofile("mods/world/bc_city/traffic/roads.lua")(city)
dofile("mods/world/bc_city/traffic/blocks.lua")(city)

local function place(x, y, z, name, param2)
	world[x .. "," .. y .. "," .. z] = {name = name, param2 = param2 or 0}
end

-- A road going north, then east: free vehicles follow it and turn back at its end.
for z = 0, 3 do place(0, 0, z, "bc_city:road") end
place(1, 0, 3, "bc_city:road_line")
local target, heading = city.next_road(0, 0, 1, 0)
assert(target.z == 2 and heading == 0, "straight on")
target, heading = city.next_road(0, 0, 3, 0)
assert(target.x == 1 and heading == 1, "turns with the road")
target, heading = city.next_road(1, 0, 3, 1)
assert(target.x == 0 and heading == 3, "turns back at a dead end")

place(0, 1, 3, "bc_city:road_arrow", 1)
target, heading = city.next_road(0, 0, 3, 2)
assert(target.x == 1 and heading == 1, "the arrow gives the way")
place(0, 1, 1, "bc_city:road_arrow", 2)
target, heading = city.next_road(0, 0, 1, 0)
assert(target.z == 2 and heading == 0, "an arrow pointing back is ignored")
world[key(V(0, 1, 1))] = nil
world[key(V(0, 1, 3))] = nil
place(0, 1, 2, "bc_city:road_barrier")
target, heading = city.next_road(0, 0, 1, 0)
assert(target.z == 0 and heading == 2, "a barrier closes the road")
world[key(V(0, 1, 2))] = nil

local function car()
	return {object = {set_pos = function() end}}
end
local north, p = V(0, 0, 1), V(0, 1.25, 1)

local loop_car = car()
place(0, 1, 2, "bc_city:road_barrier")
city.obey_road(loop_car, p, north, 0.1)
assert(loop_car.free == 2, "a loop vehicle turns back before a barrier")
world[key(V(0, 1, 2))] = nil

place(1, 1, 1, "bc_city:road_stop", 0)
local stopping = car()
assert(city.obey_road(stopping, p, north, 0.1), "stops at the sign")
assert(not city.obey_road(stopping, p, north, 3), "then drives on")
assert(not city.obey_road(car(), p, V(0, 0, -1), 0.1),
	"a sign only concerns the direction it was placed for")

place(1, 1, 1, "bc_city:road_slow", 0)
local slow = car()
city.obey_road(slow, p, north, 0.1)
assert(slow.slow > 0, "slows down")

place(1, 1, 1, "bc_city:traffic_light", 0)
assert(city.obey_road(car(), p, north, 0.1), "stops at a red light")
time = 8
assert(not city.obey_road(car(), p, north, 0.1), "drives at a green light")
assert(city.light_is_red(1), "the crossing road has the opposite colour")
world[key(V(1, 1, 1))] = nil

place(0, 0, 3, "bc_city:road_crosswalk")
local walker = V(0, 0.5, 3)
objects = {{is_player = function() return true end, get_luaentity = function() end,
	get_pos = function() return walker end}}
assert(city.obey_road(car(), p, north, 0.1), "lets people cross")
walker = V(3, 0.5, 3)
assert(not city.obey_road(car(), p, north, 0.1), "not people beside the crossing")
objects = {}
assert(not city.obey_road(car(), p, north, 0.1))

local list, added = {}, {}
local chosen_color
local player = {get_inventory = function()
	return {set_list = function() added = {} end,
		add_item = function(_, _, item) added[#added + 1] = item end}
end, get_attribute = function() return chosen_color end}
receivers[1](player, "", {bc_city_road_stop = true}, list)
assert(#added == 10 and added[1] == "bc_city:road_stop 99", "the menu gives the kit")
for _, item in ipairs(added) do assert(nodes[item:match("^%S+")]) end
chosen_color = "red"
receivers[1](player, "", {bc_city_road_stop = true}, list)
assert(#added == 10 and added[1] == "bc_city:red_road_stop 99", "in the chosen colour")
for _, item in ipairs(added) do assert(nodes[item:match("^%S+")], item) end

-- Coloured blocks steer vehicles like the normal ones.
place(1, 1, 1, "bc_city:blue_traffic_light", 0)
time = 0
assert(city.obey_road(car(), p, north, 0.1), "a coloured light stops vehicles")
world[key(V(1, 1, 1))] = nil
for x = 0, 0 do place(x, 0, 2, "bc_city:pink_road") end
target, heading = city.next_road(0, 0, 1, 0)
assert(target.z == 2, "vehicles drive on coloured roads")
assert(nodes["bc_city:white_road_stop"].inventory_image:find("_marks", 1, true),
	"white markings turn dark on white")

-- The road block lays a wide road like those of the city.
core.registered_nodes = setmetatable({
	air = {walkable = false, buildable_to = true}, ["bc_color:green"] = {},
	["bc_color:black"] = {}, ["bc_color:white"] = {},
}, {__index = nodes})
core.set_node = function(p, node) world[key(p)] = {name = node.name, param2 = node.param2 or 0} end
core.is_protected = function() return false end
core.dir_to_facedir = function() return 0 end
world = {}
for x = -6, 6 do
	for z = 0, 9 do place(x, 0, z, "bc_color:green") end
end
local builder = {get_player_control = function() return {} end,
	get_player_name = function() return "p" end, get_look_dir = function() end}
local function use(item, x, z)
	nodes[item].on_place({get_name = function() return item end}, builder,
		{type = "node", under = V(x, 0, z)})
end
local function at(x, z) return world[key(V(x, 0, z))].name end
use("bc_city:road", 0, 0)
assert(at(-3, 0) == "bc_city:pavement" and at(3, 3) == "bc_city:pavement", "sidewalks")
assert(at(-4, 0) == "bc_color:green" and at(4, 0) == "bc_color:green", "seven wide")
assert(at(0, 0) == "bc_city:road_line" and at(1, 0) == "bc_city:road", "middle line")
use("bc_city:road", 2, 3)
assert(at(-3, 6) == "bc_city:pavement" and at(4, 6) == "bc_color:green", "extends straight")

target, heading = city.next_road(2, 0, 6, 0)
assert(target.x == -2 and target.z == 6 and heading == 2, "turns back into the other lane")

use("bc_city:road_crosswalk", 1, 2)
for x = -2, 2 do assert(at(x, 2) == "bc_city:road_crosswalk", "crossing spans the road") end
assert(at(-3, 2) == "bc_city:pavement" and at(3, 2) == "bc_city:pavement",
	"a crossing leaves the sidewalks")

use("bc_city:road", 1, 2)
assert(at(1, 2) == "bc_city:road" and at(0, 2) == "bc_city:road_crosswalk"
	and at(-3, 2) == "bc_city:pavement", "inside a road, one block is replaced")
use("bc_city:blue_road", 0, 1)
assert(at(0, 1) == "bc_city:blue_road" and at(1, 1) == "bc_city:road", "in its colour")

for x = -14, -6 do
	for z = 0, 5 do place(x, 0, z, "bc_color:green") end
end
use("bc_city:blue_road", -10, 0)
assert(at(-10, 2) == "bc_city:blue_road_line" and at(-9, 2) == "bc_city:blue_road"
	and at(-13, 0) == "bc_city:pavement", "a coloured road has a line and sidewalks")

print("Road block checks passed")
