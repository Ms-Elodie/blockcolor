-- BlockColor City: everything is built with the game's own blocks
local storage = core.get_mod_storage()
local city = core.deserialize(storage:get_string("city")) or {houses = {}}
local bonds = core.deserialize(storage:get_string("bonds")) or {}
local selected, target, view = {}, {}, {}
local building = false
local V = vector.new
local W, D = 56, 48 -- size of the flat town

local function save()
	storage:set_string("city", core.serialize(city))
	storage:set_string("bonds", core.serialize(bonds))
end
local function put(p, name, p2)
	if core.registered_nodes[name] then core.set_node(p, {name = name, param2 = p2 or 0}) end
end

-------------------------------------------------------------------------------
-- Houses: x = 0..24, d = 0 (street side) .. 16 (back)
-------------------------------------------------------------------------------
local function at(h, x, d, y) return V(h.x + x, h.y + (y or 0), h.z + h.s * d) end
local function face(h, side) -- facedir for "back", "front", "left", "right"
	local back = h.s == 1 and 0 or 2
	return ({back = back, front = (back + 2) % 4, left = 3, right = 1})[side]
end
local FRONT_X = {[0] = true, [8] = true, [16] = true, [24] = true}
local BACK_X = {[0] = true, [7] = true, [13] = true, [17] = true, [20] = true, [24] = true}
local function is_wall(x, d)
	if d == 0 or d == 7 or d == 10 or d == 16 or x == 0 or x == 24 then return true end
	return (d < 7 and FRONT_X[x]) or (d > 10 and BACK_X[x]) or false
end
local function is_window(x, d)
	if d == 0 or d == 16 then
		return (x % 4 == 2 or x % 4 == 3) and not FRONT_X[x] and not BACK_X[x] and not (d == 0 and x >= 10 and x <= 14)
	end
	return (x == 0 or x == 24) and (d == 3 or d == 4 or d == 13 or d == 14)
end
local function floor_color(x, d)
	if d >= 7 and d <= 10 then return "white" end
	if d < 7 then return x < 8 and "orange" or x < 16 and "white" or "black" end
	return x < 7 and "pink" or x < 13 and "yellow" or x < 17 and "blue" or x < 20 and "black" or "orange"
end

-- {x, d, height, node, facing}
local FURNITURE = {
	-- living room
	{2,3,0,"stairs:stair_blue","front"}, {3,3,0,"stairs:stair_blue","front"}, {4,3,0,"stairs:stair_blue","front"},
	{3,6,0,"hdb:deskblack","back"}, {3,6,1,"hdb:computerblack","back"}, {3,4,0,"stairs:slab_white"},
	{1,3,0,"stairs:stair_red","left"}, {1,1,0,"light:yellow"}, {7,1,0,"flowers:red"}, {7,5,0,"hdb:armoirewhite","right"},
	-- kitchen and dining room
	{15,5,0,"hdb:frigowhite","right"}, {15,4,0,"color:black"}, {15,3,0,"stairs:slab_white"}, {15,2,0,"stairs:slab_black"},
	{10,3,0,"ma_pops_furniture:table_orange"}, {11,3,0,"ma_pops_furniture:table_orange"},
	{9,3,0,"ma_pops_furniture:chair_orange","left"}, {10,2,0,"ma_pops_furniture:chair_orange","front"},
	{11,4,0,"ma_pops_furniture:chair_orange","back"}, {9,1,0,"light:white"}, {15,1,0,"flowers:yellow"},
	-- game room: PC, console, green screen, billiards
	{23,1,0,"hdb:deskblack","right"}, {23,1,1,"hdb:computerred","right"}, {22,1,0,"ma_pops_furniture:chair_black","right"},
	{23,5,0,"hdb:deskwhite","right"}, {23,5,1,"hdb:computerblue","right"}, {21,5,0,"stairs:stair_black","left"},
	{17,3,0,"color:green"}, {17,4,0,"color:green"}, {17,5,0,"color:green"},
	{17,3,1,"color:green"}, {17,4,1,"color:green"}, {17,5,1,"color:green"},
	{19,4,0,"fence:black"}, {21,2,0,"stairs:slab_green"}, {22,3,0,"light:pink"}, {18,1,0,"hdb:armoireblack","front"},
	-- parents' bedroom
	{2,14,0,"beds:bed_bottom_red","back"}, {2,15,0,"beds:bed_top_red","back"},
	{3,14,0,"beds:bed_bottom_red","back"}, {3,15,0,"beds:bed_top_red","back"},
	{5,15,0,"hdb:armoirewhite","back"}, {6,15,0,"hdb:armoirewhite","back"}, {1,15,0,"light:yellow"},
	{1,12,0,"hdb:deskwhite","left"}, {6,11,0,"flowers:pink"},
	-- child's bedroom
	{12,14,0,"beds:bed_bottom_yellow","back"}, {12,15,0,"beds:bed_top_yellow","back"},
	{8,15,0,"hdb:armoireorange","back"}, {9,12,0,"ma_pops_furniture:table_pink"},
	{9,13,0,"ma_pops_furniture:chair_pink","back"}, {12,11,0,"hdb:benchyellow","right"}, {8,11,0,"light:blue"},
	-- bathroom
	{16,15,0,"stairs:stair_white","back"}, {14,15,0,"stairs:slab_white"}, {14,14,0,"stairs:slab_white"},
	{16,12,0,"stairs:slab_white"}, {14,12,0,"stairs:slab_blue"}, {14,11,0,"glass:blue"}, {14,11,1,"glass:blue"},
	-- storage
	{19,15,0,"color:orange"}, {19,15,1,"color:orange"}, {19,14,0,"color:orange"}, {18,15,0,"hdb:armoireblack","back"},
	-- office
	{23,13,0,"hdb:deskorange","right"}, {23,13,1,"hdb:computerwhite","right"}, {22,13,0,"ma_pops_furniture:chair_blue","right"},
	{21,15,0,"color:orange"}, {21,15,1,"color:red"}, {22,15,0,"color:orange"}, {22,15,1,"color:green"},
	{23,15,0,"flowers:white"},
	-- hallway
	{23,9,0,"flowers:red"}, {1,9,0,"light:white"},
}
-- doors: {x, d, wall axis}
local DOORS = {{12,0,"x"}, {4,7,"x"}, {12,7,"x"}, {20,7,"x"}, {3,10,"x"}, {10,10,"x"}, {15,10,"x"},
	{18,10,"x"}, {22,10,"x"}, {0,8,"z"}}

local function walls(h, high)
	for x = 0, 24 do
		for d = 0, 16 do
			if is_wall(x, d) and core.get_node(at(h, x, d)).name == "color:" .. h.color then
				for y = 1, 2 do
					local name = "air"
					if high then
						name = (y == 1 and is_window(x, d)) and "glass:blue" or "color:" .. h.color
					end
					put(at(h, x, d, y), name)
				end
			end
		end
	end
end

-- gentle gable roof: full block then slab, rising towards the middle
local function roof(h, on)
	for x = -1, 25 do
		for d = -1, 17 do
			local k = math.min(d + 1, 17 - d)
			local y = 3 + math.floor(k / 2)
			local name = k % 2 == 0 and "stairs:slab_" .. h.roof or "color:" .. h.roof
			put(at(h, x, d, y), on and name or "air")
			if k % 2 == 1 and d >= 0 and d <= 16 then
				for yy = 3, y - 1 do
					if x == 0 or x == 24 then put(at(h, x, d, yy), on and "color:" .. h.color or "air") end
				end
			elseif d >= 0 and d <= 16 and (x == 0 or x == 24) then
				for yy = 3, y - 1 do put(at(h, x, d, yy), on and "color:" .. h.color or "air") end
			end
		end
	end
	for _, d in ipairs({12, 13}) do -- chimney
		for y = 5, 8 do put(at(h, 5, d, y), on and "color:black" or "air") end
	end
end

local function house(h)
	for x = 0, 24 do
		for d = 0, 16 do
			put(at(h, x, d, -1), "color:" .. (is_wall(x, d) and "black" or floor_color(x, d)))
			if is_wall(x, d) then
				local corner = (x == 0 or x == 24) and (d == 0 or d == 16)
				put(at(h, x, d), "color:" .. h.color)
				if corner then put(at(h, x, d, -1), "color:white") end
			end
		end
	end
	walls(h, true)
	for _, q in ipairs(DOORS) do
		local p2 = q[3] == "x" and face(h, "back") or 1
		put(at(h, q[1], q[2], 2), "color:" .. h.color)
		put(at(h, q[1], q[2]), "doors:door_" .. h.door .. "_a", p2)
		put(at(h, q[1], q[2], 1), "doors:hidden", p2)
	end
	for _, o in ipairs(FURNITURE) do
		put(at(h, o[1], o[2], o[3]), o[4], o[5] and face(h, o[5]) or 0)
	end
	-- porch, path, flower beds and white garden fence
	for d = -3, -1 do
		for x = 11, 13 do put(at(h, x, d, -1), "color:white") end
	end
	for x = 1, 23 do
		if x < 10 or x > 14 then put(at(h, x, -1), "flowers:" .. ({"red", "yellow", "pink", "white"})[x % 4 + 1]) end
	end
	for x = -2, 26 do
		if x < 11 or x > 13 then put(at(h, x, -3), "fence:white") end
	end
	for d = -2, 17 do
		put(at(h, -2, d), "fence:white")
		put(at(h, 26, d), "fence:white")
	end
	roof(h, city.roofs ~= false)
end

-------------------------------------------------------------------------------
-- Residents: BlockColor's character and clothes
-------------------------------------------------------------------------------
local ANIM = {stand = {x = 26, y = 266}, walk = {x = 295, y = 320}, lay = {x = 339, y = 424}, use = {x = 268, y = 292}}
local function outfit(shirt, pants, hair, eyes)
	return "cc_skin_white.png^shirt_" .. shirt .. ".png^pants_" .. pants .. ".png^hair_" .. hair .. ".png^eyes_" .. eyes .. ".png"
end
local function animate(self, name)
	if self.anim == name then return end
	self.anim = name
	self.object:set_animation(ANIM[name], 30, 0)
end
local function say(self, text)
	self.object:set_properties({nametag = text and (self.name_ .. "\n" .. text) or self.name_, nametag_color = "#FFFFFF"})
end

local ACTIVITIES = { -- node name pattern, what to do there
	{"^hdb:frigo", "Have a snack"}, {"^ma_pops_furniture:table", "Eat"}, {"^ma_pops_furniture:chair", "Sit down"},
	{"^hdb:computer", "Play on screen"}, {"^hdb:armoire", "Get changed"}, {"^hdb:bench", "Rest"},
	{"^beds:bed_bottom", "Sleep"}, {"^stairs:stair_white", "Use the toilet"}, {"^stairs:stair_", "Relax"},
	{"^stairs:slab_", "Wash"}, {"^flowers:", "Smell the flowers"},
}
local function activity(pos)
	local name = core.get_node(pos).name
	for _, a in ipairs(ACTIVITIES) do
		if name:find(a[1]) then return a[2] end
	end
end
local function house_objects(h) -- read the house as the player arranged it
	local list = {}
	for x = 1, 23 do
		for d = 1, 15 do
			for y = 0, 1 do
				local p = at(h, x, d, y)
				local label = activity(p)
				if label then table.insert(list, {pos = p, label = label}) end
			end
		end
	end
	return list
end

local function free(p)
	local n = core.registered_nodes[core.get_node(p).name]
	local ground = core.registered_nodes[core.get_node(vector.offset(p, 0, -1, 0)).name]
	return n and not n.walkable and ground and ground.walkable
end
local function find_route(from, to) -- doors are removed while computing the path
	local minp = V(math.min(from.x, to.x) - 10, from.y - 1, math.min(from.z, to.z) - 10)
	local maxp = V(math.max(from.x, to.x) + 10, from.y + 2, math.max(from.z, to.z) + 10)
	local doorpos = core.find_nodes_in_area(minp, maxp, {"group:door", "doors:hidden"})
	local old = {}
	for i, p in ipairs(doorpos) do
		old[i] = core.get_node(p)
		core.swap_node(p, {name = "air"})
	end
	local route = core.find_path(from, to, 16, 0, 1, "A*_noprefetch")
	for i, p in ipairs(doorpos) do core.swap_node(p, old[i]) end
	return route
end
local function feet(self)
	local p = self.object:get_pos()
	return vector.round(V(p.x, p.y - self.half + 0.5, p.z))
end
local function go(self, task)
	local from = feet(self)
	local goals = {}
	if task.floor then
		goals = {task.pos}
	else
		for _, o in ipairs({{1,0}, {-1,0}, {0,1}, {0,-1}}) do
			table.insert(goals, V(task.pos.x + o[1], from.y, task.pos.z + o[2]))
		end
		table.sort(goals, function(a, b) return vector.distance(from, a) < vector.distance(from, b) end)
	end
	for _, goal in ipairs(goals) do
		if free(goal) then
			local route = vector.equals(from, goal) and {goal} or find_route(from, goal)
			if route then
				self.route, self.task, self.time, self.started = route, task, 0, false
				return true
			end
		end
	end
	say(self, "?")
	return false
end

-------------------------------------------------------------------------------
-- Doors open when someone comes close
-------------------------------------------------------------------------------
local opened = {}
local function open_near(pos, radius)
	local p = vector.round(pos)
	for _, q in ipairs(core.find_nodes_in_area(vector.offset(p, -radius, -1, -radius), vector.offset(p, radius, 1, radius), {"group:door"})) do
		local door = doors.get(q)
		if door and not door:state() then
			door:open()
			opened[core.pos_to_string(q)] = q
		end
	end
end
local function someone_near(q)
	for _, obj in ipairs(core.get_objects_inside_radius(q, 3)) do
		local e = obj:get_luaentity()
		if obj:is_player() or (e and e.name == "city:resident") then return true end
	end
	return false
end
local door_timer = 0
core.register_globalstep(function(dtime)
	door_timer = door_timer + dtime
	if door_timer < 0.2 then return end
	door_timer = 0
	for _, player in ipairs(core.get_connected_players()) do open_near(player:get_pos(), 2) end
	for key, q in pairs(opened) do
		if not someone_near(q) then
			local door = doors.get(q)
			if door then door:close() end
			opened[key] = nil
		end
	end
end)

local SOCIAL = { -- label, answer, friendship change
	{"Chat", ":)", 4}, {"Joke", "Ha ha!", 5}, {"Hug", "<3", 7}, {"Dance together", "Let's dance!", 8},
	{"Play", "My turn!", 6}, {"Give a present", "Thank you!", 10}, {"Comfort", "I feel better", 6}, {"Argue", "Grrr!", -12},
}
local function bond_key(a, b) return a.name_ < b.name_ and a.name_ .. "+" .. b.name_ or b.name_ .. "+" .. a.name_ end
local function mood(v) return v < -10 and "Angry" or v < 15 and "Acquaintances" or v < 45 and "Friends" or "Best friends" end
local function residents()
	local list = {}
	for _, e in pairs(core.luaentities) do
		if e.name == "city:resident" and e.object:get_pos() then table.insert(list, e) end
	end
	return list
end
local function by_name(name)
	for _, e in ipairs(residents()) do
		if e.name_ == name then return e end
	end
end
local function order(player, task)
	local self = by_name(selected[player:get_player_name()])
	if not self then
		core.chat_send_player(player:get_player_name(), "First choose a resident with the wand.")
	elseif #self.queue < 4 then
		table.insert(self.queue, task)
	end
end
local function resident_menu(player, self)
	local name = player:get_player_name()
	local actor = by_name(selected[name])
	target[name] = self.name_
	local f = "size[8,7]label[0.3,0.2;" .. core.formspec_escape(self.name_) .. "]" ..
		"button_exit[0.3,0.8;3.7,1;select;Control " .. self.name_ .. "]button_exit[4,0.8;3.7,1;stop;Cancel all]"
	if actor and actor ~= self then
		f = f .. "label[0.3,2;" .. core.formspec_escape(actor.name_ .. " and " .. self.name_ .. ": " ..
			mood(bonds[bond_key(actor, self)] or 0)) .. "]"
		for i, s in ipairs(SOCIAL) do
			f = f .. ("button_exit[%f,%f;3.7,1;social_%d;%s]"):format((i - 1) % 2 * 3.7 + 0.3,
				math.floor((i - 1) / 2) + 2.6, i, core.formspec_escape(s[1]))
		end
	end
	core.show_formspec(name, "city:resident", f)
end

local function finish(self)
	if self.before then self.object:set_pos(self.before) end
	self.before, self.started, self.task, self.route = nil, false, nil, nil
	self.object:set_rotation(V(0, self.object:get_yaw(), 0))
	animate(self, "stand")
	say(self)
end
local function pick_activity(self)
	local h = city.houses[self.house]
	local hour = core.get_timeofday()
	local objects = house_objects(h)
	if hour < 0.23 or hour > 0.82 then
		local beds_ = {}
		for _, o in ipairs(objects) do
			if o.label == "Sleep" then table.insert(beds_, o) end
		end
		local bed = beds_[(self.role - 1) % math.max(1, #beds_) + 1]
		if bed then return {pos = bed.pos, label = "Sleep"} end
	end
	local others = residents()
	if #others > 1 and math.random() < 0.35 then
		local o = others[math.random(#others)]
		if o ~= self and not o.task and vector.distance(o.object:get_pos(), self.object:get_pos()) < 20 then
			return {other = o.name_, social = math.random(1, 2), label = "Chat"}
		end
	end
	if #objects > 0 then
		local o = objects[math.random(#objects)]
		if o.label ~= "Sleep" then return {pos = o.pos, label = o.label} end
	end
end

core.register_entity("city:resident", {
	initial_properties = {visual = "mesh", mesh = "character.b3d", textures = {"character.png"},
		visual_size = {x = 4, y = 4}, physical = false, collisionbox = {-0.3, -1, -0.3, 0.3, 1, 0.3}},
	on_activate = function(self, data)
		local d = core.deserialize(data)
		if not d then self.object:remove() return end
		self.name_, self.house, self.role, self.texture = d.name, d.house, d.role, d.texture
		local size = self.role == 3 and 2.8 or 4
		self.half = self.role == 3 and 0.7 or 1
		self.object:set_properties({textures = {self.texture}, visual_size = {x = size, y = size},
			collisionbox = {-0.3, -self.half, -0.3, 0.3, self.half, 0.3}})
		self.object:set_armor_groups({immortal = 1})
		self.queue, self.wait, self.pause = {}, math.random(2, 8), 0
		animate(self, "stand")
		say(self)
	end,
	get_staticdata = function(self)
		return core.serialize({name = self.name_, house = self.house, role = self.role, texture = self.texture})
	end,
	on_rightclick = function(self, player) resident_menu(player, self) end,
	on_step = function(self, dtime)
		if not city.houses[self.house] then return end
		if self.pause > 0 then self.pause = self.pause - dtime return end
		local t = self.task
		if not t then
			self.wait = self.wait + dtime
			if #self.queue == 0 and self.wait > 10 then
				self.wait = 0
				local choice = pick_activity(self)
				if choice then table.insert(self.queue, choice) end
			end
			local nxt = table.remove(self.queue, 1)
			if not nxt then return end
			self.wait = 0
			if nxt.other then
				local o = by_name(nxt.other)
				if o then
					nxt.pos = o.object:get_pos()
					if go(self, nxt) then o.pause = 30 end
				end
			else
				go(self, nxt)
			end
			return
		end
		local step_to = self.route and self.route[1]
		if step_to then
			animate(self, "walk")
			open_near(self.object:get_pos(), 1)
			local p = self.object:get_pos()
			local c = V(step_to.x, step_to.y - 0.5 + self.half, step_to.z)
			local v = vector.subtract(c, p)
			local dist, len = vector.length(v), 2.2 * dtime
			if dist <= len then
				self.object:set_pos(c)
				table.remove(self.route, 1)
			else
				self.object:set_pos(vector.add(p, vector.multiply(v, len / dist)))
				self.object:set_yaw(core.dir_to_yaw(v))
			end
			return
		end
		self.time = self.time + dtime
		if t.other then
			local o = by_name(t.other)
			local s = SOCIAL[t.social]
			if not o or vector.distance(o.object:get_pos(), self.object:get_pos()) > 3 then
				finish(self)
				return
			end
			o.pause = 1
			o.object:set_yaw(core.dir_to_yaw(vector.subtract(self.object:get_pos(), o.object:get_pos())))
			self.object:set_yaw(core.dir_to_yaw(vector.subtract(o.object:get_pos(), self.object:get_pos())))
			animate(self, t.social >= 4 and "use" or "stand")
			say(self, s[1])
			if self.time > 2 then say(o, s[2]) end
			if self.time > 6 then
				local k = bond_key(self, o)
				bonds[k] = math.max(-100, math.min(100, (bonds[k] or 0) + s[3]))
				save()
				say(o)
				o.pause = 0
				finish(self)
			end
		elseif t.label == "Sleep" then
			if not self.started then
				self.started, self.before = true, self.object:get_pos()
				local dir = core.facedir_to_dir(core.get_node(t.pos).param2)
				self.object:set_pos(vector.offset(t.pos, dir.x * 0.5, 0.1 + self.half * 0.3, dir.z * 0.5))
				self.object:set_yaw(core.dir_to_yaw(dir))
				animate(self, "lay")
				say(self, "Zzz")
			end
			local hour = core.get_timeofday()
			if (hour > 0.23 and hour < 0.82 and self.time > 20) or #self.queue > 0 then finish(self) end
		elseif t.floor then
			finish(self)
		else
			if not self.started then
				self.started = true
				self.object:set_yaw(core.dir_to_yaw(vector.subtract(t.pos, feet(self))))
				animate(self, "use")
				say(self, t.label)
			end
			if self.time > 7 then finish(self) end
		end
	end,
})

-------------------------------------------------------------------------------
-- Optional cars (not added by default): /city cars
-------------------------------------------------------------------------------
if core.get_modpath("driftcar") then
	core.register_entity("city:car", {
		initial_properties = {visual = "wielditem", textures = {"driftcar:driftcar_nodeboxred"},
			visual_size = {x = 1, y = 1}, physical = false, collisionbox = {-0.7, -0.6, -0.7, 0.7, 0.6, 0.7}},
		on_activate = function(self, data)
			local d = core.deserialize(data)
			if not d or not city.origin then self.object:remove() return end
			self.color, self.step = d.color, d.step
			self.object:set_properties({textures = {"driftcar:driftcar_nodebox" .. self.color}})
			self.object:set_armor_groups({immortal = 1})
		end,
		get_staticdata = function(self) return core.serialize({color = self.color, step = self.step}) end,
		on_step = function(self, dtime)
			local o = city.origin
			local y = o.y + 0.25
			local loop = {V(o.x, y, o.z + 22), V(o.x + 56, y, o.z + 22), V(o.x + 56, y, o.z + 26), V(o.x, y, o.z + 26)}
			local goal = loop[self.step]
			local p = self.object:get_pos()
			local v = vector.subtract(goal, p)
			local dist, len = vector.length(v), 5 * dtime
			if dist <= len then
				self.object:set_pos(goal)
				self.step = self.step % 4 + 1
				return
			end
			local dir = vector.normalize(v)
			for _, obj in ipairs(core.get_objects_inside_radius(vector.add(p, vector.multiply(dir, 2)), 1.3)) do
				if obj ~= self.object then return end -- give way
			end
			self.object:set_yaw(core.dir_to_yaw(dir))
			self.object:set_pos(vector.add(p, vector.multiply(dir, len)))
		end,
	})
end

-------------------------------------------------------------------------------
-- Terrain: flat town surrounded by mountains
-------------------------------------------------------------------------------
local MARGIN, RING = 8, 26
local function ground_level(cx, cz, start)
	local heights = {}
	for x = 0, W, 8 do
		for z = 0, D, 8 do
			for y = start + 40, start - 40, -1 do
				local name = core.get_node(V(cx + x, y, cz + z)).name
				local def = core.registered_nodes[name]
				if def and ((def.walkable and name ~= "color:orange" and name ~= "color:green") or def.liquidtype ~= "none"
						or (name == "color:green" and core.get_node(V(cx + x, y - 4, cz + z)).name ~= "air")) then
					table.insert(heights, y)
					break
				end
			end
		end
	end
	table.sort(heights)
	local level = heights[math.ceil(#heights / 2)] or start - 1
	local water = tonumber(core.get_mapgen_setting("water_level")) or 1
	return math.max(level, water + 1) + 1 -- the level people walk on
end

local function terrain(o)
	local pad = MARGIN + RING
	local minp, maxp = V(o.x - pad, o.y - 12, o.z - pad), V(o.x + W + pad, o.y + 30, o.z + D + pad)
	local vm = core.get_voxel_manip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local air = core.CONTENT_AIR
	local grass, rock, snow = core.get_content_id("color:green"), core.get_content_id("color:black"), core.get_content_id("color:white")
	for x = minp.x, maxp.x do
		for z = minp.z, maxp.z do
			-- distance outside the flat zone
			local dx = math.max(o.x - MARGIN - x, x - (o.x + W + MARGIN), 0)
			local dz = math.max(o.z - MARGIN - z, z - (o.z + D + MARGIN), 0)
			local out = math.sqrt(dx * dx + dz * dz)
			if out == 0 then
				for y = minp.y, maxp.y do
					local i = area:index(x, y, z)
					if y >= o.y then
						data[i] = air
					elseif y == o.y - 1 then
						data[i] = grass
					elseif data[i] == air or y > o.y - 5 then
						data[i] = rock
					end
				end
			elseif out <= RING then
				local shape = math.sin(math.min(1, out / RING) * math.pi)
				local top = o.y - 1 + math.floor(shape * (11 + 4 * math.sin(x * 0.17) + 3 * math.cos(z * 0.21)))
				for y = minp.y, top do -- only raise: natural mountains are kept
					local i = area:index(x, y, z)
					if data[i] == air or y >= o.y - 1 then
						if data[i] == air or y == top then
							data[i] = y >= o.y + 10 and snow or (y >= top - 2 and grass or rock)
						end
					end
				end
			end
		end
	end
	vm:set_data(data)
	vm:write_to_map(true)
end

-------------------------------------------------------------------------------
-- Town
-------------------------------------------------------------------------------
local FAMILIES = {
	{color = "white", roof = "red", door = "blue", names = {"Alex", "Sam", "Lou"}, shirts = {"blue", "green", "orange"}},
	{color = "yellow", roof = "black", door = "red", names = {"Hugo", "Nina", "Tom"}, shirts = {"red", "pink", "green"}},
	{color = "pink", roof = "blue", door = "white", names = {"Max", "Emma", "Zoe"}, shirts = {"black", "yellow", "pink"}},
	{color = "orange", roof = "black", door = "white", names = {"Paul", "Lina", "Noah"}, shirts = {"white", "blue", "red"}},
}
local HAIR = {"black", "orange", "yellow"}

local function clear_entities()
	for _, e in pairs(core.luaentities) do
		if e.name == "city:resident" or e.name == "city:car" then e.object:remove() end
	end
end

local function build(o)
	clear_entities()
	city = {origin = o, houses = {}, roofs = true}
	bonds, opened = {}, {}
	terrain(o)
	-- street with pavements and street lamps
	for x = -6, W + 6 do
		for z = 21, 27 do
			local name = (z == 21 or z == 27) and "color:white" or (z == 24 and x % 4 < 2) and "color:white" or "color:black"
			put(vector.offset(o, x, -1, z), name)
		end
	end
	for x = 2, W, 13 do
		for _, z in ipairs({20, 28}) do
			if x ~= 15 and x ~= 41 then
				put(vector.offset(o, x, 0, z), "fence:black")
				put(vector.offset(o, x, 1, z), "fence:black")
				put(vector.offset(o, x, 2, z), "light:yellow")
			end
		end
	end
	for i, f in ipairs(FAMILIES) do
		local north = i > 2
		local h = {x = o.x + ((i - 1) % 2) * 32, y = o.y, z = o.z + (north and 31 or 17), s = north and 1 or -1,
			color = f.color, roof = f.roof, door = f.door}
		city.houses[i] = h
		house(h)
		-- garden path joins the pavement
		for d = -4, -3 do
			for x = 11, 13 do put(at(h, x, d, -1), "color:white") end
		end
	end
	for _, x in ipairs({-5, 28, W + 5}) do
		for _, z in ipairs({2, 10, 38, 46}) do put(vector.offset(o, x, 0, z), "trees:normal_green") end
		put(vector.offset(o, x, 0, 19), "hdb:benchorange")
	end
	for i, f in ipairs(FAMILIES) do
		local h = city.houses[i]
		for r = 1, 3 do
			local p = at(h, 9 + r * 2, 8)
			core.add_entity(V(p.x, p.y - 0.5 + (r == 3 and 0.7 or 1), p.z), "city:resident", core.serialize({
				name = f.names[r], house = i, role = r,
				texture = outfit(f.shirts[r], r == 2 and "white" or "blue", HAIR[(i + r) % 3 + 1], r == 2 and "green" or "black")}))
		end
	end
	save()
end

local function give_wand(player)
	local inv = player:get_inventory()
	if not inv:contains_item("main", "city:wand") then inv:add_item("main", "city:wand") end
end

local function create(name, pos)
	if building then return end
	building = true
	local x, z = math.floor(pos.x) - 28, math.floor(pos.z) - 24
	local pad = MARGIN + RING
	local start = math.floor(pos.y)
	core.chat_send_player(name, "Building the city, please wait...")
	core.emerge_area(V(x - pad, start - 48, z - pad), V(x + W + pad, start + 48, z + D + pad), function(_, _, remaining)
		if remaining > 0 then return end
		core.after(0, function()
			local o = V(x, ground_level(x, z, start), z)
			build(o)
			building = false
			local player = core.get_player_by_name(name)
			if player then
				player:set_pos(vector.offset(o, 28, 0.5, 24))
				give_wand(player)
				core.chat_send_player(name, "Welcome to your city!")
			end
		end)
	end)
end

-- the city appears by itself the first time the world is opened
core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	core.after(3, function()
		local p = core.get_player_by_name(name)
		if p and not city.origin then create(name, p:get_pos()) end
	end)
end)

-------------------------------------------------------------------------------
-- Wand, menu and command
-------------------------------------------------------------------------------
local function main_menu(name)
	core.show_formspec(name, "city:menu", "size[6,7]" ..
		"button_exit[0.5,0.3;5,1;view;Top view]button_exit[0.5,1.4;5,1;roofs;Show / hide roofs]" ..
		"button_exit[0.5,2.5;5,1;low;Low walls]button_exit[0.5,3.6;5,1;high;High walls]" ..
		"button_exit[0.5,4.7;5,1;day;Set morning]button_exit[0.5,5.8;5,1;night;Set night]")
end
local function use_wand(stack, player, pointed)
	if pointed.type == "object" then
		local e = pointed.ref:get_luaentity()
		if e and e.name == "city:resident" then resident_menu(player, e) end
	elseif pointed.type == "node" then
		local label = activity(pointed.under)
		if label then
			order(player, {pos = pointed.under, label = label})
		else
			order(player, {pos = pointed.above, label = "Go here", floor = true})
		end
	else
		main_menu(player:get_player_name())
	end
	return stack
end
core.register_craftitem("city:wand", {
	description = "City wand (control residents)",
	inventory_image = "doors.png^[colorize:#FFFF00:120",
	stack_max = 1,
	on_use = use_wand,
	on_secondary_use = function(stack, player) main_menu(player:get_player_name()) return stack end,
})

core.register_chatcommand("city", {
	params = "[build yes | cars]",
	description = "City menu. 'build yes' rebuilds the city here, 'cars' adds cars.",
	func = function(name, param)
		local player = core.get_player_by_name(name)
		if not player then return false end
		if param == "" then
			give_wand(player)
			main_menu(name)
			return true
		end
		if not core.is_singleplayer() and not core.check_player_privs(name, {server = true}) then
			return false, "You need the 'server' privilege in multiplayer."
		end
		if param == "build yes" then
			create(name, player:get_pos())
			return true
		end
		if param == "cars" and city.origin and core.registered_entities["city:car"] then
			local o = city.origin
			core.add_entity(vector.offset(o, 4, 0.25, 22), "city:car", core.serialize({color = "red", step = 2}))
			core.add_entity(vector.offset(o, 50, 0.25, 26), "city:car", core.serialize({color = "blue", step = 4}))
			return true, "Cars added."
		end
		return false, "Use: /city, /city build yes, /city cars"
	end,
})

core.register_on_player_receive_fields(function(player, form, fields)
	local name = player:get_player_name()
	if form == "city:resident" then
		local self = by_name(target[name])
		if not self then return true end
		if fields.select then selected[name] = self.name_ end
		if fields.stop then
			self.queue = {}
			finish(self)
		end
		for i, s in ipairs(SOCIAL) do
			if fields["social_" .. i] then order(player, {other = self.name_, social = i, label = s[1]}) end
		end
		return true
	elseif form == "city:menu" then
		if fields.day then core.set_timeofday(0.3) end
		if fields.night then core.set_timeofday(0.85) end
		if fields.low or fields.high then
			for _, h in ipairs(city.houses) do walls(h, fields.high ~= nil) end
		end
		if fields.roofs then
			city.roofs = not city.roofs
			for _, h in ipairs(city.houses) do roof(h, city.roofs) end
			save()
		end
		if fields.view then
			view[name] = not view[name]
			if player.set_camera then player:set_camera({mode = view[name] and "third" or "any"}) end
			player:set_eye_offset(V(0, 0, 0), view[name] and V(0, 15, -5) or V(0, 0, 0))
			player:set_fov(view[name] and 50 or 0)
			if view[name] then player:set_look_vertical(0.8) end
		end
		return true
	end
end)
core.register_on_leaveplayer(function(player)
	local n = player:get_player_name()
	selected[n], target[n], view[n] = nil, nil, nil
end)
