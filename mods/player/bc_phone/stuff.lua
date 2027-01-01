-- Stuff

dofile(minetest.get_modpath("bc_phone") .. "/build.lua")
dofile(minetest.get_modpath("bc_phone") .. "/decoration.lua")
dofile(minetest.get_modpath("bc_phone") .. "/tools.lua")
dofile(minetest.get_modpath("bc_phone") .. "/trees.lua")
dofile(minetest.get_modpath("bc_phone") .. "/planets.lua")
dofile(minetest.get_modpath("bc_phone") .. "/vehicules.lua")
dofile(minetest.get_modpath("bc_phone") .. "/letters.lua")
dofile(minetest.get_modpath("bc_phone") .. "/maths.lua")

-- Initial Stuff and Delete Legacy Stuff

minetest.register_on_joinplayer(function(player)
	player:get_inventory():set_list("main", {})

	player:get_inventory():add_item('main', 'bc_flowers:white')
	player:get_inventory():add_item('main', 'bc_flowers:black')
	player:get_inventory():add_item('main', 'bc_flowers:red')
	player:get_inventory():add_item('main', 'bc_flowers:orange')
	player:get_inventory():add_item('main', 'bc_flowers:yellow')
	player:get_inventory():add_item('main', 'bc_flowers:pink')
	player:get_inventory():add_item('main', 'bc_flowers:green')
	player:get_inventory():add_item('main', 'bc_flowers:blue')
end)
