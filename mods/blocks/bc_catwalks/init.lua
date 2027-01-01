-- Industrial catwalk pieces: a railed staircase, a hatch and a wall ladder.

local modname = core.get_current_modname()
local T = 0.03 -- plate thickness
local R = 0.04 -- rail and post section

local function box(x1, y1, z1, x2, y2, z2)
	return {x1, y1, z1, x2, y2, z2}
end

local function stair_boxes()
	local boxes = {
		box(-0.5, -0.5, -0.5, 0.5, -0.5 + T, 0), -- lower tread
		box(-0.5, 0, 0, 0.5, T, 0.5), -- upper tread
	}
	for _, x in ipairs({-0.5, 0.5 - R}) do
		-- handrail rising by half a node across the node, in ten slices
		for i = 0, 9 do
			local y = 0.4 + 0.05 * i
			boxes[#boxes + 1] = box(x, y, -0.5 + 0.1 * i, x + R, y + R, -0.4 + 0.1 * i)
		end
		-- posts under the rail
		boxes[#boxes + 1] = box(x, -0.5, -0.5, x + R, 0.4, -0.5 + R)
		boxes[#boxes + 1] = box(x, 0, 0.5 - R, x + R, 0.85, 0.5)
		boxes[#boxes + 1] = box(x, T, 0.1, x + R, 0.62, 0.1 + R)
	end
	return boxes
end

-- The hatch frame is a square ring of plates around a lid.
local function hatch_boxes(open)
	local boxes = {
		box(-0.5, -0.5, -0.5, 0.5, -0.5 + T, -0.44),
		box(-0.5, -0.5, 0.44, 0.5, -0.5 + T, 0.5),
		box(-0.5, -0.5, -0.44, -0.44, -0.5 + T, 0.44),
		box(0.44, -0.5, -0.44, 0.5, -0.5 + T, 0.44),
	}
	if open then
		-- the lid stands upright on its far hinge
		boxes[#boxes + 1] = box(-0.44, -0.5 + T, 0.44 - T, 0.44, 0.44, 0.44)
	else
		boxes[#boxes + 1] = box(-0.44, -0.5, -0.44, 0.44, -0.5 + T, 0.44)
	end
	return boxes
end

local function ladder_boxes()
	local boxes = {
		box(-0.4, -0.5, 0.42, -0.34, 0.5, 0.5),
		box(0.34, -0.5, 0.42, 0.4, 0.5, 0.5),
	}
	for _, y in ipairs({-0.4, -0.1, 0.2}) do
		boxes[#boxes + 1] = box(-0.34, y, 0.44, 0.34, y + 0.06, 0.5)
	end
	return boxes
end

local models = {
	stair = stair_boxes(),
	trap1 = hatch_boxes(false),
	trap2 = hatch_boxes(true),
	ladder = ladder_boxes(),
}

for _, color in ipairs(source_list) do
	local id, description, hex = color[1], color[2], color[3]
	local tint = "^[colorize:#" .. hex .. ":70"

	local function register(kind, label, extra)
		local def = {
			description = description .. " " .. label,
			drawtype = "nodebox",
			paramtype = "light",
			paramtype2 = "facedir",
			groups = {cracky = 2},
			wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")",
			wield_scale = {x = 1, y = 1, z = 0.5},
			tiles = {"color_white.png" .. tint},
			node_box = {type = "fixed", fixed = models[kind]},
		}
		for k, v in pairs(extra) do
			def[k] = v
		end
		core.register_node(modname .. ":" .. kind .. id, def)
	end

	local function toggle(to)
		return function(pos, node)
			core.swap_node(pos, {name = modname .. ":" .. to .. id, param2 = node.param2})
		end
	end

	register("stair", "Stair", {inventory_image = "fbstair.png" .. tint})
	register("ladder", "Ladder", {climbable = true, inventory_image = "fbladder.png" .. tint})
	register("trap1", "Trapdoor", {
		inventory_image = "fbtrap.png" .. tint,
		on_rightclick = toggle("trap2"),
	})
	register("trap2", "Trapdoor 2", {
		inventory_image = "fbtrap.png" .. tint,
		groups = {cracky = 2, not_in_creative_inventory = 1},
		on_rightclick = toggle("trap1"),
		drop = modname .. ":trap1" .. id,
	})
end
