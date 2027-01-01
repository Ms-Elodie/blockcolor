-- Blockcolor doors: colored doors, trapdoors and a fence gate.
--
-- A door is a closed node (<name>_a) and an open node (<name>_b), plus an
-- invisible "bc_doors:hidden" node above it, because the door model is two nodes
-- tall. Opening a door rotates it by a quarter turn.

doors = {}

local OPEN_GAIN = 0.3
local HEAR_DISTANCE = 10

local function play(sound, pos)
	if sound then
		core.sound_play(sound, {pos = pos, gain = OPEN_GAIN,
			max_hear_distance = HEAR_DISTANCE}, true)
	end
end

local function is_protected(pos, player)
	local name = player and player:get_player_name() or ""
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return true
	end
	return false
end

local function is_creative(player)
	return core.is_creative_enabled(player and player:get_player_name() or "")
end

-- Invisible upper half of every door.
core.register_node("bc_doors:hidden", {
	description = "Hidden Door Segment",
	drawtype = "airlike",
	paramtype = "light",
	paramtype2 = "facedir",
	sunlight_propagates = true,
	walkable = false,
	pointable = false,
	buildable_to = false,
	is_ground_content = false,
	drop = "",
	groups = {not_in_creative_inventory = 1},
	on_blast = function() end,
})

--
-- Opening and closing (doors and trapdoors)
--

-- Nodes that can be toggled carry `_toggle_to` (the node they become) and
-- `_is_open`; `_rotation` is the param2 offset applied when toggling.
local function set_open(pos, wanted_open, player)
	local node = core.get_node(pos)
	local def = core.registered_nodes[node.name]
	if not def or def._toggle_to == nil or def._is_open == wanted_open then
		return false
	end
	local param2 = (node.param2 + def._rotation) % 4
	core.swap_node(pos, {name = def._toggle_to, param2 = param2})
	play(wanted_open and def._sound_open or def._sound_close, pos)
	return true
end

function doors.get(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	if not def or def._toggle_to == nil then
		return nil
	end
	return {
		pos = pos,
		state = function(_)
			local current = core.registered_nodes[core.get_node(pos).name]
			return current ~= nil and current._is_open == true
		end,
		open = function(_, player)
			return set_open(pos, true, player)
		end,
		close = function(_, player)
			return set_open(pos, false, player)
		end,
		toggle = function(_, player)
			local current = core.registered_nodes[core.get_node(pos).name]
			return set_open(pos, not (current and current._is_open), player)
		end,
	}
end

local function toggle_on_rightclick(pos, node, clicker, itemstack)
	local door = doors.get(pos)
	if door then
		door:toggle(clicker)
	end
	return itemstack
end

--
-- Doors
--

local DOOR_BOX = {type = "fixed", fixed = {-1/2, -1/2, -1/2, 1/2, 3/2, -6/16}}

local function remove_hidden_above(pos)
	local above = vector.offset(pos, 0, 1, 0)
	if core.get_node(above).name == "bc_doors:hidden" then
		core.remove_node(above)
	end
end

function doors.register(name, def)
	local item_name = "bc_doors:" .. name
	local sound_open = def.sound_open
	local sound_close = def.sound_close

	local common = {
		drawtype = "mesh",
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		walkable = true,
		buildable_to = false,
		is_ground_content = false,
		use_texture_alpha = def.use_texture_alpha,
		drop = item_name,
		selection_box = DOOR_BOX,
		collision_box = DOOR_BOX,
		sounds = def.sounds,
		on_rightclick = toggle_on_rightclick,
		on_destruct = remove_hidden_above,
		on_blast = function() end,
		on_rotate = false,
		_sound_open = sound_open,
		_sound_close = sound_close,
	}

	local function node_def(closed)
		local result = table.copy(common)
		local tile = def.tiles[1]
		result.mesh = closed and "door_a.obj" or "door_b.obj"
		result.tiles = {tile}
		result.groups = table.copy(def.groups or {})
		result.groups.door = 1
		result.groups.not_in_creative_inventory = 1
		result.description = def.description
		result._toggle_to = item_name .. (closed and "_b" or "_a")
		result._is_open = not closed
		-- Opening turns the door three quarters, closing turns it back.
		result._rotation = closed and 3 or 1
		return result
	end

	core.register_node(":" .. item_name .. "_a", node_def(true))
	core.register_node(":" .. item_name .. "_b", node_def(false))

	core.register_craftitem(":" .. item_name, {
		description = def.description,
		inventory_image = def.inventory_image,
		wield_image = def.wield_image,
		wield_scale = def.wield_scale,
		groups = {door_item = 1},
		on_place = function(itemstack, placer, pointed_thing)
			if not placer or pointed_thing.type ~= "node" then
				return itemstack
			end
			local pos = pointed_thing.under
			local target = core.registered_nodes[core.get_node(pos).name]
			if not (target and target.buildable_to) then
				pos = pointed_thing.above
			end
			local top = vector.offset(pos, 0, 1, 0)
			for _, check in ipairs({pos, top}) do
				local node_def_at = core.registered_nodes[core.get_node(check).name]
				if not (node_def_at and node_def_at.buildable_to) then
					return itemstack
				end
				if is_protected(check, placer) then
					return itemstack
				end
			end

			local param2 = core.dir_to_facedir(placer:get_look_dir())
			core.set_node(pos, {name = item_name .. "_a", param2 = param2})
			core.set_node(top, {name = "bc_doors:hidden", param2 = param2})
			if not is_creative(placer) then
				itemstack:take_item()
			end
			return itemstack
		end,
	})

	core.register_craft({
		output = item_name,
		recipe = {
			{def.material, def.material},
			{def.material, def.material},
			{def.material, def.material},
		},
	})
end

--
-- Trapdoors
--

local TRAPDOOR_CLOSED = {type = "fixed", fixed = {-1/2, -1/2, -1/2, 1/2, -6/16, 1/2}}
local TRAPDOOR_OPEN = {type = "fixed", fixed = {-1/2, -1/2, 6/16, 1/2, 1/2, 1/2}}

function doors.register_trapdoor(name, def)
	local closed_name = name
	local open_name = name .. "_open"

	local function node_def(closed)
		local box = closed and TRAPDOOR_CLOSED or TRAPDOOR_OPEN
		local result = {
			description = def.description,
			drawtype = "nodebox",
			tiles = {def.tile_front, def.tile_front, def.tile_side},
			inventory_image = def.inventory_image,
			wield_image = def.wield_image,
			wield_scale = def.wield_scale,
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			is_ground_content = false,
			node_box = box,
			selection_box = box,
			collision_box = box,
			sounds = def.sounds,
			drop = closed_name,
			groups = table.copy(def.groups or {}),
			on_rightclick = toggle_on_rightclick,
			on_blast = function() end,
			_toggle_to = closed and open_name or closed_name,
			_is_open = not closed,
			_rotation = 0,
			_sound_open = "doors_door_open",
			_sound_close = "doors_door_close",
		}
		result.groups.door = 1
		if not closed then
			result.groups.not_in_creative_inventory = 1
		end
		return result
	end

	core.register_node(":" .. closed_name, node_def(true))
	core.register_node(":" .. open_name, node_def(false))

	core.register_craft({
		output = closed_name,
		recipe = {
			{def.material, def.material, def.material},
			{def.material, def.material, def.material},
		},
	})
end

--
-- Fence gate
--

local GATE_CLOSED_BOX = {type = "fixed", fixed = {-1/2, -1/2, -1/4, 1/2, 1/2, 1/4}}
local GATE_OPEN_COLLISION = {
	type = "fixed",
	fixed = {
		{-1/2, -1/2, -1/4, -3/8, 1/2, 1/4},
		{-1/2, -3/8, -1/2, -3/8, 3/8, 0},
	},
}

function doors.register_fencegate(name, def)
	local closed_name = name .. "_closed"
	local open_name = name .. "_open"

	local function node_def(closed)
		local result = {
			description = def.description,
			drawtype = "mesh",
			mesh = closed and "doors_fencegate_closed.obj" or "doors_fencegate_open.obj",
			tiles = {def.texture},
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			is_ground_content = false,
			drop = closed_name,
			connect_sides = {"left", "right"},
			groups = table.copy(def.groups or {}),
			sounds = def.sounds or bc_core.sound_wood(),
			selection_box = GATE_CLOSED_BOX,
			collision_box = closed and GATE_CLOSED_BOX or GATE_OPEN_COLLISION,
			on_rightclick = function(pos, node, _, itemstack)
				core.swap_node(pos, {name = closed and open_name or closed_name,
					param2 = node.param2})
				return itemstack
			end,
		}
		result.groups.fence = 1
		if not closed then
			result.groups.not_in_creative_inventory = 1
		end
		return result
	end

	core.register_node(":" .. closed_name, node_def(true))
	core.register_node(":" .. open_name, node_def(false))

	core.register_craft({
		output = closed_name,
		recipe = {
			{"", def.material, ""},
			{def.material, "", def.material},
		},
	})
end

--
-- Blockcolor content
--

for _, entry in ipairs(source_list) do
	local name, desc, colour = entry[1], entry[2], entry[3]
	local material = "bc_color:" .. name
	local tint = "^[colorize:#" .. colour .. ":70"
	local hand = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"

	doors.register("door_" .. name, {
		description = desc .. " Door",
		material = material,
		tiles = {"doors_door_white.png" .. tint},
		wield_image = hand,
		wield_scale = {x = 1, y = 1, z = 0.5},
		inventory_image = "doors.png" .. tint,
		groups = {cracky = 3},
		sounds = bc_core.sound_glass(),
		sound_open = "doors_door_open",
		sound_close = "doors_door_close",
		use_texture_alpha = "clip",
	})

	doors.register_trapdoor("bc_doors:trapdoor_" .. name, {
		description = desc .. " Trapdoor",
		material = material,
		tile_front = "color_white.png" .. tint,
		tile_side = "color_white.png" .. tint,
		wield_image = hand,
		wield_scale = {x = 1, y = 1, z = 0.5},
		inventory_image = "trapdoor.png" .. tint,
		groups = {choppy = 2, oddly_breakable_by_hand = 2, flammable = 2},
	})
end

doors.register_fencegate("doors_smallwhite", {
	description = "White Fence Gate",
	texture = "color_white.png",
	material = "bc_color:white",
	groups = {choppy = 2, oddly_breakable_by_hand = 2, flammable = 2},
})
