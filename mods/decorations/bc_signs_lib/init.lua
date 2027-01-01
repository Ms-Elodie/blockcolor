-- Metal wall signs in the palette colours, with text you write yourself.
-- The text is drawn by an entity in front of the plate, built from one small
-- texture per character (signs_font_<byte>.png, 5x7 pixels in a 6x8 cell).

signs_lib = {}

local S = core.get_translator("bc_signs_lib")

local COLUMNS, LINES = 16, 4
local CELL_W, CELL_H = 6, 8
local MAX_BYTES = 200

-- The plate sits against the +z side of the node for facedir 0; the text
-- floats just in front of it. Indexed by param2 + 1.
local OFFSET = 0.41
local TEXT_SLOTS = {
	{delta = {x = 0, y = 0.07, z = OFFSET}, yaw = 0},
	{delta = {x = OFFSET, y = 0.07, z = 0}, yaw = -math.pi / 2},
	{delta = {x = 0, y = 0.07, z = -OFFSET}, yaw = math.pi},
	{delta = {x = -OFFSET, y = 0.07, z = 0}, yaw = math.pi / 2},
}

-- What the font cannot draw is shown as its closest letter.
local FOLDED = {
	["à"] = "A", ["â"] = "A", ["ä"] = "A", ["é"] = "E", ["è"] = "E",
	["ê"] = "E", ["ë"] = "E", ["î"] = "I", ["ï"] = "I", ["ô"] = "O",
	["ö"] = "O", ["ù"] = "U", ["û"] = "U", ["ü"] = "U", ["ç"] = "C",
	["À"] = "A", ["Â"] = "A", ["Ä"] = "A", ["É"] = "E", ["È"] = "E",
	["Ê"] = "E", ["Ë"] = "E", ["Î"] = "I", ["Ï"] = "I", ["Ô"] = "O",
	["Ö"] = "O", ["Ù"] = "U", ["Û"] = "U", ["Ü"] = "U", ["Ç"] = "C",
	["’"] = "'", ["«"] = '"', ["»"] = '"',
}
local DRAWN = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,!?:;-+=/()'\"*_%&@#<>"
local drawable = {}
for i = 1, #DRAWN do
	drawable[DRAWN:sub(i, i)] = true
end

local function simplify(text)
	local out = {}
	for char in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
		char = FOLDED[char] or char:upper()
		if char == "\n" or char == " " or drawable[char] then
			out[#out + 1] = char
		elseif #char == 1 and char:byte() > 32 and char:byte() < 127 then
			out[#out + 1] = "?"
		end
	end
	return table.concat(out)
end

-- Cuts the text into at most LINES lines of COLUMNS characters, breaking at
-- the line feeds and then between words.
local function wrap(text)
	local lines = {}
	for raw in (text .. "\n"):gmatch("(.-)\n") do
		local line = ""
		for word in raw:gmatch("%S+") do
			while #word > COLUMNS do
				if line ~= "" then
					lines[#lines + 1] = line
					line = ""
				end
				lines[#lines + 1] = word:sub(1, COLUMNS)
				word = word:sub(COLUMNS + 1)
			end
			if line == "" then
				line = word
			elseif #line + 1 + #word <= COLUMNS then
				line = line .. " " .. word
			else
				lines[#lines + 1] = line
				line = word
			end
		end
		lines[#lines + 1] = line
	end
	while #lines > 0 and lines[#lines] == "" do
		lines[#lines] = nil
	end
	while #lines > LINES do
		lines[#lines] = nil
	end
	return lines
end

local function texture_of(text, color)
	local lines = wrap(simplify(text))
	if #lines == 0 then
		return nil
	end
	local parts = {}
	local top = math.floor((LINES - #lines) * CELL_H / 2)
	for row, line in ipairs(lines) do
		local left = math.floor((COLUMNS - #line) * CELL_W / 2)
		for column = 1, #line do
			local char = line:sub(column, column)
			if char ~= " " then
				parts[#parts + 1] = (left + (column - 1) * CELL_W) .. ","
					.. (top + (row - 1) * CELL_H) .. "=signs_font_" .. char:byte() .. ".png"
			end
		end
	end
	return "[combine:" .. COLUMNS * CELL_W .. "x" .. LINES * CELL_H .. ":"
		.. table.concat(parts, ":") .. "^[colorize:" .. color .. ":255"
end

-- "#0" style colour codes of older signs are not drawn.
local function readable(text)
	return (text:gsub("#[0-9a-fA-F]", ""):gsub("##", "#"))
end

local function text_entities(pos)
	local found = {}
	for _, object in ipairs(core.get_objects_inside_radius(pos, 0.5)) do
		local entity = object:get_luaentity()
		if entity and entity.name == "signs:text" then
			found[#found + 1] = object
		end
	end
	return found
end

local function sign_definition(pos)
	return core.registered_nodes[core.get_node(pos).name]
end

function signs_lib.update_sign(pos)
	local def = sign_definition(pos)
	local entities = text_entities(pos)
	local slot = def and def.sign_color and TEXT_SLOTS[core.get_node(pos).param2 % 4 + 1]
	local text = core.get_meta(pos):get_string("text")
	local texture = slot and texture_of(readable(text), def.sign_color)

	if not texture then
		for _, object in ipairs(entities) do
			object:remove()
		end
		return
	end
	-- One entity per sign: keep the first, drop any duplicate.
	local object = table.remove(entities, 1)
	for _, extra in ipairs(entities) do
		extra:remove()
	end
	local spot = vector.add(pos, slot.delta)
	if not object then
		object = core.add_entity(spot, "signs:text")
		if not object then
			return
		end
	end
	object:set_pos(spot)
	object:set_yaw(slot.yaw)
	object:set_properties({textures = {texture}, visual_size = {x = 0.84, y = 0.28}})
end

function signs_lib.remove_text(pos)
	for _, object in ipairs(text_entities(pos)) do
		object:remove()
	end
end

core.register_entity(":signs:text", {
	initial_properties = {
		collisionbox = {0, 0, 0, 0, 0, 0},
		visual = "upright_sprite",
		visual_size = {x = 0.84, y = 0.28},
		textures = {"blank.png"},
		-- Not saved: the LBM below draws the text again when the block loads.
		static_save = false,
	},
})

core.register_lbm({
	name = "bc_signs_lib:restore_sign_text",
	label = "Restore sign text",
	nodenames = {"group:sign_text"},
	run_at_every_load = true,
	action = signs_lib.update_sign,
})

local function receive_fields(pos, _, fields, sender)
	local name = sender and sender:get_player_name() or ""
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return
	end
	if not (fields.text and fields.ok) then
		return
	end
	local text = fields.text:sub(1, MAX_BYTES)
	local meta = core.get_meta(pos)
	meta:set_string("text", text)
	meta:set_string("infotext", (readable(text):gsub("%s+", " ")))
	core.log("action", name .. " wrote \"" .. text:gsub("\\", "\\\\"):gsub("\n", "\\n")
		.. "\" to the sign at " .. core.pos_to_string(pos))
	signs_lib.update_sign(pos)
end

local function place(itemstack, placer, pointed_thing)
	if pointed_thing.type ~= "node" then
		return itemstack
	end
	local under, above = pointed_thing.under, pointed_thing.above
	local node = core.get_node(under)
	local under_def = core.registered_nodes[node.name]
	if under_def and under_def.on_rightclick
			and not (placer and placer:get_player_control().sneak) then
		return under_def.on_rightclick(under, node, placer, itemstack,
			pointed_thing) or itemstack
	end

	local name = placer:get_player_name()
	local above_def = core.registered_nodes[core.get_node(above).name]
	if not above_def or not above_def.buildable_to then
		return itemstack
	end
	if core.is_protected(above, name) then
		core.record_protection_violation(above, name)
		return itemstack
	end

	-- The plate goes against the wall that was clicked; on a floor or a
	-- ceiling it faces away from the player instead.
	local toward = vector.subtract(under, above)
	if toward.y ~= 0 then
		local at = placer:get_pos()
		toward = vector.subtract(above, at)
	end
	toward.y = 0
	core.set_node(above, {name = itemstack:get_name(),
		param2 = core.dir_to_facedir(toward)})
	if not core.is_creative_enabled(name) then
		itemstack:take_item()
	end
	return itemstack
end

-- Turning the sign with a screwdriver moves its text with it.
local function rotate(pos, node, _, mode)
	if mode ~= screwdriver.ROTATE_FACE then
		return false
	end
	core.swap_node(pos, {name = node.name, param2 = (node.param2 + 1) % 4})
	signs_lib.update_sign(pos)
	return true
end

-- Text colour on each plate, chosen to stay readable.
local TEXT_COLORS = {
	green = "#FFFFFF", yellow = "#000000", red = "#FFFFFF", white = "#444444",
	black = "#FFFFFF", orange = "#000000", blue = "#FFFFFF", pink = "#FFFFFF",
}

for _, entry in ipairs(source_list) do
	local name, colour = entry[1], entry[3]
	local tint = "^[colorize:#" .. colour .. ":70"
	core.register_node(":signs:sign_wall_" .. name, {
		description = S("Sign (@1, metal)", S(name)),
		inventory_image = "signs.png" .. tint,
		wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
		wield_scale = {x = 1, y = 1, z = 0.5},
		node_placement_prediction = "",
		paramtype = "light",
		sunlight_propagates = true,
		paramtype2 = "facedir",
		drawtype = "nodebox",
		node_box = {
			type = "fixed",
			fixed = {-0.4375, -0.25, 0.4375, 0.4375, 0.375, 0.5},
		},
		tiles = {
			"signs_metal_tb.png", "signs_metal_tb.png",
			"signs_metal_sides.png", "signs_metal_sides.png",
			"signs_metal_back.png", "color_white.png" .. tint,
		},
		sign_color = TEXT_COLORS[name] or "#000000",
		groups = {choppy = 2, dig_immediate = 2, sign_text = 1},
		on_place = place,
		on_rotate = rotate,
		on_construct = function(pos)
			local meta = core.get_meta(pos)
			meta:set_string("formspec", "size[6,4]"
				.. "textarea[0,-0.3;6.5,3;text;;${text}]"
				.. "button_exit[2,3.4;2,1;ok;" .. core.formspec_escape(S("Write")) .. "]")
		end,
		on_destruct = signs_lib.remove_text,
		on_receive_fields = receive_fields,
		on_punch = function(pos)
			signs_lib.update_sign(pos)
		end,
	})
end
