-- Run from the repository root with: lua tests/phone_menu.lua
local S = function(message, ...)
	local arguments = {...}
	return (message:gsub("@(%d)", function(n) return tostring(arguments[tonumber(n)]) end))
end

local receivers, steps, player = {}, {}, nil
local clock = 0
local function ignore() end
minetest = {
	get_us_time = function() return clock end,
	get_translator = function() return S end,
	get_modpath = function() return "mods/player/bc_phone" end,
	formspec_escape = function(text)
		return (tostring(text):gsub("([%[%];,\\])", "\\%1"))
	end,
	settings = {get_bool = function() return false end},
	create_detached_inventory = function() return {set_size = ignore} end,
	register_on_joinplayer = ignore,
	register_on_leaveplayer = ignore,
	-- Like the engine, the latest handler is called first.
	register_on_player_receive_fields = function(f) table.insert(receivers, 1, f) end,
	register_globalstep = function(f) steps[#steps + 1] = f end,
	get_player_by_name = function() return player end,
	chat_send_player = ignore,
	registered_items = {},
	registered_aliases = {},
	register_entity = ignore,
}
core = minetest
vector = {distance = function(a, b)
	return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
end}
local reached = {}
local banners = {}
awards = {popup = function(_, title) banners[#banners + 1] = title end}
local villagers = {{id = "1", name = "Elodie", role = 4, gender = "Female",
	number = "06 39 98 00 01", pos = {x = 3, y = 0, z = 4}}}
for index = 2, 13 do
	villagers[index] = {id = tostring(index), name = "Sam " .. index, role = 1,
		number = "06 39 98 00 " .. index,
		gender = "Male", pos = {x = 0, y = 0, z = 0}}
end
blockcolor_city = {
	sites = {},
	contacts = function() return villagers end,
	hobby_indexes = function() return 1, 2 end,
	portrait = function() return "bc_character_male_head.b3d", "face.png" end,
	reach = function(contact, callback)
		reached[#reached + 1] = contact.id
		callback({})
	end,
	talk_reply = function(_, topic) return "reply to " .. topic end,
}
local loaded = {}
minetest.register_tool = ignore
minetest.register_on_mods_loaded = function(f) loaded[#loaded + 1] = f end
minetest.register_chatcommand, minetest.register_craftitem = ignore, ignore
minetest.register_node = ignore
local placed, dug = {}, {}
minetest.register_on_placenode = function(f) placed[#placed + 1] = f end
minetest.register_on_dignode = function(f) dug[#dug + 1] = f end

local attributes, formspec, camera = {}, "", nil
local meta = {}
player = {
	get_meta = function()
		return {
			get_string = function(_, key) return meta[key] or "" end,
			set_string = function(_, key, value) meta[key] = value end,
		}
	end,
	get_player_name = function() return "test" end,
	-- Like the engine, return no value at all for a missing attribute.
	get_attribute = function(_, key)
		if attributes[key] then return attributes[key] end
	end,
	set_attribute = function(_, key, value) attributes[key] = value end,
	set_inventory_formspec = function(_, form) formspec = form end,
	get_inventory = function() return {} end,
	set_camera = function(_, value) camera = value end,
}

bc_home = {get = function() end}
bc_core = {
	gui_accent_color = "#00BCD4",
	gui_panel_color = "#243449",
}
-- Load only the formspec helpers of bc_core.
local source = assert(io.open("mods/base/bc_core/init.lua")):read("*a")
assert((loadstring or load)(assert(source:match("(function bc_core%.gui_phone.-)local function safe_color"))))()

dofile("mods/player/bc_phone/menu.lua")
inventory_plus.open_city_menu = ignore
minetest.registered_nodes, minetest.registered_craftitems = {}, {}
for _, f in ipairs(loaded) do f() end

local function send(fields)
	for _, receive in ipairs(receivers) do
		if receive(player, "", fields) then break end
	end
end

local function press(field)
	send({[field] = "1"})
end

-- Every element of a page must stay on the phone screen.
local function check_bounds(page)
	for element, x, y, width, height in formspec:gmatch(
			"([%a_]+)%[([%d.]+),([%d.]+);([%d.]+),([%d.]+)[;%]]") do
		if element ~= "size" then
			assert(tonumber(x) + tonumber(width) <= 6.41
					and tonumber(y) + tonumber(height) <= 11.61,
				element .. " leaves the phone on page " .. page)
		end
	end
end

for _, page in ipairs({"main", "settings", "vehicules", "animals", "nodes", "nodes2",
		"nodes3", "furnitures", "furnitures2", "furnitures3", "lettermenu",
		"lettermenu2", "lettermenu3", "mathmenu", "mathmenu2", "games",
		"game_snake", "game_tetris", "game_glouton", "gps", "messages",
		"calculator", "plans", "contacts", "infos", "dances", "sprays", "piano",
		"game_memory", "web", "myhome"}) do
	formspec = inventory_plus.get_formspec(player, page)
	assert(formspec:find("size[6.4,11.6]", 1, true), page .. " must use the phone")
	assert(formspec:find("bc_phone_home.png", 1, true), page .. " needs the home bar")
	check_bounds(page)
end

assert(inventory_plus.get_formspec(player, "settings"):find(";infos;", 1, true),
	"Settings must open Infos")
assert(not inventory_plus.get_formspec(player, "main"):find(";infos;", 1, true),
	"Infos is no longer on the home screen")

-- Sprays paint walls only, and undo takes them back.
local nodes = {}
local function key(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
minetest.get_node = function(pos) return nodes[key(pos)] or {name = "air"} end
minetest.set_node = function(pos, node) nodes[key(pos)] = node end
minetest.is_protected = function() return false end
minetest.dir_to_wallmounted = function(dir) return dir.x > 0 and 2 or 3 end
minetest.registered_nodes = {["test:wall"] = {}}
local recorded
local sprays = assert(loadfile("mods/player/bc_phone/builder/sprays.lua"))(
	{"red"}, {red = "#FF0000"}, {record = function(_, changes) recorded = changes end})
nodes["1,0,0"] = {name = "test:wall"}
local side = {above = {x = 0, y = 0, z = 0}, under = {x = 1, y = 0, z = 0}}
sprays.spray(player, side, "bc_phone:tag_heart_red")
assert(nodes["0,0,0"].name == "bc_phone:tag_heart_red" and nodes["0,0,0"].param2 == 2
	and recorded[1].before.name == "air", "a spray must be painted on the wall")
sprays.spray(player, {above = {x = 1, y = 1, z = 0}, under = {x = 1, y = 0, z = 0}},
	"bc_phone:tag_heart_red")
assert(not nodes["1,1,0"], "the floor cannot be sprayed")
sprays.spray(player, {above = {x = -1, y = 0, z = 0}, under = {x = 0, y = 0, z = 0}},
	"bc_phone:tag_star_red")
assert(nodes["0,0,0"].name == "bc_phone:tag_star_red" and nodes["0,0,0"].param2 == 2,
	"spraying a drawing replaces it in place")
minetest.remove_node = function(pos) minetest.set_node(pos, {name = "air"}) end
sprays.erase(player, {under = {x = 1, y = 0, z = 0}})
assert(nodes["1,0,0"].name == "test:wall", "walls cannot be wiped off")
sprays.erase(player, {under = {x = 0, y = 0, z = 0}})
assert(nodes["0,0,0"].name == "air" and recorded[1].before.name == "bc_phone:tag_star_red",
	"a spray can wipes a drawing off, and undo can bring it back")
minetest.registered_nodes = nil

-- Each tab of the sprays page fits the phone, letters and maths included.
for _, tab in ipairs({"letters", "maths", "drawings"}) do
	attributes["blockcolor:spray_tab"] = tab
	formspec = inventory_plus.get_formspec(player, "sprays")
	assert(formspec:find(tab == "drawings" and "tag_rocket_" or tab == "maths" and "tag_plus_"
		or "tag_z_", 1, true), tab .. " tab is empty")
	check_bounds("sprays")
end

-- The hidden paw of the Infos page turns the player into the mayor.
local infos = dofile("mods/player/bc_phone/apps/infos.lua")
local toggled
character_creator = {toggle_mayor = function(who) toggled = who end}
assert(not infos.handle(player, {}) and not toggled)
assert(infos.handle(player, {paw = ""}) and toggled == player)
character_creator = nil

local games = dofile("mods/player/bc_phone/apps/games.lua")
local snake, tetris, glouton = games.logic.snake, games.logic.tetris, games.logic.glouton

local game = snake.new()
game.food = {6, 6}
snake.step(game)
assert(game.score == 10 and #game.body == 4, "the snake must grow when it eats")
snake.input(game, "left")
assert(#game.turns == 0, "the snake cannot turn back on itself")
for _ = 1, snake.width do snake.step(game) end
assert(game.over, "hitting a wall ends the game")

game = tetris.new()
tetris.spawn(game, 1)
for column = 0, tetris.width - 1 do
	if column < 3 or column > 6 then
		game.board[(tetris.height - 1) * tetris.width + column] = "#FFFFFF"
	end
end
tetris.input(game, "drop")
assert(game.lines == 1 and game.score == 100 and next(game.board) == nil,
	"a full line must be cleared")
for _ = 1, tetris.height * 2 do tetris.input(game, "drop") end
assert(game.over, "a full well ends the game")

-- Every dot of the maze can be reached from the start.
game = glouton.new()
local seen, queue = {}, {{game.player.x, game.player.y}}
seen[game.player.y * glouton.width + game.player.x] = true
for _, at in ipairs(queue) do
	for _, move in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
		local x, y = at[1] + move[1], at[2] + move[2]
		local index = y * glouton.width + x
		if not glouton.wall(x, y) and not seen[index] then
			seen[index] = true
			queue[#queue + 1] = {x, y}
		end
	end
end
for index in pairs(game.dots) do assert(seen[index], "unreachable dot " .. index) end

local ghost = game.ghosts[1]
ghost.x, ghost.y = game.player.x - 1, game.player.y
glouton.step(game)
assert(game.lives == 2 and not game.over, "a ghost costs one life")
game.scared, ghost = 10, game.ghosts[1]
ghost.x, ghost.y = game.player.x - 1, game.player.y
local before = game.score
glouton.step(game)
assert(game.lives == 2 and game.score >= before + 200, "a scared ghost can be eaten")
game = glouton.new()
game.dots, game.left = {[game.player.y * glouton.width + game.player.x - 1] = "."}, 1
glouton.step(game)
assert(game.level == 2 and game.left > 1, "eating the last dot starts a new level")
for _ = 1, 2000 do glouton.step(game) end
assert(game.over, "an idle player is eventually caught three times")

-- Menu navigation: a game runs only while its screen is open.
press("games")
assert(formspec:find("game_open_glouton", 1, true), "the games list must open")
press("game_open_snake")
local still = formspec
local function tick() for _, step in ipairs(steps) do step(1) end end
tick()
assert(formspec == still, "a game must wait for the play button")
press("game_play")
still = formspec
tick()
assert(formspec ~= still, "a started game must move")
local closing
minetest.show_formspec = function(_, name, form) closing = name == "bc_phone:closing" and form end
minetest.after = function() end
press("quit")
assert(closing and closing:find("bc_phone_off.png", 1, true), "closing plays an animation")
assert(formspec:find("bc_phone_lock_closed.png", 1, true),
	"the next opening plays the unlock screen")
still = formspec
tick()
assert(formspec == still, "closing the phone must pause the game")
press("game_play")
press("main")
assert(formspec:find(";home_tab_1;", 1, true), "home bar returns home")
press("home_tab_3")
assert(formspec:find("bc_phone_app_games.png", 1, true), "the Play tab holds the games")
assert(not formspec:find("bc_phone_app_palette.png", 1, true), "tabs show their own apps")
press("main")
assert(formspec:find("bc_phone_app_games.png", 1, true), "the tab is remembered")
press("home_tab_1")

-- Pressing play after reopening a game must not unlock the phone a second time.
press("games")
press("game_open_snake")
press("quit")
press("game_play")
assert(not formspec:find("animated_image", 1, true), "play must not show the padlock")
press("main")

-- Opening any application of any home tab, just after reopening the phone, must
-- not replay the unlock animation.
local tabs, opened = {}, {}
for tab in formspec:gmatch(";(home_tab_%d+);") do tabs[#tabs + 1] = tab end
assert(#tabs > 0, "the home screen has tabs")
for _, tab in ipairs(tabs) do
	press("main")
	press(tab)
	local apps = {}
	for field in formspec:gmatch("image_button%[[^;%]]*;[^;%]]*;[^;%]]*;([%w_]+);") do
		if not field:find("^home_tab_") then apps[#apps + 1] = field end
	end
	for _, app in ipairs(apps) do
		press("main")
		press(tab)
		press("quit")
		press(app)
		assert(not formspec:find("animated_image", 1, true),
			"opening " .. app .. " must not show the padlock")
		opened[#opened + 1] = app
	end
end
print("opened " .. #opened .. " applications: " .. table.concat(opened, " "))
press("main")
press("home_tab_1")
still = formspec
tick()
assert(formspec == still, "a game must not overwrite the home screen")

-- The pretend browser: home page, sites, search and results.
-- Reopening on the browser unlocks the phone; using it removes the animation.
press("web")
press("quit")
assert(formspec:find("bc_phone_lock_closed.png", 1, true), "the browser page is locked")
press("web")
assert(not formspec:find("animated_image", 1, true), "browsing must not unlock again")
assert(formspec:find("web_site_wiki", 1, true) and formspec:find("web_search", 1, true),
	"the browser opens on its home page")
for _, site in ipairs({"wiki", "news", "tips"}) do
	press("web_site_" .. site)
	check_bounds("web " .. site)
	assert(formspec:find("blockcolor.web/" .. site, 1, true), "the address shows " .. site)
end
send({web_go = "1", web_search = "  CAT "})
check_bounds("web results")
assert(formspec:find("web_result_1;Cat]", 1, true), "words match before definitions")
press("web_result_1")
assert(formspec:find("web_article", 1, true) and formspec:find("mobs.png", 1, true),
	"a result opens its article")
send({key_enter_field = "web_search", web_search = "zzzz"})
press("main")

-- BlocQuiz: one try per question.
press("web")
press("web_site_quiz")
check_bounds("web quiz")
press("web_answer_1")
check_bounds("web quiz answer")
local answered = formspec
press("web_answer_2")
assert(formspec == answered, "only one try per question")
press("web_next_question")
assert(formspec:find("web_answer_1", 1, true) and not formspec:find("web_quiz_result", 1, true),
	"next shows a new question")
press("main")

-- MyBlock: posting, liking and making friends.
press("web")
press("web_site_social")
check_bounds("social feed")
assert(formspec:find("web_post", 1, true) and formspec:find("web_like_1", 1, true))
send({web_publish = "1", web_post = "  Hello <all>  "})
check_bounds("social post")
assert(meta["bc_phone:social_posts"] == "Hello <all>", "the post is kept")
assert(formspec:find("<b>test</b>", 1, true), "my post comes first")
press("web_like_1")
assert(formspec:find("#C62828", 1, true), "a like is shown")
press("web_profile_3")
check_bounds("social profile")
assert(formspec:find("web_friend", 1, true), "a face opens the profile")
assert(formspec:find("Hobbies: ", 1, true) and formspec:find("years old", 1, true),
	"the profile tells more than the contact card")
press("web_friend")
assert(meta["bc_phone:social_friends"] == "2", "the friend is kept")
press("web_friend")
assert(meta["bc_phone:social_friends"] == "", "a friend can be removed")
press("web_site_social")
press("web_social_next")
check_bounds("social second page")
press("main")

-- Game buttons answer on press, through a table laid over them.
press("games")
press("game_open_snake")
local function tap(field, event)
	local name = assert(formspec:match(";(tap_%d+_" .. field .. "); %]"),
		field .. " must be covered by a table")
	local fields = {[name] = event or "CHG:1:0"}
	send(fields)
	return name
end
clock = clock + 1000000
local first = tap("game_play")
assert(formspec:find(";game_play;Pause]", 1, true), "a press starts the game")
assert(not formspec:find(first .. ";", 1, true), "a press renames the tables")
clock = clock + 50000
tap("game_play")
assert(formspec:find(";game_play;Pause]", 1, true), "a held button counts once")
clock = clock + 1000000
tap("game_play", "DCL:1:0")
assert(formspec:find(";game_play;Pause]", 1, true), "a double click is not a second press")
tap("game_play", "INV")
assert(formspec:find(";game_play;Pause]", 1, true), "an untouched table does nothing")
tap("game_play")
assert(formspec:find(";game_play;Play]", 1, true), "a second press pauses")
clock = clock + 1000000
tap("main")
assert(formspec:find(";home_tab_1;", 1, true), "the covered Menu button returns home")

-- The dictionary goes back from a letter to the alphabet.
press("dictionary")
press("dict_letter_B")
assert(formspec:find("dict_word_1", 1, true), "a letter lists its words")
press("dictionary")
assert(formspec:find("dict_letter_A", 1, true), "Alphabet must return to the letters")

-- The piano plays each key higher than the one before.
local played = {}
minetest.sound_play = function(_, spec) played[#played + 1] = spec.pitch end
press("piano")
press("piano_0")
press("piano_12")
assert(played[1] == 1 and played[2] == 2, "the high C is one octave above the low C")

-- Memory: a pair stays visible, two different cards are hidden again.
press("games")
press("game_open_memory")
press("game_new")
local memory = dofile("mods/player/bc_phone/apps/memory.lua")
local board = memory.new()
local twin, other
for index = 2, #board.cards do
	if board.cards[index] == board.cards[1] then twin = index else other = index end
end
memory.flip(board, 1)
memory.flip(board, 1)
assert(board.moves == 0, "the same card cannot be its own pair")
memory.flip(board, other)
assert(board.moves == 1 and board.pairs == 0 and #board.open == 2)
memory.flip(board, twin)
assert(#board.open == 1, "the two different cards are turned back")
memory.flip(board, 1)
assert(board.pairs == 1 and board.found[1] and board.found[twin])
for index = 1, #board.cards do
	for second = index + 1, #board.cards do
		if board.cards[second] == board.cards[index] then
			memory.flip(board, index)
			memory.flip(board, second)
		end
	end
end
assert(board.over and board.pairs == 8, "finding the eight pairs wins")

-- Game improvements.
game = snake.new()
game.food = {0, 0}
snake.input(game, "up")
snake.input(game, "left")
snake.step(game)
snake.step(game)
assert(game.body[1][1] == 4 and game.body[1][2] == 5, "two quick turns must both apply")
game = snake.new()
game.eaten, game.food = 4, {6, 6}
snake.step(game)
assert(game.bonus and snake.level(game) == 2, "the fifth fruit brings a golden one")
assert(snake.interval(game) < snake.interval(snake.new()), "the snake speeds up")
game.bonus, game.food = {7, 6}, {0, 0}
local score = game.score
snake.step(game)
assert(game.score == score + 50 and #game.body == 4, "the golden fruit is worth 50")

game = tetris.new()
local seen_kinds = {[game.next] = true}
for _ = 1, 6 do
	game.board = {}
	tetris.spawn(game)
	seen_kinds[game.next] = true
end
local kinds = 0
for _ in pairs(seen_kinds) do kinds = kinds + 1 end
assert(kinds >= 6, "pieces come from a shuffled bag")
tetris.spawn(game, 2)
assert(tetris.landing(game) == tetris.height - 2, "the shadow shows the landing row")

game = glouton.new()
game.scared, game.chain = 10, 1
ghost = game.ghosts[1]
ghost.x, ghost.y = game.player.x - 1, game.player.y
score = game.score
glouton.step(game)
assert(game.score >= score + 400, "a second ghost is worth double")
game = glouton.new()
game.eaten = 29
game.dots[game.player.y * glouton.width + game.player.x - 1] = "."
glouton.step(game)
assert(game.cherry, "a cherry appears after thirty dots")
score = game.score
game.wanted = "right"
glouton.step(game)
assert(not game.cherry and game.score >= score + 100, "the cherry can be eaten")

-- Every game screen and the games list lead back to the main menu.
for _, page in ipairs({"games", "game_snake", "game_tetris", "game_glouton"}) do
	formspec = inventory_plus.get_formspec(player, page)
	assert(formspec:find(";main;Menu]", 1, true)
		or formspec:find(";main;Back to menu]", 1, true), page .. " needs a menu button")
	check_bounds(page)
end

-- The character editor is a page of the phone.
local joins = {}
minetest.get_modpath = function(name)
	if name == "bc_character" then return "mods/player/bc_character" end
end
minetest.global_exists = function(name) return name == "inventory_plus" end
minetest.register_on_joinplayer = function(f) joins[#joins + 1] = f end
minetest.after = ignore
function table.indexof(list, value)
	for index, item in ipairs(list) do
		if item == value then return index end
	end
	return -1
end
function table.copy(list)
	local copy = {}
	for key, value in pairs(list) do copy[key] = value end
	return copy
end
bc_core.registered_player_models = {}
bc_core.looks = dofile("mods/base/bc_core/looks.lua")
local worn_look
bc_core.character_texture = function(skin, outfit, pants, hair, look)
	worn_look = look
	return table.concat({skin, outfit, pants, hair}, "+")
end
local worn_model
bc_core.player_set_model = function(_, model) worn_model = model end
bc_core.player_set_textures = ignore
bc_core.register_hand = ignore
bc_core.player_set_hand = ignore
bc_core.mayor_model = "bc_character_elodie.b3d"
local chat
minetest.register_on_chat_message = function(f) chat = f end
player.set_properties = ignore
dofile("mods/player/bc_character/init.lua")
joins[1](player)

local function open_editor()
	press("character_creator")
	assert(formspec:find("size[6.4,11.6]", 1, true), "the editor must be in the phone")
	assert(formspec:find(";skin_cancel;Back]", 1, true), "the editor needs a back button")
	check_bounds("character")
end

open_editor()
press("skin_color_dark")
press("skin_cancel")
assert(formspec:find(";home_tab_1;", 1, true), "Back returns to the menu")
assert(attributes["bc_character:skin"] == nil, "Back must not save")
open_editor()
assert(not formspec:find("label[3.9,6.12;dark]", 1, true), "Back must undo the choice")
press("skin_color_dark")
assert(formspec:find("label[3.9,6.12;dark]", 1, true), "the choice must be shown")
press("gender_color_male")
assert(worn_model == "bc_character_male.b3d", "Boy must wear the male model")
press("skin_save")
assert(formspec:find(";home_tab_1;", 1, true), "Save returns to the menu")
assert(attributes["bc_character:skin"] == "dark", "Save keeps the choice")
assert(attributes["bc_character:gender"] == "male", "Save keeps the model")
open_editor()
press("main")
assert(formspec:find(";home_tab_1;", 1, true), "the home bar leaves the editor")

-- Accessories and patterns have their own tabs, and are saved like colours.
open_editor()
press("tab_style")
check_bounds("character")
press("hat_next")
press("ears_next")
press("tail_next")
press("hairstyle_back")
assert(worn_look.hat == "cap" and worn_look.ears == "cat" and worn_look.tail == "cat"
	and worn_look.hairstyle == "curly", "the accessories must be worn")
press("tab_clothes")
check_bounds("character")
press("top_pattern_next")
press("skin_save")
assert(attributes["bc_character:hat"] == "cap"
	and attributes["bc_character:top_pattern"] == "stripes", "Save keeps the look")
open_editor()
assert(formspec:find(";skin_color_dark;", 1, true), "the editor reopens on the colours")
press("tab_style")
press("hat_next")
press("skin_cancel")
assert(worn_look.hat == "cap", "Back must undo the accessory")

-- The secret words turn the player into the mayor and back.
assert(not chat("test", "miaou"), "other messages must reach the chat")
assert(chat("test", " Miaou Élodie "), "the secret words stay out of the chat")
assert(worn_model == "bc_character_elodie.b3d", "the player must look like the mayor")
open_editor()
press("skin_cancel")
assert(worn_model == "bc_character_elodie.b3d", "Back keeps the mayor")
assert(chat("test", "miaou elodie"))
assert(worn_model == "bc_character_male.b3d", "saying it again restores the character")
chat("test", "miaou elodie")
open_editor()
press("skin_save")
assert(worn_model == "bc_character_male.b3d", "Save wears the chosen character")

-- The chosen wallpaper is saved and shown behind every phone screen.
press("main")
press("wallpaper")
assert(formspec:find(";wallpaper_ocean;]", 1, true), "the wallpaper page must open")
check_bounds("wallpaper")
for _, id in ipairs(bc_core.wallpapers) do
	for _, wide in ipairs({false, true}) do
		for texture in bc_core.wallpaper_texture(id, wide):gmatch("[^^]+") do
			local file = io.open("mods/base/bc_core/textures/" .. texture, "rb")
			assert(file, "missing wallpaper texture " .. texture)
			file:close()
		end
	end
end
press("wallpaper_ocean")
for _, page in ipairs({"main", "settings", "games", "game_snake", "character", "wallpaper"}) do
	assert(inventory_plus.get_formspec(player, page):find(";bc_phone_ocean.png]", 1, true),
		page .. " must use the chosen wallpaper")
end
attributes["blockcolor:wallpaper"] = "removed"
assert(bc_core.get_wallpaper(player) == "night", "an unknown wallpaper falls back")

-- On a touch device in landscape, every page fills the screen.
local window = {touch_controls = true, size = {x = 2400, y = 1080},
	max_formspec_size = {x = 20, y = 9}}
minetest.get_player_window_information = function() return window end

press("main")
tick()
assert(formspec:find("size[22.22,10.00]padding[0,0]", 1, true),
	"the page must be redrawn when the window information arrives")

local function check_wide(page)
	local form = page == "current" and formspec or inventory_plus.get_formspec(player, page)
	local content = assert(form:match("container%[[%d.,]+%](.*)container_end%[%]$"),
		page .. " must use the landscape screen")
	assert(content:find("bc_phone_home.png", 1, true), page .. " needs the home bar")
	for element, x, y, width, height in content:gmatch(
			"([%a_]+)%[([%d.]+),([%d.]+);([%d.]+),([%d.]+)[;%]]") do
		assert(tonumber(x) + tonumber(width) <= 17.61
				and tonumber(y) + tonumber(height) <= 10.01,
			element .. " leaves the screen on page " .. page)
	end
end

for _, page in ipairs({"main", "settings", "vehicules", "animals",
		"nodes", "nodes2", "nodes3", "furnitures", "furnitures2", "furnitures3",
		"lettermenu", "lettermenu2", "lettermenu3", "mathmenu", "mathmenu2",
		"wallpaper", "games", "game_snake", "game_tetris", "game_glouton",
		"character", "gps", "messages", "calculator", "plans", "contacts"}) do
	check_wide(page)
end
press("games")
press("game_open_tetris")
press("game_play")
tick()
check_wide("current")

-- Portrait devices and computers keep the phone.
window.size = {x = 1080, y = 2400}
assert(inventory_plus.get_formspec(player, "main"):find("size[6.4,11.6]", 1, true))
window.size, window.touch_controls = {x = 1920, y = 1080}, false
press("main")
press("wallpaper")
assert(formspec:find("size[6.4,11.6]", 1, true))

-- A computer can force the landscape screen to try it.
press("landscape_toggle")
check_wide("current")
press("landscape_toggle")
assert(formspec:find("size[6.4,11.6]", 1, true), "the toggle must turn off again")

-- A computer opens the wide screen in its own window; the phone is then restored.
press("main")
press("settings")
local portrait = formspec
local computer
minetest.show_formspec = function(_, name, form) if name == "" then computer = form end end
inventory_plus.open_computer(player)
check_wide("current")
assert(computer == formspec, "the computer shows its screen")
press("games")
assert(computer == formspec and computer:find("game_open_snake", 1, true),
	"the computer window follows the pages")
computer = nil
press("quit")
assert(computer == nil and formspec:sub(1, #portrait) == portrait
		and attributes["blockcolor:landscape"] == "auto",
	"leaving the computer gives back the phone, on the same page")

-- The computer of a public service has a background of its own.
inventory_plus.open_computer(player, "police")
assert(computer:find("bc_wall_service_police.png", 1, true), "police wallpaper")
assert(computer:find("blockcolor.web/police", 1, true), "the police web site opens")
press("web_site_services")
assert(formspec:find("web_service_hospital", 1, true), "every service has a site")
local city_stub = blockcolor_city
local chief_of, portrait = city_stub and city_stub.chief_of, city_stub and city_stub.portrait
blockcolor_city = city_stub or {}
blockcolor_city.chief_of = function() return {name = "Ana"} end
blockcolor_city.portrait = function() return "head.b3d", "face.png" end
press("web_service_hospital")
assert(formspec:find("web_service_face;head.b3d;face.png", 1, true)
	and formspec:find("Ana", 1, true), "the head of the service shows their face")
blockcolor_city.chief_of, blockcolor_city.portrait = chief_of, portrait
blockcolor_city = city_stub
press("quit")
assert(not formspec:find("bc_wall_service", 1, true), "the phone keeps its wallpaper")
for _, key in ipairs({"police", "hospital", "fire", "taxi", "market", "cafe", "post",
		"school", "library", "cityhall"}) do
	local file = assert(io.open("mods/base/bc_core/textures/bc_wall_service_" .. key
		.. ".png", "rb"), "missing wallpaper for " .. key)
	file:close()
end

-- When the window shrinks the phone (e.g. 150% display scaling), the text follows.
window.max_formspec_size = {x = 16, y = 9}
local small = inventory_plus.get_formspec(player, "main")
assert(small:find("font_size=11]", 1, true) and small:find("size=8>", 1, true),
	"buttons and captions must shrink with the phone")
window.max_formspec_size = {x = 30, y = 17}
local large = inventory_plus.get_formspec(player, "main")
assert(not large:find("font_size", 1, true) and large:find("size=11>", 1, true),
	"a large window keeps the normal text")

-- The palette replaces the hotbar: a collection offers its colours on the phone.
local main_list, closed = {}, false
ItemStack = function(name)
	return {get_name = function() return name end, is_empty = function() return name == "" end}
end
player.get_inventory = function()
	return {
		get_list = function() return main_list end,
		set_list = function(_, _, list) main_list = list end,
	}
end
local deferred = {}
minetest.after = function(_, f, ...) deferred[#deferred + 1] = {f, {...}} end
minetest.close_formspec = function() closed = true end
minetest.registered_items["bc_city:wand"] = {}
-- Like the collection handlers, which are registered after the menu.
table.insert(receivers, 1, function(_, _, fields)
	if fields.chair then
		main_list = {ItemStack("chair:white"), ItemStack("chair:red")}
	end
end)

press("chair")
for _, call in ipairs(deferred) do call[1]((table.unpack or unpack)(call[2])) end
assert(#main_list == 1 and main_list[1]:get_name() == "chair:white",
	"only the item in hand stays in the hotbar")
assert(formspec:find(";chair:red;pick_2;]", 1, true), "the phone offers the colours")
press("pick_2")
assert(main_list[1]:get_name() == "chair:red" and closed, "a colour closes the phone")
press("shape_glass")
press("pick_3")
assert(main_list[1]:get_name() == "glass:red")
assert(attributes["blockcolor:recent"] == "glass:red,chair:red,chair:white")
press("recent_2")
assert(main_list[1]:get_name() == "chair:red", "a recent item can be taken again")
press("pick_wand")
assert(main_list[1]:get_name() == "bc_city:wand")
check_bounds("palette")
window.touch_controls, window.size = true, {x = 2400, y = 1080}
check_wide("palette")
window.touch_controls = false
press("palette")
assert(formspec:find(";main;Back to menu]", 1, true), "the palette needs a menu button")
press("main")
assert(formspec:find("bc_phone_app_palette.png", 1, true), "the menu button goes home")
press("palette")
press("shape_color")
assert(formspec:find(";bc_color:white;pick_1;]", 1, true), "blocks use their node names")
press("shape_flowers")
assert(formspec:find(";bc_flowers:white;pick_1;]", 1, true), "flowers use their node names")
minetest.registered_aliases["flowers:red"] = "bc_flowers:red"
attributes["blockcolor:recent"] = "flowers:red"
press("recent_1")
assert(main_list[1]:get_name() == "bc_flowers:red", "saved old flower names still work")

-- The brush repaints a block, and Undo takes it back.
local world = {}
local function at(pos) return pos.x .. "," .. pos.y .. "," .. pos.z end
minetest.get_node = function(pos) return world[at(pos)] or {name = "air", param2 = 0} end
minetest.set_node = function(pos, node) world[at(pos)] = node end
minetest.swap_node = minetest.set_node
minetest.is_protected = function() return false end
minetest.facedir_to_dir = function() return {x = 0, y = 0, z = 1} end
minetest.registered_nodes = {
	["bc_color:white"] = {}, ["bc_color:pink"] = {},
	["bc_beds:bed_bottom_red"] = {}, ["bc_beds:bed_top_red"] = {},
	["bc_beds:bed_bottom_pink"] = {}, ["bc_beds:bed_top_pink"] = {},
}
local brush, spot = {}, {x = 0, y = 0, z = 0}
minetest.register_craftitem = function(name, def) brush[name] = def end
local undo = assert(loadfile("mods/player/bc_phone/builder/undo.lua"))()
local painter = assert(loadfile("mods/player/bc_phone/builder/brush.lua"))(undo, ignore)
world[at(spot)] = {name = "bc_color:white", param2 = 0}
brush["bc_phone:brush_pink"].on_use(nil, player, {type = "node", under = spot})
assert(minetest.get_node(spot).name == "bc_color:pink", "the brush repaints the block")
assert(undo.apply(player) and minetest.get_node(spot).name == "bc_color:white",
	"Undo restores the block")
assert(not undo.apply(player), "there is nothing left to undo")
local head = {x = 0, y = 0, z = 1}
world[at(spot)] = {name = "bc_beds:bed_bottom_red", param2 = 0}
world[at(head)] = {name = "bc_beds:bed_top_red", param2 = 0}
painter.paint(player, spot, "pink")
assert(minetest.get_node(head).name == "bc_beds:bed_top_pink", "both bed halves are painted")

-- A challenge counts the blocks asked for and earns a trophy bearing its name.
player.get_player_name = function() return "test" end
press("messages")
assert(formspec:find(";quest_take;", 1, true), "the message offers the blocks")
for _ = 1, 10 do
	for _, callback in ipairs(placed) do
		callback(spot, {name = "bc_color:pink"}, player, {name = "air"})
	end
end
assert(#banners == 1 and banners[1] == "Pink house",
	"a finished challenge shows its trophy once")
press("messages")
press("quest_trophies")
assert(formspec:find("Pink house", 1, true) and formspec:find("? ? ?", 1, true),
	"the trophy view shows won and locked trophies")
check_bounds("trophies")
window.touch_controls = true
check_wide("trophies")
window.touch_controls = false
press("quest_back")
assert(formspec:find("My trophies (1/8)", 1, true))
press("quest_next")
assert(attributes["blockcolor:quest"] == "2,0", "the next message arrives")

-- The GPS saves places, travels to them and forgets them.
local here = {x = 3, y = 2, z = 1}
player.get_pos = function() return here end
player.set_pos = function(_, pos) here = pos end
minetest.pos_to_string = function(p) return "(" .. p.x .. "," .. p.y .. "," .. p.z .. ")" end
minetest.string_to_pos = function(text)
	local x, y, z = text:match("%((.-),(.-),(.-)%)")
	return {x = tonumber(x), y = tonumber(y), z = tonumber(z)}
end
minetest.is_singleplayer = function() return true end
press("gps")
press("gps_save")
here = {x = 50, y = 2, z = 50}
press("gps_go_1")
assert(here.x == 3 and here.z == 1, "the saved place can be visited")
press("gps_del_1")
assert(attributes["blockcolor:places"] == "", "a saved place can be removed")

-- The clock shows the game time and switches between day and night.
local time = 0.5
minetest.get_timeofday = function() return time end
minetest.set_timeofday = function(value) time = value end
press("main")
assert(formspec:find(";phone_clock;12:00]", 1, true), "the phone shows the time")
press("phone_clock")
assert(time == 0.85 and formspec:find(";phone_clock;20:00]", 1, true))

-- The calculator opens from the Maths pages.
press("mathmenu")
assert(formspec:find(";calculator;Calculator]", 1, true), "Maths offers a calculator")
press("calculator")
local function calculate(keys)
	press("calc_clear")
	for key in keys:gmatch("%S+") do press("calc_" .. key) end
	return formspec:match("<style color=#FFFFFF size=%d+>([^<]*)</style>")
end
assert(calculate("1 2 add 3 mul 2 equal") == "30", "operations apply in order")
assert(calculate("7 comma 5 sub 8 equal") == "-0\\,5")
assert(calculate("8 div 0 equal") == "Error")
assert(calculate("8 div 0 equal 4") == "4", "typing leaves the error")

-- A plan is filled block by block.
player.get_look_horizontal = function() return 0 end
minetest.registered_nodes.air = {buildable_to = true}
minetest.add_entity = ignore
here, world = {x = 0, y = 0, z = 0}, {}
local function build_heart()
	press("plans")
	press("plan_start_heart")
	local origin = attributes["blockcolor:plan"]
	assert(origin == "heart,0,0,3,0,1", "the plan starts in front of the player")
	press("plans")
	assert(formspec:find("0 / 16", 1, true) and formspec:find(";bc_color:red;plan_take_1;", 1, true))
	check_bounds("plan")
	for up, row in ipairs({"..X..", ".XXX.", "XXXXX", "XXXXX", ".X.X."}) do
		for column = 1, 5 do
			if row:sub(column, column) == "X" then
				minetest.set_node({x = column - 3, y = up - 1, z = 3},
					{name = "bc_color:red"})
			end
		end
	end
	tick()
	assert(attributes["blockcolor:plan"] == "", "a finished plan is closed")
	world = {}
end
build_heart()
build_heart()
assert(attributes["blockcolor:plans_done"] == "heart", "a finished model is remembered once")
world["0,0,3"] = {name = "bc_color:pink"}
press("plans")
press("plan_start_heart")
assert(attributes["blockcolor:plan"] == "", "a plan needs free space")

-- The contacts list the villagers and pass messages on.
press("main")
press("contacts")
assert(formspec:find("Elodie - Mayor", 1, true) and formspec:find("1 / 2", 1, true))
press("contact_next")
assert(formspec:find("Sam 13", 1, true), "every villager can be found")
press("contact_previous")
press("contact_1")
assert(formspec:find("Elodie", 1, true) and formspec:find(";contact_call;", 1, true))
assert(formspec:find("06 39 98 00 01", 1, true), "the villager's number is shown")
check_bounds("contact")
press("contact_how")
assert(reached[#reached] == "1" and formspec:find("Elodie : reply to how", 1, true))

-- A villager can be renamed from their page.
blockcolor_city.set_villager_name = function(id, text)
	villagers[tonumber(id)].name = text
end
press("contact_list")
press("contact_next")
press("contact_1")
local old_id = villagers[9].id
press("contact_rename")
assert(formspec:find(";contact_name;", 1, true), "a field asks for the new name")
check_bounds("rename")
press("contact_name_cancel")
assert(not formspec:find(";contact_name;", 1, true))
press("contact_rename")
send({contact_name_ok = "1", contact_name = "Zoe"})
assert(villagers[tonumber(old_id)].name == "Zoe"
	and formspec:find("my name is", 1, true), "the villager takes the name")
press("contact_list")
press("contact_previous")
press("contact_1")

-- Dialling a villager's number reaches them; a wrong number reaches nobody.
local function dial(number)
	press("contact_list")
	press("contact_keypad")
	for digit in number:gmatch("%d") do press("dial_" .. digit) end
	deferred = {}
	press("dial_call")
end
dial("12")
assert(formspec:find("does not exist", 1, true) and #deferred == 0, "unknown number")
check_bounds("keypad")
dial("06 39 98 00 01")
assert(formspec:find("Calling", 1, true) and #deferred == 1, "the phone rings")
deferred[1][1]()
assert(formspec:find("Hello? It is", 1, true) and formspec:find(";contact_call;", 1, true),
	"the villager answers")
dial("0639980001")
press("dial_erase")
deferred[1][1]()
assert(formspec:find(";dial_call;", 1, true), "another key hangs up")
press("contact_keypad")
window.touch_controls = true
check_wide("contacts")
window.touch_controls = false
press("contact_list")
press("contact_1")
window.touch_controls = true
check_wide("contacts")
window.touch_controls = false

-- The dictionary opens from the Letters pages, sorted in the player's language.
press("main")
press("lettermenu")
assert(formspec:find(";dictionary;Dictionary]", 1, true), "Letters offers a dictionary")
minetest.get_player_information = function() return {lang_code = "fr"} end
minetest.get_translated_string = function(_, text)
	return text == "Tree" and "Arbre" or text
end
press("dictionary")
for byte = string.byte("A"), string.byte("Z") do
	local letter = string.char(byte)
	assert(formspec:find(";dict_letter_" .. letter .. ";" .. letter .. "]", 1, true),
		"the dictionary shows the letter " .. letter)
end
check_bounds("dictionary")
press("dict_letter_X")
assert(formspec:find("No word of the game", 1, true), "an empty letter says so")
check_bounds("empty dictionary letter")
press("dictionary")
press("dict_letter_A")
assert(formspec:find(";Tree]", 1, true), "Tree is filed under its French name")
check_bounds("dictionary words")
press("dict_word_1")
assert(formspec:find("Airboat</b>", 1, true))
check_bounds("dictionary definition")
window.touch_controls = true
check_wide("dictionary")
press("dict_words")
check_wide("dictionary")
press("dictionary")
check_wide("dictionary")
check_wide("lettermenu")
window.touch_controls = false

-- Every picture of the dictionary must exist.
local source = assert(io.open("mods/player/bc_phone/apps/dictionary.lua")):read("*a")
for icon in source:gmatch('"([%w_]+%.png)"') do
	local found = io.open("mods/player/bc_phone/textures/" .. icon, "rb")
	assert(found, "missing dictionary picture " .. icon)
	found:close()
end

print("phone menu and mini-game checks passed")
