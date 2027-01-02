-- A pretend web browser: a few sites about the game, with no real connection.
local dictionary, people = ...
local S = minetest.get_translator("bc_phone")

local web = {}
local states = {}

local tips = {
	S("Right-click a door to open or close it."),
	S("Hold a white block and a cat will follow you. A red block works for dogs."),
	S("The brush repaints a block without breaking it."),
	S("A beacon sends a beam of light that you can see from far away."),
	S("Cars give way to the right and stop at zebra crossings."),
	S("Tap the clock of the phone to switch between day and night."),
	S("The GPS takes you back to your plot when you are lost."),
}

local sites = {
	{"social", S("MyBlock, the village network"), "#0277BD", "contacts"},
	{"net", S("Blockcolor Social"), "#00838F", "messages"},
	{"dating", S("BlocCoeur, the dating site"), "#C2185B", "contacts"},
	{"wiki", S("BlockPedia, the encyclopedia"), "#1565C0", "lettermenu"},
	{"news", S("The village newspaper"), "#6A1B9A", "messages"},
	{"tips", S("Did you know?"), "#00695C", "infos"},
	{"quiz", S("BlocQuiz"), "#AD1457", "games"},
	{"services", S("Public services"), "#2E7D32", "infos"},
}

local function state_of(player)
	local name = player:get_player_name()
	states[name] = states[name] or {site = "home", query = "", tip = 1}
	return states[name]
end

local function card(x, y, width, height, field, label, color)
	local area = ("%.2f,%.2f;%.2f,%.2f"):format(x, y, width, height)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function text(area, name, content, player, base)
	local size = math.floor((base or 16) * bc_core.text_scale(player))
	return ("hypertext[%.2f,%.2f;%.2f,%.2f;%s;"):format(
			area.x, area.y, area.width, area.height, name)
		.. minetest.formspec_escape(("<global color=#F5F7FA halign=center size=%d>"):format(size)
			.. content) .. "]"
end

local function heading(title)
	return "<style size=22 color=#FFD54F><b>" .. title .. "</b></style>\n\n"
end

local path = minetest.get_modpath("bc_phone")
local ui = {card = card, text = text}
local quiz = assert(loadfile(path .. "/apps/quiz.lua"))(ui)
local social = assert(loadfile(path .. "/apps/social.lua"))(ui, people)
local dating = assert(loadfile(path .. "/apps/dating.lua"))(ui)
local services = assert(loadfile(path .. "/apps/services.lua"))(ui)
local net = assert(loadfile(path .. "/apps/net.lua"))(ui,
	assert(loadfile(path .. "/net/init.lua"))(services.entries))

-- Opens the site of a public service, as on its computer.
function web.open_service(player, key)
	if not services.exists(key) then return false end
	local state = state_of(player)
	state.site, state.service = "services", key
	return true
end

-- Opens the MyBlock page of a villager, from their contact card.
function web.open_profile(player, id)
	local state = state_of(player)
	state.site, state.profile = "social", id
end

-- The name of the browser, one colour per letter.
local function logo()
	local colors = {"#42A5F5", "#EF5350", "#FFCA28", "#66BB6A"}
	local letters = {}
	local index = 0
	for letter in ("BlockWeb"):gmatch(".") do
		index = index + 1
		letters[index] = "<style size=24 color=" .. colors[(index - 1) % #colors + 1] .. "><b>"
			.. letter .. "</b></style>"
	end
	return table.concat(letters)
end

local function draw_home(player, area, wide)
	local form = text({x = area.x, y = area.y - 0.05, width = area.width, height = 0.85},
		"web_logo", logo(), player)
	local columns = wide and 2 or 1
	local rows = math.ceil(#sites / columns)
	local width = (area.width - (columns - 1) * 0.15) / columns
	local height = math.min(1, (area.height - 0.85) / rows - 0.1)
	for index, site in ipairs(sites) do
		local x = area.x + (index - 1) % columns * (width + 0.15)
		local y = area.y + 0.85 + math.floor((index - 1) / columns) * (height + 0.1)
		form = form .. card(x, y, width, height, "web_site_" .. site[1], site[2], site[3])
			.. ("image[%.2f,%.2f;%.2f,%.2f;bc_phone_app_%s.png]"):format(
				x + 0.08, y + 0.08, height - 0.16, height - 0.16, site[4])
	end
	return form
end

local function draw_results(player, state, area)
	local numbers = dictionary.search(player, state.query)
	if #numbers == 0 then
		return text(area, "web_empty", S("No page found. Try another word."), player)
	end
	local form = ""
	state.shown = {}
	local rows = math.floor(area.height / 0.9)
	for index = 1, math.min(rows, #numbers) do
		state.shown[index] = numbers[index]
		form = form .. card(area.x, area.y + (index - 1) * 0.9, area.width, 0.75,
			"web_result_" .. index, dictionary.entries[numbers[index]][1], "#31455F")
	end
	return form
end

local function draw_article(player, state, area)
	local entry = dictionary.entries[state.article]
	local form = ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
		area.x, area.y, area.width, area.height - 1)
	local top = area.y + 0.15
	if entry[3] then
		form = form .. ("image[%.2f,%.2f;1.4,1.4;%s]"):format(
			area.x + (area.width - 1.4) / 2, top, entry[3])
		top = top + 1.5
	end
	return form
		.. text({x = area.x + 0.15, y = top, width = area.width - 0.3,
			height = area.y + area.height - 1.1 - top}, "web_article",
			heading(entry[1]) .. entry[2], player)
		.. card(area.x, area.y + area.height - 0.85, (area.width - 0.15) / 2, 0.85,
			"web_random", S("Random page"), "#1565C0")
		.. card(area.x + (area.width + 0.15) / 2, area.y + area.height - 0.85,
			(area.width - 0.15) / 2, 0.85, "dictionary", S("A to Z"), "#31455F")
end

local function draw_news(player, area)
	local day = minetest.get_day_count and minetest.get_day_count() or 0
	local raining = blockcolor_city and blockcolor_city.weather == "rain"
	local lines = {
		S("Day @1, @2", day, bc_core.clock_text() or ""),
		raining and S("Weather: rain. Take shelter!")
			or minetest.get_timeofday and bc_core.is_night()
				and S("Weather: a clear night, look at the stars.")
			or S("Weather: sunny."),
	}
	local villagers = blockcolor_city and blockcolor_city.contacts
		and blockcolor_city.contacts() or {}
	if #villagers > 0 then
		lines[#lines + 1] = S("The village has @1 inhabitants.", #villagers)
		lines[#lines + 1] = S("Neighbour of the day: @1", villagers[day % #villagers + 1].name)
	end
	local word = dictionary.entries[day % #dictionary.entries + 1]
	lines[#lines + 1] = S("Word of the day: @1", word[1])
	return text(area, "web_news",
		heading(S("The village newspaper")) .. table.concat(lines, "\n\n"), player)
end

local function draw_tips(player, state, area)
	return ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
			area.x, area.y, area.width, area.height - 1)
		.. text({x = area.x + 0.2, y = area.y + 0.4, width = area.width - 0.4,
			height = area.height - 1.6}, "web_tip",
			heading(S("Did you know?")) .. tips[state.tip], player)
		.. card(area.x, area.y + area.height - 0.85, area.width, 0.85,
			"web_next_tip", S("Another one"), "#00695C")
end

function web.draw(formspec, player, wide)
	local state = state_of(player)
	local area = wide and {x = 3, y = 2.9, width = 11.6, height = 5.1}
		or {x = 0.45, y = 3.4, width = 5.5, height = 6.3}
	local address = "blockcolor.web"
	if state.site == "results" then
		address = address .. "/search"
	elseif state.site ~= "home" then
		address = address .. "/" .. (state.site == "article" and "wiki"
			or state.site == "services" and state.service or state.site)
	end
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,0.6;#ECEFF1]"):format(area.x, area.y - 1.75, area.width)
		.. ("hypertext[%.2f,%.2f;%.2f,0.55;web_address;%s]"):format(
			area.x + 0.15, area.y - 1.68, area.width - 0.3,
			minetest.formspec_escape("<global color=#263238 size=15>" .. address))
		.. "field_close_on_enter[web_search;false]"
		.. ("field[%.2f,%.2f;%.2f,0.7;web_search;;%s]"):format(
			area.x, area.y - 0.95, area.width - 1.25,
			minetest.formspec_escape(state.query))
		.. card(area.x + area.width - 1.15, area.y - 0.95, 1.15, 0.7,
			"web_go", S("Search"), "#1565C0")

	if state.site == "results" then
		formspec = formspec .. draw_results(player, state, area)
	elseif state.site == "article" then
		formspec = formspec .. draw_article(player, state, area)
	elseif state.site == "news" then
		formspec = formspec .. draw_news(player, area)
	elseif state.site == "tips" then
		formspec = formspec .. draw_tips(player, state, area)
	elseif state.site == "social" then
		formspec = formspec .. social.draw(player, state, area, wide)
	elseif state.site == "net" then
		formspec = formspec .. net.draw(player, state, area, wide)
	elseif state.site == "dating" then
		formspec = formspec .. dating.draw(player, state, area, wide)
	elseif state.site == "services" then
		formspec = formspec .. services.draw(player, state, area, wide)
	elseif state.site == "quiz" then
		formspec = formspec .. quiz.draw(player, state, area)
	else
		formspec = formspec .. draw_home(player, area, wide)
	end

	return formspec
		.. card(wide and 3 or 0.45, wide and 8.2 or 9.95, wide and 5.5 or 2.65,
			wide and 0.85 or 0.75, "web_home", S("Web home"), "#31455F")
		.. card(wide and 9.1 or 3.3, wide and 8.2 or 9.95, wide and 5.5 or 2.65,
			wide and 0.85 or 0.75, "main", S("Back to menu"), "#455A64")
end

local function random_article(state)
	state.site, state.article = "article", math.random(#dictionary.entries)
end

-- Returns true when the page must be redrawn.
function web.handle(player, fields)
	local state = state_of(player)
	if fields.web or fields.web_home then
		state.site, state.query = "home", ""
		return true
	end
	if fields.web_go or fields.key_enter_field == "web_search" then
		state.query = (fields.web_search or ""):sub(1, 40):match("^%s*(.-)%s*$")
		state.site = state.query == "" and "home" or "results"
		return true
	end
	if fields.web_site_wiki or fields.web_random then
		random_article(state)
		return true
	end
	if fields.web_site_news then
		state.site = "news"
		return true
	end
	if fields.web_site_tips or fields.web_next_tip then
		state.tip = fields.web_next_tip and state.tip % #tips + 1 or state.tip
		state.site = "tips"
		return true
	end
	if services.handle(state, fields) then
		return true
	end
	if fields.web_site_quiz then
		state.site = "quiz"
		return true
	end
	if fields.web_site_social then
		state.site, state.profile = "social", nil
		return true
	end
	if state.site == "social" and social.handle(player, state, fields) then
		return true
	end
	if fields.web_site_net then
		state.site = "net"
		return true
	end
	if state.site == "net" and net.handle(player, state, fields) then
		return true
	end
	if fields.web_site_dating then
		state.site = "dating"
		dating.reset(state)
		return true
	end
	if state.site == "dating" and dating.handle(player, state, fields) then
		return true
	end
	if state.site == "quiz" and quiz.handle(state, fields) then
		return true
	end
	for index, number in ipairs(state.shown or {}) do
		if fields["web_result_" .. index] then
			state.site, state.article = "article", number
			return true
		end
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	states[player:get_player_name()] = nil
end)

return web
