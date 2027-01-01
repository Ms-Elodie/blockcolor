-- The day of a villager: work or school, then an outing, then home.
return function(city)
	local core, V, S = core, city.V, city.S

	local WORK_START, SCHOOL_END, WORK_END = 0.30, 0.62, 0.68
	local OUTING_END = 0.80
	-- Further than this from the middle of the house, a villager is out.
	local AWAY = 24
	-- A longer walk than this to a bench is not worth it.
	local PARK_REACH = 80
	local other_jobs = {"market", "cafe", "library", "school"}
	local outings = {"park", "cafe", "market"}
	local benches = {}

	local function flat_distance(a, b)
		return math.abs(a.x - b.x) + math.abs(a.z - b.z)
	end

	local function building(site, key)
		for _, h in ipairs(site.public_buildings or {}) do
			if h.key == key then return h end
		end
	end

	local function home(self, site)
		return site.houses[city.home_of
			and city.home_of(site, self.house, self.role) or self.house]
	end

	local function middle(h)
		return city.at(h, math.floor((h.width or 24) / 2),
			math.floor((h.depth or 16) / 2), 0)
	end

	function city.is_away(self)
		local site = city.get_site(self.city_id)
		local house = site and home(self, site)
		local pos = house and self.object:get_pos()
		return pos ~= nil and flat_distance(pos, middle(house)) > AWAY
	end

	function city.workplace(site, self)
		if self.role == 4 then return building(site, "cityhall") end
		if self.role == 3 then return building(site, "school") end
		local service = city.job_of and city.job_of(site, self.house, self.role)
		return building(site,
			service or other_jobs[(self.house + self.role) % #other_jobs + 1])
	end

	-- The head of a public service: the first adult of the census who works in
	-- its building (the mayor at the city hall), in one village if given.
	function city.chief_of(key, city_id)
		for _, contact in ipairs(city.census and city.census() or {}) do
			local site = city.get_site(contact.city_id)
			if contact.role ~= 3 and site
					and (not city_id or contact.city_id == city_id) then
				local h = city.workplace(site, contact)
				if h and h.key == key then return contact end
			end
		end
	end

	function city.is_chief(villager)
		if villager.role == 3 then return false end
		local site = city.get_site(villager.city_id)
		local h = site and city.workplace(site, villager)
		local chief = h and city.chief_of(h.key, villager.city_id)
		return chief ~= nil and chief.house == villager.house
			and chief.role == villager.role
	end

	local function inside(h, pos)
		local first = city.at(h, 0, 0, 0)
		local last = city.at(h, h.width, h.depth, 0)
		return pos.x >= math.min(first.x, last.x) and pos.x <= math.max(first.x, last.x)
			and pos.z >= math.min(first.z, last.z) and pos.z <= math.max(first.z, last.z)
	end

	local function walkable(pos)
		local def = core.registered_nodes[core.get_node(pos).name]
		return def ~= nil and def.walkable ~= false
	end

	-- A free place to stand inside a building.
	local function spot_in(h)
		for _ = 1, 20 do
			local pos = city.at(h, math.random(2, h.width - 2),
				math.random(2, h.depth - 2), 0)
			if not walkable(pos) and not walkable(vector.offset(pos, 0, 1, 0)) then
				return pos
			end
		end
	end

	local function furniture(h, first_action, second_action)
		local first, second = {}, {}
		for _, object in ipairs(city.house_objects(h)) do
			if object.action == first_action then
				first[#first + 1] = object
			elseif object.action == second_action then
				second[#second + 1] = object
			end
		end
		local list = #first > 0 and first or second
		return list[1] and list[math.random(#list)]
	end

	local function park_bench(site, pos)
		local found = benches[site.id]
		if not found then
			found = {}
			for _, origin in ipairs(site.blocks or {site.origin}) do
				for _, bench in ipairs(core.find_nodes_in_area(
						vector.offset(origin, 0, -1, 0),
						vector.offset(origin, city.width, 1, city.depth),
						{"bc_home_furniture:benchorange"})) do
					found[#found + 1] = bench
				end
			end
			-- Nothing found may only mean the village is not loaded yet.
			if #found > 0 then benches[site.id] = found end
		end
		local near = {}
		for _, bench in ipairs(found) do
			if flat_distance(bench, pos) <= PARK_REACH then near[#near + 1] = bench end
		end
		return near[1] and near[math.random(#near)]
	end

	local function at_work(self, site, hunger)
		local h = city.workplace(site, self)
		if not h then return end
		local cafe = hunger > 65 and building(site, "cafe")
		local meal = cafe and furniture(cafe, "eat", "sit")
		if meal then
			return {pos = meal.pos, action = meal.action, label = S("Lunch at the cafe")}
		end
		local pos = self.object:get_pos()
		-- Chatting with colleagues is left to the usual routine.
		if self.needs.social > 65 and inside(h, pos) then return end
		local spot = spot_in(h)
		if spot then
			return {pos = spot, action = "job",
				label = self.role == 3 and S("At school") or S("At work")}
		end
	end

	local function on_outing(self, site)
		local day = core.get_day_count and core.get_day_count() or 0
		local best = city.friends_of and city.friends_of(self)[1]
		local friend = best and city.live_resident(best.contact.id)
		if friend and self.needs.social > 30 and not friend.task
				and (friend.pause or 0) <= 0
				and flat_distance(friend.object:get_pos(), self.object:get_pos()) < 18 then
			return {other = friend.name_, social = 1, outing = true, label = S("Chat")}
		end
		-- Best friends go out together: one of the two picks for both.
		local who = best and best.contact.id < city.resident_id(self)
			and best.contact or self
		-- Some stay at home each evening.
		if (who.house * 3 + who.role + day) % 4 == 0 then return end
		local choice = outings[(who.house + who.role + day) % #outings + 1]
		if choice == "park" then
			local bench = park_bench(site, self.object:get_pos())
			if bench then
				return {pos = bench, action = "sit", outing = true, label = S("At the park")}
			end
			choice = "cafe"
		end
		local h = building(site, choice)
		if not h then return end
		if choice == "cafe" then
			local seat = furniture(h, "sit", "eat")
			if seat then
				return {pos = seat.pos, action = seat.action, outing = true,
					label = S("At the cafe")}
			end
		end
		local spot = spot_in(h)
		if spot then
			return {pos = spot, action = "job", outing = true, label = S("Shopping")}
		end
	end

	function city.left_work(self)
		local site = city.get_site(self.city_id)
		local h = site and city.workplace(site, self)
		local pos = h and self.object:get_pos()
		return pos ~= nil and not inside(h, pos)
	end

	-- Goes by the locker on arrival, and again before leaving.
	local function change_clothes(self, site, wanted, off_duty)
		if not city.uniform_key or not city.uniform_key(self) then return wanted end
		local h = city.workplace(site, self)
		local locker = h and city.locker_pos(h)
		if not locker then return wanted end
		if not off_duty and wanted and wanted.pos and inside(h, wanted.pos) then
			if self.uniform_on then return wanted end
			return {pos = locker, action = "locker", dress = true,
				label = S("Putting on work clothes")}
		end
		if self.uniform_on and (wanted or off_duty)
				and inside(h, self.object:get_pos()) then
			return {pos = locker, action = "locker", dress = false,
				label = S("Changing back")}
		end
		return wanted
	end

	-- What the time of day asks for. Nil leaves the choice to the needs at home.
	function city.schedule_task(self, site, objects, hour)
		local house = home(self, site)
		if not house then return end
		local tired = hour < 0.18 or hour > 0.84 or self.needs.energy < 25
		local wanted
		if not tired and (self.schedule_retry or 0) <= 0 then
			local end_of_work = self.role == 3 and SCHOOL_END or WORK_END
			if hour >= WORK_START and hour < end_of_work then
				wanted = at_work(self, site, self.needs.hunger)
			elseif hour >= end_of_work and hour < OUTING_END
					and city.weather ~= "rain" and self.role ~= 4 then
				wanted = on_outing(self, site)
			end
		else
			self.schedule_retry = math.max(0, (self.schedule_retry or 0) - 1)
		end

		local end_of_work = self.role == 3 and SCHOOL_END or WORK_END
		wanted = change_clothes(self, site, wanted,
			tired or hour < WORK_START or hour >= end_of_work)

		local feet = math.floor(self.object:get_pos().y - self.half + 1)
		local away = city.is_away(self)
		local ground = {}
		for _, object in ipairs(objects) do
			if object.pos.y == house.y then ground[#ground + 1] = object end
		end
		-- Walks between buildings start and end on the ground floor.
		if (wanted and feet > house.y + 1 or not wanted and away) and ground[1] then
			local object = ground[math.random(#ground)]
			return {pos = object.pos, walk = true, schedule = true,
				label = wanted and S("Going out") or S("Going home")}
		end
		if wanted then wanted.schedule = true end
		return wanted
	end
end
