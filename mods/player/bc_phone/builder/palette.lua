-- The colours are chosen on the phone: the hotbar only keeps the item in hand.
local colors, undo = ...
local S = minetest.get_translator("bc_phone")

local flowers = {id = "flowers", label = S("Flower"), prefix = "bc_flowers:"}
local shapes = {
	{id = "color", label = S("Block"), prefix = "bc_color:"},
	{id = "carpet", label = S("Carpet")},
	{id = "glass", label = S("Glass")},
	{id = "light", label = S("Light")},
	{id = "fence", label = S("Fence")},
	flowers,
	{id = "brush", label = S("Brush"), prefix = "bc_phone:brush_"},
}

local palette = {}

local function prefix(shape)
	return shape.prefix or shape.id .. ":"
end

local function shape_items(shape)
	local items = {}
	for index, color in ipairs(colors) do
		items[index] = prefix(shape) .. color
	end
	return items
end

local function load_list(player, key)
	local items = {}
	for item in (player:get_attribute(key) or ""):gmatch("[^,]+") do
		-- Saved lists may still hold names from before a mod rename.
		items[#items + 1] = minetest.registered_aliases[item] or item
	end
	return items
end

local function save_list(player, key, items)
	player:set_attribute(key, table.concat(items, ","))
end

-- The colours currently offered, the flowers of the initial hotbar by default.
local function current_items(player)
	local items = load_list(player, "blockcolor:palette")
	return #items > 0 and items or shape_items(flowers)
end

local function hold(player, item)
	player:get_inventory():set_list("main", {ItemStack(item)})
	local recent = {item}
	for _, name in ipairs(load_list(player, "blockcolor:recent")) do
		if name ~= item and #recent < 3 then
			recent[#recent + 1] = name
		end
	end
	save_list(player, "blockcolor:recent", recent)
end
palette.hold = hold

local function show(player)
	inventory_plus.set_inventory_formspec(player,
		inventory_plus.get_formspec(player, "palette"))
end

-- A collection has just filled the inventory: offer its colours on the phone
-- and put the first one in hand.
function palette.capture(player)
	local items = {}
	for _, stack in ipairs(player:get_inventory():get_list("main") or {}) do
		if not stack:is_empty() then
			items[#items + 1] = stack:get_name()
		end
	end
	if #items == 0 then return end
	save_list(player, "blockcolor:palette", items)
	hold(player, items[1])
	show(player)
end

function palette.draw(formspec, player, wide)
	local grid = wide
		and {shape_columns = 7, shape_x = 0.9, shape_y = 1.7, shape_step = 2.3,
			shape_size = "2.15,0.9", columns = 8, x = 0.9, y = 3.2, step = 2,
			size = "1.8,1.8", recent_label = "0.9,5.8", recent_y = 6.2,
			recent_step = 1.6, recent_size = "1.4,1.4", wand = "9.1,6.5;3.8,0.85",
			undo = "13.1,6.5;3.8,0.85", back = "6.05,8.2;5.5,0.85"}
		or {shape_columns = 4, shape_x = 0.45, shape_y = 1.7, shape_step = 1.4,
			shape_size = "1.3,0.8", columns = 4, x = 0.5, y = 3.9, step = 1.35,
			size = "1.25,1.25", recent_label = "0.55,7", recent_y = 7.3,
			recent_step = 1.35, recent_size = "1.1,1.1", wand = "0.45,9;2.65,0.75",
			undo = "3.3,9;2.65,0.75", back = "0.45,9.95;5.5,0.75"}
	local items = current_items(player)

	for index, shape in ipairs(shapes) do
		local area = ("%.2f,%.2f;%s"):format(
			grid.shape_x + ((index - 1) % grid.shape_columns) * grid.shape_step,
			grid.shape_y + math.floor((index - 1) / grid.shape_columns) * 0.9,
			grid.shape_size)
		local selected = items[1] == prefix(shape) .. "white"
		formspec = formspec
			.. "box[" .. area .. ";"
			.. (selected and bc_core.gui_accent_color or "#31455F") .. "]"
			.. "button[" .. area .. ";shape_" .. shape.id .. ";"
			.. minetest.formspec_escape(shape.label) .. "]"
	end

	for index, item in ipairs(items) do
		formspec = formspec .. ("item_image_button[%.2f,%.2f;%s;%s;pick_%d;]"):format(
			grid.x + ((index - 1) % grid.columns) * grid.step,
			grid.y + math.floor((index - 1) / grid.columns) * grid.step,
			grid.size, item, index)
	end

	local recent = load_list(player, "blockcolor:recent")
	if #recent > 0 then
		formspec = formspec .. "label[" .. grid.recent_label .. ";"
			.. minetest.formspec_escape(S("Recent")) .. "]"
		for index, item in ipairs(recent) do
			formspec = formspec .. ("item_image_button[%.2f,%.2f;%s;%s;recent_%d;]"):format(
				grid.x + (index - 1) * grid.recent_step, grid.recent_y,
				grid.recent_size, item, index)
		end
	end

	if minetest.registered_items["bc_city:wand"] then
		formspec = formspec
			.. "box[" .. grid.wand .. ";#455A64]"
			.. "button[" .. grid.wand .. ";pick_wand;"
			.. minetest.formspec_escape(S("City wand")) .. "]"
	end
	return formspec
		.. "box[" .. grid.undo .. ";#6D4C41]"
		.. "button[" .. grid.undo .. ";undo;"
		.. minetest.formspec_escape(S("Undo (@1)", undo.count(player))) .. "]"
		.. "box[" .. grid.back .. ";#455A64]"
		.. "button[" .. grid.back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"
end

function palette.handle(player, fields)
	for _, shape in ipairs(shapes) do
		if fields["shape_" .. shape.id] then
			save_list(player, "blockcolor:palette", shape_items(shape))
			show(player)
			return true
		end
	end

	if fields.undo then
		undo.apply(player)
		show(player)
		return true
	end

	local item = fields.pick_wand and "bc_city:wand"
	local items, recent = current_items(player), load_list(player, "blockcolor:recent")
	for index, name in ipairs(items) do
		if fields["pick_" .. index] then item = name end
	end
	for index, name in ipairs(recent) do
		if fields["recent_" .. index] then item = name end
	end
	if not item then return false end

	hold(player, item)
	-- The page stays on the palette, for the next change of colour.
	show(player)
	minetest.close_formspec(player:get_player_name(), "")
	return true
end

return palette
