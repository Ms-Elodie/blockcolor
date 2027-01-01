-- Draws the small textures of the beacons, the rails, the doors and the
-- screwdriver. Usage, from the repository root: lua5.3 tools/build_textures.lua

local function crc32(data)
	local crc = 0xFFFFFFFF
	for i = 1, #data do
		crc = crc ~ data:byte(i)
		for _ = 1, 8 do
			crc = (crc >> 1) ~ (0xEDB88320 & -(crc & 1))
		end
	end
	return crc ~ 0xFFFFFFFF
end

local function adler32(data)
	local a, b = 1, 0
	for i = 1, #data do
		a = (a + data:byte(i)) % 65521
		b = (b + a) % 65521
	end
	return (b << 16) | a
end

-- A zlib stream made of stored (uncompressed) blocks: the files are tiny.
local function zlib(data)
	local out = {"\x78\x01"}
	local position = 1
	repeat
		local block = data:sub(position, position + 65534)
		position = position + #block
		out[#out + 1] = string.pack("<BI2I2", position > #data and 1 or 0, #block, ~#block & 0xFFFF)
		out[#out + 1] = block
	until position > #data
	out[#out + 1] = string.pack(">I4", adler32(data))
	return table.concat(out)
end

local function chunk(kind, data)
	return string.pack(">I4", #data) .. kind .. data
		.. string.pack(">I4", crc32(kind .. data))
end

local function canvas(width, height)
	local pixels = {}
	for i = 1, width * height do pixels[i] = {0, 0, 0, 0} end
	return {width = width, height = height, pixels = pixels}
end

local function put(image, x, y, color)
	if x >= 0 and y >= 0 and x < image.width and y < image.height then
		image.pixels[y * image.width + x + 1] = color
	end
end

local function fill(image, x0, y0, x1, y1, color)
	for y = y0, y1 do
		for x = x0, x1 do put(image, x, y, color) end
	end
end

local function save(image, path)
	local rows = {}
	for y = 0, image.height - 1 do
		local row = {"\0"}
		for x = 0, image.width - 1 do
			local c = image.pixels[y * image.width + x + 1]
			row[#row + 1] = string.char(c[1], c[2], c[3], c[4])
		end
		rows[#rows + 1] = table.concat(row)
	end
	local file = assert(io.open(path, "wb"))
	file:write("\137PNG\r\n\26\n",
		chunk("IHDR", string.pack(">I4I4BBBBB", image.width, image.height, 8, 6, 0, 0, 0)),
		chunk("IDAT", zlib(table.concat(rows))), chunk("IEND", ""))
	file:close()
end

local function grey(v, a) return {v, v, v, a or 255} end
local CLEAR = {0, 0, 0, 0}

-- Beacons: a soft column of light, a spark and a glass pane with a frame.
local beam = canvas(32, 32)
for x = 10, 21 do
	local edge = math.min(x - 10, 21 - x)
	for y = 0, 31 do
		put(beam, x, y, grey(200 + edge * 11, 90 + edge * 30))
	end
end
save(beam, "mods/decor/bc_beacon/textures/beam.png")

local spark = canvas(8, 8)
fill(spark, 2, 2, 5, 5, grey(255))
save(spark, "mods/decor/bc_beacon/textures/particle.png")

local glass = canvas(16, 16)
fill(glass, 0, 0, 15, 15, {150, 190, 220, 255})
fill(glass, 1, 1, 14, 14, CLEAR)
for i = 0, 3 do
	put(glass, 3 + i, 3 + i, {210, 235, 250, 255})
	put(glass, 9 + i, 9 + i, {210, 235, 250, 255})
end
save(glass, "mods/decor/bc_beacon/textures/beacon_glass.png")

-- Rails: two steel rails over sleepers, drawn on a 16 x 16 tile. The arms are
-- the tile edges a rail leaves by: 1 top, 2 bottom, 3 left, 4 right.
local STEEL, SLEEPER = grey(245), grey(185)

local function arm(image, edge)
	local sleeper_rows = {0, 4, 8, 12}
	local function vertical(y0, y1)
		for _, y in ipairs(sleeper_rows) do
			if y >= y0 and y <= y1 then fill(image, 1, y, 14, y + 1, SLEEPER) end
		end
		fill(image, 3, y0, 4, y1, STEEL)
		fill(image, 11, y0, 12, y1, STEEL)
	end
	local function horizontal(x0, x1)
		for _, x in ipairs(sleeper_rows) do
			if x >= x0 and x <= x1 then fill(image, x, 1, x + 1, 14, SLEEPER) end
		end
		fill(image, x0, 3, x1, 4, STEEL)
		fill(image, x0, 11, x1, 12, STEEL)
	end
	if edge == 1 then vertical(0, 7) end
	if edge == 2 then vertical(8, 15) end
	if edge == 3 then horizontal(0, 7) end
	if edge == 4 then horizontal(8, 15) end
end

local function rail(name, arms, folder)
	local image = canvas(16, 16)
	for _, edge in ipairs(arms) do arm(image, edge) end
	save(image, (folder or "mods/vehicles/bc_carts/textures/") .. name .. ".png")
end

-- The phone shows the straight rail in its dictionary.
rail("carts_rail_straight_pwr", {1, 2}, "mods/player/bc_phone/textures/")
rail("carts_rail_t_junction_pwr", {1, 2, 4})
rail("carts_rail_crossing_pwr", {1, 2, 3, 4})

-- The curve is drawn on its own: a quarter of a ring from the bottom to the right.
local curve = canvas(16, 16)
for y = 0, 15 do
	for x = 0, 15 do
		local distance = math.sqrt((x + 0.5 - 16) ^ 2 + (y + 0.5 - 16) ^ 2)
		if distance >= 3.5 and distance <= 5 or distance >= 10.5 and distance <= 12 then
			put(curve, x, y, STEEL)
		elseif distance > 5 and distance < 10.5 and (x + y) % 4 < 2 then
			put(curve, x, y, SLEEPER)
		end
	end
end
save(curve, "mods/vehicles/bc_carts/textures/carts_rail_curved_pwr.png")

-- A door, one node wide and two tall: a frame round two panels and a handle.
local door = canvas(16, 32)
fill(door, 0, 0, 15, 31, grey(235))
fill(door, 0, 0, 15, 0, grey(170))
fill(door, 0, 31, 15, 31, grey(170))
fill(door, 0, 0, 0, 31, grey(170))
fill(door, 15, 0, 15, 31, grey(170))
for _, y in ipairs({3, 18}) do
	fill(door, 3, y, 12, y + 10, grey(210))
	fill(door, 3, y, 12, y, grey(170))
	fill(door, 3, y, 3, y + 10, grey(170))
	fill(door, 3, y + 10, 12, y + 10, grey(250))
	fill(door, 12, y, 12, y + 10, grey(250))
end
fill(door, 12, 15, 13, 16, grey(120))
save(door, "mods/blocks/bc_doors/textures/doors_door_white.png")

-- The screwdriver: a red handle and a steel shaft along the diagonal.
local driver = canvas(16, 16)
for i = 0, 15 do
	if i <= 6 then
		put(driver, i, 15 - i, {200, 40, 40, 255})
		put(driver, i + 1, 15 - i, {150, 25, 25, 255})
		put(driver, i, 14 - i, {235, 90, 90, 255})
	elseif i <= 14 then
		put(driver, i, 15 - i, grey(200))
		put(driver, i + 1, 15 - i, grey(120))
	end
end
put(driver, 14, 1, grey(230))
put(driver, 15, 0, grey(110))
save(driver, "mods/player/bc_screwdriver/textures/screwdriver_screwdriver.png")

-- The flag tile: a chequered banner on a pole, tinted by the node.
local flag = canvas(64, 64)
fill(flag, 31, 4, 32, 62, grey(60))
for y = 4, 27 do
	for x = 33, 60 do
		local dark = ((x - 33) // 4 + (y - 4) // 4) % 2 == 0
		put(flag, x, y, dark and grey(30) or grey(245))
	end
end
save(flag, "mods/decor/bc_flags/textures/flags.png")
