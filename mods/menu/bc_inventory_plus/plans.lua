-- Models to build block by block: see-through blocks show where each one goes.
local hold = ...
local S = minetest.get_translator("bc_inventory_plus")

local plans = {}

-- Blocks are given as {right, up, forward, node} from the start of the plan.
local function block(list, right, up, forward, node)
	list[#list + 1] = {right = right, up = up, forward = forward, node = node}
end

local function heart()
	local list = {}
	local rows = {"..X..", ".XXX.", "XXXXX", "XXXXX", ".X.X."}
	for up, row in ipairs(rows) do
		for column = 1, #row do
			if row:sub(column, column) == "X" then
				block(list, column - 3, up - 1, 0, "bc_color:red")
			end
		end
	end
	return list
end

local function tree()
	local list = {}
	for up = 0, 2 do block(list, 0, up, 1, "bc_color:orange") end
	for up = 2, 4 do
		for right = -1, 1 do
			for forward = 0, 2 do
				local trunk = up == 2 and right == 0 and forward == 1
				local corner = up == 4 and right ~= 0 and forward ~= 1
				if not trunk and not corner then
					block(list, right, up, forward, "bc_color:green")
				end
			end
		end
	end
	return list
end

local function house()
	local list = {}
	for up = 0, 1 do
		for forward = 0, 4 do
			for right = -2, 2 do
				local wall = math.abs(right) == 2 or forward == 0 or forward == 4
				local door = right == 0 and forward == 0
				local window = up == 1 and forward == 2
				if wall and not door then
					block(list, right, up, forward, window and "glass:blue" or "bc_color:white")
				end
			end
		end
	end
	for forward = 0, 4 do
		for right = -2, 2 do block(list, right, 2, forward, "bc_color:red") end
	end
	block(list, 0, 3, 2, "light:yellow")
	return list
end

plans.list = {
	{id = "heart", label = S("Heart"), blocks = heart()},
	{id = "tree", label = S("Tree"), blocks = tree()},
	{id = "house", label = S("Little house"), blocks = house()},
}

local tints = {
	["bc_color:red"] = "#E53935", ["bc_color:orange"] = "#FB8C00", ["bc_color:green"] = "#43A047",
	["bc_color:white"] = "#F5F5F5", ["glass:blue"] = "#64B5F6", ["light:yellow"] = "#FFEE58",
}

local active, redraw = {}, nil

local function find(id)
	for _, plan in ipairs(plans.list) do
		if plan.id == id then return plan end
	end
end

-- The world position of every block, facing the way the player looked.
function plans.targets(plan, origin, forward)
	local right = {x = forward.z, z = -forward.x}
	local targets = {}
	for index, part in ipairs(plan.blocks) do
		targets[index] = {node = part.node, pos = {
			x = origin.x + right.x * part.right + forward.x * part.forward,
			y = origin.y + part.up,
			z = origin.z + right.z * part.right + forward.z * part.forward,
		}}
	end
	return targets
end

local function load_active(player)
	local id, x, y, z, fx, fz = (player:get_attribute("blockcolor:plan") or "")
		:match("^(%a+),(-?%d+),(-?%d+),(-?%d+),(-?%d),(-?%d)$")
	local plan = find(id)
	if not plan then return end
	local origin = {x = tonumber(x), y = tonumber(y), z = tonumber(z)}
	return {plan = plan, ghosts = {},
		targets = plans.targets(plan, origin, {x = tonumber(fx), z = tonumber(fz)})}
end

local function current(player)
	local name = player:get_player_name()
	active[name] = active[name] or load_active(player)
	return active[name]
end

local function placed(target)
	return minetest.get_node(target.pos).name == target.node
end

local function remove_ghosts(state)
	for index, ghost in pairs(state.ghosts) do
		if ghost:get_pos() then ghost:remove() end
		state.ghosts[index] = nil
	end
end

local function stop(player)
	local name = player:get_player_name()
	if active[name] then remove_ghosts(active[name]) end
	active[name] = nil
	player:set_attribute("blockcolor:plan", "")
end

-- Plans start three blocks in front of the player, where there is room.
local function start(player, plan)
	local look = player:get_look_horizontal()
	local x, z = -math.sin(look), math.cos(look)
	local forward = math.abs(x) > math.abs(z)
		and {x = x > 0 and 1 or -1, z = 0} or {x = 0, z = z > 0 and 1 or -1}
	local pos = player:get_pos()
	local origin = {
		x = math.floor(pos.x + 0.5) + forward.x * 3,
		y = math.floor(pos.y + 0.5),
		z = math.floor(pos.z + 0.5) + forward.z * 3,
	}
	local name = player:get_player_name()
	for _, target in ipairs(plans.targets(plan, origin, forward)) do
		local node = minetest.get_node(target.pos)
		local def = minetest.registered_nodes[node.name]
		if minetest.is_protected(target.pos, name)
				or node.name ~= target.node and not (def and def.buildable_to) then
			minetest.chat_send_player(name,
				S("There is not enough room here. Find a flat, empty place."))
			return false
		end
	end
	stop(player)
	player:set_attribute("blockcolor:plan", ("%s,%d,%d,%d,%d,%d"):format(
		plan.id, origin.x, origin.y, origin.z, forward.x, forward.z))
	current(player)
	return true
end

local function done(player, id)
	return ("," .. (player:get_attribute("blockcolor:plans_done") or "") .. ",")
		:find("," .. id .. ",", 1, true) ~= nil
end

local function complete(player, state)
	local id = state.plan.id
	stop(player)
	if not done(player, id) then
		local list = player:get_attribute("blockcolor:plans_done") or ""
		player:set_attribute("blockcolor:plans_done",
			list == "" and id or list .. "," .. id)
	end
	minetest.chat_send_player(player:get_player_name(),
		S("Well done! Your model is finished."))
end

local function texture(node)
	local def = minetest.registered_nodes[node]
	local tile = def and def.tiles and def.tiles[1]
	if type(tile) == "table" then tile = tile.name end
	return (tile or "unknown_node.png") .. "^[opacity:110"
end

minetest.register_entity("bc_inventory_plus:ghost", {
	initial_properties = {
		visual = "cube",
		visual_size = {x = 0.6, y = 0.6, z = 0.6},
		physical = false,
		-- Lets the player point through it to place the real block.
		pointable = false,
		static_save = false,
		use_texture_alpha = true,
		glow = 8,
	},
})

local function update(player, state)
	local remaining = 0
	for index, target in ipairs(state.targets) do
		local ghost = state.ghosts[index]
		local name = minetest.get_node(target.pos).name
		if name == target.node then
			if ghost and ghost:get_pos() then ghost:remove() end
			state.ghosts[index] = nil
		else
			remaining = remaining + 1
			if name ~= "ignore" and not (ghost and ghost:get_pos()) then
				ghost = minetest.add_entity(target.pos, "bc_inventory_plus:ghost")
				state.ghosts[index] = ghost
				if ghost then
					local side = texture(target.node)
					ghost:set_properties({textures = {side, side, side, side, side, side}})
				end
			end
		end
	end
	if remaining == 0 then
		complete(player, state)
	end
	if remaining ~= state.remaining then
		state.remaining = remaining
		if redraw then redraw(player) end
	end
end

local timer = 0
minetest.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 0.5 then return end
	timer = 0
	for name, state in pairs(active) do
		local player = minetest.get_player_by_name(name)
		if player then update(player, state) end
	end
end)

minetest.register_on_joinplayer(function(player)
	current(player)
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	if active[name] then remove_ghosts(active[name]) end
	active[name] = nil
end)

function plans.register(callback)
	redraw = callback
end

local function card(area, field, label, color)
	return "box[" .. area .. ";" .. color .. "]"
		.. "button[" .. area .. ";" .. field .. ";"
		.. minetest.formspec_escape(label) .. "]"
end

-- The model seen from the front, drawn with small squares.
local function preview(plan, x, y, size)
	local front = {}
	for _, part in ipairs(plan.blocks) do
		if part.forward <= 1 then
			local key = part.right .. "," .. part.up
			if not front[key] or part.forward < front[key].forward then
				front[key] = part
			end
		end
	end
	local formspec = ""
	for up = 0, 4 do
		for right = -2, 2 do
			local part = front[right .. "," .. up]
			if part then
				formspec = formspec .. ("box[%.2f,%.2f;%.2f,%.2f;%s]"):format(
					x + (right + 2) * size, y + (4 - up) * size,
					size - 0.04, size - 0.04, tints[part.node])
			end
		end
	end
	return formspec
end

local function label(x, y, text)
	return ("label[%.2f,%.2f;%s]"):format(x, y, minetest.formspec_escape(text))
end

local function draw_list(formspec, player, wide)
	for index, plan in ipairs(plans.list) do
		local title = done(player, plan.id) and S("@1 (done)", plan.label) or plan.label
		local count = S("@1 blocks", #plan.blocks)
		if wide then
			local x = 1.1 + (index - 1) * 5.3
			formspec = formspec
				.. ("box[%.2f,1.6;4.8,6.2;#26364C]"):format(x)
				.. preview(plan, x + 1.03, 1.9, 0.55)
				.. label(x + 0.35, 5.3, title)
				.. label(x + 0.35, 5.95, count)
				.. card(("%.2f,6.6;4.2,0.9"):format(x + 0.3), "plan_start_" .. plan.id,
					S("Build here"), "#2E7D32")
		else
			local y = 1.75 + (index - 1) * 2.6
			formspec = formspec
				.. ("box[0.45,%.2f;5.5,2.45;#26364C]"):format(y)
				.. preview(plan, 0.6, y + 0.27, 0.39)
				.. label(2.8, y + 0.4, title)
				.. label(2.8, y + 0.95, count)
				.. card(("2.8,%.2f;3,0.75"):format(y + 1.45), "plan_start_" .. plan.id,
					S("Build here"), "#2E7D32")
		end
	end
	return formspec .. card(wide and "6.05,8.2;5.5,0.85" or "0.45,9.95;5.5,0.75",
		"main", S("Back to menu"), "#455A64")
end

local function draw_active(formspec, player, state, wide)
	local grid = wide
		and {preview_x = 2.2, preview_y = 1.8, size = 0.9, x = 8.5, width = 7.2,
			title_y = 2, bar_y = 2.9, take_y = 4.3, stop = "8.5,6.5;7.2,0.9",
			back = "6.05,8.2;5.5,0.85"}
		or {preview_x = 1.7, preview_y = 1.75, size = 0.6, x = 0.45, width = 5.5,
			title_y = 5.1, bar_y = 5.6, take_y = 6.9, stop = "0.45,8.9;5.5,0.75",
			back = "0.45,9.95;5.5,0.75"}
	local total, remaining, needed, order = #state.targets, 0, {}, {}
	for _, target in ipairs(state.targets) do
		if not placed(target) then
			remaining = remaining + 1
			if not needed[target.node] then order[#order + 1] = target.node end
			needed[target.node] = (needed[target.node] or 0) + 1
		end
	end
	state.remaining = remaining
	local count = total - remaining
	formspec = formspec
		.. preview(state.plan, grid.preview_x, grid.preview_y, grid.size)
		.. label(grid.x, grid.title_y, state.plan.label .. "    " .. count .. " / " .. total)
		.. ("box[%.2f,%.2f;%.2f,0.3;#31455F]"):format(grid.x, grid.bar_y, grid.width)
	if count > 0 then
		formspec = formspec .. ("box[%.2f,%.2f;%.2f,0.3;%s]"):format(
			grid.x, grid.bar_y, grid.width * count / total, bc_core.gui_accent_color)
	end
	formspec = formspec .. label(grid.x, grid.take_y - 0.45, S("Take a block:"))
	for index, node in ipairs(order) do
		local x = grid.x + (index - 1) * 1.38
		formspec = formspec
			.. ("item_image_button[%.2f,%.2f;1.2,1.2;%s;plan_take_%d;]"):format(
				x, grid.take_y, node, index)
			.. label(x + 0.3, grid.take_y + 1.5, "x " .. needed[node])
	end
	state.order = order
	return formspec
		.. card(grid.stop, "plan_stop", S("Stop this plan"), "#8E2430")
		.. card(grid.back, "main", S("Back to menu"), "#455A64")
end

function plans.draw(formspec, player, wide)
	local state = current(player)
	if state then
		return draw_active(formspec, player, state, wide)
	end
	return draw_list(formspec, player, wide)
end

-- Returns true when the page must be redrawn.
function plans.handle(player, fields)
	for _, plan in ipairs(plans.list) do
		if fields["plan_start_" .. plan.id] then
			if start(player, plan) then
				minetest.chat_send_player(player:get_player_name(),
					S("The plan is in front of you. Fill the see-through blocks."))
				hold(player, plan.blocks[1].node)
				minetest.close_formspec(player:get_player_name(), "")
			end
			return true
		end
	end
	local state = current(player)
	if not state then return false end
	if fields.plan_stop then
		stop(player)
		return true
	end
	for index, node in ipairs(state.order or {}) do
		if fields["plan_take_" .. index] then
			hold(player, node)
			minetest.close_formspec(player:get_player_name(), "")
			return true
		end
	end
	return false
end

return plans
