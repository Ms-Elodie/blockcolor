-- The phone of BlockColor: the home screen, its apps and their pages.

-- For Tooltip : First is name of button, Two is description

-- expose api
inventory_plus = {}
local S = minetest.get_translator("bc_phone")

-- The extra buttons other mods asked for, by player name.
inventory_plus.buttons = {}

-- The page shown first.
inventory_plus.default = "main"

-- The category tab of the home screen each player is on.
local home_pages = {}
minetest.register_on_leaveplayer(function(player)
	home_pages[player:get_player_name()] = nil
end)

local page_titles = {
	settings = S("Settings"),
	games = S("Games"),
	wallpaper = S("Wallpaper"),
	game_snake = "Snake",
	game_tetris = "Tetris",
	game_glouton = "Glouton",
	nodes = S("Build"),
	nodes2 = S("Build / page 2"),
	nodes3 = S("Build / page 3"),
	animals = S("Animals and villagers"),
	furnitures = S("Decorations"),
	furnitures2 = S("Decorations / page 2"),
	furnitures3 = S("Decorations / page 3"),
	vehicules = S("Vehicles"),
	road = S("Road"),
	planets = S("Planets"),
	mathmenu = S("Maths"),
	mathmenu2 = S("Maths / page 2"),
	lettermenu = S("Letters"),
	lettermenu2 = S("Letters / page 2"),
	lettermenu3 = S("Letters / page 3"),
}

local function cards(...)
	return {...}
end

local collection_pages = {
	nodes = {items = cards(
		{field = "blocks", icon = "blocks.png", label = "Blocks"},
		{field = "stairs", icon = "stairs.png", label = "Stairs"},
		{field = "slabs", icon = "slabs.png", label = "Slabs"},
		{field = "windows", icon = "windows.png", label = "Windows"},
		{field = "lights", icon = "lights.png", label = "Lights"},
		{field = "waters", icon = "waters.png", label = "Water"},
		{field = "doors", icon = "doors.png", label = "Doors"},
		{field = "carpets", icon = "carpets.png", label = "Carpets"},
		{field = "trapdoor", icon = "trapdoor.png", label = "Trapdoors"},
		{field = "fence", icon = "fence.png", label = "Fences"},
		{field = "cylinder", icon = "cylinder.png", label = "Cylinders"},
		{field = "triangle", icon = "triangle.png", label = "Triangles"}
	), next = "nodes2"},
	nodes2 = {items = cards(
		{field = "long", icon = "long.png", label = "Long triangles"},
		{field = "cone", icon = "cone.png", label = "Cones"},
		{field = "sphere", icon = "sphere.png", label = "Spheres"},
		{field = "outcorner", icon = "cornera.png", label = "Outer corners"},
		{field = "incorner", icon = "cornerb.png", label = "Inner corners"},
		{field = "arc", icon = "arc.png", label = "Arches"},
		{field = "inarc", icon = "arcin.png", label = "Inner arches"},
		{field = "outarc", icon = "arcout.png", label = "Outer arches"},
		{field = "fullpipe", icon = "fullpipe.png", label = "Full pipes"},
		{field = "fullpipeborder", icon = "fullpipeborder.png", label = "Pipe borders"},
		{field = "edge", icon = "edge.png", label = "Edges"}
	), previous = "nodes", next = "nodes3"},
	nodes3 = {items = cards(
		{field = "edgecorner", icon = "edgecorner.png", label = "Edge corners"}
	), previous = "nodes2"},
	furnitures = {items = cards(
		{field = "chair", icon = "chair.png", label = "Chair"},
		{field = "sofas", icon = "sofas.png", label = "Armchair"},
		{field = "table", icon = "table.png", label = "Table"},
		{field = "signs", icon = "signs.png", label = "Signs"},
		{field = "beds", icon = "beds.png", label = "Beds"},
		{field = "flowers", icon = "flowers.png", label = "Flowers"},
		{field = "flags", icon = "flag.png", label = "Flags"},
		{field = "computers", icon = "computer.png", label = "Computers"},
		{field = "desks", icon = "desk.png", label = "Desks"},
		{field = "bench", icon = "bench.png", label = "Benches"},
		{field = "armoire", icon = "armoire.png", label = "Cabinets"},
		{field = "frigo", icon = "frigo.png", label = "Fridges"}
	), next = "furnitures2"},
	furnitures2 = {items = cards(
		{field = "fbtrap", icon = "fbtrap.png", label = "Factory traps"},
		{field = "fbstair", icon = "fbstair.png", label = "Factory stairs"},
		{field = "fbladder", icon = "fbladder.png", label = "Factory ladders"},
		{field = "cgherse", icon = "cgherse.png", label = "Castle portcullises"},
		{field = "cgborder", icon = "cgborder.png", label = "Castle borders"},
		{field = "cgdoor", icon = "cgdoor.png", label = "Castle doors"},
		{field = "torch", icon = "torch.png", label = "Torches"},
		{field = "shieldcross", icon = "invcross.png", label = "Cross shields"},
		{field = "shieldslash", icon = "invslash.png", label = "Slashed shields"},
		{field = "shieldchevron", icon = "invchevron.png", label = "Chevron shields"},
		{field = "trampoline", icon = "trampo.png", label = "Trampolines"},
		{field = "beacon", icon = "beaconon.png", label = "Beacons"}
	), previous = "furnitures", next = "furnitures3"},
	furnitures3 = {items = cards(
		{field = "beaconoff", icon = "beaconoff.png", label = "Inactive beacons"}
	), previous = "furnitures2"},
	lettermenu = {items = cards(
		{field = "lettera", icon = "a.png", label = "A"},
		{field = "letterb", icon = "b.png", label = "B"},
		{field = "letterc", icon = "c.png", label = "C"},
		{field = "letterd", icon = "d.png", label = "D"},
		{field = "lettere", icon = "e.png", label = "E"},
		{field = "letterf", icon = "f.png", label = "F"},
		{field = "letterg", icon = "g.png", label = "G"},
		{field = "letterh", icon = "h.png", label = "H"},
		{field = "letteri", icon = "i.png", label = "I"},
		{field = "letterj", icon = "j.png", label = "J"},
		{field = "letterk", icon = "k.png", label = "K"},
		{field = "letterl", icon = "l.png", label = "L"}
	), next = "lettermenu2"},
	lettermenu2 = {items = cards(
		{field = "letterm", icon = "m.png", label = "M"},
		{field = "lettern", icon = "n.png", label = "N"},
		{field = "lettero", icon = "o.png", label = "O"},
		{field = "letterp", icon = "p.png", label = "P"},
		{field = "letterq", icon = "q.png", label = "Q"},
		{field = "letterr", icon = "r.png", label = "R"},
		{field = "letters", icon = "s.png", label = "S"},
		{field = "lettert", icon = "t.png", label = "T"},
		{field = "letteru", icon = "u.png", label = "U"},
		{field = "letterv", icon = "v.png", label = "V"},
		{field = "letterw", icon = "w.png", label = "W"},
		{field = "letterx", icon = "x.png", label = "X"}
	), previous = "lettermenu", next = "lettermenu3"},
	lettermenu3 = {items = cards(
		{field = "lettery", icon = "y.png", label = "Y"},
		{field = "letterz", icon = "z.png", label = "Z"}
	), previous = "lettermenu2"},
	mathmenu = {items = cards(
		{field = "math0", icon = "0.png", label = "0"},
		{field = "math1", icon = "1.png", label = "1"},
		{field = "math2", icon = "2.png", label = "2"},
		{field = "math3", icon = "3.png", label = "3"},
		{field = "math4", icon = "4.png", label = "4"},
		{field = "math5", icon = "5.png", label = "5"},
		{field = "math6", icon = "6.png", label = "6"},
		{field = "math7", icon = "7.png", label = "7"},
		{field = "math8", icon = "8.png", label = "8"},
		{field = "math9", icon = "9.png", label = "9"},
		{field = "mathegale", icon = "egale.png", label = "Equal"},
		{field = "mathinferieure", icon = "inferieure.png", label = "Less"}
	), next = "mathmenu2"},
	mathmenu2 = {items = cards(
		{field = "mathsuperieure", icon = "superieure.png", label = "Greater"},
		{field = "mathdiviser", icon = "diviser.png", label = "Divide"},
		{field = "mathplus", icon = "plus.png", label = "Plus"},
		{field = "mathmoins", icon = "moins.png", label = "Minus"},
		{field = "mathmultiplier", icon = "multiplier.png", label = "Multiply"},
		{field = "mathvirgule", icon = "virgule.png", label = "Comma"}
	), previous = "mathmenu"},
}

local vehicle_cards = cards(
	{field = "cars", icon = "cars.png", label = "Car"},
	{field = "surfboard", icon = "surfboard.png", label = "Surfboard"},
	{field = "airboat", icon = "airboat_airboat_inv.png", label = "Airboat"},
	{field = "spaceship", icon = "spaceship_spaceship_inv.png", label = "Spaceship"},
	{field = "hovercraft", icon = "hovercraft_inv.png", label = "Hovercraft"},
	{field = "hotairballoon", icon = "hotair_inv.png",
		label = "Balloon", tooltip = "Hot Air Balloon"},
	{field = "carts", icon = "cart.png", label = "Cart"},
	{field = "rails", icon = "carts_rail_straight_pwr.png", label = "Rail"},
	{field = "services", icon = "driftcar_police.png", label = "Services",
		tooltip = "Police, ambulance, fire truck, taxi and post"},
	{field = "scooter", icon = "driftcar_scooter.png^driftcar_scooter_paint.png", label = "Scooter"}
)

-- The road kit, registered by bc_city.
local road_cards = cards(
	{field = "bc_city_road", icon = "bc_city_road.png", label = "Road"},
	{field = "bc_city_road_line", icon = "bc_city_road_line.png",
		label = "Center line", tooltip = "Road with center line"},
	{field = "bc_city_road_crosswalk", icon = "bc_city_crosswalk.png",
		label = "Crossing", tooltip = "Pedestrian crossing"},
	{field = "bc_city_sidewalk", icon = "bc_city_sidewalk.png", label = "Sidewalk"},
	{field = "bc_city_traffic_light", icon = "bc_city_light_red.png",
		label = "Traffic light"},
	{field = "bc_city_road_stop", icon = "bc_city_stop.png",
		label = "Stop sign"},
	{field = "bc_city_road_slow", icon = "bc_city_slow.png",
		label = "Limit 30", tooltip = "Speed limit 30"},
	{field = "bc_city_road_arrow", icon = "bc_city_arrow.png",
		label = "Arrow", tooltip = "Direction arrow"},
	{field = "bc_city_road_barrier", icon = "bc_city_barrier.png",
		label = "Barrier", tooltip = "Road barrier"},
	{field = "bc_city_road_start", icon = "bc_city_start.png",
		label = "Start", tooltip = "Vehicle starting point"}
)

-- Fields of the cards which fill the inventory with a collection.
local card_fields = {}
for _, cards_list in ipairs({vehicle_cards, road_cards}) do
	for _, card in ipairs(cards_list) do
		card_fields[#card_fields + 1] = card.field
	end
end
for _, page in pairs(collection_pages) do
	for _, card in ipairs(page.items) do
		card_fields[#card_fields + 1] = card.field
	end
end

local settings_menu = dofile(minetest.get_modpath("bc_phone") .. "/apps/settings.lua")
local games_menu = dofile(minetest.get_modpath("bc_phone") .. "/apps/games.lua")
local path = minetest.get_modpath("bc_phone")
local undo = dofile(path .. "/builder/undo.lua")
local messages_menu
local brush = assert(loadfile(path .. "/builder/brush.lua"))(undo, function(player, name)
	messages_menu.painted(player, name)
end)
local palette_menu = assert(loadfile(path .. "/builder/palette.lua"))(brush.colors, undo)
messages_menu = assert(loadfile(path .. "/apps/messages.lua"))(palette_menu.hold)
local gps_menu = dofile(path .. "/apps/gps.lua")
local plans_menu = assert(loadfile(path .. "/builder/plans.lua"))(palette_menu.hold)
local contacts_menu = dofile(path .. "/apps/contacts.lua")
local calculator_menu = dofile(path .. "/apps/calculator.lua")
local dictionary_menu = dofile(path .. "/apps/dictionary.lua")
local creator_menu = dofile(path .. "/apps/creator.lua")
local dance_menu = dofile(path .. "/apps/dance.lua")
local sprays_menu = assert(loadfile(path .. "/builder/sprays.lua"))(
	brush.colors, brush.tints, undo, palette_menu.hold)

-- Pages whose buttons only redraw themselves.
local app_menus = {gps = gps_menu, messages = messages_menu, plans = plans_menu,
	contacts = contacts_menu, calculator = calculator_menu,
	mayor = dofile(path .. "/apps/mayor.lua"),
	dictionary = dictionary_menu, animals = creator_menu,
	web = assert(loadfile(path .. "/apps/web.lua"))(dictionary_menu, contacts_menu),
	dances = dance_menu, sprays = sprays_menu,
	piano = dofile(path .. "/apps/piano.lua"),
	infos = dofile(path .. "/apps/infos.lua")}
if minetest.get_modpath("bc_home") then
	app_menus.myhome = dofile(path .. "/apps/home.lua")
end

-- Extra button above the cards of a collection.
local header_buttons = {
	mathmenu = {"calculator", S("Calculator")},
	mathmenu2 = {"calculator", S("Calculator")},
	lettermenu = {"dictionary", S("Dictionary")},
	lettermenu2 = {"dictionary", S("Dictionary")},
	lettermenu3 = {"dictionary", S("Dictionary")},
}

page_titles.palette = S("Palette")
page_titles.gps = S("GPS")
page_titles.messages = S("Messages")
page_titles.mayor = S("Name and answers")
page_titles.plans = S("Plans")
page_titles.contacts = S("Contacts")
page_titles.calculator = S("Calculator")
page_titles.dictionary = S("Dictionary")
page_titles.web = S("Internet")
page_titles.dances = S("Dances")
page_titles.sprays = S("Sprays")
page_titles.piano = S("Piano")
page_titles.infos = S("Infos")
page_titles.myhome = S("My home")

-- Grid of items, three per row (six in landscape), followed by the bottom toolbar.
-- With a header, the grid starts lower to leave room for it.
local function draw_items(formspec, player, items, previous, next_page, wide, header)
	local grid = wide
		and {columns = 6, x = 0.925, y = 1.55, step_x = 2.65, step_y = 3.05,
			width = 2.5, height = 2.85, image_x = 0.5, image_y = 0.2,
			image = "1.5,1.5", caption = 1.85}
		or {columns = 3, x = 0.45, y = 1.6, step_x = 1.87, step_y = 2.05,
			width = 1.75, height = 1.95, image_x = 0.32, image_y = 0.08,
			image = "1.1,1", caption = 1.12}
	if header and wide then
		grid.y, grid.step_y, grid.height = 2.25, 2.85, 2.65
	elseif header then
		grid.y, grid.step_y, grid.height = 2.4, 1.85, 1.75
	end
	for index, card in ipairs(items) do
		local x = grid.x + ((index - 1) % grid.columns) * grid.step_x
		local y = grid.y + math.floor((index - 1) / grid.columns) * grid.step_y
		local field = minetest.formspec_escape(card.field)
		formspec = formspec
			.. "box[" .. x .. "," .. y .. ";" .. grid.width .. "," .. grid.height .. ";#26364C]"
			.. "image_button[" .. (x + grid.image_x) .. "," .. (y + grid.image_y)
			.. ";" .. grid.image .. ";" .. minetest.formspec_escape(card.icon)
			.. ";" .. field .. ";]"
			.. bc_core.gui_caption(x - 0.05, y + grid.caption, grid.width + 0.1, 0.8,
				"caption_" .. index, S(card.label), player)
			.. "tooltip[" .. field .. ";"
			.. minetest.formspec_escape(S(card.tooltip or card.label)) .. "]"
	end

	local bar = wide
		and {box = "5.3,8;7,1.2", y = 8.1, size = "1,1",
			main = 5.5, rotate = 6.9, none = 8.3, previous = 9.9, next = 11.1}
		or {box = "0.4,9.95;5.6,0.8", y = 10, size = "0.7,0.7",
			main = 0.5, rotate = 1.4, none = 2.3, previous = 4.3, next = 5.2}
	local function at(name)
		return "[" .. bar[name] .. "," .. bar.y .. ";" .. bar.size .. ";"
	end

	formspec = formspec
		.. "box[" .. bar.box .. ";#1B2738]"
		.. "image_button" .. at("main") .. "gauche.png;main;]"
		.. "tooltip[main;" .. minetest.formspec_escape(S("Back to Menu")) .. "]"
		.. "image_button_exit" .. at("rotate") .. "rotate.png;rotate;]"
		.. "tooltip[rotate;" .. minetest.formspec_escape(S("Rotate")) .. "]"
		.. "image_button_exit" .. at("none") .. "nones.png;none;]"
		.. "tooltip[none;" .. minetest.formspec_escape(S("None")) .. "]"

	if previous then
		formspec = formspec
			.. "image_button" .. at("previous") .. "gauche.png;" .. previous .. ";]"
	end
	if next_page then
		formspec = formspec
			.. "image_button" .. at("next") .. "droite.png;" .. next_page .. ";]"
	end
	return formspec
end

local road_color_names = {
	white = S("White"), black = S("Black"), red = S("Red"), orange = S("Orange"),
	yellow = S("Yellow"), pink = S("Pink"), green = S("Green"), blue = S("Blue"),
}

-- The road kit, with the colour of its blocks chosen above the cards.
local function draw_road(formspec, player, wide)
	local chosen = player:get_attribute("blockcolor:road_color")
	if not brush.tints[chosen] then chosen = nil end

	local shown = {}
	for index, card in ipairs(road_cards) do
		local name = card.field:gsub("^bc_city_", "bc_city:")
		if chosen then name = "bc_city:" .. chosen .. "_" .. name:sub(9) end
		local def = chosen and minetest.registered_items[name]
		local icon = def and (def.inventory_image ~= "" and def.inventory_image
			or def.tiles and def.tiles[1])
		shown[index] = {field = card.field, label = card.label, tooltip = card.tooltip,
			icon = icon or card.icon}
	end
	formspec = draw_items(formspec, player, shown, nil, nil, wide, true)
	local back = wide and "9.5,8.15;2.65,0.9" or "3.2,10;2.7,0.7"
	formspec = formspec .. "box[" .. back .. ";#455A64]"
		.. "button[" .. back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"

	local x, y, step, width, height = 0.4, 1.55, 0.63, 0.55, 0.65
	if wide then
		x, y, step, width, height = 0.925, 1.4, 1.755, 1.6, 0.65
	end
	for index = 0, #brush.colors do
		local color = brush.colors[index]
		local left = x + index * step
		local field = "roadcolor_" .. (color or "normal")
		local area = left .. "," .. y .. ";" .. width .. "," .. height
		if color == chosen then
			formspec = formspec .. "box[" .. (left - 0.05) .. "," .. (y - 0.05) .. ";"
				.. (width + 0.1) .. "," .. (height + 0.1) .. ";" .. bc_core.gui_accent_color .. "]"
		end
		if color then
			-- A box without alpha is drawn see-through, which dulls the colour.
			formspec = formspec .. "box[" .. area .. ";" .. brush.tints[color] .. "FF]"
		end
		formspec = formspec
			.. "style[" .. field .. ";border=false]"
			.. "image_button[" .. area .. ";"
			.. (color and "blank.png" or "bc_city_road_line.png") .. ";" .. field .. ";]"
			.. "tooltip[" .. field .. ";"
			.. minetest.formspec_escape(color and road_color_names[color] or S("Normal")) .. "]"
	end
	return formspec
end

local wallpaper_names = {
	night = S("Night blue"), black = S("Black"), ocean = S("Ocean"), sunset = S("Sunset"),
	forest = S("Forest"), space = S("Space"), candy = S("Candy"), blocks = S("Blocks"),
	os = "BlockColor OS",
}

-- Miniatures of the screen, five per row; the chosen one is framed.
local function draw_wallpapers(formspec, player, wide)
	local current = bc_core.get_wallpaper(player)
	local width, height, x0, step_x, step_y = 1, 1.81, 0.38, 1.16, 3
	if wide then
		width, height, x0, step_x, step_y = 3, 1.69, 0.7, 3.3, 2.85
	end
	for index, id in ipairs(bc_core.wallpapers) do
		local x = x0 + ((index - 1) % 5) * step_x
		local y = 1.8 + math.floor((index - 1) / 5) * step_y
		local field = "wallpaper_" .. id
		if id == current then
			formspec = formspec .. "box[" .. (x - 0.08) .. "," .. (y - 0.08)
				.. ";" .. (width + 0.16) .. "," .. (height + 0.16) .. ";"
				.. bc_core.gui_accent_color .. "]"
		end
		formspec = formspec
			.. "style[" .. field .. ";border=false]"
			.. "image_button[" .. x .. "," .. y .. ";" .. width .. "," .. height .. ";"
			.. bc_core.wallpaper_texture(id, wide)
			.. ";" .. field .. ";]"
			.. bc_core.gui_caption(x - 0.08, y + height + 0.13, width + 0.16, 0.8,
				"caption_" .. index, wallpaper_names[id], player)
	end
	local back = wide and "2.7,8.2;5.8,0.85" or "0.45,9.4;5.5,0.75"
	local landscape = wide and "9.1,8.2;5.8,0.85" or "0.45,8.35;5.5,0.75"
	-- Forces the landscape screen, to try it without a touch device.
	local mode = player:get_attribute("blockcolor:landscape") == "on"
		and S("Full screen landscape: On") or S("Full screen landscape: Auto")
	return formspec
		.. "box[" .. landscape .. ";#31455F]"
		.. "button[" .. landscape .. ";landscape_toggle;"
		.. minetest.formspec_escape(mode) .. "]"
		.. "box[" .. back .. ";#455A64]"
		.. "button[" .. back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"
end

function inventory_plus.register_button(player, name, label)
	local player_name = player:get_player_name()
	local buttons = inventory_plus.buttons[player_name] or {}
	inventory_plus.buttons[player_name] = buttons
	buttons[name] = label
end

local redraw
local lock = assert(loadfile(path .. "/apps/lock.lua"))(function(player) redraw(player) end)

-- The page the phone showed before a computer was used, by player name.
local computer_sessions = {}

function inventory_plus.set_inventory_formspec(player, formspec)
	if not formspec then
		return
	end
	formspec = lock.decorate(player, formspec)
	-- Boxes without an opacity are drawn half transparent, letting the
	-- wallpaper show through the buttons and cards.
	formspec = formspec:gsub("(box%[[^%]]-;#%x%x%x%x%x%x)%]", "%1FF]")
	if minetest.settings:get_bool("creative_mode") then
		-- the creative inventory sets its own formspec just after joining
		minetest.after(0.01, function()
			player:set_inventory_formspec(formspec)
		end)
	else
		player:set_inventory_formspec(formspec)
	end
	-- A computer is a window of its own, which the inventory does not update.
	local name = player:get_player_name()
	if computer_sessions[name] then
		minetest.show_formspec(name, "", formspec)
	end
end

-- The page shown in each player's inventory, and the screen it was drawn for.
local screens = {}

local function layout_key(player)
	local layout = bc_core.phone_layout(player)
	return layout and ("%.1fx%.1f"):format(layout.width, layout.height) or "phone"
end

function inventory_plus.remember_screen(player, page)
	screens[player:get_player_name()] =
		{page = page, layout = layout_key(player), clock = bc_core.clock_text()}
end

local function show_page(player, page)
	if page == "village" then
		inventory_plus.open_city_menu(player)
	else
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, page))
	end
end

function redraw(player)
	local screen = screens[player:get_player_name()]
	if screen then show_page(player, screen.page) end
end

-- A computer shows the phone in landscape, until its window is closed. The one
-- of a public service opens its web site.
function inventory_plus.open_computer(player, service)
	local name = player:get_player_name()
	local screen = screens[name]
	computer_sessions[name] = computer_sessions[name]
		or screen and screen.page or inventory_plus.default
	bc_core.computer_screens[name] = service or true
	local site = service and app_menus.web.open_service(player, service)
	show_page(player, site and "web" or "main")
end

function inventory_plus.close_computer(player)
	local name = player:get_player_name()
	local page = computer_sessions[name]
	if not page then return false end
	computer_sessions[name] = nil
	bc_core.computer_screens[name] = nil
	show_page(player, page)
	return true
end
messages_menu.register(function(player)
	local screen = screens[player:get_player_name()]
	if screen and (screen.page == "main" or screen.page == "messages") then
		redraw(player)
	end
end)
plans_menu.register(function(player)
	local screen = screens[player:get_player_name()]
	if screen and screen.page == "plans" then redraw(player) end
end)
contacts_menu.register(function(player)
	local screen = screens[player:get_player_name()]
	if screen and screen.page == "contacts" then redraw(player) end
end)

-- The window information arrives after the player joins and changes when the
-- device is rotated, so redraw the page when it no longer fits.
local screen_timer = 0
minetest.register_globalstep(function(dtime)
	screen_timer = screen_timer + dtime
	if screen_timer < 1 then return end
	screen_timer = 0
	for name, screen in pairs(screens) do
		local player = minetest.get_player_by_name(name)
		-- Only the home screen follows the clock: redrawing the other pages
		-- every half hour would lose their scroll position.
		-- Redrawing replays a waiting animation, so the clock is only updated
		-- then while keys are pressed: the phone is certainly shut.
		local shut = player and (not lock.pending(player) or player.get_player_control
			and (player:get_player_control().up or player:get_player_control().down
				or player:get_player_control().left or player:get_player_control().right
				or player:get_player_control().jump))
		if player and (screen.layout ~= layout_key(player)
				or shut and screen.page == "main" and screen.clock ~= bc_core.clock_text()) then
			redraw(player)
		end
	end
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	screens[name], computer_sessions[name], bc_core.computer_screens[name] = nil, nil, nil
end)

local draw_page

function inventory_plus.get_formspec(player, page)
	if not player then
		return
	end

	inventory_plus.remember_screen(player, page)

	if page == "character" and character_creator and character_creator.get_formspec then
		return character_creator.get_formspec(player)
	end

	local formspec = draw_page(player, page)
	return formspec and formspec .. bc_core.gui_phone_end(player)
end

function draw_page(player, page)

	local wide = bc_core.phone_layout(player) ~= nil
	local title = page ~= "main" and page_titles[page] or nil
	local home = page == "main"
	local formspec = bc_core.gui_phone(title, home and "close" or "main", home, player)
	if page == "wallpaper" then
		return draw_wallpapers(formspec, player, wide)
	end
	local collection = collection_pages[page]
	if collection then
		local header = header_buttons[page]
		if header then
			local area = wide and "6.05,1.35;5.5,0.75" or "0.45,1.5;5.5,0.75"
			formspec = formspec .. "box[" .. area .. ";#EF6C00]"
				.. "button[" .. area .. ";" .. header[1] .. ";"
				.. minetest.formspec_escape(header[2]) .. "]"
		end
		return draw_items(formspec, player, collection.items, collection.previous,
			collection.next, wide, header)
	end
	if page == "settings" then
		return settings_menu.draw(formspec, player, wide)
	end
	if page == "palette" then
		return palette_menu.draw(formspec, player, wide)
	end
	if app_menus[page] then
		return app_menus[page].draw(formspec, player, wide)
	end

	-- nodes page
	if page == "nodes" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;blocks.png;blocks;]"
 .. "tooltip[blocks;Block]"

 .. "image_button_exit[1,0.5;1,1;stairs.png;stairs;]"
 .. "tooltip[stairs;Stair]"

 .. "image_button_exit[2,0.5;1,1;slabs.png;slabs;]"
 .. "tooltip[slabs;Slab]"

 .. "image_button_exit[3,0.5;1,1;windows.png;windows;]"
 .. "tooltip[windows;Window]"

 .. "image_button_exit[4,0.5;1,1;lights.png;lights;]"
 .. "tooltip[lights;Light]"

 .. "image_button_exit[5,0.5;1,1;waters.png;waters;]"
 .. "tooltip[waters;Water]"

 .. "image_button_exit[6,0.5;1,1;doors.png;doors;] "
 .. "tooltip[doors;Door]"

 .. "image_button_exit[7,0.5;1,1;carpets.png;carpets;]"
 .. "tooltip[carpets;Carpet]"

 .. "image_button_exit[0,2.5;1,1;trapdoor.png;trapdoor;]"
 .. "tooltip[trapdoor;Trapdoor]"

 .. "image_button_exit[1,2.5;1,1;fence.png;fence;]"
 .. "tooltip[fence;Fence]"

 .. "image_button_exit[2,2.5;1,1;cylinder.png;cylinder;]"
 .. "tooltip[cylinder;Cylinder]"

 .. "image_button_exit[3,2.5;1,1;triangle.png;triangle;]"
 .. "tooltip[triangle;Triangle]"

 .. "image_button_exit[4,2.5;1,1;long.png;long;]"
 .. "tooltip[long;Long Triangle]"

 .. "image_button_exit[5,2.5;1,1;cone.png;cone;]"
 .. "tooltip[cone;Cone]"

 .. "image_button_exit[6,2.5;1,1;sphere.png;sphere;]"
 .. "tooltip[sphere;Sphere]"

 .. "image_button_exit[7,2.5;1,1;cornera.png;outcorner;]"
 .. "tooltip[outcorner;Out Corner]"

 .. "image_button_exit[0,4.5;1,1;cornerb.png;incorner;]"
 .. "tooltip[incorner;In Corner]"

 .. "image_button_exit[1,4.5;1,1;arc.png;arc;]"
 .. "tooltip[arc;Arc]"

 .. "image_button_exit[2,4.5;1,1;arcin.png;inarc;]"
 .. "tooltip[inarc;In Arc]"

 .. "image_button_exit[3,4.5;1,1;arcout.png;outarc;]"
 .. "tooltip[outarc;Out Arc]"

 .. "image_button_exit[4,4.5;1,1;fullpipe.png;fullpipe;]"
 .. "tooltip[fullpipe;Fullpipe]"

 .. "image_button_exit[5,4.5;1,1;fullpipeborder.png;fullpipeborder;]"
 .. "tooltip[fullpipeborder;Fullpipe Border]"

 .. "image_button_exit[6,4.5;1,1;edge.png;edge;]"
 .. "tooltip[edge;Edge]"

 .. "image_button[7,4.5;1,1;droite.png;nodes2;]"
 .. "tooltip[nodes2;Nodes Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"


.. ""

	end

-- nodes page2

	if page == "nodes2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;edgecorner.png;edgecorner;]"
 .. "tooltip[edgecorner;Edge corner]"

.. "image_button[0,6.5;1,1;gauche.png;nodes;]"
.. "tooltip[nodes;Nodes Page 1]"

.. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
.. "tooltip[rotate;Rotate]"

.. "image_button_exit[2,6.5;1,1;nones.png;none;]"
.. "tooltip[none;None]"

.. ""

	end

-- furnitures page

if page == "furnitures" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. "image_button_exit[0,0.5;1,1;chair.png;chair;]"
.. "tooltip[chair;Chair]"

.. "image_button_exit[1,0.5;1,1;sofas.png;sofas;]"
.. "tooltip[sofas;Armchair]"

.. "image_button_exit[2,0.5;1,1;table.png;table;]"
.. "tooltip[table;Table]"

.. "image_button_exit[3,0.5;1,1;signs.png;signs;]"
.. "tooltip[signs;Sign]"

.. "image_button_exit[4,0.5;1,1;beds.png;beds;]"
.. "tooltip[beds;Bed]"

.. "image_button_exit[5,0.5;1,1;flowers.png;flowers;]"
.. "tooltip[flowers;Flower]"

.. "image_button_exit[6,0.5;1,1;flag.png;flags;]"
.. "tooltip[flags;Flag]"

.. "image_button_exit[7,0.5;1,1;computer.png;computers;]"
.. "tooltip[computers;Computer]"

.. "image_button_exit[0,2.5;1,1;desk.png;desks;]"
.. "tooltip[desks;Desk]"

.. "image_button_exit[1,2.5;1,1;bench.png;bench;]"
.. "tooltip[bench;Bench]"

.. "image_button_exit[2,2.5;1,1;armoire.png;armoire;]"
.. "tooltip[armoire;Cabinet]"

.. "image_button_exit[3,2.5;1,1;frigo.png;frigo;]"
.. "tooltip[frigo;Fridge]"

.. "image_button_exit[4,2.5;1,1;fbtrap.png;fbtrap;]"
.. "tooltip[fbtrap;Strap]"

.. "image_button_exit[5,2.5;1,1;fbstair.png;fbstair;]"
.. "tooltip[fbstair;Stair]"

.. "image_button_exit[6,2.5;1,1;fbladder.png;fbladder;]"
.. "tooltip[fbladder;Ladder]"

.. "image_button_exit[7,2.5;1,1;cgherse.png;cgherse;]"
.. "tooltip[cgherse;Cg Harrow]"

.. "image_button_exit[0,4.5;1,1;cgborder.png;cgborder;]"
.. "tooltip[cgborder;Cg Border]"

.. "image_button_exit[1,4.5;1,1;cgdoor.png;cgdoor;]"
.. "tooltip[cgdoor;Cg Door]"

.. "image_button_exit[2,4.5;1,1;torch.png;torch;]"
.. "tooltip[torch;Torch]"

.. "image_button_exit[3,4.5;1,1;invcross.png;shieldcross;]"
.. "tooltip[shieldcross;Shield cross]"

.. "image_button_exit[4,4.5;1,1;invslash.png;shieldslash;]"
.. "tooltip[shieldslash;Shield slash]"

.. "image_button_exit[5,4.5;1,1;invchevron.png;shieldchevron;]"
.. "tooltip[shieldchevron;Shield chevron]"

.."image_button_exit[6,4.5;1,1;trampo.png;trampoline;]"
.. "tooltip[trampoline;Trampoline]"

.. "image_button[7,4.5;1,1;droite.png;furnitures2;]"
.. "tooltip[furnitures2;Furnitures Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"
 .. ""

	end

-- furnitures page2

	if page == "furnitures2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. "image_button_exit[0,0.5;1,1;beaconon.png;beacon;]"
.. "tooltip[beacon;Beacon]"

.. "image_button_exit[1,0.5;1,1;beaconoff.png;beaconoff;]"
.. "tooltip[beaconoff;Beacon Off]"

.. "image_button[0,6.5;1,1;gauche.png;furnitures;]"
.. "tooltip[furnitures;Furnitures Page1]"

.. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
.. "tooltip[rotate;Rotate]"

.. "image_button_exit[2,6.5;1,1;nones.png;none;]"
.. "tooltip[none;None]"

.. ""

	end

if page == "road" then
	return draw_road(formspec, player, wide)
end

-- Cars

	if page == "vehicules" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		formspec = draw_items(formspec, player, vehicle_cards, nil, nil, wide)

	end

if page == "planets" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. ""

	end

	-- letters page
	if page == "mathmenu" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;0.png;math0;]"
 .. "tooltip[math0;0]"

 .. "image_button_exit[1,0.5;1,1;1.png;math1;]"
 .. "tooltip[math1;1]"

 .. "image_button_exit[2,0.5;1,1;2.png;math2;]"
 .. "tooltip[math2;2]"

 .. "image_button_exit[3,0.5;1,1;3.png;math3;]"
 .. "tooltip[math3;3]"

 .. "image_button_exit[4,0.5;1,1;4.png;math4;]"
 .. "tooltip[math4;4]"

 .. "image_button_exit[5,0.5;1,1;5.png;math5;]"
 .. "tooltip[math5;5]"

 .. "image_button_exit[6,0.5;1,1;6.png;math6;]"
 .. "tooltip[math6;6]"

 .. "image_button_exit[7,0.5;1,1;7.png;math7;]"
 .. "tooltip[math7;7]"

 .. "image_button_exit[0,2.5;1,1;8.png;math8;]"
 .. "tooltip[math8;8]"

 .. "image_button_exit[1,2.5;1,1;9.png;math9;]"
 .. "tooltip[math9;9]"

 .. "image_button_exit[2,2.5;1,1;egale.png;mathegale;]"
 .. "tooltip[mathegale;Equal to]"

 .. "image_button_exit[3,2.5;1,1;inferieure.png;mathinferieure;]"
 .. "tooltip[mathinferieure;Less than]"

 .. "image_button_exit[4,2.5;1,1;superieure.png;mathsuperieure;]"
 .. "tooltip[mathsuperieure;Greater than]"

 .. "image_button_exit[5,2.5;1,1;diviser.png;mathdiviser;]"
 .. "tooltip[mathdiviser;Divide]"

 .. "image_button_exit[6,2.5;1,1;plus.png;mathplus;]"
 .. "tooltip[mathplus;Plus]"

 .. "image_button_exit[7,2.5;1,1;moins.png;mathmoins;]"
 .. "tooltip[mathmoins;Minus]"

 .. "image_button_exit[0,4.5;1,1;multiplier.png;mathmultiplier;]"
 .. "tooltip[mathmultiplier;Multiply]"

 .. "image_button_exit[1,4.5;1,1;virgule.png;mathvirgule;]"
 .. "tooltip[mathvirgule;Comma]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- letters page
	if page == "lettermenu" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;a.png;lettera;]"
 .. "tooltip[lettera;A]"

 .. "image_button_exit[1,0.5;1,1;b.png;letterb;]"
 .. "tooltip[letterb;B]"

 .. "image_button_exit[2,0.5;1,1;c.png;letterc;]"
 .. "tooltip[letterc;C]"

 .. "image_button_exit[3,0.5;1,1;d.png;letterd;]"
 .. "tooltip[letterd;D]"

 .. "image_button_exit[4,0.5;1,1;e.png;lettere;]"
 .. "tooltip[lettere;E]"

 .. "image_button_exit[5,0.5;1,1;f.png;letterf;]"
 .. "tooltip[letterf;F]"

 .. "image_button_exit[6,0.5;1,1;g.png;letterg;]"
 .. "tooltip[letterg;G]"

 .. "image_button_exit[7,0.5;1,1;h.png;letterh;]"
 .. "tooltip[letterh;H]"

 .. "image_button_exit[0,2.5;1,1;i.png;letteri;]"
 .. "tooltip[letteri;I]"

 .. "image_button_exit[1,2.5;1,1;j.png;letterj;]"
 .. "tooltip[letterj;J]"

 .. "image_button_exit[2,2.5;1,1;k.png;letterk;]"
 .. "tooltip[letterk;K]"

 .. "image_button_exit[3,2.5;1,1;l.png;letterl;]"
 .. "tooltip[letterl;L]"

 .. "image_button_exit[4,2.5;1,1;m.png;letterm;]"
 .. "tooltip[letterm;M]"

 .. "image_button_exit[5,2.5;1,1;n.png;lettern;]"
 .. "tooltip[lettern;N]"

 .. "image_button_exit[6,2.5;1,1;o.png;lettero;]"
 .. "tooltip[lettero;O]"

 .. "image_button_exit[7,2.5;1,1;p.png;letterp;]"
 .. "tooltip[letterp;P]"

 .. "image_button_exit[0,4.5;1,1;q.png;letterq;]"
 .. "tooltip[letterq;Q]"

 .. "image_button_exit[1,4.5;1,1;r.png;letterr;]"
 .. "tooltip[letterr;R]"

 .. "image_button_exit[2,4.5;1,1;s.png;letters;]"
 .. "tooltip[letters;S]"

 .. "image_button_exit[3,4.5;1,1;t.png;lettert;]"
 .. "tooltip[lettert;T]"

 .. "image_button_exit[4,4.5;1,1;u.png;letteru;]"
 .. "tooltip[letteru;U]"

 .. "image_button_exit[5,4.5;1,1;v.png;letterv;]"
 .. "tooltip[letterv;V]"

 .. "image_button_exit[6,4.5;1,1;w.png;letterw;]"
 .. "tooltip[letterw;W]"

 .. "image_button[7,4.5;1,1;droite.png;lettermenu2;]"
 .. "tooltip[lettermenu2;Letters Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- letters page 2

	if page == "lettermenu2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;x.png;letterx;]"
 .. "tooltip[letterx;X]"

 .. "image_button_exit[1,0.5;1,1;y.png;lettery;]"
 .. "tooltip[lettery;Y]"

 .. "image_button_exit[2,0.5;1,1;z.png;letterz;]"
 .. "tooltip[letterz;Z]"

 .. "image_button[0,6.5;1,1;gauche.png;lettermenu;]"
 .. "tooltip[lettermenu;Letters Page 1]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- main page
	if page == "main" then
		local player_name = player:get_player_name()
		inventory_plus.buttons[player_name] = inventory_plus.buttons[player_name] or {}

		local function app(name, icon, label)
			return {name = name, icon = icon, label = label}
		end
		local tools = {
			app("palette", "palette", S("Palette")),
			app("messages", "messages", S("Messages")),
			app("web", "web", S("Internet")),
			app("gps", "gps", S("GPS")),
			app("plans", "plans", S("Plans")),
			app("sprays", "sprays", S("Sprays")),
		}
		if contacts_menu.available() then
			table.insert(tools, 3, app("contacts", "contacts", S("Contacts")))
		end
		if type(inventory_plus.open_city_menu) == "function" then
			tools[#tools + 1] = app("village", "village", S("Village"))
		end
		local categories = {
			{label = S("Tools"), apps = tools},
			{label = S("Build"), apps = {
				app("nodes", "nodes", S("Build")),
				app("furnitures", "furnitures", S("Decorations")),
				app("lettermenu", "lettermenu", S("Letters")),
				app("mathmenu", "mathmenu", S("Maths")),
				app("vehicules", "vehicules", S("Vehicles")),
				app("animals", "animals", S("Animals")),
			}},
			{label = S("Play"), apps = {
				app("games", "games", S("Games")),
				app("dances", "dances", S("Dances")),
				app("piano", "piano", S("Piano")),
			}},
			{label = S("Me"), apps = {
				app("character_creator", "character", S("Character")),
				app("wallpaper", "wallpaper", S("Wallpaper")),
				app("settings", "settings", S("Settings")),
			}},
		}
if minetest.registered_items["bc_city:road"] then
	table.insert(categories[2].apps, 6, app("road", "road", S("Road")))
end
		if app_menus.myhome then
			table.insert(categories[4].apps, 1, app("myhome", "myhome", S("My home")))
		end

		local columns, rows, first, step_x, top, step_y, icon = 4, 4, 0.98, 1.48, 1.6, 1.7, 1.1
		local caption = 1.46
		local dock, camera_area, quit_area = "0.4,9.35;5.6,1.15",
			"0.5,9.55;3.2,0.75", "3.8,9.55;2.1,0.75"
		local tab_box, tab_step, tab_icon, tab_y = "0.4,7.85;5.6,1.4", 1.4, 0.8, 7.95
		local tab_x = 3.2
		if wide then
			columns, rows, first, step_x, top, step_y, icon = 8, 1, 1.28, 2.15, 1.8, 2.7, 1.6
			caption = 2.05
			dock, camera_area, quit_area = "4.8,7.6;8,1.35",
				"5,7.8;3.7,0.95", "8.9,7.8;3.7,0.95"
			tab_box, tab_step, tab_icon, tab_y = "4.8,4.95;8,1.75", 2, 1.05, 5.1
			tab_x = 8.8
		end

		-- One tab per category.
		local tab_no = math.max(1, math.min(#categories, home_pages[player_name] or 1))
		home_pages[player_name] = tab_no
		local tab_width = tab_step
		local tabs_x = tab_x - #categories * tab_width / 2
		formspec = formspec .. "box[" .. tab_box .. ";#243449]"
		for number, category in ipairs(categories) do
			local center = tabs_x + (number - 0.5) * tab_width
			if number == tab_no then
				formspec = formspec .. "box[" .. (center - tab_icon / 2 - 0.1) .. ","
					.. (tab_y - 0.1) .. ";" .. (tab_icon + 0.2) .. "," .. (tab_icon + 0.2)
					.. ";#EF6C00]"
			end
			formspec = formspec
				.. "style[home_tab_" .. number .. ";border=false]"
				.. "image_button[" .. (center - tab_icon / 2) .. "," .. tab_y .. ";"
				.. tab_icon .. "," .. tab_icon .. ";bc_phone_tab_" .. number
				.. ".png;home_tab_" .. number .. ";]"
				.. "tooltip[home_tab_" .. number .. ";"
				.. minetest.formspec_escape(category.label) .. "]"
				.. bc_core.gui_caption(center - tab_step / 2, tab_y + tab_icon + 0.08,
					tab_step, 0.45, "tab_caption_" .. number, category.label, player)
		end
		local apps = categories[tab_no].apps
		for index, app in ipairs(apps) do
			local center = first + ((index - 1) % columns) * step_x
			local y = top + math.floor((index - 1) / columns) * step_y
			formspec = formspec
				.. "style[" .. app.name .. ";border=false]"
				.. "image_button[" .. (center - icon / 2) .. "," .. y .. ";"
				.. icon .. "," .. icon .. ";bc_phone_app_"
				.. app.icon .. ".png;" .. app.name .. ";]"
				.. bc_core.gui_caption(center - caption / 2, y + icon + 0.05, caption, 0.55,
					"caption_" .. index, app.label, player)
				.. "tooltip[" .. app.name .. ";" .. minetest.formspec_escape(app.label) .. "]"
			if app.name == "messages" and messages_menu.unread(player) then
				formspec = formspec .. "box[" .. (center + icon / 2 - 0.2) .. ","
					.. (y - 0.1) .. ";0.3,0.3;#FF1744]"
			end
		end

		formspec = formspec .. "box[" .. dock .. ";#243449]"
		if type(player.set_camera) == "function" then
			local camera_mode = player:get_attribute("blockcolor:camera_mode")
			local camera_label = camera_mode == "third"
				and S("Third person") or S("First person")
			formspec = formspec
				.. "box[" .. camera_area .. ";#455A64]"
				.. "button[" .. camera_area .. ";camera_toggle;"
				.. minetest.formspec_escape(camera_label) .. "]"
		end
		formspec = formspec
			.. "box[" .. quit_area .. ";#455A64]"
			.. "button_exit[" .. quit_area .. ";quit;"
			.. minetest.formspec_escape(S("Back to game")) .. "]"
	end

	if games_menu.has_page(page) then
		formspec = games_menu.draw(formspec, player, page, wide)
	end

	return formspec
end

-- register_on_joinplayer
minetest.register_on_joinplayer(function(player)
	local camera_mode = player:get_attribute("blockcolor:camera_mode")
	if type(player.set_camera) == "function"
			and (camera_mode == "first" or camera_mode == "third") then
		player:set_camera({mode = camera_mode})
	end

	lock.boot(player)
	minetest.after(1, function()

		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, inventory_plus.default))
	end)
end)

-- register_on_player_receive_fields
minetest.register_on_player_receive_fields(function(player, formname, fields)

	-- The status bar clock switches between day and night. The city window,
	-- which has its own form name, handles it itself.
	if fields.phone_clock and formname == "" then
		local name = player:get_player_name()
		if minetest.is_singleplayer()
				or minetest.check_player_privs(name, {server = true}) then
			minetest.set_timeofday(bc_core.is_night() and 0.3 or 0.85)
			redraw(player)
		else
			minetest.chat_send_player(name,
				S("Only the host or a server administrator can change this."))
		end
		return true
	end

	if games_menu.handle(player, formname, fields) then
		return
	end

	for number = 1, 4 do
		if fields["home_tab_" .. number] then
			home_pages[player:get_player_name()] = number
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, "main"))
			return
		end
	end

	-- main

	if fields.main then

		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "main"))

		return
	end

	if fields.settings then
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "settings"))
		return
	end

	if settings_menu.handle(player, fields) then
		return
	end

	if palette_menu.handle(player, fields) then
		return
	end

	if fields.contact_social then
		app_menus.web.open_profile(player, app_menus.contacts.selected_id(player))
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "web"))
		return
	end

	for page, menu in pairs(app_menus) do
		-- Asked first: a button may be named after its page, such as the one
		-- which returns to the alphabet of the dictionary.
		if menu.handle(player, fields) or fields[page] then
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, page))
			return
		end
	end

	for _, field in ipairs(card_fields) do
		if fields[field] then
			-- Once the other handlers have filled the inventory.
			minetest.after(0, palette_menu.capture, player)
			return
		end
	end

	if fields.village and type(inventory_plus.open_city_menu) == "function" then
		inventory_plus.open_city_menu(player)
		return
	end

	if fields.camera_toggle and type(player.set_camera) == "function" then
		local current = player:get_attribute("blockcolor:camera_mode")
		local next_mode = current == "third" and "first" or "third"
		player:set_camera({mode = next_mode})
		player:set_attribute("blockcolor:camera_mode", next_mode)
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "main"))
		return
	end

	for _, page in ipairs({
		"nodes", "nodes2", "nodes3",
		"furnitures", "furnitures2", "furnitures3",
		"vehicules", "road", "animals",
		"lettermenu", "lettermenu2", "lettermenu3",
		"mathmenu", "mathmenu2",
		"wallpaper", "palette",
	}) do
		if fields[page] then
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, page))
			return
		end
	end

	for index = 0, #brush.colors do
		local color = brush.colors[index] or "normal"
		if fields["roadcolor_" .. color] then
			player:set_attribute("blockcolor:road_color", color)
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, "road"))
			return
		end
	end

	if fields.landscape_toggle then
		local forced = player:get_attribute("blockcolor:landscape") == "on"
		player:set_attribute("blockcolor:landscape", forced and "auto" or "on")
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "wallpaper"))
		return
	end

	for _, id in ipairs(bc_core.wallpapers) do
		if fields["wallpaper_" .. id] then
			player:set_attribute("blockcolor:wallpaper", id)
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, "wallpaper"))
			return
		end
	end


	-- creative
	if fields.creative_prev
	or fields.creative_next then

		minetest.after(0.1, function()

			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, "creative"))
		end)

		return
	end
end)
