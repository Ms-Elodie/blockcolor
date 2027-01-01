-- Start Non Cubic

-- bc_noncubic:slope_

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.ncslope then  --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_noncubic:slope_white')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_black')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_red')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_orange')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_yellow')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_pink')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_green')
		player:get_inventory():add_item('main', 'bc_noncubic:slope_blue')
	end
end)

-- bc_noncubic:slope_lying_
-- bc_noncubic:slope_upsdown_
-- bc_noncubic:slope_edge_
-- bc_noncubic:slope_inner_edge_
-- bc_noncubic:slope_upsdown_edge_
-- bc_noncubic:slope_upsdown_inner_edge_
-- bc_noncubic:pyramid_
-- bc_noncubic:spike_
-- bc_noncubic:onecurvededge_
-- bc_noncubic:twocurvededge_
-- bc_noncubic:cylinder_
-- bc_noncubic:cylinder_horizontal_
-- bc_noncubic:cylinder_sphere_
-- bc_noncubic:element_straight_
-- bc_noncubic:element_edge_
-- bc_noncubic:element_t_
-- bc_noncubic:element_cross_
-- bc_noncubic:element_end_
-- bc_noncubic:element_straight_double_
-- bc_noncubic:element_edge_double_
-- bc_noncubic:element_t_double_
-- bc_noncubic:element_cross_double_
-- bc_noncubic:element_end_double_
-- bc_noncubic:stick_

-- End Non Cubic
