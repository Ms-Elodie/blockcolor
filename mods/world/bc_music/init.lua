local S = minetest.get_translator("bc_music")
local music_handles = {}
local music_enabled = minetest.settings:get_bool("blockcolor_music_enabled") ~= false
local music_gain = tonumber(minetest.settings:get("blockcolor_music_gain")) or 1.0
music_gain = math.max(0, math.min(1, music_gain))

local function stop_music(name)
	local handle = music_handles[name]
	if handle then
		minetest.sound_stop(handle)
		music_handles[name] = nil
	end
end

local function get_player_gain(player)
	local value = player:get_attribute("blockcolor:music_gain")
	local gain = tonumber(value)
	if gain == nil then gain = music_gain end
	return math.max(0, math.min(1, gain))
end

local function start_music(player)
	local name = player:get_player_name()
	if not music_enabled or player:get_attribute("blockcolor:music") == "off" then
		return false
	end
	local gain = get_player_gain(player)
	if gain <= 0 then return false end
	if music_handles[name] then return true end
	local handle = minetest.sound_play("blockcolor_ambient", {
		to_player = name,
		gain = gain,
		loop = true,
	})
	if not handle then
		minetest.log("warning", "[music] Could not start BlockColor ambient music.")
		return false
	end
	music_handles[name] = handle
	return true
end

blockcolor_music = {
	get_gain = get_player_gain,
	is_enabled = function()
		return music_enabled
	end,
	set_gain = function(player, gain)
		gain = tonumber(gain)
		if not player or not player:is_player() or not gain
				or gain ~= gain then
			return false, S("Invalid music volume.")
		end
		gain = math.max(0, math.min(1, gain))
		player:set_attribute("blockcolor:music_gain", string.format("%.2f", gain))
		local name = player:get_player_name()
		local handle = music_handles[name]
		if handle then
			-- Keep the loop alive at silence so later volume changes resume in place.
			minetest.sound_fade(handle, 5, math.max(gain, 0.001))
		elseif gain > 0 and music_enabled
				and player:get_attribute("blockcolor:music") ~= "off"
				and not start_music(player) then
			return false, S("Music could not be started; check the server log.")
		end
		return true
	end,
}

minetest.register_on_joinplayer(function(player)
	minetest.after(1, function()
		if player:get_player_name() and player:get_pos() then
			start_music(player)
		end
	end)
end)

minetest.register_on_leaveplayer(function(player)
	stop_music(player:get_player_name())
end)

minetest.register_on_shutdown(function()
	for name in pairs(music_handles) do
		stop_music(name)
	end
end)

minetest.register_chatcommand("music", {
	params = "[on|off]",
	description = S("Toggle BlockColor's background music."),
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, S("You must be in the game to change music.") end
		if not music_enabled then
			return false, S("Background music is disabled by the server.")
		end

		param = (param or ""):lower():match("^%s*(.-)%s*$")
		local enabled
		if param == "" then
			enabled = player:get_attribute("blockcolor:music") == "off"
		elseif param == "on" then
			enabled = true
		elseif param == "off" then
			enabled = false
		else
			return false, S("Usage: /music [on|off]")
		end

		player:set_attribute("blockcolor:music", enabled and "on" or "off")
		if enabled then
			if get_player_gain(player) <= 0 then
				return false, S("Set the music volume above zero in Settings first.")
			end
			if not start_music(player) then
				return false, S("Music could not be started; check the server log.")
			end
			return true, S("Background music enabled.")
		end
		stop_music(name)
		return true, S("Background music disabled.")
	end,
})
