-- Writes the two player and villager models with their animations.
-- usage, from this folder: lua build_character.lua
-- 5 units are about 1.9 nodes; the feet are at y = -2.5 and the face looks at +z.

-- The columns of bc_character_base.png and of its colour masks.
local COLORS = {skin = 0, top = 1, pants = 2, hair = 3, shoes = 4, eyes = 5,
	white = 6, mouth = 7}
local FPS = 30
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi

local function body_plan(female)
	local shoulder = female and 0.62 or 0.76
	local arm = female and 0.17 or 0.21
	local leg = female and 0.34 or 0.38
	-- {name, parent, pivot}
	local bones = {
		{"body", nil, {0, -0.45, 0}},
		{"torso", "body", {0, -0.25, 0}},
		{"head", "torso", {0, 1.1, 0}},
		{"arm_r", "torso", {shoulder + arm, 0.95, 0}},
		{"forearm_r", "arm_r", {shoulder + arm, 0.2, 0}},
		{"arm_l", "torso", {-shoulder - arm, 0.95, 0}},
		{"forearm_l", "arm_l", {-shoulder - arm, 0.2, 0}},
		{"leg_r", "body", {leg, -0.5, 0}},
		{"shin_r", "leg_r", {leg, -1.5, 0}},
		{"leg_l", "body", {-leg, -0.5, 0}},
		{"shin_l", "leg_l", {-leg, -1.5, 0}},
	}
	-- {bone, colour, x1, y1, z1, x2, y2, z2}
	local boxes = {}
	local function box(...) boxes[#boxes + 1] = {...} end

	if female then
		box("body", "pants", -0.66, -0.7, -0.44, 0.66, -0.2, 0.44)
		box("torso", "top", -0.5, -0.25, -0.33, 0.5, 0.35, 0.33)
		box("torso", "top", -0.62, 0.35, -0.38, 0.62, 1.1, 0.38)
		box("torso", "top", -0.5, 0.45, 0.38, 0.5, 0.8, 0.48)
	else
		box("body", "pants", -0.68, -0.68, -0.39, 0.68, -0.2, 0.39)
		box("torso", "top", -0.68, -0.25, -0.38, 0.68, 0.4, 0.38)
		box("torso", "top", -0.76, 0.4, -0.42, 0.76, 1.1, 0.42)
	end
	box("torso", "skin", -0.2, 1.1, -0.2, 0.2, 1.28, 0.2)

	for _, side in ipairs({{"_r", 1}, {"_l", -1}}) do
		local suffix, sign = side[1], side[2]
		local x = sign * (shoulder + arm)
		box("arm" .. suffix, "top", x - arm - 0.01, 0.55, -0.24, x + arm + 0.01, 1.08, 0.24)
		box("arm" .. suffix, "skin", x - arm, 0.2, -0.21, x + arm, 0.55, 0.21)
		box("forearm" .. suffix, "skin", x - arm, -0.55, -0.2, x + arm, 0.2, 0.2)
		box("forearm" .. suffix, "skin", x - arm - 0.02, -0.82, -0.23,
			x + arm + 0.02, -0.55, 0.23)

		local lx = sign * leg
		if female then -- a skirt over bare legs
			box("leg" .. suffix, "pants", lx - 0.33, -1.25, -0.41, lx + 0.33, -0.55, 0.41)
			box("leg" .. suffix, "skin", lx - 0.24, -1.5, -0.25, lx + 0.24, -1.25, 0.25)
			box("shin" .. suffix, "skin", lx - 0.23, -2.25, -0.24, lx + 0.23, -1.5, 0.24)
		else
			box("leg" .. suffix, "pants", lx - 0.31, -1.5, -0.32, lx + 0.31, -0.55, 0.32)
			box("shin" .. suffix, "pants", lx - 0.3, -2.22, -0.31, lx + 0.3, -1.5, 0.31)
		end
		box("shin" .. suffix, "shoes", lx - 0.31, -2.5, -0.32, lx + 0.31, -2.22, 0.45)
	end

	-- The head and its face.
	box("head", "skin", -0.6, 1.24, -0.55, 0.6, 2.36, 0.55)
	for _, sign in ipairs({-1, 1}) do
		local function face(color, x1, y1, x2, y2, depth)
			local a, b = sign * x1, sign * x2
			box("head", color, math.min(a, b), y1, 0.55, math.max(a, b), y2, depth)
		end
		face("white", 0.14, 1.76, 0.42, 1.96, 0.57)
		face("eyes", 0.17, 1.76, 0.32, 1.94, 0.59)
		face("hair", 0.13, 2.04, 0.43, 2.1, 0.58)
		if female then face("eyes", 0.4, 1.94, 0.48, 2.02, 0.58) end
	end
	box("head", female and "mouth" or "eyes", -0.18, 1.46, 0.55, 0.18, 1.53, 0.58)
	box("head", "skin", -0.07, 1.6, 0.55, 0.07, 1.76, 0.65)

	-- Hair.
	box("head", "hair", -0.66, 2.2, -0.61, 0.66, 2.48, 0.6)
	if female then
		box("head", "hair", -0.66, 1.0, -0.68, 0.66, 2.2, -0.5)
		box("head", "hair", -0.68, 1.3, -0.5, -0.58, 2.2, 0.2)
		box("head", "hair", 0.58, 1.3, -0.5, 0.68, 2.2, 0.2)
		box("head", "hair", -0.45, 0.6, -0.66, 0.45, 1.0, -0.48)
		box("head", "hair", -0.66, 2.1, 0.55, 0.15, 2.2, 0.62)
	else
		box("head", "hair", -0.64, 1.65, -0.61, 0.64, 2.2, -0.5)
		box("head", "hair", -0.64, 1.9, -0.5, -0.58, 2.2, 0.25)
		box("head", "hair", 0.58, 1.9, -0.5, 0.64, 2.2, 0.25)
		box("head", "hair", -0.3, 2.48, -0.1, 0.45, 2.6, 0.55)
	end
	return bones, boxes
end

-- Mayor Elodie has her own colours: a fixed texture with one column per colour.
local ELODIE = {
	{"skin", "#f6d3b8"}, {"top", "#e91e63"}, {"pants", "#eeeeee"}, {"hair", "#3a2721"},
	{"shoes", "#2e2e33"}, {"eyes", "#4a302b"}, {"white", "#ffffff"}, {"mouth", "#c4546a"},
	{"shine", "#6b4a3c"}, {"blush", "#ee9d9d"}, {"inner", "#e8a3ad"},
	{"petal", "#f7b8d4"}, {"lilac", "#c9b3f0"}, {"cream", "#fdf3f8"},
	{"leaf", "#4f8a45"}, {"ribbon", "#e91e63"},
}

-- The female body with cat ears and tail, a long braid on her left shoulder, a
-- swept fringe and hydrangeas in her hair.
local function elodie_plan()
	local bones, boxes = body_plan(true)
	local function box(...) boxes[#boxes + 1] = {...} end
	-- The plain face and hair are replaced.
	for i = #boxes, 1, -1 do
		if boxes[i][1] == "head" then table.remove(boxes, i) end
	end

	box("head", "skin", -0.6, 1.24, -0.55, 0.6, 2.36, 0.55)
	for _, sign in ipairs({-1, 1}) do
		local function face(color, x1, y1, x2, y2, depth)
			local a, b = sign * x1, sign * x2
			box("head", color, math.min(a, b), y1, 0.55, math.max(a, b), y2, depth)
		end
		face("white", 0.13, 1.72, 0.45, 1.96, 0.565)
		face("eyes", 0.18, 1.72, 0.37, 1.95, 0.58)
		face("hair", 0.12, 1.95, 0.46, 2.0, 0.59) -- lashes
		face("hair", 0.44, 1.98, 0.5, 2.05, 0.59)
		face("hair", 0.15, 2.09, 0.43, 2.12, 0.575) -- brows
		face("blush", 0.34, 1.55, 0.5, 1.63, 0.56)
		face("mouth", 0.12, 1.48, 0.18, 1.52, 0.58) -- the corners of the smile
	end
	box("head", "white", 0.28, 1.86, 0.55, 0.34, 1.92, 0.595)
	box("head", "white", -0.27, 1.86, 0.55, -0.21, 1.92, 0.595)
	box("head", "mouth", -0.12, 1.43, 0.55, 0.12, 1.49, 0.58)
	box("head", "skin", -0.05, 1.62, 0.55, 0.05, 1.72, 0.62)

	-- Hair, with the fringe swept from her right to her left side.
	box("head", "hair", -0.66, 2.24, -0.61, 0.66, 2.5, 0.61)
	box("head", "hair", -0.66, 1.3, -0.68, 0.66, 2.24, -0.5)
	box("head", "hair", -0.69, 1.3, -0.5, -0.58, 2.24, 0.25)
	box("head", "hair", 0.58, 1.3, -0.5, 0.69, 2.24, 0.25)
	box("head", "hair", 0.56, 1.75, 0.25, 0.68, 2.24, 0.6)
	box("head", "hair", -0.1, 2.16, 0.55, 0.6, 2.25, 0.64)
	box("head", "hair", -0.45, 2.04, 0.55, 0.12, 2.24, 0.65)
	box("head", "hair", -0.62, 1.84, 0.55, -0.34, 2.16, 0.66)
	box("head", "hair", -0.68, 1.45, 0.3, -0.52, 1.92, 0.65)
	box("head", "shine", -0.05, 2.5, -0.3, 0.12, 2.52, 0.5)
	box("head", "shine", -0.38, 2.19, 0.55, -0.1, 2.23, 0.66)

	-- The braid, from behind the left ear down to the front of the dress.
	local braid = {
		{"head", -0.62, 1.58, 0.0}, {"head", -0.64, 1.36, 0.16},
		{"torso", -0.56, 1.14, 0.34}, {"torso", -0.47, 0.92, 0.5},
		{"torso", -0.42, 0.7, 0.55}, {"torso", -0.38, 0.49, 0.55},
		{"torso", -0.35, 0.29, 0.48},
	}
	for i, knot in ipairs(braid) do
		local bone, x, y, z = table.unpack(knot)
		local twist = i % 2 == 0 and 0.06 or -0.06
		local r = 0.19 - i * 0.012
		box(bone, i % 2 == 0 and "shine" or "hair",
			x + twist - r, y - 0.12, z - r * 0.8, x + twist + r, y + 0.12, z + r * 0.8)
	end
	box("torso", "ribbon", -0.45, 0.09, 0.39, -0.25, 0.18, 0.57)
	box("torso", "hair", -0.42, -0.1, 0.42, -0.28, 0.09, 0.53)

	-- The cat tail leaves the back and curls up on the side without the braid.
	local tail = {
		{0, -0.5, -0.5}, {0.2, -0.68, -0.68}, {0.45, -0.8, -0.78}, {0.72, -0.78, -0.82},
		{0.97, -0.66, -0.82}, {1.17, -0.46, -0.8}, {1.3, -0.22, -0.78},
		{1.36, 0.04, -0.76}, {1.34, 0.29, -0.74}, {1.25, 0.5, -0.72},
	}
	for i, point in ipairs(tail) do
		local x, y, z = table.unpack(point)
		local r = i < #tail and 0.15 or 0.12
		box("body", i > #tail - 2 and "shine" or "hair",
			x - r, y - r, z - r, x + r, y + r, z + r)
	end

	-- Cat ears.
	for _, sign in ipairs({-1, 1}) do
		local function ear(color, x1, y1, x2, y2, z1, z2)
			local a, b = sign * x1, sign * x2
			box("head", color, math.min(a, b), y1, z1, math.max(a, b), y2, z2)
		end
		ear("hair", 0.16, 2.48, 0.64, 2.66, -0.12, 0.22)
		ear("hair", 0.26, 2.66, 0.64, 2.82, -0.1, 0.2)
		ear("hair", 0.38, 2.82, 0.62, 2.96, -0.08, 0.18)
		ear("hair", 0.48, 2.96, 0.6, 3.06, -0.06, 0.16)
		ear("inner", 0.28, 2.54, 0.52, 2.68, 0.2, 0.235)
		ear("inner", 0.37, 2.68, 0.53, 2.82, 0.18, 0.215)
		ear("inner", 0.45, 2.82, 0.54, 2.9, 0.16, 0.195)
	end

	-- Hydrangeas: small four petal flowers gathered in round bunches.
	local function flower(color, x, y, z)
		box("head", color, x - 0.13, y - 0.05, z - 0.05, x + 0.13, y + 0.05, z + 0.05)
		box("head", color, x - 0.05, y - 0.13, z - 0.045, x + 0.05, y + 0.13, z + 0.045)
		box("head", "shine", x - 0.03, y - 0.03, z + 0.05, x + 0.03, y + 0.03, z + 0.065)
	end
	local bunch = {
		{"petal", 0.66, 2.46, 0.32}, {"cream", 0.9, 2.32, 0.24},
		{"lilac", 0.74, 2.2, 0.46}, {"petal", 0.96, 2.08, 0.34},
		{"cream", 0.72, 1.96, 0.3}, {"lilac", 0.92, 2.5, 0.06},
		{"petal", 0.82, 1.8, 0.16}, {"lilac", 0.68, 2.62, 0.1},
		{"cream", 0.98, 1.86, -0.04}, {"petal", 0.84, 2.3, -0.16},
	}
	for _, sign in ipairs({-1, 1}) do
		box("head", "leaf", sign * 0.8 - 0.2, 1.66, 0.08, sign * 0.8 + 0.2, 1.8, 0.16)
		box("head", "leaf", sign * 1.02 - 0.1, 2.24, 0.0, sign * 1.02 + 0.1, 2.48, 0.06)
		for i, spot in ipairs(bunch) do
			-- The two sides are not quite alike.
			flower(spot[1], sign * spot[2], spot[3] + (sign < 0 and i % 3 * 0.03 or 0),
				spot[4] + i * 0.002)
		end
	end
	return bones, boxes
end

-- Poses are angles in degrees. A positive x raises a limb or a knee towards the
-- front, except for shins, where it folds the knee backwards.
local function sitting(pose)
	pose.body = {0, x = 0, y = -1.45, z = -0.1}
	pose.leg_r, pose.leg_l = {90}, {90}
	pose.shin_r, pose.shin_l = {90}, {90}
	return pose
end

local function walking(t, stride, lean)
	local s = sin(t * 2 * pi)
	return {
		body = {0, y = -0.45 + math.abs(cos(t * 2 * pi)) * stride / 500},
		torso = {-lean},
		leg_r = {stride * s}, leg_l = {-stride * s},
		shin_r = {math.max(0, -cos(t * 2 * pi)) * stride * 1.4},
		shin_l = {math.max(0, cos(t * 2 * pi)) * stride * 1.4},
		arm_r = {-stride * s}, arm_l = {stride * s},
		forearm_r = {lean * 5}, forearm_l = {lean * 5},
	}
end

local function striking(pose, t)
	pose.arm_r = {70 + 40 * sin(t * 2 * pi)}
	pose.forearm_r = {30 + 20 * cos(t * 2 * pi)}
	return pose
end

-- {name, frames, pose(progress)}; bc_core/player.lua uses the same order.
local ANIMATIONS = {
	{"stand", 60, function(t)
		local breath = sin(t * 2 * pi)
		return {
			head = {breath * 1.5},
			arm_r = {breath * 2, z = 4 + breath}, arm_l = {-breath * 2, z = -4 - breath},
			forearm_r = {6}, forearm_l = {6},
		}
	end},
	{"walk", 30, function(t) return walking(t, 32, 1) end},
	{"run", 20, function(t) return walking(t, 52, 9) end},
	{"mine", 20, function(t) return striking({torso = {-4}}, t) end},
	{"walk_mine", 30, function(t) return striking(walking(t, 32, 3), t) end},
	{"sit", 60, function(t)
		local breath = sin(t * 2 * pi)
		return sitting({
			head = {breath * 2},
			arm_r = {25}, arm_l = {25},
			forearm_r = {40 + breath * 2}, forearm_l = {40 - breath * 2},
		})
	end},
	{"lay", 60, function(t)
		return {
			body = {90, y = -2.05, z = 0},
			torso = {sin(t * 2 * pi) * 1.5},
			arm_r = {0, z = 8}, arm_l = {0, z = -8},
		}
	end},
	{"computer", 24, function(t)
		local tap = sin(t * 4 * pi)
		return sitting({
			torso = {-6}, head = {-8},
			arm_r = {35}, arm_l = {35},
			forearm_r = {55 + tap * 8}, forearm_l = {55 - tap * 8},
		})
	end},
	{"cook", 40, function(t)
		local a = t * 2 * pi
		return {
			torso = {-8}, head = {-15},
			arm_r = {45 + sin(a) * 10, z = -8 + cos(a) * 10},
			forearm_r = {50 + cos(a) * 12},
			arm_l = {35, z = 8}, forearm_l = {55},
		}
	end},
	{"wash", 30, function(t)
		local s = sin(t * 4 * pi)
		return {
			torso = {-12}, head = {-12},
			arm_r = {55 + s * 8, z = -14}, arm_l = {55 - s * 8, z = 14},
			forearm_r = {45 - s * 15}, forearm_l = {45 + s * 15},
		}
	end},
	{"eat", 40, function(t)
		local bite = (1 - cos(t * 2 * pi)) / 2
		return {
			head = {-bite * 8},
			arm_r = {20 + bite * 30, z = -bite * 14},
			forearm_r = {50 + bite * 75},
			arm_l = {20}, forearm_l = {60},
		}
	end},
	{"work", 30, function(t)
		local pose = striking({torso = {-10}, head = {-10}}, t)
		pose.arm_l, pose.forearm_l = {40}, {45}
		return pose
	end},
	{"jump", 20, function(t)
		local s = sin(t * pi)
		return {
			arm_r = {s * 20, z = 20 + s * 25}, arm_l = {s * 20, z = -20 - s * 25},
			leg_r = {20 + s * 20}, shin_r = {40 + s * 30},
			leg_l = {-8}, shin_l = {20},
		}
	end},
	{"dance_wave", 60, function(t)
		local hello = sin(t * 6 * pi)
		return {
			body = {0, x = 0, y = -0.45 - math.abs(sin(t * 2 * pi)) * 0.05, z = 0},
			head = {sin(t * 4 * pi) * 4},
			arm_r = {10, z = 145}, forearm_r = {0, z = hello * 30},
			arm_l = {0, z = -8}, forearm_l = {8},
		}
	end},
	{"dance_disco", 60, function(t)
		local k = (1 + math.max(-1, math.min(1, sin(t * 4 * pi) * 2))) / 2
		local bounce = math.abs(sin(t * 8 * pi))
		return {
			body = {0, x = (k - 0.5) * 0.2, y = -0.45 - bounce * 0.07, z = 0},
			head = {k * 8 - 4},
			arm_r = {35 - 35 * k, z = -35 + 180 * k},
			arm_l = {0, z = -38}, forearm_l = {10, z = 75},
			leg_r = {bounce * 8, z = 6}, shin_r = {bounce * 16},
			leg_l = {bounce * 8, z = -6}, shin_l = {bounce * 16},
		}
	end},
	{"dance_robot", 60, function(t)
		local step = math.floor(t * 8) % 4
		local arms = {{90, 0, 0, 90}, {0, 90, 90, 0}, {90, 90, 0, 0}, {0, 0, 90, 90}}
		local a = arms[step + 1]
		return {
			body = {0, x = (step % 2) * 0.12 - 0.06, y = -0.45, z = 0},
			torso = {step % 2 == 0 and -6 or 4}, head = {step % 2 == 0 and 10 or -10},
			arm_r = {a[1]}, forearm_r = {a[2]},
			arm_l = {a[3]}, forearm_l = {a[4]},
		}
	end},
	{"dance_sway", 60, function(t)
		local s = sin(t * 2 * pi)
		return {
			body = {0, x = s * 0.22, y = -0.45 - math.abs(s) * 0.06, z = 0},
			head = {cos(t * 4 * pi) * 5},
			arm_r = {0, z = 155 + s * 28}, arm_l = {0, z = -155 + s * 28},
			forearm_r = {10, z = s * 18}, forearm_l = {10, z = s * 18},
			leg_r = {math.max(0, s) * 18}, shin_r = {math.max(0, s) * 35},
			leg_l = {math.max(0, -s) * 18}, shin_l = {math.max(0, -s) * 35},
		}
	end},
	{"dance_windmill", 60, function(t)
		local bounce = math.abs(sin(t * 4 * pi))
		return {
			body = {0, x = 0, y = -0.45 - bounce * 0.12, z = 0},
			torso = {-bounce * 8},
			arm_r = {t * 360, z = 18}, arm_l = {t * 360 + 180, z = -18},
			leg_r = {bounce * 14, z = 8}, shin_r = {bounce * 28},
			leg_l = {bounce * 14, z = -8}, shin_l = {bounce * 28},
		}
	end},
	{"dance_kick", 60, function(t)
		local s = sin(t * 4 * pi)
		local right, left = math.max(0, s), math.max(0, -s)
		return {
			body = {0, x = 0, y = -0.45 + math.abs(s) * 0.05, z = 0},
			torso = {math.abs(s) * 8}, head = {-math.abs(s) * 8},
			arm_r = {0, z = 85}, arm_l = {0, z = -85},
			forearm_r = {20 + left * 40}, forearm_l = {20 + right * 40},
			leg_r = {right * 85}, leg_l = {left * 85},
		}
	end},
	{"dance_star", 60, function(t)
		local s = math.abs(sin(t * 3 * pi))
		return {
			body = {0, x = 0, y = -0.45 + s * 0.55, z = 0},
			head = {s * 8},
			arm_r = {0, z = 25 + s * 120}, arm_l = {0, z = -25 - s * 120},
			leg_r = {0, z = s * 28}, leg_l = {0, z = -s * 28},
		}
	end},
}

local function chunk(tag, data) return tag .. string.pack("<i4", #data) .. data end
local function floats(...)
	return string.pack("<" .. string.rep("f", select("#", ...)), ...)
end

-- B3D quaternions are w, x, y, z and turn the other way round in Luanti.
local function quaternion(x, z)
	local hx, hz = rad(x) / 2, rad(z) / 2
	return cos(hx) * cos(hz), sin(hx) * cos(hz), -sin(hx) * sin(hz), cos(hx) * sin(hz)
end

local function mesh(bones, boxes, colors, columns)
	local vertices, triangles, weights = {}, {}, {}
	for _, bone in ipairs(bones) do weights[bone[1]] = {} end
	local count = 0
	for _, b in ipairs(boxes) do
		local bone, color, x1, y1, z1, x2, y2, z2 = table.unpack(b)
		local u = (colors[color] + 0.5) / columns
		-- Corners of each face, clockwise seen from outside.
		for _, face in ipairs({
			{{0, 0, -1}, {x1, y1, z1}, {x1, y2, z1}, {x2, y2, z1}, {x2, y1, z1}},
			{{0, 0, 1}, {x2, y1, z2}, {x2, y2, z2}, {x1, y2, z2}, {x1, y1, z2}},
			{{-1, 0, 0}, {x1, y1, z2}, {x1, y2, z2}, {x1, y2, z1}, {x1, y1, z1}},
			{{1, 0, 0}, {x2, y1, z1}, {x2, y2, z1}, {x2, y2, z2}, {x2, y1, z2}},
			{{0, 1, 0}, {x1, y2, z1}, {x1, y2, z2}, {x2, y2, z2}, {x2, y2, z1}},
			{{0, -1, 0}, {x1, y1, z2}, {x1, y1, z1}, {x2, y1, z1}, {x2, y1, z2}},
		}) do
			local n = face[1]
			for corner = 2, 5 do
				local v = face[corner]
				vertices[#vertices + 1] = floats(v[1], v[2], v[3], n[1], n[2], n[3], u, 0.5)
				table.insert(weights[bone], string.pack("<i4f", count + corner - 2, 1))
			end
			triangles[#triangles + 1] = string.pack("<i4i4i4i4i4i4",
				count, count + 1, count + 2, count, count + 2, count + 3)
			count = count + 4
		end
	end
	local data = chunk("MESH", string.pack("<i4", -1)
		.. chunk("VRTS", string.pack("<i4i4i4", 1, 1, 2) .. table.concat(vertices))
		.. chunk("TRIS", string.pack("<i4", -1) .. table.concat(triangles)))
	return data, weights
end

local function build(bones, boxes, colors, columns)
	local mesh_chunk, weights = mesh(bones, boxes, colors, columns)
	local poses = {}
	for _, animation in ipairs(ANIMATIONS) do
		for frame = 0, animation[2] - 1 do
			poses[#poses + 1] = animation[3](frame / animation[2])
		end
	end

	local pivots, children = {}, {}
	for _, bone in ipairs(bones) do
		pivots[bone[1]] = bone[3]
		local parent = bone[2] or "root"
		children[parent] = children[parent] or {}
		table.insert(children[parent], bone[1])
	end

	local function node(name, position, content)
		return chunk("NODE", name .. "\0" .. floats(position[1], position[2], position[3],
			1, 1, 1, 1, 0, 0, 0) .. content)
	end

	local function bone_node(name, origin)
		local pivot = pivots[name]
		local position = {pivot[1] - origin[1], pivot[2] - origin[2], pivot[3] - origin[3]}
		-- The body also moves: it bobs, sits down and lies on the floor.
		local moves = name == "body"
		local keys = {string.pack("<i4", moves and 5 or 4)}
		for frame, pose in ipairs(poses) do
			local angles = pose[name] or {0}
			local x = angles[1]
			if name:find("^shin") then x = -x end
			keys[#keys + 1] = string.pack("<i4", frame) -- Luanti counts from 1 here
			if moves then
				keys[#keys + 1] = floats(angles.x or 0, angles.y or pivot[2], angles.z or 0)
			end
			keys[#keys + 1] = floats(quaternion(x, angles.z and not moves and angles.z or 0))
		end
		local content = chunk("BONE", table.concat(weights[name]))
			.. chunk("KEYS", table.concat(keys))
		for _, child in ipairs(children[name] or {}) do
			content = content .. bone_node(child, pivot)
		end
		return node(name, position, content)
	end

	local root = node("character", {0, 0, 0}, mesh_chunk
		.. bone_node("body", {0, 0, 0})
		.. chunk("ANIM", string.pack("<i4i4f", 0, #poses, FPS)))
	return chunk("BB3D", string.pack("<i4", 1) .. root)
end

local function save(path, data)
	local file = assert(io.open(path, "wb"))
	file:write(data)
	file:close()
end

for name, female in pairs({female = true, male = false}) do
	local bones, boxes = body_plan(female)
	save("bc_character_" .. name .. ".b3d", build(bones, boxes, COLORS, 8))
end

local elodie_colors = {}
for index, color in ipairs(ELODIE) do elodie_colors[color[1]] = index - 1 end
local bones, boxes = elodie_plan()
save("bc_character_elodie.b3d", build(bones, boxes, elodie_colors, #ELODIE))

-- The first person arm: the fist is at +y and the materials are the tiles of
-- the hand node, skin then sleeve.
local function hand(female)
	local w = female and 0.15 or 0.18
	local vertices, faces = {}, {skin = {}, sleeve = {}}
	local function box(material, x1, y1, z1, x2, y2, z2)
		for _, face in ipairs({
			{{x1, y1, z1}, {x1, y2, z1}, {x2, y2, z1}, {x2, y1, z1}},
			{{x2, y1, z2}, {x2, y2, z2}, {x1, y2, z2}, {x1, y1, z2}},
			{{x1, y1, z2}, {x1, y2, z2}, {x1, y2, z1}, {x1, y1, z1}},
			{{x2, y1, z1}, {x2, y2, z1}, {x2, y2, z2}, {x2, y1, z2}},
			{{x1, y2, z1}, {x1, y2, z2}, {x2, y2, z2}, {x2, y2, z1}},
			{{x1, y1, z2}, {x1, y1, z1}, {x2, y1, z1}, {x2, y1, z2}},
		}) do
			local indexes = {}
			for _, v in ipairs(face) do
				vertices[#vertices + 1] = ("v %.3f %.3f %.3f"):format(v[1], v[2], v[3])
				indexes[#indexes + 1] = #vertices .. "/1"
			end
			table.insert(faces[material], "f " .. table.concat(indexes, " "))
		end
	end
	box("sleeve", -w - 0.02, -0.75, -w - 0.02, w + 0.02, -0.2, w + 0.02)
	box("skin", -w, -0.2, -w, w, 0.5, w)
	box("skin", -w - 0.02, 0.5, -w - 0.02, w + 0.02, 0.78, w + 0.02)
	return "# Generated by build_character.lua\nvt 0.5 0.5\n"
		.. table.concat(vertices, "\n")
		.. "\ng skin\nusemtl skin\n" .. table.concat(faces.skin, "\n")
		.. "\ng sleeve\nusemtl sleeve\n" .. table.concat(faces.sleeve, "\n") .. "\n"
end

for name, female in pairs({female = true, male = false}) do
	local file = assert(io.open("bc_hand_" .. name .. ".obj", "wb"))
	file:write(hand(female))
	file:close()
end

-- The hand that holds a colour: white and grey pixels that the game multiplies
-- by the skin, sleeve and held colours. "." is transparent.
local HAND = {
	"....ss.ss.....",
	"....ss.ss.ss..",
	"....ss.ss.ss..",
	".ss.ss.ss.ss..",
	".ss.ss.ss.ss..",
	".sssssssssss..",
	".dsssppppsss..",
	"sdsssppppsss..",
	"ssdssppppsss..",
	".ssdsppppsss..",
	"..ssdsssssss..",
	"...sssssssss..",
	".....ssssssd..",
	".....CCCCCCC..",
	"....cccccccCC.",
	"....cccccccCC.",
	"....cccccccCC.",
	"....cccccccCC.",
	"....cccccccCC.",
	"....cccccccCC.",
}
local HAND_LAYERS = {
	skin = {s = 255, d = 215, p = 255},
	sleeve = {c = 255, C = 205},
	palm = {p = 255},
}

local function crc32(data)
	local crc = 0xffffffff
	for i = 1, #data do
		crc = crc ~ data:byte(i)
		for _ = 1, 8 do
			crc = (crc >> 1) ~ (0xedb88320 & -(crc & 1))
		end
	end
	return crc ~ 0xffffffff
end

-- An uncompressed RGBA png is enough for a few hundred pixels. Each row is a
-- string of RGBA pixels.
local function rgba_png(width, rows)
	local raw = {}
	for _, row in ipairs(rows) do
		raw[#raw + 1] = "\0" .. row
	end
	raw = table.concat(raw)
	local a, b = 1, 0
	for i = 1, #raw do
		a = (a + raw:byte(i)) % 65521
		b = (b + a) % 65521
	end
	local function part(tag, data)
		return string.pack(">I4", #data) .. tag .. data
			.. string.pack(">I4", crc32(tag .. data))
	end
	return "\137PNG\r\n\26\n"
		.. part("IHDR", string.pack(">I4I4BBBBB", width, #rows, 8, 6, 0, 0, 0))
		.. part("IDAT", "\120\1\1" .. string.pack("<I2I2", #raw, ~#raw & 0xffff)
			.. raw .. string.pack(">I4", b * 65536 + a))
		.. part("IEND", "")
end

local function png(rows, levels)
	local pixels = {}
	for index, row in ipairs(rows) do
		pixels[index] = row:gsub(".", function(pixel)
			local v = levels[pixel]
			return v and string.char(v, v, v, 255) or "\0\0\0\0"
		end)
	end
	return rgba_png(#rows[1], pixels)
end

for name, levels in pairs(HAND_LAYERS) do
	save("../textures/bc_hand_" .. name .. ".png", png(HAND, levels))
end

local strip = {}
for index, color in ipairs(ELODIE) do
	local r, g, b = color[2]:match("#(%x%x)(%x%x)(%x%x)")
	strip[index] = string.char(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), 255)
end
save("../textures/bc_character_elodie.png", rgba_png(#ELODIE, {table.concat(strip)}))

local start = 0
for _, animation in ipairs(ANIMATIONS) do
	print(("%s = {x = %d, y = %d}"):format(animation[1], start, start + animation[2] - 1))
	start = start + animation[2]
end
