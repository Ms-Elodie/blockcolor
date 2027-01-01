-- Makes the world round: a player who reaches the edge of the map comes out
-- on the opposite side. The edge can be set with the "world_edge" setting.

local EDGE = tonumber(core.settings:get("world_edge")) or 30000
-- How far from the edge players are put back, so they do not bounce.
local MARGIN = 5
local CHECK_INTERVAL = 3
local SEARCH_RADIUS = 2
local MIN_Y, MAX_Y = -10, 50
local S = core.get_translator("bc_worldedge")

-- Players waiting for their destination to load, by name:
-- {destination, lock, notified, done}.
local waiting = {}

local function is_air(pos)
	return core.get_node(pos).name == "air"
end

-- The lowest free cell with ground below it, within reach of the destination.
-- Returns nil while the area is not loaded, or false if there is nowhere to stand.
local function find_ground(center)
	local best
	for dx = -SEARCH_RADIUS, SEARCH_RADIUS do
		for dz = -SEARCH_RADIUS, SEARCH_RADIUS do
			for y = MAX_Y, MIN_Y, -1 do
				local pos = {x = center.x + dx, y = y, z = center.z + dz}
				local node = core.get_node_or_nil(pos)
				if not node then
					return nil
				end
				if node.name ~= "air" then
					local above = {x = pos.x, y = y + 1, z = pos.z}
					local head = {x = pos.x, y = y + 2, z = pos.z}
					if is_air(above) and is_air(head) and (not best or y + 1 < best.y) then
						best = above
					end
					-- only the top of each column: caves are not used
					break
				end
			end
		end
	end
	return best or false
end

local function release(name)
	local wait = waiting[name]
	waiting[name] = nil
	if not wait then
		return
	end
	local player = core.get_player_by_name(name)
	if player then
		player:set_detach()
	end
	if wait.lock:get_pos() then
		wait.lock:remove()
	end
end

local function opposite(value)
	if value >= EDGE then
		return -(EDGE - MARGIN)
	elseif value <= -EDGE then
		return EDGE - MARGIN
	end
	return value
end

local function start(player, pos)
	local name = player:get_player_name()
	local destination = {x = opposite(pos.x), y = 10, z = opposite(pos.z)}
	local lock = core.add_entity(destination, "bc_worldedge:lock")
	if not lock then
		return
	end
	core.chat_send_player(name, S("Please wait a few seconds. We will teleport you soon."))
	core.emerge_area(
		{x = destination.x - SEARCH_RADIUS, y = MIN_Y, z = destination.z - SEARCH_RADIUS},
		{x = destination.x + SEARCH_RADIUS, y = MAX_Y, z = destination.z + SEARCH_RADIUS})
	player:set_attach(lock, "", {x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	waiting[name] = {destination = destination, lock = lock}
end

local function finish(name, wait)
	local ground = find_ground(wait.destination)
	if ground then
		wait.done = true
		wait.lock:set_pos(ground)
		-- the player is detached once the lock has carried them over
		core.after(0.2, release, name)
	elseif ground == false and not wait.notified then
		wait.notified = true
		core.chat_send_player(name,
			S("Sorry, we have not found a free place yet. Please be patient."))
	end
end

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < CHECK_INTERVAL then
		return
	end
	timer = 0

	for name, wait in pairs(waiting) do
		if not wait.done then
			finish(name, wait)
		end
	end

	for _, player in ipairs(core.get_connected_players()) do
		if not waiting[player:get_player_name()] then
			local pos = vector.round(player:get_pos())
			if math.abs(pos.x) >= EDGE or math.abs(pos.z) >= EDGE then
				start(player, pos)
			end
		end
	end
end)

core.register_on_leaveplayer(function(player)
	release(player:get_player_name())
end)

core.register_entity("bc_worldedge:lock", {
	initial_properties = {is_visible = false, static_save = false},
})
