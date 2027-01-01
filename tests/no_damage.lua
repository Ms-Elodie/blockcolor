local joined
minetest = {
	register_on_joinplayer = function(callback) joined = callback end,
	register_on_punchplayer = function() end,
	register_privilege = function() end,
	settings = {get = function() end},
}
core = minetest
dofile("mods/player/bc_peace/init.lua")

local groups, hp = {fleshy = 100}, 3
joined({
	get_armor_groups = function() return groups end,
	set_armor_groups = function(_, new) groups = new end,
	get_properties = function() return {hp_max = 20} end,
	set_hp = function(_, value) hp = value end,
})
assert(groups.immortal == 1 and groups.fleshy == 100,
	"players cannot be hurt, even in a world with damage enabled")
assert(hp == 20, "a player hurt earlier is healed")
