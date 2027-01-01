-- Run from the repository root with: lua tests/city_households.lua
local city = {neighborhood_offsets = {{}, {}, {}, {}}, population_limit = 48}
function city.resident_population_index(house, role) return (role - 1) * 16 + house end
dofile("mods/world/bc_city/world/households.lua")(city)

local site = {houses = {}, blocks = {{}, {}, {}, {}}}
for house = 1, 16 do site.houses[house] = {} end

assert(#city.identities(site) == 40, "single parents leave one adult out of half the houses")
assert(city.partner_of(site, 1, 1) == 1 and not city.is_single(site, 1, 1))

local singles = {}
for _, who in ipairs(city.identities(site)) do
	if city.is_single(site, who.house, who.role) then singles[#singles + 1] = who end
end
assert(#singles == 8)
for _, a in ipairs(singles) do
	local found = false
	for _, b in ipairs(singles) do
		found = found or city.compatible(site, a.house, a.role, b.house, b.role)
	end
	assert(found, "nobody suits the single of house " .. a.house)
end

assert(not city.move_in(site, 1, 1, 5, 1), "somebody in a couple cannot move in")
local moved, newcomer = city.move_in(site, 5, 1, 13, 2)
assert(moved and newcomer.house == 17, "the emptied house gets a new villager")
assert(city.home_of(site, 5, 1) == 13 and city.home_of(site, 5, 3) == 13,
	"the child follows their parent")
local couple, children = city.household(site, 13)
assert(couple and children == 2)
assert(city.home_of(site, 17, 1) == 5 and city.is_single(site, 17, 1))
assert(city.resident_name(17, 1, site) == "Ethan")
assert(city.couple(5, 1, site) == "straight" and city.couple(17, 1, site) == "straight")
assert(#city.identities(site) == 41)

print("household checks passed")
