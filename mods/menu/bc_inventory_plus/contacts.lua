-- The villagers of the city, to call, visit or talk to from the phone.
local S = minetest.get_translator("bc_inventory_plus")

local contacts = {}
local states = {}

local function city()
	return blockcolor_city and blockcolor_city.contacts and blockcolor_city
end

function contacts.available()
	return city() ~= nil
end

local function state_of(player)
	local name = player:get_player_name()
	states[name] = states[name] or {page = 1}
	return states[name]
end

local function role_label(contact)
	if contact.role == 4 then return S("Mayor") end
	if contact.role == 3 then return S("Child") end
	return contact.gender == "Female" and S("Villager (woman)") or S("Villager (man)")
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function label(x, y, text)
	return ("label[%.2f,%.2f;%s]"):format(x, y, minetest.formspec_escape(text))
end

local function selected(state, list)
	for _, contact in ipairs(list) do
		if contact.id == state.selected then return contact end
	end
end

local function draw_contact(formspec, player, contact, state, wide)
	local grid = wide
		and {x = 1.8, width = 14, y = 1.6, reply_y = 3.4, reply_height = 1.5,
			columns = 2, button_x = 3, button_y = 5.2, step_x = 6.1, step_y = 1.05,
			button = "5.9,0.9", list = "3,8.2;5.5,0.85", back = "9.1,8.2;5.5,0.85"}
		or {x = 0.45, width = 5.5, y = 1.75, reply_y = 3.55, reply_height = 1.7,
			columns = 1, button_x = 0.45, button_y = 5.45, step_x = 0, step_y = 0.86,
			button = "5.5,0.75", list = "0.45,9.95;2.65,0.75", back = "3.3,9.95;2.65,0.75"}
	local distance = math.floor(vector.distance(player:get_pos(), contact.pos) + 0.5)
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,1.6;#26364C]"):format(grid.x, grid.y, grid.width)
		.. label(grid.x + 0.25, grid.y + 0.45, contact.name)
		.. label(grid.x + 0.25, grid.y + 1.1, role_label(contact) .. "    "
			.. S("@1 m away", distance))
	if state.reply then
		formspec = formspec
			.. ("box[%.2f,%.2f;%.2f,%.2f;#31455F]"):format(
				grid.x, grid.reply_y, grid.width, grid.reply_height)
			.. ("hypertext[%.2f,%.2f;%.2f,%.2f;reply;%s]"):format(
				grid.x + 0.15, grid.reply_y + 0.15,
				grid.width - 0.3, grid.reply_height - 0.3,
				minetest.formspec_escape(("<global color=#F5F7FA size=%d>"):format(
					math.floor(15 * bc_core.text_scale(player))) .. state.reply))
	end
	local actions = {
		{"contact_call", S("Call: come to me"), "#2E7D32"},
		{"contact_visit", S("Go and see"), "#1565C0"},
		{"contact_hello", S("Say hello"), "#6A1B9A"},
		{"contact_how", S("Ask how they are"), "#6A1B9A"},
		{"contact_home", S("Send back home"), "#6D4C41"},
	}
	for index, action in ipairs(actions) do
		formspec = formspec .. card(("%.2f,%.2f;%s"):format(
			grid.button_x + ((index - 1) % grid.columns) * grid.step_x,
			grid.button_y + math.floor((index - 1) / grid.columns) * grid.step_y,
			grid.button), action[1], action[2], action[3])
	end
	return formspec
		.. card(grid.list, "contact_list", S("Contacts"), "#31455F")
		.. card(grid.back, "main", S("Back to menu"), "#455A64")
end

function contacts.draw(formspec, player, wide)
	if not city() then return formspec end
	local state = state_of(player)
	local list = city().contacts()
	local contact = selected(state, list)
	if contact then
		return draw_contact(formspec, player, contact, state, wide)
	end

	local per_page = wide and 10 or 8
	local pages = math.max(1, math.ceil(#list / per_page))
	state.page = math.max(1, math.min(pages, state.page))
	state.ids = {}
	for index = 1, per_page do
		local entry = list[(state.page - 1) * per_page + index]
		if not entry then break end
		state.ids[index] = entry.id
		local area = wide
			and ("%.2f,%.2f;6.9,0.95"):format(1.75 + (index - 1) % 2 * 7.2,
				1.6 + math.floor((index - 1) / 2) * 1.15)
			or ("0.45,%.2f;5.5,0.82"):format(1.75 + (index - 1) * 0.95)
		formspec = formspec .. card(area, "contact_" .. index,
			entry.name .. " - " .. role_label(entry), entry.role == 4 and "#AD1457" or "#31455F")
	end
	if #list == 0 then
		formspec = formspec .. label(wide and 6 or 0.6, 3, S("Nobody to call yet."))
	end
	if pages > 1 then
		formspec = formspec
			.. card(wide and "5.3,7.4;1.5,0.7" or "0.45,9.4;1.5,0.45",
				"contact_previous", "<", "#455A64")
			.. label(wide and 8.4 or 2.8, wide and 7.75 or 9.62, state.page .. " / " .. pages)
			.. card(wide and "10.8,7.4;1.5,0.7" or "4.45,9.4;1.5,0.45",
				"contact_next", ">", "#455A64")
	end
	return formspec .. card(wide and "6.05,8.2;5.5,0.85" or "0.45,9.95;5.5,0.75",
		"main", S("Back to menu"), "#455A64")
end

local function visit(player, resident)
	local name = player:get_player_name()
	-- Like the GPS saved places, travelling needs a privilege in multiplayer.
	if not (minetest.is_singleplayer()
			or minetest.check_player_privs(name, {teleport = true})) then
		minetest.chat_send_player(name, S("You need the teleport privilege."))
		return
	end
	if player.get_attach and player:get_attach() then
		player:set_detach()
	end
	local pos = resident.object:get_pos()
	player:set_pos({x = pos.x, y = pos.y - (resident.half or 0.95) + 0.5, z = pos.z})
	minetest.close_formspec(name, "")
end

local redraw

function contacts.register(callback)
	redraw = callback
end

local function act(player, contact, action)
	local name = player:get_player_name()
	local state = state_of(player)
	city().reach(contact, function(resident)
		player = minetest.get_player_by_name(name)
		if not player then return end
		if not resident then
			state.reply = S("@1 cannot be reached right now.", contact.name)
		elseif action == "visit" then
			visit(player, resident)
		elseif action == "call" then
			if city().call_resident(player, resident) then
				minetest.chat_send_player(name, S("@1 is coming!", contact.name))
				minetest.close_formspec(name, "")
			else
				state.reply = S("@1 is busy with someone else.", contact.name)
			end
		elseif action == "home" then
			state.reply = city().send_home(player, resident)
				and S("@1 went back home.", contact.name)
				or S("@1 is busy with someone else.", contact.name)
		else
			state.reply = contact.name .. " : " .. city().talk_reply(resident, action)
		end
		if redraw then redraw(player) end
	end)
end

-- Returns true when the page must be redrawn.
function contacts.handle(player, fields)
	if not city() then return false end
	local state = state_of(player)
	if fields.contacts or fields.contact_list then
		state.selected, state.reply = nil, nil
		return true
	end
	if fields.contact_previous or fields.contact_next then
		state.page = state.page + (fields.contact_next and 1 or -1)
		return true
	end
	for index, id in ipairs(state.ids or {}) do
		if fields["contact_" .. index] then
			state.selected, state.reply = id, nil
			return true
		end
	end
	for _, action in ipairs({"call", "visit", "hello", "how", "home"}) do
		if fields["contact_" .. action] then
			local contact = selected(state, city().contacts())
			if contact then
				state.reply = nil
				act(player, contact, action)
			end
			return true
		end
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	states[player:get_player_name()] = nil
end)

return contacts
