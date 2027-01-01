-- Spray cans paint coloured drawings on walls; punching a drawing removes it.
local colors, tints, undo, hold = ...
local S = minetest.get_translator("bc_inventory_plus")

local sprays = {}

local tabs = {
	{id = "drawings", label = S("Drawings"), list = {
		{"heart", S("Heart")},
		{"star", S("Star")},
		{"paw", S("Cat paw")},
		{"smiley", S("Smiley")},
		{"flower", S("Flower")},
		{"bolt", S("Lightning")},
		{"sun", S("Sun")},
		{"moon", S("Moon")},
		{"crown", S("Crown")},
		{"house", S("House")},
		{"cat", S("Cat")},
		{"fish", S("Fish")},
		{"butterfly", S("Butterfly")},
		{"note", S("Music note")},
		{"tree", S("Tree")},
		{"rocket", S("Rocket")},
	}},
	{id = "letters", label = S("Letters"), list = {}},
	{id = "maths", label = S("Maths"), list = {
		{"0", "0"}, {"1", "1"}, {"2", "2"}, {"3", "3"}, {"4", "4"},
		{"5", "5"}, {"6", "6"}, {"7", "7"}, {"8", "8"}, {"9", "9"},
		{"plus", "+"}, {"moins", "−"}, {"multiplier", "×"}, {"diviser", "÷"},
		{"egale", "="}, {"inferieure", "<"}, {"superieure", ">"}, {"virgule", ","},
	}},
}
for letter in ("abcdefghijklmnopqrstuvwxyz"):gmatch(".") do
	table.insert(tabs[2].list, {letter, letter:upper()})
end
local drawings = {}
for _, tab in ipairs(tabs) do
	for _, drawing in ipairs(tab.list) do
		table.insert(drawings, drawing)
	end
end

local function node_name(drawing, color)
	return "bc_inventory_plus:tag_" .. drawing .. "_" .. color
end

local function is_tag(name)
	return name:find("^bc_inventory_plus:tag_") ~= nil
end

-- Paints on the face of a wall that was pointed at.
function sprays.spray(player, pointed, tag)
	local player_name = player:get_player_name()
	local pos, wall = pointed.above, pointed.under
	local param2
	local under = minetest.get_node(wall)
	if is_tag(under.name) then
		pos, param2 = wall, under.param2
	else
		local def = minetest.registered_nodes[under.name]
		if pos.y ~= wall.y or not def or def.walkable == false then
			minetest.chat_send_player(player_name, S("Spray on a wall."))
			return
		end
		param2 = minetest.dir_to_wallmounted(
			{x = wall.x - pos.x, y = 0, z = wall.z - pos.z})
	end
	if minetest.is_protected(pos, player_name) then return end
	local before = minetest.get_node(pos)
	if before.name ~= "air" and not is_tag(before.name) then return end
	minetest.set_node(pos, {name = tag, param2 = param2})
	undo.record(player, {{pos = pos, before = before, after = tag}})
end

function sprays.erase(player, pointed)
	local pos = pointed.under
	local before = minetest.get_node(pos)
	if not is_tag(before.name)
			or minetest.is_protected(pos, player:get_player_name()) then
		return
	end
	minetest.remove_node(pos)
	undo.record(player, {{pos = pos, before = before, after = "air"}})
end

for _, drawing in ipairs(drawings) do
	for _, color in ipairs(colors) do
		local image = "bc_spray_" .. drawing[1] .. ".png^[multiply:" .. tints[color]
		local tag = node_name(drawing[1], color)
		minetest.register_node(tag, {
			description = drawing[2],
			drawtype = "signlike",
			tiles = {image},
			use_texture_alpha = "clip",
			inventory_image = image,
			paramtype = "light",
			paramtype2 = "wallmounted",
			sunlight_propagates = true,
			walkable = false,
			selection_box = {type = "wallmounted"},
			groups = {dig_immediate = 3, attached_node = 1, not_in_creative_inventory = 1},
			drop = "",
		})
		minetest.register_craftitem("bc_inventory_plus:spray_" .. drawing[1] .. "_" .. color, {
			description = S("Spray can") .. " - " .. drawing[2],
			inventory_image = "bc_spraycan.png^(bc_spraycap.png^[multiply:" .. tints[color]
				.. ")",
			stack_max = 1,
			groups = {not_in_creative_inventory = 1},
			on_use = function(stack, player, pointed)
				if player and pointed and pointed.type == "node" then
					sprays.spray(player, pointed, tag)
				end
				return stack
			end,
			-- Right click on a drawing wipes it off.
			on_place = function(stack, player, pointed)
				if player and pointed and pointed.type == "node" then
					sprays.erase(player, pointed)
				end
				return stack
			end,
		})
	end
end

local function chosen_color(player)
	local color = player:get_attribute("blockcolor:spray_color")
	return tints[color] and color or "red"
end

local function chosen_tab(player)
	local id = player:get_attribute("blockcolor:spray_tab")
	for _, tab in ipairs(tabs) do
		if tab.id == id then return tab end
	end
	return tabs[1]
end

function sprays.draw(formspec, player, wide)
	local grid = wide
		and {color_x = 0.9, color_y = 1.8, color_columns = 8, color_step = 1.95,
			color_size = "1.75,0.9", tab_x = 0.9, tab_y = 2.95, tab_step = 5.2,
			tab_size = "5,0.75", y = 3.95, back = "6.05,8.2;5.5,0.85",
			drawings = {x = 0.9, columns = 8, step_x = 1.95, step = 1.9, size = 1.7},
			glyphs = {x = 0.9, columns = 9, step_x = 1.75, step = 1.35, size = 1.25}}
		or {color_x = 0.45, color_y = 1.7, color_columns = 4, color_step = 1.4,
			color_size = "1.3,0.8", tab_x = 0.45, tab_y = 3.65, tab_step = 1.85,
			tab_size = "1.8,0.65", y = 4.55, back = "0.45,9.95;5.5,0.75",
			drawings = {x = 0.5, columns = 4, step_x = 1.38, step = 1.32, size = 1.25},
			glyphs = {x = 0.5, columns = 6, step_x = 0.91, step = 0.95, size = 0.86}}
	local selected = chosen_color(player)
	local current = chosen_tab(player)
	for index, color in ipairs(colors) do
		local x = grid.color_x + ((index - 1) % grid.color_columns) * grid.color_step
		local y = grid.color_y + math.floor((index - 1) / grid.color_columns) * 0.95
		local area = ("%.2f,%.2f;%s"):format(x, y, grid.color_size)
		if color == selected then
			formspec = formspec .. ("box[%.2f,%.2f;%s;%s]"):format(x - 0.08, y - 0.08,
				wide and "1.91,1.06" or "1.46,0.96", bc_core.gui_accent_color)
		end
		formspec = formspec
			.. "style[spray_color_" .. color .. ";border=false]"
			.. "image_button[" .. area .. ";"
			.. minetest.formspec_escape("bc_vehicle.png^[multiply:" .. tints[color])
			.. ";spray_color_" .. color .. ";]"
	end
	for index, tab in ipairs(tabs) do
		local area = ("%.2f,%.2f;%s"):format(grid.tab_x + (index - 1) * grid.tab_step,
			grid.tab_y, grid.tab_size)
		local name = "spraytab_" .. tab.id
		formspec = formspec
			.. "box[" .. area .. ";" .. (tab == current and bc_core.gui_accent_color
				or "#455A64") .. "]"
			.. "style[" .. name .. ";border=false]"
			.. "button[" .. area .. ";" .. name .. ";"
			.. minetest.formspec_escape(tab.label) .. "]"
	end
	local cells = current.id == "drawings" and grid.drawings or grid.glyphs
	for index, drawing in ipairs(current.list) do
		formspec = formspec .. ("item_image_button[%.2f,%.2f;%.2f,%.2f;%s;spray_%s;]"):format(
			cells.x + ((index - 1) % cells.columns) * cells.step_x,
			grid.y + math.floor((index - 1) / cells.columns) * cells.step,
			cells.size, cells.size, node_name(drawing[1], selected), drawing[1])
	end
	return formspec
		.. "box[" .. grid.back .. ";#455A64]"
		.. "button[" .. grid.back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"
end

function sprays.handle(player, fields)
	for _, color in ipairs(colors) do
		if fields["spray_color_" .. color] then
			player:set_attribute("blockcolor:spray_color", color)
			return true
		end
	end
	for _, tab in ipairs(tabs) do
		if fields["spraytab_" .. tab.id] then
			player:set_attribute("blockcolor:spray_tab", tab.id)
			return true
		end
	end
	for _, drawing in ipairs(drawings) do
		if fields["spray_" .. drawing[1]] then
			hold(player, "bc_inventory_plus:spray_" .. drawing[1] .. "_" .. chosen_color(player))
			minetest.close_formspec(player:get_player_name(), "")
			return true
		end
	end
	return false
end

return sprays
