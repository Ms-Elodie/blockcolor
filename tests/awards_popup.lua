-- Run from the repository root with: lua tests/awards_popup.lua
local huds, next_id, timers, sounds, leave = {}, 0, {}, 0, nil
local player = {
	hud_add = function(_, def)
		next_id = next_id + 1
		huds[next_id] = def
		return next_id
	end,
	hud_change = function(_, id, key, value)
		assert(huds[id], "changed a removed element")[key] = value
	end,
	hud_remove = function(_, id) huds[id] = nil end,
}
minetest = {
	get_translator = function() return function(text) return text end end,
	get_player_by_name = function() return player end,
	sound_play = function() sounds = sounds + 1 end,
	register_on_leaveplayer = function(f) leave = f end,
	after = function(delay, f) timers[#timers + 1] = {at = delay, run = f} end,
}

core = minetest
dofile("mods/player/bc_awards/init.lua")

local function titles()
	local found = {}
	for _, def in pairs(huds) do
		if def.hud_elem_type == "text" then found[def.text] = true end
	end
	return found
end
local function run(until_delay)
	local pending = timers
	timers = {}
	for _, timer in ipairs(pending) do
		if timer.at <= until_delay then timer.run() else timers[#timers + 1] = timer end
	end
end

awards.popup("test", "First")
awards.popup("test", "Second")
run(0.55)
assert(titles().First and not titles().Second and sounds == 1,
	"banners are shown one at a time")
run(5)
assert(sounds == 2, "the next banner follows")
run(5)
assert(next(huds) == nil, "no element is left on screen")

awards.popup("test", "Third")
leave({get_player_name = function() return "test" end})
huds, timers = {}, {}
awards.popup("test", "Fourth", false)
run(0.55)
assert(titles().Fourth and sounds == 3, "leaving empties the queue")

print("trophy banner checks passed")
