-- Coloured water: a source and a flowing node for each colour.

local function animated(texture, backface_culling)
	return {
		name = texture,
		backface_culling = backface_culling,
		animation = {type = "vertical_frames", aspect_w = 16, aspect_h = 16, length = 2.0},
	}
end

for _, entry in ipairs(source_list) do
	local name, description, hex = entry[1], entry[2], entry[3]
	local red, green, blue = entry[4], entry[5], entry[6]
	local source = "bc_water:" .. name .. "_water_source"
	local flowing = "bc_water:" .. name .. "_water_flowing"
	local tint = "^[colorize:#" .. hex .. ":70"

	-- What source and flowing water have in common.
	local function water(overrides)
		local definition = {
			use_texture_alpha = "blend",
			paramtype = "light",
			walkable = false,
			pointable = false,
			diggable = false,
			buildable_to = true,
			is_ground_content = false,
			drop = "",
			drowning = 1,
			inventory_image = "waters.png" .. tint,
			liquid_alternative_flowing = flowing,
			liquid_alternative_source = source,
			liquid_viscosity = 1,
			post_effect_color = {a = 50, r = red, g = green, b = blue},
			groups = {water = 3, liquid = 3, puts_out_fire = 1, cools_lava = 1},
			sounds = bc_core.sound_water(),
		}
		for key, value in pairs(overrides) do
			definition[key] = value
		end
		return definition
	end

	core.register_node(source, water({
		description = description .. " Water Source",
		drawtype = "liquid",
		tiles = {animated("color_white.png" .. tint)},
		special_tiles = {animated("color_white.png" .. tint, false)},
		wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#" .. hex .. ":70)",
		wield_scale = {x = 1, y = 1, z = 0.5},
		liquidtype = "source",
	}))

	core.register_node(flowing, water({
		description = description .. " Flowing Water",
		drawtype = "flowingliquid",
		tiles = {"color_white.png^[colorize:#" .. hex},
		special_tiles = {
			animated("color_white.png" .. tint, false),
			animated("color_white.png" .. tint, true),
		},
		paramtype2 = "flowingliquid",
		liquidtype = "flowing",
		groups = {water = 3, liquid = 3, puts_out_fire = 1, cools_lava = 1,
			not_in_creative_inventory = 1},
	}))
end
