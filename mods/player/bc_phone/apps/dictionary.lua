-- The words of the game and what they mean, sorted in the player's language.
local S = minetest.get_translator("bc_phone")

local dictionary = {}
local states = {}

-- {word, definition, icon}
local entries = {
	{S("Airboat"), S("A flat boat pushed by a big fan. Place it on water, then right-click to get in."), "airboat_airboat_inv.png"},
	{S("Arch"), S("A rounded block for making vaults, bridges and round doorways."), "arc.png"},
	{S("Armchair"), S("A comfortable seat for one person in the living room."), "sofas.png"},
	{S("Balloon"), S("A hot air balloon. Get in and rise above the village."), "hotair_inv.png"},
	{S("Beacon"), S("A lamp that sends a tall beam of colored light into the sky, to find a place from far away."), "beaconon.png"},
	{S("Bed"), S("Where villagers sleep at night."), "beds.png"},
	{S("Bench"), S("A long seat for several people."), "bench.png"},
	{S("Bird"), S("A small animal with wings that flies over the village during the day."), nil},
	{S("Block"), S("The cube used to build everything. It exists in eight colors."), "blocks.png"},
	{S("Brush"), S("A tool that repaints a block in another color without breaking it."), "bc_brush.png"},
	{S("Cabinet"), S("A tall piece of furniture for storing things."), "armoire.png"},
	{S("Calculator"), S("A phone tool to add, subtract, multiply and divide."), "bc_phone_app_mathmenu.png"},
	{S("Carpet"), S("A very thin colored layer to decorate the floor."), "carpets.png"},
	{S("Cart"), S("A small wagon that rolls on rails."), "cart.png"},
	{S("Cat"), S("A village pet. It follows you when you hold a white block."), "mobs.png"},
	{S("City"), S("The buildings, streets and villagers around your plot."), "village.png"},
	{S("Color"), S("The game has eight: white, black, red, orange, yellow, pink, green and blue."), "bc_phone_app_palette.png"},
	{S("Computer"), S("A machine that villagers like to work and play on."), "computer.png"},
	{S("Cone"), S("A pointed block with a round base, ideal for tower roofs."), "cone.png"},
	{S("Cylinder"), S("A round block, ideal for columns and tree trunks."), "cylinder.png"},
	{S("Desk"), S("A work table."), "desk.png"},
	{S("Dog"), S("A village pet. It follows you when you hold a red block."), "mobs.png"},
	{S("Door"), S("It closes a house. Right-click to open or close it."), "doors.png"},
	{S("Elodie"), S("The mayor of the village. She sends you building quests and talks with you."), "bc_phone_app_messages.png"},
	{S("Fence"), S("A low barrier around a garden or a field."), "fence.png"},
	{S("Flag"), S("A piece of colored cloth used as a symbol or a decoration."), "flag.png"},
	{S("Flower"), S("A plant that brings color to gardens."), "flowers.png"},
	{S("Fridge"), S("It keeps food cold in the kitchen."), "frigo.png"},
	{S("Eyes"), S("Part of your character. They let you see the world."), "bc_phone_app_palette.png"},
	{S("Factory"), S("A family of industrial blocks: traps, stairs and ladders."), "fbstair.png"},
	{S("Garden"), S("A piece of land with flowers and trees, often behind a fence."), "flowers.png"},
	{S("GPS"), S("A phone app that takes you to your plot, to the city or to your saved places."), "bc_phone_app_gps.png"},
	{S("Glass"), S("A see-through block used to make windows."), "windows.png"},
	{S("Hovercraft"), S("A vehicle that glides on a cushion of air, over land and water."), "hovercraft_inv.png"},
	{S("Nekomimi"), S("A character with cat ears, like Mayor Elodie."), "bc_phone_app_infos.png"},
	{S("Island"), S("A piece of land surrounded by water."), "surfboard.png"},
	{S("Jump"), S("Press the jump key to leave the ground and climb on a block."), "trampo.png"},
	{S("Kitten"), S("A baby cat."), "mobs.png"},
	{S("Ladder"), S("It lets you climb up or down."), "fbladder.png"},
	{S("Light"), S("A block that shines and lights up the night."), "lights.png"},
	{S("Mayor"), S("The person in charge of the village. Here, it is Elodie."), "village.png"},
	{S("Night"), S("The dark part of the day. Villagers go home to sleep."), "beds.png"},
	{S("Orange"), S("One of the eight colors of the game."), "bc_phone_app_palette.png"},
	{S("Portcullis"), S("The heavy grille that closes the entrance of a castle."), "cgherse.png"},
	{S("Puppy"), S("A baby dog."), "mobs.png"},
	{S("Quest"), S("A building challenge sent by Elodie. Complete it to win a trophy."), "bc_phone_app_messages.png"},
	{S("Rail"), S("The track on which carts roll."), "carts_rail_straight_pwr.png"},
	{S("Shield"), S("A castle decoration to hang on walls."), "invcross.png"},
	{S("Sign"), S("A panel on which you can write a message."), "signs.png"},
	{S("Slab"), S("A half-height block."), "slabs.png"},
	{S("Spaceship"), S("A vehicle that flies high in the sky."), "spaceship_spaceship_inv.png"},
	{S("Sphere"), S("A ball-shaped block."), "sphere.png"},
	{S("Stairs"), S("Blocks shaped like steps, to go up without jumping."), "stairs.png"},
	{S("Surfboard"), S("A board to glide on water."), "surfboard.png"},
	{S("Table"), S("A flat piece of furniture where you eat or work."), "table.png"},
	{S("Torch"), S("A small flame that gives light."), "torch.png"},
	{S("Trampoline"), S("Jump on it to bounce high. You do not get hurt when landing."), "trampo.png"},
	{S("Trapdoor"), S("A small door in the floor or the ceiling."), "trapdoor.png"},
	{S("Tree"), S("A plant with a trunk and leaves, small, normal or big."), "normaltrees.png"},
	{S("Trophy"), S("The reward shown when you finish a quest."), nil},
	{S("Undo"), S("A button that takes back the last block you changed."), "bc_brush.png"},
	{S("Villager"), S("A person who lives in the city, with a first name, a home and daily habits."), "village.png"},
	{S("Water"), S("A liquid in several colors, for ponds, rivers and fountains."), "waters.png"},
	{S("Yellow"), S("One of the eight colors of the game."), "bc_phone_app_palette.png"},
}

local plain_letters = {
	["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["È"] = "E", ["É"] = "E", ["Ê"] = "E",
	["Î"] = "I", ["Ô"] = "O", ["à"] = "a", ["â"] = "a", ["ç"] = "c", ["è"] = "e",
	["é"] = "e", ["ê"] = "e", ["ë"] = "e", ["î"] = "i", ["ï"] = "i", ["ô"] = "o",
	["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u",
}

local function sort_key(text)
	return (text:gsub("[\194-\244][\128-\191]+", plain_letters):upper())
end

-- The entries starting with each letter, in the order of the player's language.
local function index_for(player)
	local info = minetest.get_player_information
		and minetest.get_player_information(player:get_player_name())
	local language = info and info.lang_code or ""
	local sorted = {}
	for number, entry in ipairs(entries) do
		local word = minetest.get_translated_string
			and minetest.get_translated_string(language, entry[1]) or entry[1]
		sorted[number] = {number = number, key = sort_key(word)}
	end
	table.sort(sorted, function(a, b) return a.key < b.key end)
	local by_letter = {}
	for _, item in ipairs(sorted) do
		local letter = item.key:sub(1, 1)
		by_letter[letter] = by_letter[letter] or {}
		table.insert(by_letter[letter], item.number)
	end
	return by_letter
end

local function state_of(player)
	local name = player:get_player_name()
	states[name] = states[name] or {page = 1}
	return states[name]
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function footer(formspec, wide, field, label)
	return formspec
		.. card(wide and "3,8.2;5.5,0.85" or "0.45,9.95;2.65,0.75", field, label, "#31455F")
		.. card(wide and "9.1,8.2;5.5,0.85" or "3.3,9.95;2.65,0.75",
			"main", S("Back to menu"), "#455A64")
end

local function draw_definition(formspec, player, entry, wide)
	local grid = wide
		and {x = 3, width = 11.6, y = 1.6, height = 6.3}
		or {x = 0.45, width = 5.5, y = 1.75, height = 7.9}
	local size = math.floor(16 * bc_core.text_scale(player))
	formspec = formspec .. ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
		grid.x, grid.y, grid.width, grid.height)
	if entry[3] then
		formspec = formspec .. ("image[%.2f,%.2f;1.6,1.6;%s]"):format(
			grid.x + (grid.width - 1.6) / 2, grid.y + 0.3, entry[3])
	end
	formspec = formspec .. ("hypertext[%.2f,%.2f;%.2f,%.2f;definition;%s]"):format(
		grid.x + 0.3, grid.y + 2.1, grid.width - 0.6, grid.height - 2.3,
		minetest.formspec_escape(("<global color=#F5F7FA halign=center size=%d>"
			.. "<style size=%d color=#FFD54F><b>"):format(size, size + 8)
			.. entry[1] .. "</b></style>\n\n" .. entry[2]))
	return footer(formspec, wide, "dict_words", S("Words"))
end

local function draw_words(formspec, state, numbers, wide)
	local per_page = wide and 10 or 8
	local pages = math.max(1, math.ceil(#numbers / per_page))
	state.page = math.max(1, math.min(pages, state.page))
	state.shown = {}
	for index = 1, per_page do
		local number = numbers[(state.page - 1) * per_page + index]
		if not number then break end
		state.shown[index] = number
		local area = wide
			and ("%.2f,%.2f;6.9,0.95"):format(1.75 + (index - 1) % 2 * 7.2,
				1.6 + math.floor((index - 1) / 2) * 1.15)
			or ("0.45,%.2f;5.5,0.82"):format(1.75 + (index - 1) * 0.95)
		formspec = formspec .. card(area, "dict_word_" .. index, entries[number][1], "#31455F")
	end
	if #numbers == 0 then
		formspec = formspec .. ("hypertext[%s;empty;%s]"):format(
			wide and "3,3.5;11.6,2" or "0.45,3.5;5.5,2",
			minetest.formspec_escape("<global color=#F5F7FA halign=center>"
				.. S("No word of the game starts with this letter yet.")))
	end
	if pages > 1 then
		formspec = formspec
			.. card(wide and "5.3,7.4;1.5,0.7" or "0.45,9.4;1.5,0.45",
				"dict_previous", "<", "#455A64")
			.. ("label[%s;%d / %d]"):format(wide and "8.4,7.75" or "2.8,9.62", state.page, pages)
			.. card(wide and "10.8,7.4;1.5,0.7" or "4.45,9.4;1.5,0.45",
				"dict_next", ">", "#455A64")
	end
	return footer(formspec, wide, "dictionary", S("Alphabet"))
end

function dictionary.draw(formspec, player, wide)
	local state = state_of(player)
	if state.word then
		return draw_definition(formspec, player, entries[state.word], wide)
	end
	local by_letter = index_for(player)
	if state.letter then
		return draw_words(formspec, state, by_letter[state.letter] or {}, wide)
	end
	local columns, left, top, step_x, step_y, size = 4, 0.45, 1.75, 1.4, 1.12, "1.3,1"
	if wide then
		columns, left, top, step_x, step_y, size = 9, 2.1, 1.8, 1.5, 1.6, "1.35,1.35"
	end
	for index = 0, 25 do
		local letter = string.char(65 + index)
		local area = ("%.2f,%.2f;%s"):format(left + index % columns * step_x,
			top + math.floor(index / columns) * step_y, size)
		formspec = formspec .. card(area, "dict_letter_" .. letter, letter,
			by_letter[letter] and "#1565C0" or "#455A64")
	end
	return formspec
		.. card(wide and "3,8.2;5.5,0.85" or "0.45,9.95;2.65,0.75",
			"lettermenu", S("Letters"), "#31455F")
		.. card(wide and "9.1,8.2;5.5,0.85" or "3.3,9.95;2.65,0.75",
			"main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function dictionary.handle(player, fields)
	local state = state_of(player)
	if fields.dictionary then
		state.letter, state.word = nil, nil
		return true
	end
	if fields.dict_words then
		state.word = nil
		return true
	end
	if fields.dict_previous or fields.dict_next then
		state.page = state.page + (fields.dict_next and 1 or -1)
		return true
	end
	for index, number in ipairs(state.shown or {}) do
		if fields["dict_word_" .. index] then
			state.word = number
			return true
		end
	end
	for index = 0, 25 do
		local letter = string.char(65 + index)
		if fields["dict_letter_" .. letter] then
			state.letter, state.page = letter, 1
			return true
		end
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	states[player:get_player_name()] = nil
end)

-- Shared with the encyclopedia of the web browser.
dictionary.entries = entries

-- The numbers of the entries whose word or definition contains the text, in the
-- player's language, ignoring case and accents. Matching words come first.
function dictionary.search(player, text)
	local info = minetest.get_player_information
		and minetest.get_player_information(player:get_player_name())
	local language = info and info.lang_code or ""
	local function plain(message)
		return sort_key(minetest.get_translated_string
			and minetest.get_translated_string(language, message) or message)
	end
	local wanted, words, others = sort_key(text), {}, {}
	for number, entry in ipairs(entries) do
		if plain(entry[1]):find(wanted, 1, true) then
			words[#words + 1] = number
		elseif plain(entry[2]):find(wanted, 1, true) then
			others[#others + 1] = number
		end
	end
	for _, number in ipairs(others) do words[#words + 1] = number end
	return words
end

return dictionary
