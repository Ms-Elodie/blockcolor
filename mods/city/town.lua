return function(city)
	local core, V = core, city.V
	local traceback = debug and debug.traceback or function(err) return tostring(err) end
	local families = {
		{color = "white", roof = "red", door = "blue",
			names = {"Alex", "Sam", "Lou"}, shirts = {"blue", "green", "orange"}},
		{color = "yellow", roof = "black", door = "red",
			names = {"Hugo", "Nina", "Tom"}, shirts = {"red", "pink", "green"}},
		{color = "pink", roof = "blue", door = "white",
			names = {"Max", "Emma", "Zoe"}, shirts = {"black", "yellow", "pink"}},
		{color = "orange", roof = "black", door = "white",
			names = {"Paul", "Lina", "Noah"}, shirts = {"white", "blue", "red"}},
	}
	local hair = {"black", "orange", "yellow"}

	local function outfit(shirt, pants, hair_color, eyes)
		return "cc_skin_white.png^shirt_" .. shirt .. ".png^pants_" .. pants
			.. ".png^hair_" .. hair_color .. ".png^eyes_" .. eyes .. ".png"
	end

	local function add_residents(site)
		for i, family in ipairs(families) do
			local h = site.houses[i]
			for role = 1, 3 do
				local p = city.at(h, 9 + role * 2, 8)
				local obj = core.add_entity(V(p.x, p.y - 0.5 + (role == 3 and 0.7 or 1), p.z),
					"city:resident", core.serialize({
						name = family.names[role],
						city_id = site.id,
						house = i,
						role = role,
						texture = outfit(family.shirts[role], role == 2 and "white" or "blue",
							hair[(i + role) % #hair + 1], role == 2 and "green" or "black"),
					}))
				if not obj then
					city.log("warning", "Could not spawn resident " .. family.names[role])
				end
			end
		end
	end

	function city.build_site(origin)
		local id = 1
		for _, existing in ipairs(city.sites) do
			id = math.max(id, existing.id + 1)
		end
		local site = {id = id, origin = origin, houses = {}, roofs = true}
		city.build_environment(origin)

		for i, family in ipairs(families) do
			local north = i > 2
			local h = {
				x = origin.x + ((i - 1) % 2) * 32,
				y = origin.y,
				z = origin.z + (north and 31 or 17),
				s = north and 1 or -1,
				color = family.color,
				roof = family.roof,
				door = family.door,
			}
			site.houses[i] = h
			city.build_house(h, site.roofs)
		end

		city.sites[#city.sites + 1] = site
		add_residents(site)
		city.save()
		return site
	end

	function city.get_site(id)
		for _, site in ipairs(city.sites) do
			if site.id == id then return site end
		end
	end

	local function location_available(origin)
		local padding = 34
		for _, site in ipairs(city.sites) do
			local dx = math.abs(origin.x - site.origin.x)
			local dz = math.abs(origin.z - site.origin.z)
			if dx < city.width + padding * 2 and dz < city.depth + padding * 2 then
				return false
			end
		end
		return true
	end

	function city.create(name, pos)
		if city.building then
			core.chat_send_player(name, "A city is already being generated.")
			return false
		end
		city.building = true
		local x, z = math.floor(pos.x) - 28, math.floor(pos.z) - 24
		local pad = 34
		local start = math.floor(pos.y)
		core.chat_send_player(name, "Building the city; this can take a moment...")
		local ok, err = pcall(core.emerge_area,
			V(x - pad, start - 48, z - pad),
			V(x + city.width + pad, start + 48, z + city.depth + pad),
			function(_, _, remaining)
				if remaining ~= 0 then return end
				core.after(0, function()
					local ok, result = xpcall(function()
						local origin = V(x, city.get_ground_level(x, z, start), z)
						if not location_available(origin) then return nil end
						return city.build_site(origin)
					end, traceback)
					city.building = false
					if not ok then
						city.log("error", "City generation failed: " .. tostring(result))
						core.chat_send_player(name, "City generation failed. Check the server log.")
						return
					end
					if not result then
						core.chat_send_player(name,
							"Choose an area far enough from existing villages.")
						return
					end

					local player = core.get_player_by_name(name)
					if player then
						player:set_pos(V(result.origin.x + 28, result.origin.y + 0.5,
							result.origin.z + 24))
						city.give_wand(player)
						core.chat_send_player(name, "Welcome to your new city!")
					end
				end)
			end)
		if not ok then
			city.building = false
			city.log("error", "Could not emerge city area: " .. tostring(err))
			core.chat_send_player(name, "City generation could not start. Check the server log.")
			return false
		end
		return true
	end

	core.register_on_joinplayer(function(player)
		if #city.sites ~= 0 then return end
		local name = player:get_player_name()
		core.after(3, function()
			local current = core.get_player_by_name(name)
			if current and #city.sites == 0 then city.request_build_confirmation(name) end
		end)
	end)

	if core.get_modpath("driftcar") then
		core.register_entity("city:car", {
			initial_properties = {
				visual = "wielditem",
				textures = {"driftcar:driftcar_nodeboxred"},
				visual_size = {x = 1, y = 1},
				physical = false,
				collisionbox = {-0.7, -0.6, -0.7, 0.7, 0.6, 0.7},
			},
			on_activate = function(self, data)
				local d = type(data) == "string" and core.deserialize(data)
				if type(d) ~= "table" then
					self.object:remove()
					return
				end
				local site = city.get_site(d.city_id)
				if not site or (d.color ~= "red" and d.color ~= "blue")
						or (d.step ~= 1 and d.step ~= 2 and d.step ~= 3 and d.step ~= 4) then
					self.object:remove()
					return
				end
				self.city_id, self.color, self.step = d.city_id, d.color, d.step
				self.object:set_properties({textures = {"driftcar:driftcar_nodebox" .. self.color}})
				self.object:set_armor_groups({immortal = 1})
			end,
			get_staticdata = function(self)
				return core.serialize({city_id = self.city_id, color = self.color, step = self.step})
			end,
			on_step = function(self, dtime)
				local site = city.get_site(self.city_id)
				if not site then self.object:remove() return end
				local o = site.origin
				local y = o.y + 0.25
				local loop = {
					V(o.x, y, o.z + 22), V(o.x + city.width, y, o.z + 22),
					V(o.x + city.width, y, o.z + 26), V(o.x, y, o.z + 26),
				}
				local goal = loop[self.step]
				if not goal then
					self.object:remove()
					return
				end
				local p = self.object:get_pos()
				local v = vector.subtract(goal, p)
				local distance, length = vector.length(v), 5 * dtime
				if distance <= length then
					self.object:set_pos(goal)
					self.step = self.step % #loop + 1
					return
				end
				local direction = vector.normalize(v)
				for _, obj in ipairs(core.get_objects_inside_radius(
					vector.add(p, vector.multiply(direction, 2)), 1.3)) do
					if obj ~= self.object then return end
				end
				self.object:set_rotation(V(0, core.dir_to_yaw(direction), 0))
				self.object:set_pos(vector.add(p, vector.multiply(direction, length)))
			end,
		})
	end
end
