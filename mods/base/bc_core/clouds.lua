-- Round fluffy clouds drawn like the sun, instead of the engine's square ones.
-- Each cloud is a particle shown to one player, drawn again where the wind has
-- taken it, around the player.
-- Near enough to stay out of the fog.
local RADIUS, LIFE, STEP = 100, 20, 0.5
local FAIR, RAINY = 12, 20
local WIND_X, WIND_Z = 0.8, 0.4
local skies = {}

local function sky_of(name)
	skies[name] = skies[name] or {clouds = {}}
	return skies[name]
end

-- Keeps a cloud in the sky, whatever the height of the ground.
local function lift(cloud, pos)
	if not cloud.y or cloud.y < pos.y + 30 or cloud.y > pos.y + 80 then
		cloud.y = pos.y + 40 + cloud.rise
	end
end

local function place(cloud, pos)
	local angle, distance = math.random() * 2 * math.pi, math.sqrt(math.random()) * RADIUS
	cloud.x = pos.x + math.cos(angle) * distance
	cloud.z = pos.z + math.sin(angle) * distance
	lift(cloud, pos)
end

local function show(name, sky, cloud, life)
	local texture = "bc_sky_cloud" .. cloud.shape .. ".png"
	if sky.raining then texture = texture .. "^[multiply:#96a2b8" end
	minetest.add_particle({
		pos = {x = cloud.x, y = cloud.y, z = cloud.z},
		velocity = {x = WIND_X, y = 0, z = WIND_Z},
		expirationtime = life,
		size = cloud.size,
		texture = texture,
		playername = name,
		collisiondetection = false,
	})
	cloud.left = life
end

local function update(player, dtime)
	local name, pos = player:get_player_name(), player:get_pos()
	local sky = sky_of(name)
	local wanted = sky.raining and RAINY or FAIR
	for i = #sky.clouds, 1, -1 do
		local cloud = sky.clouds[i]
		cloud.x = cloud.x + WIND_X * dtime
		cloud.z = cloud.z + WIND_Z * dtime
		cloud.left = cloud.left - dtime
		local dx, dz = cloud.x - pos.x, cloud.z - pos.z
		local distance = math.sqrt(dx * dx + dz * dz)
		if distance > 2 * RADIUS then
			-- The player has travelled far away.
			place(cloud, pos)
			show(name, sky, cloud, LIFE)
		elseif distance > RADIUS + 10 then
			-- Gone with the wind: it comes back on the other side.
			cloud.x = pos.x - dx * RADIUS * 0.95 / distance
			cloud.z = pos.z - dz * RADIUS * 0.95 / distance
			show(name, sky, cloud, LIFE)
		elseif cloud.left <= STEP then
			if i > wanted then
				table.remove(sky.clouds, i)
			else
				lift(cloud, pos)
				show(name, sky, cloud, LIFE)
			end
		end
	end
	while #sky.clouds < wanted do
		local cloud = {
			rise = math.random(0, 16),
			-- In tenths of a node.
			size = 160 + math.random(0, 120),
			shape = math.random(3),
		}
		place(cloud, pos)
		-- Different lifetimes, so that they are not all redrawn together.
		show(name, sky, cloud, math.random(2, LIFE))
		sky.clouds[#sky.clouds + 1] = cloud
	end
end

-- More clouds, and grey ones, under the rain.
function bc_core.set_clouds(player, raining)
	sky_of(player:get_player_name()).raining = raining
end

if minetest.add_particle and minetest.register_globalstep then
	minetest.register_on_joinplayer(function(player)
		skies[player:get_player_name()] = nil
		if player.set_clouds then player:set_clouds({density = 0}) end
	end)
	minetest.register_on_leaveplayer(function(player)
		skies[player:get_player_name()] = nil
	end)
	local timer = 0
	minetest.register_globalstep(function(dtime)
		timer = timer + dtime
		if timer < STEP then return end
		for _, player in ipairs(minetest.get_connected_players()) do
			update(player, timer)
		end
		timer = 0
	end)
end
