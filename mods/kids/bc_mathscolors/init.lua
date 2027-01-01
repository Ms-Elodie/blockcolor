-- One coloured block per digit and arithmetic sign.

local signs = {
	"0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
	"diviser", "egale", "inferieure", "moins", "multiplier", "plus", "superieure", "virgule",
}

for _, color in ipairs(source_list) do
	local tex = "^[colorize:#" .. color[3] .. ":70"

	for _, sign in ipairs(signs) do
		core.register_node("bc_mathscolors:" .. sign .. "_" .. color[1], {
			description = color[2] .. " color",
			inventory_image = sign .. ".png" .. tex,
			tiles = {sign .. ".png" .. tex},
			is_ground_content = true,
			groups = {snappy = 2, choppy = 2, wool = 2},
			sounds = bc_core.sound(),
		})
	end
end
