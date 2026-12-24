return function(city)
	local core, V = core, city.V
	local S = city.S
	local traceback = debug and debug.traceback or function(err) return tostring(err) end
	local families = {
		{color = "white", roof = "red", door = "blue",
			names = {"Alex", "Sam", "Lou"}, genders = {"Male", "Female", "Female"},
			shirts = {"blue", "green", "orange"}},
		{color = "yellow", roof = "black", door = "red",
			names = {"Hugo", "Nina", "Tom"}, genders = {"Male", "Female", "Male"},
			shirts = {"red", "pink", "green"}},
		{color = "pink", roof = "pink", door = "white",
			names = {"Max", "Emma", "Zoe"}, genders = {"Male", "Female", "Female"},
			shirts = {"black", "yellow", "pink"}},
		{color = "orange", roof = "black", door = "white",
			names = {"Paul", "Lina", "Noah"}, genders = {"Male", "Female", "Male"},
			shirts = {"white", "blue", "red"}},
	}
	local plans = {
		{name = "cabin", width = 12, depth = 10, floors = 1},
		{name = "bungalow", width = 18, depth = 14, floors = 1},
		{name = "standard", width = 24, depth = 16, floors = 2},
	}
	local hair = {"black", "orange", "yellow"}
	local mayors_pending = {}

	local function outfit(shirt, pants, hair_color, eyes)
		return "cc_skin_white.png^shirt_" .. shirt .. ".png^pants_" .. pants
			.. ".png^hair_" .. hair_color .. ".png^eyes_" .. eyes .. ".png"
	end

	local function resident_exists(site, block_number, house_index, role)
		local origin = site.blocks[block_number]
		for _, object in ipairs(core.get_objects_inside_radius(origin, 110)) do
			local entity = object:get_luaentity()
			if entity and entity.name == "city:resident" and entity.city_id == site.id
					and entity.house == house_index and entity.role == role then
				return true
			end
		end
		return false
	end

	local function ensure_mayor(site)
		local house = site.houses[3]
		if house and house.color == "pink" and house.roof ~= "pink" then
			house.roof = "pink"
			city.roof(house, site.roofs ~= false)
			city.save()
		end
		if site.mayor_home_version == 1 or mayors_pending[site.id] then return end
		if not house then
			city.log("warning", "Could not assign a home to mayor Elodie for city " .. site.id)
			return
		end
		local origin = (site.blocks or {site.origin})[1]
		local house_center = city.at(house,
			math.floor(house.width / 2), math.floor(house.depth / 2))
		local pos = V(house_center.x, house_center.y + 0.5, house_center.z)
		mayors_pending[site.id] = true

		local function spawn()
			mayors_pending[site.id] = nil
			for _, object in ipairs(core.get_objects_inside_radius(origin, 110)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "city:resident" and entity.city_id == site.id
						and entity.role == 4 then
					city.stop_resident(entity)
					object:set_pos(pos)
					site.mayor_spawned, site.mayor_home_version = true, 1
					city.save()
					return
				end
			end
			local object = core.add_entity(pos, "city:resident", core.serialize({
				name = "Elodie",
				city_id = site.id,
				house = 3,
				role = 4,
				gender = "Female",
				texture = outfit("pink", "white", "black", "green"),
				outfit_color = "pink",
				pants_color = "white",
				hair_color = "black",
			}))
			if object then
				site.mayor_spawned, site.mayor_home_version = true, 1
				city.save()
			else
				city.log("warning", "Could not spawn mayor Elodie for city " .. site.id)
			end
		end

		local ok, err = pcall(core.emerge_area,
			V(pos.x - 2, pos.y - 2, pos.z - 2),
			V(pos.x + 2, pos.y + 2, pos.z + 2),
			function(_, _, remaining)
				if remaining == 0 then core.after(0, spawn) end
			end)
		if not ok then
			mayors_pending[site.id] = nil
			city.log("warning", "Could not load mayor location: " .. tostring(err))
		end
	end

	function city.spawn_cars(site, block_index, automatic)
		if not core.registered_entities["city:car"] then return end
		local block = site.blocks[block_index]
		site.traffic = site.traffic or {}
		local found = {}
		if automatic then
			for _, object in ipairs(core.get_objects_inside_radius(block, 110)) do
				local entity = object:get_luaentity()
				if entity and entity.name == "city:car" and entity.city_id == site.id
						and (entity.block_index or 1) == block_index then
					found[entity.color] = true
				end
			end
		end
		if automatic and site.traffic[block_index] and found.red and found.blue then
			return true
		end
		local first = found.red or core.add_entity(V(block.x + 4,
			block.y + 0.25, block.z + 22), "city:car", core.serialize({
				city_id = site.id, block_index = block_index, color = "red", step = 2,
			}))
		local second = found.blue or core.add_entity(V(block.x + 50,
			block.y + 0.25, block.z + 26), "city:car", core.serialize({
				city_id = site.id, block_index = block_index, color = "blue", step = 4,
			}))
		if not first or not second then
			if first and not found.red then first:remove() end
			if second and not found.blue then second:remove() end
			city.log("warning", "Could not spawn traffic for city block " .. block_index)
			return false
		end
		if automatic then
			site.traffic[block_index] = true
			city.save()
		end
		return true
	end

	local function add_residents(site, first_house, block_number)
		for i, family in ipairs(families) do
			local house_index = first_house + i - 1
			local h = site.houses[house_index]
			for role = 1, 3 do
				if not resident_exists(site, block_number, house_index, role) then
					local x = h.plan == "standard" and 9 + role * 2
						or math.floor(h.width / 2) + (role - 2) * 2
					local d = h.plan == "standard" and 8 or math.floor(h.depth / 2)
					local p = city.at(h, x, d)
					local resident_name = family.names[role]
					if block_number > 1 then
						resident_name = resident_name .. " " .. block_number
					end
					local obj = core.add_entity(V(p.x,
						p.y - 0.5 + (role == 3 and 0.7 or 1), p.z),
						"city:resident", core.serialize({
							name = resident_name,
							city_id = site.id,
							house = house_index,
							role = role,
							gender = family.genders[role],
							texture = outfit(family.shirts[role],
								role == 2 and "white" or "blue",
								hair[(i + role) % #hair + 1],
								role == 2 and "green" or "black"),
							outfit_color = family.shirts[role],
							pants_color = role == 2 and "white" or "blue",
							hair_color = hair[(i + role) % #hair + 1],
						}))
					if not obj then
						city.log("warning", "Could not spawn resident " .. resident_name)
					end
				end
			end
		end
	end

	local function add_house_block(site, origin, block_number, register_site)
		local first_house = #site.houses + 1
		for i, family in ipairs(families) do
			local north = i > 2
			local plan = plans[(i + block_number - 2) % #plans + 1]
			local h = {
				x = origin.x + ((i - 1) % 2) * 32,
				y = origin.y,
				z = origin.z + (north and 31 or 17),
				s = north and 1 or -1,
				plan = plan.name,
				width = plan.width,
				depth = plan.depth,
				floors = plan.floors,
				color = family.color,
				roof = family.roof,
				door = family.door,
			}
			site.houses[#site.houses + 1] = h
			city.build_house(h, site.roofs)
		end
		if register_site then
			city.sites[#city.sites + 1] = site
		end
		add_residents(site, first_house, block_number)
	end

	function city.build_site(origin)
		local id = 1
		for _, existing in ipairs(city.sites) do
			id = math.max(id, existing.id + 1)
		end
		local site = {id = id, origin = origin, houses = {}, blocks = {origin}, roofs = true}
		city.build_environment(origin)
		add_house_block(site, origin, 1, true)
		ensure_mayor(site)
		city.spawn_cars(site, 1, true)
		city.save()
		return site
	end

	local function all_blocks()
		local result = {}
		for _, site in ipairs(city.sites) do
			site.blocks = site.blocks or {site.origin}
			for _, origin in ipairs(site.blocks) do
				result[#result + 1] = {site = site, origin = origin}
			end
		end
		return result
	end

	local function close_site(origin)
		local padding = 34
		local nearest, nearest_distance
		for _, block in ipairs(all_blocks()) do
			local dx = math.abs(origin.x - block.origin.x)
			local dz = math.abs(origin.z - block.origin.z)
			if dx < city.width + padding * 2 and dz < city.depth + padding * 2 then
				local distance = dx * dx + dz * dz
				if not nearest_distance or distance < nearest_distance then
					nearest, nearest_distance = block.site, distance
				end
			end
		end
		return nearest
	end

	local function plot_overlaps(a, b)
		local margin = 8
		return a.x < b.x + city.width + margin
			and a.x + city.width + margin > b.x
			and a.z < b.z + city.depth + margin
			and a.z + city.depth + margin > b.z
	end

	local MAX_EXTENSION_DISTANCE = 64
	local MAX_EXTENSION_HEIGHT_DELTA = 8

	local function extension_candidates(site, requested, requested_y)
		site.blocks = site.blocks or {site.origin}
		local candidates = {}
		for _, block in ipairs(site.blocks) do
			candidates[#candidates + 1] = {
				origin = V(block.x + city.width + 8, block.y, block.z), anchor = block,
			}
			candidates[#candidates + 1] = {
				origin = V(block.x - city.width - 8, block.y, block.z), anchor = block,
			}
			candidates[#candidates + 1] = {
				origin = V(block.x, block.y, block.z + city.depth + 8), anchor = block,
			}
			candidates[#candidates + 1] = {
				origin = V(block.x, block.y, block.z - city.depth - 8), anchor = block,
			}
		end
		table.sort(candidates, function(a, b)
			return vector.distance(a.origin, requested) < vector.distance(b.origin, requested)
		end)

		local blocks = all_blocks()
		local available = {}
		for _, candidate in ipairs(candidates) do
			local dx = candidate.origin.x - requested.x
			local dz = candidate.origin.z - requested.z
			local clear = dx * dx + dz * dz <= MAX_EXTENSION_DISTANCE ^ 2
				and math.abs(candidate.origin.y - requested.y) <= MAX_EXTENSION_HEIGHT_DELTA
				and math.abs(candidate.origin.y - requested_y) <= MAX_EXTENSION_HEIGHT_DELTA
			for _, block in ipairs(blocks) do
				if plot_overlaps(candidate.origin, block.origin) then
					clear = false
					break
				end
			end
			if clear then
				available[#available + 1] = candidate
			end
		end
		return available, blocks
	end

	function city.extend_site(site, origin, anchor)
		local block_number = #site.blocks + 1
		city.build_extension_environment(origin, anchor)
		site.blocks[#site.blocks + 1] = origin
		add_house_block(site, origin, block_number)
		city.spawn_cars(site, block_number, true)
		city.save()
		return true
	end

	function city.get_site(id)
		for _, site in ipairs(city.sites) do
			if site.id == id then return site end
		end
	end

	local function location_available(origin)
		for _, block in ipairs(all_blocks()) do
			if plot_overlaps(origin, block.origin) then return false end
		end
		return true
	end

	function city.create(name, pos)
		if city.building then
			core.chat_send_player(name, S("A city is already being generated."))
			return false
		end
		city.building = true
		local x, z = math.floor(pos.x) - 28, math.floor(pos.z) - 24
		local pad = city.terrain_padding
		local start = math.floor(pos.y)
		core.chat_send_player(name, S("Building the city; this can take a moment..."))

		local function complete(ok, result)
			city.building = false
			if not ok then
				city.log("error", "City generation failed: " .. tostring(result))
				core.chat_send_player(name, S("City generation failed. Check the server log."))
				return
			end
			if not result then
				core.chat_send_player(name,
					S("No clear space is available to expand the nearby village."))
				return
			end

			local player = core.get_player_by_name(name)
			if player then
				local site = result.site
				local block = site.blocks[#site.blocks]
				player:set_pos(V(block.x + 28, block.y + 0.5, block.z + 24))
				city.give_wand(player)
				core.chat_send_player(name, result.expanded
					and S("The nearby village has expanded with a new neighborhood!")
					or S("Welcome to your new city!"))
			end
		end

		local initial_emerge_failed = false
		local ok, err = pcall(core.emerge_area,
			V(x - pad, start - 48, z - pad),
			V(x + city.width + pad,
				start + 48 + city.terrain_clearance, z + city.depth + pad),
			function(_, action, remaining)
				if action == core.EMERGE_CANCELLED or action == core.EMERGE_ERRORED then
					initial_emerge_failed = true
				end
				if remaining ~= 0 then return end
				core.after(0, function()
					if initial_emerge_failed then
						complete(false, "Could not load requested city terrain")
						return
					end
					local ok, result = xpcall(function()
						local origin = V(x, city.get_ground_level(x, z, start), z)
						local nearby = close_site(origin)
						return {origin = origin, nearby = nearby}
					end, traceback)
					if not ok then
						complete(false, result)
						return
					end
					local function build_independent()
						local built, site = xpcall(function()
							if not location_available(result.origin) then return nil end
							return city.build_site(result.origin)
						end, traceback)
						complete(built, built and site and {
							site = site, expanded = false,
						} or nil)
					end

					if not result.nearby then
						build_independent()
						return
					end

					local candidates, blocks = extension_candidates(
						result.nearby, result.origin, start)
					local function try_candidate(index)
						local candidate = candidates[index]
						if not candidate then
							build_independent()
							return
						end
						local expansion = candidate.origin
						local terrain_pad = city.terrain_padding
						local emerge_failed = false
						local emerge_ok, emerge_err = pcall(core.emerge_area,
							V(expansion.x - terrain_pad, expansion.y - 16,
								expansion.z - terrain_pad),
							V(expansion.x + city.width + terrain_pad,
								expansion.y + city.terrain_clearance,
								expansion.z + city.depth + terrain_pad),
							function(_, action, extension_remaining)
								if action == core.EMERGE_CANCELLED or action == core.EMERGE_ERRORED then
									emerge_failed = true
								end
								if extension_remaining ~= 0 then return end
								core.after(0, function()
									if emerge_failed then
										complete(false, "Could not load extension terrain")
										return
									end
									local checked, valid = xpcall(function()
										return city.extension_terrain_valid(
											expansion, blocks, MAX_EXTENSION_HEIGHT_DELTA)
									end, traceback)
									if not checked then
										complete(false, valid)
									elseif not valid then
										try_candidate(index + 1)
									else
										local built, success = xpcall(function()
											return city.extend_site(result.nearby,
												expansion, candidate.anchor)
										end, traceback)
										complete(built, built and success and {
											site = result.nearby, expanded = true,
										} or nil)
									end
								end)
							end)
						if not emerge_ok then
							complete(false, emerge_err)
						end
					end
					try_candidate(1)
				end)
			end)
		if not ok then
			city.building = false
			city.log("error", "Could not emerge city area: " .. tostring(err))
			core.chat_send_player(name,
				S("City generation could not start. Check the server log."))
			return false
		end
		return true
	end

	core.register_on_joinplayer(function(player)
		local name = player:get_player_name()
		core.after(3, function()
			local current = core.get_player_by_name(name)
			if not current then return end
			if #city.sites == 0 then
				city.request_build_confirmation(name)
				return
			end
			for _, site in ipairs(city.sites) do
				site.blocks = site.blocks or {site.origin}
				ensure_mayor(site)
				for block_index = 1, #site.blocks do
					city.spawn_cars(site, block_index, true)
					local current_block = block_index
					local origin = site.blocks[block_index]
					local first_house = (current_block - 1) * #families + 1
					local emerge_ok, emerge_err = pcall(core.emerge_area,
						V(origin.x - 2, origin.y - 2, origin.z - 2),
						V(origin.x + city.width + 2, origin.y + 8,
							origin.z + city.depth + 2),
						function(_, _, remaining)
							if remaining == 0 then
								core.after(0, function()
									add_residents(site, first_house, current_block)
								end)
							end
						end)
					if not emerge_ok then
						city.log("warning", "Could not restore residents for city block "
							.. current_block .. ": " .. tostring(emerge_err))
					end
				end
			end
		end)
	end)

	do
		local function car_texture(color)
			local item = "driftcar:driftcar_nodebox" .. color
			return core.registered_items[item] and item or "color:" .. color
		end

		core.register_entity("city:car", {
			initial_properties = {
				visual = "wielditem",
				textures = {car_texture("red")},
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
				if not site then
					self.object:remove()
					return
				end
				site.blocks = site.blocks or {site.origin}
				local block_index = tonumber(d.block_index) or 1
				if not site.blocks[block_index]
						or (d.color ~= "red" and d.color ~= "blue")
						or (d.step ~= 1 and d.step ~= 2 and d.step ~= 3 and d.step ~= 4) then
					self.object:remove()
					return
				end
				self.city_id, self.block_index, self.color, self.step =
					d.city_id, block_index, d.color, d.step
				self.object:set_properties({textures = {car_texture(self.color)}})
				self.object:set_armor_groups({immortal = 1})
			end,
			get_staticdata = function(self)
				return core.serialize({
					city_id = self.city_id,
					block_index = self.block_index,
					color = self.color,
					step = self.step,
				})
			end,
			on_step = function(self, dtime)
				local site = city.get_site(self.city_id)
				if not site then self.object:remove() return end
				local o = site.blocks[self.block_index]
				if not o then self.object:remove() return end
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
