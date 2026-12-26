-- The animals and villagers page: choose a kind, a size and colours, see the
-- result, then make it appear.
local hold = ...
local S = minetest.get_translator("inventory_plus")

local creator = {}
local choices = {}

local kind_names = {dog = S("Dog"), cat = S("Cat"), girl = S("Girl"), boy = S("Boy")}
local size_names = {small = S("Small"), medium = S("Medium"), large = S("Large")}
local row_names = {coat = S("Coat"), skin = S("Skin tone"), hair = S("Hair"),
	outfit = S("Outfit"), pants = S("Pants")}

local function choice_of(player)
	local name = player:get_player_name()
	choices[name] = choices[name] or {kind = "dog", size = "medium"}
	return choices[name]
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function area(x, y, width, height)
	return ("%.2f,%.2f;%.2f,%.2f"):format(x, y, width, height)
end

function creator.draw(formspec, player, wide)
	if not mobs_animal then return formspec end
	local choice = choice_of(player)
	local mesh, textures, look = mobs_animal.preview(choice)
	local layout = wide and {
		kind = {x = 7.4, y = 1.55, width = 2.25, step = 2.35},
		preview = "0.9,1.55;6,6.3", model = "1.4,1.6;5,6.2",
		size = {x = 7.4, y = 2.55, width = 3.05, step = 3.15},
		row = {x = 7.4, y = 3.65, step = 0.82, swatch_x = 9.2, swatch = 0.65,
			swatch_step = 0.92},
		make = "7.4,7.05;9.4,0.8", lasso = "2.8,8.2;3.7,0.85",
		nametag = "6.7,8.2;3.7,0.85", back = "10.6,8.2;4.7,0.85",
	} or {
		kind = {x = 0.45, y = 1.45, width = 1.3, step = 1.4},
		preview = "0.45,2.2;5.5,3.3", model = "1.2,2.25;4,3.2",
		size = {x = 0.45, y = 5.65, width = 1.75, step = 1.87},
		row = {x = 0.45, y = 6.45, step = 0.62, swatch_x = 1.7, swatch = 0.42,
			swatch_step = 0.54},
		make = "0.45,9.05;5.5,0.7", lasso = "0.45,9.95;1.45,0.75",
		nametag = "2,9.95;1.55,0.75", back = "3.65,9.95;2.3,0.75",
	}

	for index, kind in ipairs(mobs_animal.kinds) do
		formspec = formspec .. card(area(layout.kind.x + (index - 1) * layout.kind.step,
			layout.kind.y, layout.kind.width, 0.65), "creature_kind_" .. kind,
			kind_names[kind], kind == look.kind and "#2E7D32" or "#455A64")
	end

	local escaped = {}
	for index, texture in ipairs(textures) do
		escaped[index] = minetest.formspec_escape(texture)
	end
	formspec = formspec
		.. "box[" .. layout.preview .. ";#111A28]"
		.. "model[" .. layout.model .. ";creature_preview;" .. mesh .. ";"
		.. table.concat(escaped, ",") .. ";0,150;false;true;0,59;24]"

	for index, size in ipairs(mobs_animal.sizes) do
		formspec = formspec .. card(area(layout.size.x + (index - 1) * layout.size.step,
			layout.size.y, layout.size.width, 0.65), "creature_size_" .. size,
			size_names[size], size == look.size and "#1565C0" or "#31455F")
	end

	local row = layout.row
	for line, entry in ipairs(mobs_animal.colours(look.kind)) do
		local part, values = entry[1], entry[2]
		local y = row.y + (line - 1) * row.step
		formspec = formspec .. ("label[%.2f,%.2f;%s]"):format(row.x, y + row.swatch / 2,
			minetest.formspec_escape(row_names[part]))
		for index, value in ipairs(values) do
			local id, colour = value[1], value[2]
			local x = row.swatch_x + (index - 1) * row.swatch_step
			local field = "creature_" .. part .. "_" .. id
			local spot = area(x, y, row.swatch, row.swatch)
			if look[part] == id then
				formspec = formspec .. "box[" .. area(x - 0.06, y - 0.06,
					row.swatch + 0.12, row.swatch + 0.12) .. ";#F5F7FA]"
			end
			formspec = formspec
				.. "box[" .. spot .. ";" .. colour .. "FF]"
				.. "style[" .. field .. ";bgcolor=#00000000;border=false]"
				.. "button[" .. spot .. ";" .. field .. "; ]"
		end
	end

	return formspec
		.. card(layout.make, "creature_make", S("Make it appear"), "#2E7D32")
		.. card(layout.lasso, "creature_lasso", S("Lasso"), "#6D4C41")
		.. card(layout.nametag, "creature_nametag", S("Name tag"), "#6D4C41")
		.. card(layout.back, "main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function creator.handle(player, fields)
	if not mobs_animal then return false end
	local choice = choice_of(player)
	local name = player:get_player_name()
	if fields.creature_make then
		if mobs_animal.spawn(choice, player:get_pos(), player:get_look_horizontal()) then
			minetest.close_formspec(name, "")
		else
			minetest.chat_send_player(name, S("There is no room here."))
		end
		return true
	end
	for _, tool in ipairs({"lasso", "nametag"}) do
		if fields["creature_" .. tool] then
			hold(player, "mobs_animal:" .. tool)
			minetest.close_formspec(name, "")
			return true
		end
	end
	for field in pairs(fields) do
		local part, value = field:match("^creature_(%a+)_(%w+)$")
		if part then
			choice[part] = part == "coat" and tonumber(value) or value
			return true
		end
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	choices[player:get_player_name()] = nil
end)

return creator
