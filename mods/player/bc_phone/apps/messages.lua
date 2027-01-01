-- Little challenges sent to the phone; each one completed earns its own trophy.
local hold = ...
local S = minetest.get_translator("bc_phone")

local messages = {}
local viewing = {}

local quests = {
	{item = "bc_color:pink", count = 10, trophy = S("Pink house"), color = "#AD1457",
		text = S("I dream of a pink house. Can you place 10 pink blocks?")},
	{item = "bc_flowers:red", count = 5, trophy = S("Beautiful garden"), color = "#B71C1C",
		text = S("My garden looks sad. Can you plant 5 red flowers?")},
	{item = "light:yellow", count = 4, trophy = S("Lights in the night"), color = "#8D6E00",
		text = S("The nights are dark. Can you place 4 yellow lights?")},
	{item = "fence:white", count = 8, trophy = S("Safe animals"), color = "#607D8B",
		text = S("My animals run away! Can you place 8 white fences?")},
	{item = "glass:blue", count = 6, trophy = S("Window on the sky"), color = "#1565C0",
		text = S("I want to see the sky. Can you place 6 blue glass panes?")},
	{item = "carpet:green", count = 9, trophy = S("Soft floor"), color = "#2E7D32",
		text = S("A soft floor would be nice. Can you place 9 green carpets?")},
	{brush = "orange", count = 5, trophy = S("Orange artist"), color = "#E65100",
		text = S("Orange is my favourite. Can you paint 5 blocks with the orange brush?")},
	{item = "bc_color:black", count = 10, trophy = S("Village road"), color = "#212121",
		text = S("The village needs a road. Can you place 10 black blocks?")},
}
messages.quests = quests

local function state(player)
	local index, progress = (player:get_attribute("blockcolor:quest") or ""):match("^(%d+),(%d+)$")
	index = tonumber(index) or 1
	return quests[(index - 1) % #quests + 1], index, tonumber(progress) or 0
end

local function item_of(quest)
	return quest.item or "bc_phone:brush_" .. quest.brush
end

-- The messages already answered tell which trophies have been won.
local function won(player, number)
	local quest, index, progress = state(player)
	return index > number or index == number and progress >= quest.count
end

local function trophy_count(player)
	local count = 0
	for number = 1, #quests do
		if won(player, number) then count = count + 1 end
	end
	return count
end

-- A new or a finished message waits on the home screen.
function messages.unread(player)
	local quest, index, progress = state(player)
	return progress >= quest.count
		or tonumber(player:get_attribute("blockcolor:quest_seen") or 0) ~= index
end

local function advance(player, redraw)
	local quest, index, progress = state(player)
	if progress >= quest.count then return end
	progress = progress + 1
	player:set_attribute("blockcolor:quest", index .. "," .. progress)
	if progress == quest.count then
		-- "awards" cannot be a dependency (it would be circular); it is loaded by now.
		awards.popup(player:get_player_name(), quest.trophy)
	end
	redraw(player)
end

function messages.register(redraw)
	minetest.register_on_placenode(function(_, newnode, placer)
		if placer and placer.get_player_name and state(placer).item == newnode.name then
			advance(placer, redraw)
		end
	end)
	function messages.painted(player, name)
		local color = state(player).brush
		if color and (name .. "_"):find("[:_]" .. color .. "_") then
			advance(player, redraw)
		end
	end
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function draw_trophies(formspec, player, wide)
	for number, quest in ipairs(quests) do
		local x, y = 0.45, 1.65 + (number - 1) * 0.95
		if wide then
			x = 1.75 + (number - 1) % 2 * 7.2
			y = 1.5 + math.floor((number - 1) / 2) * 1.35
		end
		local earned = won(player, number)
		formspec = formspec .. ("box[%.2f,%.2f;%.2f,0.85;%s]"):format(
			x, y, wide and 6.9 or 5.5, earned and quest.color or "#26364C")
		if earned then
			formspec = formspec .. ("item_image[%.2f,%.2f;0.7,0.7;%s]"):format(
				x + 0.15, y + 0.07, item_of(quest))
		end
		formspec = formspec .. ("label[%.2f,%.2f;%s]"):format(x + 1.1, y + 0.43,
			minetest.formspec_escape(earned and quest.trophy or "? ? ?"))
	end
	return formspec
		.. card(wide and "3,8.2;5.5,0.85" or "0.45,9.95;2.65,0.75",
			"quest_back", S("Messages"), "#31455F")
		.. card(wide and "9.1,8.2;5.5,0.85" or "3.3,9.95;2.65,0.75",
			"main", S("Back to menu"), "#455A64")
end

function messages.draw(formspec, player, wide)
	if viewing[player:get_player_name()] then
		return draw_trophies(formspec, player, wide)
	end
	local quest, index, progress = state(player)
	player:set_attribute("blockcolor:quest_seen", tostring(index))
	local done = progress >= quest.count
	local grid = wide
		and {x = 1.8, width = 14, from_y = 1.6, text_y = 2.2, text_height = 2,
			bar_y = 4.5, take = "3,6.2;5.5,0.95", back = "9.1,6.2;5.5,0.95",
			trophies = "6.05,7.45;5.5,0.85"}
		or {x = 0.45, width = 5.5, from_y = 1.8, text_y = 2.5, text_height = 2.6,
			bar_y = 5.4, take = "0.45,7;5.5,0.85", back = "0.45,9.95;5.5,0.75",
			trophies = "0.45,8.1;5.5,0.85"}
	local mayor = blockcolor_city and blockcolor_city.mayor_name
		and blockcolor_city.mayor_name() or "Elodie"
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
			grid.x, grid.from_y, grid.width, grid.text_y + grid.text_height - grid.from_y)
		.. ("label[%.2f,%.2f;%s]"):format(grid.x + 0.2, grid.from_y + 0.35,
			minetest.formspec_escape(mayor == "Elodie" and S("Mayor Elodie") or mayor))
		.. ("hypertext[%.2f,%.2f;%.2f,%.2f;quest;%s]"):format(
			grid.x + 0.1, grid.text_y, grid.width - 0.2, grid.text_height,
			minetest.formspec_escape(("<global color=#F5F7FA size=%d>"):format(
				math.floor(15 * bc_core.text_scale(player))) .. quest.text))
		.. ("box[%.2f,%.2f;%.2f,0.3;#31455F]"):format(grid.x, grid.bar_y, grid.width)
	if progress > 0 then
		formspec = formspec .. ("box[%.2f,%.2f;%.2f,0.3;%s]"):format(grid.x, grid.bar_y,
			grid.width * progress / quest.count, bc_core.gui_accent_color)
	end
	formspec = formspec
		.. ("label[%.2f,%.2f;%s]"):format(grid.x, grid.bar_y + 0.65,
			minetest.formspec_escape(progress .. " / " .. quest.count))
		.. card(grid.trophies, "quest_trophies", S("My trophies (@1/@2)",
			trophy_count(player), #quests), "#8D6E00")
	if done then
		formspec = formspec .. card(grid.take, "quest_next", S("Next message"), "#2E7D32")
	else
		formspec = formspec .. card(grid.take, "quest_take", S("Take what I need"), "#31455F")
	end
	if blockcolor_city and blockcolor_city.chat_entries
			and blockcolor_city.can_change_world_settings(player) then
		formspec = formspec .. card(wide and "6.05,8.55;5.5,0.85" or "0.45,9.07;5.5,0.75",
			"mayor", S("Name and answers"), "#6A3D7A")
	end
	return formspec .. card(grid.back, "main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function messages.handle(player, fields)
	local quest, index, progress = state(player)
	if fields.quest_trophies or fields.quest_back then
		viewing[player:get_player_name()] = fields.quest_trophies and true or nil
		return true
	end
	if fields.quest_next and progress >= quest.count then
		player:set_attribute("blockcolor:quest", (index + 1) .. ",0")
		return true
	end
	if fields.quest_take then
		hold(player, item_of(quest))
		minetest.close_formspec(player:get_player_name(), "")
		return true
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	viewing[player:get_player_name()] = nil
end)

return messages
