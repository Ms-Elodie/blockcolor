-- Blockcolor stairs: a stair and a slab for each palette color.
-- Nodes are named bc_stairs:stair_<color> and bc_stairs:slab_<color>.

stairs = {}

local STAIR_BOX = {
	type = "fixed",
	fixed = {
		{-0.5, -0.5, -0.5, 0.5, 0, 0.5},
		{-0.5, 0, 0, 0.5, 0.5, 0.5},
	},
}

local SLAB_BOX = {
	type = "fixed",
	fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5},
}

local function is_protected(pos, player)
	local name = player and player:get_player_name() or ""
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return true
	end
	return false
end

local function consume(itemstack, placer)
	if not core.is_creative_enabled(placer and placer:get_player_name() or "") then
		itemstack:take_item()
	end
	return itemstack
end

-- True when the player pointed at the upper half of the target space,
-- or at the underside of the node above it.
local function wants_upside_down(placer, pointed_thing)
	local under, above = pointed_thing.under, pointed_thing.above
	if above.y < under.y then
		return true
	elseif above.y > under.y then
		return false
	end
	local face_pos = core.pointed_thing_to_face_pos(placer, pointed_thing)
	return face_pos.y - above.y > 0
end

local function place_oriented(itemstack, placer, pointed_thing, flip_param2)
	if pointed_thing.type ~= "node" or not placer then
		return itemstack
	end
	local above = pointed_thing.above
	if is_protected(above, placer) then
		return itemstack
	end

	local param2 = core.dir_to_facedir(placer:get_look_dir())
	if wants_upside_down(placer, pointed_thing) then
		param2 = flip_param2(param2)
	end
	local leftover = core.item_place_node(itemstack, placer, pointed_thing, param2)
	return leftover or itemstack
end

local function flip_stair(param2)
	-- Facedirs 20-23 point the node's top downwards; 21 and 23 are
	-- mirrored relative to the plain rotations.
	local flipped = param2 + 20
	if flipped == 21 then
		return 23
	elseif flipped == 23 then
		return 21
	end
	return flipped
end

function stairs.register_stair(subname, recipeitem, groups, images, description, sounds, html)
	groups = table.copy(groups or {})
	groups.stair = 1
	local node_name = "bc_stairs:stair_" .. subname
	core.register_node(":" .. node_name, {
		description = description,
		drawtype = "nodebox",
		tiles = images,
		inventory_image = "stairs.png^[colorize:#" .. html .. ":70",
		wield_image = "stairs.png^[colorize:#" .. html .. ":70",
		paramtype = "light",
		paramtype2 = "facedir",
		is_ground_content = false,
		groups = groups,
		sounds = sounds,
		node_box = STAIR_BOX,
		on_place = function(itemstack, placer, pointed_thing)
			return place_oriented(itemstack, placer, pointed_thing, flip_stair)
		end,
	})
	core.register_craft({
		output = node_name .. " 8",
		recipe = {
			{recipeitem, "", ""},
			{recipeitem, recipeitem, ""},
			{recipeitem, recipeitem, recipeitem},
		},
	})
end

function stairs.register_slab(subname, recipeitem, groups, images, description, sounds, html)
	groups = table.copy(groups or {})
	groups.slab = 1
	local node_name = "bc_stairs:slab_" .. subname
	core.register_node(":" .. node_name, {
		description = description,
		drawtype = "nodebox",
		tiles = images,
		inventory_image = "slabs.png^[colorize:#" .. html .. ":70",
		wield_image = "slabs.png^[colorize:#" .. html .. ":70",
		paramtype = "light",
		paramtype2 = "facedir",
		is_ground_content = false,
		groups = groups,
		sounds = sounds,
		node_box = SLAB_BOX,
		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" or not placer then
				return itemstack
			end
			local under = pointed_thing.under
			local under_node = core.get_node(under)
			local clicked_top = pointed_thing.above.y > under.y
			local clicked_bottom = pointed_thing.above.y < under.y
			-- A slab placed on the open half of the same slab makes a full block.
			if under_node.name == node_name
					and ((under_node.param2 == 0 and clicked_top)
						or (under_node.param2 == 20 and clicked_bottom)) then
				if is_protected(under, placer) then
					return itemstack
				end
				core.swap_node(under, {name = recipeitem})
				return consume(itemstack, placer)
			end
			return place_oriented(itemstack, placer, pointed_thing, function()
				return 20
			end)
		end,
	})
	core.register_craft({
		output = node_name .. " 6",
		recipe = {{recipeitem, recipeitem, recipeitem}},
	})
end

function stairs.register_stair_and_slab(subname, recipeitem, groups, images,
		desc_stair, desc_slab, sounds, html)
	stairs.register_stair(subname, recipeitem, groups, images, desc_stair, sounds, html)
	stairs.register_slab(subname, recipeitem, groups, images, desc_slab, sounds, html)
end

for _, entry in ipairs(source_list) do
	local name, desc, html = entry[1], entry[2], entry[3]
	stairs.register_stair_and_slab(
		name,
		"bc_color:" .. name,
		{choppy = 2, oddly_breakable_by_hand = 2, flammable = 2},
		{"color_white2.png^[colorize:#" .. html .. ":70"},
		desc .. " Stair",
		desc .. " Slab",
		bc_core.sound(),
		html
	)
	-- Upside-down variants from older versions of this mod.
	core.register_alias("bc_stairs:stair_" .. name .. "upside_down", "bc_stairs:stair_" .. name)
	core.register_alias("bc_stairs:slab_" .. name .. "upside_down", "bc_stairs:slab_" .. name)
end
