-- Blockcolor flowers: one tinted plant per palette color (bc_flowers:<color>).

for _, entry in ipairs(source_list) do
	local name, desc, colour = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. colour .. ":70"

	core.register_node("bc_flowers:" .. name, {
		description = desc .. " flower",
		drawtype = "plantlike",
		tiles = {"flower_white.png" .. tint},
		inventory_image = "flowers2.png" .. tint,
		wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
		wield_scale = {x = 1, y = 1, z = 0.5},
		paramtype = "light",
		sunlight_propagates = true,
		walkable = false,
		buildable_to = true,
		waving = 1,
		groups = {snappy = 2, choppy = 2, wool = 2},
		sounds = bc_core.sound_leaves(),
	})
	-- Worlds built before the mod was renamed from "flowers".
	core.register_alias("flowers:" .. name, "bc_flowers:" .. name)
end
