-- Adult & Baby

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.animal_items then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'mobs_animal:adultdog')
		player:get_inventory():add_item('main', 'mobs_animal:babydog')

		player:get_inventory():add_item('main', 'mobs_animal:adultcat')
		player:get_inventory():add_item('main', 'mobs_animal:babycat')

		player:get_inventory():add_item('main', 'mobs_animal:lasso')
		player:get_inventory():add_item('main', 'mobs_animal:nametag')
	end
end)
