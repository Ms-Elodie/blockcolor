
for i in ipairs(source_list) do
	local name = source_list[i][1]
	local desc = source_list[i][2]
	local colour = source_list[i][3]

	minetest.register_node("bc_trees:big_cactus_" .. name, {
		description = desc .. " color",
		paramtype = "light",
		drawtype = "mesh",
		mesh = "cactus.obj",
		visual_scale = 4,
		wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"..colour..":70)",
		wield_scale = {x=1,y=1,z=0.5},
		inventory_image = "color_white.png^[colorize:#"..colour..":70",

		tiles = {
			"color_white.png^[colorize:#"..colour..":70",
		},

		selection_box = {
			type = "fixed",
			fixed = { -3.75, 4.5, -3.75, 3.75, 15.5, 3.75},
		},

		collision_box = {
			type = "fixed",
			fixed = { -3.75, 4.5, -3.75, 3.75, 15.5, 3.75},
		},

		is_ground_content = true,
		groups = {snappy = 2, choppy = 2, wool = 2},
		sounds = bc_core.sound(),
	})

	minetest.register_node("bc_trees:big_" .. name, {
		description = desc .. " color",

		paramtype = "light",
		drawtype = "mesh",
		mesh = "tree.obj",
		visual_scale = 4,
		wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"..colour..":70)",
		wield_scale = {x=1,y=1,z=0.5},
		inventory_image = "bigtrees.png^[colorize:#"..colour..":70",

		tiles = {
			"color_white.png^[colorize:#"..colour..":70",
			"color_white.png",
			"color_white.png",
			"color_white.png",
			"color_white.png^[colorize:#"..colour..":70",
		},

		selection_box = {
			type = "fixed",
			fixed = { -0.5, -2, -5.25, 4.75, 13, 0},
		},

		collision_box = {
			type = "fixed",
			fixed = { -0.5, -2, -5.25, 4.75, 13, 0},
		},

		is_ground_content = true,
		groups = {snappy = 2, choppy = 2, wool = 2},
		sounds = bc_core.sound(),
	})

	minetest.register_node("bc_trees:normal_" .. name, {
		description = desc .. " color",

		paramtype = "light",
		drawtype = "mesh",
		mesh = "tree.obj",
		visual_scale = 2,
		wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"..colour..":70)",
		wield_scale = {x=1,y=1,z=0.5},
		inventory_image = "normaltrees.png^[colorize:#"..colour..":70",

		tiles = {
			"color_white.png^[colorize:#"..colour..":70",
			"color_white.png",
			"color_white.png",
			"color_white.png",
			"color_white.png^[colorize:#"..colour..":70",
		},

		selection_box = {
			type = "fixed",
			fixed = { -0.2, -1, -2.6, 2.4, 6.5, 0},
		},

		collision_box = {
			type = "fixed",
			fixed = { -0.2, -1, -2.6, 2.4, 6.5, 0},
		},

		is_ground_content = true,
		groups = {snappy = 2, choppy = 2, wool = 2},
		sounds = bc_core.sound(),
	})

	minetest.register_node("bc_trees:small_" .. name, {
		description = desc .. " color",

		paramtype = "light",
		drawtype = "mesh",
		mesh = "tree.obj",
		visual_scale = 1,
		wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"..colour..":70)",
		wield_scale = {x=1,y=1,z=0.5},
		inventory_image = "smalltrees.png^[colorize:#"..colour..":70",

		tiles = {
			"color_white.png^[colorize:#"..colour..":70",
			"color_white.png",
			"color_white.png",
			"color_white.png",
			"color_white.png^[colorize:#"..colour..":70",
		},

		selection_box = {
			type = "fixed",
			fixed = { -0.1, -0.5, -1.3, 1.2, 3.25, 0},
		},

		collision_box = {
			type = "fixed",
			fixed = { -0.1, -0.5, -1.3, 1.2, 3.25, 0},
		},

		is_ground_content = true,
		groups = {snappy = 2, choppy = 2, wool = 2},
		sounds = bc_core.sound(),
	})
end
