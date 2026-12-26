
bc_core = {}

-- GUI related stuff
bc_core.gui_bg = "bgcolor[#080808BB;true]"
bc_core.gui_bg_img = "background[5,5;1,1;gui_formbg.png;true]"
bc_core.gui_slots = "listcolors[#00000069;#5A5A5A;#141318;#30434C;#FFF]"
bc_core.gui_panel_color = "#243449"
bc_core.gui_accent_color = "#00BCD4"

function bc_core.gui_base(width, height, title)
	local form = "formspec_version[4]size[" .. width .. "," .. height .. "]"
		.. bc_core.gui_bg .. bc_core.gui_bg_img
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

-- Smartphone-shaped screen (6.4 x 11.6). The bar at the bottom is a button:
-- it sends `home_field`, and also closes the formspec when `home_closes` is set.
function bc_core.gui_phone(title, home_field, home_closes, player)
	local form = "formspec_version[4]size[6.4,11.6]no_prepend[]"
		.. "bgcolor[#00000000;false]"
		.. "background[0,0;6.4,11.6;" .. bc_core.wallpaper_texture(bc_core.get_wallpaper(player)) .. "]"
		.. "style_type[label;textcolor=#F5F7FA]"
		.. "style_type[button;bgcolor=#455A64;textcolor=#F5F7FA;border=false]"
		.. "label[0.4,0.55;BlockColor]"
		.. "style[" .. home_field .. ";border=false]"
		.. (home_closes and "image_button_exit" or "image_button")
		.. "[2.2,10.95;2,0.3;bc_phone_home.png;" .. home_field .. ";]"
	if title then
		form = form .. "label[0.55,1.2;" .. minetest.formspec_escape(title) .. "]"
	end
	return form
end

-- Centred text that wraps, for narrow spaces.
function bc_core.gui_caption(x, y, width, height, name, text)
	return ("hypertext[%.2f,%.2f;%.2f,%.2f;%s;%s]"):format(x, y, width, height, name,
		minetest.formspec_escape("<global halign=center color=#F5F7FA size=13>" .. text))
end

-- Phone backgrounds, in the order of the wallpaper page. The first is the default.
bc_core.wallpapers = {"night", "black", "ocean", "sunset", "forest", "space", "candy", "blocks"}

function bc_core.wallpaper_texture(id)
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

function bc_core.character_texture(skin, outfit, pants)
	skin = safe_color(skin, "#f4d0ad")
	outfit = safe_color(outfit, "#1e88e5")
	pants = safe_color(pants, "#43a047")
	local function colorized_mask(name, color)
		local texture = "((" .. name .. "^[colorize:" .. color .. ":255))"
		return texture:gsub("%^", "\\%^"):gsub(":", "\\:")
	end
	return "bc_character_base.png^[combine:32x32:0,0=bc_character_base.png"
		.. ":0,0=" .. colorized_mask("bc_character_skin_mask.png", skin)
		.. ":0,0=" .. colorized_mask("bc_character_pants_mask.png", outfit)
		.. ":0,0=" .. colorized_mask("bc_character_outfit_mask.png", pants)
end

minetest.register_item(":", {
	type = "none",
	wield_image = "wieldhand.png",
	wield_scale = { x = 1, y = 1, z = 0.5 },
})

-- Load files
local default_path = minetest.get_modpath("bc_core")

dofile(default_path .. "/sounds.lua")
dofile(default_path .. "/mapgen.lua")
dofile(default_path .. "/aliases.lua")
dofile(default_path .. "/creative.lua")
dofile(default_path .. "/player.lua")

minetest.register_on_mods_loaded(function()
	for name, def in pairs(minetest.registered_nodes) do
		if def.oddly_breakable_by_hand or def.dig_immediate then
			minetest.log("warning", "Node " .. name .. " has a group name in its definition")
		end
	end
end)
