-- One brush per colour: using it on a block repaints the block.
local undo, painted = ...
local S = minetest.get_translator("bc_inventory_plus")

local brush = {
	colors = {"white", "black", "red", "orange", "yellow", "pink", "green", "blue"},
}

brush.tints = {
	white = "#F5F5F5", black = "#292421", red = "#FF0000", orange = "#FF6103",
	yellow = "#FFE000", pink = "#FF69B4", green = "#00C853", blue = "#0000FF",
}
local tints = brush.tints

-- The same block in another colour, or nil if there is none.
function brush.painted_name(name, color)
	for _, old in ipairs(brush.colors) do
		local swapped, count = (name .. "_"):gsub("([:_])" .. old .. "_", "%1" .. color .. "_")
		if count > 0 then
			swapped = swapped:sub(1, -2)
			return minetest.registered_nodes[swapped] and swapped or nil
		end
	end
end

local function repaint(pos, node, color, changes)
	local name = brush.painted_name(node.name, color)
	if not name or name == node.name then return name end
	changes[#changes + 1] = {pos = pos, before = node, after = name}
	minetest.swap_node(pos, {name = name, param1 = node.param1, param2 = node.param2})
	return name
end

function brush.paint(player, pos, color)
	local player_name = player:get_player_name()
	if minetest.is_protected(pos, player_name) then return end
	local node = minetest.get_node(pos)
	local partner_pos = undo.bed_partner(pos, node)
	local changes = {}
	if not repaint(pos, node, color, changes) then
		minetest.chat_send_player(player_name, S("This block cannot be painted."))
		return
	end
	if partner_pos then
		repaint(partner_pos, minetest.get_node(partner_pos), color, changes)
	end
	if #changes > 0 then
		undo.record(player, changes)
		painted(player, changes[1].after)
	end
end

for _, color in ipairs(brush.colors) do
	minetest.register_craftitem("bc_inventory_plus:brush_" .. color, {
		description = S("Brush"),
		inventory_image = "bc_brush.png^(bc_brush_tip.png^[multiply:" .. tints[color] .. ")",
		stack_max = 1,
		on_use = function(stack, player, pointed)
			if player and pointed and pointed.type == "node" then
				brush.paint(player, pointed.under, color)
			elseif player and pointed and pointed.type == "object" and driftcar
					and not driftcar.repaint(pointed.ref, color) then
				minetest.chat_send_player(player:get_player_name(),
					S("Only an empty car or scooter can be painted."))
			end
			return stack
		end,
	})
end

return brush
