-- Draws the white menu and item icons into textures/, and the letter, number
-- and sign blocks into the Kids mods.
-- usage, from this folder: lua build_icons.lua
-- Coordinates go from 0 to 100, y downwards. Only greys are used, so the items
-- can be tinted with their colour.

local SIZE, SS = 256, 2
local N = SIZE * SS
local W, L, G, D = 255, 205, 160, 75 -- white, light, grey, dark
local CLEAR = -1

local canvas

local function paint(x0, y0, x1, y1, color, inside)
	local k = N / 100
	for py = math.max(0, math.floor(y0 * k)), math.min(N - 1, math.ceil(y1 * k)) do
		for px = math.max(0, math.floor(x0 * k)), math.min(N - 1, math.ceil(x1 * k)) do
			if inside((px + 0.5) / k, (py + 0.5) / k) then
				canvas[py * N + px + 1] = color
			end
		end
	end
end

local function rect(color, x0, y0, x1, y1, r)
	r = r or 2
	paint(x0, y0, x1, y1, color, function(x, y)
		if x < x0 or x > x1 or y < y0 or y > y1 then return false end
		local dx = math.max(x0 + r - x, 0, x - (x1 - r))
		local dy = math.max(y0 + r - y, 0, y - (y1 - r))
		return dx * dx + dy * dy <= r * r
	end)
end

local function ellipse(color, cx, cy, rx, ry)
	ry = ry or rx
	paint(cx - rx, cy - ry, cx + rx, cy + ry, color, function(x, y)
		return ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1
	end)
end

local function poly(color, ...)
	local p = {...}
	local x0, y0, x1, y1 = 100, 100, 0, 0
	for i = 1, #p, 2 do
		x0, x1 = math.min(x0, p[i]), math.max(x1, p[i])
		y0, y1 = math.min(y0, p[i + 1]), math.max(y1, p[i + 1])
	end
	paint(x0, y0, x1, y1, color, function(x, y)
		local odd, j = false, #p - 1
		for i = 1, #p, 2 do
			local ax, ay, bx, by = p[i], p[i + 1], p[j], p[j + 1]
			if (ay > y) ~= (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax then
				odd = not odd
			end
			j = i
		end
		return odd
	end)
end

local function line(color, ax, ay, bx, by, width)
	local h = width / 2
	local dx, dy = bx - ax, by - ay
	local length = dx * dx + dy * dy
	paint(math.min(ax, bx) - h, math.min(ay, by) - h,
		math.max(ax, bx) + h, math.max(ay, by) + h, color, function(x, y)
		local t = length > 0
			and math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / length)) or 0
		return (x - ax - t * dx) ^ 2 + (y - ay - t * dy) ^ 2 <= h * h
	end)
end

-- Part of a ring; angles in degrees, counted clockwise from the right.
local function ring(color, cx, cy, r0, r1, a0, a1)
	paint(cx - r1, cy - r1, cx + r1, cy + r1, color, function(x, y)
		local d = (x - cx) ^ 2 + (y - cy) ^ 2
		if d < r0 * r0 or d > r1 * r1 then return false end
		local a = math.deg(math.atan(y - cy, x - cx)) % 360
		return (a - a0) % 360 <= a1 - a0
	end)
end

local icons = {}

-- Blocks and shapes
local function cube(x, y, s)
	local d = s * 0.5
	poly(W, x, y - d, x + s * 0.87, y, x, y + d, x - s * 0.87, y)
	poly(L, x - s * 0.87, y + 1.5, x - 1, y + d + 1.5, x - 1, y + d + s, x - s * 0.87, y + s)
	poly(G, x + s * 0.87, y + 1.5, x + 1, y + d + 1.5, x + 1, y + d + s, x + s * 0.87, y + s)
end

icons.blocks = function() cube(50, 34, 40) end
icons.slabs = function()
	poly(W, 50, 36, 92, 56, 50, 76, 8, 56)
	poly(L, 8, 58, 49, 78, 49, 92, 8, 72)
	poly(G, 92, 58, 51, 78, 51, 92, 92, 72)
end
icons.slabtop = function()
	poly(W, 50, 8, 92, 28, 50, 48, 8, 28)
	poly(L, 8, 30, 49, 50, 49, 64, 8, 44)
	poly(G, 92, 30, 51, 50, 51, 64, 92, 44)
	for x = 14, 80, 16 do rect(G, x, 86, x + 8, 92) end
end
icons.stairs = function()
	poly(W, 8, 90, 8, 66, 36, 66, 36, 40, 64, 40, 64, 14, 92, 14, 92, 90)
	rect(G, 8, 66, 36, 71, 0)
	rect(G, 36, 40, 64, 45, 0)
	rect(G, 64, 14, 92, 19, 0)
end
icons.cylinder = function()
	rect(W, 22, 22, 78, 78, 0)
	rect(L, 58, 22, 78, 78, 0)
	ellipse(W, 50, 78, 28, 12)
	ellipse(G, 50, 22, 28, 12)
end
icons.cone = function()
	poly(W, 50, 8, 82, 78, 18, 78)
	ellipse(W, 50, 78, 32, 12)
	poly(L, 50, 8, 82, 78, 58, 88)
end
icons.sphere = function()
	ellipse(G, 50, 50, 42)
	ellipse(L, 46, 46, 36)
	ellipse(W, 40, 39, 24)
end
icons.triangle = function()
	poly(W, 8, 88, 92, 88, 8, 12)
	poly(L, 8, 88, 92, 88, 78, 76, 20, 76, 20, 23, 8, 12)
end
icons.long = function()
	poly(W, 6, 48, 94, 76, 94, 86, 6, 86)
	line(G, 8, 52, 92, 78, 6)
end
icons.noncubic = function()
	poly(W, 50, 6, 76, 46, 24, 46)
	ellipse(L, 27, 72, 21)
	rect(G, 54, 52, 94, 92, 6)
end

-- Arches, corners, pipes and edges
local function arch() ring(W, 92, 92, 52, 84, 180, 270) end
icons.arc = function() arch() ring(G, 92, 92, 52, 60, 180, 270) end
icons.arcin = function()
	arch()
	line(L, 88, 88, 68, 68, 8)
	poly(L, 58, 58, 80, 63, 63, 80)
end
icons.arcout = function()
	arch()
	line(L, 30, 30, 14, 14, 8)
	poly(L, 6, 6, 28, 11, 11, 28)
end
local function angle()
	poly(W, 12, 10, 42, 10, 42, 58, 90, 58, 90, 88, 12, 88)
end
icons.cornera = function()
	angle()
	rect(G, 12, 58, 42, 88, 0)
	rect(D, 20, 66, 34, 80, 3)
end
icons.cornerb = function()
	angle()
	rect(G, 42, 36, 64, 58, 0)
end
icons.corner = function()
	poly(W, 12, 88, 12, 12, 88, 88)
	line(G, 18, 82, 52, 48, 6)
end
icons.fullpipe = function()
	rect(W, 36, 10, 64, 90, 14)
	rect(L, 52, 14, 64, 86, 6)
	ellipse(G, 50, 20, 9, 5)
end
icons.fullpipeborder = function()
	rect(W, 36, 14, 64, 92, 12)
	rect(L, 52, 34, 64, 88, 5)
	rect(W, 8, 12, 92, 36, 12)
	ellipse(G, 18, 24, 5, 8)
	ellipse(G, 82, 24, 5, 8)
end
icons.edge = function()
	ring(W, 24, 84, 0, 64, 270, 360)
	poly(G, 24, 20, 12, 12, 12, 72, 24, 84)
	ring(L, 12, 72, 52, 60, 270, 360)
end
icons.edgecorner = function()
	ring(W, 14, 86, 0, 74, 270, 360)
	for _, a in ipairs({292, 315, 338}) do
		local r = math.rad(a)
		line(G, 14, 86, 14 + 70 * math.cos(r), 86 + 70 * math.sin(r), 3)
	end
	ring(G, 14, 86, 42, 46, 270, 360)
end

-- Building parts
icons.windows = function()
	rect(W, 10, 10, 90, 90, 8)
	for _, x in ipairs({20, 54}) do
		for _, y in ipairs({20, 54}) do
			rect(G, x, y, x + 26, y + 26)
			line(W, x + 4, y + 14, x + 14, y + 4, 4)
		end
	end
end
icons.doors = function()
	rect(G, 20, 6, 80, 94, 3)
	rect(W, 26, 12, 74, 94, 1)
	rect(L, 34, 20, 66, 46)
	rect(L, 34, 56, 66, 84)
	ellipse(D, 68, 52, 4)
end
icons.trapdoor = function()
	rect(W, 10, 10, 90, 90, 6)
	for y = 24, 70, 15 do rect(D, 22, y, 78, y + 7) end
end
icons.fence = function()
	for _, x in ipairs({10, 42, 74}) do
		poly(W, x, 24, x + 8, 12, x + 16, 24, x + 16, 90, x, 90)
	end
	rect(L, 6, 36, 94, 46)
	rect(L, 6, 64, 94, 74)
end
icons.carpets = function()
	poly(W, 26, 40, 94, 40, 74, 72, 6, 72)
	poly(G, 33, 46, 82, 46, 68, 66, 19, 66)
	poly(W, 40, 51, 71, 51, 62, 61, 31, 61)
	poly(L, 6, 74, 74, 74, 74, 80, 6, 80)
end
icons.lights = function()
	ellipse(W, 50, 40, 26)
	poly(W, 30, 52, 70, 52, 62, 70, 38, 70)
	for y = 72, 86, 7 do rect(L, 38, y, 62, y + 4) end
	line(G, 42, 68, 42, 42, 3)
	line(G, 58, 68, 58, 42, 3)
	line(G, 42, 42, 58, 42, 3)
end
icons.torch = function()
	poly(W, 50, 4, 66, 28, 60, 42, 40, 42, 34, 28)
	ellipse(W, 50, 30, 15, 14)
	ellipse(G, 50, 33, 6, 9)
	rect(L, 42, 46, 58, 94, 3)
	rect(G, 39, 44, 61, 54, 2)
end
icons.waters = function()
	poly(W, 50, 6, 76, 52, 24, 52)
	ellipse(W, 50, 64, 29)
	ring(G, 50, 64, 15, 22, 10, 100)
end
icons.signs = function()
	rect(L, 44, 56, 56, 94)
	rect(W, 8, 12, 92, 62, 6)
	for y = 22, 46, 12 do rect(G, 18, y, 82, y + 5) end
end
icons.flag = function()
	rect(L, 16, 8, 24, 94, 3)
	poly(W, 26, 12, 46, 8, 66, 18, 90, 14, 90, 52, 66, 56, 46, 46, 26, 50)
	ellipse(W, 20, 8, 6)
end

-- Furniture
icons.chair = function()
	rect(W, 22, 8, 34, 92)
	rect(W, 22, 8, 46, 20)
	rect(L, 34, 26, 44, 34)
	rect(W, 22, 48, 78, 60)
	rect(W, 66, 58, 78, 92)
	rect(G, 34, 70, 66, 75)
end
icons.sofas = function()
	rect(L, 20, 18, 80, 60, 14)
	rect(G, 49, 26, 51, 58)
	rect(W, 24, 54, 76, 70, 4)
	rect(W, 6, 40, 26, 80, 9)
	rect(W, 74, 40, 94, 80, 9)
	rect(L, 26, 70, 74, 80)
	rect(G, 14, 80, 22, 90)
	rect(G, 78, 80, 86, 90)
end
icons.table = function()
	rect(W, 6, 34, 94, 46, 4)
	rect(L, 14, 46, 24, 88)
	rect(L, 76, 46, 86, 88)
	ellipse(W, 50, 24, 12, 9)
	rect(W, 38, 24, 62, 34)
end
icons.desk = function()
	rect(W, 6, 32, 94, 44, 3)
	rect(L, 10, 44, 18, 90)
	rect(W, 56, 46, 90, 90)
	for _, y in ipairs({52, 67}) do
		rect(G, 61, y, 85, y + 11)
		rect(W, 68, y + 4, 78, y + 7)
	end
	line(L, 22, 30, 34, 12, 5)
	poly(W, 26, 8, 46, 12, 38, 24)
end
icons.computer = function()
	rect(W, 12, 10, 88, 66, 6)
	rect(G, 20, 18, 80, 58)
	line(W, 27, 38, 42, 24, 5)
	rect(L, 43, 66, 57, 76, 0)
	rect(W, 26, 74, 74, 82, 3)
	for x = 16, 74, 11 do rect(L, x, 87, x + 8, 93) end
end
icons.beds = function()
	rect(W, 6, 24, 16, 86)
	rect(W, 84, 44, 94, 86)
	ellipse(L, 29, 48, 14, 9)
	rect(W, 36, 42, 86, 66, 8)
	rect(L, 16, 58, 86, 70)
	rect(G, 36, 56, 86, 60, 0)
end
icons.bench = function()
	for _, y in ipairs({16, 32}) do rect(W, 8, y, 92, y + 11, 4) end
	rect(W, 4, 56, 96, 68, 4)
	rect(L, 20, 16, 28, 56)
	rect(L, 72, 16, 80, 56)
	rect(G, 14, 68, 24, 90)
	rect(G, 76, 68, 86, 90)
end
icons.armoire = function()
	rect(W, 20, 8, 80, 86, 5)
	rect(L, 26, 16, 48, 78)
	rect(L, 52, 16, 74, 78)
	rect(D, 42, 42, 46, 54)
	rect(D, 54, 42, 58, 54)
	rect(G, 24, 86, 32, 94)
	rect(G, 68, 86, 76, 94)
end
icons.frigo = function()
	rect(W, 24, 6, 76, 94, 8)
	rect(G, 24, 36, 76, 40, 0)
	rect(G, 32, 16, 37, 30)
	rect(G, 32, 46, 37, 68)
	ellipse(L, 60, 56, 5)
end

-- Nature
icons.flowers = function()
	line(L, 50, 44, 50, 94, 6)
	ellipse(L, 37, 74, 13, 6)
	ellipse(L, 63, 82, 13, 6)
	for a = 0, 4 do
		local r = math.rad(a * 72 - 90)
		ellipse(W, 50 + 18 * math.cos(r), 32 + 18 * math.sin(r), 13)
	end
	ellipse(G, 50, 32, 10)
end
icons.flowers2 = function()
	poly(L, 26, 66, 74, 66, 66, 94, 34, 94)
	rect(W, 22, 58, 78, 68, 3)
	for i, f in ipairs({{28, 36}, {50, 22}, {72, 36}}) do
		line(L, f[1], f[2], 50 + (i - 2) * 8, 58, 4)
		for a = 0, 3 do
			local r = math.rad(a * 90 + 45)
			ellipse(W, f[1] + 7 * math.cos(r), f[2] + 7 * math.sin(r), 8)
		end
		ellipse(G, f[1], f[2], 5)
	end
end
local function fir(x, base, s)
	rect(L, x - s * 0.08, base - s * 0.2, x + s * 0.08, base)
	for i = 0, 2 do
		local y, w = base - s * (0.16 + i * 0.24), s * (0.36 - i * 0.07)
		poly(i == 1 and L or W, x - w, y, x, y - s * 0.38, x + w, y)
	end
end
icons.smalltrees = function() fir(50, 90, 54) rect(G, 14, 90, 86, 94) end
icons.normaltrees = function()
	fir(34, 90, 78)
	fir(72, 90, 52)
	rect(G, 8, 90, 92, 94)
end
icons.bigtrees = function()
	fir(50, 90, 90)
	fir(20, 90, 54)
	fir(80, 90, 54)
	rect(G, 4, 90, 96, 94)
end
icons.mobs = function()
	ellipse(W, 50, 68, 23, 19)
	ellipse(W, 34, 76, 14)
	ellipse(W, 66, 76, 14)
	ellipse(W, 16, 46, 10, 13)
	ellipse(W, 36, 24, 11, 14)
	ellipse(W, 64, 24, 11, 14)
	ellipse(W, 84, 46, 10, 13)
end

-- Factory and castle
icons.fbtrap = function()
	rect(W, 20, 36, 80, 92, 4)
	rect(G, 32, 48, 68, 80)
	poly(W, 20, 34, 36, 8, 92, 8, 76, 34)
	for x = 42, 68, 13 do line(G, x, 14, x - 8, 28, 4) end
end
icons.fbstair = function()
	line(W, 14, 92, 56, 8, 7)
	line(W, 44, 92, 86, 8, 7)
	for i = 0, 3 do
		local x, y = 20 + i * 10, 80 - i * 20
		poly(L, x, y, x + 30, y, x + 38, y - 7, x + 8, y - 7)
	end
end
icons.fbladder = function()
	rect(W, 20, 6, 30, 94, 3)
	rect(W, 70, 6, 80, 94, 3)
	for y = 16, 78, 20 do rect(L, 30, y, 70, y + 8, 0) end
end
icons.cgherse = function()
	rect(W, 8, 8, 92, 20, 3)
	for x = 16, 76, 20 do
		rect(W, x, 14, x + 8, 80, 0)
		poly(W, x, 80, x + 8, 80, x + 4, 94)
	end
	for y = 34, 62, 24 do rect(L, 8, y, 92, y + 7, 2) end
end
icons.cgborder = function()
	rect(W, 8, 34, 92, 92, 0)
	for x = 8, 74, 22 do rect(W, x, 12, x + 17, 36) end
	for row, y in ipairs({52, 72}) do
		rect(G, 8, y, 92, y + 3, 0)
		for x = 14 + row * 12, 86, 28 do rect(G, x, y - 16, x + 3, y, 0) end
	end
end
icons.cgdoor = function()
	ellipse(W, 50, 46, 38)
	rect(W, 12, 46, 88, 94, 0)
	ellipse(G, 50, 46, 29)
	rect(G, 21, 46, 79, 94, 0)
	for x = 34, 66, 16 do rect(D, x - 1.5, 19, x + 1.5, 94, 0) end
	rect(W, 21, 56, 79, 61, 0)
	rect(W, 21, 78, 79, 83, 0)
	ellipse(W, 58, 70, 4)
end
local function shield()
	rect(W, 14, 8, 86, 50, 6)
	ellipse(W, 50, 50, 36, 44)
end
icons.invcross = function()
	shield()
	rect(D, 44, 8, 56, 94, 0)
	rect(D, 14, 36, 86, 48, 0)
end
icons.invslash = function() shield() line(D, 76, 18, 26, 74, 14) end
icons.invchevron = function()
	shield()
	line(D, 18, 30, 50, 58, 12)
	line(D, 82, 30, 50, 58, 12)
end
icons.beaconon = function()
	rect(L, 42, 4, 58, 40)
	line(L, 24, 14, 34, 28, 5)
	line(L, 76, 14, 66, 28, 5)
	rect(W, 24, 40, 76, 92, 6)
	rect(G, 36, 52, 64, 80)
	ellipse(W, 50, 66, 8)
end
icons.beaconoff = function()
	rect(W, 24, 40, 76, 92, 6)
	rect(G, 36, 52, 64, 80)
	rect(D, 42, 62, 58, 70)
end

-- Vehicles
local function wheel(x, y)
	ellipse(D, x, y, 12)
	ellipse(W, x, y, 5)
end
icons.cars = function()
	poly(W, 22, 46, 34, 24, 68, 24, 80, 46)
	rect(W, 6, 44, 94, 72, 10)
	poly(G, 31, 43, 39, 30, 48, 30, 48, 43)
	poly(G, 54, 30, 64, 30, 71, 43, 54, 43)
	ellipse(L, 90, 56, 3, 6)
	wheel(28, 72)
	wheel(72, 72)
end
icons.cart = function()
	poly(W, 10, 26, 90, 26, 80, 66, 20, 66)
	rect(L, 6, 20, 94, 30, 3)
	rect(G, 26, 40, 74, 46)
	wheel(30, 74)
	wheel(70, 74)
	rect(L, 4, 86, 96, 91)
end
icons.airboat_airboat_inv = function()
	ring(W, 24, 38, 19, 24, 0, 360)
	line(L, 24, 22, 24, 54, 7)
	ellipse(L, 24, 38, 6)
	rect(L, 40, 40, 62, 64, 4)
	poly(W, 8, 62, 94, 62, 84, 80, 16, 80)
	for x = 8, 80, 18 do line(G, x, 90, x + 10, 90, 4) end
end
icons.hovercraft_inv = function()
	ellipse(G, 50, 70, 44, 17)
	ellipse(W, 50, 62, 40, 15)
	rect(L, 32, 36, 60, 62, 9)
	rect(G, 38, 42, 54, 52)
	ring(W, 74, 36, 9, 14, 0, 360)
	line(L, 74, 45, 74, 60, 5)
end
icons.hotair_inv = function()
	ellipse(W, 50, 34, 31, 29)
	poly(W, 26, 52, 74, 52, 58, 70, 42, 70)
	ellipse(L, 50, 34, 13, 29)
	line(G, 42, 70, 42, 80, 3)
	line(G, 58, 70, 58, 80, 3)
	rect(W, 38, 78, 62, 94, 4)
end
icons.spaceship_spaceship_inv = function()
	poly(W, 50, 4, 66, 30, 66, 70, 34, 70, 34, 30)
	poly(L, 34, 48, 12, 78, 34, 72)
	poly(L, 66, 48, 88, 78, 66, 72)
	ellipse(G, 50, 36, 9)
	rect(G, 40, 70, 60, 77)
	poly(W, 42, 79, 58, 79, 50, 96)
end
icons.surfboard = function()
	ellipse(W, 50, 46, 45, 14)
	line(G, 14, 46, 86, 46, 4)
	for x = 14, 70, 24 do ring(L, x + 8, 66, 9, 14, 30, 150) end
end

-- Tools
icons.trampo = function()
	rect(W, 8, 64, 92, 74, 4)
	line(L, 18, 74, 12, 92, 6)
	line(L, 82, 74, 88, 92, 6)
	rect(W, 45, 26, 55, 54, 1)
	poly(W, 30, 30, 50, 6, 70, 30)
end
icons.protect = function()
	ring(L, 50, 36, 17, 27, 180, 360)
	rect(L, 23, 36, 33, 48, 0)
	rect(L, 67, 36, 77, 48, 0)
	rect(W, 16, 46, 84, 92, 10)
	ellipse(D, 50, 64, 8)
	rect(D, 46, 64, 54, 80)
end
icons.rotate = function()
	ring(W, 50, 54, 24, 38, 300, 570)
	poly(W, 52, 4, 80, 22, 52, 40)
end
icons.rotate2 = function()
	ring(L, 50, 54, 24, 38, 330, 600)
	poly(L, 48, 4, 20, 22, 48, 40)
end
icons.time = function()
	ellipse(W, 50, 50, 43)
	for a = 0, 11 do
		local r = math.rad(a * 30)
		ellipse(G, 50 + 34 * math.cos(r), 50 + 34 * math.sin(r), a % 3 == 0 and 4 or 2)
	end
	line(D, 50, 50, 50, 24, 7)
	line(D, 50, 50, 68, 58, 7)
	ellipse(D, 50, 50, 6)
end

-- Spray drawings, tinted with the colour of the can.
icons.bc_spray_heart = function()
	ellipse(W, 30, 34, 23)
	ellipse(W, 70, 34, 23)
	poly(W, 9, 44, 30, 32, 50, 30, 70, 32, 91, 44, 50, 92)
	line(L, 20, 30, 28, 20, 7)
end
icons.bc_spray_star = function()
	local points = {}
	for i = 0, 9 do
		local a, r = math.rad(i * 36 - 90), i % 2 == 0 and 48 or 21
		points[#points + 1] = 50 + r * math.cos(a)
		points[#points + 1] = 53 + r * math.sin(a)
	end
	poly(W, table.unpack(points))
end
icons.bc_spray_paw = function()
	ellipse(W, 50, 68, 27, 23)
	ellipse(W, 16, 47, 11, 14)
	ellipse(W, 37, 22, 12, 16)
	ellipse(W, 63, 22, 12, 16)
	ellipse(W, 84, 47, 11, 14)
end
icons.bc_spray_smiley = function()
	ellipse(W, 50, 50, 45)
	ellipse(CLEAR, 34, 38, 6, 10)
	ellipse(CLEAR, 66, 38, 6, 10)
	ring(CLEAR, 50, 48, 22, 30, 25, 155)
end
icons.bc_spray_flower = function()
	for a = 0, 5 do
		local r = math.rad(a * 60)
		ellipse(W, 50 + 28 * math.cos(r), 50 + 28 * math.sin(r), 19)
	end
	ellipse(G, 50, 50, 16)
end
icons.bc_spray_bolt = function()
	poly(W, 56, 3, 16, 56, 43, 56, 34, 97, 84, 38, 55, 38, 70, 3)
end
icons.bc_spray_sun = function()
	ellipse(W, 50, 50, 24)
	for a = 0, 7 do
		local r = math.rad(a * 45)
		line(W, 50 + 33 * math.cos(r), 50 + 33 * math.sin(r),
			50 + 46 * math.cos(r), 50 + 46 * math.sin(r), 9)
	end
end
icons.bc_spray_moon = function()
	ellipse(W, 50, 50, 44)
	ellipse(CLEAR, 70, 36, 36)
end
icons.bc_spray_crown = function()
	poly(W, 8, 76, 8, 28, 29, 50, 50, 18, 71, 50, 92, 28, 92, 76)
	rect(W, 8, 80, 92, 90, 3)
	for _, x in ipairs({8, 50, 92}) do ellipse(W, x, x == 50 and 16 or 26, 7) end
end
icons.bc_spray_house = function()
	poly(W, 50, 6, 96, 48, 4, 48)
	rect(W, 17, 46, 83, 94, 2)
	rect(CLEAR, 42, 64, 58, 94, 3)
end
icons.bc_spray_cat = function()
	ellipse(W, 50, 58, 40, 34)
	poly(W, 13, 50, 15, 8, 46, 28)
	poly(W, 87, 50, 85, 8, 54, 28)
	ellipse(CLEAR, 35, 52, 6, 9)
	ellipse(CLEAR, 65, 52, 6, 9)
	poly(CLEAR, 44, 66, 56, 66, 50, 73)
end
icons.bc_spray_fish = function()
	ellipse(W, 41, 50, 36, 26)
	poly(W, 66, 50, 95, 24, 95, 76)
	ellipse(CLEAR, 23, 43, 5)
end
icons.bc_spray_butterfly = function()
	ellipse(W, 28, 34, 23, 24)
	ellipse(W, 72, 34, 23, 24)
	ellipse(W, 32, 70, 18)
	ellipse(W, 68, 70, 18)
	rect(G, 45, 24, 55, 88, 5)
	line(G, 48, 26, 36, 8, 5)
	line(G, 52, 26, 64, 8, 5)
end
icons.bc_spray_note = function()
	ellipse(W, 27, 76, 17, 13)
	ellipse(W, 72, 66, 17, 13)
	line(W, 41, 76, 41, 24, 8)
	line(W, 86, 66, 86, 14, 8)
	poly(W, 37, 18, 90, 6, 90, 24, 37, 36)
end
icons.bc_spray_tree = function()
	rect(G, 42, 62, 58, 95, 3)
	ellipse(W, 50, 28, 25)
	ellipse(W, 29, 48, 23)
	ellipse(W, 71, 48, 23)
	ellipse(W, 50, 52, 24)
end
icons.bc_spray_rocket = function()
	ellipse(W, 50, 46, 21, 43)
	poly(W, 32, 54, 12, 84, 36, 74)
	poly(W, 68, 54, 88, 84, 64, 74)
	ellipse(CLEAR, 50, 36, 10)
	poly(G, 41, 90, 59, 90, 50, 99)
end
icons.bc_spraycan = function()
	rect(L, 26, 30, 68, 96, 8)
	rect(G, 32, 18, 62, 32, 6)
	rect(D, 40, 8, 54, 20, 2)
	ellipse(W, 76, 10, 4)
	ellipse(W, 86, 4, 3)
	ellipse(W, 88, 18, 3)
end
icons.bc_spraycap = function()
	rect(W, 26, 44, 68, 80, 0)
end

-- A small deflate with fixed codes: enough for flat drawings.
local function deflate(data, stride, step)
	local out, bits, count = {"\x78\x01"}, 0, 0
	local function put(value, n)
		bits, count = bits | (value << count), count + n
		while count >= 8 do
			out[#out + 1] = string.char(bits & 255)
			bits, count = bits >> 8, count - 8
		end
	end
	local function huffman(code, n)
		local reversed = 0
		for i = 0, n - 1 do reversed = reversed | (((code >> i) & 1) << (n - 1 - i)) end
		put(reversed, n)
	end
	local function symbol(s)
		if s < 144 then huffman(48 + s, 8)
		elseif s < 256 then huffman(400 + s - 144, 9)
		elseif s < 280 then huffman(s - 256, 7)
		else huffman(192 + s - 280, 8) end
	end
	local function coded(value, first, extras)
		local index, base = 1, first
		while index < #extras and value >= base + (1 << extras[index]) do
			base, index = base + (1 << extras[index]), index + 1
		end
		return index - 1, value - base, extras[index]
	end
	local lengths = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
		3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5}
	local distances = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
		7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13}
	put(1, 1)
	put(1, 2)
	local i = 1
	while i <= #data do
		local best, distance = 0, 0
		for _, d in ipairs({step or 2, stride}) do
			local n = 0
			if i > d then
				while n < 257 and i + n <= #data and data:byte(i + n) == data:byte(i + n - d) do
					n = n + 1
				end
			end
			if n > best then best, distance = n, d end
		end
		if best >= 3 then
			local code, rest, extra = coded(best, 3, lengths)
			symbol(257 + code)
			put(rest, extra)
			code, rest, extra = coded(distance, 1, distances)
			huffman(code, 5)
			put(rest, extra)
			i = i + best
		else
			symbol(data:byte(i))
			i = i + 1
		end
	end
	symbol(256)
	put(0, 7)
	local a, b = 1, 0
	for j = 1, #data do
		a = (a + data:byte(j)) % 65521
		b = (b + a) % 65521
	end
	out[#out + 1] = string.pack(">I4", b * 65536 + a)
	return table.concat(out)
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

local function save(name, folder)
	local rows = {}
	for y = 0, SIZE - 1 do
		local row = {"\0"}
		for x = 0, SIZE - 1 do
			local grey, covered = 0, 0
			for sy = 0, SS - 1 do
				for sx = 0, SS - 1 do
					local v = canvas[(y * SS + sy) * N + x * SS + sx + 1]
					if v ~= CLEAR then grey, covered = grey + v, covered + 1 end
				end
			end
			row[#row + 1] = string.char(covered > 0 and grey // covered or 255,
				255 * covered // (SS * SS))
		end
		rows[#rows + 1] = table.concat(row)
	end
	local file = assert(io.open((folder or "textures") .. "/" .. name .. ".png", "wb"))
	file:write("\137PNG\r\n\26\n",
		chunk("IHDR", string.pack(">I4I4BBBBB", SIZE, SIZE, 8, 4, 0, 0, 0)),
		chunk("IDAT", deflate(table.concat(rows), SIZE * 2 + 1)), chunk("IEND", ""))
	file:close()
end

local function blank()
	canvas = {}
	for i = 1, N * N do canvas[i] = CLEAR end
end

for name, draw in pairs(icons) do
	blank()
	draw()
	save(name)
end

-- Letter, number and sign blocks: rounded strokes on a white tile.
SIZE = 128
N = SIZE * SS

-- Points of an ellipse arc; degrees go clockwise from the right.
local function arc(cx, cy, rx, ry, a0, a1)
	local points, steps = {}, math.ceil(math.abs(a1 - a0) / 8)
	for i = 0, steps do
		local a = math.rad(a0 + (a1 - a0) * i / steps)
		points[#points + 1] = cx + rx * math.cos(a)
		points[#points + 1] = cy + ry * math.sin(a)
	end
	return points
end

local function join(...)
	local points = {}
	for _, part in ipairs({...}) do
		for _, value in ipairs(part) do points[#points + 1] = value end
	end
	return points
end

local round = arc(50, 50, 22, 28, 0, 360)
local stem = {32, 22, 32, 78}
local bowl = join({32, 22}, arc(50, 37, 18, 15, 270, 450), {32, 52})

local letters = {
	a = {{30, 78, 50, 22, 70, 78}, {38, 58, 62, 58}},
	b = {stem, join({32, 22}, arc(50, 35, 16, 13, 270, 450), {32, 48}),
		join({32, 48}, arc(51, 63, 18, 15, 270, 450), {32, 78})},
	c = {arc(53, 50, 22, 28, 45, 315)},
	d = {stem, join({32, 22}, arc(42, 50, 28, 28, 270, 450), {32, 78})},
	e = {{68, 22, 32, 22, 32, 78, 68, 78}, {32, 50, 60, 50}},
	f = {{68, 22, 32, 22, 32, 78}, {32, 50, 60, 50}},
	g = {join({56, 52, 74, 52}, arc(52, 50, 22, 28, 4, 315))},
	h = {stem, {68, 22, 68, 78}, {32, 50, 68, 50}},
	i = {{50, 22, 50, 78}, {38, 22, 62, 22}, {38, 78, 62, 78}},
	j = {join({64, 22}, arc(48, 62, 16, 16, 0, 170)), {50, 22, 72, 22}},
	k = {stem, {68, 22, 32, 54}, {46, 42, 70, 78}},
	l = {{34, 22, 34, 78, 68, 78}},
	m = {{27, 78, 27, 22, 50, 56, 73, 22, 73, 78}},
	n = {{30, 78, 30, 22, 70, 78, 70, 22}},
	o = {round},
	p = {stem, bowl},
	q = {round, {56, 62, 74, 82}},
	r = {stem, bowl, {48, 52, 70, 78}},
	s = {join(arc(50, 36, 18, 14, 335, 90), arc(50, 64, 19, 14, 270, 515))},
	t = {{28, 22, 72, 22}, {50, 22, 50, 78}},
	u = {join({31, 22}, arc(50, 58, 19, 20, 180, 0), {69, 22})},
	v = {{28, 22, 50, 78, 72, 22}},
	w = {{23, 22, 36, 78, 50, 38, 64, 78, 77, 22}},
	x = {{30, 22, 70, 78}, {70, 22, 30, 78}},
	y = {{30, 22, 50, 50, 70, 22}, {50, 50, 50, 78}},
	z = {{31, 22, 69, 22, 31, 78, 69, 78}},
}

local maths = {
	["0"] = {arc(50, 50, 18, 28, 0, 360)},
	["1"] = {{38, 34, 52, 22, 52, 78}, {38, 78, 66, 78}},
	["2"] = {join(arc(50, 38, 18, 16, 180, 390), {31, 78, 70, 78})},
	["3"] = {join(arc(48, 36, 18, 14, 210, 450), arc(48, 64, 20, 14, 270, 510))},
	["4"] = {{60, 78, 60, 22, 28, 62, 74, 62}},
	["5"] = {join({66, 22, 36, 22}, arc(49, 61, 19, 17, 230, 510))},
	["6"] = {arc(50, 61, 19, 17, 0, 360), arc(62, 61, 31, 39, 180, 270)},
	["7"] = {{30, 22, 70, 22, 42, 78}},
	["8"] = {arc(50, 36, 16, 14, 0, 360), arc(50, 64, 19, 14, 0, 360)},
	["9"] = {arc(50, 39, 19, 17, 0, 360), arc(38, 39, 31, 39, 0, 90)},
	diviser = {{66, 22, 34, 78}},
	egale = {{30, 40, 70, 40}, {30, 60, 70, 60}},
	inferieure = {{68, 26, 32, 50, 68, 74}},
	superieure = {{32, 26, 68, 50, 32, 74}},
	moins = {{30, 50, 70, 50}},
	multiplier = {{32, 32, 68, 68}, {68, 32, 32, 68}},
	plus = {{50, 28, 50, 72}, {28, 50, 72, 50}},
	virgule = {{52, 66, 52, 71, 44, 81}, {50, 66, 52, 66}},
}

for folder, glyphs in pairs({
	["../../learning/bc_letters/textures"] = letters,
	["../../learning/bc_maths/textures"] = maths,
}) do
	for name, strokes in pairs(glyphs) do
		blank()
		rect(L, 0, 0, 100, 100, 0)
		rect(W, 6, 6, 94, 94, 8)
		for _, p in ipairs(strokes) do
			for i = 1, #p - 3, 2 do
				line(30, p[i], p[i + 1], p[i + 2], p[i + 3], 11)
			end
		end
		save(name, folder)

		-- The same character without its tile, larger, for the spray cans.
		blank()
		for _, p in ipairs(strokes) do
			for i = 1, #p - 3, 2 do
				line(W, 50 + (p[i] - 50) * 1.4, 50 + (p[i + 1] - 50) * 1.4,
					50 + (p[i + 2] - 50) * 1.4, 50 + (p[i + 3] - 50) * 1.4, 15)
			end
		end
		save("bc_spray_" .. name)
	end
end

-- Coloured phone icons, on the same rounded square and white disc as the others.
SIZE = 128
N = SIZE * SS
local WHITE, NAVY, YELLOW, PINK = 0xFFFFFF, 0x1E3050, 0xFDD835, 0xE91E63

local phone_icons = {
	bc_phone_app_dances = {0x8E24AA, function()
		line(NAVY, 42, 36, 42, 66, 5)
		line(NAVY, 67, 30, 67, 60, 5)
		poly(NAVY, 40, 33, 69, 26, 69, 36, 40, 43)
		ellipse(NAVY, 35, 67, 9, 7)
		ellipse(PINK, 60, 61, 9, 7)
	end},
	bc_phone_app_piano = {0x3949AB, function()
		rect(NAVY, 24, 31, 76, 69, 5)
		for i = 0, 3 do
			rect(YELLOW - (i % 2) * (YELLOW - PINK), 28 + i * 11.5, 35, 37.5 + i * 11.5, 65, 1)
		end
		for i = 1, 3 do
			rect(NAVY, 24.5 + i * 11.5, 33, 31 + i * 11.5, 52, 1)
		end
	end},
	bc_phone_app_myhome = {0x43A047, function()
		poly(PINK, 25, 49, 50, 27, 75, 49)
		rect(NAVY, 32, 49, 68, 73, 2)
		rect(YELLOW, 44, 56, 56, 73, 1)
	end},
	bc_phone_app_sprays = {0xF4511E, function()
		rect(NAVY, 34, 40, 56, 75, 5)
		rect(NAVY, 39, 32, 51, 40, 2)
		rect(YELLOW, 34, 50, 56, 63, 0)
		ellipse(PINK, 62, 31, 4)
		ellipse(YELLOW, 70, 25, 4)
		ellipse(NAVY, 72, 37, 4)
	end},
}

-- The four category tabs of the home screen.
phone_icons.bc_phone_tab_1 = {0x00897B, function()
	rect(NAVY, 28, 44, 72, 68, 5)
	rect(NAVY, 42, 34, 58, 46, 3)
	rect(WHITE, 46, 40, 54, 46, 1)
	rect(YELLOW, 45, 52, 55, 61, 2)
end}
phone_icons.bc_phone_tab_2 = {0xEF6C00, function()
	rect(NAVY, 27, 50, 50, 72, 2)
	rect(PINK, 50, 50, 73, 72, 2)
	rect(YELLOW, 38.5, 28, 61.5, 50, 2)
end}
phone_icons.bc_phone_tab_3 = {0x43A047, function()
	poly(NAVY, 39, 30, 39, 70, 73, 50)
end}
phone_icons.bc_phone_tab_4 = {0x1E88E5, function()
	ellipse(NAVY, 50, 40, 10, 10)
	ellipse(NAVY, 50, 70, 19, 16)
end}

-- One icon for each game of the Games app.
phone_icons.bc_phone_game_snake = {0x43A047, function()
	line(NAVY, 30, 68, 50, 68, 10)
	line(NAVY, 50, 68, 50, 48, 10)
	line(NAVY, 50, 48, 66, 48, 10)
	line(NAVY, 66, 48, 66, 36, 10)
	ellipse(NAVY, 66, 33, 9, 9)
	ellipse(WHITE, 69, 30, 2.5)
	ellipse(PINK, 32, 40, 7)
end}
phone_icons.bc_phone_game_tetris = {0x8E24AA, function()
	local function block(color, x, y)
		rect(NAVY, x, y, x + 15, y + 15, 2)
		rect(color, x + 2.5, y + 2.5, x + 12.5, y + 12.5, 1)
	end
	block(YELLOW, 27, 56)
	block(YELLOW, 42, 56)
	block(YELLOW, 57, 56)
	block(YELLOW, 42, 41)
	block(PINK, 57, 26)
end}
phone_icons.bc_phone_game_glouton = {0xF9A825, function()
	ellipse(NAVY, 44, 50, 23, 23)
	ellipse(YELLOW, 44, 50, 19, 19)
	poly(WHITE, 44, 50, 72, 34, 72, 66)
	ellipse(NAVY, 44, 39, 4)
	ellipse(PINK, 66, 50, 4.5)
	ellipse(PINK, 78, 50, 4.5)
end}
phone_icons.bc_phone_game_memory = {0x1E88E5, function()
	rect(NAVY, 24, 30, 49, 70, 4)
	rect(NAVY, 52, 30, 77, 70, 4)
	rect(WHITE, 55, 33, 74, 67, 3)
	ellipse(PINK, 60.5, 47, 5)
	ellipse(PINK, 68.5, 47, 5)
	poly(PINK, 55.8, 49, 73.2, 49, 64.5, 60)
	ellipse(YELLOW, 36.5, 50, 7)
end}

for name, icon in pairs(phone_icons) do
	blank()
	rect(icon[1], 2, 2, 98, 98, 22)
	ellipse(WHITE, 50, 50, 36)
	icon[2]()
	local rows = {}
	for y = 0, SIZE - 1 do
		local row = {"\0"}
		for x = 0, SIZE - 1 do
			local r, g, b, covered = 0, 0, 0, 0
			for sy = 0, SS - 1 do
				for sx = 0, SS - 1 do
					local v = canvas[(y * SS + sy) * N + x * SS + sx + 1]
					if v ~= CLEAR then
						r, g, b, covered = r + (v >> 16), g + (v >> 8 & 255),
							b + (v & 255), covered + 1
					end
				end
			end
			local n = math.max(covered, 1)
			row[#row + 1] = string.char(r // n, g // n, b // n, 255 * covered // (SS * SS))
		end
		rows[#rows + 1] = table.concat(row)
	end
	local file = assert(io.open("textures/" .. name .. ".png", "wb"))
	file:write("\137PNG\r\n\26\n",
		chunk("IHDR", string.pack(">I4I4BBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)),
		chunk("IDAT", deflate(table.concat(rows), SIZE * 4 + 1, 4)), chunk("IEND", ""))
	file:close()
end
