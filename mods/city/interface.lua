return function(city)
	local core = core
	local S = city.S
	local generation_viewers = {}

	local function give_wand(player)
		local inventory = player:get_inventory()
		if not inventory:contains_item("main", "city:wand") then
			inventory:add_item("main", "city:wand")
		end
	end
	city.give_wand = give_wand

	-- Players looking at the village page inside the phone (the inventory menu).
	local phone_viewers = {}

	-- The phone page goes back to the home screen; the window opened by the
	-- wand or /city closes instead.
	local function village_form(phone, player)
		local timeofday = core.get_timeofday()
		local time_label = (timeofday < 0.21 or timeofday > 0.79)
			and S("Night") or S("Day")
		local weather_label = city.weather == "rain" and S("Rain") or S("Sunny")
		local form = bc_core.gui_phone(S("Village and weather"),
			phone and "main" or "close", not phone, player)
		local function card(x, y, field, icon, label)
			local escaped_label = core.formspec_escape(S(label))
			return ("box[%f,%f;2.65,2.1;#26364C]"
				.. "box[%f,%f;0.07,2.1;%s]"
				.. "image_button[%f,%f;1,1;%s;%s;]"
				.. "label[%f,%f;%s]"
				.. "tooltip[%s;%s]"):format(
					x, y, x, y, bc_core.gui_accent_color,
					x + 0.82, y + 0.12, icon, field,
					x + 0.35, y + 1.48, escaped_label,
					field, escaped_label)
		end
		local bottom_button = ("box[0.45,9.4;5.5,0.75;#455A64]"
			.. "%s[0.45,9.4;5.5,0.75;%s;%s]")
			:format(phone and "button" or "button_exit", phone and "main" or "close",
				core.formspec_escape(phone and S("Back to menu") or S("Close")))
		return form
			.. card(0.45, 1.8, "day", "city_weather_day.png", "Day")
			.. card(3.3, 1.8, "night", "city_weather_night.png", "Night")
			.. card(0.45, 4.2, "sunny", "city_weather_sunny.png", "Sunny")
			.. card(3.3, 4.2, "rain", "city_weather_rain.png", "Rain")
			.. bc_core.gui_caption(0.45, 6.8, 5.5, 1, "current",
				S("Current: @1 weather, @2", weather_label, time_label))
			.. bottom_button
	end

	local function main_menu(name)
		core.show_formspec(name, "city:menu",
			village_form(false, core.get_player_by_name(name)))
	end

	local function show_phone_page(player)
		phone_viewers[player:get_player_name()] = true
		inventory_plus.set_inventory_formspec(player, village_form(true, player))
	end

	function city.show_generation_screen(player_or_name)
		local name = type(player_or_name) == "string"
			and player_or_name or player_or_name:get_player_name()
		if not core.get_player_by_name(name) then return end
		generation_viewers[name] = true
		core.show_formspec(name, "city:generation",
			"formspec_version[4]size[8,4]no_prepend[]"
			.. "bgcolor[#000000;true;#000000]"
			.. "style_type[label;textcolor=#FFFFFF]"
			.. "label[1.75,1.35;Welcome to BlockColor City]"
			.. "label[1.15,2.1;" .. core.formspec_escape(S(
				"Your city is getting ready to welcome you...")) .. "]")
	end

	function city.close_generation_screens()
		for name in pairs(generation_viewers) do
			core.close_formspec(name, "city:generation")
		end
		generation_viewers = {}
	end

	local function use_wand(stack, player, pointed)
		if not pointed then
			main_menu(player:get_player_name())
			return stack
		end
		if pointed.type == "object" then
			local entity = pointed.ref:get_luaentity()
			if entity and entity.name == "city:resident" then
				city.show_resident_menu(player, entity)
			end
		elseif pointed.type == "node" then
			local activity = city.activity(pointed.under)
			if activity then
				activity.pos = pointed.under
				city.order(player, activity)
			else
				city.order(player, {pos = pointed.above, label = S("Go here"), floor = true})
			end
		else
			main_menu(player:get_player_name())
		end
		return stack
	end

	core.register_craftitem("city:wand", {
		description = S("City wand (control residents)"),
		inventory_image = "doors.png^[colorize:#FFFF00:120",
		stack_max = 1,
		on_use = use_wand,
		on_secondary_use = function(stack, player)
			main_menu(player:get_player_name())
			return stack
		end,
	})

	core.register_chatcommand("city", {
		params = "[create | cars | animals | weather rain|clear]",
		description = S("City menu, additional city, traffic, animals, or weather."),
		func = function(name, param)
			local player = core.get_player_by_name(name)
			if not player then return false end
			if param == "" then
				give_wand(player)
				main_menu(name)
				return true
			end
			if not core.is_singleplayer() and not core.check_player_privs(name, {server = true}) then
				return false, S("You need the 'server' privilege in multiplayer.")
			end
			if param == "create" then
				return city.create(name, player:get_pos(), {additional = true})
			end
			if param == "cars" and core.registered_entities["city:car"] then
				if not city.traffic_enabled then
					return false, S("City traffic is disabled in game settings.")
				end
				local site = city.sites[#city.sites]
				if not site then return false, S("Build a city first.") end
				site.blocks = site.blocks or {site.origin}
				local block_index = #site.blocks
				city.spawn_cars(site, block_index)
				return true, S("Cars added to the latest city.")
			end
			if param == "animals" then
				local site = city.sites[#city.sites]
				if not site then return false, S("Build a city first.") end
				if not city.spawn_village_animals(site) then
					return false, S("City animals are unavailable or could not be spawned.")
				end
				return true, S("Animals added to the latest city.")
			end
			if param == "weather rain" or param == "weather clear" then
				local weather = param:match("^weather (%a+)$")
				if not city.set_weather or not city.set_weather(weather) then
					return false, S("The weather could not be changed.")
				end
				return true, S("Weather changed to @1.", weather)
			end
			return false, S(
				"Use: /city, /city create, /city cars, /city animals, /city weather rain|clear")
		end,
	})

	core.register_on_player_receive_fields(function(player, form, fields)
		local name = player:get_player_name()
		if form == "city:generation" then
			generation_viewers[name] = nil
			if city.building then
				city.show_generation_screen(name)
			end
			return true
		elseif form == "city:talk" then
			local self = city.find_resident(city.target[name])
			if not self then
				core.close_formspec(name, form)
				return true
			end
			if fields.hello or fields.how then
				local topic = fields.hello and "hello" or "how"
				core.chat_send_all(S("@1: @2", self.name_, city.talk_reply(self, topic)))
				city.show_talk_menu(player, self)
			elseif fields.goodbye then
				core.chat_send_all(S("@1: @2",
					self.name_, city.talk_reply(self, "goodbye")))
			end
			return true
		elseif form == "city:resident" then
			local self = city.find_resident(city.target[name])
			if not self then return true end
			if fields.talk then
				city.show_talk_menu(player, self)
				return true
			end
			if fields.select then city.selected[name] = city.resident_id(self) end
			if fields.stop then
				city.stop_resident(self)
			end
			for i, item in ipairs(city.social_actions) do
				if fields["social_" .. i] then
					city.order(player, {
						other = self.name_,
						social = i,
						label = item[1],
					})
				end
			end
			return true
		elseif form == "city:menu" or (form == "" and phone_viewers[name]) then
			if form == "" and (fields.main or fields.quit) then
				phone_viewers[name] = nil
				-- Reopening the phone after closing it shows the home screen.
				if fields.quit then
					inventory_plus.set_inventory_formspec(player,
						inventory_plus.get_formspec(player, "main"))
				end
				return
			end
			local refresh_menu = false
			if (fields.day or fields.night or fields.sunny or fields.rain)
					and not city.can_change_world_settings(player) then
				core.chat_send_player(name,
					S("Only the host or a server administrator can change this."))
				return true
			end
			if fields.day then core.set_timeofday(0.3) end
			if fields.night then core.set_timeofday(0.85) end
			if fields.day or fields.night then refresh_menu = true end
			if fields.sunny or fields.rain then
				local weather = fields.rain and "rain" or "clear"
				if not city.set_weather or not city.set_weather(weather) then
					core.chat_send_player(name, S("The weather could not be changed."))
				end
				refresh_menu = true
			end
			if refresh_menu then
				if form == "" then
					show_phone_page(player)
				else
					main_menu(name)
				end
			end
			return true
		end
	end)

	core.register_on_leaveplayer(function(player)
		local name = player:get_player_name()
		city.selected[name], city.target[name] = nil, nil
		generation_viewers[name] = nil
		phone_viewers[name] = nil
	end)

	if inventory_plus then
		inventory_plus.open_city_menu = show_phone_page
	end
end
