-- Coloured pipe pieces: a flanged pipe end ("border") and a plain pipe ("block").

fullpipe = {}

local SHAPES = {
	border = {
		{-0.25, -0.5, -0.25, 0.25, 0.5, 0.25},
		{-0.5, 0.25, -0.5, 0.5, 0.5, 0.5},
		{-0.375, 0, -0.375, 0.375, 0.5, 0.375},
	},
	block = {
		{-0.25, -0.5, -0.25, 0.25, 0.5, 0.25},
	},
}
local LABELS = {border = "FullPipe Border", block = "FullPipe Block"}
local ICONS = {border = "fullpipeborder.png", block = "fullpipe.png"}

for _, color in ipairs(source_list) do
	local id, description, hex = color[1], color[2], color[3]
	local tint = "^[colorize:#" .. hex .. ":70"
	for kind, shape in pairs(SHAPES) do
		core.register_node("bc_fullpipe:" .. kind .. "_" .. id, {
			description = description .. " " .. LABELS[kind],
			drawtype = "nodebox",
			paramtype = "light",
			paramtype2 = "facedir",
			is_ground_content = true,
			tiles = {"color_white.png" .. tint},
			inventory_image = ICONS[kind] .. tint,
			wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
			wield_scale = {x = 1, y = 1, z = 0.5},
			groups = {cracky = 3},
			sounds = bc_core.sound_stone(),
			node_box = {type = "fixed", fixed = shape},
		})
	end
end
