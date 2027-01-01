local minetest = minetest
local S = minetest.get_translator("bc_inventory_plus")

local settings = {}

local function player_size(player)
	if character_creator and character_creator.get_size then
		return character_creator.get_size(player)
	end
	local value = player:get_attribute("bc_character_creator:height")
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

-- Row sizes and control offsets: the portrait phone, then the landscape screen
-- with buttons large enough for fingers.
local narrow_row = {width = 5.6, height = 1.25, down = 3.15, value = 4.05, up = 4.85,
	button = "0.62,0.42", toggle = "2.32,0.42", button_y = 0.8, text_y = 1.01,
	message = 2.4}
local wide_row = {width = 7.8, height = 2.2, down = 3.9, value = 5.55, up = 6.4,
	button = "1.2,0.85", toggle = "3.7,0.85", button_y = 1.15, text_y = 1.57,
	message = 3.9}

local function row_base(formspec, row, x, y, title, description)
	return formspec
		.. "box[" .. x .. "," .. y .. ";" .. row.width .. "," .. row.height .. ";#1B2738]"
		.. "box[" .. x .. "," .. y .. ";0.08," .. row.height .. ";#00BCD4]"
		.. "label[" .. (x + 0.22) .. "," .. (y + 0.22) .. ";"
		.. minetest.formspec_escape(S(title)) .. "]"
		.. "label[" .. (x + 0.22) .. "," .. (y + 0.57) .. ";"
		.. minetest.formspec_escape(S(description)) .. "]"
end

local function row_button(formspec, row, x, y, offset, size, field, label)
	local area = "[" .. (x + offset) .. "," .. (y + row.button_y) .. ";" .. size .. ";"
	return formspec
		.. "style[" .. field .. ";bgcolor=#31455F;textcolor=#FFFFFF;border=false]"
		.. "box" .. area .. "#31455F]"
		.. "button" .. area .. field .. ";" .. label .. "]"
end

local function row_message(formspec, row, x, y, message)
	return formspec
		.. "label[" .. (x + row.message) .. "," .. (y + row.text_y) .. ";"
		.. minetest.formspec_escape(message) .. "]"
end

local function option_row(formspec, row, x, y, title, description, field, value, disabled)
	formspec = row_base(formspec, row, x, y, title, description)
	if disabled then
		return row_message(formspec, row, x, y, S(disabled))
	end
	formspec = row_button(formspec, row, x, y, row.down, row.button, field .. "_down", "-")
		.. "label[" .. (x + row.value) .. "," .. (y + row.text_y) .. ";"
		.. minetest.formspec_escape(value) .. "]"
	return row_button(formspec, row, x, y, row.up, row.button, field .. "_up", "+")
end

local function toggle_row(formspec, row, x, y, title, description, field, enabled, editable)
	formspec = row_base(formspec, row, x, y, title, description)
	if not editable then
		return row_message(formspec, row, x, y, S("Host only"))
	end
	return row_button(formspec, row, x, y, row.down, row.toggle, field .. "_toggle",
		minetest.formspec_escape(enabled and S("On") or S("Off")))
end

function settings.draw(formspec, player, wide)
	-- One column on the phone, two columns in landscape.
	local row = wide and wide_row or narrow_row
	local function at(index)
		if wide then
			return 0.8 + math.floor((index - 1) / 3) * 8.2, 1.5 + (index - 1) % 3 * 2.4
		end
		return 0.4, 1.5 + (index - 1) * 1.35
	end
	local city = city_api()
	local can_edit_world = can_change_world(player)
	local music_disabled = blockcolor_music and blockcolor_music.is_enabled
		and not blockcolor_music.is_enabled()

	local size = player_size(player)
	local x, y = at(1)
	formspec = option_row(formspec, row, x, y, "Player size",
		"Change character size.", "settings_size",
		string.format("%.1f", size))
	x, y = at(2)
	formspec = option_row(formspec, row, x, y, "Music volume",
		"Background music level.", "settings_music",
		percentage(music_gain(player)), music_disabled and "Disabled by server" or nil)

	local ambience_gain = city and city.get_ambience_gain
		and city.get_ambience_gain(player) or 1
	x, y = at(3)
	formspec = option_row(formspec, row, x, y, "City ambience",
		"Bird and rain volume.", "settings_ambience",
		percentage(ambience_gain), not city and "Unavailable" or nil)

	x, y = at(4)
	if city and city.get_traffic_enabled then
		formspec = toggle_row(formspec, row, x, y, "City traffic",
			"Toggle automatic cars.", "settings_traffic",
			city.get_traffic_enabled(), can_edit_world)
	else
		formspec = toggle_row(formspec, row, x, y, "City traffic",
			"Toggle automatic cars.", "settings_traffic", false, false)
	end

	x, y = at(5)
	if city and city.get_weather_enabled then
		formspec = toggle_row(formspec, row, x, y, "Weather effects",
			"Enable rain and particles.", "settings_weather",
			city.get_weather_enabled(), can_edit_world)
	else
		formspec = toggle_row(formspec, row, x, y, "Weather effects",
			"Enable rain and particles.", "settings_weather", false, false)
	end

	x, y = at(6)
	if city and city.get_population_limit then
		formspec = option_row(formspec, row, x, y, "Village residents",
			"Maximum village population.", "settings_population",
			tostring(city.get_population_limit()), not can_edit_world and "Host only" or nil)
	else
		formspec = option_row(formspec, row, x, y, "Village residents",
			"Maximum village population.", "settings_population",
			"Unavailable", "Unavailable")
	end

	local back, size_back, saved_x, saved_y = "0.5,10.4", "0.65,0.65", 1.35, 10.35
	local infos = "0.4,9.62;5.6,0.65"
	if wide then
		back, size_back, saved_x, saved_y = "0.8,8.75", "0.9,0.9", 6.5, 8.95
		infos = "12.4,8.75;4.8,0.9"
	end
	formspec = formspec
		.. "box[" .. infos .. ";#455A64]"
		.. "button[" .. infos .. ";infos;" .. minetest.formspec_escape(S("Infos")) .. "]"
		.. "image_button[" .. back .. ";" .. size_back .. ";gauche.png;main;]"
		.. "tooltip[main;" .. minetest.formspec_escape(S("Back to Menu")) .. "]"
		.. bc_core.gui_caption(saved_x, saved_y, 4.6, 0.8, "saved",
			S("Changes are saved automatically."), player)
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
