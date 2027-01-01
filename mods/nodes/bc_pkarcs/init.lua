-- Quarter-circle arcs built from thin boxes: an arch section, and its outer
-- and inner corner versions.

local function nb(n)
	return n / 16 - 0.5
end

-- Steps of the quarter circle in sixteenths of a node: {end of the step
-- along the width, lowest point of the step}.
local steps = {
	{1, 0}, {2, 4}, {3, 7}, {4, 8}, {5, 10},
	{6, 11}, {8, 12}, {9, 13}, {12, 14}, {16, 15},
}

local function arc_boxes()
	local fixed = {}
	local from = 0
	for _, s in ipairs(steps) do
		fixed[#fixed + 1] = {nb(from), nb(s[2]), nb(0), nb(s[1]), nb(16), nb(16)}
		from = s[1]
	end
	return fixed
end

local function outer_boxes()
	local fixed = {}
	for _, s in ipairs(steps) do
		fixed[#fixed + 1] = {nb(0), nb(s[2]), nb(16), nb(s[1]), nb(16), nb(16 - s[1])}
	end
	return fixed
end

local function inner_boxes()
	local fixed = {}
	for _, s in ipairs(steps) do
		local w, h = s[1], s[2]
		fixed[#fixed + 1] = {nb(0), nb(h), nb(16), nb(w), nb(16), nb(0)}
		if w < 16 then
			fixed[#fixed + 1] = {nb(0), nb(h), nb(16), nb(16), nb(16), nb(16 - w)}
		end
	end
	return fixed
end

-- Arcs are placed with their curve facing the player; on the underside of a
-- node they are flipped upside down.
local function on_place(itemstack, placer, pointed_thing)
	if pointed_thing.type ~= "node" then
		return itemstack
	end

	local under, above = pointed_thing.under, pointed_thing.above
	local param2 = 0

	local pos = placer:get_pos()
	if pos then
		param2 = core.dir_to_facedir(vector.subtract(under, pos))
	end

	if above.y - 1 == under.y then
		param2 = param2 + 20
		if param2 == 21 then
			param2 = 23
		elseif param2 == 23 then
			param2 = 21
		end
	end

	-- quarter turn within the same wall orientation
	local wall = math.floor(param2 / 4)
	local rot = (param2 % 4 + 1) % 4
	return core.item_place(itemstack, placer, pointed_thing, wall * 4 + rot)
end

local shapes = {
	{id = "arc", desc = "Arc", icon = "arc.png", boxes = arc_boxes()},
	{id = "outarc", desc = "Out Arc", icon = "arcout.png", boxes = outer_boxes()},
	{id = "inarc", desc = "In Arc", icon = "arcin.png", boxes = inner_boxes()},
}

for _, color in ipairs(source_list) do
	local tint = "^[colorize:#" .. color[3] .. ":70"

	for _, shape in ipairs(shapes) do
		core.register_node("bc_pkarcs:" .. color[1] .. "_" .. shape.id, {
			description = color[2] .. " " .. shape.desc,
			drawtype = "nodebox",
			paramtype = "light",
			paramtype2 = "facedir",
			node_box = {type = "fixed", fixed = shape.boxes},
			tiles = {"color_white.png" .. tint},
			is_ground_content = true,
			groups = {snappy = 2, choppy = 2, wool = 2},
			sounds = bc_core.sound(),
			wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
			wield_scale = {x = 1, y = 1, z = 0.5},
			inventory_image = shape.icon .. tint,
			on_place = on_place,
		})
	end
end
