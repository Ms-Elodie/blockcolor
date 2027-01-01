-- Takes back the last blocks each player placed, dug or painted.
local history = {}
local undo = {limit = 20}

local function offset(pos, dir, sign)
	return {x = pos.x + dir.x * sign, y = pos.y + dir.y * sign, z = pos.z + dir.z * sign}
end

-- A step is a list of {pos, before = node, after = node name}.
function undo.record(player, changes)
	if not (player and player.get_player_name) then return end
	local name = player:get_player_name()
	local steps = history[name] or {}
	history[name] = steps
	steps[#steps + 1] = changes
	if #steps > undo.limit then
		table.remove(steps, 1)
	end
end

function undo.count(player)
	return #(history[player:get_player_name()] or {})
end

-- The other half of a bed, or nil.
function undo.bed_partner(pos, node)
	local half, color = node.name:match("^bc_beds:bed_(%a+)_(%a+)$")
	if half ~= "top" and half ~= "bottom" then return end
	local dir = minetest.facedir_to_dir(node.param2)
	local other = half == "bottom" and "top" or "bottom"
	return offset(pos, dir, half == "bottom" and 1 or -1),
		{name = "bc_beds:bed_" .. other .. "_" .. color, param2 = node.param2}
end

-- Restores the latest step which is still there; returns false when there is none.
function undo.apply(player)
	local name = player:get_player_name()
	local steps = history[name] or {}
	while #steps > 0 do
		local restored = false
		for _, change in ipairs(table.remove(steps)) do
			if minetest.get_node(change.pos).name == change.after
					and not minetest.is_protected(change.pos, name) then
				minetest.set_node(change.pos, change.before)
				restored = true
			end
		end
		if restored then return true end
	end
	return false
end

minetest.register_on_placenode(function(pos, newnode, placer, oldnode)
	undo.record(placer, {{pos = pos, before = oldnode, after = newnode.name}})
end)

minetest.register_on_dignode(function(pos, oldnode, digger)
	local changes = {{pos = pos, before = oldnode, after = "air"}}
	local partner_pos, partner = undo.bed_partner(pos, oldnode)
	if partner then
		changes[2] = {pos = partner_pos, before = partner, after = "air"}
	end
	-- Doors keep an invisible node above them.
	local side = oldnode.name:match("^bc_doors:.+_([ab])$")
	if side then
		local param2 = side == "a" and oldnode.param2 or (oldnode.param2 + 3) % 4
		changes[2] = {pos = {x = pos.x, y = pos.y + 1, z = pos.z},
			before = {name = "bc_doors:hidden", param2 = param2}, after = "air"}
	end
	undo.record(digger, changes)
end)

-- Doors are placed by their item, which does not run the placement callbacks.
minetest.register_on_mods_loaded(function()
	for item, def in pairs(minetest.registered_craftitems) do
		if item:match("^bc_doors:") and def.on_place then
			local on_place = def.on_place
			minetest.override_item(item, {on_place = function(stack, placer, pointed)
				local pos = pointed and pointed.type == "node" and pointed.under
				if pos then
					local under = minetest.registered_nodes[minetest.get_node(pos).name]
					if not (under and under.buildable_to) then pos = pointed.above end
				end
				local before = pos and minetest.get_node(pos)
				local result = on_place(stack, placer, pointed)
				local after = pos and minetest.get_node(pos).name
				if after and after ~= before.name and after:match("^bc_doors:") then
					undo.record(placer, {{pos = pos, before = before, after = after}})
				end
				return result
			end})
		end
	end
end)

minetest.register_on_leaveplayer(function(player)
	history[player:get_player_name()] = nil
end)

return undo
