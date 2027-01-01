-- Coloured slopes and rounded blocks, in opaque and glass variants.

local function box(fixed)
	return {type = "fixed", fixed = fixed}
end

-- Staircase of thin boxes approximating a ramp that is `length` nodes long
-- and rises one node, with its high end at z = 0.5.
local function ramp_box(steps, length)
	local fixed = {}
	for i = 0, steps - 1 do
		fixed[#fixed + 1] = {
			-0.5, -0.5 + i / steps, 0.5 - length + i * length / steps,
			0.5, -0.5 + (i + 1) / steps, 0.5,
		}
	end
	return box(fixed)
end

local ramp = ramp_box(4, 1)
local long_ramp = ramp_box(8, 2)

local corner = box({
	{-0.5, -0.5, -0.5, 0.5, -0.25, 0.5},
	{-0.5, -0.25, -0.25, 0.25, 0, 0.5},
	{-0.5, 0, 0, 0, 0.25, 0.5},
	{-0.5, 0.25, 0.25, -0.25, 0.5, 0.5},
})

local cone = box({
	{-0.5, -0.5, -0.5, 0.5, -0.25, 0.5},
	{-0.375, -0.25, -0.375, 0.375, 0, 0.375},
	{-0.25, 0, -0.25, 0.25, 0.25, 0.25},
	{-0.125, 0.25, -0.125, 0.125, 0.5, 0.125},
})

local shapes = {
	{id = "edge", desc = "edge", mesh = "slope_edge.obj", icon = "edge.png",
		groups = {cracky = 3, oddly_breakable_by_hand = 2}, sounds = bc_core.sound_stone},
	{id = "edgecorner", desc = "edge", mesh = "slope_edgecorner.obj", icon = "edgecorner.png",
		groups = {cracky = 3, oddly_breakable_by_hand = 2}, sounds = bc_core.sound_stone},
	{id = "slope", desc = "slope", mesh = "slope_slope.obj", icon = "triangle.png",
		box = ramp, sounds = bc_core.sound},
	{id = "ocorner", desc = "slope (outer corner)", mesh = "slope_ocorner.obj", icon = "cornera.png",
		box = corner, sounds = bc_core.sound_wood},
	{id = "icorner", desc = "slope (inner corner)", mesh = "slope_icorner.obj", icon = "cornerb.png",
		box = corner, sounds = bc_core.sound},
	{id = "slopelong", desc = "long slope", mesh = "slope_long.obj", icon = "long.png",
		box = long_ramp, sounds = bc_core.sound},
	{id = "cylinder", desc = "cylinder", mesh = "slope_cylinder.obj", icon = "cylinder.png",
		sounds = bc_core.sound},
	{id = "cone", desc = "cone", mesh = "slope_cone.obj", icon = "cone.png",
		groups = {snappy = 2, cracky = 3, oddly_breakable_by_hand = 2},
		box = cone, sounds = bc_core.sound},
	{id = "sphere", desc = "sphere", mesh = "slope_sphere.obj", icon = "sphere.png",
		groups = {snappy = 2, cracky = 3, oddly_breakable_by_hand = 2},
		sounds = bc_core.sound, no_rotate = true},
}

local default_groups = {snappy = 2, choppy = 2, oddly_breakable_by_hand = 2}

for _, color in ipairs(source_list) do
	local tint = "^[colorize:#" .. color[3] .. ":70"

	for _, shape in ipairs(shapes) do
		for _, glass in ipairs({false, true}) do
			local def = {
				description = color[2] .. " " .. shape.desc .. (glass and " (glass)" or ""),
				wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
				wield_scale = {x = 1, y = 1, z = 0.5},
				inventory_image = shape.icon .. tint,
				drawtype = "mesh",
				mesh = shape.mesh,
				tiles = {(glass and "whiteglass.png" or "color_white.png") .. tint},
				paramtype = "light",
				paramtype2 = "facedir",
				groups = shape.groups or default_groups,
				sounds = glass and bc_core.sound_glass() or shape.sounds(),
				collision_box = shape.box,
				selection_box = shape.box,
			}
			if not shape.no_rotate then
				def.on_place = core.rotate_node
			end
			if glass then
				def.use_texture_alpha = "clip"
				def.sunlight_propagates = true
			end

			local name = "bc_slopes:" .. shape.id .. (glass and "_glass_" or "_") .. color[1]
			core.register_node(name, def)
		end
	end
end
