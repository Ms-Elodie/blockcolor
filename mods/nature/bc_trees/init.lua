
local tree_names = {}

for i in ipairs(source_list) do
	local name = source_list[i][1]
	local desc = source_list[i][2]
	local colour = source_list[i][3]

	for _, kind in ipairs({"big_cactus_", "big_", "normal_", "small_"}) do
		tree_names[#tree_names + 1] = "bc_trees:" .. kind .. name
	end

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

local function is_solid(pos)
	local name = minetest.get_node(pos).name
	if name:find("^bc_trees:") then return true end
	local def = minetest.registered_nodes[name]
	return def ~= nil and def.walkable ~= false
		and (def.drawtype == nil or def.drawtype == "normal")
end

-- A tree buried by terraforming pokes its huge, unlit (black) mesh through
-- the ground and roads above it.
local function remove_if_buried(pos)
	local x, y, z = pos.x, pos.y, pos.z
	minetest.load_area({x = x - 1, y = y, z = z - 1},
		{x = x + 1, y = y + 1, z = z + 1})
	for _, offset in ipairs({{0, 1, 0}, {1, 0, 0}, {-1, 0, 0},
			{0, 0, 1}, {0, 0, -1}}) do
		if not is_solid({x = x + offset[1], y = y + offset[2],
				z = z + offset[3]}) then
			return
		end
	end
	minetest.set_node(pos, {name = "bc_color:black"})
end

-- The LBM cleans saved areas as they load; the ABM catches trees buried
-- while their area is already active.
minetest.register_lbm({
	label = "Remove buried trees",
	name = "bc_trees:remove_buried",
	nodenames = tree_names,
	run_at_every_load = true,
	action = remove_if_buried,
})

minetest.register_abm({
	label = "Remove buried trees",
	nodenames = tree_names,
	interval = 5,
	chance = 1,
	action = remove_if_buried,
})
