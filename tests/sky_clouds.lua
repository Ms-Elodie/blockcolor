local steps, drawn, pos = {}, {}, {x = 0, y = 10, z = 0}
local player = {
	get_player_name = function() return "elodie" end,
	get_pos = function() return pos end,
}
bc_core = {}
minetest = {
	add_particle = function(def) drawn[#drawn + 1] = def end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function(step) steps[#steps + 1] = step end,
	get_connected_players = function() return {player} end,
}
dofile("mods/base/bc_core/clouds.lua")

local function run(seconds)
	drawn = {}
	for _ = 1, seconds * 2 do steps[1](0.5) end
end

local function near()
	for _, def in ipairs(drawn) do
		local dx, dz = def.pos.x - pos.x, def.pos.z - pos.z
		assert(math.sqrt(dx * dx + dz * dz) <= 111, "a cloud is drawn too far away")
		assert(def.playername == "elodie")
		assert(def.pos.y >= pos.y + 30, "clouds stay in the sky")
	end
end

run(1)
assert(#drawn == 12, "fair weather clouds")
near()

pos = {x = 5000, y = 10, z = -3000}
run(1)
assert(#drawn == 12, "clouds follow a teleported player")
near()

bc_core.set_clouds(player, true)
run(25)
near()
local greys = 0
for _, def in ipairs(drawn) do
	if def.texture:find("multiply", 1, true) then greys = greys + 1 end
end
assert(greys == #drawn and greys >= 20, "rain brings more, grey clouds")

bc_core.set_clouds(player, false)
run(25)
run(20)
assert(#drawn <= 40 and not drawn[#drawn].texture:find("multiply", 1, true),
	"fair weather returns")
print("sky clouds: ok")
