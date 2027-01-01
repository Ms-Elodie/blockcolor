-- What makes each country recognisable: its curiosity, its palms by the water
-- and its name, shown when a player enters it.

local S = minetest.get_translator("bc_core")

local function ground(top, bottom)
	return "bc_bicolor:slab_" .. top .. "_onc_slab_" .. (bottom or top)
end

-- A schematic described node by node; `node_at` returns nothing to leave the
-- world as it is. `y` = 0 is the ground.
local function schematic(width, height, depth, node_at)
	local data = {}
	for z = 0, depth - 1 do
		for y = 0, height - 1 do
			for x = 0, width - 1 do
				local name = node_at(x, y, z)
				data[#data + 1] = name and {name = name, force_place = true}
					or {name = "air", prob = 0}
			end
		end
	end
	return {size = {x = width, y = height, z = depth}, data = data}
end

local function distance(x, z, centre)
	return math.sqrt((x - centre) * (x - centre) + (z - centre) * (z - centre))
end

bc_core.landmarks = {}

-- A rainbow to walk under.
local rainbow = {"red", "orange", "yellow", "green", "blue"}
bc_core.landmarks.green = schematic(13, 8, 1, function(x, y)
	if y == 0 then return end
	local band = math.floor(7.5 - math.sqrt((x - 6) * (x - 6) + (y - 1) * (y - 1)))
	return rainbow[band] and "bc_color:" .. rainbow[band]
end)

-- An igloo, its door towards the south.
bc_core.landmarks.white = schematic(9, 5, 9, function(x, y, z)
	local dx, dz = x - 4, z - 4
	local r = math.sqrt(dx * dx + dz * dz + y * y)
	if y == 0 then
		return distance(x, z, 4) < 4 and "bc_color:white" or nil
	end
	if dx == 0 and dz < 0 and y <= 2 and r > 2 and r <= 4.5 then return "air" end
	if r > 4.3 then return end
	if r > 3.2 then return "bc_color:white" end
	return "air"
end)

-- A pool with its two palms.
bc_core.landmarks.yellow = schematic(11, 7, 11, function(x, y, z)
	local r = distance(x, z, 5)
	if y == 0 then
		if r <= 3 then return "bc_water:blue_water_source" end
		return r <= 5 and ground("green", "yellow") or nil
	end
	for _, palm in ipairs({{1, 4}, {9, 6}}) do
		local px, pz = math.abs(x - palm[1]), math.abs(z - palm[2])
		if px == 0 and pz == 0 and y <= 4 then return "bc_color:orange" end
		if (y == 5 and px + pz <= 1) or (y == 4 and px + pz == 2
				and (px == 0 or pz == 0)) then
			return "bc_color:green"
		end
	end
end)

-- A flower kiosk: four posts and a striped roof.
bc_core.landmarks.pink = schematic(7, 6, 7, function(x, y, z)
	local corner = (x == 1 or x == 5) and (z == 1 or z == 5)
	if y == 0 then return ground("white", "pink") end
	if y <= 3 and corner then return "bc_color:white" end
	if y == 1 and (z == 5 or x == 1 or x == 5) and z > 1 and x >= 1 and x <= 5 then
		return "bc_flowers:" .. ({"red", "yellow", "blue"})[(x + z) % 3 + 1]
	end
	if y == 4 then return "bc_color:" .. (x % 2 == 0 and "pink" or "white") end
	if y == 5 and x >= 2 and x <= 4 and z >= 2 and z <= 4 then return "bc_color:pink" end
end)

-- Harvest time: a stack of hay and its pumpkins.
bc_core.landmarks.orange = schematic(7, 4, 7, function(x, y, z)
	local r = distance(x, z, 3)
	if y == 0 then return end
	if r <= 2.4 - y * 0.8 then return "bc_color:yellow" end
	if y == 1 and r > 2.5 and (x * 3 + z * 5) % 7 == 0 then return "bc_color:orange" end
end)

for _, country in ipairs(bc_core.countries) do
	local landmark = bc_core.landmarks[country.name]
	minetest.register_decoration({
		deco_type = "schematic",
		place_on = {country.top},
		biomes = {country.name},
		sidelen = 16,
		fill_ratio = 0.00008,
		y_min = 5,
		y_max = 31000,
		schematic = landmark,
		flags = "place_center_x, place_center_z",
		rotation = "0",
		-- Only where the ground around is level.
		spawn_by = country.top,
		num_spawn_by = 8,
	})
	-- Coloured palms on the sand of the shores.
	local colour = country.name == "white" and "blue" or country.name
	minetest.register_decoration({
		deco_type = "schematic",
		place_on = {ground("yellow")},
		biomes = {country.name .. "_ocean"},
		sidelen = 16,
		fill_ratio = 0.003,
		y_min = 2,
		y_max = 4,
		schematic = schematic(5, 7, 5, function(x, y, z)
			local dx, dz = math.abs(x - 2), math.abs(z - 2)
			if y == 0 then return end
			if dx == 0 and dz == 0 and y <= 4 then return "bc_color:orange" end
			if (y == 5 and dx + dz <= 1)
					or (y == 4 and (dx == 0 or dz == 0) and dx + dz == 2) then
				return "bc_color:" .. colour
			end
		end),
		flags = "place_center_x, place_center_z",
		rotation = "0",
	})
end

local names = {
	green = S("Green country"),
	white = S("White country"),
	yellow = S("Golden desert"),
	pink = S("Pink garden"),
	orange = S("Orange country"),
	city = "BlockCity",
}

-- The key of the country under a position. bc_city provides in_first_town.
function bc_core.country_at(pos)
	if bc_core.on_city_island(pos)
			or bc_core.in_first_town and bc_core.in_first_town(pos) then
		return "city"
	end
	local data = minetest.get_biome_data and minetest.get_biome_data(pos)
	local name = data and minetest.get_biome_name(data.biome)
	name = name and name:gsub("_ocean$", "")
	return names[name] and name
end

local visits = {}
local function announce(player)
	local name = player:get_player_name()
	local visit = visits[name]
	if not visit then return end
	local country = bc_core.country_at(player:get_pos())
	if not country or country == visit.country then return end
	visit.country = country
	visit.token = visit.token + 1
	local token = visit.token
	player:hud_change(visit.hud, "text", names[country])
	minetest.after(4, function()
		if visits[name] == visit and visit.token == token and player:is_player() then
			player:hud_change(visit.hud, "text", "")
		end
	end)
end

local elapsed = 0
minetest.register_globalstep(function(dtime)
	elapsed = elapsed + dtime
	if elapsed < 1 then return end
	elapsed = 0
	for _, player in ipairs(minetest.get_connected_players()) do
		announce(player)
	end
end)

minetest.register_on_joinplayer(function(player)
	visits[player:get_player_name()] = {token = 0, hud = player:hud_add({
		hud_elem_type = "text",
		name = "country_name",
		number = 0xFFFFFF,
		scale = {x = 100, y = 20},
		size = {x = 2, y = 2},
		text = "",
		position = {x = 0.5, y = 0.2},
		offset = {x = 0, y = 0},
		alignment = {x = 0, y = 0},
	})}
end)

minetest.register_on_leaveplayer(function(player)
	visits[player:get_player_name()] = nil
end)
