-- Spray cans paint coloured drawings on walls; punching a drawing removes it.
local colors, tints, undo, hold = ...
local S = minetest.get_translator("inventory_plus")

local sprays = {}

local drawings = {
	{"heart", S("Heart")},
	{"star", S("Star")},
	{"paw", S("Cat paw")},
	{"smiley", S("Smiley")},
	{"flower", S("Flower")},
	{"bolt", S("Lightning")},
}

local function node_name(drawing, color)
	return "inventory_plus:tag_" .. drawing .. "_" .. color
end

local function is_tag(name)
	return name:find("^inventory_plus:tag_") ~= nil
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
		minetest.register_craftitem("inventory_plus:spray_" .. drawing[1] .. "_" .. color, {
			description = S("Spray can") .. " - " .. drawing[2],
			inventory_image = "bc_spraycan.png^(bc_spraycap.png^[multiply:" .. tints[color]
				.. ")",
			stack_max = 1,
			on_use = function(stack, player, pointed)
				if player and pointed and pointed.type == "node" then
					sprays.spray(player, pointed, tag)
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

function sprays.draw(formspec, player, wide)
	local grid = wide
		and {color_x = 0.9, color_y = 1.8, color_columns = 8, color_step = 1.95,
			color_size = "1.75,0.9", x = 0.9, y = 3.6, columns = 6, step = 2.6, size = 2.3,
			label = "0.9,3.15", back = "6.05,8.2;5.5,0.85"}
		or {color_x = 0.45, color_y = 1.7, color_columns = 4, color_step = 1.4,
			color_size = "1.3,0.8", x = 0.6, y = 4.2, columns = 3, step = 1.85, size = 1.6,
			label = "0.55,3.6", back = "0.45,9.95;5.5,0.75"}
	local selected = chosen_color(player)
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
	formspec = formspec .. "label[" .. grid.label .. ";"
		.. minetest.formspec_escape(S("Choose a drawing:")) .. "]"
	for index, drawing in ipairs(drawings) do
		formspec = formspec .. ("item_image_button[%.2f,%.2f;%.2f,%.2f;%s;spray_%s;]"):format(
			grid.x + ((index - 1) % grid.columns) * grid.step,
			grid.y + math.floor((index - 1) / grid.columns) * grid.step,
			grid.size, grid.size, node_name(drawing[1], selected), drawing[1])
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
	for _, drawing in ipairs(drawings) do
		if fields["spray_" .. drawing[1]] then
			hold(player, "inventory_plus:spray_" .. drawing[1] .. "_" .. chosen_color(player))
			minetest.close_formspec(player:get_player_name(), "")
			return true
		end
	end
	return false
end

return sprays
