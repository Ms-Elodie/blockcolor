-- Blockcolor screwdriver: rotates nodes that use facedir or wallmounted.
-- Left click rotates around the pointed face, right click changes the axis.

screwdriver = {
	ROTATE_FACE = 1,
	ROTATE_AXIS = 2,
	USES = 200,
}

local S = core.get_translator("bc_screwdriver")

-- Value returned by on_rotate to forbid rotation.
screwdriver.disallow = function()
	return false
end

local function split_param2(param2, paramtype2)
	if paramtype2 == "colorfacedir" then
		return param2 - param2 % 32, param2 % 32
	elseif paramtype2 == "colorwallmounted" then
		return param2 - param2 % 8, param2 % 8
	end
	return 0, param2
end

-- Returns the new param2 or nil when the node cannot be rotated that way.
local function next_param2(param2, paramtype2, mode)
	local color, value = split_param2(param2, paramtype2)
	local new_value
	if paramtype2 == "facedir" or paramtype2 == "colorfacedir" then
		local axis, rot = math.floor(value / 4) % 6, value % 4
		if mode == screwdriver.ROTATE_FACE then
			rot = (rot + 1) % 4
		else
			axis = (axis + 1) % 6
		end
		new_value = axis * 4 + rot
	else
		if mode == screwdriver.ROTATE_AXIS then
			new_value = (value + 1) % 6
		elseif value >= 2 and value <= 5 then
			new_value = value == 5 and 2 or value + 1
		else
			return nil
		end
	end
	return color + new_value
end

local function is_rotatable(def)
	local t = def and def.paramtype2
	return t == "facedir" or t == "colorfacedir"
		or t == "wallmounted" or t == "colorwallmounted"
end

function screwdriver.rotate_simple(pos, node, user, mode, new_param2)
	return mode == screwdriver.ROTATE_FACE
end

-- Rotates the pointed node. Returns the (possibly worn) itemstack.
function screwdriver.handler(itemstack, user, pointed_thing, mode)
	if not user or pointed_thing.type ~= "node" then
		return itemstack
	end
	local pos = pointed_thing.under
	local name = user:get_player_name()
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return itemstack
	end

	local node = core.get_node(pos)
	local def = core.registered_nodes[node.name]
	if not is_rotatable(def) or def.on_rotate == false then
		return itemstack
	end

	local new_param2 = next_param2(node.param2, def.paramtype2, mode)
	if not new_param2 then
		return itemstack
	end

	if def.on_rotate then
		local result = def.on_rotate(pos, node, user, mode, new_param2)
		if result == false then
			return itemstack
		end
		if result ~= true then
			node.param2 = new_param2
			core.swap_node(pos, node)
		end
	else
		node.param2 = new_param2
		core.swap_node(pos, node)
	end

	if not core.is_creative_enabled(name) then
		itemstack:add_wear(math.ceil(65535 / screwdriver.USES))
	end
	return itemstack
end

core.register_tool("bc_screwdriver:screwdriver", {
	description = S("Screwdriver") .. "\n"
		.. S("(left-click rotates face, right-click rotates axis)"),
	inventory_image = "screwdriver_screwdriver.png",
	on_use = function(itemstack, user, pointed_thing)
		return screwdriver.handler(itemstack, user, pointed_thing,
			screwdriver.ROTATE_FACE)
	end,
	on_place = function(itemstack, user, pointed_thing)
		return screwdriver.handler(itemstack, user, pointed_thing,
			screwdriver.ROTATE_AXIS)
	end,
})
