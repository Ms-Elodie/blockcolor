-- The villagers of the city, to call, visit or talk to from the phone.
local S = minetest.get_translator("bc_phone")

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

-- A villager's profile also says who a parent is; the mayor does not.
local function identity_label(contact)
	local woman = contact.gender == "Female"
	if contact.couple == "gay" then return S("Man, gay") end
	if contact.couple == "lesbian" then return S("Woman, lesbian") end
	if contact.couple == "bi" then
		return woman and S("Woman, bisexual") or S("Man, bisexual")
	end
	if contact.couple == "trans" then
		return woman and S("Trans woman") or S("Trans man")
	end
	if contact.couple == "straight" then
		return woman and S("Woman, straight") or S("Man, straight")
	end
	return role_label(contact)
end

-- The title of a man and of a woman working for each public service.
local jobs = {
	police = {S("Police officer"), S("Policewoman")},
	hospital = {S("Nurse"), S("Nurse (woman)")},
	fire = {S("Firefighter"), S("Firefighter (woman)")},
	taxi = {S("Taxi driver"), S("Taxi driver (woman)")},
	post = {S("Postman"), S("Postwoman")},
}

-- The trades of the other adults, each with its title for a man and for a woman.
local trades = {
	{S("Baker"), S("Baker (woman)")}, {S("Shopkeeper"), S("Shopkeeper (woman)")},
	{S("Waiter"), S("Waitress")}, {S("Teacher"), S("Teacher (woman)")},
	{S("Librarian"), S("Librarian (woman)")}, {S("Gardener"), S("Gardener (woman)")},
	{S("Florist"), S("Florist (woman)")}, {S("Farmer"), S("Farmer (woman)")},
	{S("Cook"), S("Cook (woman)")}, {S("Carpenter"), S("Carpenter (woman)")},
	{S("Mason"), S("Mason (woman)")}, {S("Painter"), S("Painter (woman)")},
	{S("Mechanic"), S("Mechanic (woman)")}, {S("Electrician"), S("Electrician (woman)")},
	{S("Plumber"), S("Plumber (woman)")}, {S("Architect"), S("Architect (woman)")},
	{S("Doctor"), S("Doctor (woman)")}, {S("Vet"), S("Vet (woman)")},
	{S("Hairdresser"), S("Hairdresser (woman)")}, {S("Tailor"), S("Seamstress")},
	{S("Musician"), S("Musician (woman)")}, {S("Photographer"), S("Photographer (woman)")},
	{S("Butcher"), S("Butcher (woman)")}, {S("Fisherman"), S("Fisherwoman")},
}

local function job_label(contact)
	-- The same villager always has the same trade.
	local titles = jobs[contact.job] or trades[
		(((contact.house or 1) - 1) * 2 + contact.role - 1) % #trades + 1]
	return titles[contact.gender == "Female" and 2 or 1]
end

-- Ages never change: children are 4 to 12, and parents of a home are close in age.
local function age_of(contact)
	local house = contact.house or 1
	if contact.role == 3 then return 4 + house * 5 % 9 end
	local age = 26 + house * 11 % 28
	return contact.role == 2 and age + house % 5 - 2 or age
end

contacts.job_label, contacts.age_of = job_label, age_of
contacts.identity_label = identity_label

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

local function label(x, y, text)
	return ("label[%.2f,%.2f;%s]"):format(x, y, minetest.formspec_escape(text))
end

-- A line of the contact list: the villager's face, then the name and the number.
-- A button centres a text of two lines as a block, so the text is a hypertext and
-- a see-through button over the whole line takes the click.
local function entry_card(player, index, contact, x, y, width, height)
	local area = ("%.2f,%.2f;%.2f,%.2f"):format(x, y, width, height)
	local mesh, texture = city().portrait(contact)
	local field = "contact_" .. index
	local text = (contact.name .. " - " .. role_label(contact) .. "\n" .. contact.number)
		:gsub("[\\<]", "\\%0")
	return "box[" .. area .. ";" .. (contact.role == 4 and "#AD1457" or "#31455F") .. "]"
		.. ("model[%.2f,%.2f;%.2f,%.2f;contact_face_%d;%s;%s;0,200;false;false;0,0]"):format(
			x + 0.05, y, height, height, index, mesh, minetest.formspec_escape(texture))
		-- a little taller than the line, or a scrollbar shows up
		.. ("hypertext[%.2f,%.2f;%.2f,%.2f;contact_text_%d;%s]"):format(
			x + height, y - 0.06, width - height - 0.1, height + 0.12, index,
			minetest.formspec_escape(("<global halign=center valign=middle "
				.. "color=#F5F7FA size=%d>"):format(
				math.floor(13 * bc_core.text_scale(player))) .. text))
		.. "style[" .. field .. ";bgcolor=#00000000;border=false]"
		.. "button[" .. area .. ";" .. field .. ";]"
end

local function selected(state, list)
	for _, contact in ipairs(list) do
		if contact.id == state.selected then return contact end
	end
end

-- Renaming is a change of the world, like the weather.
local function can_rename(player)
	return city().set_villager_name ~= nil and (not city().can_change_world_settings
		or city().can_change_world_settings(player))
end

local function draw_rename(formspec, player, contact, wide)
	local grid = wide
		and {field = "4,4;9.6,0.9", ok = "4,5.4;4.6,0.9", cancel = "9,5.4;4.6,0.9",
			x = 4, y = 6.9}
		or {field = "0.45,4.3;5.5,0.85", ok = "0.45,5.6;5.5,0.85",
			cancel = "0.45,6.65;5.5,0.85", x = 0.45, y = 7.9}
	return formspec
		.. "field[" .. grid.field .. ";contact_name;"
		.. minetest.formspec_escape(S("New name")) .. ";"
		.. minetest.formspec_escape(contact.name) .. "]"
		.. "field_close_on_enter[contact_name;false]"
		.. card(grid.ok, "contact_name_ok", S("Rename"), "#2E7D32")
		.. card(grid.cancel, "contact_name_cancel", S("Cancel"), "#455A64")
		.. label(grid.x, grid.y, S("Leave empty to get the old name back."))
end

local function draw_contact(formspec, player, contact, state, wide)
	local grid = wide
		and {x = 1.8, width = 14, y = 1.6, reply_y = 3.4, reply_height = 1.5,
			columns = 2, button_x = 3, button_y = 5.2, step_x = 6.1, step_y = 0.74,
			button = "5.9,0.66", list = "3,8.2;5.5,0.85", back = "9.1,8.2;5.5,0.85"}
		or {x = 0.45, width = 5.5, y = 1.75, reply_y = 3.55, reply_height = 1.7,
			columns = 1, button_x = 0.45, button_y = 5.42, step_x = 0, step_y = 0.64,
			button = "5.5,0.57", list = "0.45,9.95;2.65,0.75", back = "3.3,9.95;2.65,0.75"}
	local distance = math.floor(vector.distance(player:get_pos(), contact.pos) + 0.5)
	local mesh, texture = city().portrait(contact)
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,1.6;#26364C]"):format(grid.x, grid.y, grid.width)
		.. ("model[%.2f,%.2f;2.1,2.1;contact_face;%s;%s;0,200;false;false;0,0]"):format(
			grid.x + grid.width - 2, grid.y - 0.25, mesh,
			minetest.formspec_escape(texture))
		.. label(grid.x + 0.25, grid.y + 0.35,
			(contact.role == 1 or contact.role == 2)
				and contact.name .. " - " .. job_label(contact) or contact.name)
		-- Adults tell more about themselves on their MyBlock profile.
		.. label(grid.x + 0.25, grid.y + 0.8, contact.role == 3
			and contact.number .. "    " .. S("@1 years old", age_of(contact))
			or contact.number)
		.. label(grid.x + 0.25, grid.y + 1.25, role_label(contact) .. "    "
			.. S("@1 m away", distance))
	if state.renaming then
		return draw_rename(formspec, player, contact, wide)
	end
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
	-- Adults have a MyBlock profile.
	if contact.role ~= 3 then
		table.insert(actions, 5, {"contact_social", S("MyBlock profile"), "#0277BD"})
	end
	if can_rename(player) then
		actions[#actions + 1] = {"contact_rename", S("Rename"), "#AD1457"}
	end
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

local function draw_keypad(formspec, player, state, wide)
	local grid = wide
		and {x = 5.8, width = 6, y = 1.6, key_y = 3.55, key_height = 0.95, step = 1.1,
			list = "3,8.2;5.5,0.85", back = "9.1,8.2;5.5,0.85"}
		or {x = 0.45, width = 5.5, y = 1.75, key_y = 3.9, key_height = 1.2, step = 1.35,
			list = "0.45,9.95;2.65,0.75", back = "3.3,9.95;2.65,0.75"}
	local size = math.floor(22 * bc_core.text_scale(player))
	local function screen(name, y, height, content)
		return ("hypertext[%.2f,%.2f;%.2f,%.2f;%s;"):format(grid.x, y, grid.width, height, name)
			.. minetest.formspec_escape(("<global color=#F5F7FA halign=center size=%d>")
				:format(size) .. content) .. "]"
	end
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,0.9;#26364C]"):format(grid.x, grid.y, grid.width)
		.. screen("dial_number", grid.y + 0.2, 0.7, (state.dialed:gsub("..", "%0 ")))
	if state.message then
		formspec = formspec .. screen("dial_message", grid.y + 1.05, 0.95, state.message)
	end
	local width = (grid.width - 0.3) / 3
	local keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "erase", "0", "call"}
	for index, key in ipairs(keys) do
		local text, color = key, "#31455F"
		if key == "erase" then
			text, color = S("Erase"), "#6D4C41"
		elseif key == "call" then
			text, color = S("Call"), "#2E7D32"
		end
		formspec = formspec .. card(("%.2f,%.2f;%.2f,%.2f"):format(
			grid.x + (index - 1) % 3 * (width + 0.15),
			grid.key_y + math.floor((index - 1) / 3) * grid.step, width, grid.key_height),
			"dial_" .. key, text, color)
	end
	return formspec
		.. card(grid.list, "contact_list", S("Contacts"), "#31455F")
		.. card(grid.back, "main", S("Back to menu"), "#455A64")
end

function contacts.draw(formspec, player, wide)
	if not city() then return formspec end
	local state = state_of(player)
	if state.dialed then
		return draw_keypad(formspec, player, state, wide)
	end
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
		if wide then
			formspec = formspec .. entry_card(player, index, entry,
				1.75 + (index - 1) % 2 * 7.2, 1.6 + math.floor((index - 1) / 2) * 1.15,
				6.9, 0.95)
		else
			formspec = formspec .. entry_card(player, index, entry,
				0.45, 1.75 + (index - 1) * 0.95, 5.5, 0.82)
		end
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
	return formspec
		.. card(wide and "3,8.2;5.5,0.85" or "0.45,9.95;2.65,0.75",
			"contact_keypad", S("Keypad"), "#2E7D32")
		.. card(wide and "9.1,8.2;5.5,0.85" or "3.3,9.95;2.65,0.75",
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

-- The villager who owns the dialled number answers after ringing for a moment.
local function dial(player, state)
	local list = city().contacts()
	local found
	for _, contact in ipairs(list) do
		if contact.number:gsub("%D", "") == state.dialed then found = contact end
	end
	if not found then
		state.message = S("This number does not exist.")
		return
	end
	local name = player:get_player_name()
	local ringing = {}
	state.ringing, state.message = ringing, S("Calling @1...", found.name)
	minetest.after(2, function()
		-- Any other key or page hangs up.
		if states[name] ~= state or state.ringing ~= ringing then return end
		state.ringing, state.dialed = nil, nil
		state.selected = found.id
		state.reply = found.name .. " : " .. S("Hello? It is @1!", found.name)
		if redraw then redraw(minetest.get_player_by_name(name)) end
	end)
end

function contacts.selected_id(player)
	return state_of(player).selected
end

-- Returns true when the page must be redrawn.
function contacts.handle(player, fields)
	if not city() then return false end
	local state = state_of(player)
	if fields.contacts or fields.contact_list then
		state.selected, state.reply, state.dialed, state.ringing = nil, nil, nil, nil
		state.renaming = nil
		return true
	end
	if state.renaming then
		local contact = selected(state, city().contacts())
		if contact and (fields.contact_name_ok or fields.key_enter_field == "contact_name")
				and can_rename(player) then
			if contact.role == 4 then
				city().rename_mayor(fields.contact_name)
			else
				city().set_villager_name(contact.id, fields.contact_name)
			end
			contact = selected(state, city().contacts())
			state.renaming = nil
			state.reply = contact.name .. " : " .. S("From now on, my name is @1!", contact.name)
			return true
		end
		if fields.contact_name_cancel then
			state.renaming = nil
			return true
		end
	end
	if fields.contact_keypad then
		state.dialed, state.message, state.ringing = "", nil, nil
		return true
	end
	if state.dialed then
		if fields.dial_call then
			dial(player, state)
			return true
		end
		local key
		for digit = 0, 9 do
			if fields["dial_" .. digit] then key = tostring(digit) end
		end
		if key or fields.dial_erase then
			state.dialed = key and (state.dialed .. key):sub(1, 10) or state.dialed:sub(1, -2)
			state.message, state.ringing = nil, nil
			return true
		end
		return false
	end
	if fields.contact_previous or fields.contact_next then
		state.page = state.page + (fields.contact_next and 1 or -1)
		return true
	end
	for index, id in ipairs(state.ids or {}) do
		if fields["contact_" .. index] then
			state.selected, state.reply, state.renaming = id, nil, nil
			return true
		end
	end
	if fields.contact_rename then
		state.renaming = can_rename(player) and selected(state, city().contacts()) ~= nil
		return true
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
