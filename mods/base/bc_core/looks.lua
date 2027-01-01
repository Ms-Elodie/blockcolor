-- Hairstyles, hats, glasses and clothes patterns of the characters. Used by the
-- game and by models/build_character.lua: run it again after changing the parts.
local looks = {
	hairstyles = {"classic", "short", "long", "ponytail", "buns", "spiky", "curly"},
	hats = {"none", "cap", "beanie", "straw", "crown"},
	glasses = {"none", "round", "sunglasses", "pink"},
	ears = {"none", "cat"},
	tails = {"none", "cat"},
	top_patterns = {"none", "stripes", "dots", "checks", "heart", "star"},
	pants_patterns = {"none", "stripes", "dots", "checks"},
	-- One texture column each, after those of the body. Hair takes the hair
	-- colour and patterns a colour that stands out on the clothes; "_top" parts
	-- are hidden under a hat.
	parts = {
		{"classic"}, {"short"}, {"long"}, {"ponytail"}, {"buns"},
		{"spiky"}, {"spiky_top"}, {"curly"}, {"curly_top"},
		{"cap", "#e53935"}, {"cap_trim", "#ffffff"},
		{"beanie", "#1e88e5"}, {"beanie_trim", "#eeeeee"},
		{"straw", "#e8c15a"}, {"straw_trim", "#e91e63"},
		{"crown", "#ffc107"}, {"crown_trim", "#e53935"},
		-- Only for the heads of the public services.
		{"chief", "#141a3a"}, {"chief_trim", "#ffc107"},
		{"round", "#252525"}, {"sunglasses", "#1c2733"}, {"pink", "#e0218a"},
		{"cat_ears"}, {"cat_ears_inner", "#e8a3ad"}, {"cat_tail"}, {"cat_tail_tip", "#ffffff"},
		{"top_stripes", "outfit"}, {"top_dots", "outfit"}, {"top_checks", "outfit"},
		{"top_heart", "outfit"}, {"top_star", "outfit"},
		{"pants_stripes", "pants"}, {"pants_dots", "pants"}, {"pants_checks", "pants"},
	},
}

-- What the drivers of the service vehicles and the staff of the public buildings
-- wear. `colours` repaints the parts.
looks.uniforms = {
	police = {outfit = "#1a237e", pants = "#0d133f", hat = "cap",
		top_pattern = "star",
		colours = {cap = "#1a237e", cap_trim = "#ffc107", top_star = "#ffc107"}},
	ambulance = {outfit = "#f5f5f5", pants = "#1565c0", hat = "cap",
		top_pattern = "heart",
		colours = {cap = "#f5f5f5", cap_trim = "#e53935", top_heart = "#e53935"}},
	firetruck = {outfit = "#b71c1c", pants = "#263238", hat = "cap",
		top_pattern = "stripes", pants_pattern = "stripes",
		colours = {cap = "#fdd835", cap_trim = "#b71c1c",
			top_stripes = "#fdd835", pants_stripes = "#fdd835"}},
	taxi = {outfit = "#ffc400", pants = "#212121", hat = "cap",
		top_pattern = "checks",
		colours = {cap = "#212121", cap_trim = "#ffc400", top_checks = "#212121"}},
	post = {outfit = "#ffcc00", pants = "#1e4fa0", hat = "cap",
		top_pattern = "stripes",
		colours = {cap = "#1e4fa0", cap_trim = "#ff8c00", top_stripes = "#1e4fa0"}},
	-- White coat
	hospital = {outfit = "#f5f5f5", pants = "#4fc3f7", hat = "none",
		top_pattern = "heart", colours = {top_heart = "#e53935"}},
	-- Suit
	cityhall = {outfit = "#37474f", pants = "#263238", hat = "none",
		top_pattern = "star", colours = {top_star = "#ffc107"}},
	-- Green apron
	market = {outfit = "#2e7d32", pants = "#5d4037", hat = "cap",
		top_pattern = "checks",
		colours = {cap = "#2e7d32", cap_trim = "#ffffff", top_checks = "#a5d6a7"}},
	-- Waiter
	cafe = {outfit = "#fafafa", pants = "#212121", hat = "none",
		top_pattern = "stripes", colours = {top_stripes = "#212121"}},
	-- Teacher
	school = {outfit = "#8e24aa", pants = "#455a64", hat = "none",
		top_pattern = "dots", glasses = "round"},
	library = {outfit = "#8d6e63", pants = "#4e342e", hat = "none",
		top_pattern = "checks", glasses = "round"},
}

-- Dresses a look in the uniform of a job.
function looks.wear(look, uniform)
	look.hat, look.ears, look.tail = uniform.hat, "none", "none"
	look.top_pattern = uniform.top_pattern
	look.pants_pattern = uniform.pants_pattern or "none"
	look.glasses = uniform.glasses or look.glasses
	look.colours = uniform.colours
	return look
end

-- The look of a villager: always the same for the same seed. Gender is "Male"
-- or "Female".
function looks.villager(gender, seed)
	local state = 1
	for i = 1, #seed do state = (state * 31 + seed:byte(i)) % 2147483647 end
	local function draw(count)
		state = (state * 48271) % 2147483647
		return state % count + 1
	end
	-- `chances` out of ten to wear one of the choices after "none".
	local function maybe(list, chances)
		if draw(10) > chances then return "none" end
		return list[1 + draw(#list - 1)]
	end
	local styles = gender == "Male" and {"classic", "short", "spiky", "curly"}
		or looks.hairstyles
	local look = {
		hairstyle = styles[draw(#styles)],
		hat = maybe(looks.hats, 4),
		glasses = maybe(looks.glasses, 3),
		top_pattern = maybe(looks.top_patterns, 6),
		pants_pattern = maybe(looks.pants_patterns, 3),
		ears = "none",
		tail = "none",
	}
	if draw(8) == 1 then
		look.ears, look.tail, look.hat = "cat", "cat", "none"
	end
	return look
end

return looks
