-- Who lives where. A villager keeps the same identity (house number and place in
-- the family, which give the name, the job and the phone number) even after
-- moving: the site only records who moved, who is in a couple and who arrived.
return function(city)
	-- One list of first names per neighbourhood, so that no two villagers share one.
	-- `couple` describes the two adults; children have no orientation.
	local families = {
		{color = "white", roof = "red", door = "blue",
			names = {{"Alex", "Sam", "Lou"}, {"Louis", "Alice", "Chloe"},
				{"Adam", "Jade", "Lea"}, {"Jules", "Manon", "Rose"}},
			genders = {"Male", "Female", "Female"},
			couple = {"straight", "straight"},
			shirts = {"blue", "green", "orange"}},
		{color = "yellow", roof = "black", door = "red",
			names = {{"Hugo", "Marc", "Tom"}, {"Leo", "Yanis", "Nathan"},
				{"Gabriel", "Mathis", "Arthur"}, {"Raphael", "Samuel", "Victor"}},
			genders = {"Male", "Male", "Male"},
			couple = {"gay", "gay"},
			shirts = {"red", "pink", "green"}},
		{color = "pink", roof = "pink", door = "white",
			names = {{"Maya", "Emma", "Zoe"}, {"Julie", "Mila", "Anna"},
				{"Elisa", "Louise", "Ines"}, {"Nora", "Clara", "Camille"}},
			genders = {"Female", "Female", "Female"},
			couple = {"lesbian", "lesbian"},
			shirts = {"black", "yellow", "pink"}},
		{color = "orange", roof = "black", door = "white",
			names = {{"Paul", "Lina", "Noah"}, {"Liam", "Juliette", "Axel"},
				{"Theo", "Agathe", "Enzo"}, {"Nolan", "Lucie", "Gabin"}},
			genders = {"Male", "Female", "Male"},
			couple = {"bi", "trans"},
			shirts = {"white", "blue", "red"}},
	}
	local newcomer_names = {
		Male = {"Ethan", "Malo", "Oscar", "Hector", "Sacha", "Martin", "Evan", "Simon"},
		Female = {"Sarah", "Olivia", "Elena", "Romane", "Alicia", "Margaux", "Justine",
			"Pauline"},
	}
	local house_count = #families * #city.neighborhood_offsets
	city.families = families
	city.resident_house_count = house_count

	local function key(house, role)
		return house .. ":" .. role
	end

	local function newcomer(site, house)
		return house > house_count and site and site.newcomers
			and site.newcomers[house - house_count] or nil
	end

	local function family_of(site, house)
		local record = newcomer(site, house)
		return families[record and record.family or (house - 1) % #families + 1]
	end

	-- In the second and fourth neighbourhoods, each house has a single parent: the
	-- first adult in one, the second in the other, so that everyone finds a match.
	local function single_role(house)
		local block = math.floor((house - 1) / #families) + 1
		if block % 2 == 0 then return block % 4 == 2 and 1 or 2 end
	end

	function city.parent_role(house)
		return single_role(house) or 1
	end

	-- Whether somebody has this identity. The mayor is not part of the families.
	function city.has_resident(site, house, role)
		if role == 4 then return true end
		if house > house_count then
			local record = newcomer(site, house)
			return record ~= nil and record.role == role
		end
		local single = single_role(house)
		return role == 3 or not single or role == single
	end

	function city.resident_name(house, role, site)
		local record = newcomer(site, house)
		if record then return record.name end
		local block = math.floor((house - 1) / #families) + 1
		local names = families[(house - 1) % #families + 1].names
		return names[(block - 1) % #names + 1][role]
	end

	function city.resident_gender(house, role, site)
		return family_of(site, house).genders[role]
	end

	function city.resident_family(site, house)
		return family_of(site, house)
	end

	-- The house where a villager lives today. Children follow their parent.
	function city.home_of(site, house, role)
		if role == 4 then return house end
		if role == 3 then role = city.parent_role(house) end
		local record = newcomer(site, house)
		return site and site.residence and site.residence[key(house, role)]
			or record and record.house or house
	end

	function city.home_house(site, house, role)
		return site.houses[city.home_of(site, house, role)]
	end

	-- A newcomer counts like the place in the family which lives in that house.
	function city.population_index(site, house, role)
		local record = newcomer(site, house)
		return city.resident_population_index(record and record.house or house, role)
	end

	local function within_limit(site, house, role)
		return city.has_resident(site, house, role)
			and (not city.population_limit
				or city.population_index(site, house, role) <= city.population_limit)
	end
	city.resident_present = within_limit

	-- Every identity living in the built houses, children and newcomers included.
	function city.identities(site)
		local list = {}
		local built = math.min(#site.houses, #(site.blocks or {site.origin}) * #families)
		for house = 1, house_count + #(site.newcomers or {}) do
			for role = 1, 3 do
				if within_limit(site, house, role)
						and city.home_of(site, house, role) <= built then
					list[#list + 1] = {house = house, role = role}
				end
			end
		end
		return list
	end

	function city.partner_of(site, house, role)
		if role ~= 1 and role ~= 2 then return end
		local saved = site and site.partners and site.partners[key(house, role)]
		local other_house, other_role
		if saved then
			other_house, other_role = saved:match("^(%d+):(%d+)$")
			other_house, other_role = tonumber(other_house), tonumber(other_role)
		elseif house <= house_count and not single_role(house)
				and not (site and site.partners and site.partners[key(house, 3 - role)]) then
			other_house, other_role = house, 3 - role
		end
		if other_house and within_limit(site, other_house, other_role) then
			return other_house, other_role
		end
	end

	-- What an adult says about themselves, and their partner when they have one.
	function city.couple(house, role, site)
		if role ~= 1 and role ~= 2 then return end
		local other_house, other_role = city.partner_of(site, house, role)
		return family_of(site, house).couple[role],
			other_house and city.resident_name(other_house, other_role, site),
			other_house and city.resident_gender(other_house, other_role, site)
	end

	local function attracted(site, house, role, gender)
		local orientation = family_of(site, house).couple[role]
		local own = city.resident_gender(house, role, site)
		if orientation == "gay" then return gender == "Male" end
		if orientation == "lesbian" then return gender == "Female" end
		if orientation == "bi" then return true end
		return gender ~= own
	end

	function city.is_single(site, house, role)
		return (role == 1 or role == 2) and within_limit(site, house, role)
			and city.partner_of(site, house, role) == nil
	end

	function city.compatible(site, a_house, a_role, b_house, b_role)
		if a_house == b_house and a_role == b_role then return false end
		return attracted(site, a_house, a_role, city.resident_gender(b_house, b_role, site))
			and attracted(site, b_house, b_role, city.resident_gender(a_house, a_role, site))
	end

	-- How many children, and whether a couple, live in this house.
	function city.household(site, index)
		local children, couple = 0, false
		for _, who in ipairs(city.identities(site)) do
			if city.home_of(site, who.house, who.role) == index then
				if who.role == 3 then
					children = children + 1
				else
					local h, r = city.partner_of(site, who.house, who.role)
					couple = couple or h ~= nil and city.home_of(site, h, r) == index
				end
			end
		end
		return couple, children
	end

	local function occupied(site, index)
		for _, who in ipairs(city.identities(site)) do
			if city.home_of(site, who.house, who.role) == index then return true end
		end
		return false
	end

	local function add_newcomer(site, index, family, role)
		site.newcomers = site.newcomers or {}
		local used = {}
		for _, record in ipairs(site.newcomers) do used[record.name] = true end
		for _, name in ipairs(newcomer_names[families[family].genders[role]]) do
			if not used[name] then
				table.insert(site.newcomers,
					{family = family, role = role, name = name, house = index})
				return house_count + #site.newcomers, role
			end
		end
	end

	-- One double bed for a couple, a second child bed for two children.
	function city.furnish_household(site, index)
		local h = site.houses[index]
		if not h or not city.set_parent_bed then return end
		local couple, children = city.household(site, index)
		city.set_parent_bed(h, couple)
		if children > 1 then city.add_child_bed(h) end
	end

	-- Makes a couple of two single adults: `mover` moves into the home of `host`.
	-- An emptied house welcomes a new villager, returned as a second value.
	function city.move_in(site, mover_house, mover_role, host_house, host_role)
		if not (city.is_single(site, mover_house, mover_role)
				and city.is_single(site, host_house, host_role)
				and city.compatible(site, mover_house, mover_role, host_house, host_role)) then
			return false
		end
		local old = city.home_of(site, mover_house, mover_role)
		local new = city.home_of(site, host_house, host_role)
		site.partners, site.residence = site.partners or {}, site.residence or {}
		site.partners[key(mover_house, mover_role)] = key(host_house, host_role)
		site.partners[key(host_house, host_role)] = key(mover_house, mover_role)
		site.residence[key(mover_house, mover_role)] = new
		if old == new or occupied(site, old) then return true end
		local record = newcomer(site, mover_house)
		local house, role = add_newcomer(site, old,
			record and record.family or (mover_house - 1) % #families + 1, mover_role)
		return true, house and {house = house, role = role}
	end
end
