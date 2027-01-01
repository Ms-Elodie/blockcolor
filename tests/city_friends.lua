-- Run from the repository root with: lua tests/city_friends.lua
local homes = {[1] = 1, [2] = 2, [3] = 3, [4] = 1}
local census = {}
local city = {
	bonds = {},
	get_site = function() return {} end,
	home_of = function(_, house) return homes[house] or house end,
	-- Houses 1 to 3 work together.
	workplace = function(_, who) return who.house <= 3 and "police" or who.house end,
	census = function() return census end,
	resident_id = function(self) return self.city_id .. ":" .. self.name_ end,
}
dofile("mods/world/bc_city/life/friends.lua")(city)

local function villager(name, house, role, partner)
	local who = {id = "1:" .. name, city_id = 1, house = house, role = role,
		partner = partner}
	census[#census + 1] = who
	return who
end
local ana = villager("Ana", 1, 1, "1:Ben")
local ben = villager("Ben", 1, 2, "1:Ana")
local cleo = villager("Cleo", 2, 1)
local kid = villager("Kid", 3, 3)

local shared = city.shared_hobbies(ana, cleo)
assert(city.friendship(ana, cleo) == shared * 8 + 10, "colleagues start closer")
assert(city.friendship(ana, kid) == 0, "adults and children start as strangers")

city.bonds["1:Ana+1:Cleo"] = 50
assert(city.friendship(cleo, ana) == 50, "chats decide once villagers have talked")
assert(city.friendship({city_id = 1, name_ = "Cleo"}, ana) == 50,
	"a loaded villager has the same friendships")
city.bonds["1:Ana+1:Ben"] = 90
local friends = city.friends_of(ana)
assert(#friends == 1 and friends[1].contact == cleo,
	"friends are outside the household")
city.bonds["1:Ana+1:Cleo"] = -12
assert(#city.friends_of(ana) == 0, "an argument can end a friendship")

print("city friends checks passed")
