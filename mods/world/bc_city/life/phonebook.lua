-- Reaching the villagers from the phone, including those too far away to be loaded.
return function(city)
	local core, V = core, city.V

	function city.live_resident(id)
		local resident = city.live[id]
		if resident and resident.object:get_pos() then return resident end
	end

	-- Every villager of the village, the mayor first.
	function city.contacts()
		local contacts = city.census()
		for _, contact in ipairs(contacts) do
			local resident = city.live_resident(contact.id)
			if resident then
				contact.pos = resident.object:get_pos()
			else
				contact.pos = city.last_seen(contact.id) or contact.home
			end
		end
		return contacts
	end

	-- Loads the area where the villager was last seen, then calls back with them.
	function city.reach(contact, callback)
		local resident = city.live_resident(contact.id)
		if resident then return callback(resident) end
		local places = {city.last_seen(contact.id), contact.home}
		local function try(number)
			local pos = places[number]
			if not pos then return callback(nil) end
			pos = vector.round(pos)
			local loaded = core.forceload_block(pos, true)
			core.emerge_area(V(pos.x - 8, pos.y - 4, pos.z - 8),
				V(pos.x + 8, pos.y + 4, pos.z + 8))
			local attempts = 0
			local function look()
				local found = city.live_resident(contact.id)
				attempts = attempts + 1
				if not found and attempts < 8 then
					core.after(0.5, look)
					return
				end
				if loaded then core.after(10, core.forceload_free_block, pos, true) end
				if found then
					callback(found)
				else
					try(number + 1)
				end
			end
			core.after(0.5, look)
		end
		-- places[1] is nil for a villager who has never been saved.
		try(places[1] and 1 or 2)
	end

	local function busy(resident, name)
		local other = resident.following_player
		return other and other ~= name and core.get_player_by_name(other) ~= nil
	end

	local function stand_at(resident, x, y, z)
		city.stop_resident(resident)
		resident.object:set_pos(V(x, y - 0.5 + resident.half, z))
		city.remember(resident)
	end

	local function clear(x, y, z)
		for height = 0, 1 do
			local node = core.get_node(V(x, y + height, z))
			local def = core.registered_nodes[node.name]
			if not def or def.walkable then return false end
		end
		return true
	end

	-- Brings the villager next to the player, who is then followed.
	function city.call_resident(player, resident)
		local name = player:get_player_name()
		if busy(resident, name) then return false end
		city.stop_resident(resident)
		local pos = player:get_pos()
		if vector.distance(resident.object:get_pos(), pos) > 16 then
			local yaw = player:get_look_horizontal()
			local x = math.floor(pos.x - math.sin(yaw) * 2 + 0.5)
			local z = math.floor(pos.z + math.cos(yaw) * 2 + 0.5)
			local y = math.floor(pos.y + 0.5)
			if not clear(x, y, z) then
				x, z = pos.x, pos.z
			end
			stand_at(resident, x, y, z)
		end
		resident.following_player = name
		resident.follow_retry, resident.pause = 0, 0
		return true
	end

	function city.send_home(player, resident)
		if busy(resident, player:get_player_name()) then return false end
		resident.following_player = nil
		local site = city.get_site(resident.city_id)
		local house = site and site.houses[resident.house]
		if not house then return false end
		local home = city.at(house,
			math.floor(house.width / 2), math.floor(house.depth / 2))
		core.load_area(home)
		stand_at(resident, home.x, home.y + 1, home.z)
		return true
	end
end
