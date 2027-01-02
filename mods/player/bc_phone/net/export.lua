-- Static HTML export of Blockcolor Social, in the "bc_web" folder of the world:
-- index.html (feed, blogs and public services) and blog_<pseudo>.html.
-- Pages need no server and no script; they can simply be opened in a browser.
local store, bbcode, content = ...

local export = {}

local esc = bbcode.html_escape
local dirty, all_dirty, scheduled = {}, false, false
local services_source = function() return {} end

local STYLE = [[
:root{--accent:#1565C0;--bg:#1B2838;--card:#26364C;--line:#31455F;--text:#F5F7FA;--gold:#FFD54F}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font-family:system-ui,sans-serif;line-height:1.5}
header.os{background:#0F1822;border-bottom:3px solid var(--accent);padding:.6rem 1rem;display:flex;gap:1rem;align-items:center;flex-wrap:wrap}
header.os a{color:var(--text);text-decoration:none}
.logo{font-weight:800;font-size:1.4rem}.logo b:nth-child(4n+1){color:#42A5F5}.logo b:nth-child(4n+2){color:#EF5350}.logo b:nth-child(4n+3){color:#FFCA28}.logo b:nth-child(4n){color:#66BB6A}
main{max-width:860px;margin:0 auto;padding:1rem}
h1,h2{color:var(--gold);margin:.4rem 0}
.card{background:var(--card);border-left:6px solid var(--accent);border-radius:10px;padding:.8rem 1rem;margin:.8rem 0}
.meta{color:#B0BEC5;font-size:.85rem}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:.6rem}
a{color:#81D4FA}.pos{background:#0F1822;border-radius:6px;padding:0 .4rem}
.comments{border-top:1px solid var(--line);margin-top:.6rem;padding-top:.4rem;font-size:.92rem}
]]

local function stamp(time)
	return esc(os.date("!%Y-%m-%d %H:%M", time or 0))
end

local function blog_file(handle)
	return "blog_" .. handle .. ".html"
end

local function page(title, accent, body)
	return table.concat({
		"<!DOCTYPE html>\n<html lang=\"en\"><head><meta charset=\"utf-8\">",
		"<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">",
		"<meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; ",
		"style-src 'self' 'unsafe-inline'\">",
		"<title>", esc(title), "</title><link rel=\"stylesheet\" href=\"style.css\">",
		"<style>:root{--accent:", accent, "}</style></head><body>",
		'<header class="os"><a class="logo" href="index.html">',
		("BlockWeb"):gsub(".", "<b>%0</b>"), "</a>",
		'<a href="index.html">Blockcolor Social</a></header><main>',
		body, "</main></body></html>\n"})
end

local function comments_html(list)
	if #list == 0 then return "" end
	local out = {'<div class="comments">'}
	for _, comment in ipairs(list) do
		out[#out + 1] = ('<div><a href="%s">@%s</a> %s <span class="meta">%s</span></div>'):format(
			blog_file(comment.author), esc(comment.author), esc(comment.body), stamp(comment.time))
	end
	out[#out + 1] = "</div>"
	return table.concat(out)
end

local function count(set)
	local total = 0
	for _ in pairs(set or {}) do total = total + 1 end
	return total
end

function export.blog_html(handle)
	local blog = content.blog(handle)
	if not blog then return nil end
	local accent = bbcode.color(blog.theme) or "#1565C0"
	local out = {"<h1>", esc(blog.title), "</h1>",
		'<p class="meta">@', esc(handle), " &middot; ", esc(blog.about or ""), "</p>"}
	for _, post in ipairs(blog.posts) do
		out[#out + 1] = ('<article class="card" id="post-%d"><h2>%s</h2>'):format(
			post.id, esc(post.title))
		out[#out + 1] = "<div>" .. bbcode.to_html(post.body) .. "</div>"
		out[#out + 1] = ('<p class="meta">%s &middot; %d like(s)%s</p>'):format(
			stamp(post.time), count(post.likes),
			post.comments_open and "" or " &middot; comments closed")
		out[#out + 1] = comments_html(post.comments) .. "</article>"
	end
	if #blog.posts == 0 then out[#out + 1] = '<p class="meta">No post yet.</p>' end
	return page(blog.title, accent, table.concat(out))
end

function export.index_html()
	local out = {"<h1>Blockcolor Social</h1><h2>Feed</h2>"}
	local shown = 0
	for _, item in ipairs(content.feed()) do
		shown = shown + 1
		if shown > 50 then break end
		local link = ('<a href="%s">@%s</a>'):format(blog_file(item.author), esc(item.author))
		local head = item.kind == "post"
			and ('%s published <a href="%s#post-%d">%s</a>'):format(link,
				blog_file(item.author), item.id, esc(item.title))
			or link .. " " .. bbcode.to_html(item.body)
		out[#out + 1] = ('<div class="card">%s<p class="meta">%s &middot; %d like(s)</p>%s</div>')
			:format(head, stamp(item.time), item.likes, comments_html(item.comments))
	end
	if shown == 0 then out[#out + 1] = '<p class="meta">Nothing yet.</p>' end
	out[#out + 1] = "<h2>Blogs</h2><div class=\"grid\">"
	for _, entry in ipairs(content.blog_list()) do
		out[#out + 1] = ('<a class="card" href="%s">%s<br><span class="meta">@%s</span></a>'):format(
			blog_file(entry.handle), esc(entry.blog.title), esc(entry.handle))
	end
	out[#out + 1] = "</div><h2>Public services</h2><div class=\"grid\">"
	for _, service in ipairs(services_source()) do
		out[#out + 1] = ('<div class="card"><b>%s</b><br><span class="meta">%s</span></div>'):format(
			esc(service[2]), esc(service[3]))
	end
	out[#out + 1] = "</div>"
	return page("Blockcolor Social", "#1565C0", table.concat(out))
end

local function directory()
	return minetest.get_worldpath() .. "/bc_web"
end

local function write(name, data)
	if not data or not minetest.safe_file_write then return end
	-- Names are built from validated pseudos; this keeps it true.
	if not name:match("^[%w_%-%.]+$") then return end
	minetest.safe_file_write(directory() .. "/" .. name, data)
end

function export.write_all()
	if not minetest.get_worldpath then return end
	minetest.mkdir(directory())
	write("style.css", STYLE)
	write("index.html", export.index_html())
	for _, entry in ipairs(content.blog_list()) do
		write(blog_file(entry.handle), export.blog_html(entry.handle))
	end
	dirty, all_dirty = {}, false
end

local function flush()
	scheduled = false
	if not minetest.get_worldpath then return end
	if all_dirty then return export.write_all() end
	minetest.mkdir(directory())
	write("index.html", export.index_html())
	for handle in pairs(dirty) do write(blog_file(handle), export.blog_html(handle)) end
	dirty = {}
end

-- `list` gives {key, name, description} for each public service.
function export.setup(list)
	services_source = list or services_source
	store.subscribe(function(handle)
		if handle then dirty[handle] = true end
		if not scheduled and minetest.after then
			scheduled = true
			minetest.after(5, flush)
		end
	end)
	-- The first time, the whole site is written.
	all_dirty = true
	if minetest.after then minetest.after(1, function()
		scheduled = true
		flush()
	end) end
end

if minetest.register_on_shutdown then
	minetest.register_on_shutdown(function()
		if next(dirty) or scheduled then flush() end
	end)
end

return export
