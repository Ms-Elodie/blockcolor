return function(city)
	local core = core
	local S = city.S
	local pending_builds = {}
	local generation_viewers = {}

	local function give_wand(player)
		local inventory = player:get_inventory()
		if not inventory:contains_item("main", "city:wand") then
			inventory:add_item("main", "city:wand")
		end
	end
	city.give_wand = give_wand

	local function main_menu(name)
		local form = bc_core.gui_base(6, 8, S("City management"))
			.. "box[0.25,0.65;5.5,6.9;" .. bc_core.gui_panel_color .. "]"
			.. "button_exit[0.5,0.7;5,0.8;build;"
			.. core.formspec_escape(S("Create a new city")) .. "]"
		local function button(y, field, label)
			return ("button_exit[0.5,%f;5,0.8;%s;%s]"):format(
				y, field, core.formspec_escape(S(label)))
		end
		core.show_formspec(name, "city:menu",
			form
			.. button(1.7, "roofs", "Show / hide roofs")
			.. button(2.7, "low", "Low walls")
			.. button(3.7, "high", "High walls")
			.. button(4.7, "day", "Set morning")
			.. button(5.7, "night", "Set night"))
	end

	function city.show_generation_screen(player_or_name)
		local name = type(player_or_name) == "string"
			and player_or_name or player_or_name:get_player_name()
		if not core.get_player_by_name(name) then return end
		generation_viewers[name] = true
		core.show_formspec(name, "city:generation",
			"formspec_version[4]size[8,4]no_prepend[]"
			.. "bgcolor[#000000;true;#000000]"
			.. "label[2.2,1.7;" .. core.formspec_escape(S(
				"Creating your city. Please wait...")) .. "]")
	end

	function city.close_generation_screens()
		for name in pairs(generation_viewers) do
			core.close_formspec(name, "city:generation")
		end
		generation_viewers = {}
	end

	function city.request_build_confirmation(name)
		local player = core.get_player_by_name(name)
		if not player then return false end
		pending_builds[name] = vector.round(player:get_pos())
		local title = #city.sites == 0
			and S("Create the first BlockColor city?")
			or S("Create another BlockColor city?")
		core.show_formspec(name, "city:confirm_build",
			bc_core.gui_base(8, 4, title)
			.. "box[0.25,0.65;7.5,2.1;" .. bc_core.gui_panel_color .. "]"
			.. "label[0.5,0.9;" .. core.formspec_escape(S(
				"Fixed city with homes, services, shops and a park.")) .. "]"
			.. "label[0.5,1.45;" .. core.formspec_escape(S(
				"A mountain wall surrounds the city; no extensions.")) .. "]"
			.. "label[0.5,2;" .. core.formspec_escape(S(
				"Terrain changes; choose open, unprotected space.")) .. "]"
			.. "button_exit[1,3;2.5,0.65;build;"
			.. core.formspec_escape(S("Create city")) .. "]"
			.. "button_exit[4.5,3;2.5,0.65;cancel;"
			.. core.formspec_escape(S("Not now")) .. "]")
		return true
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
		params = "[build yes | cars | animals | weather rain|clear]",
		description = S("City menu, city creation, traffic, animals, or weather."),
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
			if param == "build yes" then
				city.request_build_confirmation(name)
				return true, S("Confirm the city location in the City dialog.")
			end
			if param == "cars" and core.registered_entities["city:car"] then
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
				"Use: /city, /city build yes, /city cars, /city animals, /city weather rain|clear")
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
			if fields.hello then
				city.show_talk_menu(player, self, "hello")
			elseif fields.how then
				city.show_talk_menu(player, self, "how")
			elseif fields.goodbye then
				core.chat_send_player(name, S("@1: @2",
					self.name_, city.talk_reply(self, "goodbye")))
			end
			return true
		elseif form == "city:confirm_build" then
			local origin = pending_builds[name]
			pending_builds[name] = nil
			if fields.build and origin then
				city.create(name, origin)
			elseif fields.cancel then
				core.chat_send_player(name,
					S("No city was created. Use /city build yes when you are ready."))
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
		elseif form == "city:menu" then
			if fields.build then
				city.request_build_confirmation(name)
			elseif fields.day then core.set_timeofday(0.3) end
			if fields.night then core.set_timeofday(0.85) end
			if fields.low or fields.high then
				for _, site in ipairs(city.sites) do
					for _, house in ipairs(site.houses) do
						city.set_walls(house, fields.high ~= nil)
					end
					for _, building in ipairs(site.public_buildings or {}) do
						city.set_walls(building, fields.high ~= nil)
					end
				end
			end
			if fields.roofs then
				for _, site in ipairs(city.sites) do
					site.roofs = not site.roofs
					for _, house in ipairs(site.houses) do city.roof(house, site.roofs) end
					for _, building in ipairs(site.public_buildings or {}) do
						city.roof(building, site.roofs)
					end
				end
				city.save()
			end
			return true
		end
	end)

	core.register_on_leaveplayer(function(player)
		local name = player:get_player_name()
		city.selected[name], city.target[name] = nil, nil
		pending_builds[name] = nil
		generation_viewers[name] = nil
	end)

	if inventory_plus then
		inventory_plus.open_city_menu = function(player)
			main_menu(player:get_player_name())
		end
	end
end
