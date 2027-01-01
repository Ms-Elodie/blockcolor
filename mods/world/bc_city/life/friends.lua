-- Friendships between villagers: colleagues and shared hobbies bring them
-- together, then every chat makes the bond stronger.
return function(city)
	local FRIENDS, BEST = 15, 45
	local HOBBIES = 12
	city.best_friend_value = BEST

	-- Each villager keeps the same two hobbies, numbered from 1 to `count`.
	function city.hobby_indexes(who, count)
		local seed = (who.house or 1) * 5 + who.role * 3
		local first = seed % count
		return first + 1, (first + 2 + seed % 5) % count + 1
	end

	local function shared_hobbies(a, b)
		local a1, a2 = city.hobby_indexes(a, HOBBIES)
		local b1, b2 = city.hobby_indexes(b, HOBBIES)
		return ((a1 == b1 or a1 == b2) and 1 or 0) + ((a2 == b1 or a2 == b2) and 1 or 0)
	end
	city.shared_hobbies = shared_hobbies

	local function id_of(who)
		return who.id or city.resident_id(who)
	end

	-- The score of two villagers: what their chats made of it, or how well they
	-- get on before they ever talked. Children and adults start as strangers.
	function city.friendship(a, b)
		local first, second = id_of(a), id_of(b)
		if second < first then first, second = second, first end
		local saved = city.bonds[first .. "+" .. second]
		if saved then return saved end
		if a.city_id ~= b.city_id or (a.role == 3) ~= (b.role == 3) then return 0 end
		local site = city.get_site(a.city_id)
		local mine = site and city.workplace(site, a)
		local colleagues = mine ~= nil and mine == city.workplace(site, b)
		return shared_hobbies(a, b) * 8 + (colleagues and 10 or 0)
	end

	-- The friends of a villager among `list` (the census), closest first. Their
	-- partner and the people they live with are family, not listed here.
	function city.friends_of(who, list)
		local site = city.get_site(who.city_id)
		if not site then return {} end
		local id, home = id_of(who), city.home_of(site, who.house, who.role)
		local friends = {}
		for _, other in ipairs(list or city.census()) do
			if other.city_id == who.city_id and other.id ~= id
					and (other.role == 3) == (who.role == 3)
					and other.partner ~= id
					and city.home_of(site, other.house, other.role) ~= home then
				local value = city.friendship(who, other)
				if value >= FRIENDS then
					friends[#friends + 1] = {contact = other, value = value}
				end
			end
		end
		table.sort(friends, function(a, b)
			if a.value ~= b.value then return a.value > b.value end
			return a.contact.id < b.contact.id
		end)
		return friends
	end
end
