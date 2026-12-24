return function(city)
	local core, V = core, city.V
	local S = city.S
	local model_names = {
		Male = "character.b3d",
		Female = "character.b3d",
	}
	local appearance_colors = {
		black = "#252525", blue = "#1e88e5", green = "#43a047",
		white = "#eeeeee", orange = "#fb8c00", red = "#e53935",
		yellow = "#fdd835", pink = "#e91e63",
	}
	local appearance_skin_colors = {
		light = "#f4d0ad", medium = "#bd8059", dark = "#70482f",
	}
	local emotions = {
		content = {face = ":|", color = "#FFFFFF", icon = "city_emotion_content.png"},
		happy = {face = ":)", color = "#A5E887", icon = "city_emotion_happy.png"},
		sad = {face = ":(", color = "#80BFFF", icon = "city_emotion_sad.png"},
		tired = {face = "-_-", color = "#B0A0D0", icon = "city_emotion_tired.png"},
		hungry = {face = ":o", color = "#FFD166", icon = "city_emotion_hungry.png"},
		uncomfortable = {
			face = ":/", color = "#FFB36B", icon = "city_emotion_uncomfortable.png",
		},
		lonely = {face = "._.", color = "#80BFFF", icon = "city_emotion_lonely.png"},
		angry = {face = ">:/", color = "#FF7777", icon = "city_emotion_angry.png"},
		focused = {face = "._.", color = "#FFFFFF", icon = "city_emotion_focused.png"},
	}
	local mood_sounds = {
		content = "city_villager_content",
		happy = "city_villager_happy",
		sad = "city_villager_lonely",
		tired = "city_villager_tired",
		hungry = "city_villager_hungry",
		uncomfortable = "city_villager_uncomfortable",
		lonely = "city_villager_lonely",
		angry = "city_villager_angry",
		focused = "city_villager_focused",
	}
	local default_needs = {energy = 100, hunger = 20, hygiene = 20, social = 20}
	local social = {
		{S("Chat"), ":)", 4}, {S("Joke"), S("Ha ha!"), 5}, {S("Hug"), "<3", 7},
		{S("Dance together"), S("Let's dance!"), 8}, {S("Play"), S("My turn!"), 6},
		{S("Give a present"), S("Thank you!"), 10},
		{S("Comfort"), S("I feel better"), 6}, {S("Argue"), S("Grrr!"), -12},
	}
	local opened = {}
	city.social_actions = social
	local traceback = debug and debug.traceback or function(err) return tostring(err) end
	local function model_data(gender)
		return bc_core.registered_player_models[model_names[gender] or model_names.Male]
	end

	function city.resident_id(self)
		return tostring(self.city_id) .. ":" .. self.name_
	end

	local function clamp_need(value, fallback)
		if type(value) ~= "number" then return fallback end
		return math.max(0, math.min(100, value))
	end

	local function load_needs(needs)
		needs = type(needs) == "table" and needs or {}
		return {
			energy = clamp_need(needs.energy, default_needs.energy),
			hunger = clamp_need(needs.hunger, default_needs.hunger),
			hygiene = clamp_need(needs.hygiene, default_needs.hygiene),
			social = clamp_need(needs.social, default_needs.social),
		}
	end

	local function animate(self, name)
		if self.anim == name then return end
		local model = model_data(self.gender)
		local animation = model and model.animations[name]
		if not animation then return end
		self.anim = name
		self.object:set_animation(animation, name == "work" and 24 or 30, 0)
	end
	local function set_yaw(object, yaw)
		object:set_rotation(V(0, yaw, 0))
	end

	local function say(self, text)
		local name = self.role == 4 and ("Elodie\n" .. S("Mayor")) or self.name_
		local emotion = emotions[self.emotion] or emotions.content
		local nametag = name .. " " .. emotion.face
		if text then nametag = nametag .. "\n" .. text end
		self.object:set_properties({
			nametag = nametag,
			nametag_color = self.role == 4 and "#FF69B4" or emotion.color,
		})
		if self.emotion_icon and self.emotion_icon:get_pos() then
			self.emotion_icon:set_properties({textures = {emotion.icon}})
		end
	end

	local function set_emotion(self, emotion, duration)
		if not emotions[emotion] then return end
		self.emotion, self.emotion_timer = emotion, duration or 8
		say(self)
	end

	local function update_emotion(self)
		if self.emotion_timer > 0 then return end
		local needs = self.needs
		local emotion = "content"
		if needs.energy < 20 then
			emotion = "tired"
		elseif needs.hunger > 70 then
			emotion = "hungry"
		elseif needs.hygiene > 80 then
			emotion = "uncomfortable"
		elseif needs.social > 75 then
			emotion = "lonely"
		elseif self.task then
			emotion = "focused"
		end
		if self.emotion ~= emotion then
			self.emotion = emotion
			say(self)
		end
	end

	local function update_needs(self, dtime)
		self.emotion_timer = math.max(0, self.emotion_timer - dtime)
		self.needs_timer = self.needs_timer + dtime
		if self.needs_timer < 1 then return end
		local elapsed = self.needs_timer
		self.needs_timer = 0
		local needs = self.needs
		local sleeping = self.task and self.task.action == "sleep"
		needs.energy = clamp_need(needs.energy + elapsed * (sleeping and 1.5 or -0.035), 100)
		needs.hunger = clamp_need(needs.hunger + elapsed * 0.05, 0)
		needs.hygiene = clamp_need(needs.hygiene + elapsed * 0.03, 0)
		needs.social = clamp_need(needs.social + elapsed * 0.025, 0)
		update_emotion(self)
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
			say(self, S("Someone is already using that"))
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
		say(self, S("I can't get there"))
		return false
	end

	local function bond_key(a, b)
		local first, second = city.resident_id(a), city.resident_id(b)
		return first < second and first .. "+" .. second or second .. "+" .. first
	end

	local function mood(value)
		return value < -10 and S("Angry") or value < 15 and S("Acquaintances")
			or value < 45 and S("Friends") or S("Best friends")
	end

	local function end_task(self)
		local action = self.task and self.task.action
		if action then
			self.last_activity = action
			if action == "sleep" then
				self.needs.energy = 100
			elseif action == "eat" then
				self.needs.hunger = math.max(0, self.needs.hunger - 45)
			elseif action == "cook" then
				self.needs.hunger = math.max(0, self.needs.hunger - 15)
			elseif action == "wash" then
				self.needs.hygiene = 0
			elseif action == "sit" then
				self.needs.energy = math.min(100, self.needs.energy + 8)
			elseif action == "computer" then
				self.needs.social = math.max(0, self.needs.social - 8)
			end
		end
		if self.before then self.object:set_pos(self.before) end
		self.before, self.started, self.task, self.route = nil, false, nil, nil
		self.object:set_rotation(V(0, self.object:get_rotation().y, 0))
		animate(self, "stand")
		update_emotion(self)
		say(self)
	end
	city.stop_resident = function(self)
		self.queue = {}
		end_task(self)
	end

	local function choose_activity(self, site)
		local objects = city.house_objects(site.houses[self.house])
		local hour = core.get_timeofday()
		local night = hour < 0.18 or hour > 0.84
		local needs = self.needs
		local wanted
		if night or needs.energy < 25 then
			local beds = {}
			for _, object in ipairs(objects) do
				if object.action == "sleep" and not activity_reserved(site, object.pos, self) then
					beds[#beds + 1] = object
				end
			end
			if #beds > 0 then
				table.sort(beds, function(a, b)
					return vector.distance(self.object:get_pos(), a.pos)
						< vector.distance(self.object:get_pos(), b.pos)
				end)
				local bed = beds[1]
				return {pos = bed.pos, label = bed.label, action = bed.action}
			end
			wanted = {"sit"}
		elseif needs.hunger > 65 then
			wanted = {"eat", "cook"}
		elseif needs.hygiene > 65 then
			wanted = {"wash"}
		elseif needs.social > 65 then
			local nearby, nearest, nearest_score = site_residents(site), nil, nil
			for _, other in ipairs(nearby) do
				if other ~= self and not other.task and other.pause <= 0 then
					local distance = vector.distance(other.object:get_pos(), self.object:get_pos())
					local score = distance - (city.bonds[bond_key(self, other)] or 0) * 0.05
					if distance < 18 and (not nearest_score or score < nearest_score) then
						nearest, nearest_score = other, score
					end
				end
			end
			if nearest then
				return {other = nearest.name_, social = 1, label = S("Chat")}
			end
			wanted = {"sit", "computer"}
		elseif hour < 0.30 then
			wanted = {"wash"}
		elseif hour > 0.36 and hour < 0.48 then
			wanted = {"cook", "eat"}
		elseif self.role == 3 and hour > 0.48 and hour < 0.72 then
			wanted = {"computer", "sit"}
		else
			wanted = {"computer", "sit", "smell", "wash", "work", "cook", "eat"}
		end

		if night and #wanted == 0 then
			wanted = {"sit"}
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
			table.sort(choices, function(a, b)
				local a_distance = vector.distance(self.object:get_pos(), a.pos)
					+ (a.action == self.last_activity and 8 or 0)
				local b_distance = vector.distance(self.object:get_pos(), b.pos)
					+ (b.action == self.last_activity and 8 or 0)
				return a_distance < b_distance
			end)
			local selected = choices[1]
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

	function city.talk_reply(self, topic)
		if topic == "hello" then
			return self.needs.social > 70
				and S("Hi! I was hoping someone would stop by.")
				or S("Hello! Nice to see you.")
		elseif topic == "how" then
			local needs = self.needs
			if needs.energy < 30 then
				return S("I'm feeling tired. I could use some rest.")
			elseif needs.hunger > 70 then
				return S("I'm getting hungry. I should find something to eat.")
			elseif needs.hygiene > 80 then
				return S("I could use a wash.")
			elseif needs.social > 70 then
				return S("I'd love to chat for a little while.")
			end
			return S("I'm doing well, thanks for asking.")
		elseif topic == "goodbye" then
			return S("Goodbye! See you around.")
		end
	end

	function city.show_talk_menu(player, self, topic)
		local name = player:get_player_name()
		city.target[name] = city.resident_id(self)
		local message = topic and S("@1: @2", self.name_, city.talk_reply(self, topic))
			or S("What would you like to say?")
		core.show_formspec(name, "city:talk",
			bc_core.gui_base(7, 4.2, S("Conversation with @1", self.name_))
			.. "box[0.2,0.65;6.6,3.2;" .. bc_core.gui_panel_color .. "]"
			.. "label[0.5,1;" .. core.formspec_escape(message) .. "]"
			.. "button[0.5,2;1.9,0.7;hello;"
			.. core.formspec_escape(S("Say hello")) .. "]"
			.. "button[2.55,2;1.9,0.7;how;"
			.. core.formspec_escape(S("Ask how they are")) .. "]"
			.. "button_exit[4.6,2;1.9,0.7;goodbye;"
			.. core.formspec_escape(S("Say goodbye")) .. "]"
			.. "button_exit[2.35,3.05;2.3,0.55;close;"
			.. core.formspec_escape(S("Close")) .. "]")
	end

	function city.order(player, task)
		local self = selected_resident(player)
		if not self then
			core.chat_send_player(player:get_player_name(),
				S("Choose a resident with the city wand first."))
		elseif #self.queue < 4 then
			self.queue[#self.queue + 1] = task
		end
	end

	function city.show_resident_menu(player, self)
		local name = player:get_player_name()
		local actor = selected_resident(player)
		city.target[name] = city.resident_id(self)
		local form = bc_core.gui_base(8, 7, self.name_)
			.. "box[0.25,0.65;7.5,6.1;" .. bc_core.gui_panel_color .. "]"
			.. "button_exit[0.3,0.8;3.7,1;select;"
			.. core.formspec_escape(S("Control @1", self.name_)) .. "]"
			.. "button_exit[4,0.8;3.7,1;stop;" .. core.formspec_escape(S("Cancel all")) .. "]"
			.. "button_exit[2.2,1.9;3.7,0.55;talk;"
			.. core.formspec_escape(S("Talk")) .. "]"
		if actor and actor ~= self and actor.city_id == self.city_id then
			form = form .. "label[0.3,2;" .. core.formspec_escape(S("@1 and @2: @3",
				actor.name_, self.name_, mood(city.bonds[bond_key(actor, self)] or 0))) .. "]"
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

	core.register_entity("city:emotion_icon", {
		initial_properties = {
			visual = "sprite",
			textures = {"city_emotion_content.png"},
			visual_size = {x = 0.42, y = 0.42},
			physical = false,
			pointable = false,
			static_save = false,
		},
		on_activate = function(self)
			self.object:set_armor_groups({immortal = 1})
		end,
	})

	core.register_entity("city:resident", {
		initial_properties = {
			visual = "mesh", mesh = model_names.Male,
			textures = bc_core.registered_player_models[model_names.Male].textures,
			visual_size = {x = 0.48, y = 0.48, z = 0.48}, physical = false,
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
			self.gender = info.gender == "Female" and "Female"
				or info.gender == "Male" and "Male"
				or ((#info.name + info.role) % 2 == 0 and "Female" or "Male")
			self.outfit_color = info.outfit_color
				or info.texture:match("shirt_([%a]+)%.png") or "blue"
			self.pants_color = info.pants_color
				or info.texture:match("pants_([%a]+)%.png") or "blue"
			self.hair_color = info.hair_color
				or info.texture:match("hair_([%a]+)%.png") or "black"
			self.skin_color = info.skin_color
				or ({"light", "medium", "dark"})[(#info.name % 3) + 1]
			self.needs = load_needs(info.needs)
			self.needs_timer, self.emotion_timer = 0, 0
			self.voice_timer = math.random(20, 55)
			self.emotion = "content"
			self.half = self.role == 3 and 0.665 or 0.95
			local size = self.role == 3 and 0.34 or 0.48
			local model = model_data(self.gender)
			local outfit_color = appearance_colors[self.outfit_color] or appearance_colors.blue
			local pants_color = appearance_colors[self.pants_color] or appearance_colors.blue
			local skin_color = appearance_skin_colors[self.skin_color]
				or appearance_skin_colors.light
			local textures = {bc_core.character_texture(
				skin_color, outfit_color, pants_color)}
			self.object:set_properties({
				mesh = model_names[self.gender],
				textures = textures,
				visual_size = {x = size, y = size, z = size},
				collisionbox = {-0.3, -self.half, -0.3, 0.3, self.half, 0.3},
			})
			self.object:set_armor_groups({immortal = 1})
			self.emotion_icon = core.add_entity(self.object:get_pos(), "city:emotion_icon")
			if self.emotion_icon then
				self.emotion_icon:set_attach(self.object, "",
					{x = 0, y = 2.1, z = 0}, {x = 0, y = 0, z = 0}, true)
			end
			self.queue, self.wait, self.pause = {}, math.random(2, 8), 0
			animate(self, "stand")
			say(self)
		end,
		on_deactivate = function(self)
			if self.emotion_icon and self.emotion_icon:get_pos() then
				self.emotion_icon:remove()
			end
		end,
		get_staticdata = function(self)
			return core.serialize({
				name = self.name_, city_id = self.city_id,
				house = self.house, role = self.role, texture = self.texture,
				gender = self.gender, outfit_color = self.outfit_color,
				pants_color = self.pants_color, hair_color = self.hair_color,
				skin_color = self.skin_color,
				needs = self.needs,
			})
		end,
		on_rightclick = function(self, player)
			city.show_talk_menu(player, self)
		end,
		on_step = function(self, dtime)
			local site = city.get_site(self.city_id)
			if not site then self.object:remove() return end
			update_needs(self, dtime)
			self.voice_timer = self.voice_timer - dtime
			if self.voice_timer <= 0 then
				self.voice_timer = math.random(35, 75)
				local pos = self.object:get_pos()
				for _, player in ipairs(core.get_connected_players()) do
					if vector.distance(player:get_pos(), pos) <= 14 then
						core.sound_play(mood_sounds[self.emotion] or mood_sounds.content, {
							object = self.object, gain = 0.13, max_hear_distance = 14,
						})
						break
					end
				end
			end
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
				animate(self, "stand")
				say(self, interaction[1])
				if self.time > 2 then say(other, interaction[2]) end
				if self.time > 6 then
					local key = bond_key(self, other)
					city.bonds[key] = math.max(-100,
						math.min(100, (city.bonds[key] or 0) + interaction[3]))
					self.needs.social = math.max(0, self.needs.social - 30)
					other.needs.social = math.max(0, other.needs.social - 30)
					city.save()
					local reaction = interaction[3] < 0 and "angry" or "happy"
					set_emotion(self, reaction, 12)
					set_emotion(other, reaction, 12)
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
					animate(self, "sleep")
					say(self, S("Sleeping"))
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
					local animation = ({
						sit = "sit",
						computer = "computer",
						cook = "cook",
						wash = "wash",
						eat = "eat",
						smell = "work",
					})[task.action] or "work"
					animate(self, animation)
					set_emotion(self, task.action == "sleep" and "tired" or "focused", 8)
					say(self, task.label or S("Working"))
				end
				if self.time > 7 then end_task(self) end
			end
		end,
	})
end
