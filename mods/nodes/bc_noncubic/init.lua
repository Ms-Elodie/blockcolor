-- Non-cubic blocks: slopes, rounded blocks and pipe-like elements, built from
-- stacks of thin boxes, one set per colour.

noncubic = {}

local FULL = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5}

-- Boxes for i = first..last, taken from fn(i).
local function stack(first, last, fn)
	local boxes = {}
	for i = first, last do
		boxes[#boxes + 1] = fn(i)
	end
	return boxes
end

-- Half-width of a circle of radius 0.5 at height t (-0.5..0.5).
local function chord(t)
	return math.sqrt(0.25 - t * t)
end

-- A staircase with `n` steps; fn(lo, hi, i) gives the box for the step whose
-- range along the climbing axis is lo..hi (both relative to the node).
local function stairs(n, fn)
	return stack(0, n - 1, function(i)
		return fn(i / n - 0.5, (i + 1) / n - 0.5, i)
	end)
end

-- Footprints of the pipe elements: {x1, z1, x2, z2}
local straight = {{-0.3, -0.5, 0.3, 0.5}}
local bend = {{-0.3, -0.5, 0.3, 0.3}, {-0.5, -0.3, -0.3, 0.3}}
local tee = {{-0.3, -0.5, 0.3, 0.3}, {-0.5, -0.3, -0.3, 0.3}, {0.3, -0.3, 0.5, 0.3}}
local cross = {{0.3, -0.3, 0.5, 0.3}, {-0.3, -0.5, 0.3, 0.5}, {-0.5, -0.3, -0.3, 0.3}}
local tip = {{-0.3, -0.3, 0.3, 0.5}}

local function steps_inner(n)
	local boxes = {}
	for i = 0, n - 1 do
		local lo, hi = -0.5 + i / n, -0.5 + (i + 1) / n
		boxes[#boxes + 1] = {lo, -0.5, -0.5, 0.5, hi, 0.5}
		if i < n - 1 then
			boxes[#boxes + 1] = {-0.5, -0.5, hi, 0.5, hi, 0.5}
		end
	end
	return boxes
end

local function steps_inner_down(n)
	local boxes = {}
	for i = 0, n - 1 do
		local lo, hi = -0.5 + i / n, -0.5 + (i + 1) / n
		boxes[#boxes + 1] = {0.5 - (i + 1) / n, lo, -0.5, 0.5, hi, 0.5}
		boxes[#boxes + 1] = {-0.5, lo, 0.5 - (i + 1) / n, 0.5, hi, 0.5}
	end
	return boxes
end

local shapes = {
	{id = "slope", desc = "Slope", boxes = stairs(16, function(lo, hi)
		return {-0.5, lo, lo, 0.5, hi, 0.5}
	end)},
	{id = "slope_lying", desc = "Slope Lying", boxes = stairs(16, function(lo, hi)
		return {lo, -0.5, lo, hi, 0.5, 0.5}
	end)},
	{id = "slope_upsdown", desc = "Slope Upside Down", boxes = stairs(16, function(lo, hi)
		return {-0.5, lo, -hi, 0.5, hi, 0.5}
	end)},
	{id = "slope_edge", desc = "Slope Edge", boxes = stairs(16, function(lo, hi)
		return {lo, -0.5, lo, 0.5, hi, 0.5}
	end)},
	{id = "slope_inner_edge", desc = "Slope Inner Edge", boxes = steps_inner(20)},
	{id = "slope_upsdown_edge", desc = "Slope Upside Down Edge", boxes = stairs(16, function(lo, hi)
		return {-hi, lo, -hi, 0.5, hi, 0.5}
	end)},
	{id = "slope_upsdown_inner_edge", desc = "Slope Upside Down Inner Edge",
		boxes = steps_inner_down(20)},
	{id = "pyramid", desc = "Pyramid", select = {-0.5, -0.5, -0.5, 0.5, 0, 0.5},
		boxes = stack(0, 7, function(i)
			local lo = -0.5 + i / 16
			return {lo, lo, lo, -lo, lo + 1 / 8, -lo}
		end)},
	{id = "spike", desc = "Spike", boxes = stack(0, 15, function(i)
		local lo = -0.5 + i / 32
		return {lo, lo, lo, -lo, -0.5 + (i + 1) / 16, -lo}
	end)},
	{id = "onecurvededge", desc = "One Curved Edge Block", boxes = stack(15, 31, function(i)
		return {-0.5, -0.5, -chord(i / 32 - 0.5), 0.5, (i + 1) / 32 - 0.5, 0.5}
	end)},
	{id = "twocurvededge", desc = "Two Curved Edge Block", boxes = stack(15, 31, function(i)
		local c = chord(i / 32 - 0.5)
		return {-c, -0.5, -c, 0.5, (i + 1) / 32 - 0.5, 0.5}
	end)},
	{id = "cylinder", desc = "Cylinder", boxes = stack(1, 15, function(i)
		local c = chord(i / 16 - 0.5)
		return {i / 16 - 0.5, -0.5, -c, (i + 1) / 16 - 0.5, 0.5, c}
	end)},
	{id = "cylinder_horizontal", desc = "Cylinder Horizontal", boxes = stack(1, 15, function(i)
		local c = chord(i / 16 - 0.5)
		return {-0.5, i / 16 - 0.5, -c, 0.5, (i + 1) / 16 - 0.5, c}
	end)},
	{id = "cylinder_sphere", desc = "Sphere", boxes = stack(1, 15, function(i)
		local c = chord(i / 16 - 0.5)
		return {-c, i / 16 - 0.5, -c, c, (i + 1) / 16 - 0.5, c}
	end)},
}

for _, element in ipairs({
	{"straight", "Straight", straight}, {"edge", "Edge", bend}, {"t", "T", tee},
	{"cross", "Cross", cross}, {"end", "End", tip},
}) do
	for _, double in ipairs({false, true}) do
		local boxes = {}
		for _, f in ipairs(element[3]) do
			boxes[#boxes + 1] = {f[1], -0.5, f[2], f[3], double and 0.5 or 0, f[4]}
		end
		shapes[#shapes + 1] = {
			id = "element_" .. element[1] .. (double and "_double" or ""),
			desc = "Element " .. element[2] .. (double and " Double" or ""),
			boxes = boxes, select = boxes,
		}
	end
end

for _, color in ipairs(source_list) do
	for _, shape in ipairs(shapes) do
		core.register_node("bc_noncubic:" .. shape.id .. "_" .. color[1], {
			description = color[2] .. " " .. shape.desc,
			drawtype = "nodebox",
			tiles = {"color_" .. color[1] .. ".png"},
			paramtype = "light",
			paramtype2 = "facedir",
			walkable = true,
			selection_box = {type = "fixed", fixed = shape.select or FULL},
			node_box = {type = "fixed", fixed = shape.boxes},
			groups = {snappy = 2, choppy = 2, oddly_breakable_by_hand = 2},
		})
	end
end
