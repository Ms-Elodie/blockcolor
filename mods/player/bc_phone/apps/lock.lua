-- The BlockColor OS start-up screen, the unlock screen and the closing animation.
-- The game is told when the phone closes, but not when it opens. The start-up
-- and unlock animations are therefore laid over the page in advance: they play
-- as soon as the inventory key is pressed, then turn transparent. Animated
-- images let clicks through, so the page underneath can be used at once.
local refresh = ...

-- "boot" until the phone is first used, then "closed" each time it is shut.
local pending = {}
local lock = {}

local frames = 40

-- A strip of frames: the given screens first, then nothing. Animations loop,
-- so the transparent part is long.
local function strip(images, width, height)
	local texture = ("[combine:%dx%d"):format(width, height * frames)
	for index, image in ipairs(images) do
		texture = texture .. (":0,%d=%s"):format((index - 1) * height, image)
	end
	return minetest.formspec_escape(texture)
end

local function overlay(player, state)
	local layout = bc_core.phone_layout(player)
	local screen_width, screen_height = 6.4, 11.6
	local suffix, width, height, bar_x, bar_y = "", 64, 116, 20, 90
	if layout then
		screen_width, screen_height = layout.width, layout.height
		suffix, width, height, bar_x, bar_y = "_wide", 128, 72, 52, 63
	end
	local area = ("animated_image[0,0;%.2f,%.2f;"):format(screen_width, screen_height)
	if state == "boot" then
		local splash = "bc_phone_splash" .. suffix .. ".png"
		return area .. "boot;" .. strip({splash, splash}, width, height) .. ";40;800]"
			.. ("animated_image[%.2f,%.2f;%.2f,%.2f;loading;bc_phone_bar.png;320;100]"):format(
				bar_x / width * screen_width, bar_y / height * screen_height,
				24 / width * screen_width, 2 / height * screen_height)
	end
	return area .. "unlock;" .. strip({"bc_phone_lock_closed" .. suffix .. ".png",
		"bc_phone_lock_open" .. suffix .. ".png"}, width, height) .. ";40;600]"
end

-- A short animation of the screen switching off.
local function switch_off(player)
	if not minetest.show_formspec then return end
	local name = player:get_player_name()
	local layout = bc_core.phone_layout(player)
	local size = "6.4,11.6"
	if layout then size = ("%.2f,%.2f"):format(layout.width, layout.height) end
	local back = bc_core.wallpaper_texture(bc_core.get_wallpaper(player), layout ~= nil)
	minetest.show_formspec(name, "bc_phone:closing",
		"formspec_version[4]size[" .. size .. "]padding[0.05,0.01]no_prepend[]"
		.. "bgcolor[#00000000;false]"
		.. "background[0,0;" .. size .. ";" .. minetest.formspec_escape(back) .. "]"
		.. "animated_image[0,0;" .. size .. ";off;bc_phone_off"
		.. (layout and "_wide" or "") .. ".png;8;60]")
	minetest.after(0.45, minetest.close_formspec, name, "bc_phone:closing")
end

function lock.decorate(player, formspec)
	local state = pending[player:get_player_name()]
	return state and formspec .. overlay(player, state) or formspec
end

function lock.pending(player)
	return pending[player:get_player_name()]
end

function lock.boot(player)
	pending[player:get_player_name()] = "boot"
end

-- The game calls these handlers in reverse order of registration, and stops at
-- the first that returns true. Registered once all mods are loaded, this one runs
-- first, so that a used page no longer carries an animation. It lets the others
-- run: they may redraw the page, or pause a game.
local function on_fields(player, formname, fields)
	if formname ~= "" then return end
	local name = player:get_player_name()
	if fields.quit then
		pending[name] = "closed"
		switch_off(player)
		-- Leaving a computer gives the phone back as it was.
		if not (inventory_plus.close_computer and inventory_plus.close_computer(player)) then
			refresh(player)
		end
	elseif pending[name] then
		-- Some buttons do not redraw the page: send it again without animation,
		-- or it would replay at the next opening.
		pending[name] = nil
		refresh(player)
	end
end

minetest.register_on_mods_loaded(function()
	minetest.register_on_player_receive_fields(on_fields)
end)

minetest.register_on_leaveplayer(function(player)
	pending[player:get_player_name()] = nil
end)

return lock
