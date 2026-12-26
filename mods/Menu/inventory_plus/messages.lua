-- Little challenges sent to the phone; each one completed is worth a star.
local hold = ...
local S = minetest.get_translator("inventory_plus")

local messages = {}

local quests = {
	{item = "color:pink", count = 10,
		text = S("I dream of a pink house. Can you place 10 pink blocks?")},
	{item = "flowers:red", count = 5,
		text = S("My garden looks sad. Can you plant 5 red flowers?")},
	{item = "light:yellow", count = 4,
		text = S("The nights are dark. Can you place 4 yellow lights?")},
	{item = "fence:white", count = 8,
		text = S("My animals run away! Can you place 8 white fences?")},
	{item = "glass:blue", count = 6,
		text = S("I want to see the sky. Can you place 6 blue glass panes?")},
	{item = "carpet:green", count = 9,
		text = S("A soft floor would be nice. Can you place 9 green carpets?")},
	{brush = "orange", count = 5,
		text = S("Orange is my favourite. Can you paint 5 blocks with the orange brush?")},
	{item = "color:black", count = 10,
		text = S("The village needs a road. Can you place 10 black blocks?")},
}
messages.quests = quests

local function state(player)
	local index, progress = (player:get_attribute("blockcolor:quest") or ""):match("^(%d+),(%d+)$")
	index = tonumber(index) or 1
	return quests[(index - 1) % #quests + 1], index, tonumber(progress) or 0
end

local function stars(player)
	return tonumber(player:get_attribute("blockcolor:stars") or 0) or 0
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
		player:set_attribute("blockcolor:stars", tostring(stars(player) + 1))
		minetest.chat_send_player(player:get_player_name(),
			S("Elodie: Thank you! You earned a star."))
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

function messages.draw(formspec, player, wide)
	local quest, index, progress = state(player)
	player:set_attribute("blockcolor:quest_seen", tostring(index))
	local done = progress >= quest.count
	local grid = wide
		and {x = 1.8, width = 14, from_y = 1.6, text_y = 2.2, text_height = 2,
			bar_y = 4.5, take = "3,6.2;5.5,0.95", back = "9.1,6.2;5.5,0.95"}
		or {x = 0.45, width = 5.5, from_y = 1.8, text_y = 2.5, text_height = 2.6,
			bar_y = 5.4, take = "0.45,7;5.5,0.85", back = "0.45,9.95;5.5,0.75"}
	local function card(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
			grid.x, grid.from_y, grid.width, grid.text_y + grid.text_height - grid.from_y)
		.. ("label[%.2f,%.2f;%s]"):format(grid.x + 0.2, grid.from_y + 0.35,
			minetest.formspec_escape(S("Mayor Elodie")))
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
			minetest.formspec_escape(progress .. " / " .. quest.count .. "    "
				.. S("Stars: @1", stars(player))))
	if done then
		formspec = formspec .. card(grid.take, "quest_next", S("Next message"), "#2E7D32")
	else
		formspec = formspec .. card(grid.take, "quest_take", S("Take what I need"), "#31455F")
	end
	return formspec .. card(grid.back, "main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function messages.handle(player, fields)
	local quest, index, progress = state(player)
	if fields.quest_next and progress >= quest.count then
		player:set_attribute("blockcolor:quest", (index + 1) .. ",0")
		return true
	end
	if fields.quest_take then
		hold(player, quest.item or "inventory_plus:brush_" .. quest.brush)
		minetest.close_formspec(player:get_player_name(), "")
		return true
	end
	return false
end

return messages
