return function(city)
	local core = core
	local S = city.S
	local storage = core.get_mod_storage()
	local music_gain = tonumber(core.settings:get("blockcolor_city_ambience_gain")) or 0.18
	music_gain = math.max(0, math.min(0.4, music_gain))
	local saved_weather = storage:get_string("city_weather_enabled")
	local weather_enabled = saved_weather == ""
		and core.settings:get_bool("blockcolor_city_weather") ~= false
		or saved_weather == "true"
	local handles, rain_spawners = {}, {}
	local warned_sounds = {}
	local state = storage:get_string("city_weather")
	if state ~= "rain" then state = "clear" end
	if not weather_enabled then state = "clear" end
	local remaining = tonumber(storage:get_string("city_weather_remaining"))
	if not remaining or remaining <= 0 then
		remaining = state == "rain" and math.random(120, 240) or math.random(300, 600)
	end
	city.weather = state

	local function stop_handle(name, kind)
		local player_handles = handles[name]
		if player_handles and player_handles[kind] then
			core.sound_stop(player_handles[kind])
			player_handles[kind] = nil
		end
	end

	local function stop_rain_particles(name)
		local id = rain_spawners[name]
		if id then
			core.delete_particlespawner(id)
			rain_spawners[name] = nil
		end
	end

	local function play_loop(player, kind, sound, gain, distance)
		local name = player:get_player_name()
		handles[name] = handles[name] or {}
		if handles[name][kind] then return end
		local handle = core.sound_play(sound, {
			to_player = name,
			object = player,
			gain = gain,
			max_hear_distance = distance,
			loop = true,
		})
		if handle then
			handles[name][kind] = handle
		elseif not warned_sounds[sound] then
			warned_sounds[sound] = true
			city.log("warning", "Could not start ambience sound " .. sound .. ".")
		end
	end

	local function near_village(pos)
		for _, site in ipairs(city.sites) do
			if site.plot_width and site.plot_depth then
				local dx = math.max(site.origin.x - pos.x,
					pos.x - (site.origin.x + site.plot_width), 0)
				local dz = math.max(site.origin.z - pos.z,
					pos.z - (site.origin.z + site.plot_depth), 0)
				if dx * dx + dz * dz <= 80 * 80 then
					return true
				end
			end
			for _, block in ipairs(site.blocks or {site.origin}) do
				local dx, dz = pos.x - block.x, pos.z - block.z
				if dx * dx + dz * dz <= 80 * 80 then
					return true
				end
			end
		end
		return false
	end

	local function rain_particles(player, name)
		if rain_spawners[name] then return end
		rain_spawners[name] = core.add_particlespawner({
			amount = 36000,
			time = 1800,
			minpos = {x = -8, y = 6, z = -8},
			maxpos = {x = 8, y = 12, z = 8},
			minvel = {x = -0.5, y = -13, z = -0.5},
			maxvel = {x = 0.5, y = -10, z = 0.5},
			minacc = {x = 0, y = -2, z = 0},
			maxacc = {x = 0, y = -1, z = 0},
			minexptime = 0.7,
			maxexptime = 1.2,
			minsize = 1,
			maxsize = 2,
			texture = "city_rain_drop.png",
			collisiondetection = true,
			collision_removal = true,
			attached = player,
		})
	end

	local function update_player(player)
		local name = player:get_player_name()
		local pos = player:get_pos()
		if not pos then return end
		local raining = weather_enabled and city.weather == "rain"
		if bc_core and bc_core.set_clouds then bc_core.set_clouds(player, raining) end
		local daytime = core.get_timeofday() > 0.21 and core.get_timeofday() < 0.79
		local birds = not raining and daytime and near_village(pos)
		local saved_gain = player:get_attribute("blockcolor:city_ambience_gain")
		local gain = tonumber(saved_gain)
		if gain == nil then gain = 1 end
		gain = math.max(0, math.min(1, gain))

		if raining then
			play_loop(player, "rain", "city_rain_loop",
				music_gain * gain * 0.72, 24)
			rain_particles(player, name)
		else
			stop_handle(name, "rain")
			stop_rain_particles(name)
		end

		if birds then
			play_loop(player, "birds", "city_birds_loop",
				music_gain * gain * 0.52, 18)
		else
			stop_handle(name, "birds")
		end
	end

	local function persist_weather()
		storage:set_string("city_weather", city.weather)
		storage:set_string("city_weather_remaining", tostring(math.floor(remaining)))
	end

	function city.get_ambience_gain(player)
		local saved_gain = player:get_attribute("blockcolor:city_ambience_gain")
		local gain = tonumber(saved_gain)
		if gain == nil then return 1 end
		return math.max(0, math.min(1, gain))
	end

	function city.set_ambience_gain(player, gain)
		gain = tonumber(gain)
		if not player or not player:is_player() or not gain or gain ~= gain then
			return false, S("Invalid city ambience volume.")
		end
		gain = math.max(0, math.min(1, gain))
		player:set_attribute("blockcolor:city_ambience_gain",
			string.format("%.2f", gain))
		local name = player:get_player_name()
		stop_handle(name, "rain")
		stop_handle(name, "birds")
		update_player(player)
		return true
	end

	function city.get_weather_enabled()
		return weather_enabled
	end

	function city.set_weather_enabled(player, enabled)
		if not city.can_change_world_settings(player) then
			return false, S("Only the host or a server administrator can change this.")
		end
		if type(enabled) ~= "boolean" then
			return false, S("Invalid weather setting.")
		end
		if weather_enabled == enabled then return true end
		weather_enabled = enabled
		storage:set_string("city_weather_enabled", enabled and "true" or "false")
		if not enabled then
			city.weather = "clear"
			remaining = math.random(600, 900)
			persist_weather()
		end
		for _, player in ipairs(core.get_connected_players()) do
			update_player(player)
		end
		return true
	end

	function city.set_weather(weather, duration)
		if weather ~= "clear" and weather ~= "rain" then
			city.log("warning", "Rejected unknown weather state " .. tostring(weather) .. ".")
			return false
		end
		if not weather_enabled and weather == "rain" then
			city.log("warning", "Rain is disabled by the server setting.")
			return false
		end
		city.weather = weather
		remaining = math.max(30, tonumber(duration) or math.random(
			weather == "rain" and 120 or 600, weather == "rain" and 240 or 900))
		persist_weather()
		for _, player in ipairs(core.get_connected_players()) do
			update_player(player)
		end
		return true
	end

	core.register_on_joinplayer(function(player)
		core.after(3, function()
			if player:get_pos() then update_player(player) end
		end)
	end)

	core.register_on_leaveplayer(function(player)
		local name = player:get_player_name()
		stop_handle(name, "rain")
		stop_handle(name, "birds")
		stop_rain_particles(name)
		handles[name] = nil
	end)

	local weather_timer, player_timer = 0, 0
	core.register_globalstep(function(dtime)
		weather_timer = weather_timer + dtime
		player_timer = player_timer + dtime
		if weather_timer >= 15 then
			remaining = remaining - weather_timer
			weather_timer = 0
			if remaining <= 0 then
				if city.weather == "rain" then
					city.set_weather("clear", math.random(600, 900))
				elseif weather_enabled and math.random() < 0.28 then
					city.set_weather("rain", math.random(120, 240))
				else
					city.set_weather("clear", math.random(600, 900))
				end
			else
				persist_weather()
			end
		end
		if player_timer >= 8 then
			player_timer = 0
			for _, player in ipairs(core.get_connected_players()) do
				update_player(player)
			end
		end
	end)
end
