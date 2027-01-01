-- The phone page that renames the mayor and changes her questions and answers.
local S = minetest.get_translator("bc_phone")

local mayor = {}
local states = {}

local function city()
	return blockcolor_city and blockcolor_city.chat_entries and blockcolor_city
end

function mayor.allowed(player)
	return city() and city().can_change_world_settings(player) and true or false
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function textarea(area, field, label, lines)
	return "textarea[" .. area .. ";" .. field .. ";" .. minetest.formspec_escape(label)
		.. ";" .. minetest.formspec_escape(table.concat(lines or {}, "\n")) .. "]"
end

function mayor.draw(formspec, player, wide)
	if not mayor.allowed(player) then
		return formspec
			.. ("hypertext[%s;refused;%s]"):format(wide and "3,3;11.6,3" or "0.45,3;5.5,3",
				minetest.formspec_escape("<global color=#F5F7FA>"
					.. S("Only the owner of the world can change these answers.")))
			.. card(wide and "6.05,8.2;5.5,0.85" or "0.45,9.95;5.5,0.75",
				"messages", S("Messages"), "#31455F")
	end
	local name = player:get_player_name()
	states[name] = states[name] or {}
	local state = states[name]
	local entries = city().chat_entries()
	local entry = entries[state.index]
	local titles = {}
	for index, item in ipairs(entries) do
		titles[index] = minetest.formspec_escape(item.questions[1])
	end
	local grid = wide and {
		name = "1.75,1.75;4.2,0.7", rename = "6.05,1.75;2.6,0.7",
		list = "1.75,2.8;6.9,5",
		questions = "9.1,1.75;6.9,2", answers = "9.1,4.35;6.9,3.45",
		note = "1.75,8.15",
		buttons = {"1.75,8.45;2.7,0.75", "4.61,8.45;2.7,0.75", "7.47,8.45;2.7,0.75",
			"10.33,8.45;2.7,0.75", "13.19,8.45;2.7,0.75"},
	} or {
		name = "0.45,1.85;3.5,0.7", rename = "4.1,1.85;1.85,0.7",
		list = "0.45,2.75;5.5,2.2",
		questions = "0.45,5.35;5.5,1.2", answers = "0.45,6.95;5.5,1.6",
		note = "0.45,8.8",
		buttons = {"0.45,9.1;1.75,0.7", "2.33,9.1;1.75,0.7", "4.2,9.1;1.75,0.7",
			"0.45,9.95;2.65,0.75", "3.3,9.95;2.65,0.75"},
	}
	return formspec
		.. "field[" .. grid.name .. ";qa_name;"
		.. minetest.formspec_escape(S("Mayor's name")) .. ";"
		.. minetest.formspec_escape(state.name or city().mayor_name()) .. "]"
		.. "field_close_on_enter[qa_name;false]"
		.. card(grid.rename, "qa_rename", S("Rename"), "#6A3D7A")
		.. "textlist[" .. grid.list .. ";qa_list;" .. table.concat(titles, ",") .. ";"
		.. (entry and state.index or 0) .. ";false]"
		.. textarea(grid.questions, "qa_questions", S("Questions (one per line)"),
			state.questions or entry and entry.questions)
		.. textarea(grid.answers, "qa_answers", S("Answers (one per line)"),
			state.answers or entry and entry.answers)
		.. "label[" .. grid.note .. ";" .. minetest.formspec_escape(state.note or "") .. "]"
		.. card(grid.buttons[1], "qa_new", S("New"), "#31455F")
		.. card(grid.buttons[2], "qa_save", entry and S("Save") or S("Add"), "#2E7D32")
		.. card(grid.buttons[3], "qa_delete", S("Delete"), "#8E2B2B")
		.. card(grid.buttons[4], "qa_reset",
			state.confirm and S("Confirm?") or S("Restore defaults"), "#6D4C41")
		.. card(grid.buttons[5], "messages", S("Messages"), "#455A64")
end

-- Returns true when the page must be redrawn.
function mayor.handle(player, fields)
	local name = player:get_player_name()
	if fields.mayor then
		states[name] = {}
		return true
	end
	local state = states[name]
	if not state or fields.quit or not mayor.allowed(player) then return false end
	local selected = fields.qa_list
		and minetest.explode_textlist_event(fields.qa_list)
	local confirm = state.confirm
	-- Keeps what is being written while the page is redrawn.
	local draft = {
		index = state.index, name = fields.qa_name,
		questions = fields.qa_questions and {fields.qa_questions},
		answers = fields.qa_answers and {fields.qa_answers},
	}
	if fields.qa_save then
		local index = city().save_chat_entry(state.index,
			fields.qa_questions, fields.qa_answers)
		if index then
			draft = {index = index, note = S("Saved.")}
		else
			draft.note = S("Write a question and an answer.")
		end
	elseif fields.qa_rename or fields.key_enter_field == "qa_name" then
		city().rename_mayor(fields.qa_name)
		draft.name = nil
		draft.note = S("The mayor is now called @1.", city().mayor_name())
	elseif fields.qa_new then
		draft = {}
	elseif fields.qa_delete then
		if not (state.index and city().delete_chat_entry(state.index)) then
			return false
		end
		draft = {note = S("Deleted.")}
	elseif fields.qa_reset then
		if confirm then
			city().reset_chat_entries()
			draft = {note = S("The original answers are back.")}
		else
			draft.confirm = true
		end
	elseif selected and selected.type ~= "INV" and selected.index
			and selected.index ~= state.index then
		draft = {index = selected.index}
	else
		return false
	end
	states[name] = draft
	return true
end

minetest.register_on_leaveplayer(function(player)
	states[player:get_player_name()] = nil
end)

return mayor
