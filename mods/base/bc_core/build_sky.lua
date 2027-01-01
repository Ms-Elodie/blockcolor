-- Draws the smiling sun, the sleeping moon and the clouds: run
-- `lua build_sky.lua` in mods/base/bc_core. Original pixel art, 32 x 32 squares scaled four times.
local SIZE, SCALE = 32, 4

local function inside(x, y, cx, cy, r)
	return (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r
end

local function among(x, y, list)
	for _, p in ipairs(list) do
		if x >= p[1] and y >= p[2] and x < p[1] + (p[3] or 1) and y < p[2] + (p[4] or 1) then
			return true
		end
	end
	return false
end

local function sun(x, y)
	local cx, cy = x + 0.5, y + 0.5
	if inside(cx, cy, 16, 16, 10) then
		if among(x, y, {{11, 12, 2, 3}, {19, 12, 2, 3}, {12, 19}, {13, 20, 6, 1}, {19, 19}}) then
			return "5d3a1a"
		end
		if among(x, y, {{8, 17, 3, 2}, {21, 17, 3, 2}}) then return "ff8a80" end
		return inside(cx, cy, 16, 16, 8.6) and "ffe34d" or "ffc61a"
	end
	-- Eight short rays.
	if among(x, y, {{15, 1, 2, 4}, {15, 27, 2, 4}, {1, 15, 4, 2}, {27, 15, 4, 2},
		{5, 5, 2, 2}, {6, 6, 2, 2}, {25, 5, 2, 2}, {24, 6, 2, 2},
		{5, 25, 2, 2}, {6, 24, 2, 2}, {25, 25, 2, 2}, {24, 24, 2, 2}}) then
		return "ffb300"
	end
end

local function moon(x, y)
	local cx, cy = x + 0.5, y + 0.5
	-- A plump crescent with a closed eye, and a few little stars.
	if inside(cx, cy, 16, 16, 13) and not inside(cx, cy, 25, 11, 10) then
		if among(x, y, {{8, 15}, {9, 16, 3, 1}, {12, 15}, {10, 22}, {11, 23, 3, 1}, {14, 22}}) then
			return "3d4470"
		end
		if among(x, y, {{5, 19, 3, 2}}) then return "f4a6b8" end
		if inside(cx, cy, 11, 9, 2) or inside(cx, cy, 20, 26, 1.6) then return "d9d6b8" end
		return "fff6c9"
	end
	if among(x, y, {{24, 9}, {23, 10, 3, 1}, {24, 11}, {28, 17}, {27, 18, 3, 1}, {28, 19},
		{21, 4}}) then
		return "ffffff"
	end
end

-- A fluffy cloud: round puffs {x, y, radius} on a flat bottom.
local function cloud(puffs)
	local function filled(cx, cy)
		if cy > 22 then return false end
		for _, p in ipairs(puffs) do
			if inside(cx, cy, p[1], p[2], p[3]) then return true end
		end
		return false
	end
	return function(x, y)
		local cx, cy = x + 0.5, y + 0.5
		if not filled(cx, cy) then return end
		if not filled(cx, cy + 2) then return "eccfe0" end
		if not filled(cx, cy + 4) then return "f8e3ec" end
		if not filled(cx, cy - 2) then return "ffffff" end
		return "fff6f9"
	end
end

local function adler(data)
	local a, b = 1, 0
	for i = 1, #data do
		a = (a + data:byte(i)) % 65521
		b = (b + a) % 65521
	end
	return b * 65536 + a
end

local crc_table = {}
for n = 0, 255 do
	local c = n
	for _ = 1, 8 do c = c & 1 == 1 and 0xEDB88320 ~ (c >> 1) or c >> 1 end
	crc_table[n] = c
end

local function chunk(kind, data)
	local c, whole = 0xFFFFFFFF, kind .. data
	for i = 1, #whole do c = crc_table[(c ~ whole:byte(i)) & 0xFF] ~ (c >> 8) end
	return string.pack(">I4", #data) .. whole .. string.pack(">I4", c ~ 0xFFFFFFFF)
end

local function save(name, draw)
	local rows = {}
	for y = 0, SIZE - 1 do
		local row = {"\0"}
		for x = 0, SIZE - 1 do
			local colour = draw(x, y)
			local pixel = colour and string.pack(">I4", tonumber(colour .. "ff", 16))
				or "\0\0\0\0"
			row[#row + 1] = pixel:rep(SCALE)
		end
		rows[#rows + 1] = table.concat(row):rep(SCALE)
	end
	-- A single uncompressed deflate block: the picture is smaller than 64 KiB
	-- per block.
	local data = table.concat(rows)
	local blocks = {"\120\1"}
	for i = 1, #data, 65535 do
		local block = data:sub(i, i + 65534)
		blocks[#blocks + 1] = string.pack("<BI2I2", i + 65535 > #data and 1 or 0,
			#block, ~#block & 0xFFFF) .. block
	end
	blocks[#blocks + 1] = string.pack(">I4", adler(data))
	local file = assert(io.open("textures/" .. name .. ".png", "wb"))
	file:write("\137PNG\r\n\26\n",
		chunk("IHDR", string.pack(">I4I4BBBBB", SIZE * SCALE, SIZE * SCALE, 8, 6, 0, 0, 0)),
		chunk("IDAT", table.concat(blocks)), chunk("IEND", ""))
	file:close()
end

save("bc_sky_sun", sun)
save("bc_sky_moon", moon)
save("bc_sky_cloud1", cloud({{7, 19, 5}, {14, 14, 7}, {21, 16, 6}, {26, 20, 4.5}}))
save("bc_sky_cloud2", cloud({{6, 20, 4}, {11, 17, 6}, {19, 13, 7.5}, {26, 19, 5}, {15, 19, 6}}))
save("bc_sky_cloud3", cloud({{9, 18, 6}, {17, 17, 6}, {24, 19, 5.5}}))
