-- BBCode of Blockcolor Social: [b] [i] [color=...] and the self-closing
-- [pos=x,y,z] (a teleport button in game) and [blog=name] (a link to a blog).
-- Anything else stays as written. The same segments feed the game screens
-- (hypertext) and the static HTML pages.
local bbcode = {}

local MAX_DEPTH = 16
local LIMIT = 30000
local COORD_LIMIT = 30912

-- Names of the palette; the real values come from bc_color when it is loaded.
local named = {
	black = "#292421", blue = "#0000FF", green = "#00FF00", white = "#F5F5F5",
	orange = "#FF6103", red = "#FF0000", yellow = "#FFFF00", pink = "#FF69B4",
	gray = "#9E9E9E",
}

-- A safe "#RRGGBB" for a colour name or a hexadecimal code, or nil.
function bbcode.color(value)
	value = (value or ""):lower():match("^%s*(.-)%s*$")
	if value:match("^#%x%x%x%x%x%x$") then return value:upper() end
	local short = value:match("^#(%x%x%x)$")
	if short then
		return "#" .. short:gsub(".", "%0%0"):upper()
	end
	for _, entry in ipairs(rawget(_G, "source_list") or {}) do
		if entry[1] == value then return "#" .. entry[3]:upper() end
	end
	return named[value]
end

function bbcode.valid_name(name)
	return type(name) == "string" and #name >= 1 and #name <= 32
		and name:match("^[%w_%-]+$") ~= nil
end

-- {x, y, z} from "1,2,3", or nil when they are not whole numbers inside the world.
function bbcode.parse_pos(value)
	local x, y, z = (value or ""):match("^%s*(%-?%d+)%s*,%s*(%-?%d+)%s*,%s*(%-?%d+)%s*$")
	if not x then return nil end
	x, y, z = tonumber(x), tonumber(y), tonumber(z)
	if math.abs(x) > COORD_LIMIT or math.abs(y) > COORD_LIMIT
			or math.abs(z) > COORD_LIMIT then
		return nil
	end
	return {x = x, y = y, z = z}
end

-- Segments: {text, bold, italic, color}, {pos = {x, y, z}} or {blog = name}.
function bbcode.segments(source)
	source = tostring(source or ""):sub(1, LIMIT)
	local result, stack = {}, {}
	local bold, italic, colors = 0, 0, {}

	local function add(text)
		if text == "" then return end
		result[#result + 1] = {text = text, bold = bold > 0, italic = italic > 0,
			color = colors[#colors]}
	end

	local function open(tag, value)
		if #stack >= MAX_DEPTH then return false end
		if tag == "b" then
			bold = bold + 1
		elseif tag == "i" then
			italic = italic + 1
		else
			local color = bbcode.color(value)
			if not color then return false end
			colors[#colors + 1] = color
		end
		stack[#stack + 1] = tag
		return true
	end

	-- Closing an outer tag also ends the ones opened inside it.
	local function close(tag)
		for index = #stack, 1, -1 do
			if stack[index] == tag then
				for top = #stack, index, -1 do
					local ended = table.remove(stack, top)
					if ended == "b" then
						bold = bold - 1
					elseif ended == "i" then
						italic = italic - 1
					else
						colors[#colors] = nil
					end
				end
				return true
			end
		end
		return false
	end

	local position = 1
	while position <= #source do
		local start, finish, slash, tag, value = source:find(
			"%[(/?)(%a+)=?([^%]%[]*)%]", position)
		if not start then
			add(source:sub(position))
			break
		end
		add(source:sub(position, start - 1))
		tag = tag:lower()
		local literal = source:sub(start, finish)
		local styled = tag == "b" or tag == "i" or tag == "color"
		if slash == "/" then
			if styled then
				if not close(tag) then add(literal) end
			elseif tag ~= "pos" and tag ~= "blog" then
				-- The closing tag of a self-closing one is tolerated and dropped.
				add(literal)
			end
		elseif tag == "pos" then
			local pos = bbcode.parse_pos(value)
			if pos then result[#result + 1] = {pos = pos} else add(literal) end
		elseif tag == "blog" then
			if bbcode.valid_name(value) then
				result[#result + 1] = {blog = value}
			else
				add(literal)
			end
		elseif styled and (tag == "color") == (value ~= "") then
			if not open(tag, value) then add(literal) end
		else
			add(literal)
		end
		position = finish + 1
	end
	return result
end

local function html_escape(text)
	return (text:gsub("[&<>\"']", {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;",
		['"'] = "&quot;", ["'"] = "&#39;"}))
end
bbcode.html_escape = html_escape

-- Hypertext of the game. Links are actions named "tp_x_y_z" and "blog_name".
function bbcode.to_hypertext(source)
	local out = {}
	for _, segment in ipairs(bbcode.segments(source)) do
		if segment.pos then
			local pos = segment.pos
			out[#out + 1] = ("<action name=tp_%d_%d_%d>[%d, %d, %d]</action>"):format(
				pos.x, pos.y, pos.z, pos.x, pos.y, pos.z)
		elseif segment.blog then
			out[#out + 1] = ("<action name=blog_%s>@%s</action>"):format(
				segment.blog, segment.blog)
		else
			local text = segment.text:gsub("[\\<]", "\\%0")
			if segment.bold then text = "<b>" .. text .. "</b>" end
			if segment.italic then text = "<i>" .. text .. "</i>" end
			if segment.color then
				text = "<style color=" .. segment.color .. ">" .. text .. "</style>"
			end
			out[#out + 1] = text
		end
	end
	return table.concat(out)
end

-- Safe HTML: every piece of text is escaped, every attribute is built here.
function bbcode.to_html(source)
	local out = {}
	for _, segment in ipairs(bbcode.segments(source)) do
		if segment.pos then
			local pos = segment.pos
			out[#out + 1] = ('<span class="pos">&#128205; %d, %d, %d</span>'):format(
				pos.x, pos.y, pos.z)
		elseif segment.blog then
			out[#out + 1] = ('<a href="blog_%s.html">@%s</a>'):format(
				segment.blog, html_escape(segment.blog))
		else
			local text = html_escape(segment.text):gsub("\r?\n", "<br>\n")
			if segment.bold then text = "<strong>" .. text .. "</strong>" end
			if segment.italic then text = "<em>" .. text .. "</em>" end
			if segment.color then
				text = '<span style="color:' .. segment.color .. '">' .. text .. "</span>"
			end
			out[#out + 1] = text
		end
	end
	return table.concat(out)
end

-- The text without any tag, for short previews.
function bbcode.plain(source)
	local out = {}
	for _, segment in ipairs(bbcode.segments(source)) do
		out[#out + 1] = segment.text
			or segment.pos and ("[%d, %d, %d]"):format(segment.pos.x, segment.pos.y, segment.pos.z)
			or "@" .. segment.blog
	end
	return table.concat(out)
end

return bbcode
