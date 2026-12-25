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
	tshirt = "blue",
	pants  = "blue",
}

local SIZE_VERSION = "6"
local MIN_SIZE, MAX_SIZE = 1, 5

local skins = character_creator.skins
local skins_array = {}

local function associative_to_array(associative)
	local array = {}
	for key in pairs(associative) do
		table.insert(array, key)
	end
	return array
end

skins_array = {
	skin   = associative_to_array(skins.skin),
	tshirt = associative_to_array(skins.tshirt),
	pants  = associative_to_array(skins.pants),
}
for _, values in pairs(skins_array) do
	table.sort(values)
end

-- Saved skins_array indexes in this
local skin_indexes = {}
local skin_temp = {}
local get_texture

local function show_formspec(player)
	local indexes = skin_indexes[player]
	local model_name = "character_animated.b3d"
	local textures = minetest.formspec_escape(table.concat(get_texture(player), ","))
	local model = bc_core.registered_player_models[model_name]
	local idle = model and model.animations.stand or {x = 1, y = 19}
	local formspec = bc_core.gui_base(10.5, 7.5)
		.. "box[0,0;10.5,7.5;#121B2B]"
		.. "style_type[button;bgcolor=#31455F;textcolor=#F5F7FA;border=false]"
		.. "box[0.2,0.16;10.1,0.68;#243449]"
		.. "box[0.2,0.16;0.12,0.68;" .. bc_core.gui_accent_color .. "]"
		.. "label[0.52,0.35;" .. minetest.formspec_escape(
			S("BlockColor")) .. "]"
		.. "box[0.2,1.02;4.15,6.15;#1B2738]"
		.. "box[4.55,1.02;5.75,6.15;#1B2738]"
		.. "label[0.55,1.24;" .. minetest.formspec_escape(S("Character preview")) .. "]"
		.. "box[0.45,1.62;3.65,5.15;#111A28]"
		.. "model[0.53,1.7;3.49,4.99;character_preview;" .. model_name .. ";"
		.. textures .. ";0,180;false;true;" .. idle.x .. "," .. idle.y .. ";15]"
		.. "label[4.92,1.24;" .. minetest.formspec_escape(
			S("Customize your character")) .. "]"
		.. "style[cancel;bgcolor=#31455F;textcolor=#FFFFFF;border=false]"
		.. "style[save;bgcolor=#2E7D32;textcolor=#FFFFFF;border=false]"

	local palette_order = {
		skin = {"light", "medium", "dark"},
		tshirt = {"red", "orange", "yellow", "green", "blue", "pink", "white", "black"},
		pants = {"red", "orange", "yellow", "green", "blue", "pink", "white", "black"},
	}

	local function add_color_row(y, title, data_name)
		local values = skins[data_name]
		local current_value = skins_array[data_name][indexes[data_name]]
		local value_label = minetest.formspec_escape(S(current_value))
		formspec = formspec
			.. "box[4.82," .. y .. ";5.2,1.15;#26364C]"
			.. "box[4.82," .. (y + 0.1) .. ";0.08,0.95;"
			.. values[current_value] .. "]"
			.. "label[5.12," .. (y + 0.18) .. ";"
			.. minetest.formspec_escape(S(title)) .. "]"
			.. "label[5.12," .. (y + 0.58) .. ";"
			.. value_label .. "]"

		for index, color_name in ipairs(palette_order[data_name]) do
			local color = values[color_name]
			local field = data_name .. "_color_" .. color_name
			local x = 6.15 + (index - 1) * 0.46
			local swatch_y = y + 0.39
			if color_name == current_value then
				formspec = formspec
					.. "box[" .. (x - 0.04) .. "," .. (swatch_y - 0.04)
					.. ";0.44,0.52;#F5F7FA]"
			end
			formspec = formspec
				.. "box[" .. x .. "," .. swatch_y
				.. ";0.36,0.44;" .. color .. "]"
				.. "style[" .. field .. ";bgcolor=#00000000;border=false]"
				.. "button[" .. x .. "," .. swatch_y
				.. ";0.36,0.44;" .. field .. "; ]"
				.. "tooltip[" .. field .. ";"
				.. minetest.formspec_escape(S(color_name)) .. "]"
		end
	end

	add_color_row(1.75, "Skin tone", "skin")
	add_color_row(3.15, "Outfit", "tshirt")
	add_color_row(4.55, "Pants", "pants")

	formspec = formspec
		.. "box[4.82,6.0;5.2,0.03;#42536B]"
		.. "button_exit[5.6,6.38;1.75,0.46;cancel;"
		.. minetest.formspec_escape(S("Cancel")) .. "]"
		.. "button_exit[7.55,6.38;1.75,0.46;save;"
		.. minetest.formspec_escape(S("Save")) .. "]"

	minetest.show_formspec(player:get_player_name(), "character_creator", formspec)
end

local function get_size(player, name)
	-- get_attribute may return no value at all, which tonumber rejects
	local value = player:get_attribute("character_creator:" .. name)
	local size = tonumber(value)
	-- written as a positive range check so that NaN is rejected too
	if size and size >= MIN_SIZE and size <= MAX_SIZE then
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
			if saved_size == 1 then
				player:set_attribute(key, skin_default[name])
			end
		end
		player:set_attribute("character_creator:size_version", SIZE_VERSION)
	end
	player:set_attribute("character_creator:gender", "Original")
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

	load_data("skin")
	load_data("tshirt")
	load_data("pants")
end

local function save_skin(player)
	local function save_data(data_name)
		local indexes = skin_indexes[player]
		local index   = indexes[data_name]
		local key     = skins_array[data_name][index]
		player:set_attribute("character_creator:" .. data_name, key)
	end

	save_data("skin")
	save_data("tshirt")
	save_data("pants")
end

get_texture = function(player)
	local indexes = skin_indexes[player]
	return {bc_core.character_texture(
		skins.skin[skins_array.skin[indexes.skin]] or skins.skin[skin_default.skin],
		skins.tshirt[skins_array.tshirt[indexes.tshirt]]
			or skins.tshirt[skin_default.tshirt],
		skins.pants[skins_array.pants[indexes.pants]]
			or skins.pants[skin_default.pants])}
end

local function change_skin(player)
	local width   = get_size(player, "width")
	local height  = get_size(player, "height")
	bc_core.player_set_model(player, "character_animated.b3d")
	bc_core.player_set_textures(player, get_texture(player))
	player:set_properties({visual_size = {x = width, y = height, z = width}})
end

function character_creator.get_size(player)
	return get_size(player, "height")
end

function character_creator.set_size(player, size)
	size = tonumber(size)
	if not player or not player:is_player() or not size
			or size ~= size or size < MIN_SIZE or size > MAX_SIZE then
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
end)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "character_creator" then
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

		if fields.cancel then
			local temp = skin_temp[player]
			player:set_attribute("character_creator:width", temp.width)
			player:set_attribute("character_creator:height", temp.height)
			skin_indexes[player] = table.copy(temp.indexes)
			skin_temp[player] = nil
			quit = true
		elseif fields.save then
			save_skin(player)
			skin_temp[player] = nil
			quit = true
		elseif fields.quit then
			local temp = skin_temp[player]
			player:set_attribute("character_creator:width", temp.width)
			player:set_attribute("character_creator:height", temp.height)
			skin_indexes[player] = table.copy(temp.indexes)
			skin_temp[player] = nil
			quit = true
		end

		if not quit then
			show_formspec(player)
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
			show_formspec(player)
		end
	end)
end
