return function(city)
	local core, V = core, city.V
	local S = city.S
	local model_names = {
		Male = bc_core.character_models.male,
		Female = bc_core.character_models.female,
	}
	local hair_colors = {
		black = "#252525", brown = "#5d4037", blond = "#e8c15a",
		yellow = "#e8c15a", orange = "#c4651f", red = "#b8461f",
		white = "#eeeeee", pink = "#e0218a", blue = "#1e88e5", green = "#43a047",
	}
	local appearance_colors = {
		black = "#252525", blue = "#1e88e5", green = "#43a047",
		white = "#eeeeee", orange = "#fb8c00", red = "#e53935",
		yellow = "#fdd835", pink = "#e0218a",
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
	local social_symbols = {"...", "...", "<3", "...", "...", "<3", "<3", "!!"}
	local opened = {}
	city.social_actions = social
	local function home_house(self, site)
		return site.houses[city.home_of and city.home_of(site, self.house, self.role)
			or self.house]
	end
	local traceback = debug and debug.traceback or function(err) return tostring(err) end
	local function model_data(gender)
		return bc_core.registered_player_models[model_names[gender] or model_names.Male]
	end

	local function clothes_texture(villager, name, dressed)
		local look = bc_core.looks.villager(villager.gender,
			villager.city_id .. ":" .. villager.house .. ":" .. name)
		local outfit = appearance_colors[villager.outfit_color] or appearance_colors.blue
		local pants = appearance_colors[villager.pants_color] or appearance_colors.blue
		-- At work, villagers wear the uniform of their job.
		local key = dressed and city.uniform_key and city.uniform_key(villager)
		local uniform = key and bc_core.looks.uniforms[key]
		if uniform then
			outfit, pants = uniform.outfit, uniform.pants
			bc_core.looks.wear(look, uniform)
			-- The head of a public service has a hat of their own.
			if city.is_chief and city.is_chief(villager) then
				look.hat, look.ears, look.tail = "chief", "none", "none"
			end
		end
		return bc_core.character_texture(
			appearance_skin_colors[villager.skin_color] or appearance_skin_colors.light,
			outfit, pants,
			hair_colors[villager.hair_color] or hair_colors.black,
			look)
	end

	local function skin_of(name)
		return ({"light", "medium", "dark"})[(#name % 3) + 1]
	end

	-- The head model and texture of a villager of the census, loaded or not.
	function city.portrait(contact)
		if contact.role == 4 then
			return "bc_character_elodie_head.b3d", "bc_character_elodie.png"
		end
		local resident = city.live_resident(contact.id)
		local first_name = contact.first_name or contact.name
		local looks = resident or {
			gender = contact.gender, city_id = contact.city_id, house = contact.house,
			role = contact.role,
			skin_color = skin_of(first_name), outfit_color = contact.outfit_color,
			pants_color = contact.pants_color, hair_color = contact.hair_color,
		}
		local mesh = looks.gender == "Female" and "bc_character_female_head.b3d"
			or "bc_character_male_head.b3d"
		return mesh, clothes_texture(looks,
			resident and resident.name_ or first_name, true)
	end

	-- Puts the work clothes of a villager on, or takes them off.
	function city.set_uniform(self, on)
		on = on == true
		if self.role == 4 or self.role == 3 or (self.uniform_on == true) == on then
			return
		end
		self.uniform_on = on
		self.object:set_properties({
			textures = {clothes_texture(self, self.name_, on)},
		})
	end

	function city.resident_id(self)
		return tostring(self.city_id) .. ":" .. self.name_
	end

	-- The loaded villagers, and where each one was last seen.
	city.live = {}
	local seen = {}

	function city.last_seen(id)
		local pos = seen[id]
		if not pos and city.storage then
			pos = core.string_to_pos(city.storage:get_string("seen:" .. id))
		end
		return pos
	end

	function city.remember(self)
		local pos = self.name_ and self.object:get_pos()
		if not pos then return end
		local id = city.resident_id(self)
		seen[id] = pos
		if city.storage then
			city.storage:set_string("seen:" .. id, core.pos_to_string(pos, 1))
		end
	end

	-- Villagers saved as "Alex 2", or under the first name their house no longer
	-- uses, take the current one and keep their friends and chosen name.
	function city.rename_resident(info)
		if info.role == 4 or not city.resident_name then return end
		local name = city.resident_name(info.house, info.role, city.get_site(info.city_id))
		if city.resident_gender then
			info.gender = city.resident_gender(info.house, info.role,
				city.get_site(info.city_id))
		end
		if info.name == name then return end
		local old = tostring(info.city_id) .. ":" .. info.name
		info.name = name
		local new = tostring(info.city_id) .. ":" .. info.name
		if city.storage then
			for _, key in ipairs({"name:", "seen:"}) do
				local saved = city.storage:get_string(key .. old)
				if saved ~= "" then
					city.storage:set_string(key .. new, saved)
					city.storage:set_string(key .. old, "")
				end
			end
		end
		local renamed = {}
		for key, value in pairs(city.bonds) do
			local first, second = key:match("^(.-)%+(.*)$")
			if first == old or second == old then
				first = first == old and new or first
				second = second == old and new or second
				if second < first then first, second = second, first end
				renamed[#renamed + 1] = {key, first .. "+" .. second, value}
			end
		end
		for _, bond in ipairs(renamed) do
			city.bonds[bond[1]], city.bonds[bond[2]] = nil, bond[3]
		end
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

	-- The mayor keeps "Elodie" as identifier; this is the name players see.
	function city.mayor_name()
		local saved = city.storage and city.storage:get_string("mayor_name")
		return saved and saved ~= "" and saved or "Elodie"
	end

	local function clean_name(text)
		text = tostring(text or ""):gsub("%c", " ")
		text = text:match("^%s*(.-)%s*$")
		local count, result = 0, {}
		for letter in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
			count = count + 1
			if count > 20 then break end
			result[count] = letter
		end
		return table.concat(result)
	end

	-- An empty name gives the original one back.
	function city.set_mayor_name(text)
		if city.storage then
			city.storage:set_string("mayor_name", clean_name(text))
		end
	end

	-- The name chosen for a villager. The first name stays their identifier, so
	-- their looks, number and friends do not change.
	local function chosen_name(id)
		local saved = city.storage and city.storage:get_string("name:" .. id)
		return saved ~= "" and saved or nil
	end

	function city.villager_name(id, first_name)
		return chosen_name(id) or first_name
	end

	function city.set_villager_name(id, text)
		if not city.storage then return end
		city.storage:set_string("name:" .. id, clean_name(text))
		local resident = city.live[id]
		if resident and resident.object:get_pos() then city.refresh_nametag(resident) end
	end

	function city.display_name(resident)
		if resident.role == 4 then return city.mayor_name() end
		return city.villager_name(city.resident_id(resident), resident.name_)
	end

	local function say(self, text)
		local is_mayor = self.role == 4
		local name = is_mayor and (city.mayor_name() .. "\n" .. S("Mayor")) or ""
		local emotion = emotions[self.emotion] or emotions.content
		-- Only the mayor and renamed villagers show their name.
		local nametag = is_mayor and (name .. " " .. emotion.face)
			or self.name_ and chosen_name(city.resident_id(self)) or ""
		if text then nametag = nametag == "" and text or nametag .. "\n" .. text end
		self.object:set_properties({
			nametag = nametag,
			nametag_color = is_mayor and "#FF69B4" or emotion.color,
		})
		if self.emotion_icon and self.emotion_icon:get_pos() then
			self.emotion_icon:set_properties({textures = {emotion.icon}})
		end
	end

	function city.refresh_nametag(self) say(self) end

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
				if entity and entity.name == "bc_city:resident" and entity.city_id == site.id
						and not seen[entity] then
					seen[entity] = true
					result[#result + 1] = entity
				end
			end
		end
		return result
	end

	local join_greetings = {}
	local greeting_sequence = 0
	function city.greet_player(name)
		if join_greetings[name] then return end
		greeting_sequence = greeting_sequence + 1
		local token = greeting_sequence
		join_greetings[name] = token
		local attempts = 0
		local function find_mayor()
			local player = core.get_player_by_name(name)
			if not player or join_greetings[name] ~= token then return end
			for _, site in ipairs(city.sites) do
				for _, resident in ipairs(site_residents(site)) do
					if resident.role == 4 and city.chat_greeting then
						core.chat_send_player(name, S("@1: @2", city.display_name(resident),
							city.chat_greeting(resident, name)))
						return
					end
				end
			end
			attempts = attempts + 1
			if attempts < 24 then
				core.after(5, find_mayor)
			else
				join_greetings[name] = nil
			end
		end
		core.after(5, find_mayor)
	end

	core.register_on_joinplayer(function(player)
		city.greet_player(player:get_player_name())
	end)

	core.register_on_leaveplayer(function(player)
		join_greetings[player:get_player_name()] = nil
	end)

	local function elodie_chat_help()
		return S("Examples: /Elodie bonjour, /Elodie comment vas-tu, "
			.. "/Elodie je suis triste, /Elodie la météo, /Elodie la ville, "
			.. "/Elodie raconte une blague, /Elodie aide-moi, /Elodie follow me, "
			.. "/Elodie hug me.")
	end

	function city.reply_to_chat(name, message)
		if type(message) ~= "string" or message:match("^%s*$") then
			return false, elodie_chat_help()
		end
		local character_count = #(message:gsub("[\128-\191]", ""))
		if character_count > 400 or #message > 1600 then
			return false, S("Please keep your message under 400 characters.")
		end
		if #city.sites == 0 then
			return false, S("@1 is not available until a city has been generated.", city.mayor_name())
		end

		local reply
		if city.is_stop_follow_request(message) then
			city.stop_following(name)
			reply = S("Okay, I'll stay here.")
		elseif city.is_follow_request(message) then
			if not city.follow_player(name) then
				return false, S("@1 is not available right now.", city.mayor_name())
			end
			reply = S("Okay, I'll follow you.")
		elseif city.is_hug_request(message) then
			reply = S("Of course! Here's a friendly virtual hug.")
		elseif city.is_comfort_request(message) then
			reply = S("I'm here with you. Tell me what would help right now.")
		end
		reply = city.custom_reply(message) or reply

		for _, site in ipairs(city.sites) do
			for _, resident in ipairs(site_residents(site)) do
				if resident.role == 4 then
					if city.is_hug_request(message) or city.is_comfort_request(message) then
						resident.needs.social = math.max(0, resident.needs.social - 20)
						set_emotion(resident, "happy", 12)
					end
					core.chat_send_all(S("@1: @2", name, message))
					core.chat_send_all(S("@1: @2", city.display_name(resident),
						reply or city.chat_reply(resident, message)))
					return true
				end
			end
		end
		if city.is_follow_request(message) then
			return false, S("@1 is not available right now.", city.mayor_name())
		end
		core.chat_send_all(S("@1: @2", name, message))
		core.chat_send_all(S("@1: @2", city.mayor_name(),
			reply or city.chat_reply({role = 4, emotion = "content"}, message)))
		return true
	end

	local function elodie_chat_command(name, message)
		if type(message) ~= "string" or message:match("^%s*$") then
			return true, elodie_chat_help()
		end
		return city.reply_to_chat(name, message)
	end
	core.register_chatcommand("Elodie", {
		params = "<message>",
		description = S("Chat with Mayor Elodie."),
		func = elodie_chat_command,
	})
	core.register_chatcommand("elodie", {
		params = "<message>",
		description = S("Chat with Mayor Elodie."),
		func = elodie_chat_command,
	})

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

	local function nearby_residents(self, pos)
		local result = {}
		for _, object in ipairs(core.get_objects_inside_radius(pos, 3)) do
			local entity = object:get_luaentity()
			if entity and entity ~= self and entity.name == "bc_city:resident"
					and entity.city_id == self.city_id then
				result[#result + 1] = entity
			end
		end
		return result
	end

	local function resident_separation(first, second)
		local first_radius = first.role == 3 and 0.45 or 0.65
		local second_radius = second.role == 3 and 0.45 or 0.65
		return first_radius + second_radius + 0.2
	end

	local function can_move_without_overlap(self, from, to)
		for _, other in ipairs(nearby_residents(self, from)) do
			local other_pos = other.object:get_pos()
			local vertical_gap = math.abs(to.y - other_pos.y)
			local min_vertical_gap = self.half + (other.half or 0.95)
			if vertical_gap < min_vertical_gap then
				local dx, dz = to.x - other_pos.x, to.z - other_pos.z
				local min_distance = resident_separation(self, other)
				local next_distance = math.sqrt(dx * dx + dz * dz)
				if next_distance < min_distance then
					local old_dx, old_dz = from.x - other_pos.x, from.z - other_pos.z
					local old_distance = math.sqrt(old_dx * old_dx + old_dz * old_dz)
					if next_distance <= old_distance then return false end
				end
			end
		end
		return true
	end

	local function move_target(self, pos, destination, step)
		if vector.distance(pos, destination) <= step
				and can_move_without_overlap(self, pos, destination) then
			return destination
		end
		local direction = vector.direction(pos, destination)
		local avoidance = V(0, 0, 0)
		for _, other in ipairs(nearby_residents(self, pos)) do
			local other_pos = other.object:get_pos()
			if math.abs(pos.y - other_pos.y) < self.half + (other.half or 0.95) then
				local dx, dz = pos.x - other_pos.x, pos.z - other_pos.z
				local distance = math.sqrt(dx * dx + dz * dz)
				local min_distance = resident_separation(self, other) + 0.8
				if distance > 0 and distance < min_distance then
					local strength = (min_distance - distance) / min_distance
					avoidance.x = avoidance.x + dx / distance * strength
					avoidance.z = avoidance.z + dz / distance * strength
				end
			end
		end
		local steered = vector.add(direction, vector.multiply(avoidance, 1.5))
		if vector.length(steered) == 0 then return nil end
		steered = vector.normalize(steered)
		local candidate = vector.add(pos, vector.multiply(steered, step))
		if can_move_without_overlap(self, pos, candidate) then
			return candidate
		end

		local sideways = V(-direction.z, 0, direction.x)
		for _, sign in ipairs({1, -1}) do
			local detour = vector.add(direction, vector.multiply(sideways, sign))
			detour = vector.normalize(detour)
			candidate = vector.add(pos, vector.multiply(detour, step))
			if can_move_without_overlap(self, pos, candidate) then
				return candidate
			end
		end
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
		local door_positions = core.find_nodes_in_area(minp, maxp, {"group:door", "bc_doors:hidden"})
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
		-- Colleagues share their locker.
		if task.action and task.action ~= "locker" and task.pos
				and activity_reserved(site, task.pos, self) then
			return false
		end
		local from = feet(self)
		local goals = {}
		if task.follow then
			local player = core.get_player_by_name(self.following_player)
			if not player then return false end
			local player_pos = player:get_pos()
			local player_floor = math.floor(player_pos.y)
			local center_x, center_z = math.floor(player_pos.x + 0.5),
				math.floor(player_pos.z + 0.5)
			for _, offset in ipairs({
				{2, 0}, {-2, 0}, {0, 2}, {0, -2},
				{2, 2}, {2, -2}, {-2, 2}, {-2, -2},
			}) do
				goals[#goals + 1] = V(center_x + offset[1], player_floor,
					center_z + offset[2])
			end
		elseif task.floor then
			goals[1] = task.pos
		else
			local house = home_house(self, site)
			local floor_y = from.y
			if house and house.plan == "standard" then
				if task.pos.y >= house.y + 3 then
					floor_y = house.y + 3
				elseif from.y >= house.y + 3 then
					floor_y = house.y
				end
			end
			local spacing = task.other and 2 or 1
			for _, offset in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
				goals[#goals + 1] = V(
					task.pos.x + offset[1] * spacing, floor_y,
					task.pos.z + offset[2] * spacing)
			end
			table.sort(goals, function(a, b)
				return vector.distance(from, a) < vector.distance(from, b)
			end)
			-- A sink, a fridge or a wardrobe is used from its front.
			local back = not task.other and city.fixture_back(task.pos)
			if back then
				table.insert(goals, 1, V(task.pos.x - back.x, floor_y, task.pos.z - back.z))
			end
		end
		for _, goal in ipairs(goals) do
			if free(goal) then
				-- The engine search is too short-sighted to cross the village.
				local far = city.walk_route and from.y == goal.y
					and math.abs(from.x - goal.x) + math.abs(from.z - goal.z) > 24
				local path
				if far then
					path = city.walk_route(from, goal)
				else
					path = vector.equals(from, goal) and {goal} or route(from, goal)
				end
				if path and city.jaywalks and from.y == goal.y and city.jaywalks(path) then
					path = city.walk_route(from, goal) or path
				end
				if path then
					self.route, self.task, self.time, self.started = path, task, 0, false
					return true
				end
			end
		end
		return false
	end

	local function bond_key(a, b)
		local first, second = city.resident_id(a), city.resident_id(b)
		return first < second and first .. "+" .. second or second .. "+" .. first
	end

	local function friendship(a, b)
		return city.friendship and city.friendship(a, b)
			or city.bonds[bond_key(a, b)] or 0
	end

	local function mood(value)
		return value < -10 and S("Angry") or value < 15 and S("Acquaintances")
			or value < 45 and S("Friends") or S("Best friends")
	end

	local function end_task(self)
		-- A cancelled or unreachable activity must not satisfy any need.
		local action = self.started and self.task and self.task.action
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
		self.object:set_properties({
			collisionbox = {-0.3, -self.half, -0.3, 0.3, self.half, 0.3},
		})
		if self.before then self.object:set_pos(self.before) end
		self.before, self.started, self.task, self.route, self.blocked_time =
			nil, false, nil, nil, 0
		self.object:set_rotation(V(0, self.object:get_rotation().y, 0))
		animate(self, "stand")
		update_emotion(self)
		say(self)
	end
	city.stop_resident = function(self)
		self.queue = {}
		if self.trip then city.cancel_trip(self) end
		end_task(self)
	end
	city.resident_go, city.resident_animate = go, animate

	-- Idle villagers nearby dance along with the player.
	city.join_dance = function(player, dance)
		local center = player:get_pos()
		for _, object in ipairs(core.get_objects_inside_radius(center, 7)) do
			local self = object:get_luaentity()
			if self and self.name == "bc_city:resident"
					and not (self.task or self.riding or self.trip) then
				self.dancing, self.pause = 12, math.max(self.pause or 0, 12)
				set_yaw(object, core.dir_to_yaw(
					vector.subtract(center, object:get_pos())))
				animate(self, dance)
			end
		end
	end

	-- Villagers who see the player wave answer.
	city.wave_back = function(player)
		local center = player:get_pos()
		for _, object in ipairs(core.get_objects_inside_radius(center, 7)) do
			local self = object:get_luaentity()
			if self and self.name == "bc_city:resident"
					and not (self.task or self.riding or self.trip) then
				self.dancing, self.pause = 2.5, math.max(self.pause or 0, 3)
				set_yaw(object, core.dir_to_yaw(
					vector.subtract(center, object:get_pos())))
				animate(self, "dance_wave")
				set_emotion(self, "happy", 3)
				say(self, S("Hello!"))
				core.after(3, function()
					if self.object:get_pos() then say(self) end
				end)
			end
		end
	end

	local function unstick_resident(self)
		if not self or not self.object or not self.object:get_pos() then
			return false
		end

		local function find_position(center)
			local base = vector.round(center)
			for radius = 1, 5 do
				for x = -radius, radius do
					for z = -radius, radius do
						if math.max(math.abs(x), math.abs(z)) == radius then
							local candidate = V(base.x + x, base.y, base.z + z)
							if free(candidate) then
								local available = true
								for _, other in ipairs(nearby_residents(self, candidate)) do
									local other_pos = other.object:get_pos()
									local vertical_gap = math.abs(
										candidate.y - (other_pos.y - (other.half or 0.95) + 0.5))
									local dx, dz = candidate.x - other_pos.x,
										candidate.z - other_pos.z
									if vertical_gap < self.half + (other.half or 0.95)
											and math.sqrt(dx * dx + dz * dz)
												< resident_separation(self, other) then
										available = false
										break
									end
								end
								if available then return candidate end
							end
						end
					end
				end
			end
		end

		if self.before then self.object:set_pos(self.before) end
		local pos = self.object:get_pos()
		local target = find_position(feet(self))
		if not target then
			local site = city.get_site(self.city_id)
			local house = site and home_house(self, site)
			if house then
				target = find_position(city.at(house,
					math.floor(house.width / 2), math.floor(house.depth / 2)))
			end
		end
		if not target then return false end

		self.before, self.started, self.task, self.route = nil, false, nil, nil
		self.blocked_time, self.pause = 0, 2
		local target_pos = V(target.x, target.y - 0.5 + self.half, target.z)
		self.object:set_pos(target_pos)
		animate(self, "stand")
		update_emotion(self)
		say(self)
		return true
	end

	function city.follow_player(name)
		if not core.get_player_by_name(name) then return false end
		for _, site in ipairs(city.sites) do
			for _, resident in ipairs(site_residents(site)) do
				if resident.role == 4 then
					city.stop_resident(resident)
					resident.following_player = name
					resident.follow_retry = 0
					resident.pause = 0
					return true
				end
			end
		end
		return false
	end

	function city.stop_following(name)
		for _, site in ipairs(city.sites) do
			for _, resident in ipairs(site_residents(site)) do
				if resident.role == 4 and resident.following_player == name then
					resident.following_player = nil
					resident.follow_retry = 0
					resident.pause = 0
					if resident.task and resident.task.follow then
						city.stop_resident(resident)
					end
					return true
				end
			end
		end
		return false
	end

	-- The hovercraft keeps its driver in "player".
	local function driver_of(entity)
		return entity.driver or entity.player
	end

	-- The vehicle the player is driving, if its passenger seat is free.
	local function ride_seat(player)
		local car = player:get_attach()
		local entity = car and car:get_luaentity()
		if not entity or not driver_of(entity) or not entity.passenger_seat then
			return nil
		end
		local passenger = entity.passenger
		if passenger and passenger.riding == car and passenger.object:get_pos() then
			return nil
		end
		return car, entity
	end
	city.ride_seat = ride_seat

	function city.board_passenger(self, player)
		local car, entity = ride_seat(player)
		if not car or self.riding
				or vector.distance(self.object:get_pos(), car:get_pos()) > 8 then
			return false
		end
		city.stop_resident(self)
		self.riding, entity.passenger = car, self
		-- Behind the driver; y is the surface the passenger rests on. A sitting
		-- body rests higher above its origin than the feet below it.
		local seat = entity.passenger_seat
		local height = self.half * 10 - (seat.pose == "stand" and 0 or 2.2)
		self.object:set_attach(car, "",
			{x = seat.x or 0, y = seat.y + height, z = seat.z or 0},
			{x = 0, y = seat.yaw or 0, z = 0})
		animate(self, seat.pose or "sit")
		say(self)
		return true
	end

	local function open_space(pos)
		for height = 0, 1 do
			local node = core.get_node(vector.round(vector.offset(pos, 0, height, 0)))
			local def = core.registered_nodes[node.name]
			if def and def.walkable then return false end
		end
		return true
	end

	-- Stays aboard while somebody drives, then steps out next to the car.
	local function ride(self)
		local car = self.riding
		local entity = car:get_luaentity()
		local pos = car:get_pos()
		if pos then self.ride_pos, self.ride_yaw = pos, car:get_yaw() end
		if pos and entity and driver_of(entity) and self.object:get_attach() then return end
		self.riding = nil
		if entity then entity.passenger = nil end
		self.object:set_detach()
		if self.ride_pos then
			local yaw = self.ride_yaw
			local side = V(math.cos(yaw) * 1.3, 0, math.sin(yaw) * 1.3)
			local ground = vector.offset(self.ride_pos, 0, -0.25, 0)
			local target = self.ride_pos
			for _, sign in ipairs({1, -1}) do
				local beside = vector.offset(ground, side.x * sign, 0, side.z * sign)
				if open_space(beside) then target = beside break end
			end
			self.object:set_pos(vector.offset(target, 0, self.half - 0.5, 0))
		end
		animate(self, "stand")
		self.pause, self.follow_retry = 2, 0
	end

	local function choose_activity(self, site)
		local objects = city.house_objects(home_house(self, site))
		local hour = core.get_timeofday()
		local night = hour < 0.18 or hour > 0.84
		local needs = self.needs
		local planned = city.schedule_task
			and city.schedule_task(self, site, objects, hour)
		if planned then return planned end
		local wanted
		if night or needs.energy < 25 then
			local beds = {}
			local child = self.role == 3
			for _, object in ipairs(objects) do
				-- The double bed belongs to the parents.
				if object.action == "sleep" and not (child and object.double)
						and not activity_reserved(site, object.pos, self) then
					beds[#beds + 1] = object
				end
			end
			if #beds > 0 then
				table.sort(beds, function(a, b)
					if a.double ~= b.double then return a.double end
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
					local score = distance - friendship(self, other) * 0.2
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

	local function door_is_public(pos)
		local meta = core.get_meta(pos)
		return not core.is_protected(pos, "")
			and not core.is_protected(vector.offset(pos, 0, 1, 0), "")
			and meta:get_string("owner") == ""
			and meta:get_string("doors_owner") == ""
	end

	local function near_door(pos, radius)
		local rounded = vector.round(pos)
		for _, door_pos in ipairs(core.find_nodes_in_area(
			vector.offset(rounded, -radius, -1, -radius),
			vector.offset(rounded, radius, 1, radius), {"group:door"})) do
			local door = doors.get(door_pos)
			if door and door_is_public(door_pos) and not door:state() and door:open() then
				opened[core.pos_to_string(door_pos)] = door_pos
			end
		end
	end

	local function somebody_near(pos)
		for _, obj in ipairs(core.get_objects_inside_radius(pos, 3)) do
			local entity = obj:get_luaentity()
			if obj:is_player() or (entity and entity.name == "bc_city:resident") then return true end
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
				if door and door_is_public(pos) then door:close() end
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

	-- How a parent talks about who they are and who they love.
	local function about_couple(self)
		if not city.couple then return end
		local orientation, partner, partner_gender = city.couple(self.house, self.role,
			city.get_site and city.get_site(self.city_id))
		if not orientation then return end
		if partner then
			partner = city.villager_name(self.city_id .. ":" .. partner, partner)
		end
		if orientation == "gay" then
			return partner and S("I'm gay, and my husband @1 and I are very happy.", partner)
				or S("I'm gay, and proud to be myself.")
		elseif orientation == "lesbian" then
			return partner and S("I'm a lesbian, and my wife @1 and I are very happy.", partner)
				or S("I'm a lesbian, and proud to be myself.")
		elseif orientation == "bi" then
			if partner and partner_gender == "Male" then
				return S("I'm bisexual, and I love my husband @1.", partner)
			end
			return partner and S("I'm bisexual, and I love my wife @1.", partner)
				or S("I'm bisexual, and proud to be myself.")
		elseif orientation == "trans" then
			return partner
				and S("Since my transition I feel truly myself, with my husband @1 by my side.",
					partner)
				or S("Since my transition I feel truly myself.")
		elseif partner then
			return partner_gender == "Female"
				and S("My wife @1 and I are very happy.", partner)
				or S("My husband @1 and I are very happy.", partner)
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
			local couple = about_couple(self)
			if couple then
				return S("I'm doing well, thanks for asking.") .. " " .. couple
			end
			return S("I'm doing well, thanks for asking.")
		elseif topic == "goodbye" then
			return S("Goodbye! See you around.")
		end
	end

	function city.show_talk_menu(player, self, topic, chat_reply)
		local name = player:get_player_name()
		city.target[name] = city.resident_id(self)
		local message = chat_reply
			or topic and S("@1: @2", city.display_name(self), city.talk_reply(self, topic))
			or self.role == 4 and S("Type /Elodie followed by your message in chat.")
			or S("What would you like to say?")
		core.show_formspec(name, "bc_city:talk",
			bc_core.gui_base(7, 4.8, S("Conversation with @1", city.display_name(self)))
			.. "box[0.2,0.65;6.6,3.85;" .. bc_core.gui_panel_color .. "]"
			.. "textarea[0.5,0.8;6.0,0.9;;;"
			.. core.formspec_escape(message) .. "]"
			.. "button[0.5,1.9;1.9,0.65;hello;"
			.. core.formspec_escape(S("Say hello")) .. "]"
			.. "button[2.55,1.9;1.9,0.65;how;"
			.. core.formspec_escape(S("Ask how they are")) .. "]"
			.. "button_exit[4.6,1.9;1.9,0.65;goodbye;"
			.. core.formspec_escape(S("Say goodbye")) .. "]"
			.. (not self.riding and ride_seat(player)
				and "button_exit[2,2.75;3,0.65;ride;"
					.. core.formspec_escape(S("Ride with me")) .. "]" or "")
			.. "button_exit[2.35,3.65;2.3,0.55;close;"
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
		local form = bc_core.gui_base(8, 7, city.display_name(self))
			.. "box[0.25,0.65;7.5,6.1;" .. bc_core.gui_panel_color .. "]"
			.. "button_exit[0.3,0.8;3.7,1;select;"
			.. core.formspec_escape(S("Control @1", city.display_name(self))) .. "]"
			.. "button_exit[4,0.8;3.7,1;stop;" .. core.formspec_escape(S("Cancel all")) .. "]"
			.. "button_exit[2.2,1.9;3.7,0.55;talk;"
			.. core.formspec_escape(S("Talk")) .. "]"
		if actor and actor ~= self and actor.city_id == self.city_id then
			form = form .. "label[0.3,2;" .. core.formspec_escape(S("@1 and @2: @3",
				city.display_name(actor), city.display_name(self),
				mood(friendship(actor, self)))) .. "]"
			for i, item in ipairs(social) do
				form = form .. ("button_exit[%f,%f;3.7,1;social_%d;%s]"):format(
					(i - 1) % 2 * 3.7 + 0.3,
					math.floor((i - 1) / 2) + 2.6,
					i,
					core.formspec_escape(item[1]))
			end
		end
		core.show_formspec(name, "bc_city:resident", form)
	end

	core.register_entity("bc_city:emotion_icon", {
		initial_properties = {
			visual = "sprite",
			textures = {"city_emotion_content.png"},
			visual_size = {x = 0.22, y = 0.22},
			physical = false,
			pointable = false,
			static_save = false,
		},
		on_activate = function(self)
			self.object:set_armor_groups({immortal = 1})
		end,
	})

	core.register_entity("bc_city:resident", {
		initial_properties = {
			visual = "mesh", mesh = model_names.Male,
			textures = bc_core.registered_player_models[model_names.Male].textures,
			visual_size = {x = 3.8, y = 3.8, z = 3.8}, physical = true,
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
			local home = info and site and type(info.house) == "number" and city.home_of
				and city.home_of(site, info.house, info.role) or info and info.house
			if not site or type(info.house) ~= "number" or not site.houses[home]
					or type(info.name) ~= "string" or type(info.texture) ~= "string"
					or (info.role ~= 1 and info.role ~= 2 and info.role ~= 3
						and info.role ~= 4) then
				self.object:remove()
				return
			end
			if info.role ~= 4 and (city.resident_present
						and not city.resident_present(site, info.house, info.role)
					or not city.resident_present and city.population_limit
						and city.resident_population_index(info.house, info.role)
							> city.population_limit) then
				self.object:remove()
				return
			end
			city.rename_resident(info)
			-- A district that was not loaded gets its villagers spawned again:
			-- drop the copy when the same villager is already here.
			if city.live_resident and city.live_resident(
					city.resident_id({city_id = info.city_id, name_ = info.name})) then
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
			self.skin_color = info.skin_color or skin_of(info.name)
			self.needs = load_needs(info.needs)
			self.needs_timer, self.emotion_timer = 0, 0
			self.voice_timer = math.random(20, 55)
			self.emotion = "content"
			self.half = self.role == 3 and 0.665 or 0.95
			local size = self.role == 3 and 2.66 or 3.8
			local model = model_data(self.gender)
			self.uniform_on = info.uniform_on == true
			local textures = {clothes_texture(self, self.name_, self.uniform_on)}
			local mesh = model_names[self.gender]
			if self.role == 4 then -- Mayor Elodie has her own look
				mesh, textures = "bc_character_elodie.b3d", {"bc_character_elodie.png"}
			end
			self.object:set_properties({
				mesh = mesh,
				textures = textures,
				visual_size = {x = size, y = size, z = size},
				collisionbox = {-0.3, -self.half, -0.3, 0.3, self.half, 0.3},
				-- The name tag follows the selection box: keep it above the ears.
				selectionbox = {-0.3, -self.half, -0.3,
					0.3, self.half + (self.role == 4 and 0.25 or 0), 0.3},
			})
			self.object:set_armor_groups({immortal = 1})
			-- Unloaded during an outing: start again from the front door.
			local home = info.trip_home
			if type(home) == "table" and type(home.x) == "number"
					and type(home.y) == "number" and type(home.z) == "number" then
				self.object:set_pos(V(home.x, home.y - 0.5 + self.half, home.z))
			end
			self.emotion_icon = core.add_entity(self.object:get_pos(), "bc_city:emotion_icon")
			if self.emotion_icon then
				self.emotion_icon:set_attach(self.object, "",
					{x = 0, y = self.half + (self.role == 4 and 2.8 or 2.2), z = 0},
					{x = 0, y = 0, z = 0}, true)
			end
			self.queue, self.wait, self.pause = {}, math.random(2, 8), 0
			animate(self, "stand")
			say(self)
			city.live[city.resident_id(self)] = self
		end,
		on_deactivate = function(self)
			if self.trip then city.forget_trip(self) end
			local id = self.name_ and city.resident_id(self)
			if id and city.live[id] == self then city.live[id] = nil end
			if self.emotion_icon and self.emotion_icon:get_pos() then
				self.emotion_icon:remove()
			end
		end,
		get_staticdata = function(self)
			city.remember(self)
			return core.serialize({
				name = self.name_, city_id = self.city_id,
				house = self.house, role = self.role, texture = self.texture,
				gender = self.gender, outfit_color = self.outfit_color,
				pants_color = self.pants_color, hair_color = self.hair_color,
				skin_color = self.skin_color,
				needs = self.needs, uniform_on = self.uniform_on or nil,
				trip_home = self.trip and self.trip.away and self.trip.door or nil,
			})
		end,
		on_rightclick = function(self, player)
			city.show_talk_menu(player, self)
		end,
		on_step = function(self, dtime)
			local site = city.get_site(self.city_id)
			if not site then self.object:remove() return end
			update_needs(self, dtime)
			if self.dancing then
				self.dancing = self.dancing - dtime
				if self.riding or self.task then
					self.dancing = nil
				elseif self.dancing <= 0 then
					self.dancing = nil
					animate(self, "stand")
				end
			end
			-- Whatever took them out of work, nobody keeps their uniform outside.
			if self.uniform_on and not self.trip and city.left_work
					and city.left_work(self) then
				city.set_uniform(self, false)
			end
			if self.riding then ride(self) return end
			if self.following_player and not core.get_player_by_name(self.following_player) then
				self.following_player = nil
				if self.task and self.task.follow then end_task(self) end
			end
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
			if self.trip and not self.task and (self.trip.riding or self.pause <= 0) then
				city.trip_step(self, dtime)
				return
			end
			if self.pause > 0 then self.pause = math.max(0, self.pause - dtime) return end
			if not self.task then
				if self.following_player then
					local player = core.get_player_by_name(self.following_player)
					if not player then
						self.following_player = nil
					else
						-- A follower hops into the car of the player.
						if city.board_passenger(self, player) then return end
						self.follow_retry = (self.follow_retry or 0) - dtime
						if self.follow_retry <= 0 then
							self.follow_retry = 2
							if vector.distance(self.object:get_pos(), player:get_pos()) > 3 then
								go(self, {follow = true, floor = true,
									label = S("Following you")})
							end
						end
						return
					end
				end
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
					if other and not other.trip then
						next_task.pos = vector.round(other.object:get_pos())
						if go(self, next_task) then other.pause = 30 end
					end
				elseif not go(self, next_task) and next_task.schedule then
					-- No way there: stay around the house for a while.
					self.schedule_retry = 6
				end
				return
			end

			local task = self.task
			if task.outing and city.weather == "rain" then
				end_task(self)
				self.wait = 10
				return
			end
			local next_pos = self.route and self.route[1]
			if next_pos then
				animate(self, "walk")
				near_door(self.object:get_pos(), 1)
				local pos = self.object:get_pos()
				local target_pos = V(next_pos.x, next_pos.y - 0.5 + self.half, next_pos.z)
				local delta = vector.subtract(target_pos, pos)
				local distance, length = vector.length(delta), 2.2 * dtime
				local target = move_target(self, pos, target_pos, math.min(distance, length))
				if not target then
					self.blocked_time = (self.blocked_time or 0) + dtime
					if self.blocked_time >= 3 then
						if not unstick_resident(self) then
							end_task(self)
							self.pause = math.max(self.pause, 2)
						end
					end
					return
				end
				self.blocked_time = 0
				self.object:set_pos(target)
				if vector.distance(target, target_pos) < 0.01 then
					table.remove(self.route, 1)
				end
				if not vector.equals(target, pos) then
					set_yaw(self.object, core.dir_to_yaw(vector.subtract(target, pos)))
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
				local symbol = social_symbols[task.social or 1]
				say(self, symbol)
				if self.time > 2 then say(other, symbol) end
				if self.time > 6 then
					local key = bond_key(self, other)
					local gain = interaction[3]
					if gain > 0 and city.shared_hobbies
							and city.shared_hobbies(self, other) > 0 then
						gain = gain + 2
					end
					city.bonds[key] = math.max(-100,
						math.min(100, friendship(self, other) + gain))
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
						direction.x, 0.7, direction.z))
					self.object:set_properties({
						collisionbox = {-0.35, -0.25, -0.35, 0.35, 0.25, 0.35},
					})
					self.object:set_rotation(V(math.pi / 2,
						core.dir_to_yaw(direction), 0))
					animate(self, "stand")
					say(self, "Zz")
				end
				local hour = core.get_timeofday()
				if (hour > 0.18 and hour < 0.84 and self.time > 20) or #self.queue > 0 then
					end_task(self)
				end
			elseif task.floor or task.walk then
				end_task(self)
			else
				if not self.started then
					local spot, ahead
					if task.action == "sit" or task.action == "computer" then
						local node = core.get_node(task.pos)
						spot, ahead = bc_core.free_seat(task.pos, node, self.half,
							self.object:get_pos(), self)
						-- Someone got there first.
						if not spot and bc_core.seat_spot(task.pos, node, self.half) then
							end_task(self)
							return
						end
					end
					self.started, self.before = true, self.object:get_pos()
					local facing = vector.subtract(task.pos, feet(self))
					set_yaw(self.object, core.dir_to_yaw(facing))
					if task.action == "sit" or task.action == "computer" then
						if spot then
							self.object:set_pos(spot)
							set_yaw(self.object, core.dir_to_yaw(ahead))
						elseif task.action == "sit" then
							self.object:set_pos(vector.offset(self.before, 0, -0.12, 0))
						end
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
				end
				-- An evening on a bench or at the cafe lasts a while.
				local duration = task.action == "job" and 20
					or task.action == "locker" and 3
					or task.outing and task.action == "sit" and 40 or 7
				if self.time > duration then
					if task.action == "locker" then city.set_uniform(self, task.dress) end
					end_task(self)
				end
			end
		end,
	})
end
