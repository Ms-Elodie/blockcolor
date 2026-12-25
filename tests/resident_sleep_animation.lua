-- Run from the repository root with: lua tests/resident_sleep_animation.lua
local entities = {}
local sleep_animation = {x = 339, y = 424}

core = {
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_chatcommand = function() end,
	register_globalstep = function() end,
	register_entity = function(name, def) entities[name] = def end,
	get_site = function() return {} end,
	get_connected_players = function() return {} end,
	get_node = function() return {param2 = 0} end,
	facedir_to_dir = function() return {x = 1, y = 0, z = 0} end,
	dir_to_yaw = function() return 0 end,
	get_timeofday = function() return 0.1 end,
}

vector = {
	offset = function(pos, x, y, z)
		return {x = pos.x + x, y = pos.y + y, z = pos.z + z}
	end,
}

bc_core = {
	registered_player_models = {
		["character_animated.b3d"] = {
			animations = {
				stand = {x = 26, y = 266},
				sleep = sleep_animation,
				lay = sleep_animation,
			},
		},
	},
}

local city = {
	V = function(x, y, z) return {x = x, y = y, z = z} end,
	S = function(text) return text end,
	get_site = function() return {} end,
}
dofile("mods/city/residents.lua")(city)

local animation
local object = {
	get_pos = function() return {x = 0, y = 0, z = 0} end,
	set_animation = function(_, value) animation = value end,
	set_pos = function() end,
	set_properties = function() end,
	set_rotation = function() end,
}
local resident = {
	object = object,
	gender = "Male",
	city_id = 1,
	needs = {energy = 20, hunger = 20, hygiene = 20, social = 20},
	needs_timer = 0,
	emotion_timer = 10,
	emotion = "content",
	voice_timer = 100,
	pause = 0,
	time = 0,
	queue = {},
	task = {action = "sleep", pos = {x = 1, y = 2, z = 3}},
}

entities["city:resident"].on_step(resident, 0.1)

assert(animation == sleep_animation,
	"sleeping resident must use the model's sleep animation, not stand")
print("resident sleep animation check passed")
