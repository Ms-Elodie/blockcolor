-- One coloured block per letter of the alphabet.

local letters = "abcdefghijklmnopqrstuvwxyz"

for _, color in ipairs(source_list) do
	local tex = "^[colorize:#" .. color[3] .. ":70"

	for letter in letters:gmatch(".") do
		core.register_node("bc_letterscolors:" .. letter .. "_" .. color[1], {
			description = color[2] .. " color",
			inventory_image = letter .. ".png" .. tex,
			tiles = {letter .. ".png" .. tex},
			is_ground_content = true,
			groups = {snappy = 2, choppy = 2, wool = 2},
			sounds = bc_core.sound(),
		})
	end
end
