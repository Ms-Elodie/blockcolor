-- Snake, Tetris and Glouton, played inside the phone with on-screen buttons
-- (a formspec cannot read the keyboard).
local minetest = minetest
local S = minetest.get_translator("bc_phone")

local games = {}

----------------------------------------------------------------------------
-- Snake
----------------------------------------------------------------------------
local snake = {width = 11, height = 13}

local directions = {
	up = {0, -1}, down = {0, 1}, left = {-1, 0}, right = {1, 0},
}

local function occupied(game)
	local used = {}
	for _, part in ipairs(game.body) do
		used[part[2] * snake.width + part[1]] = true
	end
	if game.food then used[game.food[2] * snake.width + game.food[1]] = true end
	if game.bonus then used[game.bonus[2] * snake.width + game.bonus[1]] = true end
	return used
end

local function free_cell(game)
	local free, used = {}, occupied(game)
	for index = 0, snake.width * snake.height - 1 do
		if not used[index] then free[#free + 1] = index end
	end
	if #free == 0 then return nil end
	local index = free[math.random(#free)]
	return {index % snake.width, math.floor(index / snake.width)}
end

function snake.place_food(game)
	game.food = nil
	game.food = free_cell(game)
	if not game.food then game.over = true end
end

function snake.new()
	local game = {body = {{5, 6}, {4, 6}, {3, 6}}, direction = "right",
		turns = {}, eaten = 0, score = 0}
	snake.place_food(game)
	return game
end

-- Two turns can be queued, so a quick corner is not lost between two steps.
function snake.input(game, action)
	local wanted = directions[action]
	local last = game.turns[#game.turns] or game.direction
	local current = directions[last]
	-- Going the same way or straight back into the body is not a turn.
	if wanted and #game.turns < 2 and action ~= last
			and (wanted[1] + current[1] ~= 0 or wanted[2] + current[2] ~= 0) then
		game.turns[#game.turns + 1] = action
	end
end

function snake.step(game)
	if game.over then return end
	game.direction = table.remove(game.turns, 1) or game.direction
	local move = directions[game.direction]
	local x, y = game.body[1][1] + move[1], game.body[1][2] + move[2]
	local eats = game.food and x == game.food[1] and y == game.food[2]
	if x < 0 or y < 0 or x >= snake.width or y >= snake.height then
		game.over = true
		return
	end
	-- The tail moves away during this step unless the snake grows.
	for index = 1, #game.body - (eats and 0 or 1) do
		if game.body[index][1] == x and game.body[index][2] == y then
			game.over = true
			return
		end
	end
	table.insert(game.body, 1, {x, y})
	if game.bonus and x == game.bonus[1] and y == game.bonus[2] then
		game.score = game.score + 50
		game.bonus = nil
	end
	if game.bonus then
		game.bonus_time = game.bonus_time - 1
		if game.bonus_time == 0 then game.bonus = nil end
	end
	if eats then
		game.score = game.score + 10
		game.eaten = game.eaten + 1
		snake.place_food(game)
		-- A golden fruit shows up for a short while every five fruits.
		if game.eaten % 5 == 0 and game.food then
			game.bonus, game.bonus_time = nil, 30
			game.bonus = free_cell(game)
		end
	else
		table.remove(game.body)
	end
end

function snake.level(game)
	return math.floor(game.eaten / 5) + 1
end

function snake.interval(game)
	return math.max(0.2, 0.4 - game.eaten * 0.01)
end

----------------------------------------------------------------------------
-- Tetris
----------------------------------------------------------------------------
local tetris = {width = 10, height = 18}

local pieces = {
	{size = 4, color = "#1E88E5", cells = {{0, 1}, {1, 1}, {2, 1}, {3, 1}}},
	{size = 2, color = "#FDD835", cells = {{0, 0}, {1, 0}, {0, 1}, {1, 1}}},
	{size = 3, color = "#E91E63", cells = {{1, 0}, {0, 1}, {1, 1}, {2, 1}}},
	{size = 3, color = "#43A047", cells = {{1, 0}, {2, 0}, {0, 1}, {1, 1}}},
	{size = 3, color = "#E53935", cells = {{0, 0}, {1, 0}, {1, 1}, {2, 1}}},
	{size = 3, color = "#FFFFFF", cells = {{0, 0}, {0, 1}, {1, 1}, {2, 1}}},
	{size = 3, color = "#FB8C00", cells = {{2, 0}, {0, 1}, {1, 1}, {2, 1}}},
}

function tetris.fits(game, cells, x, y)
	for _, cell in ipairs(cells) do
		local column, row = x + cell[1], y + cell[2]
		if column < 0 or column >= tetris.width or row >= tetris.height
				or (row >= 0 and game.board[row * tetris.width + column]) then
			return false
		end
	end
	return true
end

-- Pieces come out of a shuffled bag holding one of each, so none is missing
-- for too long.
local function draw_piece(game)
	if #game.bag == 0 then
		for kind = 1, #pieces do
			table.insert(game.bag, math.random(#game.bag + 1), kind)
		end
	end
	return table.remove(game.bag)
end

function tetris.spawn(game, kind)
	if not kind then
		kind, game.next = game.next, draw_piece(game)
	end
	local piece = pieces[kind]
	game.piece = {cells = piece.cells, size = piece.size, color = piece.color,
		x = math.floor((tetris.width - piece.size) / 2), y = 0}
	if not tetris.fits(game, piece.cells, game.piece.x, game.piece.y) then
		game.over = true
	end
end

function tetris.new()
	local game = {board = {}, bag = {}, score = 0, lines = 0}
	game.next = draw_piece(game)
	tetris.spawn(game)
	return game
end

function tetris.level(game)
	return math.floor(game.lines / 5) + 1
end

-- Row where the falling piece would land, shown as a shadow.
function tetris.landing(game)
	local piece = game.piece
	local y = piece.y
	while tetris.fits(game, piece.cells, piece.x, y + 1) do y = y + 1 end
	return y
end

local function move_piece(game, dx, dy)
	local piece = game.piece
	if tetris.fits(game, piece.cells, piece.x + dx, piece.y + dy) then
		piece.x, piece.y = piece.x + dx, piece.y + dy
		return true
	end
	return false
end

local function rotate_piece(game)
	local piece = game.piece
	local cells = {}
	for index, cell in ipairs(piece.cells) do
		cells[index] = {piece.size - 1 - cell[2], cell[1]}
	end
	-- Shift sideways when the rotated piece would overlap a wall or a block.
	for _, shift in ipairs({0, -1, 1, -2, 2}) do
		if tetris.fits(game, cells, piece.x + shift, piece.y) then
			piece.cells, piece.x = cells, piece.x + shift
			return
		end
	end
end

local function lock_piece(game)
	local piece = game.piece
	for _, cell in ipairs(piece.cells) do
		local row = piece.y + cell[2]
		if row >= 0 then
			game.board[row * tetris.width + piece.x + cell[1]] = piece.color
		end
	end
	local kept, cleared = {}, 0
	local target = tetris.height - 1
	for row = tetris.height - 1, 0, -1 do
		local full = true
		for column = 0, tetris.width - 1 do
			full = full and game.board[row * tetris.width + column] ~= nil
		end
		if full then
			cleared = cleared + 1
		else
			for column = 0, tetris.width - 1 do
				kept[target * tetris.width + column] = game.board[row * tetris.width + column]
			end
			target = target - 1
		end
	end
	game.board = kept
	game.lines = game.lines + cleared
	game.score = game.score + ({0, 100, 300, 500, 800})[cleared + 1]
	tetris.spawn(game)
end

function tetris.step(game)
	if not game.over and not move_piece(game, 0, 1) then
		lock_piece(game)
	end
end

function tetris.input(game, action)
	if game.over then return end
	if action == "left" then
		move_piece(game, -1, 0)
	elseif action == "right" then
		move_piece(game, 1, 0)
	elseif action == "up" then
		rotate_piece(game)
	elseif action == "down" then
		tetris.step(game)
	elseif action == "drop" then
		while move_piece(game, 0, 1) do end
		lock_piece(game)
	end
end

function tetris.interval(game)
	return math.max(0.25, 0.8 - (tetris.level(game) - 1) * 0.07)
end

----------------------------------------------------------------------------
-- Glouton: eat every dot of the maze while avoiding the ghosts
----------------------------------------------------------------------------
local glouton = {
	maze = {
		"###########",
		"#o...#...o#",
		"#.##.#.##.#",
		"#.........#",
		"#.##.#.##.#",
		"#....#....#",
		"###.GGG.###",
		"#....#....#",
		"#.##.#.##.#",
		"#o.#.P.#.o#",
		"##.#.#.#.##",
		"#....#....#",
		"###########",
	},
}
glouton.width, glouton.height = #glouton.maze[1], #glouton.maze

local order = {"up", "left", "down", "right"}

function glouton.wall(x, y)
	local row = glouton.maze[y + 1]
	return not row or x < 0 or x >= glouton.width or row:sub(x + 1, x + 1) == "#"
end

local function reset_positions(game)
	game.scared, game.ticks, game.chain = 0, 0, 0
	game.direction, game.wanted = "left", "left"
	game.ghosts = {}
	local colors = {"#E53935", "#F06292", "#FB8C00"}
	for y = 0, glouton.height - 1 do
		for x = 0, glouton.width - 1 do
			local mark = glouton.maze[y + 1]:sub(x + 1, x + 1)
			if mark == "P" then
				game.player = {x = x, y = y}
			elseif mark == "G" then
				local number = #game.ghosts + 1
				-- Ghosts leave one after the other.
				game.ghosts[number] = {x = x, y = y, home_x = x, home_y = y,
					color = colors[number], wait = (number - 1) * 6 + 3}
			end
		end
	end
end

local function fill_dots(game)
	game.dots, game.left, game.eaten, game.cherry = {}, 0, 0, nil
	for y = 0, glouton.height - 1 do
		for x = 0, glouton.width - 1 do
			local mark = glouton.maze[y + 1]:sub(x + 1, x + 1)
			if mark == "." or mark == "o" then
				game.dots[y * glouton.width + x] = mark
				game.left = game.left + 1
			end
		end
	end
end

function glouton.new()
	local game = {score = 0, lives = 3, level = 1}
	fill_dots(game)
	reset_positions(game)
	return game
end

function glouton.input(game, action)
	if directions[action] then game.wanted = action end
end

-- Returns true when a ghost caught the player.
local function touch(game)
	for _, ghost in ipairs(game.ghosts) do
		if ghost.x == game.player.x and ghost.y == game.player.y then
			if game.scared == 0 then
				game.lives = game.lives - 1
				if game.lives == 0 then
					game.over = true
				else
					reset_positions(game)
				end
				return true
			end
			-- Each ghost eaten with the same power pellet is worth double.
			game.score = game.score + 200 * 2 ^ game.chain
			game.chain = game.chain + 1
			ghost.x, ghost.y, ghost.wait = ghost.home_x, ghost.home_y, 8
			ghost.direction = nil
		end
	end
	return false
end

local function move_ghost(game, ghost)
	local choices, back = {}, nil
	for _, name in ipairs(order) do
		local move = directions[name]
		local x, y = ghost.x + move[1], ghost.y + move[2]
		if not glouton.wall(x, y) then
			local choice = {name = name, x = x, y = y,
				distance = math.abs(x - game.player.x) + math.abs(y - game.player.y)}
			local current = directions[ghost.direction]
			if current and move[1] == -current[1] and move[2] == -current[2] then
				back = choice
			else
				choices[#choices + 1] = choice
			end
		end
	end
	if #choices == 0 then choices[1] = back end
	local chosen = choices[math.random(#choices)]
	-- Most of the time ghosts chase the player, or flee when scared.
	if math.random() < 0.6 then
		for _, choice in ipairs(choices) do
			if (game.scared > 0 and choice.distance > chosen.distance)
					or (game.scared == 0 and choice.distance < chosen.distance) then
				chosen = choice
			end
		end
	end
	ghost.x, ghost.y, ghost.direction = chosen.x, chosen.y, chosen.name
end

function glouton.step(game)
	if game.over then return end
	game.ticks = game.ticks + 1

	local player = game.player
	local wanted = directions[game.wanted]
	if not glouton.wall(player.x + wanted[1], player.y + wanted[2]) then
		game.direction = game.wanted
	end
	local move = directions[game.direction]
	if not glouton.wall(player.x + move[1], player.y + move[2]) then
		player.x, player.y = player.x + move[1], player.y + move[2]
	end

	local index = player.y * glouton.width + player.x
	local dot = game.dots[index]
	if dot then
		game.dots[index] = nil
		game.left = game.left - 1
		game.score = game.score + (dot == "o" and 50 or 10)
		if dot == "o" then game.scared, game.chain = 25, 0 end
		-- A cherry appears at the start square after thirty dots.
		game.eaten = game.eaten + 1
		if game.eaten == 30 then
			for y, row in ipairs(glouton.maze) do
				local x = row:find("P", 1, true)
				if x then game.cherry = {x = x - 1, y = y - 1, time = 40} end
			end
		end
	end
	local cherry = game.cherry
	if cherry then
		if cherry.x == player.x and cherry.y == player.y then
			game.score = game.score + 100 * game.level
			game.cherry = nil
		else
			cherry.time = cherry.time - 1
			if cherry.time == 0 then game.cherry = nil end
		end
	end
	if touch(game) then return end
	if game.left == 0 then
		game.level = game.level + 1
		fill_dots(game)
		reset_positions(game)
		return
	end

	-- Ghosts are a bit slower than the player, and much slower when scared.
	local slow = game.scared > 0 and 2 or 4
	if game.ticks % slow ~= 0 then
		for _, ghost in ipairs(game.ghosts) do
			if ghost.wait > 0 then
				ghost.wait = ghost.wait - 1
			else
				move_ghost(game, ghost)
			end
		end
	end
	if game.scared > 0 then game.scared = game.scared - 1 end
	touch(game)
end

function glouton.interval(game)
	return math.max(0.22, 0.4 - (game.level - 1) * 0.03)
end

games.logic = {snake = snake, tetris = tetris, glouton = glouton}

-- Memory has no clock and no arrows, so it draws itself.
local memory = dofile(minetest.get_modpath("bc_phone") .. "/apps/memory.lua")
games.memory = memory

----------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------
local list = {
	{id = "snake", title = "Snake", color = "#43A047"},
	{id = "tetris", title = "Tetris", color = "#8E24AA"},
	{id = "glouton", title = "Glouton", color = "#F9A825"},
	{id = "memory", title = "Memory", color = "#1E88E5"},
}

-- sessions[player_name] = {current = id or nil, [id] = game}
local sessions = {}

local function session(player)
	local name = player:get_player_name()
	sessions[name] = sessions[name] or {}
	return sessions[name]
end

local function best(player, id)
	-- get_attribute may return no value at all, which tonumber rejects
	local value = player:get_attribute("blockcolor:best_" .. id)
	return tonumber(value) or 0
end

local function save_best(player, id, score)
	if score > best(player, id) then
		player:set_attribute("blockcolor:best_" .. id, tostring(score))
	end
end

local function button(x, y, width, height, field, label, color)
	return ("box[%.2f,%.2f;%.2f,%.2f;%s]button[%.2f,%.2f;%.2f,%.2f;%s;%s]"):format(
		x, y, width, height, color or "#455A64",
		x, y, width, height, field, minetest.formspec_escape(label))
end

-- A running game rebuilds the screen many times a second, and a button loses the
-- click when that happens between press and release. An invisible table laid
-- over it reports as soon as it is pressed. Its name changes after every tap so
-- that the next press is reported again.
local function tap_button(taps, x, y, width, height, field, label, color)
	return button(x, y, width, height, field, label, color)
		.. "tableoptions[background=#00000000;highlight=#00000000;border=false]"
		.. "tablecolumns[text]"
		.. ("table[%.2f,%.2f;%.2f,%.2f;tap_%d_%s; ]"):format(
			x, y, width, height, taps, field)
end

local function square(x, y, size, color)
	return ("box[%.2f,%.2f;%.2f,%.2f;%sFF]"):format(x, y, size, size, color)
end

local boards = {}

function boards.snake(game, area)
	local size, left, top = area.size, area.left, area.top
	local form = {("box[%.2f,%.2f;%.2f,%.2f;#000000FF]"):format(
		left, top, snake.width * size, snake.height * size)}
	local function cell(part, color)
		form[#form + 1] = square(left + part[1] * size + 0.02,
			top + part[2] * size + 0.02, size - 0.04, color)
	end
	for index, part in ipairs(game.body) do
		cell(part, index == 1 and "#FDD835" or "#43A047")
	end
	if game.food then cell(game.food, "#E53935") end
	if game.bonus then cell(game.bonus, "#FFB300") end
	return table.concat(form)
end

function boards.tetris(game, area)
	local size, left, top = area.size, area.left, area.top
	local form = {("box[%.2f,%.2f;%.2f,%.2f;#000000FF]"):format(
		left, top, tetris.width * size, tetris.height * size)}
	local function cell(column, row, color)
		form[#form + 1] = square(left + column * size + 0.02,
			top + row * size + 0.02, size - 0.04, color)
	end
	for index, color in pairs(game.board) do
		cell(index % tetris.width, math.floor(index / tetris.width), color)
	end
	if not game.over then
		local landing = tetris.landing(game)
		for _, part in ipairs(game.piece.cells) do
			form[#form + 1] = ("box[%.2f,%.2f;%.2f,%.2f;#FFFFFF40]"):format(
				left + (game.piece.x + part[1]) * size + 0.02,
				top + (landing + part[2]) * size + 0.02, size - 0.04, size - 0.04)
		end
		for _, part in ipairs(game.piece.cells) do
			cell(game.piece.x + part[1], game.piece.y + part[2], game.piece.color)
		end
	end

	form[#form + 1] = ("label[%s,%s;%s]"):format(area.next_x, area.next_y,
		minetest.formspec_escape(S("Next")))
	local next_piece = pieces[game.next]
	for _, part in ipairs(next_piece.cells) do
		form[#form + 1] = square(area.next_x + part[1] * 0.28,
			area.next_y + 0.55 + part[2] * 0.28, 0.25, next_piece.color)
	end
	return table.concat(form)
end

function boards.glouton(game, area)
	local size, left, top = area.size, area.left, area.top
	local form = {("box[%.2f,%.2f;%.2f,%.2f;#000000FF]"):format(
		left, top, glouton.width * size, glouton.height * size)}
	local function cell(x, y, scale, color)
		local margin = size * (1 - scale) / 2
		form[#form + 1] = square(left + x * size + margin,
			top + y * size + margin, size * scale, color)
	end
	for index = 0, glouton.width * glouton.height - 1 do
		local x, y = index % glouton.width, math.floor(index / glouton.width)
		if glouton.wall(x, y) then
			cell(x, y, 0.96, "#283593")
		elseif game.dots[index] == "o" then
			cell(x, y, 0.5, "#FFFFFF")
		elseif game.dots[index] then
			cell(x, y, 0.2, "#FFE0B2")
		end
	end
	if game.cherry then cell(game.cherry.x, game.cherry.y, 0.55, "#D50000") end
	cell(game.player.x, game.player.y, 0.82, "#FDD835")
	-- Scared ghosts flash shortly before turning dangerous again.
	local flash = game.scared <= 7 and game.scared % 2 == 0
	for _, ghost in ipairs(game.ghosts) do
		local color = game.scared == 0 and ghost.color
			or (flash and "#FFFFFF" or "#1E88E5")
		cell(ghost.x, ghost.y, 0.74, color)
		-- Two eyes tell the ghosts apart from the player.
		for _, eye in ipairs({0.27, 0.57}) do
			form[#form + 1] = square(left + (ghost.x + eye) * size,
				top + (ghost.y + 0.3) * size, size * 0.16, "#000000")
		end
	end
	return table.concat(form)
end

local function draw_list(formspec, player, wide)
	for index, entry in ipairs(list) do
		local x, y, width, height = 0.55, 1.8 + (index - 1) * 1.8, 5.3, 1
		if wide then
			x, y, width, height = 0.9 + (index - 1) * 4.1, 2.2, 3.7, 3.8
		end
		-- Memory counts moves: the fewer the better, and 0 means never won.
		local score = best(player, entry.id)
		local record = entry.id == "memory"
			and (score > 0 and S("Best: @1 moves", score) or "")
			or S("Best score: @1", score)
		local function icon(area)
			return "image_button[" .. area .. ";bc_phone_game_" .. entry.id
				.. ".png;game_open_" .. entry.id .. ";]"
		end
		if wide then
			formspec = formspec
				.. icon(("%.2f,%.2f;2.8,2.8"):format(x + 0.45, y))
				.. button(x, y + 2.95, width, 0.85, "game_open_" .. entry.id,
					entry.title, entry.color)
		else
			formspec = formspec
				.. icon(("%.2f,%.2f;1,1"):format(x, y))
				.. button(x + 1.15, y, width - 1.15, height, "game_open_" .. entry.id,
					entry.title, entry.color)
		end
		formspec = formspec
			.. "label[" .. (x + 0.1) .. "," .. (y + height + 0.3) .. ";"
			.. minetest.formspec_escape(record) .. "]"
	end
	if wide then
		return formspec .. button(6.05, 8.2, 5.5, 0.85, "main", S("Back to menu"))
	end
	return formspec .. button(0.55, 10.1, 5.3, 0.7, "main", S("Back to menu"))
end

-- Where the board goes: under the score on the phone, or centred in landscape
-- with the buttons on both sides like a handheld console.
local function board_area(id, wide)
	local logic = games.logic[id]
	if wide then
		local size = 7.8 / logic.height
		return {size = size, left = 8.8 - logic.width * size / 2, top = 1.3,
			next_x = 13.1, next_y = 1.6}
	end
	local size = id == "tetris" and 0.38 or 0.45
	return {size = size, left = id == "tetris" and 0.65 or 0.72, top = 1.55,
		next_x = 4.65, next_y = 1.8}
end

local function draw_game(formspec, player, id, wide)
	local state = session(player)
	state[id] = state[id] or games.logic[id].new()
	local game = state[id]
	local running = state.current == id
	local area = board_area(id, wide)

	local function label(x, y, text)
		formspec = formspec .. "label[" .. x .. "," .. y .. ";"
			.. minetest.formspec_escape(text) .. "]"
	end
	local level = game.level or games.logic[id].level(game)
	local score = S("Score: @1", game.score)
	local record = S("Best: @1", math.max(best(player, id), game.score))
	formspec = formspec .. boards[id](game, area)
	if wide then
		label(0.6, 1.7, score)
		label(0.6, 2.25, record)
		label(0.6, 2.8, S("Level: @1", level))
		if game.lives then label(0.6, 3.35, S("Lives: @1", game.lives)) end
		if game.lines then label(0.6, 3.35, S("Lines: @1", game.lines)) end
	else
		label(2.1, 1.2, score)
		label(4.2, 1.2, record)
		if id == "tetris" then
			label(4.65, 3.4, S("Level: @1", level))
			label(4.65, 3.9, S("Lines: @1", game.lines))
		else
			if game.lives then label(0.65, 7.62, S("Lives: @1", game.lives)) end
			label(4.4, 7.62, S("Level: @1", level))
		end
	end

	local play = game.over and S("Replay") or (running and S("Pause") or S("Play"))
	if game.over then
		local x, y = 1.2, 4
		if wide then x, y = 6.8, 4.8 end
		formspec = formspec .. ("box[%.2f,%.2f;4,0.8;#000000EE]"):format(x, y)
			.. bc_core.gui_caption(x, y + 0.15, 4, 0.6, "over", S("Game over"), player)
	end

	local function tap(...)
		return tap_button(state.taps or 0, ...)
	end

	if wide then
		-- Arrows under the left thumb, actions under the right one.
		formspec = formspec
			.. tap(0.45, 5.45, 1.55, 1.55, "game_left", "<")
			.. tap(3.55, 5.45, 1.55, 1.55, "game_right", ">")
			.. tap(2, 7, 1.55, 1.55, "game_down", "v")
			.. tap(2, 3.9, 1.55, 1.55, "game_up", id == "tetris" and S("Rotate") or "^")
			.. tap(13.1, 5.3, 3.8, 1.6, "game_play", play, "#2E7D32")
		if id == "tetris" then
			formspec = formspec .. tap(13.1, 3.55, 3.8, 1.55, "game_drop", S("Drop"))
		end
		return formspec
			.. tap(13.1, 7.15, 3.8, 0.85, "game_new", S("New game"))
			.. tap(13.1, 8.2, 1.8, 0.85, "main", S("Menu"))
			.. tap(15.1, 8.2, 1.8, 0.85, "game_list", S("Games"))
	end

	if id == "tetris" then
		formspec = formspec
			.. tap(0.55, 8.6, 1.7, 0.7, "game_left", "<")
			.. tap(2.35, 8.6, 1.7, 0.7, "game_up", S("Rotate"))
			.. tap(4.15, 8.6, 1.7, 0.7, "game_right", ">")
			.. tap(0.55, 9.4, 1.7, 0.7, "game_down", "v")
			.. tap(2.35, 9.4, 1.7, 0.7, "game_drop", S("Drop"))
			.. tap(4.15, 9.4, 1.7, 0.7, "game_play", play, "#2E7D32")
	else
		formspec = formspec
			.. tap(2.35, 7.55, 1.7, 0.75, "game_up", "^")
			.. tap(0.55, 8.4, 1.7, 0.75, "game_left", "<")
			.. tap(4.15, 8.4, 1.7, 0.75, "game_right", ">")
			.. tap(2.35, 9.25, 1.7, 0.75, "game_down", "v")
			.. tap(2.35, 8.4, 1.7, 0.75, "game_play", play, "#2E7D32")
	end

	formspec = formspec .. tap(0.55, 10.2, 1.7, 0.6, "main", S("Menu"))
		.. tap(2.35, 10.2, 1.7, 0.6, "game_list", S("Games"))
	return formspec .. tap(4.15, 10.2, 1.7, 0.6, "game_new", S("New game"))
end

function games.has_page(page)
	return page == "games" or page == "game_memory"
		or games.logic[tostring(page):match("^game_(.+)$")] ~= nil
end

function games.draw(formspec, player, page, wide)
	if page == "games" then
		return draw_list(formspec, player, wide)
	end
	if page == "game_memory" then
		local state = session(player)
		state.memory = state.memory or memory.new()
		return memory.draw(formspec, player, state.memory, best(player, "memory"), wide)
	end
	return draw_game(formspec, player, page:match("^game_(.+)$"), wide)
end

----------------------------------------------------------------------------
-- Events
----------------------------------------------------------------------------
local function show(player, page)
	inventory_plus.set_inventory_formspec(player,
		inventory_plus.get_formspec(player, page))
end

-- state.page is the game on screen; state.current is set while it is running.
local function open(player, id)
	local state = session(player)
	state.page, state.current, state.timer = id, nil, 0
	show(player, "game_" .. id)
end

-- Turns a pressed table back into the field of the button it covers. Returns
-- true for a repeat to ignore: the pointer moving while still held down reports
-- the rebuilt table a second time.
local function read_tap(state, fields)
	local tapped
	for name, value in pairs(fields) do
		local field = name:match("^tap_%d+_(.+)$")
		-- A double click also sends "DCL", after the press was already counted.
		if field and value:sub(1, 4) == "CHG:" then tapped = field end
	end
	if not tapped then return false end
	state.taps = (state.taps or 0) + 1
	local now = minetest.get_us_time()
	if tapped == state.tapped and now - state.tapped_at < 100000 then return true end
	state.tapped, state.tapped_at = tapped, now
	fields[tapped] = tapped
	return false
end

-- Returns true when the fields were meant for a game.
function games.handle(player, formname, fields)
	if formname ~= "" then return false end
	local state = session(player)
	if read_tap(state, fields) then
		if state.page then show(player, "game_" .. state.page) end
		return true
	end

	-- Closing the phone or going home pauses the game.
	if fields.main or fields.quit then
		local id = state.page
		state.page, state.current = nil, nil
		if id and fields.quit and not fields.main then
			state.page = id
			show(player, "game_" .. id)
		end
		return false
	end

	if fields.games or fields.game_list then
		state.page, state.current = nil, nil
		show(player, "games")
		return true
	end
	for _, entry in ipairs(list) do
		if fields["game_open_" .. entry.id] then
			open(player, entry.id)
			return true
		end
	end

	local id = state.page
	if not id then return false end
	if id == "memory" then
		local game = state.memory
		if fields.game_new then
			state.memory = memory.new()
		else
			local index
			for card = 1, memory.pairs * 2 do
				if fields["memory_" .. card] then index = card end
			end
			if not index then return false end
			local over = game.over
			memory.flip(game, index)
			local record = best(player, id)
			if game.over and not over and (record == 0 or game.moves < record) then
				player:set_attribute("blockcolor:best_memory", tostring(game.moves))
			end
		end
		show(player, "game_memory")
		return true
	end
	local logic, game = games.logic[id], state[id]
	if fields.game_new or (fields.game_play and game.over) then
		state[id] = logic.new()
		state.current, state.timer = id, 0
	elseif fields.game_play then
		state.current = state.current ~= id and id or nil
		state.timer = 0
	else
		local action
		for _, key in ipairs({"up", "down", "left", "right", "drop"}) do
			if fields["game_" .. key] then action = key end
		end
		if not action then return false end
		-- The arrows are ignored while the game is paused.
		if state.current == id then
			logic.input(game, action)
			save_best(player, id, game.score)
			if game.over then state.current = nil end
		end
	end
	show(player, "game_" .. id)
	return true
end

minetest.register_globalstep(function(dtime)
	for name, state in pairs(sessions) do
		local id = state.current
		local player = id and minetest.get_player_by_name(name)
		if player then
			local logic, game = games.logic[id], state[id]
			state.timer = state.timer + dtime
			if state.timer >= logic.interval(game) then
				state.timer = 0
				logic.step(game)
				save_best(player, id, game.score)
				if game.over then state.current = nil end
				show(player, "game_" .. id)
			end
		end
	end
end)

minetest.register_on_leaveplayer(function(player)
	sessions[player:get_player_name()] = nil
end)

return games
