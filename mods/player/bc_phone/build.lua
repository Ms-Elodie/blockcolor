-- Start Builds Nodes

-- Edge

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.edge then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:edge_white')
		player:get_inventory():add_item('main', 'bc_slopes:edge_black')
		player:get_inventory():add_item('main', 'bc_slopes:edge_red')
		player:get_inventory():add_item('main', 'bc_slopes:edge_orange')
		player:get_inventory():add_item('main', 'bc_slopes:edge_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:edge_pink')
		player:get_inventory():add_item('main', 'bc_slopes:edge_green')
		player:get_inventory():add_item('main', 'bc_slopes:edge_blue')
	end
end)

-- Edge Corner

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.edgecorner then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_white')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_black')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_red')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_orange')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_pink')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_green')
		player:get_inventory():add_item('main', 'bc_slopes:edgecorner_blue')
	end
end)

-- FullPipe

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fullpipe then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_pipes:block_white')
		player:get_inventory():add_item('main', 'bc_pipes:block_black')
		player:get_inventory():add_item('main', 'bc_pipes:block_red')
		player:get_inventory():add_item('main', 'bc_pipes:block_orange')
		player:get_inventory():add_item('main', 'bc_pipes:block_yellow')
		player:get_inventory():add_item('main', 'bc_pipes:block_pink')
		player:get_inventory():add_item('main', 'bc_pipes:block_green')
		player:get_inventory():add_item('main', 'bc_pipes:block_blue')
	end
end)

-- FullPipe Border

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fullpipeborder then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_pipes:border_white')
		player:get_inventory():add_item('main', 'bc_pipes:border_black')
		player:get_inventory():add_item('main', 'bc_pipes:border_red')
		player:get_inventory():add_item('main', 'bc_pipes:border_orange')
		player:get_inventory():add_item('main', 'bc_pipes:border_yellow')
		player:get_inventory():add_item('main', 'bc_pipes:border_pink')
		player:get_inventory():add_item('main', 'bc_pipes:border_green')
		player:get_inventory():add_item('main', 'bc_pipes:border_blue')
	end
end)

-- Arcs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.arc then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_arches:white_arc')
		player:get_inventory():add_item('main', 'bc_arches:black_arc')
		player:get_inventory():add_item('main', 'bc_arches:red_arc')
		player:get_inventory():add_item('main', 'bc_arches:orange_arc')
		player:get_inventory():add_item('main', 'bc_arches:yellow_arc')
		player:get_inventory():add_item('main', 'bc_arches:pink_arc')
		player:get_inventory():add_item('main', 'bc_arches:green_arc')
		player:get_inventory():add_item('main', 'bc_arches:blue_arc')
	end
end)

-- Arcs In

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.inarc then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_arches:white_inarc')
		player:get_inventory():add_item('main', 'bc_arches:black_inarc')
		player:get_inventory():add_item('main', 'bc_arches:red_inarc')
		player:get_inventory():add_item('main', 'bc_arches:orange_inarc')
		player:get_inventory():add_item('main', 'bc_arches:yellow_inarc')
		player:get_inventory():add_item('main', 'bc_arches:pink_inarc')
		player:get_inventory():add_item('main', 'bc_arches:green_inarc')
		player:get_inventory():add_item('main', 'bc_arches:blue_inarc')
	end
end)

-- Arcs Out

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.outarc then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_arches:white_outarc')
		player:get_inventory():add_item('main', 'bc_arches:black_outarc')
		player:get_inventory():add_item('main', 'bc_arches:red_outarc')
		player:get_inventory():add_item('main', 'bc_arches:orange_outarc')
		player:get_inventory():add_item('main', 'bc_arches:yellow_outarc')
		player:get_inventory():add_item('main', 'bc_arches:pink_outarc')
		player:get_inventory():add_item('main', 'bc_arches:green_outarc')
		player:get_inventory():add_item('main', 'bc_arches:blue_outarc')
	end
end)

-- Sphere

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.sphere then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:sphere_white')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_black')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_red')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_orange')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_pink')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_green')
		player:get_inventory():add_item('main', 'bc_slopes:sphere_blue')
	end
end)

-- Cone

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cone then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:cone_white')
		player:get_inventory():add_item('main', 'bc_slopes:cone_black')
		player:get_inventory():add_item('main', 'bc_slopes:cone_red')
		player:get_inventory():add_item('main', 'bc_slopes:cone_orange')
		player:get_inventory():add_item('main', 'bc_slopes:cone_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:cone_pink')
		player:get_inventory():add_item('main', 'bc_slopes:cone_green')
		player:get_inventory():add_item('main', 'bc_slopes:cone_blue')
	end
end)

-- OutCorner

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.outcorner then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:ocorner_white')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_black')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_red')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_orange')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_pink')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_green')
		player:get_inventory():add_item('main', 'bc_slopes:ocorner_blue')
	end
end)

-- Incorner

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.incorner then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:icorner_white')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_black')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_red')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_orange')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_pink')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_green')
		player:get_inventory():add_item('main', 'bc_slopes:icorner_blue')
	end
end)

-- Triangle

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.triangle then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:slope_white')
		player:get_inventory():add_item('main', 'bc_slopes:slope_black')
		player:get_inventory():add_item('main', 'bc_slopes:slope_red')
		player:get_inventory():add_item('main', 'bc_slopes:slope_orange')
		player:get_inventory():add_item('main', 'bc_slopes:slope_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:slope_pink')
		player:get_inventory():add_item('main', 'bc_slopes:slope_green')
		player:get_inventory():add_item('main', 'bc_slopes:slope_blue')
	end
end)

-- Long

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.long then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:slopelong_white')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_black')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_red')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_orange')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_pink')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_green')
		player:get_inventory():add_item('main', 'bc_slopes:slopelong_blue')
	end
end)

-- Cylinder

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cylinder then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_slopes:cylinder_white')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_black')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_red')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_orange')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_yellow')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_pink')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_green')
		player:get_inventory():add_item('main', 'bc_slopes:cylinder_blue')
	end
end)

-- Fence

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fence then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'fence:white')
		player:get_inventory():add_item('main', 'fence:black')
		player:get_inventory():add_item('main', 'fence:red')
		player:get_inventory():add_item('main', 'fence:orange')
		player:get_inventory():add_item('main', 'fence:yellow')
		player:get_inventory():add_item('main', 'fence:pink')
		player:get_inventory():add_item('main', 'fence:green')
		player:get_inventory():add_item('main', 'fence:blue')
	end
end)

-- Trapdoor

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.trapdoor then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_doors:trapdoor_white')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_black')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_red')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_orange')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_yellow')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_pink')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_green')
		player:get_inventory():add_item('main', 'bc_doors:trapdoor_blue')
	end
end)

-- Carpets

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.carpets then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'carpet:white')
		player:get_inventory():add_item('main', 'carpet:black')
		player:get_inventory():add_item('main', 'carpet:red')
		player:get_inventory():add_item('main', 'carpet:orange')
		player:get_inventory():add_item('main', 'carpet:yellow')
		player:get_inventory():add_item('main', 'carpet:pink')
		player:get_inventory():add_item('main', 'carpet:green')
		player:get_inventory():add_item('main', 'carpet:blue')
	end
end)

-- Doors

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.doors then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_doors:door_white')
		player:get_inventory():add_item('main', 'bc_doors:door_black')
		player:get_inventory():add_item('main', 'bc_doors:door_red')
		player:get_inventory():add_item('main', 'bc_doors:door_orange')
		player:get_inventory():add_item('main', 'bc_doors:door_yellow')
		player:get_inventory():add_item('main', 'bc_doors:door_pink')
		player:get_inventory():add_item('main', 'bc_doors:door_green')
		player:get_inventory():add_item('main', 'bc_doors:door_blue')
	end
end)

-- Waters

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.waters then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_water:white_water_source')
		player:get_inventory():add_item('main', 'bc_water:black_water_source')
		player:get_inventory():add_item('main', 'bc_water:red_water_source')
		player:get_inventory():add_item('main', 'bc_water:orange_water_source')
		player:get_inventory():add_item('main', 'bc_water:yellow_water_source')
		player:get_inventory():add_item('main', 'bc_water:pink_water_source')
		player:get_inventory():add_item('main', 'bc_water:green_water_source')
		player:get_inventory():add_item('main', 'bc_water:blue_water_source')
	end
end)

-- Lights

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.lights then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'light:white')
		player:get_inventory():add_item('main', 'light:black')
		player:get_inventory():add_item('main', 'light:red')
		player:get_inventory():add_item('main', 'light:orange')
		player:get_inventory():add_item('main', 'light:yellow')
		player:get_inventory():add_item('main', 'light:pink')
		player:get_inventory():add_item('main', 'light:green')
		player:get_inventory():add_item('main', 'light:blue')
	end
end)

-- Blocks

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.blocks then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_color:white')
		player:get_inventory():add_item('main', 'bc_color:black')
		player:get_inventory():add_item('main', 'bc_color:red')
		player:get_inventory():add_item('main', 'bc_color:orange')
		player:get_inventory():add_item('main', 'bc_color:yellow')
		player:get_inventory():add_item('main', 'bc_color:pink')
		player:get_inventory():add_item('main', 'bc_color:green')
		player:get_inventory():add_item('main', 'bc_color:blue')
	end
end)

-- Windows

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.windows then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'glass:white')
		player:get_inventory():add_item('main', 'glass:black')
		player:get_inventory():add_item('main', 'glass:red')
		player:get_inventory():add_item('main', 'glass:orange')
		player:get_inventory():add_item('main', 'glass:yellow')
		player:get_inventory():add_item('main', 'glass:pink')
		player:get_inventory():add_item('main', 'glass:green')
		player:get_inventory():add_item('main', 'glass:blue')
	end
end)

-- Stairs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.stairs then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_stairs:stair_white')
		player:get_inventory():add_item('main', 'bc_stairs:stair_black')
		player:get_inventory():add_item('main', 'bc_stairs:stair_red')
		player:get_inventory():add_item('main', 'bc_stairs:stair_orange')
		player:get_inventory():add_item('main', 'bc_stairs:stair_yellow')
		player:get_inventory():add_item('main', 'bc_stairs:stair_pink')
		player:get_inventory():add_item('main', 'bc_stairs:stair_green')
		player:get_inventory():add_item('main', 'bc_stairs:stair_blue')
	end
end)

-- Top Slabs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.tslabs then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'stackslabs:top_slabwhite')
		player:get_inventory():add_item('main', 'stackslabs:top_slabblack')
		player:get_inventory():add_item('main', 'stackslabs:top_slabred')
		player:get_inventory():add_item('main', 'stackslabs:top_slaborange')
		player:get_inventory():add_item('main', 'stackslabs:top_slabyellow')
		player:get_inventory():add_item('main', 'stackslabs:top_slabpink')
		player:get_inventory():add_item('main', 'stackslabs:top_slabgreen')
		player:get_inventory():add_item('main', 'stackslabs:top_slabblue')
	end
end)

-- Bottom Slabs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.slabs then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_stairs:slab_white')
		player:get_inventory():add_item('main', 'bc_stairs:slab_black')
		player:get_inventory():add_item('main', 'bc_stairs:slab_red')
		player:get_inventory():add_item('main', 'bc_stairs:slab_orange')
		player:get_inventory():add_item('main', 'bc_stairs:slab_yellow')
		player:get_inventory():add_item('main', 'bc_stairs:slab_pink')
		player:get_inventory():add_item('main', 'bc_stairs:slab_green')
		player:get_inventory():add_item('main', 'bc_stairs:slab_blue')
	end
end)

-- End Build Nodes
