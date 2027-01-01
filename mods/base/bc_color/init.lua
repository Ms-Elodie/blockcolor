-- The eight colours of the game, and their basic blocks.

-- {name, description, default hexadecimal colour, red, green, blue}
local palette = {
	{"black", "Black", "292421", 40, 36, 33},
	{"blue", "Blue", "0000FF", 0, 0, 255},
	{"green", "Green", "00FF00", 0, 255, 0},
	{"white", "White", "F5F5F5", 245, 245, 245},
	{"orange", "Orange", "FF6103", 255, 97, 3},
	{"red", "Red", "FF0000", 255, 0, 0},
	{"yellow", "Yellow", "FFFF00", 255, 255, 0},
	{"pink", "Pink", "FF69B4", 255, 105, 180},
}

-- Used by the other mods to register their coloured blocks. The colours can be
-- changed with the settings color1 to color8.
source_list = {}
for index, colour in ipairs(palette) do
	local key = "color" .. index
	_G[key] = minetest.settings:get(key) or colour[3]
	source_list[index] = {colour[1], colour[2], _G[key], colour[4], colour[5], colour[6]}
end

-- A glass pane in a frame of its colour, with two glints.
local function pane_texture(hex)
	local frame = "#" .. hex
	local layers = {"[fill:16x16:" .. frame .. "55"}
	-- {size, position}: the edges and the cross of the window
	for _, bar in ipairs({{"16x2", "0,0"}, {"16x2", "0,14"}, {"2x16", "0,0"},
			{"2x16", "14,0"}, {"16x1", "0,7"}, {"1x16", "7,0"}}) do
		layers[#layers + 1] = "[fill:" .. bar[1] .. ":" .. bar[2] .. ":" .. frame
	end
	layers[#layers + 1] = "[fill:1x3:4,3:#ffffffa0"
	layers[#layers + 1] = "[fill:1x2:3,5:#ffffffa0"
	return table.concat(layers, "^")
end

-- The pane joins the walls and the panes around it.
local function pane_box()
	local t = 1 / 16
	return {
		type = "connected",
		fixed = {-t, -0.5, -t, t, 0.5, t},
		connect_front = {-t, -0.5, -0.5, t, 0.5, -t},
		connect_back = {-t, -0.5, t, t, 0.5, 0.5},
		connect_left = {-0.5, -0.5, -t, -t, 0.5, t},
		connect_right = {t, -0.5, -t, 0.5, 0.5, t},
		disconnected = {{-0.5, -0.5, -t, -t, 0.5, t}, {t, -0.5, -t, 0.5, 0.5, t}},
	}
end

local function register_colour(name, description, hex)
	local tint = "^[colorize:#" .. hex .. ":70"
	local wield = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"
	local function node(node_name, definition)
		definition.wield_image = wield
		definition.wield_scale = {x = 1, y = 1, z = 0.5}
		minetest.register_node(node_name, definition)
	end
	local function soft_groups()
		return {snappy = 2, choppy = 2, wool = 2}
	end

	node("bc_color:" .. name, {
		description = description .. " color",
		inventory_image = "blocks.png" .. tint,
		tiles = {"color_white2.png" .. tint},
		is_ground_content = true,
		groups = soft_groups(),
		sounds = bc_core.sound(),
	})
	-- Worlds built before the mod was renamed from "color".
	minetest.register_alias("color:" .. name, "bc_color:" .. name)

	node(":carpet:" .. name, {
		description = description .. " Carpet",
		drawtype = "raillike",
		tiles = {"color_white.png" .. tint},
		inventory_image = "carpets.png" .. tint,
		paramtype = "light",
		is_ground_content = true,
		walkable = false,
		buildable_to = true,
		selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.5 + 1 / 16, 0.5}},
		groups = {dig_immediate = 3},
	})

	node(":glass:" .. name, {
		description = description .. " Glass",
		drawtype = "nodebox",
		node_box = pane_box(),
		connects_to = {"group:pane", "group:wool", "group:cracky"},
		tiles = {pane_texture(hex)},
		inventory_image = "windows.png" .. tint,
		paramtype = "light",
		use_texture_alpha = "blend",
		sunlight_propagates = true,
		sounds = bc_core.sound_glass(),
		groups = {cracky = 3, oddly_breakable_by_hand = 3, pane = 1},
	})

	node(":light:" .. name, {
		description = description .. " light",
		inventory_image = "lights.png" .. tint,
		tiles = {"color_white.png" .. tint},
		paramtype = "light",
		light_source = 14,
		is_ground_content = true,
		groups = soft_groups(),
		sounds = bc_core.sound(),
	})

	node(":fence:" .. name, {
		description = description .. " Fence ",
		inventory_image = "fence.png" .. tint,
		tiles = {"color_white.png" .. tint},
		drawtype = "fencelike",
		paramtype = "light",
		selection_box = {type = "fixed", fixed = {-1 / 7, -0.5, -1 / 7, 1 / 7, 0.5, 1 / 7}},
		groups = {choppy = 3, flammable = 2},
		sounds = {
			footstep = {name = "wood_woodstep"},
			dig = {name = "wood_woodtool"},
			place = {name = "default_stoneplace"},
		},
	})
end

for _, entry in ipairs(source_list) do
	register_colour(entry[1], entry[2], entry[3])
end
