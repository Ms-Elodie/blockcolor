-- Run from the repository root with: lua tests/resident_sleep_animation.lua
local entities = {}
local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[copy(key)] = copy(item) end
	return result
end
table.copy = copy

core = {
	get_translator = function() return function(text) return text end end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	register_entity = function(name, def) entities[name] = def end,
	register_chatcommand = function() end,
	get_site = function() return {} end,
	get_connected_players = function() return {} end,
	get_node = function() return {param2 = 0} end,
	facedir_to_dir = function() return {x = 1, y = 0, z = 0} end,
	dir_to_yaw = function() return 0 end,
	get_timeofday = function() return 0.1 end,
}
minetest = core

vector = {
	offset = function(pos, x, y, z)
		return {x = pos.x + x, y = pos.y + y, z = pos.z + z}
	end,
	subtract = function(a, b)
		return {x = a.x - b.x, y = a.y - b.y, z = a.z - b.z}
	end,
	round = function(pos)
		return {
			x = math.floor(pos.x + 0.5),
			y = math.floor(pos.y + 0.5),
			z = math.floor(pos.z + 0.5),
		}
	end,
}

bc_core = {
	character_texture = function() return "character.png" end,
}
dofile("mods/bc_core/player.lua")

local model = assert(bc_core.registered_player_models["character_animated.b3d"])
local expected_activity_frames = {
	sit = {x = 582, y = 606},
	computer = {x = 607, y = 631},
	cook = {x = 632, y = 656},
	wash = {x = 657, y = 681},
	eat = {x = 682, y = 706},
}

local city = {
	V = function(x, y, z) return {x = x, y = y, z = z} end,
	S = function(text) return text end,
	get_site = function() return {} end,
}
dofile("mods/city/residents.lua")(city)

local function run_action(action)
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
		half = 0.95,
		needs = {energy = 20, hunger = 20, hygiene = 20, social = 20},
		needs_timer = 0,
		emotion_timer = 10,
		emotion = "content",
		voice_timer = 100,
		pause = 0,
		time = 0,
		queue = {},
		task = {action = action, pos = {x = 1, y = 2, z = 3}},
	}

	entities["city:resident"].on_step(resident, 0.1)
	return animation
end

local sleep_animation = model.animations.sleep
assert(run_action("sleep") == sleep_animation,
	"sleeping resident must use the model's sleep animation, not stand")

for action, frames in pairs(expected_activity_frames) do
	local animation = run_action(action)
	local model_animation = model.animations[action]
	assert(animation == model_animation,
		action .. " resident must use the model's " .. action .. " animation")
	assert(animation.x == frames.x and animation.y == frames.y,
		action .. " must use its dedicated activity frames")
	assert(animation ~= model.animations.work and animation ~= model.animations.stand,
		action .. " must not fall back to work or stand")
end

print("resident sleep and activity animation checks passed")
