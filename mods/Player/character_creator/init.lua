character_creator = {}
character_creator.skins = dofile(minetest.get_modpath("character_creator") .. "/skins.lua")
local S = minetest.get_translator("character_creator")

local skinsdb
if minetest.get_modpath("skinsdb") and minetest.global_exists("skins") then
	skinsdb = skins
end

local skin_default = {
	height = 3.8,
	width  = 3.8,
	skin   = "light",
	gender = "female",
	hair   = "brown",
	tshirt = "blue",
	pants  = "blue",
	hairstyle = "classic",
	hat = "none",
	glasses = "none",
	ears = "none",
	tail = "none",
	top_pattern = "none",
	pants_pattern = "none",
}

-- The choices of bc_core.looks, by editor tab: {name, list, title}.
local choices = {
	style = {
		{"hairstyle", "hairstyles", "Hairstyle"}, {"hat", "hats", "Hat"},
		{"glasses", "glasses", "Glasses"}, {"ears", "ears", "Ears"},
		{"tail", "tails", "Tail"},
	},
	clothes = {
		{"top_pattern", "top_patterns", "Outfit"},
		{"pants_pattern", "pants_patterns", "Pants"},
	},
}

local SIZE_VERSION = "6"

local skins = character_creator.skins
local skins_array = {}
-- The chosen index of every option, per player.
local skin_indexes = {}

local function associative_to_array(associative)
	local array = {}
	for key in pairs(associative) do
		table.insert(array, key)
	end
	return array
end

skins_array = {
	skin   = associative_to_array(skins.skin),
	hair   = associative_to_array(skins.hair),
	tshirt = associative_to_array(skins.tshirt),
	pants  = associative_to_array(skins.pants),
}
for _, values in pairs(skins_array) do
	table.sort(values)
end
skins_array.gender = {"female", "male"}
for _, rows in pairs(choices) do
	for _, choice in ipairs(rows) do
		skins_array[choice[1]] = bc_core.looks[choice[2]]
	end
end

-- The open editor tab of each player; the colours when nil.
local tabs = {}

local function model_of(player)
	local indexes = skin_indexes[player]
	local gender = indexes and skins_array.gender[indexes.gender] or skin_default.gender
	return "bc_character_" .. gender .. ".b3d"
end

local skin_temp = {}
local get_texture

-- Players editing their character inside the phone (the inventory menu).
local editing = {}

-- The editor is a phone page; `standalone` is the window opened by /skin,
-- which closes instead of going back to the menu.
local function get_formspec(player, standalone)
	local indexes = skin_indexes[player]
	local model_name = model_of(player)
	local textures = minetest.formspec_escape(table.concat(get_texture(player), ","))
	local model = bc_core.registered_player_models[model_name]
	local idle = model and model.animations.stand or {x = 0, y = 59}
	local exit = standalone and "button_exit" or "button"
	-- The preview sits above the colours on the phone, beside them in landscape.
	local layout = bc_core.phone_layout(player) and {
		preview = "0.8,1.5;5.8,6.3", model = "1.3,1.55;4.8,6.2",
		genders = {"0.8,8;2.85,1.1", "3.75,8;2.85,1.1"},
		tabs = {"7.2,1.5;3.1,0.75", "10.45,1.5;3.1,0.75", "13.7,1.5;3.1,0.75"},
		row_x = 7.2, row_width = 9.6, row_height = 1.3, value_x = 6.5,
		swatch = 0.7, step = 1.12, swatch_y = 0.5, rows = {2.4, 3.75, 5.1, 6.45},
		choice_y = 2.4, choice_step = 1.08, choice_height = 1,
		arrow = 1, previous = 3.4, choice_value = 4.8, next = 8.4,
		back = "7.2,7.85;4.6,1.1", save = "12.2,7.85;4.6,1.1",
	} or {
		preview = "0.55,1.45;5.3,3.05", model = "1.6,1.5;3.2,2.95",
		genders = {"0.55,4.56;2.6,0.6", "3.25,4.56;2.6,0.6"},
		tabs = {"0.55,5.22;1.7,0.6", "2.35,5.22;1.7,0.6", "4.15,5.22;1.7,0.6"},
		row_x = 0.55, row_width = 5.3, row_height = 0.93, value_x = 3.35,
		swatch = 0.45, step = 0.63, swatch_y = 0.42, rows = {5.9, 6.9, 7.9, 8.9},
		choice_y = 5.9, choice_step = 0.8, choice_height = 0.73,
		arrow = 0.6, previous = 2, choice_value = 2.75, next = 4.55,
		back = "0.55,10;2.6,0.7", save = "3.25,10;2.6,0.7",
	}
	local formspec = bc_core.gui_phone(S("Customize your character"),
			standalone and "skin_cancel" or "main", standalone, player)
		.. "box[" .. layout.preview .. ";#111A28]"
		.. "model[" .. layout.model .. ";character_preview;" .. model_name .. ";"
		.. textures .. ";0,180;false;true;" .. idle.x .. "," .. idle.y .. ";30]"

	local current_gender = skins_array.gender[indexes.gender]
	for position, gender in ipairs(skins_array.gender) do
		local area = layout.genders[position]
		local label = gender == "female" and S("Girl") or S("Boy")
		formspec = formspec
			.. "box[" .. area .. ";" .. (gender == current_gender
				and "#2E7D32" or "#455A64") .. "]"
			.. "button[" .. area .. ";gender_color_" .. gender .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end

	local palette_order = {
		skin = {"light", "medium", "dark"},
		hair = {"black", "brown", "blond", "red", "white", "pink", "blue", "green"},
		tshirt = {"red", "orange", "yellow", "green", "blue", "pink", "white", "black"},
		pants = {"red", "orange", "yellow", "green", "blue", "pink", "white", "black"},
	}

	local function add_color_row(y, title, data_name)
		local values = skins[data_name]
		local current_value = skins_array[data_name][indexes[data_name]]
		local value_label = minetest.formspec_escape(S(current_value))
		formspec = formspec
			.. "box[" .. layout.row_x .. "," .. y .. ";"
			.. layout.row_width .. "," .. layout.row_height .. ";#26364C]"
			.. "label[" .. (layout.row_x + 0.2) .. "," .. (y + 0.22) .. ";"
			.. minetest.formspec_escape(S(title)) .. "]"
			.. "label[" .. (layout.row_x + layout.value_x) .. "," .. (y + 0.22) .. ";"
			.. value_label .. "]"

		local size = layout.swatch .. "," .. layout.swatch
		local frame = (layout.swatch + 0.1) .. "," .. (layout.swatch + 0.1)
		for index, color_name in ipairs(palette_order[data_name]) do
			local color = values[color_name]
			local field = data_name .. "_color_" .. color_name
			local x = layout.row_x + 0.2 + (index - 1) * layout.step
			local swatch_y = y + layout.swatch_y
			if color_name == current_value then
				formspec = formspec
					.. "box[" .. (x - 0.05) .. "," .. (swatch_y - 0.05)
					.. ";" .. frame .. ";#F5F7FA]"
			end
			formspec = formspec
				.. "box[" .. x .. "," .. swatch_y
				.. ";" .. size .. ";" .. color .. "]"
				.. "style[" .. field .. ";bgcolor=#00000000;border=false]"
				.. "button[" .. x .. "," .. swatch_y
				.. ";" .. size .. ";" .. field .. "; ]"
				.. "tooltip[" .. field .. ";"
				.. minetest.formspec_escape(S(color_name)) .. "]"
		end
	end

	local current_tab = tabs[player] or "colors"
	for position, tab in ipairs({
		{"colors", S("Colors")}, {"style", S("Accessories")}, {"clothes", S("Patterns")},
	}) do
		local area = layout.tabs[position]
		formspec = formspec
			.. "box[" .. area .. ";" .. (tab[1] == current_tab
				and "#1565C0" or "#455A64") .. "]"
			.. "button[" .. area .. ";tab_" .. tab[1] .. ";"
			.. minetest.formspec_escape(tab[2]) .. "]"
	end

	local function add_choice_row(y, data_name, title)
		local height = layout.choice_height
		local function arrow(x, suffix, label)
			formspec = formspec
				.. "button[" .. (layout.row_x + x) .. "," .. (y + 0.08) .. ";"
				.. layout.arrow .. "," .. (height - 0.16) .. ";"
				.. data_name .. suffix .. ";" .. label .. "]"
		end
		formspec = formspec
			.. "box[" .. layout.row_x .. "," .. y .. ";"
			.. layout.row_width .. "," .. height .. ";#26364C]"
			.. "label[" .. (layout.row_x + 0.2) .. "," .. (y + height / 2) .. ";"
			.. minetest.formspec_escape(S(title)) .. "]"
			.. "label[" .. (layout.row_x + layout.choice_value) .. ","
			.. (y + height / 2) .. ";" .. minetest.formspec_escape(
				S(skins_array[data_name][indexes[data_name]])) .. "]"
		arrow(layout.previous, "_back", "<")
		arrow(layout.next, "_next", ">")
	end

	if choices[current_tab] then
		for position, choice in ipairs(choices[current_tab]) do
			add_choice_row(layout.choice_y + (position - 1) * layout.choice_step,
				choice[1], choice[3])
		end
	else
		add_color_row(layout.rows[1], "Skin tone", "skin")
		add_color_row(layout.rows[2], "Hair", "hair")
		add_color_row(layout.rows[3], "Outfit", "tshirt")
		add_color_row(layout.rows[4], "Pants", "pants")
	end

	return formspec
		.. "box[" .. layout.back .. ";#455A64]"
		.. exit .. "[" .. layout.back .. ";skin_cancel;"
		.. minetest.formspec_escape(S("Back")) .. "]"
		.. "box[" .. layout.save .. ";#2E7D32]"
		.. exit .. "[" .. layout.save .. ";skin_save;"
		.. minetest.formspec_escape(S("Save")) .. "]"
		.. bc_core.gui_phone_end(player)
end

local function show_formspec(player)
	minetest.show_formspec(player:get_player_name(), "character_creator",
		get_formspec(player, true))
end

function character_creator.get_formspec(player)
	return get_formspec(player, false)
end

local function show_page(player, page)
	inventory_plus.set_inventory_formspec(player,
		inventory_plus.get_formspec(player, page))
end

local function get_size(player, name)
	-- get_attribute may return no value at all, which tonumber rejects
	local value = player:get_attribute("character_creator:" .. name)
	local size = tonumber(value)
	-- written as a positive range check so that NaN is rejected too
	if size and size > 0 and size <= 5 then
		return size
	end
	return skin_default[name]
end

local function load_skin(player)
	skin_indexes[player] = {}
	if player:get_attribute("character_creator:size_version") ~= SIZE_VERSION then
		for _, name in ipairs({"width", "height"}) do
			local key = "character_creator:" .. name
			local value = player:get_attribute(key)
			local saved_size = tonumber(value)
			if saved_size == 0.48 or saved_size == 1 then
				player:set_attribute(key, 3.8)
			end
		end
		player:set_attribute("character_creator:size_version", SIZE_VERSION)
	end
	player:set_attribute("character_creator:width", get_size(player, "width"))
	player:set_attribute("character_creator:height", get_size(player, "height"))

	local function load_data(data_name)
		local key   = player:get_attribute("character_creator:" .. data_name)
		local index = table.indexof(skins_array[data_name], key)
		if index == -1 then
			index = table.indexof(skins_array[data_name], skin_default[data_name])
		end

		local indexes = skin_indexes[player]
		indexes[data_name] = index
	end

	load_data("gender")
	load_data("skin")
	load_data("hair")
	load_data("tshirt")
	load_data("pants")
	for _, rows in pairs(choices) do
		for _, choice in ipairs(rows) do
			load_data(choice[1])
		end
	end
end

local function save_skin(player)
	local function save_data(data_name)
		local indexes = skin_indexes[player]
		local index   = indexes[data_name]
		local key     = skins_array[data_name][index]
		player:set_attribute("character_creator:" .. data_name, key)
	end

	save_data("gender")
	save_data("skin")
	save_data("hair")
	save_data("tshirt")
	save_data("pants")
	for _, rows in pairs(choices) do
		for _, choice in ipairs(rows) do
			save_data(choice[1])
		end
	end
end

local function color_of(player, data_name)
	local index = skin_indexes[player][data_name]
	return skins[data_name][skins_array[data_name][index]]
		or skins[data_name][skin_default[data_name]]
end

get_texture = function(player)
	local look = {}
	for _, rows in pairs(choices) do
		for _, choice in ipairs(rows) do
			local name = choice[1]
			look[name] = skins_array[name][skin_indexes[player][name]]
		end
	end
	return {bc_core.character_texture(color_of(player, "skin"),
		color_of(player, "tshirt"), color_of(player, "pants"),
		color_of(player, "hair"), look)}
end

for _, gender in ipairs(skins_array.gender) do
	for _, skin in pairs(skins.skin) do
		for _, outfit in pairs(skins.tshirt) do
			bc_core.register_hand(gender, skin, outfit)
		end
	end
end

local MAYOR = "blockcolor:mayor"

local function change_skin(player)
	local width   = get_size(player, "width")
	local height  = get_size(player, "height")
	if player:get_attribute(MAYOR) == "on" then
		bc_core.player_set_model(player, bc_core.mayor_model)
		bc_core.player_set_textures(player, {"bc_character_elodie.png"})
		bc_core.player_set_hand(player, "female",
			skins.skin.light, skins.tshirt.pink)
	else
		bc_core.player_set_model(player, model_of(player))
		bc_core.player_set_textures(player, get_texture(player))
		bc_core.player_set_hand(player,
			skins_array.gender[skin_indexes[player].gender],
			color_of(player, "skin"), color_of(player, "tshirt"))
	end
	player:set_properties({visual_size = {x = width, y = height, z = width}})
end

-- Turns the player into Mayor Elodie, or back into themselves.
function character_creator.toggle_mayor(player)
	if not player or not skin_indexes[player] then return false end
	local mayor = player:get_attribute(MAYOR) ~= "on"
	player:set_attribute(MAYOR, mayor and "on" or "")
	change_skin(player)
	minetest.chat_send_player(player:get_player_name(), mayor
		and S("Meow! You are now Mayor Elodie.")
		or S("You are yourself again."))
	return true
end

-- A secret, hence not a chat command, which /help would list: saying the words
-- does the same as the hidden paw of the Infos page.
minetest.register_on_chat_message(function(name, message)
	local words = message:lower():gsub("é", "e"):gsub("É", "e")
		:gsub("^%s+", ""):gsub("%s+$", "")
	if words ~= "miaou elodie" then return end
	return character_creator.toggle_mayor(minetest.get_player_by_name(name)) or nil
end)

function character_creator.get_size(player)
	return get_size(player, "height")
end

function character_creator.set_size(player, size)
	size = tonumber(size)
	if not player or not player:is_player() or not size
			or size ~= size or size < 1 or size > 5 then
		return false
	end
	size = math.floor(size * 10 + 0.5) / 10
	player:set_attribute("character_creator:width", tostring(size))
	player:set_attribute("character_creator:height", tostring(size))
	player:set_attribute("character_creator:size_version", SIZE_VERSION)
	if skin_indexes[player] then
		change_skin(player)
	else
		player:set_properties({visual_size = {x = size, y = size, z = size}})
	end
	return true
end

minetest.register_on_joinplayer(function(player)
	load_skin(player)
	if skinsdb then
		local playername = player:get_player_name()
		local skinname = "character_creator:" .. playername
		local skin_obj = skinsdb.get(skinname) or skinsdb.new(skinname)
		function skin_obj:set_skin(player)
			if not player or not skin_indexes[player] then
				return -- not loaded or disconnected
			end
			change_skin(player)
			show_formspec(player)
		end

		function skin_obj:get_texture()
			local player = minetest.get_player_by_name(self:get_meta("playername"))
			return player and get_texture(player)[1] or ""
		end

		skin_obj:set_preview("bc_character_icon.png")
		skin_obj:set_meta("name", "Character Creator")
		skin_obj:set_meta("license", "MIT / CC-BY-SA 3.0 Unported")
		skin_obj:set_meta("playername", playername)
	end
	minetest.after(0, change_skin, player)
end)

minetest.register_on_leaveplayer(function(player)
	if skinsdb then
		local skinname = "character_creator:" .. player:get_player_name()
		skinsdb.meta[skinname] = nil
	end
	skin_indexes[player] = nil
	skin_temp[player] = nil
	editing[player] = nil
	tabs[player] = nil
end)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	local phone = formname == ""
	if phone then
		if not editing[player] then
			return
		end
	elseif formname ~= "character_creator" then
		return
	end

	local indexes = skin_indexes[player]
	if not skin_temp[player] then
		skin_temp[player] = {
			width = player:get_attribute("character_creator:width"),
			height = player:get_attribute("character_creator:height"),
			indexes = table.copy(indexes)
		}
	end

	-- Select a swatch or advance from an already-open older formspec.
	do
		local function switch_skin(data_name, next_index)
			if not indexes[data_name] or not skins_array[data_name] then
				return
			end
			local index = indexes[data_name] + next_index
			local max = #skins_array[data_name]

			if index == 0 then
				index = max
			elseif index == (max + 1) then
				index = 1
			end

			indexes[data_name] = index
		end

		local function select_color(data_name, color_name)
			local index = table.indexof(skins_array[data_name], color_name)
			if index ~= -1 then
				indexes[data_name] = index
			end
		end

		for field in pairs(fields) do
			local data_name, color_name =
				field:match("^([%a]+)_color_([%a]+)$")
			if data_name and skins_array[data_name] then
				select_color(data_name, color_name)
			elseif field:find("^tab_") then
				tabs[player] = field:sub(5)
			elseif field:find("_back$") then
				local data_name = field:match("(.+)_back$")
				switch_skin(data_name, -1)
			elseif field:find("_next$") then
				local data_name = field:match("(.+)_next$")
				switch_skin(data_name, 1)
			end
		end
	end

	-- Close or update
	do
		local quit = false

		if fields.skin_save then
			save_skin(player)
			player:set_attribute(MAYOR, "")
			skin_temp[player] = nil
			quit = true
		elseif fields.skin_cancel or fields.quit or fields.main then
			local temp = skin_temp[player]
			player:set_attribute("character_creator:width", temp.width)
			player:set_attribute("character_creator:height", temp.height)
			skin_indexes[player] = table.copy(temp.indexes)
			skin_temp[player] = nil
			quit = true
		end

		if quit then tabs[player] = nil end

		if not quit then
			if phone then
				show_page(player, "character")
			else
				show_formspec(player)
			end
		elseif phone then
			editing[player] = nil
			-- Reopening the phone after closing it shows the home screen.
			show_page(player, "main")
		end
	end
	change_skin(player)
end)

minetest.register_chatcommand("skin", {
	func = function(name)
		minetest.after(0.5, function()
			local player = minetest.get_player_by_name(name)
			if player then
				show_formspec(player)
			end
		end)
	end
})

minetest.register_chatcommand("say", {
	params = "<text>",
	description = "Send text to chat",
	privs = { talk = true },
	func = function(_, text)
		minetest.chat_send_all(text)
		return true, "Text was sent successfully"
	end,
})

if minetest.global_exists("unified_inventory") then
	unified_inventory.register_button("character_creator", {
		type   = "image",
		image  = "bc_character_icon.png",
		action = show_formspec
	})
elseif minetest.global_exists("inventory_plus") then
	minetest.register_on_joinplayer(function(player)
		inventory_plus.register_button(player, "character_creator", S("Character"))
	end)
	minetest.register_on_player_receive_fields(function(player, _, fields)
		if fields.character_creator then
			editing[player] = true
			show_page(player, "character")
		end
	end)
end
