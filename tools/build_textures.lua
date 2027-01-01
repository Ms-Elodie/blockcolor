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

-- Pedestrian crossing: one wide bar per block, so that a crossing reads as a
-- zebra. The paint mask is the road around the bar, the marks mask is the bar.
local zebra, zebra_paint, zebra_marks = canvas(32, 32), canvas(32, 32), canvas(32, 32)
fill(zebra, 0, 0, 31, 31, {58, 61, 66, 255})
for i = 0, 40 do put(zebra, i * 13 % 32, i * 7 % 32, {61, 65, 69, 255}) end
fill(zebra_paint, 0, 0, 31, 31, grey(255))
fill(zebra, 8, 0, 23, 31, grey(245))
fill(zebra_paint, 8, 0, 23, 31, CLEAR)
fill(zebra_marks, 8, 0, 23, 31, grey(255))
save(zebra, "mods/world/bc_city/textures/bc_city_crosswalk.png")
save(zebra_paint, "mods/world/bc_city/textures/bc_city_crosswalk_paint.png")
save(zebra_marks, "mods/world/bc_city/textures/bc_city_crosswalk_marks.png")

-- Stop line: a white bar across the lane, just before a crossroads.
local stopline = canvas(32, 32)
fill(stopline, 0, 0, 31, 31, {58, 61, 66, 255})
for i = 0, 40 do put(stopline, i * 13 % 32, i * 7 % 32, {61, 65, 69, 255}) end
fill(stopline, 0, 10, 31, 21, grey(245))
save(stopline, "mods/world/bc_city/textures/bc_city_stopline.png")

-- "STOP" painted before a stop line, two letters on each block of the lane.
local letters = {
	S = {"###", "#..", "###", "..#", "###"},
	T = {"###", ".#.", ".#.", ".#.", ".#."},
	O = {"###", "#.#", "#.#", "#.#", "###"},
	P = {"###", "#.#", "###", "#..", "#.."},
}
for _, word in ipairs({"st", "op"}) do
	local image = canvas(32, 32)
	fill(image, 0, 0, 31, 31, {58, 61, 66, 255})
	for i = 0, 40 do put(image, i * 13 % 32, i * 7 % 32, {61, 65, 69, 255}) end
	for index = 1, 2 do
		for row, line in ipairs(letters[word:sub(index, index):upper()]) do
			for column = 1, 3 do
				if line:sub(column, column) == "#" then
					local x, y = (index - 1) * 16 + (column - 1) * 4 + 2, (row - 1) * 5 + 3
					fill(image, x, y, x + 3, y + 4, grey(245))
				end
			end
		end
	end
	save(image, "mods/world/bc_city/textures/bc_city_paint_" .. word .. ".png")
end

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

local function rgb(r, g, b) return {r, g, b, 255} end
local function disc(image, cx, cy, radius, color)
	for y = cy - radius, cy + radius do
		for x = cx - radius, cx + radius do
			if (x - cx) ^ 2 + (y - cy) ^ 2 <= radius * radius + 0.5 then put(image, x, y, color) end
		end
	end
end

-- Shield masks: the painted part of the shield face is opaque.
local WHITE = rgb(255, 255, 255)
local chevron = canvas(16, 16)
for x = 0, 15 do
	local top = 4 + math.floor((7.5 - math.abs(x - 7.5)) * 0.8)
	for y = top - 2, top + 1 do put(chevron, x, y, WHITE) end
end
save(chevron, "mods/blocks/bc_shields/textures/castle_shield_mask_chevron.png")
local cross = canvas(16, 16)
fill(cross, 6, 0, 9, 15, WHITE)
fill(cross, 0, 5, 15, 8, WHITE)
save(cross, "mods/blocks/bc_shields/textures/castle_shield_mask_cross.png")
local slash = canvas(16, 16)
for i = 0, 15 do fill(slash, i - 1, 15 - i, i + 1, 15 - i, WHITE) end
save(slash, "mods/blocks/bc_shields/textures/castle_shield_mask_slash.png")

-- Egg: a pale egg, and the mask that shows the mob's texture on it.
local egg, egg_mask = canvas(16, 16), canvas(16, 16)
for y = 1, 14 do
	local half = math.floor(math.sin((y - 0.5) / 14 * math.pi) ^ 0.8 * (y > 7 and 5.5 or 4.3) + 0.5)
	for x = 8 - half, 7 + half do
		put(egg, x, y, (x + y) % 5 == 0 and rgb(225, 215, 190) or rgb(242, 234, 212))
		if (x * 3 + y * 5) % 7 < 2 then put(egg_mask, x, y, WHITE) end
	end
end
save(egg, "mods/nature/bc_animals/textures/mobs_chicken_egg.png")
save(egg_mask, "mods/nature/bc_animals/textures/mobs_chicken_egg_overlay.png")

-- Exhaust smoke puff.
local smoke = canvas(6, 6)
disc(smoke, 2, 2, 2, {200, 200, 200, 230})
disc(smoke, 3, 3, 2, {235, 235, 235, 230})
save(smoke, "mods/vehicles/bc_cars/textures/driftcar_smoke.png")

-- Car icons, seen from the side.
local function car(name, body, roof, mark)
	local image = canvas(16, 16)
	fill(image, 1, 8, 14, 11, body)
	fill(image, 4, 5, 11, 7, roof)
	fill(image, 5, 6, 6, 7, rgb(170, 210, 235))
	fill(image, 9, 6, 10, 7, rgb(170, 210, 235))
	if mark then mark(image) end
	disc(image, 4, 12, 1, rgb(30, 30, 30))
	disc(image, 11, 12, 1, rgb(30, 30, 30))
	save(image, "mods/vehicles/bc_cars/textures/driftcar_" .. name .. ".png")
end
car("ambulance", grey(245), grey(235), function(i)
	fill(i, 7, 8, 8, 11, rgb(210, 40, 40)); fill(i, 6, 9, 9, 10, rgb(210, 40, 40))
end)
car("firetruck", rgb(200, 35, 35), rgb(215, 60, 60), function(i) fill(i, 1, 10, 14, 10, rgb(240, 200, 60)) end)
car("police", rgb(40, 70, 150), grey(240), function(i)
	fill(i, 6, 3, 7, 4, rgb(220, 40, 40)); fill(i, 8, 3, 9, 4, rgb(60, 110, 230))
end)
car("post", rgb(240, 200, 50), rgb(245, 215, 90), function(i) fill(i, 7, 9, 8, 10, rgb(50, 50, 50)) end)
car("taxi", rgb(245, 205, 40), rgb(250, 220, 80), function(i)
	fill(i, 6, 3, 9, 4, grey(250))
	for x = 1, 13, 2 do put(i, x, 11, grey(30)) end
end)

-- Scooter and its paint mask (the mask is multiplied by the colour).
local scooter, paint = canvas(16, 16), canvas(16, 16)
fill(scooter, 3, 11, 12, 11, grey(70))
fill(scooter, 11, 3, 11, 10, grey(90))
fill(scooter, 9, 3, 13, 3, grey(50))
for _, a in ipairs({{scooter, grey(30)}}) do
	disc(a[1], 3, 12, 2, a[2]); disc(a[1], 12, 12, 2, a[2])
end
fill(scooter, 4, 7, 9, 10, grey(200))
fill(paint, 4, 7, 9, 10, WHITE)
fill(paint, 3, 9, 3, 10, WHITE)
save(scooter, "mods/vehicles/bc_cars/textures/driftcar_scooter.png")
save(paint, "mods/vehicles/bc_cars/textures/driftcar_scooter_paint.png")

-- Torch: a stick with a flame, eight frames stacked downwards.
local torch = canvas(16, 128)
for frame = 0, 7 do
	local top = frame * 16
	fill(torch, 7, top + 7, 8, top + 15, rgb(150, 150, 150))
	local sway = ({0, 1, 0, -1, 0, 1, 1, 0})[frame + 1]
	local height = 4 + frame % 3
	for h = 0, height do
		local w = h < height - 1 and 1 or 0
		fill(torch, 7 - w + sway * (h > 2 and 1 or 0), top + 6 - h, 8 + w + sway * (h > 2 and 1 or 0), top + 6 - h,
			h < 2 and rgb(255, 255, 230) or rgb(255, 240, 180))
	end
end
save(torch, "mods/decor/bc_torches/textures/abritorch_torch_on_floor_animated_white.png")

-- Flower: stem, leaves and a round head.
local flower = canvas(16, 16)
fill(flower, 7, 7, 8, 15, rgb(90, 140, 70))
fill(flower, 4, 11, 6, 12, rgb(90, 140, 70)); fill(flower, 9, 12, 11, 13, rgb(90, 140, 70))
for _, p in ipairs({{7, 2}, {7, 6}, {4, 4}, {10, 4}}) do disc(flower, p[1] + 0, p[2] + 1, 2, grey(250)) end
disc(flower, 8, 4, 1, rgb(240, 210, 60))
save(flower, "mods/decor/bc_flowers/textures/flower_white.png")

-- Trampoline: a padded top with a stitched rim, and the frame seen from the side.
local top, sides = canvas(16, 16), canvas(16, 16)
fill(top, 0, 0, 15, 15, grey(90))
fill(top, 2, 2, 13, 13, grey(245))
for i = 3, 12, 3 do fill(top, i, 2, i, 13, grey(215)); fill(top, 2, i, 13, i, grey(215)) end
save(top, "mods/decor/bc_trampoline/textures/trampoline.png")
fill(sides, 0, 0, 15, 15, grey(230))
fill(sides, 0, 0, 15, 2, grey(90))
for x = 1, 15, 4 do fill(sides, x, 3, x + 1, 15, grey(110)) end
save(sides, "mods/decor/bc_trampoline/textures/trampoline_sides.png")

-- Awards pop-up: a round badge and a dark rounded pill.
local badge, pill = canvas(80, 80), canvas(420, 80)
disc(badge, 40, 40, 38, rgb(0, 150, 175)); disc(badge, 40, 40, 32, rgb(0, 188, 212))
for i = 0, 4 do
	local a = -math.pi / 2 + i * 2 * math.pi / 5
	local b = a + math.pi * 2 / 5 * 2
	for t = 0, 1, 0.01 do
		disc(badge, math.floor(40 + 22 * (math.cos(a) * (1 - t) + math.cos(b) * t) + 0.5),
			math.floor(40 + 22 * (math.sin(a) * (1 - t) + math.sin(b) * t) + 0.5), 1, grey(250))
	end
end
save(badge, "mods/player/bc_awards/textures/awards_popup_badge.png")
fill(pill, 40, 0, 379, 79, {36, 52, 72, 235})
disc(pill, 40, 40, 40, {36, 52, 72, 235}); disc(pill, 379, 40, 40, {36, 52, 72, 235})
save(pill, "mods/player/bc_awards/textures/awards_popup_pill.png")

-- Phone icons: a globe, a red cross and a shaded cube, 128x128.
local globe = canvas(128, 128)
for y = 0, 127 do
	for x = 0, 127 do
		local dx, dy = x - 63.5, y - 63.5
		local r2 = dx * dx + dy * dy
		if r2 <= 60 * 60 then
			local shade = 1 - 0.25 * math.max(0, (dx + dy) / 120)
			local land = false
			for _, b in ipairs({{38, 40, 20}, {48, 70, 14}, {82, 50, 16}, {78, 88, 12}, {60, 28, 9}}) do
				if (x - b[1]) ^ 2 + (y - b[2]) ^ 2 <= b[3] * b[3] then land = true end
			end
			local c = land and {70, 160, 70} or {40, 100, 200}
			put(globe, x, y, {math.floor(c[1] * shade), math.floor(c[2] * shade), math.floor(c[3] * shade), 255})
		end
	end
end
save(globe, "mods/player/bc_phone/textures/earth.png")

local cross = canvas(128, 128)
for y = 0, 127 do
	for x = 0, 127 do
		if math.abs(x - y) <= 9 or math.abs(x + y - 127) <= 9 then
			if x >= 16 and x <= 111 and y >= 16 and y <= 111 then put(cross, x, y, rgb(215, 30, 30)) end
		end
	end
end
save(cross, "mods/player/bc_phone/textures/nones.png")

local function inside(poly, x, y)
	local hit = false
	local j = #poly
	for i = 1, #poly do
		local a, b = poly[i], poly[j]
		if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then hit = not hit end
		j = i
	end
	return hit
end
local cube = canvas(128, 128)
local faces = {
	{{{64, 14}, {112, 36}, {64, 58}, {16, 36}}, grey(250)},
	{{{16, 36}, {64, 58}, {64, 114}, {16, 92}}, grey(225)},
	{{{64, 58}, {112, 36}, {112, 92}, {64, 114}}, grey(170)},
}
for y = 0, 127 do
	for x = 0, 127 do
		for _, f in ipairs(faces) do if inside(f[1], x + 0.5, y + 0.5) then put(cube, x, y, f[2]) end end
	end
end
save(cube, "mods/player/bc_phone/textures/carts.png")

-- Sign font: one 6x8 texture per character, 5x7 glyph in the top-left corner.
local glyphs = {
	["!"] = "..#.. ..#.. ..#.. ..#.. ..#.. ..... ..#..",
	['"'] = ".#.#. .#.#. ..... ..... ..... ..... .....",
	["#"] = ".#.#. ##### .#.#. .#.#. ##### .#.#. .....",
	["%"] = "##..# ##..# ...#. ..#.. .#... #..## #..##",
	["&"] = ".##.. #..#. #.#.. .#... #.#.# #..#. .##.#",
	["'"] = "..#.. ..#.. ..... ..... ..... ..... .....",
	["("] = "...#. ..#.. .#... .#... .#... ..#.. ...#.",
	[")"] = ".#... ..#.. ...#. ...#. ...#. ..#.. .#...",
	["*"] = "..... #.#.# .###. ##### .###. #.#.# .....",
	["+"] = "..... ..#.. ..#.. ##### ..#.. ..#.. .....",
	[","] = "..... ..... ..... ..... ..#.. ..#.. .#...",
	["-"] = "..... ..... ..... ##### ..... ..... .....",
	["."] = "..... ..... ..... ..... ..... ..#.. ..#..",
	["/"] = "....# ....# ...#. ..#.. .#... #.... #....",
	["0"] = ".###. #...# #..## #.#.# ##..# #...# .###.",
	["1"] = "..#.. .##.. ..#.. ..#.. ..#.. ..#.. .###.",
	["2"] = ".###. #...# ....# ...#. ..#.. .#... #####",
	["3"] = "####. ....# ....# .###. ....# ....# ####.",
	["4"] = "...#. ..##. .#.#. #..#. ##### ...#. ...#.",
	["5"] = "##### #.... ####. ....# ....# #...# .###.",
	["6"] = ".###. #.... #.... ####. #...# #...# .###.",
	["7"] = "##### ....# ...#. ..#.. .#... .#... .#...",
	["8"] = ".###. #...# #...# .###. #...# #...# .###.",
	["9"] = ".###. #...# #...# .#### ....# ...#. .##..",
	[":"] = "..... ..#.. ..#.. ..... ..#.. ..#.. .....",
	[";"] = "..... ..#.. ..#.. ..... ..#.. ..#.. .#...",
	["<"] = "...#. ..#.. .#... #.... .#... ..#.. ...#.",
	["="] = "..... ..... ##### ..... ##### ..... .....",
	[">"] = ".#... ..#.. ...#. ....# ...#. ..#.. .#...",
	["?"] = ".###. #...# ....# ...#. ..#.. ..... ..#..",
	["@"] = ".###. #...# #.### #.#.# #.### #.... .###.",
	A = ".###. #...# #...# ##### #...# #...# #...#",
	B = "####. #...# #...# ####. #...# #...# ####.",
	C = ".###. #...# #.... #.... #.... #...# .###.",
	D = "###.. #..#. #...# #...# #...# #..#. ###..",
	E = "##### #.... #.... ####. #.... #.... #####",
	F = "##### #.... #.... ####. #.... #.... #....",
	G = ".###. #...# #.... #.### #...# #...# .####",
	H = "#...# #...# #...# ##### #...# #...# #...#",
	I = ".###. ..#.. ..#.. ..#.. ..#.. ..#.. .###.",
	J = "..### ...#. ...#. ...#. ...#. #..#. .##..",
	K = "#...# #..#. #.#.. ##... #.#.. #..#. #...#",
	L = "#.... #.... #.... #.... #.... #.... #####",
	M = "#...# ##.## #.#.# #.#.# #...# #...# #...#",
	N = "#...# ##..# #.#.# #..## #...# #...# #...#",
	O = ".###. #...# #...# #...# #...# #...# .###.",
	P = "####. #...# #...# ####. #.... #.... #....",
	Q = ".###. #...# #...# #...# #.#.# #..#. .##.#",
	R = "####. #...# #...# ####. #.#.. #..#. #...#",
	S = ".#### #.... #.... .###. ....# ....# ####.",
	T = "##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..",
	U = "#...# #...# #...# #...# #...# #...# .###.",
	V = "#...# #...# #...# #...# #...# .#.#. ..#..",
	W = "#...# #...# #...# #.#.# #.#.# ##.## #...#",
	X = "#...# #...# .#.#. ..#.. .#.#. #...# #...#",
	Y = "#...# #...# .#.#. ..#.. ..#.. ..#.. ..#..",
	Z = "##### ....# ...#. ..#.. .#... #.... #####",
	["_"] = "..... ..... ..... ..... ..... ..... #####",
}
for char, rows in pairs(glyphs) do
	local glyph = canvas(6, 8)
	local y = 0
	for row in rows:gmatch("%S+") do
		for x = 1, 5 do
			if row:sub(x, x) == "#" then put(glyph, x - 1, y, rgb(255, 255, 255)) end
		end
		y = y + 1
	end
	save(glyph, "mods/decor/bc_signs/textures/signs_font_" .. char:byte() .. ".png")
end

-- Metal plate: face edge and back of the sign, brushed light grey.
local function plate(name, base, edge)
	local image = canvas(16, 16)
	for y = 0, 15 do
		for x = 0, 15 do
			local c = base + ((x * 7 + y * 3) % 5) - 2
			if edge and (x == 0 or y == 0 or x == 15 or y == 15) then c = edge end
			put(image, x, y, grey(c))
		end
	end
	save(image, "mods/decor/bc_signs/textures/" .. name .. ".png")
end
plate("signs_metal_back", 150, 110)
plate("signs_metal_sides", 175, 125)
plate("signs_metal_tb", 190, 130)

-- "BlockColor OS" wallpaper: a transparent logo laid over the night background.
local letters = {
	B = {"####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."},
	C = {".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."},
	O = {".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."},
	S = {".####", "#....", "#....", ".###.", "....#", "....#", "####."},
	c = {".....", ".....", ".####", "#....", "#....", "#....", ".####"},
	k = {"#....", "#....", "#..#.", "#.#..", "##...", "#.#..", "#..#."},
	l = {".##..", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."},
	o = {".....", ".....", ".###.", "#...#", "#...#", "#...#", ".###."},
	r = {".....", ".....", "#.##.", "##..#", "#....", "#....", "#...."},
}

local function text_width(text, scale)
	return (#text * 6 - 1) * scale
end

local function write(image, text, x, y, scale, colors)
	local shadow = {5, 8, 16, 255}
	for index = 1, #text do
		local glyph = letters[text:sub(index, index)]
		local left = x + (index - 1) * 6 * scale
		for pass = 1, glyph and 2 or 0 do
			local offset = pass == 1 and 1 or 0
			for row = 1, 7 do
				for column = 1, 5 do
					if glyph[row]:sub(column, column) == "#" then
						local px, py = left + (column - 1) * scale + offset,
							y + (row - 1) * scale + offset
						fill(image, px, py, px + scale - 1, py + scale - 1,
							pass == 1 and shadow or colors[(index - 1) % #colors + 1])
					end
				end
			end
		end
	end
end

-- A 2 x 2 logo of coloured blocks, with light and dark edges.
local function block_logo(image, x, y, size, gap)
	for index, color in ipairs({{229, 57, 53}, {30, 136, 229}, {253, 216, 53}, {67, 160, 71}}) do
		local left = x + (index - 1) % 2 * (size + gap)
		local top = y + (index - 1) // 2 * (size + gap)
		local function shade(amount)
			local c = {0, 0, 0, 255}
			for i = 1, 3 do c[i] = math.max(0, math.min(255, color[i] + amount)) end
			return c
		end
		fill(image, left, top, left + size - 1, top + size - 1, shade(-70))
		fill(image, left, top, left + size - 2, top + size - 2, shade(60))
		fill(image, left + 1, top + 1, left + size - 2, top + size - 2, shade(0))
	end
end

local white = {{245, 247, 250, 255}}
local rainbow = {{229, 57, 53, 255}, {251, 140, 0, 255}, {253, 216, 53, 255},
	{67, 160, 71, 255}, {66, 165, 245, 255}}

local function brand(image, x, y, scale, text_colors)
	write(image, "Block", x, y, scale, white)
	write(image, "Color", x + 30 * scale, y, scale, text_colors)
end

local portrait = canvas(160, 290)
block_logo(portrait, 65, 126, 14, 2)
brand(portrait, (160 - text_width("BlockColor", 2)) // 2, 162, 2, rainbow)
write(portrait, "OS", (160 - text_width("OS", 2)) // 2, 181, 2, white)
save(portrait, "mods/base/bc_core/textures/bc_phone_os_logo.png")

-- In landscape, everything fits on one line between the tabs and the dock.
local landscape = canvas(320, 180)
local line_left = (320 - (13 + 5 + text_width("BlockColor OS", 1))) // 2
block_logo(landscape, line_left, 122, 6, 1)
brand(landscape, line_left + 18, 125, 1, rainbow)
write(landscape, "OS", line_left + 18 + 11 * 6, 125, 1, white)
save(landscape, "mods/base/bc_core/textures/bc_wall_os_logo.png")

-- Wallpaper of the computers of the public services: a gradient in the colour of
-- the service and its emblem, kept faint so the apps stay readable.
local services = {
	police = {{22, 44, 110}, {
		".....##.....", "....####....", "############", ".##########.",
		"..########..", "..########..", ".####..####.", ".##......##.",
	}},
	hospital = {{20, 110, 120}, {
		"....####....", "....####....", "############", "############",
		"############", "....####....", "....####....",
	}},
	fire = {{130, 30, 22}, {
		".....#......", ".....##.....", "....###..#..", "..#.####.##.",
		".##.########", ".####..#####", ".###....###.", "..##....##..",
		"...######...",
	}},
	taxi = {{128, 96, 8}, {
		"....####....", "..########..", "..#..##..#..", ".##..##..##.",
		"############", "##..####..##", "############", ".##......##.",
	}},
	market = {{26, 96, 44}, {
		"...######...", "..##....##..", ".##......##.", "############",
		".##.##.##.#.", ".##.##.##.#.", "..########..",
	}},
	cafe = {{110, 60, 24}, {
		"...#..#.....", "....#..#....", "...#..#.....", "#########...",
		"#########.##", "#########..#", "#########.##", ".#######....",
		"############",
	}},
	post = {{30, 60, 130}, {
		"############", "##........##", "#.##....##.#", "#...####...#",
		"#....##....#", "#..........#", "############",
	}},
	school = {{120, 78, 14}, {
		".....##.....", "...######...", ".##########.", "############",
		"...######.#.", "..#.####.##.", "..########..", "....####....",
	}},
	library = {{104, 30, 92}, {
		"##.##.###...", "##.##.###.#.", "##.##.###.##", "##.##.###.##",
		"##.##.###.##", "##.##.###.##", "############",
	}},
	cityhall = {{44, 56, 84}, {
		".....##.....", "...######...", ".##########.", "############",
		".#..#..#..#.", ".#..#..#..#.", ".#..#..#..#.", "############",
		"############",
	}},
}
for key, service in pairs(services) do
	local base, mask = service[1], service[2]
	local image = canvas(160, 90)
	for y = 0, 89 do
		local shade = 1.15 - 0.75 * y / 89
		fill(image, 0, y, 159, y, {math.floor(base[1] * shade), math.floor(base[2] * shade),
			math.floor(base[3] * shade), 255})
	end
	local scale = 6
	local left, top = (160 - 12 * scale) // 2, (90 - #mask * scale) // 2
	for row, line in ipairs(mask) do
		for column = 1, #line do
			if line:sub(column, column) == "#" then
				local x, y = left + (column - 1) * scale, top + (row - 1) * scale
				for py = y, y + scale - 1 do
					local under = image.pixels[py * 160 + x + 1]
					fill(image, x, py, x + scale - 1, py, {under[1] + (255 - under[1]) // 5,
						under[2] + (255 - under[2]) // 5, under[3] + (255 - under[3]) // 5, 255})
				end
			end
		end
	end
	save(image, "mods/base/bc_core/textures/bc_wall_service_" .. key .. ".png")

	local color = {base[1], base[2], base[3], 255}
	local function emblem(target, left0, top0, size)
		local offset = (9 - #mask) * size // 2
		for row, line in ipairs(mask) do
			for column = 1, #line do
				if line:sub(column, column) == "#" then
					local x, y = left0 + (column - 1) * size, top0 + offset + (row - 1) * size
					fill(target, x, y, x + size - 1, y + size - 1, grey(250))
				end
			end
		end
	end
	-- A flag on its pole, and a framed picture to hang on a wall.
	local flag = canvas(32, 32)
	fill(flag, 5, 2, 6, 31, grey(70))
	fill(flag, 7, 2, 28, 17, color)
	emblem(flag, 12, 2, 1)
	save(flag, "mods/decor/bc_flags/textures/bc_flags_service_" .. key .. ".png")
	local frame = canvas(32, 32)
	fill(frame, 1, 3, 30, 28, {122, 82, 44, 255})
	fill(frame, 3, 5, 28, 26, color)
	emblem(frame, 4, 8, 2)
	save(frame, "mods/decor/bc_flags/textures/bc_flags_frame_" .. key .. ".png")
end

-- Phone animations: start-up screen, loading bar, padlock and screen off.
local night, black = {14, 22, 40, 255}, {0, 0, 0, 255}

local function in_rounded(px, py, x0, y0, x1, y1, radius)
	if px < x0 or px > x1 or py < y0 or py > y1 then return false end
	local dx = math.max(x0 + radius - px, px - (x1 - radius), 0)
	local dy = math.max(y0 + radius - py, py - (y1 - radius), 0)
	return dx * dx + dy * dy <= radius * radius
end

-- Portrait screens stay inside the frame of bc_phone.png (640 x 1160), so its
-- border, rounded corners and camera notch remain visible around them.
local function keep_to_screen(image)
	local scale = 640 / image.width
	for y = 0, image.height - 1 do
		for x = 0, image.width - 1 do
			local px, py = (x + 0.5) * scale, (y % (image.width * 116 / 64) + 0.5) * scale
			if not in_rounded(px, py, 20, 20, 621, 1141, 65)
					or in_rounded(px, py, 221, -20, 421, 63, 20) then
				put(image, x, y, CLEAR)
			end
		end
	end
end

local function screen_texture(name, width, height, draw)
	local image = canvas(width, height)
	fill(image, 0, 0, width - 1, height - 1, night)
	draw(image)
	if width < height then keep_to_screen(image) end
	save(image, "mods/player/bc_phone/textures/" .. name .. ".png")
end

local function padlock(image, x, y, open)
	local metal, gold = {207, 216, 220, 255}, {253, 216, 53, 255}
	local top = open and y - 4 or y
	fill(image, x + 4, top, x + 15, top + 2, metal)
	fill(image, x + 4, top, x + 6, y + 10, metal)
	fill(image, x + 13, top, x + 15, open and top + 6 or y + 10, metal)
	fill(image, x, y + 10, x + 19, y + 25, gold)
	fill(image, x + 8, y + 14, x + 11, y + 17, black)
	fill(image, x + 9, y + 18, x + 10, y + 21, black)
end

for _, screen in ipairs({{"", 64, 116, 28}, {"_wide", 128, 72, 8}}) do
	local suffix, width, height, top = screen[1], screen[2], screen[3], screen[4]
	screen_texture("bc_phone_splash" .. suffix, width, height, function(image)
		block_logo(image, width // 2 - 11, top, 10, 2)
		brand(image, (width - text_width("BlockColor", 1)) // 2, top + 28, 1, rainbow)
		write(image, "OS", (width - text_width("OS", 1)) // 2, top + 39, 1, white)
	end)
	for _, state in ipairs({"closed", "open"}) do
		screen_texture("bc_phone_lock_" .. state .. suffix, width, height, function(image)
			padlock(image, width // 2 - 10, height // 2 - 13, state == "open")
		end)
	end
end

-- The loading bar fills in 16 frames, then stays invisible.
local bar = canvas(24, 640)
for frame = 0, 15 do
	local y = frame * 2
	fill(bar, 0, y, 23, y + 1, {49, 69, 95, 255})
	fill(bar, 0, y, frame * 23 // 15, y + 1, {0, 188, 212, 255})
end
save(bar, "mods/player/bc_phone/textures/bc_phone_bar.png")

-- The web browser icon: a globe.
local globe = canvas(32, 32)
for y = 0, 31 do
	for x = 0, 31 do
		local dx, dy = x - 15.5, y - 15.5
		local distance = dx * dx + dy * dy
		if distance <= 240 then
			local line = distance > 190 or math.abs(dx) < 1 or math.abs(dy) < 1
				or math.abs(dy) >= 7 and math.abs(dy) < 8
				or math.abs(dx * dx / 49 + dy * dy / 240 - 1) < 0.22
			put(globe, x, y, line and white[1] or {30, 136, 229, 255})
		end
	end
end
save(globe, "mods/player/bc_phone/textures/bc_phone_app_web.png")

-- Shutters close, then a line and a dot fade away.
local off = canvas(32, 58 * 8)
for frame = 0, 7 do
	local y = frame * 58
	local shut = math.min(29, frame * 8 + 5)
	fill(off, 0, y, 31, y + shut - 1, black)
	fill(off, 0, y + 58 - shut, 31, y + 57, black)
	if frame == 4 then fill(off, 2, y + 29, 29, y + 29, white[1]) end
	if frame == 5 then fill(off, 14, y + 29, 17, y + 29, white[1]) end
end
save(off, "mods/player/bc_phone/textures/bc_phone_off_wide.png")
local framed = canvas(64, 116 * 8)
for y = 0, framed.height - 1 do
	for x = 0, framed.width - 1 do
		put(framed, x, y, off.pixels[y // 2 * off.width + x // 2 + 1])
	end
end
keep_to_screen(framed)
save(framed, "mods/player/bc_phone/textures/bc_phone_off.png")

-- The glass of the slopes is a plain veil, tinted by each colour.
local veil = canvas(32, 32)
fill(veil, 0, 0, 31, 31, {255, 255, 255, 137})
save(veil, "mods/base/bc_color/textures/whiteglass.png")
