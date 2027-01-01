
bc_core = {}

-- GUI related stuff
bc_core.gui_bg = "bgcolor[#080808BB;true]"
bc_core.gui_slots = "listcolors[#00000069;#5A5A5A;#141318;#30434C;#FFF]"
bc_core.gui_panel_color = "#243449"
bc_core.gui_accent_color = "#00BCD4"

function bc_core.gui_base(width, height, title)
	local form = "formspec_version[4]size[" .. width .. "," .. height .. "]"
		.. bc_core.gui_bg
		.. "style_type[label;textcolor=#F5F7FA]"
		.. "style_type[button;bgcolor=#455A64;textcolor=#F5F7FA;border=false]"
	if title then
		form = form
			.. "box[0.12,0.08;" .. (width - 0.24) .. ",0.48;"
			.. bc_core.gui_panel_color .. "]"
			.. "box[0.3,0.24;0.08,0.16;" .. bc_core.gui_accent_color .. "]"
			.. "label[0.55,0.15;" .. minetest.formspec_escape(title) .. "]"
	end
	return form
end

-- Smartphone-shaped screen (6.4 x 11.6), or the whole screen on a touch device
-- held in landscape (see bc_core.phone_layout). The bar at the bottom is a button:
-- it sends `home_field`, and also closes the formspec when `home_closes` is set.
-- Every page must end with bc_core.gui_phone_end(player).
function bc_core.gui_phone(title, home_field, home_closes, player)
	local layout = bc_core.phone_layout(player)
	local wallpaper = bc_core.get_wallpaper(player)
	-- The big logo of BlockColor OS would make the apps hard to read: it is
	-- only shown on the home screen.
	if wallpaper == "os" and not home_closes then wallpaper = "night" end
	-- The computer of a public service has its own background.
	local service = player and player.get_player_name
		and bc_core.computer_screens[player:get_player_name()]
	if type(service) == "string" then wallpaper = "service_" .. service end
	local form
	if layout then
		local size = ("%.2f,%.2f"):format(layout.width, layout.height)
		form = "formspec_version[4]size[" .. size .. "]padding[0,0]no_prepend[]"
			.. "bgcolor[#000000;true]"
			.. "background[0,0;" .. size .. ";" .. bc_core.wallpaper_texture(wallpaper, true) .. "]"
	else
		-- Less padding than usual, so the phone is a bit bigger on the screen.
		form = "formspec_version[4]size[6.4,11.6]padding[0.05,0.01]no_prepend[]"
			.. "bgcolor[#00000000;false]"
			.. "background[0,0;6.4,11.6;" .. bc_core.wallpaper_texture(wallpaper) .. "]"
	end
	form = form
		.. "style_type[label;textcolor=#F5F7FA]"
		.. "style_type[button;bgcolor=#455A64;textcolor=#F5F7FA;border=false]"
	local scale = bc_core.text_scale(player)
	if scale < 1 then
		form = form .. ("style_type[label,button,button_exit,image_button,image_button_exit;"
			.. "font_size=%d]"):format(math.floor(16 * scale))
	end
	local home_area, title_at = "2.2,10.95;2,0.3", "0.55,1.2"
	if layout then
		form = form .. ("container[%.2f,%.2f]"):format(layout.x, layout.y)
		home_area, title_at = "7.3,9.45;3,0.45", "0.5,1.05"
	end
	-- Status bar: the game time and the weather. A tap switches day and night.
	local clock = player and bc_core.clock_text()
	if clock then
		local weather = blockcolor_city and blockcolor_city.weather == "rain" and "rain"
			or (bc_core.is_night() and "night" or "sunny")
		form = form
			.. "style[phone_clock;border=false;bgcolor=#00000000]"
			.. "button[" .. (layout and "0.3,0.15;1.5,0.6" or "0.3,0.18;1.3,0.55")
			.. ";phone_clock;" .. clock .. "]"
		if blockcolor_city then
			form = form .. "image[" .. (layout and "1.85,0.18" or "1.55,0.22")
				.. ";0.45,0.45;city_weather_" .. weather .. ".png]"
		end
	end
	form = form
		.. "style[" .. home_field .. ";border=false]"
		.. (home_closes and "image_button_exit" or "image_button")
		.. "[" .. home_area .. ";bc_phone_home.png;" .. home_field .. ";]"
	if title then
		form = form .. "label[" .. title_at .. ";" .. minetest.formspec_escape(title) .. "]"
	end
	return form
end

-- The game time, rounded to the half hour so the phone is not redrawn all the time.
function bc_core.clock_text()
	local time = minetest.get_timeofday and minetest.get_timeofday()
	if not time then return nil end
	local half_hours = math.floor(time * 48) % 48
	return ("%02d:%02d"):format(math.floor(half_hours / 2), half_hours % 2 * 30)
end

function bc_core.is_night()
	local time = minetest.get_timeofday() or 0.5
	return time < 0.21 or time > 0.79
end

function bc_core.gui_phone_end(player)
	return bc_core.phone_layout(player) and "container_end[]" or ""
end

-- Returns the full-screen canvas for players using touch controls in landscape,
-- or nil for the portrait phone. Players can also force it, to try it on a
-- computer (see the wallpaper page). Pages are laid out in a 17.6 x 10 area which
-- is placed at (x, y) in the middle of the canvas.
-- Players using a computer, which is always wide: true, or the public service
-- the computer belongs to.
bc_core.computer_screens = {}

function bc_core.phone_layout(player)
	if not player then return nil end
	local forced = player:get_attribute("blockcolor:landscape") == "on"
		or player.get_player_name and bc_core.computer_screens[player:get_player_name()]
	local info = minetest.get_player_window_information
		and minetest.get_player_window_information(player:get_player_name())
	local landscape = info and info.size.x > info.size.y
	if not forced and not (landscape and info.touch_controls) then
		return nil
	end
	local ratio = landscape and info.size.x / info.size.y or 16 / 9
	local height = math.max(10, 17.6 / ratio,
		info and info.max_formspec_size.y or 0)
	local width = height * ratio
	return {width = width, height = height,
		x = (width - 17.6) / 2, y = (height - 10) / 2}
end

-- Luanti shrinks a phone that does not fit in the window (small screen or high
-- display scaling), but not its text. Returns the factor to apply to font sizes.
function bc_core.text_scale(player)
	local info = player and minetest.get_player_window_information
		and minetest.get_player_window_information(player:get_player_name())
	local max = info and info.max_formspec_size
	if not max then return 1 end
	local layout = bc_core.phone_layout(player)
	-- 0.95 allows for the margin Luanti keeps around a shrunk formspec
	local fit = 0.95 * math.min(max.x / (layout and layout.width or 6.5),
		max.y / (layout and layout.height or 11.62))
	return math.max(0.5, math.min(1, fit))
end

-- Centred text that wraps, for narrow spaces. A word wider than the space is not
-- shown at all, hence the small font.
function bc_core.gui_caption(x, y, width, height, name, text, player)
	return ("hypertext[%.2f,%.2f;%.2f,%.2f;%s;%s]"):format(x, y, width, height, name,
		minetest.formspec_escape(("<global halign=center color=#F5F7FA size=%d>"):format(
			math.floor(11 * bc_core.text_scale(player))) .. text))
end

-- Black start-up screen with the animated game banner across 90% of the window.
function bc_core.boot_screen(name, formname, message)
	local info = minetest.get_player_window_information
		and minetest.get_player_window_information(name)
	local ratio = info and info.size.x / info.size.y or 16 / 9
	-- Larger than any window, so that Luanti shrinks it to fill the window. Not
	-- much larger, as Luanti rounds down the size of a unit to whole pixels.
	local height = 30
	local width = height * ratio
	local banner_width = math.min(0.9 * width, 3 * height)
	local banner_height = banner_width / 4
	local form = ("formspec_version[4]size[%.2f,%.2f]padding[0,0]no_prepend[]"
		.. "bgcolor[#000000;true;#000000]"
		-- 12 frames of 100 ms, stacked in one texture
		.. "animated_image[%.2f,%.2f;%.2f,%.2f;banner;bc_boot_banner.png;12;100]")
		:format(width, height, (width - banner_width) / 2,
			(height - banner_height) / 2, banner_width, banner_height)
	if message then
		form = form .. ("hypertext[0,%.2f;%.2f,3;message;%s]"):format(
			(height + banner_height) / 2 + 0.5, width, minetest.formspec_escape(
				"<global halign=center color=#FFFFFF size=28>" .. message))
	end
	minetest.show_formspec(name, formname, form)
end

minetest.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	bc_core.boot_screen(name, "bc_core:boot")
	-- The window size may only be known shortly after joining
	if minetest.get_player_window_information
			and not minetest.get_player_window_information(name) then
		minetest.after(1, function()
			bc_core.boot_screen(name, "bc_core:boot")
		end)
	end
	minetest.after(4, minetest.close_formspec, name, "bc_core:boot")
end)

-- Phone backgrounds, in the order of the wallpaper page. The first is the default.
bc_core.wallpapers = {"night", "os", "black", "ocean", "sunset", "forest", "space", "candy",
	"blocks"}

-- `wide` is the full-screen landscape version.
function bc_core.wallpaper_texture(id, wide)
	-- The BlockColor OS logo is laid over the night background.
	if id == "os" then
		return bc_core.wallpaper_texture("night", wide)
			.. (wide and "^bc_wall_os_logo.png" or "^bc_phone_os_logo.png")
	end
	if wide then return "bc_wall_" .. id .. ".png" end
	return id == "night" and "bc_phone.png" or "bc_phone_" .. id .. ".png"
end

function bc_core.get_wallpaper(player)
	-- get_attribute may return no value at all
	local saved = player and player:get_attribute("blockcolor:wallpaper")
	for _, id in ipairs(bc_core.wallpapers) do
		if id == saved then return id end
	end
	return bc_core.wallpapers[1]
end

local function safe_color(color, fallback)
	if type(color) == "string" and color:match("^#%x%x%x%x%x%x$") then
		return color:lower()
	end
	return fallback
end

bc_core.looks = dofile(minetest.get_modpath("bc_core") .. "/looks.lua")

local part_colours = {}
for _, part in ipairs(bc_core.looks.parts) do
	part_colours[part[1]] = part[2] or false
end

-- `look` optionally holds a hairstyle, a hat, glasses, ears, a tail and the
-- patterns of the top and pants.
function bc_core.character_texture(skin, outfit, pants, hair, look)
	local function layer(part, color, fallback)
		return "^(bc_character_" .. part .. "_mask.png^[colorize:"
			.. safe_color(color, fallback) .. ":255)"
	end
	outfit = safe_color(outfit, "#1e88e5")
	pants = safe_color(pants, "#43a047")
	hair = safe_color(hair, "#5d4037")
	local texture = "bc_character_base.png"
		.. layer("skin", skin, "#f4d0ad")
		.. layer("outfit", outfit)
		.. layer("pants", pants)
		.. layer("hair", hair)

	-- Dark on light clothes, white on the others.
	local function contrast(color)
		local r, g, b = color:match("#(%x%x)(%x%x)(%x%x)")
		local light = 0.299 * tonumber(r, 16) + 0.587 * tonumber(g, 16)
			+ 0.114 * tonumber(b, 16) > 180
		return light and "#37474f" or "#ffffff"
	end

	look = look or {}
	local style = look.hairstyle or "classic"
	local hat = look.hat or "none"
	local worn = {style, hat, hat .. "_trim", look.glasses or "none",
		"top_" .. (look.top_pattern or "none"),
		"pants_" .. (look.pants_pattern or "none")}
	if hat == "none" then worn[#worn + 1] = style .. "_top" end
	if look.ears == "cat" then
		worn[#worn + 1] = "cat_ears"
		worn[#worn + 1] = "cat_ears_inner"
	end
	if look.tail == "cat" then
		worn[#worn + 1] = "cat_tail"
		worn[#worn + 1] = "cat_tail_tip"
	end
	for _, part in ipairs(worn) do
		local colour = part_colours[part]
		if look.colours and look.colours[part] then
			colour = look.colours[part]
		end
		if colour == "outfit" then
			colour = contrast(outfit)
		elseif colour == "pants" then
			colour = contrast(pants)
		end
		if colour ~= nil then
			texture = texture .. layer(part, colour or hair)
		end
	end
	return texture
end

-- The colours of the furniture, the same as the character's clothes.
bc_core.furniture_colours = {black = "#3c3c44", blue = "#1e88e5", green = "#43a047",
	white = "#e4e4e8", orange = "#fb8c00", red = "#e53935", yellow = "#fdd835",
	pink = "#ec5f95"}

-- The tiles of a furniture mesh: the colour, a soft tint of it, wood, white and
-- dark parts.
function bc_core.furniture_tiles(name)
	local colour = bc_core.furniture_colours[name]
	local soft = colour:gsub("%x%x", function(part)
		return ("%02x"):format(math.floor((tonumber(part, 16) + 2 * 255) / 3))
	end)
	local tiles = {}
	for index, value in ipairs({colour, soft, "#a8744a", "#f4f1ea", "#55565e"}) do
		tiles[index] = {name = "[fill:16x16:" .. value, backface_culling = false}
	end
	return tiles
end

minetest.register_item(":", {
	type = "none",
	wield_image = "blank.png",
	wield_scale = { x = 1, y = 1, z = 0.5 },
})

-- Load files
local default_path = minetest.get_modpath("bc_core")

dofile(default_path .. "/sounds.lua")
dofile(default_path .. "/mapgen.lua")
dofile(default_path .. "/lands.lua")
dofile(default_path .. "/aliases.lua")
dofile(default_path .. "/creative.lua")
dofile(default_path .. "/player.lua")
dofile(default_path .. "/clouds.lua")

minetest.register_on_mods_loaded(function()
	for name, def in pairs(minetest.registered_nodes) do
		if def.oddly_breakable_by_hand or def.dig_immediate then
			minetest.log("warning", "Node " .. name .. " has a group name in its definition")
		end
	end
end)
