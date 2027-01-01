-- Coloured torches: one craftitem per colour, placed as a floor/ceiling or wall node.

local function torch_nodes(id, description, hex)
	local tint = "^[colorize:#" .. hex .. ":70"
	local hand = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"
	local icon = "torch.png" .. tint

	local function register(kind, mesh, selection, extra)
		core.register_node("bc_abritorch:" .. kind .. "_" .. id, {
			description = description .. " Torch",
			inventory_image = icon,
			wield_image = hand,
			wield_scale = {x = 1, y = 1, z = 0.5},
			drawtype = "mesh",
			mesh = mesh,
			tiles = {{
				name = "abritorch_torch_on_floor_animated_white.png" .. tint,
				backface_culling = false,
				animation = {type = "vertical_frames", aspect_w = 16, aspect_h = 16, length = 3.3},
			}},
			paramtype = "light",
			paramtype2 = "wallmounted",
			sunlight_propagates = true,
			walkable = false,
			use_texture_alpha = "clip",
			light_source = 13,
			groups = {choppy = 2, dig_immediate = 3, flammable = 1,
				not_in_creative_inventory = 1, attached_node = 1, torch = 1},
			selection_box = selection,
			drop = "bc_abritorch:torch_" .. id,
		})
	end

	register("floor", "torch_floor.obj", {
		type = "wallmounted",
		wall_top = {-1/16, -2/16, -1/16, 1/16, 0.5, 1/16},
		wall_bottom = {-1/16, -0.5, -1/16, 1/16, 2/16, 1/16},
	})
	register("wall", "torch_wall.obj", {
		type = "wallmounted",
		wall_top = {-0.1, -0.1, -0.1, 0.1, 0.5, 0.1},
		wall_bottom = {-0.1, -0.5, -0.1, 0.1, 0.1, 0.1},
		wall_side = {-0.5, -0.3, -0.1, -0.2, 0.3, 0.1},
	})

	core.register_craftitem("bc_abritorch:torch_" .. id, {
		description = description .. " Torch",
		inventory_image = icon,
		wield_image = hand,
		wield_scale = {x = 1, y = 1, z = 0.5},
		liquids_pointable = false,
		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then
				return itemstack
			end
			local dir = vector.subtract(pointed_thing.under, pointed_thing.above)
			local kind = core.dir_to_wallmounted(dir) <= 1 and "floor_" or "wall_"
			local placed = ItemStack(itemstack)
			placed:set_name("bc_abritorch:" .. kind .. id)
			local result = core.item_place(placed, placer, pointed_thing)
			if result:get_count() < placed:get_count() then
				itemstack:take_item()
			end
			return itemstack
		end,
	})
end

for _, color in ipairs(source_list) do
	torch_nodes(color[1], color[2], color[3])
end
