-- Normal Trees

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.normaltrees then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_trees:normal_white')
		player:get_inventory():add_item('main', 'bc_trees:normal_black')
		player:get_inventory():add_item('main', 'bc_trees:normal_red')
		player:get_inventory():add_item('main', 'bc_trees:normal_orange')
		player:get_inventory():add_item('main', 'bc_trees:normal_yellow')
		player:get_inventory():add_item('main', 'bc_trees:normal_pink')
		player:get_inventory():add_item('main', 'bc_trees:normal_green')
		player:get_inventory():add_item('main', 'bc_trees:normal_blue')
	end
end)


-- Small Trees

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.smalltrees then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_trees:small_white')
		player:get_inventory():add_item('main', 'bc_trees:small_black')
		player:get_inventory():add_item('main', 'bc_trees:small_red')
		player:get_inventory():add_item('main', 'bc_trees:small_orange')
		player:get_inventory():add_item('main', 'bc_trees:small_yellow')
		player:get_inventory():add_item('main', 'bc_trees:small_pink')
		player:get_inventory():add_item('main', 'bc_trees:small_green')
		player:get_inventory():add_item('main', 'bc_trees:small_blue')
	end
end)

-- Big Trees

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.bigtrees then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_trees:big_white')
		player:get_inventory():add_item('main', 'bc_trees:big_black')
		player:get_inventory():add_item('main', 'bc_trees:big_red')
		player:get_inventory():add_item('main', 'bc_trees:big_orange')
		player:get_inventory():add_item('main', 'bc_trees:big_yellow')
		player:get_inventory():add_item('main', 'bc_trees:big_pink')
		player:get_inventory():add_item('main', 'bc_trees:big_green')
		player:get_inventory():add_item('main', 'bc_trees:big_blue')
	end
end)
