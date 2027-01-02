-- Blockcolor Social in the browser: sign-in, feed, blogs and BBCode pages.
-- The same screens serve the phone and the computers (`wide` = landscape).
local ui, net = ...
local S = minetest.get_translator("bc_phone")

local app = {}
local auth, content, bbcode = net.auth, net.content, net.bbcode

local TELEPORT_DELAY = 5
local last_teleport = {}

local messages = {
	pseudo = S("Pseudo: 3 to 20 letters, digits, - or _."),
	taken = S("This pseudo is already used."),
	secret = S("Use a PIN of 4 to 8 digits, or a password of 6 characters or more."),
	mismatch = S("The two codes are different."),
	locked = S("Too many attempts. Wait a minute."),
	wrong = S("Wrong password or PIN."),
	title = S("A title is needed."),
	empty = S("Write something first."),
	closed = S("Comments are closed."),
	full = S("There are too many comments."),
	saved = S("Saved."),
	published = S("Published and shared on the feed."),
	exported = S("HTML pages written in the bc_web folder of the world."),
	nopriv = S("You need the teleport privilege to use this link."),
	wait = S("Wait a few seconds before the next teleport."),
	sure = S("Press again to confirm."),
}

local function say(state, key)
	state.msg = key and messages[key] or nil
end

local function rich(text)
	return (tostring(text):gsub("[\\<]", "\\%0"))
end

local function solo()
	return minetest.is_singleplayer and minetest.is_singleplayer() or false
end

local function get(state)
	state.net = state.net or {view = "feed", page = 1}
	return state.net
end

local function htext(area, name, markup, player, size)
	local scaled = math.floor((size or 13) * bc_core.text_scale(player))
	return ("hypertext[%.2f,%.2f;%.2f,%.2f;%s;%s]"):format(area.x, area.y, area.width,
		area.height, name, minetest.formspec_escape(
			("<global color=#F5F7FA size=%d>"):format(scaled) .. markup))
end

local function box(x, y, width, height, color)
	return ("box[%.2f,%.2f;%.2f,%.2f;%s]"):format(x, y, width, height, color or "#26364C")
end

local function field(x, y, width, height, name, default)
	return ("field_close_on_enter[%s;false]field[%.2f,%.2f;%.2f,%.2f;%s;;%s]"):format(
		name, x, y, width, height, name, minetest.formspec_escape(default or ""))
end

local function secret(x, y, width, height, name)
	return ("field_close_on_enter[%s;false]pwdfield[%.2f,%.2f;%.2f,%.2f;%s;]"):format(
		name, x, y, width, height, name)
end

local function day(time)
	return os.date("%Y-%m-%d", time or 0)
end

local function theme_labels()
	return {blue = S("Blue"), green = S("Green"), orange = S("Orange"), red = S("Red"),
		pink = S("Pink"), yellow = S("Yellow"), white = S("White"), black = S("Black")}
end

local function dropdown(x, y, width, height, name, selected)
	local labels, items, index = theme_labels(), {}, 1
	for position, theme in ipairs(content.themes) do
		items[position] = minetest.formspec_escape(labels[theme])
		if theme == selected then index = position end
	end
	return ("dropdown[%.2f,%.2f;%.2f,%.2f;%s;%s;%d]"):format(
		x, y, width, height, name, table.concat(items, ","), index)
end

local function theme_from(label)
	for theme, text in pairs(theme_labels()) do
		if text == label then return theme end
	end
end

-- Sign-in ----------------------------------------------------------------

local function draw_gate(player, state, area)
	local name = player:get_player_name()
	local mode = auth.mode(name)
	local profile = auth.has_profile(name)
	local x, width = area.x + 0.2, area.width - 0.4
	local form = box(area.x, area.y, area.width, area.height - 1)
	local intro
	if mode == "native" then
		intro = S("Sign in to Blockcolor Social with the password of your game account.")
	elseif profile then
		intro = S("Welcome back, @1! Enter your password or PIN.", auth.handle(name))
	elseif solo() then
		intro = S("Single player has no password. Create your Blockcolor OS profile:"
			.. " a pseudo and a password or a PIN.")
	else
		intro = S("Your account has no password. Create your Blockcolor OS profile:"
			.. " a pseudo and a password or a PIN.")
	end
	local y = area.y + 0.1
	form = form .. htext({x = x, y = y, width = width, height = 1.3}, "net_intro",
		"<b>" .. rich(intro) .. "</b>", player, 13)
	y = y + 1.4
	if mode == "local" and not profile then
		form = form .. field(x, y, width, 0.65, "net_alias", state.alias)
		y = y + 0.8
		form = form .. secret(x, y, width, 0.65, "net_secret")
		y = y + 0.8
		form = form .. secret(x, y, width, 0.65, "net_secret2")
		y = y + 0.8
	else
		form = form .. secret(x, y, width, 0.65, "net_secret")
		y = y + 0.8
	end
	if state.msg then
		form = form .. htext({x = x, y = y, width = width, height = 0.8}, "net_msg",
			"<style color=#FFD54F>" .. rich(state.msg) .. "</style>", player, 12)
	end
	local register = mode == "local" and not profile
	return form .. ui.card(area.x, area.y + area.height - 0.85, area.width, 0.85,
		register and "net_register" or "net_signin",
		register and S("Create my profile") or S("Sign in"), "#2E7D32")
end

-- Layout -----------------------------------------------------------------

-- The tabs, the message line, then the body.
local function frame(player, state, area, me)
	local tabs = {
		{"feed", S("Feed")}, {"blogs", S("Blogs")}, {"mine", S("My blog")}, {"out", S("Exit")},
	}
	local width = (area.width - 0.45) / 4
	local form = ""
	for index, tab in ipairs(tabs) do
		local active = state.view == tab[1] or tab[1] == "blogs" and state.view == "blog"
		form = form .. ui.card(area.x + (index - 1) * (width + 0.15), area.y, width, 0.6,
			"net_tab_" .. tab[1], tab[2], active and "#1565C0" or "#31455F")
	end
	form = form .. htext({x = area.x, y = area.y + 0.62, width = area.width, height = 0.4},
		"net_status", "<style color=#FFD54F>" .. rich(state.msg or ("@" .. me)) .. "</style>",
		player, 11)
	return form, {x = area.x, y = area.y + 1.05, width = area.width, height = area.height - 1.05}
end

local function pager(player, state, body, pages, prev, next_)
	if pages < 2 then return "" end
	local y = body.y + body.height - 0.5
	return ui.card(body.x, y, 1.2, 0.5, prev, "<", "#455A64")
		.. htext({x = body.x + 1.3, y = y + 0.05, width = body.width - 2.6, height = 0.4},
			"net_page", ("%d / %d"):format(state.page, pages), player, 12)
		.. ui.card(body.x + body.width - 1.2, y, 1.2, 0.5, next_, ">", "#455A64")
end

-- Feed -------------------------------------------------------------------

local function headline(item)
	if item.kind == "post" then
		return rich(S("@1 published: @2", item.author, item.title))
	end
	return "<b>" .. rich(item.author) .. "</b> " .. rich(content.preview(item.body, 70))
end

local function draw_feed(player, state, body, me)
	local list = content.feed()
	local form = field(body.x, body.y, body.width - 1.5, 0.65, "net_status_text")
		.. ui.card(body.x + body.width - 1.4, body.y, 1.4, 0.65, "net_status_post",
			S("Post"), "#2E7D32")
	local columns = body.width > 8 and 2 or 1
	local height = 1.25
	local rows = math.max(1, math.floor((body.height - 1.35) / (height + 0.05)))
	local per_page = rows * columns
	local pages = math.max(1, math.ceil(#list / per_page))
	state.page = math.max(1, math.min(pages, state.page))
	state.shown = {}
	local width = (body.width - (columns - 1) * 0.15) / columns
	for index = 1, per_page do
		local item = list[(state.page - 1) * per_page + index]
		if not item then break end
		state.shown[index] = item
		local x = body.x + (index - 1) % columns * (width + 0.15)
		local y = body.y + 0.75 + math.floor((index - 1) / columns) * (height + 0.05)
		local liked = content.liked(me, item.id)
		form = form .. box(x, y, width, height)
			.. htext({x = x + 0.1, y = y + 0.05, width = width - 0.2, height = 0.7},
				"net_item_" .. index, headline(item), player, 12)
			.. ui.card(x + 0.1, y + 0.78, 1.5, 0.4, "net_like_" .. index,
				S("Like") .. " " .. item.likes, liked and "#C62828" or "#31455F")
			.. ui.card(x + 1.7, y + 0.78, width - 1.8, 0.4, "net_open_" .. index,
				S("Open (@1)", #item.comments), "#1565C0")
	end
	if #list == 0 then
		form = form .. htext({x = body.x, y = body.y + 0.9, width = body.width, height = 0.8},
			"net_empty", rich(S("Nothing yet. Post the first status!")), player)
	end
	return form .. pager(player, state, body, pages, "net_prev", "net_next")
end

-- One item: the status or the blog post, with its comments -----------------

local function draw_item(player, state, body, me)
	local item = content.find_item(state.item)
	if not item then
		state.view = "feed"
		return draw_feed(player, state, body, me)
	end
	local _, held = content.find_item(state.item)
	local rows = body.width > 8 and 2 or 3
	local comments_height = rows * 0.45
	local text_height = body.height - comments_height - 1.5
	local markup
	if item.kind == "post" then
		markup = "<big><b>" .. rich(held.title) .. "</b></big>\n"
			.. bbcode.to_hypertext(held.body)
	else
		markup = bbcode.to_hypertext(held.body)
	end
	markup = markup .. "\n\n" .. bbcode.to_hypertext("[blog=" .. item.author .. "]")
		.. rich("  " .. day(item.time))
	local form = box(body.x, body.y, body.width, text_height)
		.. htext({x = body.x + 0.1, y = body.y + 0.05, width = body.width - 0.2,
			height = text_height - 0.1}, "net_text", markup, player, 13)
	local total = #held.comments
	local top = body.y + text_height + 0.05
	state.comment_offset = math.max(0, math.min(state.comment_offset or 0,
		math.max(0, total - rows)))
	state.visible = {}
	for row = 1, rows do
		local index = total - state.comment_offset - row + 1
		local comment = held.comments[index]
		if not comment then break end
		state.visible[row] = index
		local y = top + (row - 1) * 0.45
		form = form .. htext({x = body.x, y = y, width = body.width - 0.6, height = 0.45},
			"net_comment_" .. row, "<b>" .. rich(comment.author) .. "</b> "
				.. rich(comment.body), player, 11)
		if comment.author == me or item.author == me then
			form = form .. ui.card(body.x + body.width - 0.5, y + 0.02, 0.5, 0.4,
				"net_cdel_" .. row, "x", "#6D4C41")
		end
	end
	local y = top + comments_height
	if item.kind == "post" and not held.comments_open then
		form = form .. htext({x = body.x, y = y, width = body.width, height = 0.55},
			"net_closed", rich(messages.closed), player, 12)
	else
		form = form .. field(body.x, y, body.width - 1.5, 0.55, "net_comment_text")
			.. ui.card(body.x + body.width - 1.4, y, 1.4, 0.55, "net_comment_send",
				S("Comment"), "#2E7D32")
	end
	y = y + 0.65
	local width = (body.width - 0.45) / 4
	local likes = 0
	for _ in pairs(held.likes) do likes = likes + 1 end
	return form
		.. ui.card(body.x, y, width, 0.6, "net_item_like",
			S("Like") .. " " .. likes, held.likes[me] and "#C62828" or "#31455F")
		.. ui.card(body.x + width + 0.15, y, width, 0.6, "net_cnext", "<", "#455A64")
		.. ui.card(body.x + 2 * (width + 0.15), y, width, 0.6, "net_cprev", ">", "#455A64")
		.. ui.card(body.x + 3 * (width + 0.15), y, width, 0.6, "net_back", S("Back"), "#1565C0")
end

-- The list of blogs and one blog -------------------------------------------

local function draw_blogs(player, state, body)
	local list = content.blog_list()
	if #list == 0 then
		return htext(body, "net_empty", rich(S("No blog yet. Create yours in My blog!")), player)
	end
	local height = 0.85
	local per_page = math.max(1, math.floor((body.height - 0.6) / (height + 0.1)))
	local pages = math.ceil(#list / per_page)
	state.page = math.max(1, math.min(pages, state.page))
	state.shown = {}
	local form = ""
	for index = 1, per_page do
		local entry = list[(state.page - 1) * per_page + index]
		if not entry then break end
		state.shown[index] = entry.handle
		form = form .. ui.card(body.x, body.y + (index - 1) * (height + 0.1), body.width,
			height, "net_blogopen_" .. index,
			entry.blog.title .. " (@" .. entry.handle .. ")",
			"#31455F")
	end
	return form .. pager(player, state, body, pages, "net_prev", "net_next")
end

local function draw_blog(player, state, body)
	local blog = content.blog(state.handle)
	if not blog then
		state.view = "blogs"
		return draw_blogs(player, state, body)
	end
	local accent = bbcode.color(blog.theme) or "#1565C0"
	local form = box(body.x, body.y, body.width, 1, "#26364C")
		.. box(body.x, body.y, 0.12, 1, accent)
		.. htext({x = body.x + 0.25, y = body.y + 0.02, width = body.width - 0.3, height = 0.96},
			"net_blog_head", "<b>" .. rich(blog.title) .. "</b>\n" .. rich(blog.about or ""),
			player, 13)
	local per_page = math.max(1, math.floor((body.height - 2.2) / 0.6))
	local pages = math.max(1, math.ceil(#blog.posts / per_page))
	state.page = math.max(1, math.min(pages, state.page))
	state.shown = {}
	for index = 1, per_page do
		local post = blog.posts[(state.page - 1) * per_page + index]
		if not post then break end
		state.shown[index] = post.id
		form = form .. ui.card(body.x, body.y + 1.1 + (index - 1) * 0.6, body.width, 0.5,
			"net_postopen_" .. index, post.title .. " (" .. day(post.time) .. ")", "#31455F")
	end
	if #blog.posts == 0 then
		form = form .. htext({x = body.x, y = body.y + 1.2, width = body.width, height = 0.6},
			"net_empty", rich(S("No post yet.")), player)
	end
	return form .. pager(player, state, body, pages, "net_prev", "net_next")
end

-- My blog ----------------------------------------------------------------

local function draw_mine(player, state, body, me)
	local blog = content.blog(me)
	local wide = body.width > 8
	local left = wide and (body.width - 0.2) / 2 or body.width
	local form = field(body.x, body.y, left - 2.4, 0.6, "net_title", blog and blog.title)
		.. dropdown(body.x + left - 2.3, body.y, 1.3, 0.6, "net_theme", blog and blog.theme)
		.. ui.card(body.x + left - 0.95, body.y, 0.95, 0.6, "net_save_blog",
			blog and S("Save") or S("Create"), "#2E7D32")
	if not blog then
		return form .. htext({x = body.x, y = body.y + 0.8, width = body.width, height = 1.6},
			"net_hint", rich(S("Choose a title and a colour theme to create your blog."
				.. " Your posts are written in BBCode: [b] [i] [color=red] [pos=1,2,3] [blog=name].")),
			player, 12)
	end
	form = form .. field(body.x, body.y + 0.7, left, 0.6, "net_post_title")
		.. ("textarea[%.2f,%.2f;%.2f,%.2f;net_post_body;;]"):format(
			body.x, body.y + 1.4, left - 1.5, wide and body.height - 1.5 or 1.2)
		.. ui.card(body.x + left - 1.4, body.y + 1.4, 1.4, 0.7, "net_newpost",
			S("Publish"), "#2E7D32")
	-- The posts of the author: comments, delete.
	local rx, ry, rw = body.x, body.y + 2.7, body.width
	if wide then rx, ry, rw = body.x + left + 0.2, body.y, left end
	local rows = math.max(1, math.floor((body.height - (ry - body.y) - 0.7) / 0.55))
	local pages = math.max(1, math.ceil(#blog.posts / rows))
	state.page = math.max(1, math.min(pages, state.page))
	state.shown = {}
	for index = 1, rows do
		local post = blog.posts[(state.page - 1) * rows + index]
		if not post then break end
		state.shown[index] = post.id
		local y = ry + (index - 1) * 0.55
		form = form .. ui.card(rx, y, rw - 3.2, 0.5, "net_mineopen_" .. index, post.title, "#31455F")
			.. ui.card(rx + rw - 3.1, y, 1.5, 0.5, "net_toggle_" .. index,
				post.comments_open and S("Comments on") or S("Comments off"),
				post.comments_open and "#2E7D32" or "#6D4C41")
			.. ui.card(rx + rw - 1.5, y, 1.5, 0.5, "net_delete_" .. index,
				state.confirm == post.id and S("Sure?") or S("Delete"), "#B71C1C")
	end
	local y = body.y + body.height - 0.55
	form = form .. ui.card(body.x + (wide and left + 0.2 or 0), y,
		wide and left - 1.3 or body.width - 1.3, 0.5, "net_export", S("Write HTML pages"), "#00695C")
	if pages > 1 then
		form = form .. ui.card(body.x + body.width - 1.2, y, 0.55, 0.5, "net_prev", "<", "#455A64")
			.. ui.card(body.x + body.width - 0.6, y, 0.55, 0.5, "net_next", ">", "#455A64")
	end
	return form
end

function app.draw(player, state, area, wide)
	local s = get(state)
	local me = auth.session(player:get_player_name())
	if not me then return draw_gate(player, s, area) end
	local form, body = frame(player, s, area, me)
	if s.view == "item" then
		return form .. draw_item(player, s, body, me)
	elseif s.view == "blogs" then
		return form .. draw_blogs(player, s, body)
	elseif s.view == "blog" then
		return form .. draw_blog(player, s, body)
	elseif s.view == "mine" then
		return form .. draw_mine(player, s, body, me)
	end
	return form .. draw_feed(player, s, body, me)
end

-- Actions ------------------------------------------------------------------

local function teleport(player, state, x, y, z)
	local name = player:get_player_name()
	if not solo() and not (minetest.check_player_privs
			and minetest.check_player_privs(name, {teleport = true})) then
		return say(state, "nopriv")
	end
	local clock = os.time()
	if last_teleport[name] and clock - last_teleport[name] < TELEPORT_DELAY then
		return say(state, "wait")
	end
	last_teleport[name] = clock
	player:set_pos({x = x, y = y, z = z})
	state.msg = S("Teleported to @1, @2, @3.", x, y, z)
end

-- Link of a text: "tp_x_y_z" or "blog_name".
local function follow(player, state, action)
	local x, y, z = action:match("^tp_(%-?%d+)_(%-?%d+)_(%-?%d+)$")
	if x then
		local pos = bbcode.parse_pos(x .. "," .. y .. "," .. z)
		if pos then teleport(player, state, pos.x, pos.y, pos.z) end
		return true
	end
	local handle = action:match("^blog_([%w_%-]+)$")
	if handle and content.blog(handle) then
		state.view, state.handle, state.page = "blog", handle, 1
		return true
	end
	return false
end

local function handle_gate(player, state, fields)
	local name = player:get_player_name()
	local ok, why
	if fields.net_register then
		if (fields.net_secret or "") ~= (fields.net_secret2 or "") then
			say(state, "mismatch")
			return true
		end
		state.alias = (fields.net_alias or ""):sub(1, 20)
		ok, why = auth.register(name, state.alias, fields.net_secret)
	elseif fields.net_signin or fields.key_enter_field == "net_secret" then
		ok, why = auth.login(name, fields.net_secret)
	else
		return false
	end
	if ok then
		state.view, state.page, state.alias = "feed", 1, nil
		say(state)
	else
		say(state, why)
	end
	return true
end

local function handle_feed(player, state, fields, me)
	if fields.net_status_post or fields.key_enter_field == "net_status_text" then
		local item, why = content.status(me, fields.net_status_text)
		if item then state.page = 1 end
		say(state, not item and why or nil)
		return true
	end
	for index, item in pairs(state.shown or {}) do
		if fields["net_like_" .. index] then
			content.toggle_like(me, item.id)
			return true
		elseif fields["net_open_" .. index] then
			state.view, state.item, state.comment_offset, state.from = "item", item.id, 0, nil
			say(state)
			return true
		end
	end
	return false
end

local function handle_item(player, state, fields, me)
	local item = content.find_item(state.item)
	if not item then return false end
	if fields.net_text and fields.net_text:sub(1, 7) == "action:" then
		return follow(player, state, fields.net_text:sub(8))
	end
	if fields.net_comment_send or fields.key_enter_field == "net_comment_text" then
		local ok, why = content.comment(me, item.id, fields.net_comment_text)
		if ok then state.comment_offset = 0 end
		say(state, not ok and why or nil)
		return true
	end
	if fields.net_item_like then
		content.toggle_like(me, item.id)
	elseif fields.net_cnext then
		state.comment_offset = (state.comment_offset or 0) + 1
	elseif fields.net_cprev then
		state.comment_offset = math.max(0, (state.comment_offset or 0) - 1)
	elseif fields.net_back then
		state.view, state.from = state.from or "feed", nil
	else
		for row, index in pairs(state.visible or {}) do
			if fields["net_cdel_" .. row] then
				content.remove_comment(me, item.id, index)
				return true
			end
		end
		return false
	end
	return true
end

local function handle_blogs(state, fields)
	for index, handle in pairs(state.shown or {}) do
		if fields["net_blogopen_" .. index] then
			state.view, state.handle, state.page = "blog", handle, 1
			return true
		end
	end
	return false
end

local function handle_blog(state, fields)
	for index, id in pairs(state.shown or {}) do
		if fields["net_postopen_" .. index] then
			state.view, state.item, state.comment_offset, state.from = "item", id, 0, "blog"
			return true
		end
	end
	return false
end

local function handle_mine(player, state, fields, me)
	local name = player:get_player_name()
	if fields.net_save_blog or fields.key_enter_field == "net_title" then
		local blog, why = content.save_blog(name, me, fields.net_title,
			theme_from(fields.net_theme))
		say(state, blog and "saved" or why)
		return true
	end
	if fields.net_newpost then
		local post, why = content.publish(me, fields.net_post_title, fields.net_post_body)
		say(state, post and "published" or why)
		return true
	end
	if fields.net_export then
		net.export.write_all()
		say(state, "exported")
		return true
	end
	for index, id in pairs(state.shown or {}) do
		if fields["net_mineopen_" .. index] then
			state.view, state.item, state.comment_offset, state.from = "item", id, 0, "mine"
			return true
		elseif fields["net_toggle_" .. index] then
			local post = content.find_post(me, id)
			if post then content.set_comments_open(me, id, not post.comments_open) end
			return true
		elseif fields["net_delete_" .. index] then
			if state.confirm == id then
				content.remove_post(me, id)
				state.confirm = nil
			else
				state.confirm = id
				say(state, "sure")
				return true
			end
			say(state)
			return true
		end
	end
	return false
end

-- Returns true when the page must be redrawn.
function app.handle(player, state, fields)
	local s = get(state)
	local name = player:get_player_name()
	local me = auth.session(name)
	if not me then return handle_gate(player, s, fields) end
	for _, tab in ipairs({"feed", "blogs", "mine"}) do
		if fields["net_tab_" .. tab] then
			s.view, s.page, s.confirm, s.from = tab, 1, nil, nil
			say(s)
			return true
		end
	end
	if fields.net_tab_out then
		auth.logout(name)
		s.view = "feed"
		say(s)
		return true
	end
	if fields.net_prev or fields.net_next then
		s.page = math.max(1, s.page + (fields.net_next and 1 or -1))
		return true
	end
	local deleting = false
	for key in pairs(fields) do
		if key:find("^net_delete_") then deleting = true end
	end
	if not deleting then s.confirm = nil end
	if s.view == "item" then return handle_item(player, s, fields, me) end
	if s.view == "blogs" then return handle_blogs(s, fields) end
	if s.view == "blog" then return handle_blog(s, fields) end
	if s.view == "mine" then return handle_mine(player, s, fields, me) end
	return handle_feed(player, s, fields, me)
end

return app
