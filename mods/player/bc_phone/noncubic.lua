-- Start Non Cubic

-- bc_shapes:slope_

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.ncslope then  --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_shapes:slope_white')
		player:get_inventory():add_item('main', 'bc_shapes:slope_black')
		player:get_inventory():add_item('main', 'bc_shapes:slope_red')
		player:get_inventory():add_item('main', 'bc_shapes:slope_orange')
		player:get_inventory():add_item('main', 'bc_shapes:slope_yellow')
		player:get_inventory():add_item('main', 'bc_shapes:slope_pink')
		player:get_inventory():add_item('main', 'bc_shapes:slope_green')
		player:get_inventory():add_item('main', 'bc_shapes:slope_blue')
	end
end)

-- bc_shapes:slope_lying_
-- bc_shapes:slope_upsdown_
-- bc_shapes:slope_edge_
-- bc_shapes:slope_inner_edge_
-- bc_shapes:slope_upsdown_edge_
-- bc_shapes:slope_upsdown_inner_edge_
-- bc_shapes:pyramid_
-- bc_shapes:spike_
-- bc_shapes:onecurvededge_
-- bc_shapes:twocurvededge_
-- bc_shapes:cylinder_
-- bc_shapes:cylinder_horizontal_
-- bc_shapes:cylinder_sphere_
-- bc_shapes:element_straight_
-- bc_shapes:element_edge_
-- bc_shapes:element_t_
-- bc_shapes:element_cross_
-- bc_shapes:element_end_
-- bc_shapes:element_straight_double_
-- bc_shapes:element_edge_double_
-- bc_shapes:element_t_double_
-- bc_shapes:element_cross_double_
-- bc_shapes:element_end_double_
-- bc_shapes:stick_

-- End Non Cubic
