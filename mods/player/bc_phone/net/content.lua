-- Blogs, statuses, likes and comments of Blockcolor Social.
-- A blog post also has an entry in the common feed. Its likes and comments are
-- those of the post, so they are the same from the blog and from the feed.
local store, bbcode = ...

local content = {}

local LIMITS = {title = 60, about = 200, post = 4000, status = 160, comment = 200,
	posts = 50, feed = 200, comments = 100}
content.limits = LIMITS

-- The palette of the blog themes.
content.themes = {"blue", "green", "orange", "red", "pink", "yellow", "white", "black"}

local function clean(text, limit, multiline)
	text = tostring(text or ""):gsub("\r", "")
	if not multiline then text = text:gsub("%c", " ") end
	text = text:gsub("[%z\1-\8\11\12\14-\31]", ""):match("^%s*(.-)%s*$")
	if #text > limit then
		text = text:sub(1, limit):gsub("[\192-\255][\128-\191]*$", "")
	end
	return text
end
content.clean = clean

local function now()
	return os.time()
end

function content.blog(handle)
	return store.db().blogs[handle]
end

function content.valid_theme(theme)
	for _, name in ipairs(content.themes) do
		if name == theme then return true end
	end
	return false
end

-- Creates or updates the blog of a player. `owner` is the game name of the player.
function content.save_blog(owner, handle, title, theme, about)
	title = clean(title, LIMITS.title)
	if title == "" then return nil, "title" end
	local blogs = store.db().blogs
	local blog = blogs[handle]
	if blog and blog.owner ~= owner then return nil, "taken" end
	if not blog then
		blog = {owner = owner, created = now(), posts = {}}
		blogs[handle] = blog
	end
	blog.title = title
	blog.theme = content.valid_theme(theme) and theme or blog.theme or "blue"
	blog.about = clean(about or blog.about, LIMITS.about)
	store.touch(handle)
	return blog
end

function content.find_post(handle, id)
	local blog = content.blog(handle)
	for index, post in ipairs(blog and blog.posts or {}) do
		if post.id == id then return post, index, blog end
	end
end

-- Adds the post and shares it on the feed.
function content.publish(handle, title, body)
	local blog = content.blog(handle)
	if not blog then return nil, "blog" end
	title, body = clean(title, LIMITS.title), clean(body, LIMITS.post, true)
	if title == "" or body == "" then return nil, "empty" end
	local id = store.next_id()
	local post = {id = id, title = title, body = body, time = now(),
		comments_open = true, comments = {}, likes = {}}
	table.insert(blog.posts, 1, post)
	while #blog.posts > LIMITS.posts do content.remove_post(handle, blog.posts[#blog.posts].id) end
	local feed = store.db().feed
	table.insert(feed, 1, {id = id, kind = "post", author = handle, time = post.time})
	while #feed > LIMITS.feed do table.remove(feed) end
	store.touch(handle)
	return post
end

function content.remove_post(handle, id)
	local post, index, blog = content.find_post(handle, id)
	if not post then return false end
	table.remove(blog.posts, index)
	local feed = store.db().feed
	for position, item in ipairs(feed) do
		if item.id == id then
			table.remove(feed, position)
			break
		end
	end
	store.touch(handle)
	return true
end

function content.set_comments_open(handle, id, open)
	local post = content.find_post(handle, id)
	if not post then return false end
	post.comments_open = open and true or false
	store.touch(handle)
	return true
end

-- A short status, shared on the feed.
function content.status(handle, body)
	body = clean(body, LIMITS.status)
	if body == "" then return nil, "empty" end
	local item = {id = store.next_id(), kind = "status", author = handle, body = body,
		time = now(), likes = {}, comments = {}}
	local feed = store.db().feed
	table.insert(feed, 1, item)
	while #feed > LIMITS.feed do table.remove(feed) end
	store.touch()
	return item
end

-- The object that holds the likes and the comments of a feed item, and the
-- blog of the author when it is a post.
local function target(item)
	if item.kind == "status" then return item end
	return content.find_post(item.author, item.id)
end

function content.find_item(id)
	for _, item in ipairs(store.db().feed) do
		if item.id == id then return item, target(item) end
	end
end

-- Feed entries, the newest first, with what the screens show.
function content.feed()
	local list = {}
	for _, item in ipairs(store.db().feed) do
		local held = target(item)
		if held then
			local likes = 0
			for _ in pairs(held.likes) do likes = likes + 1 end
			list[#list + 1] = {
				id = item.id, kind = item.kind, author = item.author, time = item.time,
				title = held.title, body = item.kind == "post" and held.title or held.body,
				likes = likes, comments = held.comments, comments_open = held.comments_open,
			}
		end
	end
	return list
end

function content.toggle_like(handle, id)
	local item, held = content.find_item(id)
	if not held then return false end
	held.likes[handle] = not held.likes[handle] or nil
	store.touch(item.kind == "post" and item.author or nil)
	return true
end

function content.liked(handle, id)
	local _, held = content.find_item(id)
	return held ~= nil and held.likes[handle] == true
end

-- A comment on a feed item or on a blog post (the same object).
function content.comment(handle, id, body)
	local item, held = content.find_item(id)
	if not held then return nil, "missing" end
	if item.kind == "post" and not held.comments_open then return nil, "closed" end
	body = clean(body, LIMITS.comment)
	if body == "" then return nil, "empty" end
	if #held.comments >= LIMITS.comments then return nil, "full" end
	held.comments[#held.comments + 1] = {author = handle, body = body, time = now()}
	store.touch(item.kind == "post" and item.author or nil)
	return true
end

-- The author of the comment and the owner of the page can remove it.
function content.remove_comment(handle, id, index)
	local item, held = content.find_item(id)
	local comment = held and held.comments[index]
	if not comment then return false end
	if comment.author ~= handle and item.author ~= handle then return false end
	table.remove(held.comments, index)
	store.touch(item.kind == "post" and item.author or nil)
	return true
end

-- Removes a status of the author.
function content.remove_status(handle, id)
	local feed = store.db().feed
	for position, item in ipairs(feed) do
		if item.id == id and item.kind == "status" and item.author == handle then
			table.remove(feed, position)
			store.touch()
			return true
		end
	end
	return false
end

function content.blog_list()
	local list = {}
	for handle, blog in pairs(store.db().blogs) do
		list[#list + 1] = {handle = handle, blog = blog}
	end
	table.sort(list, function(a, b) return a.handle:lower() < b.handle:lower() end)
	return list
end

function content.preview(text, limit)
	local plain = bbcode.plain(text):gsub("%s+", " ")
	if #plain > limit then
		plain = plain:sub(1, limit - 1):gsub("[\192-\255][\128-\191]*$", "") .. "…"
	end
	return plain
end

return content
