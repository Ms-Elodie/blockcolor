-- Coloured furniture in the palette colours: fridge, bench, wardrobe, desk
-- and computer. Each is a mesh that turns to face the player.

local tall_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 1.5, 0.5}}
local wide_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 1.5, 0.5, 0.5}}
local bench_box = {
	type = "fixed",
	fixed = {
		{-0.5, -0.5, -0.25, 1.5, 0, 0.5},
		{-0.5, -0.5, 0.45, 1.5, 0.5, 0.5},
	},
}

-- {name, description, mesh, box, sounds}; the computer keeps its mesh box.
local pieces = {
	{"frigo", "frigo", "bc_fridge.obj", tall_box, bc_core.sound_wood()},
	{"bench", "bench", "bc_bench.obj", bench_box, bc_core.sound_wood()},
	{"armoire", "armoire", "bc_wardrobe.obj", tall_box, bc_core.sound_wood()},
	{"desk", "Desk", "bc_desk.obj", wide_box, bc_core.sound_stone()},
	{"computer", "Computer", "bc_computer.obj", nil, bc_core.sound_stone()},
}

for _, entry in ipairs(source_list) do
	local color, colour = entry[1], entry[3]
	local wield_image = "color_handwhite.png^(color_handwhite2.png^[colorize:#"
		.. colour .. ":70)"

	for _, piece in ipairs(pieces) do
		local use
		local groups = {cracky = 3, oddly_breakable_by_hand = 2}
		if piece[1] == "bench" then
			groups.seat = 1
			use = function(pos, node, clicker, stack)
				return bc_core.player_interact_seat(clicker, stack, pos, node)
			end
		elseif piece[1] == "computer" then
			use = function(pos, _, clicker, stack)
				if clicker and clicker:is_player() and inventory_plus
						and inventory_plus.open_computer then
					inventory_plus.open_computer(clicker, blockcolor_city
						and blockcolor_city.public_service_at
						and blockcolor_city.public_service_at(pos))
				end
				return stack
			end
		end

		core.register_node("bc_home_furniture:" .. piece[1] .. color, {
			on_rightclick = use,
			description = piece[2] .. color,
			drawtype = "mesh",
			mesh = piece[3],
			tiles = bc_core.furniture_tiles(color),
			wield_image = wield_image,
			wield_scale = {x = 1, y = 1, z = 0.5},
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			collision_box = piece[4],
			selection_box = piece[4],
			groups = groups,
			sounds = piece[5],
			on_place = core.rotate_node,
		})
	end
end
