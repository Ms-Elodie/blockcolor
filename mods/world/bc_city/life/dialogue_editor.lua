-- The commands that rename Elodie and change her questions and answers.
-- The phone has a page for the same changes.
return function(city)
	local core, S = core, city.S

	local function allowed(name)
		return city.can_change_world_settings(core.get_player_by_name(name))
	end

	local function refusal()
		return S("Only the owner of the world can change Elodie's answers.")
	end

	function city.rename_mayor(text)
		city.set_mayor_name(text)
		for _, resident in pairs(city.live or {}) do
			if resident.role == 4 and resident.object:get_pos() then
				city.refresh_nametag(resident)
			end
		end
		return S("The mayor is now called @1.", city.mayor_name())
	end

	local function usage()
		return S("Use: /elodie_answers list, add question = answer, "
			.. "edit number question = answer, delete number, reset. "
			.. "Separate several questions or answers with |")
	end

	local function command(name, param)
		if not allowed(name) then return false, refusal() end
		local action, rest = param:match("^%s*(%S*)%s*(.-)%s*$")
		action = action:lower()
		if action == "" then
			return true, S("On the phone: Messages, then Name and answers.")
				.. "\n" .. usage()
		end
		local list = city.chat_entries()
		if action == "list" then
			local lines = {}
			for index, entry in ipairs(list) do
				lines[index] = index .. ". " .. entry.questions[1] .. " = " .. entry.answers[1]
			end
			return true, table.concat(lines, "\n")
		elseif action == "reset" then
			city.reset_chat_entries()
			return true, S("The original answers are back.")
		end

		local index
		if action == "edit" or action == "delete" then
			local number, after = rest:match("^(%d+)%s*(.*)$")
			index, rest = tonumber(number), after or ""
			if not index or not list[index] then
				return false, S("There is no entry with this number.")
			end
		end
		if action == "delete" and rest == "" then
			city.delete_chat_entry(index)
			return true, S("Deleted.")
		end
		if action == "add" or action == "edit" then
			local questions, answers = rest:match("^([^=]*)=(.*)$")
			if questions and city.save_chat_entry(index,
					(questions:gsub("|", "\n")), (answers:gsub("|", "\n"))) then
				return true, S("Saved.")
			end
			return false, S("Write at least one question and one answer.")
		end
		return false, usage()
	end

	core.register_chatcommand("elodie_answers", {
		params = "[list | add q = a | edit n q = a | delete n | reset]",
		description = S("Change Elodie's questions and answers."),
		func = command,
	})

	core.register_chatcommand("elodie_name", {
		params = "[name | reset]",
		description = S("Rename Mayor Elodie."),
		func = function(name, param)
			if param:match("^%s*$") then
				return true, S("The mayor is now called @1.", city.mayor_name())
			end
			if not allowed(name) then return false, refusal() end
			return true, city.rename_mayor(
				param:match("^%s*reset%s*$") and "" or param)
		end,
	})
end
