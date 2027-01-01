-- Reaching the villagers from the phone, including those too far away to be loaded.
return function(city)
	local core, V = core, city.V

	function city.live_resident(id)
		local resident = city.live[id]
		if resident and resident.object:get_pos() then return resident end
	end

	-- A number that cannot exist: no country code starts with 0, so nobody can be
	-- reached by dialling "00 00". It depends on the home and place in the family,
	-- so it survives a change of first name.
	function city.phone_number(city_id, house_index, role)
		local digits = (((city_id - 1) * 1000 + house_index * 5 + role) * 37) % 10000
		return ("00 00 00 %02d %02d"):format(math.floor(digits / 100), digits % 100)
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

	-- The dating site: two single adults become a couple, `mover` moving in with
	-- `host`. Returns true, then the newcomer who gets the emptied house, if any.
	function city.move_together(player, mover, host)
		local site = city.get_site(mover.city_id)
		if not site or mover.city_id ~= host.city_id
				or not city.can_change_world_settings(player) then
			return false
		end
		local old = city.home_of(site, mover.house, mover.role)
		local new = city.home_of(site, host.house, host.role)
		local family = {}
		for _, who in ipairs(city.identities(site)) do
			if city.home_of(site, who.house, who.role) == old then
				family[#family + 1] = who
			end
		end
		local moved, newcomer = city.move_in(site,
			mover.house, mover.role, host.house, host.role)
		if not moved then return false end
		city.save()

		local h = site.houses[new]
		local home = city.at(h, math.floor(h.width / 2), math.floor(h.depth / 2))
		core.load_area(home)
		for _, who in ipairs(family) do
			local name = city.resident_name(who.house, who.role, site)
			local resident = city.live_resident(site.id .. ":" .. name)
			if resident and not busy(resident, player:get_player_name()) then
				resident.following_player = nil
				stand_at(resident, home.x, home.y + 1, home.z)
			end
		end
		city.settle(site, new)
		if old ~= new then city.settle(site, old) end
		return true, newcomer and city.resident_name(newcomer.house, newcomer.role, site)
	end

	function city.can_match(a, b)
		local site = a.city_id == b.city_id and city.get_site(a.city_id)
		return site and city.compatible(site, a.house, a.role, b.house, b.role)
	end

	function city.send_home(player, resident)
		if busy(resident, player:get_player_name()) then return false end
		resident.following_player = nil
		local site = city.get_site(resident.city_id)
		local house = site and site.houses[city.home_of
			and city.home_of(site, resident.house, resident.role) or resident.house]
		if not house then return false end
		local home = city.at(house,
			math.floor(house.width / 2), math.floor(house.depth / 2))
		core.load_area(home)
		stand_at(resident, home.x, home.y + 1, home.z)
		return true
	end
end
