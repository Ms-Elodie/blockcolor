-- Run from the repository root with: lua tests/city_schedule.lua
local function V(x, y, z) return {x = x, y = y, z = z} end
vector = {
	offset = function(p, x, y, z) return V(p.x + x, p.y + y, p.z + z) end,
}
local walls = {}
core = {
	registered_nodes = {air = {walkable = false}, wall = {walkable = true}},
	get_node = function(pos)
		return {name = walls[pos.x .. "," .. pos.z] and "wall" or "air"}
	end,
	get_day_count = function() return 0 end,
	find_nodes_in_area = function() return {V(40, 0, 10)} end,
}

local function house(x)
	return {x = x, y = 0, z = 0, width = 24, depth = 16}
end
local site = {id = 1, origin = V(0, 0, 0), houses = {}, public_buildings = {}}
for i = 1, 16 do site.houses[i] = house(0) end
for i, key in ipairs({"police", "market", "cafe", "library", "school"}) do
	local h = house(i * 100)
	h.key = key
	site.public_buildings[i] = h
end
local city = {
	V = V, S = function(text) return text end, width = 64, depth = 60,
	get_site = function() return site end,
	at = function(h, x, d, y) return V(h.x + x, h.y + y, h.z + d) end,
	house_objects = function(h)
		if h.key ~= "cafe" then return {} end
		return {{pos = V(h.x + 5, 0, 4), action = "eat"},
			{pos = V(h.x + 4, 0, 4), action = "sit"}}
	end,
	job_of = function(_, number, role)
		if number == 1 and role < 3 then return "police" end
	end,
}
dofile("mods/world/bc_city/life/schedule.lua")(city)

local function resident(number, role, x, y)
	local pos = V(x or 5, (y or 0) + 0.45, 5)
	return {house = number, role = role, city_id = 1, half = 0.95,
		needs = {energy = 80, hunger = 20, social = 20},
		object = {get_pos = function() return pos end}}
end
local objects = {{pos = V(3, 0, 3), action = "wash"}, {pos = V(3, 3, 3), action = "sleep"}}
local function plan(self, hour) return city.schedule_task(self, site, objects, hour) end

assert(city.workplace(site, resident(1, 1)).key == "police", "services keep their job")
assert(city.workplace(site, resident(7, 3)).key == "school", "children go to school")
assert(city.workplace(site, resident(7, 1)), "every adult has a workplace")

city.census = function()
	return {{city_id = 1, house = 1, role = 1}, {city_id = 1, house = 1, role = 2}}
end
assert(city.is_chief(resident(1, 1)), "the first of the police is its head")
assert(city.is_chief(resident(1, 2)) == false, "a service has a single head")
assert(city.is_chief(resident(7, 3)) == false, "a child heads no service")

local task = plan(resident(1, 1), 0.4)
assert(task.action == "job" and task.pos.x > 100 and task.pos.x < 124,
	"an adult works inside the workplace")
local upstairs = plan(resident(1, 1, 5, 3), 0.4)
assert(upstairs.walk and upstairs.pos.y == 0, "someone upstairs first comes down")
local hungry = resident(1, 1)
hungry.needs.hunger = 90
assert(plan(hungry, 0.5).action == "eat", "lunch is at the cafe")
assert(plan(resident(1, 1), 0.1) == nil, "nights follow the usual routine at home")

local evening = {}
for number = 1, 16 do
	local outing = plan(resident(number, 1), 0.72)
	if outing then
		assert(outing.outing, "evenings are for outings")
		evening[outing.label] = true
	end
end
assert(evening["At the park"] and evening["At the cafe"] and evening["Shopping"],
	"villagers go to the park, the cafe and the market")

city.weather = "rain"
for number = 1, 16 do
	assert(plan(resident(number, 1), 0.72) == nil, "no outing in the rain")
end
local wet = plan(resident(1, 1, 200), 0.72)
assert(wet.walk and wet.label == "Going home" and wet.pos.y == 0,
	"someone out in the rain walks home")

-- Best friends: the second follows the first, and they chat when they meet.
city.weather = nil
local sam = resident(1, 1)
sam.needs.social = 50
city.resident_id = function() return "1:Sam" end
city.friends_of = function() return {{contact = {id = "1:Ana", house = 3, role = 1}}} end
local ana
city.live_resident = function() return ana end
local alone = plan(sam, 0.72)
local hers = plan(resident(3, 1), 0.72)
assert((alone and alone.label) == (hers and hers.label), "best friends go out together")
ana = {name_ = "Ana", pause = 0, object = sam.object}
assert(plan(sam, 0.72).other == "Ana", "friends who meet have a chat")

-- Work clothes: on at the locker on arrival, off before leaving.
ana = nil
local locker = V(114, 0, 13)
city.uniform_key = function(self) return self.role < 3 and "police" or nil end
city.locker_pos = function() return locker end
local officer = resident(1, 1, 105)
local arriving = plan(officer, 0.4)
assert(arriving.action == "locker" and arriving.dress and arriving.pos == locker,
	"an officer first changes at the locker")
officer.uniform_on = true
assert(plan(officer, 0.4).action == "job", "then works in uniform")
local leaving = plan(officer, 0.72)
assert(leaving.action == "locker" and leaving.dress == false,
	"the uniform goes back before leaving")
officer.needs.hunger = 90
assert(plan(officer, 0.5).dress == false, "no uniform at the cafe")

print("city schedule checks passed")
