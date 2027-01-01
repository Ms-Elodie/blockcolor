-- Castle gates: pieces of the "castle_gate" group that are connected in a plane
-- slide or swing together when one of them is right-clicked.
--
-- Optional node fields:
--   _gate_edges = {right = true}     the flood fill does not cross this side
--   _gate_hinge = {axis = "top", offset = {"front", "left"}}
--       the gate swings around that axis, through the middle of the given
--       neighbour direction(s) of the node

castle_gates = {}

local STEP_DELAY = 1
local PLANE_DIRS = {"top", "bottom", "left", "right"}
local OPPOSITE = {
	top = "bottom", bottom = "top", left = "right", right = "left",
	deosil = "widdershins", widdershins = "deosil",
}
local SIGN = {deosil = 1, widdershins = -1}

local function vec(x, y, z) return {x = x, y = y, z = z} end
local function add(a, b) return vec(a.x + b.x, a.y + b.y, a.z + b.z) end
local function sub(a, b) return vec(a.x - b.x, a.y - b.y, a.z - b.z) end
local function neg(a) return vec(-a.x, -a.y, -a.z) end
local function same(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end
local function dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
local function cross(a, b)
	return vec(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
end

-- Quarter turn of v around the unit vector a (right-hand rule when s = 1).
local function rotate(v, a, s)
	local d, c = dot(a, v), cross(a, v)
	return vec(a.x * d + s * c.x, a.y * d + s * c.y, a.z * d + s * c.z)
end

--------------------------------------------------------------------------
-- Orientations

local TOPS = {[0] = vec(0, 1, 0), vec(0, 0, 1), vec(0, 0, -1),
	vec(1, 0, 0), vec(-1, 0, 0), vec(0, -1, 0)}

local function orient_key(back, top)
	return back.x .. "," .. back.y .. "," .. back.z .. "/" ..
		top.x .. "," .. top.y .. "," .. top.z
end

local frames = {}
local facedir_of = {}
for fd = 0, 23 do
	local back = core.facedir_to_dir(fd)
	local top = TOPS[math.floor(fd / 4)]
	local right = cross(top, back)
	frames[fd] = {
		back = back, front = neg(back),
		top = top, bottom = neg(top),
		right = right, left = neg(right),
	}
	facedir_of[orient_key(back, top)] = fd
end

local function turned_facedir(fd, axis, s)
	local f = frames[fd]
	return facedir_of[orient_key(rotate(f.back, axis, s), rotate(f.top, axis, s))]
end

--------------------------------------------------------------------------
-- Gate discovery

local function def_at(pos)
	return core.registered_nodes[core.get_node(pos).name]
end

local function gate_def(def, group)
	return def and def.paramtype2 == "facedir" and def.groups.castle_gate
		and (group == nil or def.groups.castle_gate == group)
end

-- Flood fill over the plane of the clicked node. Returns nil when the gate
-- touches unloaded map or its hinges are inconsistent.
local function scan(pos)
	local start = core.get_node(pos)
	local start_def = core.registered_nodes[start.name]
	if not gate_def(start_def) then
		return nil
	end
	local group = start_def.groups.castle_gate
	local frame = frames[start.param2]

	local gate = {nodes = {}, set = {}, frame = frame}
	local seen = {[core.hash_node_position(pos)] = true}
	local queue, head = {pos}, 1

	while queue[head] do
		local p = queue[head]
		head = head + 1
		local node = core.get_node(p)
		if node.name == "ignore" then
			return nil
		end
		local def = core.registered_nodes[node.name]

		if gate_def(def, group) and same(frames[node.param2].back, frame.back) then
			local f = frames[node.param2]
			table.insert(gate.nodes, {pos = p, node = node})
			gate.set[core.hash_node_position(p)] = true

			local hinge = def._gate_hinge
			if hinge then
				local center = vec(0, 0, 0)
				for _, d in ipairs(hinge.offset or {}) do
					center = add(center, f[d])
				end
				local n = hinge.offset and #hinge.offset or 1
				center = vec(p.x + center.x / n, p.y + center.y / n, p.z + center.z / n)
				local axis = f[hinge.axis]
				if not gate.hinge then
					gate.hinge = {axis = axis, center = center}
				else
					local h = gate.hinge
					local diff = sub(center, h.center)
					if not (same(axis, h.axis) or same(axis, neg(h.axis))) then
						return nil
					end
					for _, c in ipairs({"x", "y", "z"}) do
						if h.axis[c] == 0 and diff[c] ~= 0 then
							return nil
						end
					end
				end
			end

			for _, d in ipairs(PLANE_DIRS) do
				if not (def._gate_edges and def._gate_edges[d]) then
					local np = add(p, f[d])
					local h = core.hash_node_position(np)
					if not seen[h] then
						local nnode = core.get_node(np)
						local ndef = core.registered_nodes[nnode.name]
						if ndef and ndef.paramtype2 == "facedir" then
							-- a neighbour whose edge faces us blocks the link
							local blocked = false
							if ndef._gate_edges then
								local nf = frames[nnode.param2]
								for nd in pairs(ndef._gate_edges) do
									if same(add(np, nf[nd]), p) then
										blocked = true
									end
								end
							end
							if not blocked then
								seen[h] = true
								table.insert(queue, np)
							end
						end
					end
				end
			end
		end
	end
	return gate
end

--------------------------------------------------------------------------
-- Movement planning

local function is_free(gate, pos)
	if gate.set[core.hash_node_position(pos)] then
		return true
	end
	local node = core.get_node(pos)
	local def = core.registered_nodes[node.name]
	return node.name ~= "ignore" and def ~= nil and def.buildable_to == true
end

local function plan_slide(gate, dir)
	local moves = {}
	for _, g in ipairs(gate.nodes) do
		local dest = add(g.pos, gate.frame[dir])
		if not is_free(gate, dest) then
			return nil
		end
		table.insert(moves, {pos = dest, node = g.node})
	end
	return moves
end

local function walk(gate, from, to)
	local p = {x = from.x, y = from.y, z = from.z}
	while not same(p, to) do
		for _, c in ipairs({"x", "y", "z"}) do
			if p[c] ~= to[c] then
				p[c] = p[c] + (to[c] > p[c] and 1 or -1)
				break
			end
		end
		if not is_free(gate, p) then
			return false
		end
	end
	return true
end

local function plan_swing(gate, s)
	local hinge = gate.hinge
	local moves = {}
	for _, g in ipairs(gate.nodes) do
		local p = g.pos
		local origin = vec(
			hinge.axis.x ~= 0 and p.x or hinge.center.x,
			hinge.axis.y ~= 0 and p.y or hinge.center.y,
			hinge.axis.z ~= 0 and p.z or hinge.center.z)
		local rel = sub(p, origin)
		local dest = add(origin, rotate(rel, hinge.axis, s))
		dest = vec(math.floor(dest.x + 0.5), math.floor(dest.y + 0.5), math.floor(dest.z + 0.5))

		local param2 = g.node.param2
		if not same(dest, p) then
			-- go along two straight segments via the corner of the swept square
			local corner = vec(p.x, p.y, p.z)
			local first = true
			for _, c in ipairs({"x", "y", "z"}) do
				if hinge.axis[c] == 0 then
					if not first then
						corner[c] = dest[c]
					end
					first = false
				end
			end
			if not (walk(gate, p, corner) and walk(gate, corner, dest)) then
				return nil
			end
		end
		param2 = turned_facedir(param2, hinge.axis, s)
		if not param2 then
			return nil
		end
		table.insert(moves, {pos = dest, node = {
			name = g.node.name, param1 = g.node.param1, param2 = param2}})
	end
	return moves
end

local function can_edit(pos, name)
	return not core.is_protected(pos, name)
		or core.check_player_privs(name, {protection_bypass = true})
end

--------------------------------------------------------------------------
-- Triggering

local function plan(gate, move)
	if gate.hinge then
		return plan_swing(gate, SIGN[move])
	end
	return plan_slide(gate, move)
end

local function apply(gate, moves, move, name)
	for _, m in ipairs(moves) do
		if not can_edit(m.pos, name) then
			return false
		end
	end
	for _, g in ipairs(gate.nodes) do
		if not can_edit(g.pos, name) then
			return false
		end
	end
	for _, g in ipairs(gate.nodes) do
		core.remove_node(g.pos)
	end
	for _, m in ipairs(moves) do
		core.set_node(m.pos, m.node)
		core.get_meta(m.pos):set_string("previous_move", move)
	end
	return true
end

local function run(pos, name, auto)
	local gate = scan(pos)
	if not gate then
		return
	end
	local meta = core.get_meta(pos)
	local previous = meta:get_string("previous_move")

	local candidates
	if gate.hinge and OPPOSITE[previous] then
		-- a swing is a single quarter turn, the next click swings back
		candidates = {OPPOSITE[previous], previous}
	elseif OPPOSITE[previous] then
		candidates = auto and {previous} or {previous, OPPOSITE[previous]}
	elseif gate.hinge then
		candidates = {"deosil", "widdershins"}
	else
		candidates = PLANE_DIRS
	end

	for _, move in ipairs(candidates) do
		local moves = plan(gate, move)
		if moves and apply(gate, moves, move, name) then
			if not gate.hinge then
				core.after(STEP_DELAY, run, moves[1].pos, name, true)
			end
			return
		end
	end

	-- the gate is at the end of its travel: next click goes the other way
	if auto and OPPOSITE[previous] then
		for _, g in ipairs(gate.nodes) do
			core.get_meta(g.pos):set_string("previous_move", OPPOSITE[previous])
		end
	end
end

function castle_gates.trigger_gate(pos, node, player)
	run(pos, player and player:get_player_name() or "", false)
end

--------------------------------------------------------------------------
-- Nodes

local function register_gate(def, hex)
	local tint = "^[colorize:#" .. hex .. ":70"
	def.drawtype = "nodebox"
	def.paramtype = "light"
	def.paramtype2 = "facedir"
	def.tiles = {"color_white.png" .. tint}
	def.wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"
	def.wield_scale = {x = 1, y = 1, z = 0.5}
	def.inventory_image = def.inventory_image .. tint
	def.sounds = bc_core.sound_wood()
	def.on_rightclick = castle_gates.trigger_gate
	return def
end

local plate = {-0.5, -0.5, -0.5, 0.5, 0.5, -0.25}

for _, color in ipairs(source_list) do
	local name, hex = color[1], color[3]

	core.register_node("bc_castle_gates:herse" .. name, register_gate({
		description = "Portcullis Bars",
		inventory_image = "cgherse.png",
		groups = {castle_gate = 1, choppy = 1, flow_through = 1},
		node_box = {
			type = "fixed",
			fixed = {
				{-0.125, -0.5, -0.5, 0.125, 0.5, -0.25},
				{-0.5, -0.5, -0.5, -0.375, 0.5, -0.25},
				{0.375, -0.5, -0.5, 0.5, 0.5, -0.25},
				{-0.375, 0.1875, -0.4375, 0.375, 0.3125, -0.3125},
				{-0.375, -0.3125, -0.4375, 0.375, -0.1875, -0.3125},
			},
		},
	}, hex))

	core.register_node("bc_castle_gates:door" .. name, register_gate({
		description = "Gate Door Edge",
		inventory_image = "cgdoor.png",
		groups = {castle_gate = 1, choppy = 1},
		node_box = {type = "fixed", fixed = {plate}},
		_gate_edges = {right = true},
	}, hex))

	core.register_node("bc_castle_gates:border" .. name, register_gate({
		description = "Gate Door With Hinge",
		inventory_image = "cgborder.png",
		groups = {castle_gate = 1, choppy = 1},
		node_box = {
			type = "fixed",
			fixed = {plate, {-10 / 16, -4 / 16, -10 / 16, -6 / 16, 4 / 16, -6 / 16}},
		},
		collision_box = {type = "fixed", fixed = {plate}},
		_gate_hinge = {axis = "top", offset = {"front", "left"}},
	}, hex))
end
