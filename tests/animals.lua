-- Animals must leave roads and buried positions, then stay on their lawn.
package.path = "tests/?.lua;" .. package.path

local entities, nodes = {}, {}
local function key(x, y, z) return x .. "," .. y .. "," .. z end

vector = {
	round = function(p)
		return {x = math.floor(p.x + 0.5), y = math.floor(p.y + 0.5),
			z = math.floor(p.z + 0.5)}
	end,
	distance = function(a, b)
		return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
	end,
}

core = {
	registered_nodes = {
		air = {walkable = false},
		["bc_color:black"] = {},
		["bc_color:green"] = {},
	},
	registered_entities = entities,
	get_translator = function() return function(text) return text end end,
	register_entity = function(name, def) entities[name] = def end,
	register_craftitem = function() end,
	register_alias = function() end,
	register_on_player_receive_fields = function() end,
	register_on_leaveplayer = function() end,
	yaw_to_dir = function(yaw) return {x = -math.sin(yaw), y = 0, z = math.cos(yaw)} end,
	get_node = function(p)
		local default = p.y < 1 and "bc_color:black" or "air"
		return {name = nodes[key(p.x, p.y, p.z)] or default}
	end,
}

dofile("mods/mobs/bc_mobs_animal/animals.lua")

-- a lawn east of x = 3, everything else is road
for x = 3, 8 do
	for z = -3, 3 do nodes[key(x, 0, z)] = "bc_color:green" end
end

local function animal(kind, pos)
	local object = {pos = pos}
	function object:get_pos() return {x = self.pos.x, y = self.pos.y, z = self.pos.z} end
	function object:set_pos(p) self.pos = p end
	return setmetatable({object = object}, {__index = entities["bc_mobs_animal:" .. kind]})
end

for _, kind in ipairs({"adultdog", "babydog", "babycat"}) do
	-- the previous system left animals centred on the ground level, inside the road
	local pet = animal(kind, {x = 0, y = 0.5, z = 0})
	assert(pet:settle())
	local pos = pet.object:get_pos()
	local bottom = pos.y + entities["bc_mobs_animal:" .. kind].initial_properties.collisionbox[2]
	assert(pos.x >= 3, kind .. " is still on the road")
	assert(math.abs(bottom - 0.51) < 0.001, kind .. " does not stand on the ground")

	local west, east = math.pi / 2, -math.pi / 2
	local edge = {x = 3, y = pos.y, z = 0}
	assert(not pet:can_walk(edge, west), kind .. " may walk back onto the road")
	assert(pet:can_walk(edge, east), kind .. " cannot walk on its lawn")
end

local placed = animal("adultcat", {x = 0, y = 0.91, z = 0})
placed.placed = true
assert(placed:settle())
assert(placed.object:get_pos().x == 0, "an animal placed by a player was moved")

-- the phone's creator
local creator = mobs_animal
local look = creator.look({kind = "cat", size = "huge", coat = 99})
assert(look.size == "medium" and look.coat == 1, "a wrong choice is not corrected")
look = creator.look({kind = "boy", size = "small", hair = "pink", skin = "none"})
assert(look.gender == "boy" and look.hair == "pink" and look.skin == "light")

local added
core.serialize = function(data) return data end
core.add_entity = function(pos, name, data)
	added = {pos = pos, name = name, data = data}
	return {set_yaw = function() end}
end
for _, size in ipairs(creator.sizes) do
	assert(creator.spawn({kind = "dog", size = size, coat = 5}, {x = 6, y = 1, z = -2}, 0))
	local def = entities[added.name]
	local bottom = added.pos.y
		+ def.initial_properties.collisionbox[2] * def.model.sizes[size]
	assert(added.data.size == size and added.data.coat == 5 and added.data.placed)
	assert(math.abs(bottom - 0.51) < 0.001, size .. " dog does not stand on the ground")
end
assert(creator.spawn({kind = "girl"}, {x = 6, y = 1, z = -2}, 0))
assert(added.name == "bc_mobs_animal:villager" and added.data.gender == "girl")

print("animals ok")
