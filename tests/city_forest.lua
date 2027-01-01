local function V(x, y, z) return {x = x, y = y, z = z} end
local function key(x, y, z) return x .. "," .. y .. "," .. z end

-- Flat grass at y = 0, with a road and a player build in the forest ring.
local built = {}
for x = -40, 80 do built[key(x, 0, -20)] = "bc_city:road" end
built[key(-20, 1, 20)] = "bc_color:pink"
core = {
	get_node = function(p)
		-- The north has natural grass, the south flattened grass.
		local grass = p.z > 40 and "bc_bicolor:slab_green_onc_slab_orange" or "bc_color:green"
		return {name = built[key(p.x, p.y, p.z)] or (p.y <= 0 and grass or "air")}
	end,
	is_protected = function() return false end,
	emerge_area = function(_, _, done) done(nil, nil, 0) end,
	after = function(_, fn) fn() end,
}
local trees = {}
local saved = 0
local city = {V = V, plot_width = 40, plot_depth = 40,
	save = function() saved = saved + 1 end,
	build_cube_tree = function(x, y, z) trees[#trees + 1] = V(x, y, z) end}
dofile("mods/world/bc_city/world/forest.lua")(city)

local site = {origin = V(0, 1, 0)}
city.build_forest(site)
assert(#trees > 20, "a forest grows")
local natural = false
for _, tree in ipairs(trees) do
	natural = natural or tree.z > 45
end
assert(natural, "trees grow on natural grass")
assert(site.forest_version == 1 and saved == 1)
for _, tree in ipairs(trees) do
	assert(tree.x < 0 or tree.x > 40 or tree.z < 0 or tree.z > 40, "outside the city")
	assert(tree.y == 1, "on the ground")
	assert(math.abs(tree.z + 20) > 2, "not over the road")
	assert(math.abs(tree.x + 20) > 2 or math.abs(tree.z - 20) > 2, "spares player builds")
end
local count = #trees
-- The outer edge is round, so the corners of the surrounding square stay empty.
for _, tree in ipairs(trees) do
	assert((tree.x - 20) ^ 2 + (tree.z - 20) ^ 2 <= 52 ^ 2, "round forest")
end
city.build_forest(site)
assert(#trees == count, "planted once")

-- The empty spaces of the city get paths and trees.
unpack = unpack or table.unpack
city.plot_width, city.plot_depth = 180, 176
city.player_lot = {x = 152, z = 4, width = 28, depth = 28}
city.house_bounds = function()
	return {{min_x = 40, max_x = 60, min_z = 150, max_z = 170}}
end
city.put = function(p, name) built[key(p.x, p.y, p.z)] = name end
built[key(20, 1, 150)] = "bc_color:pink"
built[key(15, 0, 160)] = "bc_city:road"
local town = {origin = V(0, 1, 0), plot_width = 180, plot_depth = 176}
trees = {}
city.build_parks(town)
assert(town.parks_version == 1 and #trees > 50, "trees in the city")
assert(built[key(100, 0, 158)] == "bc_color:white", "a path")
assert(built[key(20, 1, 150)] == "bc_color:pink" and built[key(15, 0, 160)] == "bc_city:road",
	"spares builds and roads under a path")
for _, tree in ipairs(trees) do
	assert(tree.x < 150 or tree.z > 33, "spares the player lot")
	assert(tree.x < 39 or tree.x > 61 or tree.z < 149 or tree.z > 171, "spares houses")
	assert(built[key(tree.x, 0, tree.z)] == nil, "not on a path")
end
city.road_version = 4
local old = {origin = V(0, 1, 0)}
city.build_parks(old)
assert(old.parks_version == nil, "waits for the new roads")
city.road_version = nil
for id in pairs(built) do built[id] = nil end
city.plot_width, city.plot_depth = 40, 40
built[key(-20, 1, 20)] = "bc_color:pink"

-- Benches turn their back away from what there is to see.
local bench = "bc_home_furniture:benchorange"
local facing = {}
core.set_node = function(p, node)
	built[key(p.x, p.y, p.z)], facing[key(p.x, p.y, p.z)] = node.name, node.param2
end
core.find_nodes_in_area = function() return {V(10, 1, 10), V(10, 1, 20)} end
built[key(10, 1, 10)], built[key(10, 1, 20)] = bench, bench
for x = 8, 14 do built[key(x, 0, 12)], built[key(x, 0, 18)] = "bc_color:white", "bc_color:white" end
city.turn_benches({origin = V(0, 1, 0), parks_version = 1})
assert(built[key(11, 1, 10)] == bench and facing[key(11, 1, 10)] == 2
	and built[key(10, 1, 10)] == "air", "turns to the path behind it")
assert(built[key(10, 1, 20)] == bench and built[key(11, 1, 20)] == nil,
	"already facing the path")
for id in pairs(built) do built[id] = nil end
for id in pairs(facing) do facing[id] = nil end

-- With a road beside it, a bench turns to face the road.
core.find_nodes_in_area = function() return {V(10, 1, 10)} end
built[key(10, 1, 10)] = bench
for z = 6, 14 do built[key(14, 0, z)] = "bc_city:road" end
city.turn_benches({origin = V(0, 1, 0), parks_version = 1})
assert(built[key(10, 1, 10)] == bench and facing[key(10, 1, 10)] == 3,
	"faces the road beside it")
for id in pairs(built) do built[id] = nil end
built[key(-20, 1, 20)] = "bc_color:pink"
local emerge = core.emerge_area
core.emerge_area = function(_, _, callback) callback(nil, nil, 0) end
local after = core.after
core.after = function(_, callback) callback() end
local offsets = city.neighborhood_offsets
city.neighborhood_offsets = {{x = 0, z = 0}, {x = 64, z = 0}}
for _, x in ipairs({28, 92}) do
	built[key(x, 1, 20)], built[key(x, 2, 20)] = "fence:black", "fence:black"
	built[key(x, 3, 20)] = "light:yellow"
end
local lamp_site = {origin = V(0, 1, 0)}
city.move_bench_lamp(lamp_site)
assert(lamp_site.bench_lamps_moved and built[key(28, 1, 20)] == "air"
	and built[key(27, 3, 20)] == "light:yellow" and built[key(92, 3, 20)] == "air"
	and built[key(91, 3, 20)] == "light:yellow", "the lamps leave the benches' view")
core.emerge_area, core.after, city.neighborhood_offsets = emerge, after, offsets
for id in pairs(built) do built[id] = nil end
built[key(-20, 1, 20)] = "bc_color:pink"

-- The mountain rises north of the forest and keeps what is already there.
local data, index = {}, {}
local function at(x, y, z)
	local id = key(x, y, z)
	index[id] = index[id] or {x = x, y = y, z = z}
	return id
end
local cx, cz, reach = city.forest_extent(site)
cx, cz, reach = math.floor(cx), math.floor(cz), math.ceil(reach)
built[key(cx, 3, cz + reach + 30)] = "bc_color:pink"
VoxelArea = {new = function() return {index = function(_, x, y, z) return at(x, y, z) end} end}
core.CONTENT_AIR = "air"
core.get_content_id = function(name) return name end
core.get_voxel_manip = function()
	return {
		read_from_map = function() end,
		get_data = function()
			return setmetatable({}, {__index = function(_, id)
				return data[id] or core.get_node(index[id]).name
			end, __newindex = function(_, id, value) data[id] = value end})
		end,
		set_data = function() end,
		write_to_map = function() end,
	}
end
dofile("mods/world/bc_city/world/mountain.lua")(city)
city.build_mountains(site)
assert(site.mountain_version == 1)
local levels, quarters = {}, {}
for id, name in pairs(data) do
	local p = index[id]
	local dx, dz = p.x - cx, p.z - cz
	assert(dx * dx + dz * dz > reach * reach, "behind the forest")
	levels[name] = true
	quarters[(dx > 0 and "e" or "w") .. (dz > 0 and "n" or "s")] = true
end
assert(levels["bc_color:green"] and levels["bc_color:black"] and levels["bc_color:white"],
	"grass, rock and snow")
assert(quarters.en and quarters.es and quarters.wn and quarters.ws, "all around")
assert(data[key(cx, 3, cz + reach + 30)] == nil and data[key(cx, 4, cz + reach + 30)] == nil,
	"spares player builds")
assert(data[key(cx + 1, 1, cz + reach + 30)], "a mountain right next to the build")
print("City forest checks passed")
