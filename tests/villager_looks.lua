local looks = dofile("mods/base/bc_core/looks.lua")

local fields = {hairstyle = "hairstyles", hat = "hats", glasses = "glasses",
	ears = "ears", tail = "tails", top_pattern = "top_patterns",
	pants_pattern = "pants_patterns"}
local seen = {}
for n = 1, 200 do
	local seed = "1:" .. n .. ":Alex"
	local gender = n % 2 == 0 and "Male" or "Female"
	local look, again = looks.villager(gender, seed), looks.villager(gender, seed)
	for field, list in pairs(fields) do
		assert(look[field] == again[field], "a villager keeps the same look")
		local found = false
		for _, value in ipairs(looks[list]) do found = found or value == look[field] end
		assert(found, "unknown " .. field)
		seen[field .. "=" .. look[field]] = true
	end
	assert(gender ~= "Male" or (look.hairstyle ~= "ponytail"
		and look.hairstyle ~= "buns" and look.hairstyle ~= "long"))
end
for field, list in pairs(fields) do
	for _, value in ipairs(looks[list]) do
		assert(seen[field .. "=" .. value], "nobody wears " .. field .. " " .. value)
	end
end
print("villager looks: ok")
