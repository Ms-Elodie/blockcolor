local nodes, lbm = {}, nil

local function key(p) return p.x .. "," .. p.y .. "," .. p.z end

bc_core = {sound = function() return {} end}
source_list = {{"blue", "Blue", "0000ff"}}
minetest = {
	registered_nodes = {["bc_color:black"] = {}},
	register_node = function(name, def)
		def.drawtype = def.drawtype or "normal"
		minetest.registered_nodes[name] = def
	end,
	register_lbm = function(def) lbm = def end,
	register_abm = function() end,
	load_area = function() end,
	get_node = function(p) return {name = nodes[key(p)] or "air"} end,
	set_node = function(p, node) nodes[key(p)] = node.name end,
}

dofile("mods/nature/bc_trees/init.lua")

local origin = {x = 0, y = 0, z = 0}
local around = {"0,1,0", "1,0,0", "-1,0,0", "0,0,1", "0,0,-1"}

nodes["0,0,0"] = "bc_trees:big_blue"
for _, k in ipairs(around) do nodes[k] = "bc_color:black" end
lbm.action(origin)
assert(nodes["0,0,0"] == "bc_color:black", "buried tree is removed")

nodes["0,0,0"] = "bc_trees:big_blue"
nodes["0,1,0"] = nil
lbm.action(origin)
assert(nodes["0,0,0"] == "bc_trees:big_blue", "open-air tree is kept")

print("buried_trees: ok")
