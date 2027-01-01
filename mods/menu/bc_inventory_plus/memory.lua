-- Memory: find the eight pairs of coloured drawings and letters.
local S = minetest.get_translator("bc_inventory_plus")

local memory = {pairs = 8}

local symbols = {"cat", "fish", "butterfly", "paw", "heart", "star", "sun", "moon",
	"flower", "house", "tree", "rocket", "crown", "note", "a", "b", "c", "e", "m", "z"}

-- The eight colours of the game.
local colors = {"#292421", "#0000FF", "#00FF00", "#F5F5F5", "#FF6103", "#FF0000",
	"#FFFF00", "#FF69B4"}

local function shuffle(list)
	for index = #list, 2, -1 do
		local other = math.random(index)
		list[index], list[other] = list[other], list[index]
	end
	return list
end

function memory.new()
	local pool, hues = {}, {}
	for index, symbol in ipairs(symbols) do pool[index] = symbol end
	for index, color in ipairs(colors) do hues[index] = color end
	shuffle(pool)
	shuffle(hues)
	local cards = {}
	for pair = 1, memory.pairs do
		local card = {symbol = pool[pair], color = hues[pair]}
		cards[#cards + 1] = card
		cards[#cards + 1] = card
	end
	return {cards = shuffle(cards), open = {}, found = {}, moves = 0, pairs = 0}
end

-- Two different cards stay visible until the next one is turned over.
function memory.flip(game, index)
	if game.over or not game.cards[index] or game.found[index] then return end
	if #game.open == 2 then game.open = {} end
	local first = game.open[1]
	if first == index then return end
	game.open[#game.open + 1] = index
	if not first then return end
	game.moves = game.moves + 1
	if game.cards[first] == game.cards[index] then
		game.found[first], game.found[index] = true, true
		game.open = {}
		game.pairs = game.pairs + 1
		game.over = game.pairs == memory.pairs
	end
end

function memory.draw(formspec, player, game, best, wide)
	local grid = wide
		and {x = 5.1, y = 1.35, step = 1.82, size = 1.72}
		or {x = 0.46, y = 2.2, step = 1.39, size = 1.32}
	local function text(value)
		return minetest.formspec_escape(value)
	end
	local function button(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";" .. text(label) .. "]"
	end
	for index, card in ipairs(game.cards) do
		local x = grid.x + ((index - 1) % 4) * grid.step
		local y = grid.y + math.floor((index - 1) / 4) * grid.step
		local area = ("%.2f,%.2f;%.2f,%.2f"):format(x, y, grid.size, grid.size)
		local field = "memory_" .. index
		local shown = game.found[index]
			or index == game.open[1] or index == game.open[2]
		if shown then
			formspec = formspec
				.. "box[" .. area .. ";" .. (game.found[index] and "#2E7D32FF" or "#78909CFF") .. "]"
				.. "style[" .. field .. ";border=false]"
				.. "image_button[" .. area .. ";" .. text("bc_spray_" .. card.symbol
					.. ".png^[multiply:" .. card.color) .. ";" .. field .. ";]"
		else
			formspec = formspec
				.. "style[" .. field .. ";border=false;textcolor=#FFFFFF]"
				.. "image_button[" .. area .. ";" .. text("bc_white.png^[multiply:#3949AB")
				.. ";" .. field .. ";?]"
		end
	end

	local moves = S("Moves: @1", game.moves)
	local record = best > 0 and S("Best: @1", best) or ""
	local function label(x, y, value)
		formspec = formspec .. "label[" .. x .. "," .. y .. ";" .. text(value) .. "]"
	end
	if wide then
		label(0.6, 1.7, moves)
		label(0.6, 2.25, record)
		if game.over then label(0.6, 3, S("Well done!")) end
		return formspec
			.. button("13.1,7.15;3.8,0.85", "game_new", S("New game"), "#2E7D32")
			.. button("13.1,8.2;1.8,0.85", "main", S("Menu"), "#455A64")
			.. button("15.1,8.2;1.8,0.85", "game_list", S("Games"), "#455A64")
	end
	label(0.6, 1.5, moves)
	label(4.2, 1.5, record)
	if game.over then label(2.4, 8.2, S("Well done!")) end
	return formspec
		.. button("0.55,10.2;1.7,0.6", "main", S("Menu"), "#455A64")
		.. button("2.35,10.2;1.7,0.6", "game_list", S("Games"), "#455A64")
		.. button("4.15,10.2;1.7,0.6", "game_new", S("New game"), "#2E7D32")
end

return memory
