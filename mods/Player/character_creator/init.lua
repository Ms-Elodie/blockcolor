character_creator = {}
character_creator.skins = dofile(minetest.get_modpath("character_creator") .. "/skins.lua")
local S = minetest.get_translator("character_creator")

local skinsdb
if minetest.get_modpath("skinsdb") and minetest.global_exists("skins") then
	skinsdb = skins
end

local skin_default = {
	gender = "Original",
	height = 0.48,
	width  = 0.48,
	skin   = "light",
	tshirt = "blue",
	pants  = "blue",
	shoes  = "black",
}

local skins = character_creator.skins
local skins_array = {}

minetest.after(0, function()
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
		shoes  = associative_to_array(skins.shoes),
	}
	for _, values in pairs(skins_array) do
		table.sort(values)
	end
end)

-- Saved skins_array indexes in this
local skin_indexes = {}
local skin_temp = {}
local get_texture

local function model_for(gender)
	if gender == "Female" then return "character_female.b3d" end
	if gender == "Male" then return "character_male.b3d" end
	return "character.b3d"
end

local function show_formspec(player)
	local indexes = skin_indexes[player]
	local gender = player:get_attribute("character_creator:gender") or skin_default.gender
	local model_name = model_for(gender)
	local textures = table.concat(get_texture(player), ",")
	local model = bc_core.registered_player_models[model_name]
	local idle = model and model.animations.stand or {x = 1, y = 19}
	local formspec = bc_core.gui_base(10.5, 7.5)
		.. "box[4.72,0.2;5.58,7.05;" .. bc_core.gui_panel_color .. "]"
		.. "box[0.2,0.2;4.35,7.05;" .. bc_core.gui_panel_color .. "]"
		.. "label[0.55,0.55;" .. minetest.formspec_escape(S("Character preview")) .. "]"
		.. "model[0.45,0.9;3.85,5.75;character_preview;" .. model_name .. ";"
		.. textures .. ";0,180;false;true;" .. idle.x .. "," .. idle.y .. ";15]"
		.. "label[5.05,0.55;" .. minetest.formspec_escape(S("Choose your character")) .. "]"
		.. "label[5.05,1.2;" .. minetest.formspec_escape(S("Model")) .. "]"
		.. "style[original;bgcolor=" .. (gender == "Original" and "#1976d2" or "#546e7a")
		.. ";textcolor=#ffffff;border=false]"
		.. "style[male;bgcolor=" .. (gender == "Male" and "#1976d2" or "#546e7a")
		.. ";textcolor=#ffffff;border=false]"
		.. "style[female;bgcolor=" .. (gender == "Female" and "#1976d2" or "#546e7a")
		.. ";textcolor=#ffffff;border=false]"
		.. "button[5.05,1.42;1.45,0.62;original;"
		.. minetest.formspec_escape(S("Original")) .. "]"
		.. "button[6.63,1.42;1.45,0.62;male;"
		.. minetest.formspec_escape(S("Male")) .. "]"
		.. "button[8.21,1.42;1.45,0.62;female;"
		.. minetest.formspec_escape(S("Female")) .. "]"
		.. "label[5.05,2.15;" .. minetest.formspec_escape(S("Skin tone")) .. "]"
		.. "label[5.05,2.55;" .. minetest.formspec_escape(
			S(skins_array.skin[indexes.skin])) .. "]"
		.. "style[skin_back;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "style[skin_next;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "button[5.05,2.72;0.8,0.58;skin_back;<]"
		.. "box[6.1,2.8;0.45,0.4;" .. skins.skin[skins_array.skin[indexes.skin]] .. "]"
		.. "button[6.8,2.72;0.8,0.58;skin_next;>]"
		.. "label[7.9,2.95;" .. minetest.formspec_escape(S("Skin color")) .. "]"
		.. "label[5.05,3.35;" .. minetest.formspec_escape(S("Outfit")) .. "]"
		.. "label[5.05,3.75;" .. minetest.formspec_escape(
			S(skins_array.tshirt[indexes.tshirt])) .. "]"
		.. "style[tshirt_back;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "style[tshirt_next;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "button[5.05,3.92;0.8,0.58;tshirt_back;<]"
		.. "box[6.1,4.0;0.45,0.4;" .. skins.tshirt[skins_array.tshirt[indexes.tshirt]] .. "]"
		.. "button[6.8,3.92;0.8,0.58;tshirt_next;>]"
		.. "label[7.9,4.15;" .. minetest.formspec_escape(S("Outfit color")) .. "]"
		.. "label[5.05,4.5;" .. minetest.formspec_escape(S("Pants")) .. "]"
		.. "label[5.05,4.9;" .. minetest.formspec_escape(
			S(skins_array.pants[indexes.pants])) .. "]"
		.. "style[pants_back;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "style[pants_next;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "button[5.05,5.07;0.8,0.58;pants_back;<]"
		.. "box[6.1,5.15;0.45,0.4;" .. skins.pants[skins_array.pants[indexes.pants]] .. "]"
		.. "button[6.8,5.07;0.8,0.58;pants_next;>]"
		.. "label[7.9,5.3;" .. minetest.formspec_escape(S("Pants color")) .. "]"
		.. "label[5.05,5.75;" .. minetest.formspec_escape(S("Hair color")) .. "]"
		.. "label[5.05,6.15;" .. minetest.formspec_escape(
			S(skins_array.shoes[indexes.shoes])) .. "]"
		.. "style[shoes_back;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "style[shoes_next;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "button[5.05,6.3;0.8,0.58;shoes_back;<]"
		.. "box[6.1,6.38;0.45,0.4;" .. skins.shoes[skins_array.shoes[indexes.shoes]] .. "]"
		.. "button[6.8,6.3;0.8,0.58;shoes_next;>]"
		.. "style[save;bgcolor=#2e7d32;textcolor=#ffffff;border=false]"
		.. "style[cancel;bgcolor=#455a64;textcolor=#ffffff;border=false]"
		.. "button_exit[6.15,6.88;1.8,0.48;cancel;" .. minetest.formspec_escape(S("Cancel")) .. "]"
		.. "button_exit[8.15,6.88;1.8,0.48;save;" .. minetest.formspec_escape(S("Save")) .. "]"

	minetest.show_formspec(player:get_player_name(), "character_creator", formspec)
end

local function get_size(player, name)
	-- get_attribute may return no value at all, which tonumber rejects
	local value = player:get_attribute("character_creator:" .. name)
	local size = tonumber(value)
	-- written as a positive range check so that NaN is rejected too
	if size and size > 0 and size <= 1 then
		return size
	end
	return skin_default[name]
end

local function load_skin(player)
	skin_indexes[player] = {}
	local gender = player:get_attribute("character_creator:gender")
	if gender ~= "Original" and gender ~= "Male" and gender ~= "Female" then
		gender = skin_default.gender
	end
	player:set_attribute("character_creator:gender", gender)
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
	load_data("shoes")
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
	save_data("shoes")
end

get_texture = function(player)
	local indexes = skin_indexes[player]
	local gender = player:get_attribute("character_creator:gender")
	if gender == "Original" then
		return {bc_core.character_texture(
			skins.skin[skins_array.skin[indexes.skin]],
			skins.tshirt[skins_array.tshirt[indexes.tshirt]],
			skins.pants[skins_array.pants[indexes.pants]])}
	end
	local model_name = model_for(gender)
	local model = bc_core.registered_player_models[model_name]
	local textures = table.copy(model.textures)
	local function tint(index, color)
		textures[index] = textures[index] .. "^[colorize:" .. color .. ":160"
	end
	local skin_color = skins.skin[skins_array.skin[indexes.skin]]
	for _, index in ipairs(model.texture_layers.skin) do
		tint(index, skin_color)
	end
	tint(model.texture_layers.hair, skins.shoes[skins_array.shoes[indexes.shoes]])
	tint(model.texture_layers.outfit, skins.tshirt[skins_array.tshirt[indexes.tshirt]])
	tint(model.texture_layers.pants, skins.pants[skins_array.pants[indexes.pants]])
	return textures
end

local function change_skin(player)
	local width   = get_size(player, "width")
	local height  = get_size(player, "height")
	local gender = player:get_attribute("character_creator:gender")
	local model_name = model_for(gender)
	bc_core.player_set_model(player, model_name)
	bc_core.player_set_textures(player, get_texture(player))
	player:set_properties({visual_size = {x = width, y = height, z = width}})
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
			gender = player:get_attribute("character_creator:gender"),
			width = player:get_attribute("character_creator:width"),
			height = player:get_attribute("character_creator:height"),
			indexes = table.copy(indexes)
		}
	end

	-- Gender
	do
		if fields.original then
			player:set_attribute("character_creator:gender", "Original")
		end

		if fields.male then
			player:set_attribute("character_creator:gender", "Male")
		end

		if fields.female then
			player:set_attribute("character_creator:gender", "Female")
		end
	end

	-- Switch skin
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

		for field in pairs(fields) do
			if field:find("_back$") then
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
			player:set_attribute("character_creator:gender", temp.gender)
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
			player:set_attribute("character_creator:gender", temp.gender)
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
