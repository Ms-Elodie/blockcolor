-- Chairs, tables and sofas in the palette colours. Chairs and sofas can be
-- sat on.

local chair_boxes = {
	{-0.375, -0.5,   -0.4375, -0.1875, 0,      -0.25},
	{-0.375, -0.5,   0.25,    -0.1875, 0,      0.4375},
	{0.1875, -0.5,   0.25,    0.375,   0,      0.4375},
	{0.1875, -0.5,   -0.4375, 0.375,   0,      -0.25},
	{-0.375, 0,      -0.4375, 0.375,   0.1875, 0.4375},
	{-0.375, 0.1875, 0.3125,  0.375,   0.875,  0.4375},
}

local table_boxes = {
	{-0.125, -0.5,   -0.125, 0.125, 0.3125, 0.125},
	{-0.5,   0.3125, -0.5,   0.5,   0.5,    0.5},
}

local sofa_boxes = {
	-- feet
	{-0.4,   -0.5, -0.4,   -0.3,   -0.4, -0.3},
	{-0.4,   -0.5, 0.4,    -0.3,   -0.4, 0.3},
	{0.4,    -0.5, 0.4,    0.3,    -0.4, 0.3},
	{0.4,    -0.5, -0.4,   0.3,    -0.4, -0.3},
	-- seat, arms and back
	{-0.450, -0.4, -0.450, 0.450,  0.1,  0.450},
	{-0.5,   0.1,  -0.5,   -0.3,   0.3,  0.0},
	{0.5,    0.1,  -0.5,   0.3,    0.3,  0.0},
	{0.450,  0.1,  -0.0,   -0.450, 0.5,  0.450},
}

local function sit(_, _, clicker, itemstack, pointed_thing)
	return bc_core.player_interact_seat(clicker, itemstack, pointed_thing)
end

-- {node prefix, description, mesh, groups, collision boxes, selection box, seat}
local kinds = {
	{"chair_", "Chair", "bc_chair.obj",
		{choppy = 2, oddly_breakable_by_hand = 2, furniture = 1, seat = 1, flammable = 1},
		chair_boxes, {-0.375, -0.5, -0.4375, 0.375, 0.875, 0.4375}, true},
	{"table_", "Table", "bc_table.obj",
		{snappy = 2, oddly_breakable_by_hand = 2, furniture = 1, flammable = 1},
		table_boxes, {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5}, false},
	{"chair2_", "Sofa", "bc_sofa.obj",
		{choppy = 2, oddly_breakable_by_hand = 2, furniture = 1, seat = 1, flammable = 1},
		sofa_boxes, {-0.5, -0.5, -0.45, 0.5, 0.5, 0.5}, true},
}

for _, kind in ipairs(kinds) do
	for _, entry in ipairs(source_list) do
		local material, colour = entry[1], entry[3]
		core.register_node("bc_ma_pops_furniture:" .. kind[1] .. material, {
			description = entry[2] .. " " .. kind[2],
			drawtype = "mesh",
			mesh = kind[3],
			wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"
				.. colour .. ":70)",
			wield_scale = {x = 1, y = 1, z = 0.5},
			tiles = bc_core.furniture_tiles(material),
			groups = kind[4],
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			sounds = bc_core.sound_wood(),
			on_rightclick = kind[7] and sit or nil,
			collision_box = {type = "fixed", fixed = kind[5]},
			selection_box = {type = "fixed", fixed = kind[6]},
		})
	end
end
