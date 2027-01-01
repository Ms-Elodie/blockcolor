-- Stuff

dofile(minetest.get_modpath("bc_phone") .. "/catalog/build.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/decoration.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/tools.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/trees.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/planets.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/vehicules.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/letters.lua")
dofile(minetest.get_modpath("bc_phone") .. "/catalog/maths.lua")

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
