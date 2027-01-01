-- A colour piano: one octave and the next C. The players around hear it too.
local S = minetest.get_translator("bc_inventory_plus")

local piano = {}

-- {name, semitones above C, key colour, text colour}
local white_keys = {
	{S("C"), 0, "#E53935", "#FFFFFF"},
	{S("D"), 2, "#FF6103", "#000000"},
	{S("E"), 4, "#FDD835", "#000000"},
	{S("F"), 5, "#43A047", "#000000"},
	{S("G"), 7, "#1E88E5", "#000000"},
	{S("A"), 9, "#FF69B4", "#000000"},
	{S("B"), 11, "#F5F5F5", "#000000"},
	{S("C"), 12, "#E53935", "#FFFFFF"},
}

-- {white key on their left, semitones above C}
local black_keys = {{1, 1}, {2, 3}, {4, 6}, {5, 8}, {6, 10}}

function piano.draw(formspec, player, wide)
	local keys = wide
		and {x = 1.1, y = 2.4, width = 1.9, height = 3.8, black = 1.1, short = 2.3,
			back = "6.05,8.2;5.5,0.85"}
		or {x = 0.44, y = 3.4, width = 0.69, height = 3.4, black = 0.46, short = 2.1,
			back = "0.45,9.95;5.5,0.75"}
	local function key(x, y, width, height, semitone, label, color, text)
		local field = "piano_" .. semitone
		formspec = formspec
			.. "style[" .. field .. ";border=false;textcolor=" .. text .. "]"
			.. ("image_button[%.2f,%.2f;%.2f,%.2f;%s;%s;%s]"):format(x, y, width, height,
				minetest.formspec_escape("bc_white.png^[multiply:" .. color),
				field, minetest.formspec_escape(label))
	end
	-- A white key is made of two buttons, so that its name is under the black keys.
	for index, note in ipairs(white_keys) do
		local x = keys.x + (index - 1) * keys.width
		key(x, keys.y, keys.width - 0.05, keys.short, note[2], "", note[3], note[4])
		key(x, keys.y + keys.short, keys.width - 0.05, keys.height - keys.short,
			note[2], note[1], note[3], note[4])
	end
	-- Drawn last, so that they are on top of the white keys.
	for _, note in ipairs(black_keys) do
		key(keys.x + note[1] * keys.width - 0.025 - keys.black / 2, keys.y, keys.black,
			keys.short, note[2], "", "#292421", "#FFFFFF")
	end
	return formspec
		.. "box[" .. keys.back .. ";#455A64]"
		.. "button[" .. keys.back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"
end

function piano.handle(player, fields)
	for semitone = 0, 12 do
		if fields["piano_" .. semitone] then
			minetest.sound_play("bc_piano", {object = player, max_hear_distance = 16,
				pitch = 2 ^ (semitone / 12)}, true)
			return true
		end
	end
	return false
end

return piano
