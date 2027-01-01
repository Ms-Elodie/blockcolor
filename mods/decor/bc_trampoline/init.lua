-- A low padded mat in each palette colour; it bounces whoever lands on it
-- and absorbs the fall.
for _, entry in ipairs(source_list) do
	local name, desc, colour = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. colour .. ":70"

	core.register_node("bc_trampoline:" .. name, {
		description = desc .. " Trampoline",
		inventory_image = "trampo.png" .. tint,
		wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
		wield_scale = {x = 1, y = 1, z = 0.5},
		tiles = {
			"trampoline.png" .. tint,
			"trampoline.png" .. tint,
			"trampoline_sides.png" .. tint,
		},
		groups = {cracky = 3, oddly_breakable_by_hand = 1,
			fall_damage_add_percent = -100, bouncy = 99},
		paramtype = "light",
		use_texture_alpha = "clip",
		drawtype = "nodebox",
		node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}},
	})
end
