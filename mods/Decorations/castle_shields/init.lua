castle_shields = {}

local patterns = {"slash", "chevron", "cross"}

function castle_shields.register_shield(name, desc, hex, pattern)
	local tint = "^[colorize:#" .. hex .. ":70"
	local side = "color_white.png" .. tint
	local front = side .. "^(color_black.png^[mask:castle_shield_mask_" .. pattern .. ".png)"

	core.register_node(core.get_current_modname() .. ":" .. name, {
		description = desc,
		drawtype = "nodebox",
		paramtype = "light",
		paramtype2 = "facedir",
		tiles = {side, side, side, side, "color_black.png", front},
		wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
		wield_scale = {x = 1, y = 1, z = 0.5},
		inventory_image = "inv" .. pattern .. ".png" .. tint,
		groups = {cracky = 3},
		sounds = bc_core.sound_metal(),
		node_box = {
			type = "fixed",
			fixed = {
				{-0.5, -0.125, 0.375, 0.5, 0.5, 0.5},
				{-0.4375, -0.3125, 0.375, 0.425, 0.5, 0.5},
				{-0.3125, -0.4375, 0.375, 0.3125, 0.5, 0.5},
				{-0.1875, -0.5, 0.375, 0.1875, 0.5, 0.5},
			},
		},
		selection_box = {
			type = "fixed",
			fixed = {{-0.5, -0.5, 0.375, 0.5, 0.5, 0.5}},
		},
	})
end

for _, def in ipairs(source_list) do
	for _, pattern in ipairs(patterns) do
		castle_shields.register_shield("shield_" .. pattern .. def[1],
			"Mounted Shield", def[3], pattern)
	end
end
