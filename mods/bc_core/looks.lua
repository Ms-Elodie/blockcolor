-- Hairstyles, hats, glasses and clothes patterns of the characters. Used by the
-- game and by models/build_character.lua: run it again after changing the parts.
return {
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
