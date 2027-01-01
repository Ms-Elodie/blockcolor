-- The characters of BlockColor: their looks, hands, movements and dances, the
-- sky above them and what they can do with what is in front of them.

local S = minetest.get_translator("bc_core")

-- The frames printed by models/build_character.lua.
local animations = {
	stand = {x = 0, y = 59},
	walk = {x = 60, y = 89},
	run = {x = 90, y = 109},
	mine = {x = 110, y = 129},
	walk_mine = {x = 130, y = 159},
	sit = {x = 160, y = 219},
	sleep = {x = 220, y = 279},
	computer = {x = 280, y = 303},
	cook = {x = 304, y = 343},
	wash = {x = 344, y = 373},
	eat = {x = 374, y = 413},
	work = {x = 414, y = 443},
	jump = {x = 444, y = 463},
	dance_wave = {x = 464, y = 523},
	dance_disco = {x = 524, y = 583},
	dance_robot = {x = 584, y = 643},
	dance_sway = {x = 644, y = 703},
	dance_windmill = {x = 704, y = 763},
	dance_kick = {x = 764, y = 823},
	dance_star = {x = 824, y = 883},
	swim = {x = 884, y = 913},
}
local ANIMATION_SPEED = 30
local VISUAL_SIZE = 3.8

bc_core.character_models = {
	female = "bc_character_female.b3d",
	male = "bc_character_male.b3d",
}
-- Kept apart: villagers never get the mayor's look by chance.
bc_core.mayor_model = "bc_character_elodie.b3d"

bc_core.registered_player_models = {}
local models = bc_core.registered_player_models

local function register_character(mesh, texture)
	models[mesh] = {
		animation_speed = ANIMATION_SPEED,
		visual_size = VISUAL_SIZE,
		textures = {texture},
		animations = table.copy(animations),
	}
end

for _, mesh in pairs(bc_core.character_models) do
	register_character(mesh, bc_core.character_texture(
		"#f4d0ad", "#1e88e5", "#43a047", "#5d4037"))
end
register_character(bc_core.mayor_model, "bc_character_elodie.png")

local function hand_name(gender, skin, outfit)
	return ("bc_core:hand_%s_%s_%s"):format(gender, skin:sub(2), outfit:sub(2))
end

-- Items must exist at load time, so every skin and outfit pair is registered.
function bc_core.register_hand(gender, skin, outfit)
	local base = minetest.registered_items[""]
	local tiles = {}
	for i, colour in ipairs({skin, outfit}) do
		tiles[i] = "bc_vehicle.png^[multiply:" .. colour
	end
	minetest.register_node(":" .. hand_name(gender, skin, outfit), {
		description = "",
		drawtype = "mesh",
		mesh = "bc_hand_" .. gender .. ".obj",
		tiles = tiles,
		use_texture_alpha = "opaque",
		paramtype = "light",
		groups = {not_in_creative_inventory = 1},
		wield_scale = {x = 1, y = 1, z = 1},
		range = base.range,
		tool_capabilities = base.tool_capabilities,
		node_placement_prediction = "",
		on_place = function(itemstack) return itemstack end,
		on_drop = function(itemstack) return itemstack end,
	})
end

-- What is known about each connected player, by name.
local states = {}
local function state_of(player)
	local name = player:get_player_name()
	states[name] = states[name] or {}
	return states[name], name
end

-- Set by the vehicles while a player rides them.
bc_core.player_attached = {}

-- The "hand" list is what Luanti draws and uses when nothing is wielded.
function bc_core.player_set_hand(player, gender, skin, outfit)
	local item = hand_name(gender, skin, outfit)
	if not minetest.registered_items[item] then return end
	local inventory = player:get_inventory()
	inventory:set_size("hand", 1)
	inventory:set_stack("hand", 1, item)
	state_of(player).hand = {skin = skin, outfit = outfit}
end

local function held_hand(skin, outfit, colour)
	return "(bc_hand_skin.png^[multiply:" .. skin
		.. ")^(bc_hand_sleeve.png^[multiply:" .. outfit
		.. ")^(bc_hand_palm.png^[multiply:" .. colour .. ")"
end

-- Blocks are held in a hand painted with their colour; the palm colour of each.
local palms = {}
minetest.register_on_mods_loaded(function()
	for name, def in pairs(minetest.registered_items) do
		local colour = type(def.wield_image) == "string" and def.wield_image:match(
			"^color_handwhite%.png%^%(color_handwhite2%.png%^%[colorize:(#%x+):")
		if colour then
			palms[name] = colour
			minetest.override_item(name,
				{wield_image = held_hand("#f4d0ad", "#1e88e5", colour)})
		end
	end
end)

-- Items are shared by everyone, so each held stack gets its owner's colours.
local function dress_held_item(player)
	local hand = state_of(player).hand
	local stack = player:get_wielded_item()
	local palm = palms[stack:get_name()]
	if not hand or not palm then return end
	local image = held_hand(hand.skin, hand.outfit, palm)
	local meta = stack:get_meta()
	if meta:get_string("wield_image") ~= image then
		meta:set_string("wield_image", image)
		player:set_wielded_item(stack)
	end
end

local function current_model(state)
	return state.model and models[state.model]
end

function bc_core.player_set_animation(player, animation, speed)
	local state = state_of(player)
	local model = current_model(state)
	if state.animation == animation or not (model and model.animations[animation]) then
		return
	end
	state.animation = animation
	player:set_animation(model.animations[animation], speed or model.animation_speed)
end

-- Plays an animation from its start, even when it is the current one.
local function restart_animation(player, animation, speed)
	state_of(player).animation = nil
	bc_core.player_set_animation(player, animation, speed)
end

function bc_core.player_stop_dance(player)
	local state = state_of(player)
	if not state.dance then return end
	state.dance = nil
	restart_animation(player, "stand")
	if player.set_camera then
		local mode = player:get_attribute("blockcolor:camera_mode")
		player:set_camera({mode = (mode == "first" or mode == "third") and mode or "any"})
	end
end

-- The player is shown from the front while dancing.
function bc_core.player_dance(player, dance)
	local state, name = state_of(player)
	local model = current_model(state)
	if bc_core.player_attached[name] or not (model and model.animations[dance]) then
		return false
	end
	state.sitting = nil
	-- A short grace, so that the click which starts the dance does not stop it.
	state.dance = {animation = dance, grace = 0.5}
	restart_animation(player, dance)
	if player.set_camera then player:set_camera({mode = "third_front"}) end
	return true
end

function bc_core.player_set_model(player, mesh)
	local state = state_of(player)
	local model = models[mesh]
	if not model or state.model == mesh then return end
	state.model = mesh
	state.sitting = nil
	bc_core.player_stop_dance(player)
	player:set_properties({
		mesh = mesh,
		textures = state.textures or model.textures,
		visual = "mesh",
		visual_size = {x = VISUAL_SIZE, y = VISUAL_SIZE, z = VISUAL_SIZE},
		collisionbox = {-0.285, -0.95, -0.285, 0.285, 0.95, 0.285},
		stepheight = 0.38,
		eye_height = 0.76,
	})
	restart_animation(player, "stand")
end

function bc_core.player_set_textures(player, textures)
	state_of(player).textures = textures
	player:set_properties({textures = textures})
end

function bc_core.player_sit(player)
	if not player or not player:is_player() then return end
	local state = state_of(player)
	if not state.model then return end
	bc_core.player_stop_dance(player)
	state.sitting = true
	restart_animation(player, "sit")
end

-- How high above the middle of its node the seat of a piece of furniture is.
local function seat_height(name)
	if name:find("^bc_furniture:chair2_") then return 0.1 end
	if name:find("^bc_furniture:chair_") then return 0.1875 end
	if name:find("^bc_stairs:stair_") or name:find("^bc_home_furniture:bench") then
		return 0
	end
end

-- Where the second block of a bench is, for each way it can be turned.
local BENCH_SECOND = {[0] = {1, 0}, {0, -1}, {-1, 0}, {0, 1}}

-- The blocks of a seat where someone can sit: a bench has room for two.
local function seat_places(pos, node)
	local side = node and node.name:find("^bc_home_furniture:bench")
		and BENCH_SECOND[node.param2 % 32]
	if not side then return {pos} end
	return {pos, {x = pos.x + side[1], y = pos.y, z = pos.z + side[2]}}
end

local function flat_square(a, b)
	return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2
end

local function same_place(a, b)
	return flat_square(a, b) < 0.16 and math.abs(a.y - b.y) < 0.8
end

-- Whether a player or a villager other than `who` already sits at `spot`.
local function seat_taken(spot, who)
	for _, data in pairs(states) do
		if data.seated and data ~= who and same_place(data.seated.spot, spot) then
			return true
		end
	end
	for _, object in ipairs(minetest.get_objects_inside_radius(spot, 1)) do
		local entity = object:get_luaentity()
		local task = entity and entity ~= who and entity.name == "bc_city:resident"
			and entity.started and entity.task
		if task and (task.action == "sit" or task.action == "computer")
				and same_place(object:get_pos(), spot) then
			return true
		end
	end
	return false
end

-- Where someone sitting on a seat is and looks, with its back behind them.
-- `half` is the distance from their feet to their middle.
function bc_core.seat_spot(pos, node, half)
	local height = node and seat_height(node.name)
	if not height then return end
	local back = minetest.facedir_to_dir(node.param2 % 32)
	local facing = vector.new(-back.x, 0, -back.z)
	return vector.new(pos.x + facing.x * 0.05, pos.y + height + half - 0.22,
		pos.z + facing.z * 0.05), facing
end

-- The free place of a seat nearest to `near`, like seat_spot. Nil when full.
function bc_core.free_seat(pos, node, half, near, who)
	local best, ahead
	for _, place in ipairs(seat_places(pos, node)) do
		local spot, facing = bc_core.seat_spot(place, node, half)
		if spot and not seat_taken(spot, who)
				and (not best or flat_square(spot, near) < flat_square(best, near)) then
			best, ahead = spot, facing
		end
	end
	return best, ahead
end

local function preferred_view(player)
	local mode = player:get_attribute("blockcolor:camera_mode")
	return (mode == "first" or mode == "third") and mode or "any"
end

-- Back to first person after a bed or a seat, unless third person was chosen on
-- the phone. "any" alone would leave the view where it is, and the server cannot
-- know which one was used before.
local function restore_view(player)
	if not player.set_camera then return end
	local mode = preferred_view(player)
	if mode ~= "any" then
		player:set_camera({mode = mode})
		return
	end
	player:set_camera({mode = "first"})
	local name = player:get_player_name()
	-- The client needs a moment in first person before the view is freed again.
	minetest.after(0.2, function()
		local current = minetest.get_player_by_name(name)
		local state = current and state_of(current)
		if state and not state.sleeping and not state.dance then
			current:set_camera({mode = "any"})
		end
	end)
end

function bc_core.player_stand_up(player)
	local state, name = state_of(player)
	local seat = state.seated
	if not seat then return end
	state.seated, state.sitting = nil, nil
	bc_core.player_attached[name] = false
	player:set_detach()
	seat.anchor:remove()
	player:set_pos(seat.from)
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	restore_view(player)
	restart_animation(player, "stand")
end

-- The anchors are sprites: their yaw does not turn the character, so the
-- attachment does, and it turns the other way round.
local function attach_turned(player, anchor, yaw)
	player:set_attach(anchor, "", {x = 0, y = 0, z = 0},
		{x = 0, y = -math.deg(yaw), z = 0})
end

local function sit_on(player, pos, node)
	local state, name = state_of(player)
	if not (node and seat_height(node.name)) or not current_model(state)
			or bc_core.player_attached[name] then
		return false
	end
	local spot, facing = bc_core.free_seat(pos, node, 0.95, player:get_pos(), state)
	-- A full seat: stay standing.
	if not spot then return true end
	local anchor = minetest.add_entity(spot, "bc_core:bed_anchor")
	if not anchor then return false end
	bc_core.player_stop_dance(player)
	state.sitting = true
	state.seated = {anchor = anchor, pos = vector.new(pos), spot = spot,
		time = 0, from = player:get_pos()}
	bc_core.player_attached[name] = true
	attach_turned(player, anchor, minetest.dir_to_yaw(facing))
	player:set_look_horizontal(minetest.dir_to_yaw(facing))
	player:set_eye_offset({x = 0, y = -5, z = 0}, {x = 0, y = -5, z = 0})
	if player.set_camera then player:set_camera({mode = "third"}) end
	restart_animation(player, "sit")
	return true
end

-- Whatever is in hand: placing against a seat still works while sneaking.
function bc_core.player_interact_seat(player, itemstack, pos, node)
	if not (pos and sit_on(player, pos, node)) then bc_core.player_sit(player) end
	return itemstack
end

-- Moving gets a player up from their seat.
local function stay_seated(player, dtime)
	local seat = state_of(player).seated
	local keys = player:get_player_control()
	seat.time = seat.time + dtime
	local node = minetest.get_node_or_nil(seat.pos)
	if (node and not seat_height(node.name)) or (seat.time > 0.5
			and (keys.jump or keys.sneak or keys.up or keys.down
				or keys.left or keys.right)) then
		bc_core.player_stand_up(player)
	end
end

-- A short hello, which the villagers around answer. The same key press or the
-- phone button start it.
function bc_core.player_wave(player)
	if not bc_core.player_dance(player, "dance_wave") then return false end
	state_of(player).dance.time_left = 2.5
	if blockcolor_city and blockcolor_city.wave_back then
		blockcolor_city.wave_back(player)
	end
	return true
end

-- What keeps a sleeper still and turned the right way, whatever they look at.
minetest.register_entity("bc_core:bed_anchor", {
	initial_properties = {
		visual = "sprite",
		textures = {"blank.png"},
		physical = false,
		pointable = false,
		static_save = false,
	},
})

function bc_core.player_wake(player)
	local state, name = state_of(player)
	local sleep = state.sleeping
	if not sleep then return end
	state.sleeping = nil
	bc_core.player_attached[name] = false
	player:set_detach()
	sleep.anchor:remove()
	player:set_pos(sleep.from)
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	restore_view(player)
	restart_animation(player, "stand")
end

-- `pos` is the foot of a bed which faces `param2`, towards its pillow.
function bc_core.player_sleep(player, pos, param2)
	local state, name = state_of(player)
	if not current_model(state) or bc_core.player_attached[name] then return false end
	for other, data in pairs(states) do
		if other ~= name and data.sleeping
				and vector.distance(data.sleeping.bed, pos) < 0.5 then
			return false
		end
	end
	local towards = minetest.facedir_to_dir(param2)
	local spot = vector.offset(pos, towards.x * 0.35, 0.95, towards.z * 0.35)
	local anchor = minetest.add_entity(spot, "bc_core:bed_anchor")
	if not anchor then return false end
	bc_core.player_stop_dance(player)
	-- The lying pose has its head behind the character.
	local yaw = minetest.dir_to_yaw(vector.multiply(towards, -1))
	anchor:set_yaw(yaw)
	state.sitting = nil
	state.sleeping = {anchor = anchor, bed = vector.new(pos), time = 0,
		from = player:get_pos()}
	bc_core.player_attached[name] = true
	attach_turned(player, anchor, yaw)
	player:set_eye_offset({x = 0, y = -10, z = 0}, {x = 0, y = -6, z = 0})
	if player.set_camera then player:set_camera({mode = "third"}) end
	restart_animation(player, "sleep")
	return true
end

-- The beds players are sleeping in.
function bc_core.sleeping_positions()
	local list = {}
	for _, state in pairs(states) do
		if state.sleeping then list[#list + 1] = state.sleeping.bed end
	end
	return list
end

-- The night passes once everyone is asleep.
local function sleep_through(player, dtime)
	local sleep = state_of(player).sleeping
	local keys = player:get_player_control()
	sleep.time = sleep.time + dtime
	if sleep.time > 0.5 and (keys.jump or keys.sneak or keys.up or keys.down
			or keys.left or keys.right) then
		bc_core.player_wake(player)
		return
	end
	if sleep.time < 3 or not bc_core.is_night() then return end
	for _, other in ipairs(minetest.get_connected_players()) do
		if not state_of(other).sleeping then return end
	end
	minetest.set_timeofday(0.23)
end

-- Seats a player on a vehicle; height is in tenths of a node from its center.
function bc_core.player_board(player, vehicle, height, pose)
	local name = player:get_player_name()
	bc_core.player_wake(player)
	bc_core.player_stand_up(player)
	bc_core.player_stop_dance(player)
	player:set_attach(vehicle, "", {x = 0, y = height, z = 0}, {x = 0, y = 0, z = 0})
	bc_core.player_attached[name] = true
	player:set_eye_offset({x = 0, y = -4, z = 0}, {x = 0, y = -4, z = 0})
	minetest.after(0.2, function()
		if bc_core.player_attached[name] then
			bc_core.player_set_animation(player, pose or "sit", ANIMATION_SPEED)
		end
	end)
end

function bc_core.player_unboard(player)
	player:set_detach()
	bc_core.player_attached[player:get_player_name()] = false
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	bc_core.player_set_animation(player, "stand", ANIMATION_SPEED)
end

-- Textures for the paint, dark and light parts of the vehicle meshes, and the
-- accent and signal lamps of the service vehicles.
function bc_core.vehicle_textures(colour, accent, signal)
	local textures = {}
	for i, hex in ipairs({colour, "34343c", "dce8f0", accent, signal}) do
		textures[i] = "bc_vehicle.png^[multiply:#" .. hex
	end
	return textures
end

local function in_water(player)
	local node = minetest.get_node_or_nil(vector.offset(player:get_pos(), 0, -0.2, 0))
	local def = node and minetest.registered_nodes[node.name]
	return def ~= nil and (def.liquidtype or "none") ~= "none"
end

-- The choice of the animation which matches what the player is doing.
local function animate(player, dtime)
	local state, name = state_of(player)
	local model = current_model(state)
	if state.sleeping then return sleep_through(player, dtime) end
	if state.seated then return stay_seated(player, dtime) end
	if not model or bc_core.player_attached[name] then return end

	local keys = player:get_player_control()
	local walking = keys.up or keys.down or keys.left or keys.right
	local acting = walking or keys.jump or keys.LMB

	if acting then state.sitting = nil end
	local dance = state.dance
	if dance then
		dance.grace = dance.grace - dtime
		if dance.time_left then dance.time_left = dance.time_left - dtime end
		if (dance.grace <= 0 and (acting or keys.sneak))
				or (dance.time_left and dance.time_left <= 0) then
			bc_core.player_stop_dance(player)
		end
	end
	if keys.aux1 and not state.aux1 and not acting and not state.dance then
		bc_core.player_wave(player)
	end
	state.aux1 = keys.aux1

	local speed = model.animation_speed / (keys.sneak and 2 or 1)
	local set = bc_core.player_set_animation
	if state.dance then
		set(player, state.dance.animation)
	elseif state.sitting then
		set(player, "sit")
	elseif in_water(player) then
		set(player, "swim", walking and speed or speed / 2)
	elseif keys.jump then
		set(player, "jump", speed)
	elseif walking then
		-- Sneaking changes the speed of the same animation.
		if state.sneaking ~= keys.sneak then
			state.animation = nil
			state.sneaking = keys.sneak
		end
		local gait = keys.LMB and "walk_mine"
			or keys.aux1 and not keys.sneak and "run" or "walk"
		set(player, gait, speed)
	elseif keys.LMB then
		set(player, "mine")
	else
		set(player, "stand", speed)
	end
end

-- The smiling sun and the sleeping moon. The engine shows them upside down in
-- the second half of the day: they are turned back then.
local function set_faces(player)
	local turned = (minetest.get_timeofday() or 0) > 0.5
	local state = state_of(player)
	if state.turned_sky == turned then return end
	state.turned_sky = turned
	local turn = turned and "^[transformR180" or ""
	-- An empty tonemap keeps their colours at sunrise and sunset.
	player:set_sun({texture = "bc_sky_sun.png" .. turn, tonemap = "", scale = 1.8})
	player:set_moon({texture = "bc_sky_moon.png" .. turn, tonemap = "", scale = 1.8})
end

local function set_sky(player)
	if not (player.set_sky and player.set_sun) then return end
	player:set_sky({fog = {fog_distance = 200, fog_start = 0.72}})
	-- The engine's own stars are too faint to be seen well.
	if player.set_stars then
		player:set_stars({visible = true, count = 2000,
			star_color = "#fffbe0ff", scale = 1.4})
	end
	state_of(player).turned_sky = nil
	set_faces(player)
end

local function is_seat(name, def)
	return (def.groups and (def.groups.seat or 0) > 0)
		or name:find("^bc_furniture:chair") ~= nil
end

-- What a right click or a tap would do with a node, if anything.
local function node_action(pos)
	local node = minetest.get_node_or_nil(pos)
	local def = node and minetest.registered_nodes[node.name]
	if not def then return end
	if is_seat(node.name, def) then return S("Sit") end
	if type(def.on_rightclick) ~= "function" then return end
	if def.groups and (def.groups.bed or 0) > 0 then return S("Sleep") end
	if def.groups and (def.groups.door or 0) > 0 then return S("Open / close") end
	return S("Interact")
end

local function pointed_action(player)
	if not minetest.raycast then return end
	local feet = player:get_pos()
	local eye = vector.offset(feet, 0, 0.76, 0)
	local finish = vector.add(eye, vector.multiply(player:get_look_dir(), 4))
	for pointed in minetest.raycast(eye, finish, true, false) do
		if pointed.type == "node" then
			-- Aiming at something else than the floor answers false, so that a
			-- seat nearby is not offered instead.
			local action = node_action(pointed.under)
			if action then return action end
			if pointed.under.y > feet.y - 0.1 then return false end
		elseif pointed.type == "object" then
			local entity = pointed.ref:get_luaentity()
			if entity and entity.name == "bc_city:resident" then return S("Talk") end
		end
	end
end

-- A seat close by can be used without aiming at it exactly.
local function seat_nearby(player)
	local pos = vector.round(player:get_pos())
	local found = minetest.find_nodes_in_area(vector.offset(pos, -2, -1, -2),
		vector.offset(pos, 2, 1, 2), {"group:seat", "group:furniture", "group:stair"})
	for _, seat in ipairs(found) do
		local node = minetest.get_node_or_nil(seat)
		local def = node and minetest.registered_nodes[node.name]
		if def and is_seat(node.name, def) and vector.distance(pos, seat) <= 2.5 then
			return S("Sit")
		end
	end
end

local function show_prompt(player)
	local state = state_of(player)
	if not state.hud then return end
	local action
	if not state.sleeping then
		action = pointed_action(player)
		if action == nil then action = seat_nearby(player) end
	end
	local text = action and S("Right click or tap: @1", action) or ""
	if state.prompt ~= text then
		state.prompt = text
		player:hud_change(state.hud, "text", text)
	end
end

-- Runs `action` for every player, every `interval` seconds (0: every step).
local function every(interval, action)
	local elapsed = 0
	minetest.register_globalstep(function(dtime)
		elapsed = elapsed + dtime
		if elapsed < interval then return end
		elapsed = 0
		for _, player in ipairs(minetest.get_connected_players()) do
			action(player, dtime)
		end
	end)
end

every(0, animate)
every(0.12, show_prompt)
every(0.2, dress_held_item)
every(2, function(player)
	if player.set_sun then set_faces(player) end
end)

minetest.register_on_joinplayer(function(player)
	local state, name = state_of(player)
	bc_core.player_attached[name] = false
	bc_core.player_set_model(player, bc_core.character_models.female)
	set_sky(player)
	local still = {x = 0, y = 0}
	player:set_local_animation(still, still, still, still, 0)

	-- One slot only: the items and colours are chosen on the phone.
	player:hud_set_hotbar_itemcount(1)
	player:hud_set_hotbar_image("gui_hotbar.png")
	player:hud_set_hotbar_selected_image("gui_hotbar_selected.png")
	if player.hud_set_flags then
		player:hud_set_flags({minimap = true})
	end
	if player.set_minimap_modes then
		player:set_minimap_modes({
			{type = "off", label = S("Minimap off")},
			{type = "surface", label = S("World map"), size = 128},
		}, 1)
	end
	state.prompt = ""
	state.hud = player:hud_add({
		hud_elem_type = "text",
		name = "interaction_prompt",
		number = 0xFFFFFF,
		scale = {x = 100, y = 20},
		text = "",
		position = {x = 0.5, y = 0.82},
		offset = {x = 0, y = 0},
		alignment = {x = 0, y = 0},
	})
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	if states[name] and states[name].sleeping then states[name].sleeping.anchor:remove() end
	if states[name] and states[name].seated then states[name].seated.anchor:remove() end
	states[name] = nil
	bc_core.player_attached[name] = nil
end)
