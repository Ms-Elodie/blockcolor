-- Light in Block

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.beaconoff then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_beacon:offwhite')
		player:get_inventory():add_item('main', 'bc_beacon:offblack')
		player:get_inventory():add_item('main', 'bc_beacon:offred')
		player:get_inventory():add_item('main', 'bc_beacon:offorange')
		player:get_inventory():add_item('main', 'bc_beacon:offyellow')
		player:get_inventory():add_item('main', 'bc_beacon:offpink')
		player:get_inventory():add_item('main', 'bc_beacon:offgreen')
		player:get_inventory():add_item('main', 'bc_beacon:offblue')
	end
end)

-- Beacon in Block

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.beacon then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_beacon:white')
		player:get_inventory():add_item('main', 'bc_beacon:black')
		player:get_inventory():add_item('main', 'bc_beacon:red')
		player:get_inventory():add_item('main', 'bc_beacon:orange')
		player:get_inventory():add_item('main', 'bc_beacon:yellow')
		player:get_inventory():add_item('main', 'bc_beacon:pink')
		player:get_inventory():add_item('main', 'bc_beacon:green')
		player:get_inventory():add_item('main', 'bc_beacon:blue')
	end
end)

-- Trampolines

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.trampoline then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_trampoline:white')
		player:get_inventory():add_item('main', 'bc_trampoline:black')
		player:get_inventory():add_item('main', 'bc_trampoline:red')
		player:get_inventory():add_item('main', 'bc_trampoline:orange')
		player:get_inventory():add_item('main', 'bc_trampoline:yellow')
		player:get_inventory():add_item('main', 'bc_trampoline:pink')
		player:get_inventory():add_item('main', 'bc_trampoline:green')
		player:get_inventory():add_item('main', 'bc_trampoline:blue')
	end
end)

-- Flags

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.flags then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_flags:white')
		player:get_inventory():add_item('main', 'bc_flags:black')
		player:get_inventory():add_item('main', 'bc_flags:red')
		player:get_inventory():add_item('main', 'bc_flags:orange')
		player:get_inventory():add_item('main', 'bc_flags:yellow')
		player:get_inventory():add_item('main', 'bc_flags:pink')
		player:get_inventory():add_item('main', 'bc_flags:green')
		player:get_inventory():add_item('main', 'bc_flags:blue')
	end
end)

-- Shield Slash

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.shieldslash then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashwhite')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashblack')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashred')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashorange')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashyellow')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashpink')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashgreen')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_slashblue')
	end
end)

-- Shield Chevron

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.shieldchevron then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronwhite')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronblack')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronred')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronorange')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronyellow')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronpink')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevrongreen')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_chevronblue')
	end
end)

-- Shield Cross

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.shieldcross then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crosswhite')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossblack')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossred')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossorange')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossyellow')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crosspink')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossgreen')
		player:get_inventory():add_item('main', 'bc_castle_shields:shield_crossblue')
	end
end)


-- Torch

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.torch then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_abritorch:torch_white')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_black')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_red')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_orange')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_yellow')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_pink')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_green')
		player:get_inventory():add_item('main', 'bc_abritorch:torch_blue')
	end
end)

-- CGherse (Castle Gates Herse)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cgherse then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_gates:hersewhite')
		player:get_inventory():add_item('main', 'bc_castle_gates:herseblack')
		player:get_inventory():add_item('main', 'bc_castle_gates:hersered')
		player:get_inventory():add_item('main', 'bc_castle_gates:herseorange')
		player:get_inventory():add_item('main', 'bc_castle_gates:herseyellow')
		player:get_inventory():add_item('main', 'bc_castle_gates:hersepink')
		player:get_inventory():add_item('main', 'bc_castle_gates:hersegreen')
		player:get_inventory():add_item('main', 'bc_castle_gates:herseblue')
	end
end)

-- CGborder (Castle Gates Border)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cgborder then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_gates:borderwhite')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderblack')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderred')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderorange')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderyellow')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderpink')
		player:get_inventory():add_item('main', 'bc_castle_gates:bordergreen')
		player:get_inventory():add_item('main', 'bc_castle_gates:borderblue')
	end
end)

-- CGdoor (Castle Gates Door)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.cgdoor then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_castle_gates:doorwhite')
		player:get_inventory():add_item('main', 'bc_castle_gates:doorblack')
		player:get_inventory():add_item('main', 'bc_castle_gates:doorred')
		player:get_inventory():add_item('main', 'bc_castle_gates:doororange')
		player:get_inventory():add_item('main', 'bc_castle_gates:dooryellow')
		player:get_inventory():add_item('main', 'bc_castle_gates:doorpink')
		player:get_inventory():add_item('main', 'bc_castle_gates:doorgreen')
		player:get_inventory():add_item('main', 'bc_castle_gates:doorblue')
	end
end)

-- FBladder (Factory Bridges Ladder)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fbladder then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderwhite')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderblack')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderred')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderorange')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderyellow')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderpink')
		player:get_inventory():add_item('main', 'bc_factory_bridges:laddergreen')
		player:get_inventory():add_item('main', 'bc_factory_bridges:ladderblue')
	end
end)

-- FBstair (Factory Bridges Stair)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fbstair then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_factory_bridges:stairwhite')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairblack')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairred')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairorange')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairyellow')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairpink')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairgreen')
		player:get_inventory():add_item('main', 'bc_factory_bridges:stairblue')
	end
end)

-- FBtrap (Factory Bridges Trap)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.fbtrap then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1white')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1black')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1red')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1orange')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1yellow')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1pink')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1green')
		player:get_inventory():add_item('main', 'bc_factory_bridges:trap1blue')
	end
end)

-- Frigos

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.frigo then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hdb:frigowhite')
		player:get_inventory():add_item('main', 'bc_hdb:frigoblack')
		player:get_inventory():add_item('main', 'bc_hdb:frigored')
		player:get_inventory():add_item('main', 'bc_hdb:frigoorange')
		player:get_inventory():add_item('main', 'bc_hdb:frigoyellow')
		player:get_inventory():add_item('main', 'bc_hdb:frigopink')
		player:get_inventory():add_item('main', 'bc_hdb:frigogreen')
		player:get_inventory():add_item('main', 'bc_hdb:frigoblue')
	end
end)

-- Cabinets

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.armoire then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hdb:armoirewhite')
		player:get_inventory():add_item('main', 'bc_hdb:armoireblack')
		player:get_inventory():add_item('main', 'bc_hdb:armoirered')
		player:get_inventory():add_item('main', 'bc_hdb:armoireorange')
		player:get_inventory():add_item('main', 'bc_hdb:armoireyellow')
		player:get_inventory():add_item('main', 'bc_hdb:armoirepink')
		player:get_inventory():add_item('main', 'bc_hdb:armoiregreen')
		player:get_inventory():add_item('main', 'bc_hdb:armoireblue')
	end
end)

-- Benchs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.bench then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hdb:benchwhite')
		player:get_inventory():add_item('main', 'bc_hdb:benchblack')
		player:get_inventory():add_item('main', 'bc_hdb:benchred')
		player:get_inventory():add_item('main', 'bc_hdb:benchorange')
		player:get_inventory():add_item('main', 'bc_hdb:benchyellow')
		player:get_inventory():add_item('main', 'bc_hdb:benchpink')
		player:get_inventory():add_item('main', 'bc_hdb:benchgreen')
		player:get_inventory():add_item('main', 'bc_hdb:benchblue')
	end
end)


-- Computers

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.computers then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hdb:computerwhite')
		player:get_inventory():add_item('main', 'bc_hdb:computerblack')
		player:get_inventory():add_item('main', 'bc_hdb:computerred')
		player:get_inventory():add_item('main', 'bc_hdb:computerorange')
		player:get_inventory():add_item('main', 'bc_hdb:computeryellow')
		player:get_inventory():add_item('main', 'bc_hdb:computerpink')
		player:get_inventory():add_item('main', 'bc_hdb:computergreen')
		player:get_inventory():add_item('main', 'bc_hdb:computerblue')
	end
end)


-- Desks

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.desks then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_hdb:deskwhite')
		player:get_inventory():add_item('main', 'bc_hdb:deskblack')
		player:get_inventory():add_item('main', 'bc_hdb:deskred')
		player:get_inventory():add_item('main', 'bc_hdb:deskorange')
		player:get_inventory():add_item('main', 'bc_hdb:deskyellow')
		player:get_inventory():add_item('main', 'bc_hdb:deskpink')
		player:get_inventory():add_item('main', 'bc_hdb:deskgreen')
		player:get_inventory():add_item('main', 'bc_hdb:deskblue')
	end
end)

-- Beds

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.beds then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_white')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_black')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_red')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_orange')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_yellow')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_pink')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_green')
		player:get_inventory():add_item('main', 'bc_beds:bed_bottom_blue')
	end
end)

-- Signs

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.signs then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'signs:sign_wall_white')
		player:get_inventory():add_item('main', 'signs:sign_wall_black')
		player:get_inventory():add_item('main', 'signs:sign_wall_red')
		player:get_inventory():add_item('main', 'signs:sign_wall_orange')
		player:get_inventory():add_item('main', 'signs:sign_wall_yellow')
		player:get_inventory():add_item('main', 'signs:sign_wall_pink')
		player:get_inventory():add_item('main', 'signs:sign_wall_green')
		player:get_inventory():add_item('main', 'signs:sign_wall_blue')
	end
end)

-- Table

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.table then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_white')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_black')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_red')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_orange')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_yellow')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_pink')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_green')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:table_blue')
	end
end)

-- Chair2

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.sofas then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_white')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_black')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_red')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_orange')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_yellow')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_pink')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_green')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair2_blue')
	end
end)

-- Chair

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.chair then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_white')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_black')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_red')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_orange')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_yellow')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_pink')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_green')
		player:get_inventory():add_item('main', 'bc_ma_pops_furniture:chair_blue')
	end
end)

-- Flowers

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if fields.flowers then --main page
		player:get_inventory():set_list("main", {})

		player:get_inventory():add_item('main', 'bc_flowers:white')
		player:get_inventory():add_item('main', 'bc_flowers:black')
		player:get_inventory():add_item('main', 'bc_flowers:red')
		player:get_inventory():add_item('main', 'bc_flowers:orange')
		player:get_inventory():add_item('main', 'bc_flowers:yellow')
		player:get_inventory():add_item('main', 'bc_flowers:pink')
		player:get_inventory():add_item('main', 'bc_flowers:green')
		player:get_inventory():add_item('main', 'bc_flowers:blue')
	end
end)
