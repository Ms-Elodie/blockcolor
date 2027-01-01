-- MyBlock, the pretend social network of the village, visited with BlockWeb.
local ui, people = ...
local S = minetest.get_translator("bc_phone")

local social = {}
local FRIENDS, POSTS = "bc_phone:social_friends", "bc_phone:social_posts"

local moods = {
	S("What a lovely day in the village!"),
	S("Who wants to dance at the square?"),
	S("I saw a cat on my roof this morning."),
	S("I am looking for a red flower for my garden."),
	S("Drivers, slow down near the zebra crossings!"),
	S("I baked too many cakes. Come and help me!"),
}

local comments = {
	S("Great!"), S("I love it!"), S("See you soon!"), S("So true!"), S("Well done!"),
}

local hobbies = {
	S("gardening"), S("dancing"), S("fishing"), S("painting"), S("reading"), S("cooking"),
	S("music"), S("cycling"), S("walking in the forest"), S("photography"),
	S("video games"), S("hiking in the mountains"),
}

local colors = {
	S("red"), S("blue"), S("green"), S("yellow"), S("pink"), S("purple"), S("orange"),
}

-- Each villager keeps the same two hobbies and favourite colour.
local function tastes(contact)
	local seed = (contact.house or 1) * 5 + contact.role * 3
	local first, second = blockcolor_city.hobby_indexes(contact, #hobbies)
	return hobbies[first] .. ", " .. hobbies[second],
		colors[(seed + math.floor(seed / 7)) % #colors + 1]
end

local function village_friends(contact, list)
	local city = blockcolor_city
	return city.friends_of and city.friends_of(contact, list) or {}
end

local function today()
	return minetest.get_day_count and minetest.get_day_count() or 0
end

-- Children have no account.
local function members()
	local city = blockcolor_city
	local list = {}
	for _, contact in ipairs(city and city.contacts and city.contacts() or {}) do
		if contact.role ~= 3 then list[#list + 1] = contact end
	end
	return list
end

local function lines(player, key)
	local list = {}
	for line in player:get_meta():get_string(key):gmatch("[^\n]+") do
		list[#list + 1] = line
	end
	return list
end

local function friends_of(player)
	local set = {}
	for _, id in ipairs(lines(player, FRIENDS)) do set[id] = true end
	return set
end

local function toggle_friend(player, id)
	local list, found = lines(player, FRIENDS), false
	for index = #list, 1, -1 do
		if list[index] == id then
			table.remove(list, index)
			found = true
		end
	end
	if not found then list[#list + 1] = id end
	player:get_meta():set_string(FRIENDS, table.concat(list, "\n"))
end

local function partner_of(contact, list)
	for _, other in ipairs(list) do
		if other.id == contact.partner then return other end
	end
end

-- What a villager says today.
local function mood(contact, index, list)
	local day = today()
	if contact.role == 4 then
		return S("The town hall is open. Your ideas are welcome!")
	end
	if blockcolor_city.weather == "rain" and (index + day) % 3 == 0 then
		return S("Rainy day... stay dry, neighbours!")
	end
	local kind = (index + day) % 3
	local partner = partner_of(contact, list)
	if kind == 1 then
		return S("Busy day at work: @1.", people.job_label(contact))
	elseif kind == 2 and partner then
		return S("A nice evening at home with @1.", partner.name)
	end
	local friend = (index + day) % 2 == 0 and village_friends(contact, list)[1]
	if friend then
		return S("Always happy to see my friend @1!", friend.contact.name)
	end
	return moods[(index * 5 + day) % #moods + 1]
end

-- Your own posts first, then your friends, then the rest of the village.
local function feed(player)
	local list, friends = members(), friends_of(player)
	local posts = {}
	if #list == 0 then return posts end
	local mine = lines(player, POSTS)
	for index = #mine, 1, -1 do
		local seed = 0
		for position = 1, #mine[index] do
			seed = (seed + mine[index]:byte(position) * position) % 10007
		end
		posts[#posts + 1] = {
			key = "mine:" .. mine[index], name = player:get_player_name(),
			text = mine[index] .. "\n" .. list[seed % #list + 1].name .. " : "
				.. comments[seed % #comments + 1],
			likes = seed % #list + 1,
		}
	end
	local first, others = {}, {}
	for index, contact in ipairs(list) do
		local post = {
			key = contact.id .. ":" .. today(), name = contact.name, contact = contact,
			text = mood(contact, index, list), likes = (index * 7 + today() * 3) % 12,
		}
		local group = friends[contact.id] and first or others
		group[#group + 1] = post
	end
	for _, group in ipairs({first, others}) do
		for _, post in ipairs(group) do posts[#posts + 1] = post end
	end
	return posts
end

local function rich(value)
	return (value:gsub("[\\<]", "\\%0"))
end

local function face(contact, name, x, y, size)
	local mesh, texture = blockcolor_city.portrait(contact)
	return ("model[%.2f,%.2f;%.2f,%.2f;%s;%s;%s;0,200;false;false;0,0]"):format(
		x, y, size, size, name, mesh, minetest.formspec_escape(texture))
end

local function draw_feed(player, state, area, wide)
	local posts = feed(player)
	if #posts == 0 then
		return ui.text(area, "web_social_empty", S("Nobody is on MyBlock yet."), player)
	end
	local form = ("field[%.2f,%.2f;%.2f,0.65;web_post;;]"):format(
			area.x, area.y, area.width - 1.5)
		.. "field_close_on_enter[web_post;false]"
		.. ui.card(area.x + area.width - 1.4, area.y, 1.4, 0.65,
			"web_publish", S("Publish"), "#2E7D32")
	local columns = wide and 2 or 1
	local per_page = columns * math.floor((area.height - 1.35) / 1.37)
	local pages = math.max(1, math.ceil(#posts / per_page))
	state.social_page = math.max(1, math.min(pages, state.social_page or 1))
	state.posts = {}
	local width = (area.width - (columns - 1) * 0.15) / columns
	for index = 1, per_page do
		local post = posts[(state.social_page - 1) * per_page + index]
		if not post then break end
		state.posts[index] = post
		local x = area.x + (index - 1) % columns * (width + 0.15)
		local y = area.y + 0.8 + math.floor((index - 1) / columns) * 1.37
		local liked = state.liked[post.key]
		form = form .. ("box[%.2f,%.2f;%.2f,1.3;#26364C]"):format(x, y, width)
		if post.contact then
			form = form .. face(post.contact, "social_face_" .. index, x, y + 0.15, 0.95)
				.. "style[web_profile_" .. index .. ";bgcolor=#00000000;border=false]"
				.. ("button[%.2f,%.2f;0.95,1.3;web_profile_%d;]"):format(x, y, index)
		else
			form = form .. ("image[%.2f,%.2f;0.75,0.75;bc_phone_app_contacts.png]"):format(
				x + 0.1, y + 0.27)
		end
		local size = math.floor(12 * bc_core.text_scale(player))
		-- The name and the like button share the first line; the text has the full width.
		form = form .. ui.text({x = x + 0.95, y = y + 0.08, width = width - 2.3,
				height = 0.45}, "web_name_" .. index, "<b>" .. rich(post.name) .. "</b>",
				player, 13)
			.. ("hypertext[%.2f,%.2f;%.2f,0.76;web_post_%d;%s]"):format(
				x + 0.95, y + 0.52, width - 1, index,
				minetest.formspec_escape(("<global color=#F5F7FA size=%d>"):format(size)
					.. rich(post.text)))
			.. ui.card(x + width - 1.3, y + 0.05, 1.25, 0.45, "web_like_" .. index,
				S("Like") .. " " .. (post.likes + (liked and 1 or 0)),
				liked and "#C62828" or "#31455F")
	end
	local y = area.y + area.height - 0.5
	if pages > 1 then
		form = form
			.. ui.card(area.x, y, 1.2, 0.5, "web_social_previous", "<", "#455A64")
			.. ui.card(area.x + area.width - 1.2, y, 1.2, 0.5,
				"web_social_next", ">", "#455A64")
	end
	local count = 0
	local friends = friends_of(player)
	for _, contact in ipairs(members()) do
		if friends[contact.id] then count = count + 1 end
	end
	return form .. ui.text({x = area.x + 1.3, y = y + 0.05, width = area.width - 2.6,
		height = 0.45}, "web_friends", S("Friends: @1", count), player)
end

local function draw_profile(player, state, area, wide, contact)
	local list = members()
	local details = {"<b>" .. rich(contact.name) .. "</b>"}
	if contact.role == 4 then
		details[#details + 1] = S("Mayor")
	else
		local partner = partner_of(contact, list)
		details[#details + 1] = S("Job: @1", people.job_label(contact))
		details[1] = details[1] .. ", " .. S("@1 years old", people.age_of(contact))
		details[#details + 1] = people.identity_label(contact)
		details[#details + 1] = partner and S("In a couple with @1", rich(partner.name))
			or S("Single")
	end
	local likes, color = tastes(contact)
	details[#details + 1] = S("Hobbies: @1", likes)
	details[#details + 1] = S("Favourite colour: @1", color)
	local friends, names = village_friends(contact, list), {}
	if friends[1] and friends[1].value >= blockcolor_city.best_friend_value then
		details[#details + 1] = S("Best friend: @1", rich(friends[1].contact.name))
		table.remove(friends, 1)
	end
	for index = 1, math.min(4, #friends) do
		names[index] = rich(friends[index].contact.name)
	end
	if #names > 0 then
		details[#details + 1] = S("Village friends: @1", table.concat(names, ", "))
	end
	for index, other in ipairs(list) do
		if other.id == contact.id then
			details[#details + 1] = "<i>" .. rich(mood(contact, index, list)) .. "</i>"
		end
	end
	local friend = friends_of(player)[contact.id]
	local width = (area.width - 0.15) / 2
	local y = area.y + area.height - 0.85
	-- The photo is above the details, or on their left in landscape.
	local photo = wide and {x = area.x, y = area.y + 0.5, size = 3}
		or {x = area.x + (area.width - 1.2) / 2, y = area.y, size = 1.2}
	local words = wide
		and {x = area.x + 3.2, y = area.y + 0.15, width = area.width - 3.35,
			height = area.height - 1.3}
		or {x = area.x + 0.05, y = area.y + 1.2, width = area.width - 0.1,
			height = area.height - 2.22}
	return ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
			area.x, area.y, area.width, area.height - 1)
		.. face(contact, "social_profile", photo.x, photo.y, photo.size)
		.. ui.text(words, "web_profile", table.concat(details, "\n"), player, 13)
		.. ui.card(area.x, y, width, 0.85, "web_friend",
			friend and S("Remove friend") or S("Add friend"), friend and "#6D4C41" or "#2E7D32")
		.. ui.card(area.x + width + 0.15, y, width, 0.85, "web_site_social",
			S("News feed"), "#1565C0")
end

function social.draw(player, state, area, wide)
	state.liked = state.liked or {}
	for _, contact in ipairs(state.profile and members() or {}) do
		if contact.id == state.profile then
			return draw_profile(player, state, area, wide, contact)
		end
	end
	state.profile = nil
	return draw_feed(player, state, area, wide)
end

-- Returns true when the page must be redrawn.
function social.handle(player, state, fields)
	if fields.web_publish or fields.key_enter_field == "web_post" then
		local raw = (fields.web_post or ""):gsub("%c", " "):match("^%s*(.-)%s*$")
		-- One line, so the post and its comment fit on the card.
		local message = raw:sub(1, 45)
		-- Never cut an accented letter in half.
		if #raw > 45 then message = message:gsub("[\192-\255][\128-\191]*$", "") end
		if message == "" then return false end
		local mine = lines(player, POSTS)
		mine[#mine + 1] = message
		while #mine > 5 do table.remove(mine, 1) end
		player:get_meta():set_string(POSTS, table.concat(mine, "\n"))
		state.social_page = 1
		return true
	end
	if fields.web_social_previous or fields.web_social_next then
		state.social_page = state.social_page + (fields.web_social_next and 1 or -1)
		return true
	end
	if fields.web_friend and state.profile then
		toggle_friend(player, state.profile)
		return true
	end
	for index, post in pairs(state.posts or {}) do
		if fields["web_like_" .. index] then
			state.liked[post.key] = not state.liked[post.key]
			return true
		end
		if fields["web_profile_" .. index] and post.contact then
			state.profile = post.contact.id
			return true
		end
	end
	return false
end

return social
