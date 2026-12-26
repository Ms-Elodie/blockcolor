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
		{"round", "#252525"}, {"sunglasses", "#1c2733"}, {"pink", "#e0218a"},
		{"cat_ears"}, {"cat_ears_inner", "#e8a3ad"}, {"cat_tail"}, {"cat_tail_tip", "#ffffff"},
		{"top_stripes", "outfit"}, {"top_dots", "outfit"}, {"top_checks", "outfit"},
		{"top_heart", "outfit"}, {"top_star", "outfit"},
		{"pants_stripes", "pants"}, {"pants_dots", "pants"}, {"pants_checks", "pants"},
	},
}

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
