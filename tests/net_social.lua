-- Run from the repository root with: lua tests/net_social.lua
local written, storage_data = {}, {}
local solo_mode = true
local native = {}
local function ignore() end

minetest = {
	get_modpath = function() return "mods/player/bc_phone" end,
	get_translator = function()
		return function(message, ...)
			local arguments = {...}
			return (message:gsub("@(%d)", function(n) return tostring(arguments[tonumber(n)]) end))
		end
	end,
	get_mod_storage = function()
		return {get_string = function(_, key) return storage_data[key] or "" end,
			set_string = function(_, key, value) storage_data[key] = value end}
	end,
	serialize = function(value)
		local function dump(item)
			if type(item) == "table" then
				local parts = {}
				for key, inner in pairs(item) do
					parts[#parts + 1] = "[" .. dump(key) .. "]=" .. dump(inner)
				end
				return "{" .. table.concat(parts, ",") .. "}"
			end
			return type(item) == "string" and ("%q"):format(item) or tostring(item)
		end
		return "return " .. dump(value)
	end,
	deserialize = function(text) return loadstring(text)() end,
	is_singleplayer = function() return solo_mode end,
	get_auth_handler = function()
		return {get_auth = function(name) return native[name] end}
	end,
	get_password_hash = function(name, secret) return "hash:" .. name .. ":" .. secret end,
	check_password_entry = function(name, entry, secret)
		return entry == "hash:" .. name .. ":" .. secret
	end,
	get_worldpath = function() return "world" end,
	mkdir = ignore,
	safe_file_write = function(path, data) written[path] = data end,
	formspec_escape = function(text) return (tostring(text):gsub("([%[%];,\\])", "\\%1")) end,
	register_on_leaveplayer = ignore,
	check_player_privs = function() return false end,
}
core = minetest
bc_core = {text_scale = function() return 1 end}

local clock = 1000
rawset(os, "time", function() return clock end)

local services = {{"post", "Post office", "Letters <b>."}}
local net = assert(loadfile("mods/player/bc_phone/net/init.lua"))(function() return services end)
local bbcode, auth, content, store = net.bbcode, net.auth, net.content, net.store

-- BBCode
local html = bbcode.to_html("[b]hi[/b] [color=red]r[/color] [color=javascript:x]bad[/color]"
	.. " [pos=1,-2,3] [blog=bob] <script>[i]open")
assert(html:find("<strong>hi</strong>", 1, true))
assert(html:find('<span style="color:#FF0000">r</span>', 1, true))
assert(html:find("[color=javascript:x]", 1, true), "unknown colours stay as written")
assert(html:find('class="pos">&#128205; 1, -2, 3', 1, true))
assert(html:find('href="blog_bob.html"', 1, true))
assert(html:find("&lt;script&gt;", 1, true) and not html:find("<script>", 1, true))
assert(html:find("<em>open</em>", 1, true), "open tags are closed")
assert(not bbcode.to_html("[blog=../x]"):find("<a", 1, true), "bad pseudos are no link")
assert(not bbcode.to_html("[pos=99999999,0,0]"):find("class", 1, true), "far coordinates are refused")
local hyper = bbcode.to_hypertext("a<b [pos=1,2,3][blog=eve]")
assert(hyper:find("a\\<b", 1, true) and hyper:find("<action name=tp_1_2_3>", 1, true)
	and hyper:find("<action name=blog_eve>", 1, true))
assert(bbcode.plain("[b]x[/b] [blog=eve]") == "x @eve")

-- Solo mode: a local profile, then sign-in
assert(auth.mode("singleplayer") == "local" and not auth.has_profile("singleplayer"))
assert(select(2, auth.register("singleplayer", "a", "1234")) == "pseudo")
assert(select(2, auth.register("singleplayer", "Alice", "12")) == "secret")
assert(auth.register("singleplayer", "Alice", "1234"))
assert(auth.session("singleplayer") == "Alice")
assert(store.db().accounts.singleplayer.entry ~= "1234", "the code is never stored in clear")
auth.logout("singleplayer")
assert(not auth.session("singleplayer"))
for _ = 1, 5 do assert(not auth.login("singleplayer", "0000")) end
assert(select(2, auth.login("singleplayer", "1234")) == "locked", "five mistakes lock")
clock = clock + 61
assert(auth.login("singleplayer", "1234"))
clock = clock + 1801
assert(not auth.session("singleplayer"), "a session ends when idle")
auth.login("singleplayer", "1234")

-- Server: the game password is used
solo_mode = false
native.Bob = {password = "hash:Bob:secret"}
native.Eve = {password = ""}
assert(auth.mode("Bob") == "native" and auth.handle("Bob") == "Bob")
assert(not auth.login("Bob", "wrong") and auth.login("Bob", "secret"))
assert(auth.mode("Eve") == "local", "a passwordless account gets a local profile")
assert(select(2, auth.register("Eve", "alice", "123456")) == "taken", "pseudos are unique")
native.Bobby = {password = "x"}
assert(select(2, auth.register("Eve", "Bobby", "123456")) == "taken")

-- Blogs, feed, likes, comments
assert(content.save_blog("Bob", "Bob", "Bob's blog", "pink", "about"))
assert(select(2, content.save_blog("Eve", "Bob", "Mine", "blue")) == "taken")
local post = assert(content.publish("Bob", "Hello", "[b]World[/b]"))
assert(content.feed()[1].id == post.id and content.feed()[1].kind == "post", "posts reach the feed")
assert(content.status("Alice", "short [i]status[/i]"))
assert(content.toggle_like("Alice", post.id) and content.liked("Alice", post.id))
assert(content.feed()[2].likes == 1)
assert(content.comment("Alice", post.id, "nice"))
assert(#content.find_post("Bob", post.id).comments == 1, "feed comments are the post comments")
content.set_comments_open("Bob", post.id, false)
assert(select(2, content.comment("Alice", post.id, "more")) == "closed")
assert(not content.remove_comment("Eve", post.id, 1), "strangers cannot moderate")
assert(content.remove_comment("Bob", post.id, 1), "the blog owner moderates")
assert(content.remove_post("Bob", post.id) and #content.feed() == 1)

-- Persistence
content.publish("Bob", "Again", "text")
store.flush()
store.reset()
assert(#content.blog("Bob").posts == 1 and auth.has_profile("singleplayer"))

-- Static pages
content.publish("Bob", "<Evil>", "[pos=1,2,3] [color=red]x[/color]")
net.export.write_all()
local index, blog = written["world/bc_web/index.html"], written["world/bc_web/blog_Bob.html"]
assert(index and blog and written["world/bc_web/style.css"])
assert(index:find("Post office", 1, true) and index:find("&lt;b&gt;", 1, true))
assert(blog:find("&lt;Evil&gt;", 1, true) and not blog:find("<Evil>", 1, true))
assert(blog:find("--accent:#FF69B4", 1, true), "the theme colours the page")
assert(blog:find("Content-Security-Policy", 1, true))

-- Screens
local ui = {
	card = function(_, _, _, _, field, label) return "button[" .. field .. ";" .. label .. "]" end,
}
local app = assert(loadfile("mods/player/bc_phone/apps/net.lua"))(ui, net)
local teleported
local player = {get_player_name = function() return "Bob" end,
	set_pos = function(_, pos) teleported = pos end}
auth.logout("Bob")
local state = {}
local area = {x = 0.45, y = 3.4, width = 5.5, height = 6.3}
assert(app.draw(player, state, area, false):find("net_signin", 1, true))
assert(app.handle(player, state, {net_signin = "1", net_secret = "secret"}))
local form = app.draw(player, state, area, false)
assert(form:find("net_tab_mine", 1, true) and form:find("net_like_1", 1, true))
for _, wide in ipairs({false, true}) do
	for _, view in ipairs({"feed", "blogs", "blog", "mine", "item"}) do
		state.net.view, state.net.handle, state.net.item = view, "Bob", content.feed()[1].id
		local screen = wide and {x = 3, y = 2.9, width = 11.6, height = 5.1} or area
		form = app.draw(player, state, screen, wide)
		for x, y, width, height in form:gmatch("%a+%[([%d.]+),([%d.]+);([%d.]+),([%d.]+)") do
			assert(x + width <= screen.x + screen.width + 0.01
				and y + height <= screen.y + screen.height + 0.01, view .. " overflows")
		end
	end
end
state.net.view, state.net.item = "item", content.feed()[1].id
app.handle(player, state, {net_text = "action:tp_1_2_3"})
assert(state.net.msg:find("teleport"), "teleport needs the privilege on a server")
solo_mode = true
clock = clock + 10
assert(app.handle(player, state, {net_text = "action:tp_1_2_3"}))
assert(teleported and teleported.x == 1 and teleported.z == 3)
assert(app.handle(player, state, {net_text = "action:tp_9_9_9"}) and state.net.msg:find("Wait"))
state.net.view = "mine"
assert(app.handle(player, state, {net_newpost = "1", net_post_title = "T", net_post_body = "B"}))
assert(content.blog("Bob").posts[1].title == "T")

print("net social checks passed")
