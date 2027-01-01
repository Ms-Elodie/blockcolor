-- Spaceship

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.spaceship then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipwhite')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipblack')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipred')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshiporange')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipyellow')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshippink')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipgreen')
		player:get_inventory():add_item('main', 'bc_spaceship:spaceshipblue')
	end
end)

-- Rails (Carts)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.rails then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_carts:railwhite')
		player:get_inventory():add_item('main', 'bc_carts:railblack')
		player:get_inventory():add_item('main', 'bc_carts:railred')
		player:get_inventory():add_item('main', 'bc_carts:railorange ')
		player:get_inventory():add_item('main', 'bc_carts:railyellow')
		player:get_inventory():add_item('main', 'bc_carts:railpink')
		player:get_inventory():add_item('main', 'bc_carts:railgreen')
		player:get_inventory():add_item('main', 'bc_carts:railblue')
	end
end)

-- Carts

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.carts then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_carts:cartwhite')
		player:get_inventory():add_item('main', 'bc_carts:cartblack')
		player:get_inventory():add_item('main', 'bc_carts:cartred')
		player:get_inventory():add_item('main', 'bc_carts:cartorange ')
		player:get_inventory():add_item('main', 'bc_carts:cartyellow')
		player:get_inventory():add_item('main', 'bc_carts:cartpink')
		player:get_inventory():add_item('main', 'bc_carts:cartgreen')
		player:get_inventory():add_item('main', 'bc_carts:cartblue')
	end
end)

-- HotairBalloon

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.hotairballoon then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_balloon:hotairwhite')
		player:get_inventory():add_item('main', 'bc_balloon:hotairblack')
		player:get_inventory():add_item('main', 'bc_balloon:hotairred')
		player:get_inventory():add_item('main', 'bc_balloon:hotairorange ')
		player:get_inventory():add_item('main', 'bc_balloon:hotairyellow')
		player:get_inventory():add_item('main', 'bc_balloon:hotairpink')
		player:get_inventory():add_item('main', 'bc_balloon:hotairgreen')
		player:get_inventory():add_item('main', 'bc_balloon:hotairblue')
	end
end)

-- Hovercraft

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.hovercraft then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hovercraft:hover_white')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_black')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_red')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_orange')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_yellow')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_pink')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_green')
		player:get_inventory():add_item('main', 'bc_hovercraft:hover_blue')
	end
end)

-- Airboat

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.airboat then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_airboat:airboatwhite')
		player:get_inventory():add_item('main', 'bc_airboat:airboatblack')
		player:get_inventory():add_item('main', 'bc_airboat:airboatred')
		player:get_inventory():add_item('main', 'bc_airboat:airboatorange')
		player:get_inventory():add_item('main', 'bc_airboat:airboatyellow')
		player:get_inventory():add_item('main', 'bc_airboat:airboatpink')
		player:get_inventory():add_item('main', 'bc_airboat:airboatgreen')
		player:get_inventory():add_item('main', 'bc_airboat:airboatblue')
	end
end)

-- Cars

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cars then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_cars:driftcarwhite')
		player:get_inventory():add_item('main', 'bc_cars:driftcarblack')
		player:get_inventory():add_item('main', 'bc_cars:driftcarred')
		player:get_inventory():add_item('main', 'bc_cars:driftcarorange')
		player:get_inventory():add_item('main', 'bc_cars:driftcaryellow')
		player:get_inventory():add_item('main', 'bc_cars:driftcarpink')
		player:get_inventory():add_item('main', 'bc_cars:driftcargreen')
		player:get_inventory():add_item('main', 'bc_cars:driftcarblue')
	end
end)

-- Scooters

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.scooter then
		local inventory = player:get_inventory()
		inventory:set_list("main", {})
		for _, colour in ipairs({"white", "black", "red", "orange", "yellow",
				"pink", "green", "blue"}) do
			inventory:add_item("main", "bc_cars:scooter" .. colour)
		end
	end
end)

-- Service vehicles

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.services then
		local inventory = player:get_inventory()
		inventory:set_list("main", {})
		for _, name in ipairs({"police", "ambulance", "firetruck", "taxi", "post"}) do
			inventory:add_item("main", "bc_cars:" .. name)
		end
	end
end)

-- SurfBoard

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.surfboard then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_surfboard:boardwhite')
		player:get_inventory():add_item('main', 'bc_surfboard:boardblack')
		player:get_inventory():add_item('main', 'bc_surfboard:boardred')
		player:get_inventory():add_item('main', 'bc_surfboard:boardorange')
		player:get_inventory():add_item('main', 'bc_surfboard:boardyellow')
		player:get_inventory():add_item('main', 'bc_surfboard:boardpink')
		player:get_inventory():add_item('main', 'bc_surfboard:boardgreen')
		player:get_inventory():add_item('main', 'bc_surfboard:boardblue')
	end
end)
