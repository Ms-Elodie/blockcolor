-- Run from the repository root with: lua tests/doors_registration.lua
local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do
		result[copy(key)] = copy(item)
	end
	return result
end
table.copy = copy

source_list = {
	{"black", "Black", "292421"},
	{"blue", "Blue", "0000FF"},
	{"green", "Green", "00FF00"},
	{"white", "White", "F5F5F5"},
	{"orange", "Orange", "FF6103"},
	{"red", "Red", "FF0000"},
	{"yellow", "Yellow", "FFFF00"},
	{"pink", "Pink", "FF69B4"},
}
bc_core = {
	sound_wood = function() return {} end,
	sound_glass = function() return {} end,
}

local used_definitions = {}
local current_node, current_meta
local function register_item(name, def)
	name = name:gsub("^:", "")
	assert(not used_definitions[def], "Item definition table was reused: " .. name)
	used_definitions[def] = true
	def.name = name
	return name
end
minetest = {
	registered_nodes = {},
	register_lbm = function() end,
	register_craftitem = register_item,
	register_node = function(name, def)
		name = register_item(name, def)
		minetest.registered_nodes[name] = def
	end,
	get_node = function() return current_node end,
	get_meta = function() return current_meta end,
	swap_node = function(_, node) current_node = node end,
	sound_play = function() end,
}

dofile("mods/nodes/bc_doors/init.lua")

for _, color_info in ipairs(source_list) do
	local color = color_info[1]
	local name = "bc_doors:door_" .. color
	local left = minetest.registered_nodes[name .. "_a"]
	local right = minetest.registered_nodes[name .. "_b"]
	assert(left ~= right)
	assert(left.name == name .. "_a" and left.mesh == "door_a.obj")
	assert(right.name == name .. "_b" and right.mesh == "door_b.obj")
	assert(left.door.name == name and right.door.name == name)

	for _, hinge in ipairs({"_a", "_b"}) do
		for facedir = 0, 3 do
			local state = hinge == "_a" and 0 or 2
			current_node = {name = name .. hinge, param2 = facedir}
			current_meta = {
				get_int = function(_, key) return key == "state" and state or 0 end,
				get_string = function(_, key)
					return key == "state" and tostring(state) or ""
				end,
				set_int = function(_, _, value) state = value end,
			}
			local door = assert(doors.get({x = 0, y = 0, z = 0}))
			assert(door:open() and door:state())
			assert(door:close() and not door:state())
			assert(current_node.name == name .. hinge and current_node.param2 == facedir)
		end
	end

	local trapdoor = minetest.registered_nodes["bc_doors:trapdoor_" .. color]
	local trapdoor_open = minetest.registered_nodes["bc_doors:trapdoor_" .. color .. "_open"]
	assert(trapdoor ~= trapdoor_open)
	assert(trapdoor.groups.not_in_creative_inventory == nil)
	assert(trapdoor_open.groups.not_in_creative_inventory == 1)
end

local gate_closed = minetest.registered_nodes["doors_smallwhite_closed"]
local gate_open = minetest.registered_nodes["doors_smallwhite_open"]
assert(gate_closed ~= gate_open)
assert(gate_closed.gate == "doors_smallwhite_open")
assert(gate_open.gate == "doors_smallwhite_closed")
assert(gate_closed.groups.not_in_creative_inventory == nil)
assert(gate_open.groups.not_in_creative_inventory == 1)

print("Door registration and open/close checks passed")
