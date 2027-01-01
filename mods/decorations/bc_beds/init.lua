-- Blockcolor beds: a two-node bed per palette color.
-- bc_beds:bed_bottom_<color> is the foot (the item), bc_beds:bed_top_<color> is the
-- head, placed one node ahead of the foot in its facing direction.

local FOOT_COLLISION = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}}
-- The foot is the only pointable part and covers both nodes.
local FOOT_SELECTION = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0.3125, 1.5}}

local function head_pos(pos, param2)
	return vector.add(pos, core.facedir_to_dir(param2))
end

local function is_buildable_to(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	return def ~= nil and def.buildable_to == true
end

local function is_protected(pos, player)
	local name = player and player:get_player_name() or ""
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return true
	end
	return false
end

for _, entry in ipairs(source_list) do
	local color, desc, html = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. html .. ":70"
	local bottom_name = "bc_beds:bed_bottom_" .. color
	local top_name = "bc_beds:bed_top_" .. color
	local wield = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"

	core.register_node(bottom_name, {
		description = desc .. " bed",
		drawtype = "mesh",
		mesh = "bc_bed_foot.obj",
		tiles = bc_core.furniture_tiles(color),
		inventory_image = "beds.png" .. tint,
		wield_image = wield,
		wield_scale = {x = 1, y = 1, z = 0.5},
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		stack_max = 1,
		groups = {snappy = 1, choppy = 2, oddly_breakable_by_hand = 2, flammable = 3},
		sounds = bc_core.sound_wood(),
		collision_box = FOOT_COLLISION,
		selection_box = FOOT_SELECTION,

		on_place = function(itemstack, placer, pointed_thing)
			if not placer or pointed_thing.type ~= "node" then
				return itemstack
			end
			local pos = pointed_thing.under
			if not is_buildable_to(pos) then
				pos = pointed_thing.above
			end
			local param2 = core.dir_to_facedir(placer:get_look_dir())
			local head = head_pos(pos, param2)
			-- Check the head first so a bed is never placed half-way.
			if not is_buildable_to(head) or is_protected(head, placer) then
				return itemstack
			end
			return core.item_place(itemstack, placer, pointed_thing)
		end,

		after_place_node = function(pos)
			local node = core.get_node(pos)
			local head = head_pos(pos, node.param2)
			if is_buildable_to(head) then
				core.set_node(head, {name = top_name, param2 = node.param2})
			else
				core.remove_node(pos)
				return true
			end
		end,

		on_destruct = function(pos)
			local param2 = core.get_node(pos).param2
			local head = head_pos(pos, param2)
			local other = core.get_node(head)
			if other.name == top_name and other.param2 == param2 then
				core.remove_node(head)
			end
		end,
	})

	core.register_node(top_name, {
		drawtype = "mesh",
		mesh = "bc_bed_head.obj",
		tiles = bc_core.furniture_tiles(color),
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		pointable = false,
		drop = "",
		groups = {snappy = 1, choppy = 2, oddly_breakable_by_hand = 2, flammable = 3,
			not_in_creative_inventory = 1},
		sounds = bc_core.sound_wood(),
		collision_box = FOOT_COLLISION,
	})

	core.register_alias("bc_beds:bed_" .. color, bottom_name)
end
