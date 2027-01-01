-- BlocCoeur, the pretend dating site of the village: pick two single adults who
-- like each other, then choose who moves in with whom.
local ui = ...
local S = minetest.get_translator("bc_phone")

local dating = {}

local function singles()
	local city = blockcolor_city
	local list = {}
	for _, contact in ipairs(city and city.contacts and city.contacts() or {}) do
		if contact.single then list[#list + 1] = contact end
	end
	return list
end

local function find(list, id)
	for _, contact in ipairs(list) do
		if contact.id == id then return contact end
	end
end

local function matches(list, contact)
	local found = {}
	for _, other in ipairs(list) do
		if blockcolor_city.can_match(contact, other) then found[#found + 1] = other end
	end
	return found
end

local function title(area, content, player)
	return ui.text({x = area.x, y = area.y, width = area.width, height = 0.8},
		"web_date_title", content, player, 14)
end

local function draw_list(player, state, area, wide, list, heading)
	local columns = wide and 2 or 1
	local per_page = columns * math.floor((area.height - 1.5) / 0.8)
	local pages = math.max(1, math.ceil(#list / per_page))
	state.date_page = math.max(1, math.min(pages, state.date_page or 1))
	state.date_shown = {}
	local form = title(area, heading, player)
	local width = (area.width - (columns - 1) * 0.15) / columns
	for index = 1, per_page do
		local contact = list[(state.date_page - 1) * per_page + index]
		if not contact then break end
		state.date_shown[index] = contact.id
		form = form .. ui.card(area.x + (index - 1) % columns * (width + 0.15),
			area.y + 0.85 + math.floor((index - 1) / columns) * 0.8, width, 0.7,
			"web_date_" .. index, contact.name, "#AD1457")
	end
	local y = area.y + area.height - 0.55
	if pages > 1 then
		form = form
			.. ui.card(area.x, y, 1.2, 0.55, "web_date_previous", "<", "#455A64")
			.. ui.card(area.x + area.width - 1.2, y, 1.2, 0.55,
				"web_date_next", ">", "#455A64")
	end
	if state.date_first then
		form = form .. ui.card(area.x + 1.35, y, area.width - 2.7, 0.55,
			"web_date_back", S("Back"), "#31455F")
	end
	return form
end

function dating.draw(player, state, area, wide)
	local list = singles()
	if state.date_news then
		return ui.text({x = area.x, y = area.y + 0.4, width = area.width, height = 3},
				"web_date_done", state.date_news, player)
			.. ui.card(area.x, area.y + area.height - 0.85, area.width, 0.85,
				"web_date_back", S("Back"), "#31455F")
	end
	local first = find(list, state.date_first)
	local second = first and find(list, state.date_second)
	if not first then
		state.date_first, state.date_second = nil, nil
		local lonely = {}
		for _, contact in ipairs(list) do
			if #matches(list, contact) > 0 then lonely[#lonely + 1] = contact end
		end
		return draw_list(player, state, area, wide, lonely,
			#lonely > 0 and S("BlocCoeur: who is looking for love?")
				or S("Everybody has found love!"))
	end
	if not second then
		state.date_second = nil
		return draw_list(player, state, area, wide, matches(list, first),
			S("Who would suit @1?", first.name))
	end
	return title(area, S("@1 and @2 like each other!", first.name, second.name), player)
		.. ui.card(area.x, area.y + 1.2, area.width, 0.85, "web_date_move_first",
			S("@1 moves in with @2", first.name, second.name), "#AD1457")
		.. ui.card(area.x, area.y + 2.2, area.width, 0.85, "web_date_move_second",
			S("@1 moves in with @2", second.name, first.name), "#AD1457")
		.. ui.card(area.x, area.y + area.height - 0.85, area.width, 0.85,
			"web_date_back", S("Back"), "#31455F")
end

function dating.reset(state)
	state.date_first, state.date_second, state.date_news = nil, nil, nil
	state.date_page, state.date_shown = 1, nil
end

-- Returns true when the page must be redrawn.
function dating.handle(player, state, fields)
	if fields.web_date_back then
		if state.date_second then
			state.date_second = nil
		else
			dating.reset(state)
		end
		state.date_page = 1
		return true
	end
	if fields.web_date_previous or fields.web_date_next then
		state.date_page = (state.date_page or 1) + (fields.web_date_next and 1 or -1)
		return true
	end
	if (fields.web_date_move_first or fields.web_date_move_second) and state.date_second then
		local list = singles()
		local mover, host = find(list, state.date_first), find(list, state.date_second)
		if fields.web_date_move_second then mover, host = host, mover end
		dating.reset(state)
		if not (mover and host) then return true end
		local moved, newcomer = blockcolor_city.move_together(player, mover, host)
		if not moved then
			state.date_news = S("Only the host or a server administrator can change this.")
		else
			state.date_news = S("@1 and @2 now live together.", mover.name, host.name)
			if newcomer then
				state.date_news = state.date_news .. "\n\n"
					.. S("@1 moves into the empty house.", newcomer)
			end
		end
		return true
	end
	for index, id in ipairs(state.date_shown or {}) do
		if fields["web_date_" .. index] then
			if state.date_first then
				state.date_second = id
			else
				state.date_first = id
			end
			state.date_page, state.date_shown = 1, nil
			return true
		end
	end
	return false
end

return dating
