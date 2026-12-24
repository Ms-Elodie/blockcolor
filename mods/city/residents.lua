return function(city)
	local core, V = core, city.V
	local animations = {
		stand = {x = 26, y = 266},
		walk = {x = 295, y = 320},
		lay = {x = 339, y = 424},
		use = {x = 268, y = 292},
		work = {x = 426, y = 581},
	}
	local social = {
		{"Chat", ":)", 4}, {"Joke", "Ha ha!", 5}, {"Hug", "<3", 7},
		{"Dance together", "Let's dance!", 8}, {"Play", "My turn!", 6},
		{"Give a present", "Thank you!", 10}, {"Comfort", "I feel better", 6},
		{"Argue", "Grrr!", -12},
	}
	local opened = {}
	city.social_actions = social
	local traceback = debug and debug.traceback or function(err) return tostring(err) end

	function city.resident_id(self)
		return tostring(self.city_id) .. ":" .. self.name_
	end

	local function animate(self, name)
		if self.anim == name then return end
		self.anim = name
		self.object:set_animation(animations[name], name == "work" and 24 or 30, 0)
	end
	local function set_yaw(object, yaw)
		object:set_rotation(V(0, yaw, 0))
	end

	local function say(self, text)
		local name = self.role == 4 and "Elodie\nMayor" or self.name_
		self.object:set_properties({
			nametag = text and (name .. "\n" .. text) or name,
			nametag_color = self.role == 4 and "#FF69B4" or "#FFFFFF",
		})
	end

	local function site_residents(site)
		local result, seen = {}, {}
		for _, origin in ipairs(site.blocks or {site.origin}) do
			for _, obj in ipairs(core.get_objects_inside_radius(origin, 110)) do
				local entity = obj:get_luaentity()
				if entity and entity.name == "city:resident" and entity.city_id == site.id
						and not seen[entity] then
					seen[entity] = true
					result[#result + 1] = entity
				end
			end
		end
		return result
	end

	local function resident_named(site, name)
		for _, entity in ipairs(site_residents(site)) do
			if entity.name_ == name then return entity end
		end
	end

	local function activity_reserved(site, pos, except)
		for _, entity in ipairs(site_residents(site)) do
			local task = entity.task
			if entity ~= except and task and task.action and task.pos
					and vector.equals(task.pos, pos) then
				return true
			end
		end
		return false
	end

	local function free(pos)
		local node = core.registered_nodes[core.get_node(pos).name]
		local ground = core.registered_nodes[core.get_node(vector.offset(pos, 0, -1, 0)).name]
		return node and not node.walkable and ground and ground.walkable
	end

	local function feet(self)
		local pos = self.object:get_pos()
		return vector.round(V(pos.x, pos.y - self.half + 0.5, pos.z))
	end

	local function route(from, to)
		local minp = V(math.min(from.x, to.x) - 10, math.min(from.y, to.y) - 1,
			math.min(from.z, to.z) - 10)
		local maxp = V(math.max(from.x, to.x) + 10, math.max(from.y, to.y) + 2,
			math.max(from.z, to.z) + 10)
		local door_positions = core.find_nodes_in_area(minp, maxp, {"group:door", "doors:hidden"})
		local old_nodes = {}
		for i, pos in ipairs(door_positions) do
			old_nodes[i] = core.get_node(pos)
			core.swap_node(pos, {name = "air"})
		end
		local ok, result = xpcall(function()
			return core.find_path(from, to, 32, 1, 1, "A*_noprefetch")
		end, traceback)
		for i, pos in ipairs(door_positions) do core.swap_node(pos, old_nodes[i]) end
		if not ok then
			city.log("error", "Resident path search failed: " .. tostring(result))
			return nil
		end
		return result
	end

	local function go(self, task)
		local site = city.get_site(self.city_id)
		if task.action and task.pos and activity_reserved(site, task.pos, self) then
			say(self, "Someone is already using that")
			return false
		end
		local from = feet(self)
		local goals = {}
		if task.floor then
			goals[1] = task.pos
		else
			local house = site.houses[self.house]
			local floor_y = from.y
			if house and house.plan == "standard" and task.pos.y >= house.y + 3 then
				floor_y = house.y + 3
			end
			for _, offset in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
				goals[#goals + 1] = V(
					task.pos.x + offset[1], floor_y, task.pos.z + offset[2])
			end
			table.sort(goals, function(a, b)
				return vector.distance(from, a) < vector.distance(from, b)
			end)
		end
		for _, goal in ipairs(goals) do
			if free(goal) then
				local path = vector.equals(from, goal) and {goal} or route(from, goal)
				if path then
					self.route, self.task, self.time, self.started = path, task, 0, false
					return true
				end
			end
		end
		say(self, "I can't get there")
		return false
	end

	local function bond_key(a, b)
		local first, second = city.resident_id(a), city.resident_id(b)
		return first < second and first .. "+" .. second or second .. "+" .. first
	end

	local function mood(value)
		return value < -10 and "Angry" or value < 15 and "Acquaintances"
			or value < 45 and "Friends" or "Best friends"
	end

	local function end_task(self)
		if self.before then self.object:set_pos(self.before) end
		self.before, self.started, self.task, self.route = nil, false, nil, nil
		self.object:set_rotation(V(0, self.object:get_rotation().y, 0))
		animate(self, "stand")
		say(self)
	end
	city.stop_resident = function(self)
		self.queue = {}
		end_task(self)
	end

	local function choose_activity(self, site)
		local objects = city.house_objects(site.houses[self.house])
		local hour = core.get_timeofday()
		local wanted
		if hour < 0.18 or hour > 0.84 then
			local beds = {}
			for _, object in ipairs(objects) do
				if object.action == "sleep" then beds[#beds + 1] = object end
			end
			if #beds > 0 then
				local bed = beds[(self.role - 1) % #beds + 1]
				return {pos = bed.pos, label = bed.label, action = bed.action}
			end
			wanted = {}
		elseif hour < 0.30 then
			wanted = {"wash"}
		elseif hour > 0.36 and hour < 0.48 then
			wanted = {"cook", "eat"}
		elseif self.role == 3 and hour > 0.48 and hour < 0.72 then
			wanted = {"computer", "sit"}
		else
			wanted = {"computer", "sit", "smell", "wash", "work", "cook", "eat"}
		end

		if hour > 0.48 and hour < 0.82 and math.random() < 0.25 then
			local nearby = {}
			for _, other in ipairs(site_residents(site)) do
				if other ~= self and not other.task
						and vector.distance(other.object:get_pos(), self.object:get_pos()) < 18 then
					nearby[#nearby + 1] = other
				end
			end
			if #nearby > 0 then
				local other = nearby[math.random(#nearby)]
				return {other = other.name_, social = math.random(1, 2), label = "Chat"}
			end
		end

		local choices = {}
		for _, object in ipairs(objects) do
			for _, action in ipairs(wanted) do
				if object.action == action and not activity_reserved(site, object.pos, self) then
					choices[#choices + 1] = object
				end
			end
		end
		if #choices > 0 then
			local selected = choices[math.random(#choices)]
			return {
				pos = selected.pos,
				label = selected.label,
				action = selected.action,
			}
		end

	end

	local function near_door(pos, radius)
		local rounded = vector.round(pos)
		for _, door_pos in ipairs(core.find_nodes_in_area(
			vector.offset(rounded, -radius, -1, -radius),
			vector.offset(rounded, radius, 1, radius), {"group:door"})) do
			local door = doors.get(door_pos)
			if door and not door:state() then
				door:open()
				opened[core.pos_to_string(door_pos)] = door_pos
			end
		end
	end

	local function somebody_near(pos)
		for _, obj in ipairs(core.get_objects_inside_radius(pos, 3)) do
			local entity = obj:get_luaentity()
			if obj:is_player() or (entity and entity.name == "city:resident") then return true end
		end
		return false
	end

	local door_timer = 0
	core.register_globalstep(function(dtime)
		door_timer = door_timer + dtime
		if door_timer < 0.2 then return end
		door_timer = 0
		for _, player in ipairs(core.get_connected_players()) do near_door(player:get_pos(), 2) end
		for key, pos in pairs(opened) do
			if not somebody_near(pos) then
				local door = doors.get(pos)
				if door then door:close() end
				opened[key] = nil
			end
		end
	end)

	local function selected_resident(player)
		local id = city.selected[player:get_player_name()]
		for _, site in ipairs(city.sites) do
			for _, entity in ipairs(site_residents(site)) do
				if city.resident_id(entity) == id then return entity end
			end
		end
	end
	function city.find_resident(id)
		if not id then return nil end
		for _, site in ipairs(city.sites) do
			for _, entity in ipairs(site_residents(site)) do
				if city.resident_id(entity) == id then return entity end
			end
		end
	end

	function city.order(player, task)
		local self = selected_resident(player)
		if not self then
			core.chat_send_player(player:get_player_name(), "Choose a resident with the city wand first.")
		elseif #self.queue < 4 then
			self.queue[#self.queue + 1] = task
		end
	end

	function city.show_resident_menu(player, self)
		local name = player:get_player_name()
		local actor = selected_resident(player)
		city.target[name] = city.resident_id(self)
		local form = "size[8,7]label[0.3,0.2;" .. core.formspec_escape(self.name_) .. "]"
			.. "button_exit[0.3,0.8;3.7,1;select;Control "
			.. core.formspec_escape(self.name_) .. "]"
			.. "button_exit[4,0.8;3.7,1;stop;Cancel all]"
		if actor and actor ~= self and actor.city_id == self.city_id then
			form = form .. "label[0.3,2;" .. core.formspec_escape(actor.name_ .. " and "
				.. self.name_ .. ": " .. mood(city.bonds[bond_key(actor, self)] or 0)) .. "]"
			for i, item in ipairs(social) do
				form = form .. ("button_exit[%f,%f;3.7,1;social_%d;%s]"):format(
					(i - 1) % 2 * 3.7 + 0.3,
					math.floor((i - 1) / 2) + 2.6,
					i,
					core.formspec_escape(item[1]))
			end
		end
		core.show_formspec(name, "city:resident", form)
	end

	core.register_entity("city:resident", {
		initial_properties = {
			visual = "mesh", mesh = "character.b3d", textures = {"character.png"},
			visual_size = {x = 3.8, y = 3.8}, physical = false,
			collisionbox = {-0.285, -0.95, -0.285, 0.285, 0.95, 0.285},
		},
		on_activate = function(self, data)
			local info = type(data) == "string" and core.deserialize(data)
			if type(info) ~= "table" then
				self.object:remove()
				return
			end
			if info and not info.city_id then info.city_id = 1 end
			local site = info and city.get_site(info.city_id)
			if not site or type(info.house) ~= "number" or not site.houses[info.house]
					or type(info.name) ~= "string" or type(info.texture) ~= "string"
					or (info.role ~= 1 and info.role ~= 2 and info.role ~= 3
						and info.role ~= 4) then
				self.object:remove()
				return
			end
			self.name_, self.city_id, self.house, self.role, self.texture =
				info.name, info.city_id, info.house, info.role, info.texture
			self.half = self.role == 3 and 0.665 or 0.95
			local size = self.role == 3 and 2.66 or 3.8
			self.object:set_properties({
				textures = {self.texture},
				visual_size = {x = size, y = size},
				collisionbox = {-0.3, -self.half, -0.3, 0.3, self.half, 0.3},
			})
			self.object:set_armor_groups({immortal = 1})
			self.queue, self.wait, self.pause = {}, math.random(2, 8), 0
			animate(self, "stand")
			say(self)
		end,
		get_staticdata = function(self)
			return core.serialize({
				name = self.name_, city_id = self.city_id,
				house = self.house, role = self.role, texture = self.texture,
			})
		end,
		on_rightclick = function(self, player)
			city.show_resident_menu(player, self)
		end,
		on_step = function(self, dtime)
			local site = city.get_site(self.city_id)
			if not site then self.object:remove() return end
			if self.pause > 0 then self.pause = math.max(0, self.pause - dtime) return end
			if not self.task then
				self.wait = self.wait + dtime
				if self.wait > 10 then
					self.wait = 0
					local choice = choose_activity(self, site)
					if choice then self.queue[#self.queue + 1] = choice end
				end
				local next_task = table.remove(self.queue, 1)
				if not next_task then return end
				if next_task.other then
					local other = resident_named(site, next_task.other)
					if other then
						next_task.pos = vector.round(other.object:get_pos())
						if go(self, next_task) then other.pause = 30 end
					end
				else
					go(self, next_task)
				end
				return
			end

			local task = self.task
			local next_pos = self.route and self.route[1]
			if next_pos then
				animate(self, "walk")
				near_door(self.object:get_pos(), 1)
				local pos = self.object:get_pos()
				local target_pos = V(next_pos.x, next_pos.y - 0.5 + self.half, next_pos.z)
				local delta = vector.subtract(target_pos, pos)
				local distance, length = vector.length(delta), 2.2 * dtime
				if distance <= length then
					self.object:set_pos(target_pos)
					table.remove(self.route, 1)
				else
					self.object:set_pos(vector.add(pos, vector.multiply(delta, length / distance)))
					set_yaw(self.object, core.dir_to_yaw(delta))
				end
				return
			end

			self.time = self.time + dtime
			if task.other then
				local other = resident_named(site, task.other)
				local interaction = social[task.social or 1]
				if not other or vector.distance(other.object:get_pos(), self.object:get_pos()) > 3 then
					end_task(self)
					return
				end
				other.pause = 1
				set_yaw(other.object, core.dir_to_yaw(
					vector.subtract(self.object:get_pos(), other.object:get_pos())))
				set_yaw(self.object, core.dir_to_yaw(
					vector.subtract(other.object:get_pos(), self.object:get_pos())))
				animate(self, task.social >= 4 and "use" or "stand")
				say(self, interaction[1])
				if self.time > 2 then say(other, interaction[2]) end
				if self.time > 6 then
					local key = bond_key(self, other)
					city.bonds[key] = math.max(-100,
						math.min(100, (city.bonds[key] or 0) + interaction[3]))
					city.save()
					say(other)
					other.pause = 0
					end_task(self)
				end
			elseif task.action == "sleep" then
				if not self.started then
					self.started, self.before = true, self.object:get_pos()
					local direction = core.facedir_to_dir(core.get_node(task.pos).param2)
					self.object:set_pos(vector.offset(task.pos,
						direction.x * 0.5, 0.1 + self.half * 0.3, direction.z * 0.5))
					set_yaw(self.object, core.dir_to_yaw(direction))
					animate(self, "lay")
					say(self, "Zzz")
				end
				local hour = core.get_timeofday()
				if (hour > 0.18 and hour < 0.84 and self.time > 20) or #self.queue > 0 then
					end_task(self)
				end
			elseif task.floor then
				end_task(self)
			else
				if not self.started then
					self.started, self.before = true, self.object:get_pos()
					local facing = vector.subtract(task.pos, feet(self))
					set_yaw(self.object, core.dir_to_yaw(facing))
					if task.action == "sit" then
						self.object:set_pos(vector.offset(self.before, 0, -0.12, 0))
					end
					local animation = (task.action == "computer" or task.action == "sit")
						and "use" or "work"
					animate(self, animation)
					say(self, task.label or "Working")
				end
				if self.time > 7 then end_task(self) end
			end
		end,
	})
end
