local minetest = minetest
local S = minetest.get_translator("inventory_plus")

local settings = {}

local function player_size(player)
	if character_creator and character_creator.get_size then
		return character_creator.get_size(player)
	end
	local value = player:get_attribute("character_creator:height")
	return tonumber(value) or 3.8
end

local function music_gain(player)
	if blockcolor_music and blockcolor_music.get_gain then
		return blockcolor_music.get_gain(player)
	end
	local value = player:get_attribute("blockcolor:music_gain")
	local gain = tonumber(value) or 1
	return math.max(0, math.min(1, gain))
end

local function city_api()
	return blockcolor_city
end

local function can_change_world(player)
	local city = city_api()
	return city and city.can_change_world_settings
		and city.can_change_world_settings(player) or false
end

local function percentage(value)
	return tostring(math.floor(value * 100 + 0.5)) .. "%"
end

local function option_row(formspec, y, title, description, field, value, disabled)
	local x, width, height = 0.4, 5.6, 1.3
	formspec = formspec
		.. "box[" .. x .. "," .. y .. ";" .. width .. "," .. height .. ";#1B2738]"
		.. "box[" .. x .. "," .. y .. ";0.08," .. height .. ";#00BCD4]"
		.. "label[0.62," .. (y + 0.22) .. ";"
		.. minetest.formspec_escape(S(title)) .. "]"
		.. "label[0.62," .. (y + 0.57) .. ";"
		.. minetest.formspec_escape(S(description)) .. "]"

	if disabled then
		formspec = formspec
			.. "label[2.8," .. (y + 1.01) .. ";"
			.. minetest.formspec_escape(S(disabled)) .. "]"
		return formspec
	end

	local down, up = field .. "_down", field .. "_up"
	formspec = formspec
		.. "style[" .. down .. ";bgcolor=#31455F;textcolor=#FFFFFF;border=false]"
		.. "style[" .. up .. ";bgcolor=#31455F;textcolor=#FFFFFF;border=false]"
		.. "box[3.55," .. (y + 0.8) .. ";0.62,0.42;#31455F]"
		.. "button[3.55," .. (y + 0.8) .. ";0.62,0.42;" .. down .. ";-]"
		.. "label[4.45," .. (y + 1.01) .. ";"
		.. minetest.formspec_escape(value) .. "]"
		.. "box[5.25," .. (y + 0.8) .. ";0.62,0.42;#31455F]"
		.. "button[5.25," .. (y + 0.8) .. ";0.62,0.42;" .. up .. ";+]"
	return formspec
end

local function toggle_row(formspec, y, title, description, field, enabled, editable)
	local x, width, height = 0.4, 5.6, 1.3
	local value = enabled and S("On") or S("Off")
	formspec = formspec
		.. "box[" .. x .. "," .. y .. ";" .. width .. "," .. height .. ";#1B2738]"
		.. "box[" .. x .. "," .. y .. ";0.08," .. height .. ";#00BCD4]"
		.. "label[0.62," .. (y + 0.22) .. ";"
		.. minetest.formspec_escape(S(title)) .. "]"
		.. "label[0.62," .. (y + 0.57) .. ";"
		.. minetest.formspec_escape(S(description)) .. "]"
	if editable then
		local field_name = field .. "_toggle"
		formspec = formspec
			.. "style[" .. field_name
			.. ";bgcolor=#31455F;textcolor=#FFFFFF;border=false]"
			.. "box[3.55," .. (y + 0.8) .. ";2.32,0.42;#31455F]"
			.. "button[3.55," .. (y + 0.8) .. ";2.32,0.42;"
			.. field_name .. ";" .. minetest.formspec_escape(value) .. "]"
	else
		formspec = formspec
			.. "label[2.8," .. (y + 1.01) .. ";"
			.. minetest.formspec_escape(S("Host only")) .. "]"
	end
	return formspec
end

function settings.draw(formspec, player)
	local city = city_api()
	local can_edit_world = can_change_world(player)
	local music_disabled = blockcolor_music and blockcolor_music.is_enabled
		and not blockcolor_music.is_enabled()

	local size = player_size(player)
	formspec = option_row(formspec, 1.5, "Player size",
		"Change character size.", "settings_size",
		string.format("%.1f", size))
	formspec = option_row(formspec, 2.9, "Music volume",
		"Background music level.", "settings_music",
		percentage(music_gain(player)), music_disabled and "Disabled by server" or nil)

	local ambience_gain = city and city.get_ambience_gain
		and city.get_ambience_gain(player) or 1
	formspec = option_row(formspec, 4.3, "City ambience",
		"Bird and rain volume.", "settings_ambience",
		percentage(ambience_gain), not city and "Unavailable" or nil)

	if city and city.get_traffic_enabled then
		formspec = toggle_row(formspec, 5.7, "City traffic",
			"Toggle automatic cars.", "settings_traffic",
			city.get_traffic_enabled(), can_edit_world)
	else
		formspec = toggle_row(formspec, 5.7, "City traffic",
			"Toggle automatic cars.", "settings_traffic", false, false)
	end

	if city and city.get_weather_enabled then
		formspec = toggle_row(formspec, 7.1, "Weather effects",
			"Enable rain and particles.", "settings_weather",
			city.get_weather_enabled(), can_edit_world)
	else
		formspec = toggle_row(formspec, 7.1, "Weather effects",
			"Enable rain and particles.", "settings_weather", false, false)
	end

	if city and city.get_population_limit then
		formspec = option_row(formspec, 8.5, "Village residents",
			"Maximum village population.", "settings_population",
			tostring(city.get_population_limit()), not can_edit_world and "Host only" or nil)
	else
		formspec = option_row(formspec, 8.5, "Village residents",
			"Maximum village population.", "settings_population",
			"Unavailable", "Unavailable")
	end

	formspec = formspec
		.. "image_button[0.5,10;0.7,0.7;gauche.png;main;]"
		.. "tooltip[main;" .. minetest.formspec_escape(S("Back to Menu")) .. "]"
		.. bc_core.gui_caption(1.35, 10, 4.6, 0.8, "saved",
			S("Changes are saved automatically."))
	return formspec
end

local function refresh(player)
	inventory_plus.set_inventory_formspec(player,
		inventory_plus.get_formspec(player, "settings"))
end

function settings.handle(player, fields)
	local size = player_size(player)
	if fields.settings_size_down or fields.settings_size_up then
		local direction = fields.settings_size_up and 1 or -1
		local updated = math.max(1, math.min(5, size + direction * 0.1))
		updated = math.floor(updated * 10 + 0.5) / 10
		local ok = character_creator and character_creator.set_size
			and character_creator.set_size(player, updated)
		if not ok then
			minetest.chat_send_player(player:get_player_name(),
				S("Could not change the player size."))
		end
		refresh(player)
		return true
	end

	if fields.settings_music_down or fields.settings_music_up then
		if not blockcolor_music or not blockcolor_music.set_gain then
			minetest.chat_send_player(player:get_player_name(),
				S("Music settings are unavailable."))
		else
			local direction = fields.settings_music_up and 1 or -1
			local updated = math.max(0, math.min(1,
				music_gain(player) + direction * 0.1))
			local ok, err = blockcolor_music.set_gain(player,
				math.floor(updated * 10 + 0.5) / 10)
			if not ok then
				minetest.chat_send_player(player:get_player_name(),
					err or S("Could not change the music volume."))
			end
		end
		refresh(player)
		return true
	end

	if fields.settings_ambience_down or fields.settings_ambience_up then
		local city = city_api()
		if not city or not city.set_ambience_gain then
			minetest.chat_send_player(player:get_player_name(),
				S("City ambience settings are unavailable."))
		else
			local current = city.get_ambience_gain(player)
			local direction = fields.settings_ambience_up and 1 or -1
			local updated = math.max(0, math.min(1, current + direction * 0.1))
			local ok, err = city.set_ambience_gain(player,
				math.floor(updated * 10 + 0.5) / 10)
			if not ok then
				minetest.chat_send_player(player:get_player_name(),
					err or S("Could not change the city ambience volume."))
			end
		end
		refresh(player)
		return true
	end

	local city = city_api()
	if fields.settings_traffic_toggle then
		if not city or not city.set_traffic_enabled then
			minetest.chat_send_player(player:get_player_name(),
				S("City traffic settings are unavailable."))
		else
			local ok, err = city.set_traffic_enabled(player,
				not city.get_traffic_enabled())
			if not ok and err then
				minetest.chat_send_player(player:get_player_name(), err)
			end
		end
		refresh(player)
		return true
	end

	if fields.settings_weather_toggle then
		if not city or not city.set_weather_enabled then
			minetest.chat_send_player(player:get_player_name(),
				S("Weather settings are unavailable."))
		else
			local ok, err = city.set_weather_enabled(player,
				not city.get_weather_enabled())
			if not ok and err then
				minetest.chat_send_player(player:get_player_name(), err)
			end
		end
		refresh(player)
		return true
	end

	if fields.settings_population_down or fields.settings_population_up then
		if not city or not city.set_population_limit then
			minetest.chat_send_player(player:get_player_name(),
				S("Village population settings are unavailable."))
		else
			local direction = fields.settings_population_up and 1 or -1
			local updated = math.max(0, math.min(48,
				city.get_population_limit() + direction))
			local ok, err = city.set_population_limit(player, updated)
			if not ok and err then
				minetest.chat_send_player(player:get_player_name(), err)
			end
		end
		refresh(player)
		return true
	end
	return false
end

return settings
