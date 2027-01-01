local nodes = {}
local function at(x, y, z) return x .. "," .. y .. "," .. z end

core = {
	registered_nodes = {air = {walkable = false}, stone = {walkable = true}},
	get_item_group = function() return 0 end,
	get_node = function(pos)
		return {name = nodes[at(pos.x, pos.y, pos.z)] or (pos.y < 0 and "stone" or "air")}
	end,
}

local city = {V = function(x, y, z) return {x = x, y = y, z = z} end, road_kind = {}}
dofile("mods/world/bc_city/life/walking.lua")(city)

-- A road from west to east, with pavements and one crossing at x = 10.
for x = -80, 80 do
	for z = 2, 8 do
		local name = (z == 2 or z == 8) and "bc_city:pavement" or "bc_city:road"
		if x >= 9 and x <= 11 then name = "bc_city:road_crosswalk" end
		nodes[at(x, -1, z)] = name
	end
end

local V = city.V
local path = city.walk_route(V(0, 0, 0), V(0, 0, 10))
assert(path and path[1].x == 0 and path[#path].z == 10, "the other side is reached")
assert(not city.jaywalks(path), "the road is crossed on the crossing")
assert(city.jaywalks({V(0, 0, 0), V(0, 0, 5)}), "walking on the road is noticed")

for x = 9, 11 do
	for z = 3, 7 do nodes[at(x, -1, z)] = "bc_city:road" end
end
path = city.walk_route(V(0, 0, 0), V(0, 0, 10))
assert(path and #path == 11, "without a crossing, the road is crossed straight")
