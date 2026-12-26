-- Minetest 0.4 mod: player
-- See README.txt for licensing and other information.

local S = minetest.get_translator("bc_core")

-- Player animation blending
-- Note: This is currently broken due to a bug in Irrlicht, leave at 0
local animation_blend = 0

bc_core.registered_player_models = { }

-- Local for speed.
local models = bc_core.registered_player_models

function bc_core.player_register_model(name, def)
	models[name] = def
end

-- The frames printed by models/build_character.lua.
local character_animations = {
	stand = {x = 0, y = 59},
	walk = {x = 60, y = 89},
	run = {x = 90, y = 109},
	mine = {x = 110, y = 129},
	walk_mine = {x = 130, y = 159},
	sit = {x = 160, y = 219},
	sleep = {x = 220, y = 279},
	lay = {x = 220, y = 279},
	die = {x = 220, y = 279},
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
}

bc_core.character_models = {
	female = "bc_character_female.b3d",
	male = "bc_character_male.b3d",
}
-- Kept apart: villagers never get the mayor's look by chance.
bc_core.mayor_model = "bc_character_elodie.b3d"

local function register_character(name, texture)
	bc_core.player_register_model(name, {
		animation_speed = 30,
		visual_size = 3.8,
		textures = {texture},
		animations = table.copy(character_animations),
	})
end

for _, name in pairs(bc_core.character_models) do
	register_character(name, bc_core.character_texture(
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

-- The "hand" list is what Luanti draws and uses when nothing is wielded.
local hand_colours = {}

function bc_core.player_set_hand(player, gender, skin, outfit)
	local name = hand_name(gender, skin, outfit)
	if not minetest.registered_items[name] then return end
	local inventory = player:get_inventory()
	inventory:set_size("hand", 1)
	inventory:set_stack("hand", 1, name)
	hand_colours[player:get_player_name()] = {skin = skin, outfit = outfit}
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
	local colours = hand_colours[player:get_player_name()]
	local stack = player:get_wielded_item()
	local palm = palms[stack:get_name()]
	if not colours or not palm then return end
	local image = held_hand(colours.skin, colours.outfit, palm)
	local meta = stack:get_meta()
	if meta:get_string("wield_image") ~= image then
		meta:set_string("wield_image", image)
		player:set_wielded_item(stack)
	end
end

local hand_timer = 0
minetest.register_globalstep(function(dtime)
	hand_timer = hand_timer + dtime
	if hand_timer < 0.2 then return end
	hand_timer = 0
	for _, player in ipairs(minetest.get_connected_players()) do
		dress_held_item(player)
	end
end)

-- Player stats and animations
local player_model = {}
local player_textures = {}
local player_anim = {}
local player_sneak = {}
local player_sitting = {}
-- Dance animation and the time before moving stops it.
local player_dancing = {}
local interaction_huds = {}
local interaction_texts = {}
bc_core.player_attached = {}

function bc_core.player_get_animation(player)
	local name = player:get_player_name()
	return {
		model = player_model[name],
		textures = player_textures[name],
		animation = player_anim[name],
	}
end

-- Called when a player's appearance needs to be updated
function bc_core.player_set_model(player, model_name)
	local name = player:get_player_name()
	local model = models[model_name]
	if model then
		if player_model[name] == model_name then
			return
		end
		player_model[name] = model_name
		player_sitting[name] = nil
		bc_core.player_stop_dance(player)
		player:set_properties({
			mesh = model_name,
			textures = player_textures[name] or model.textures,
			visual = "mesh",
			visual_size = model.visual_size and {
				x = model.visual_size, y = model.visual_size, z = model.visual_size,
			} or 3.8,
			collisionbox = model.collisionbox or {-0.285, -0.95, -0.285, 0.285, 0.95, 0.285},
			stepheight = model.stepheight or 0.38,
			eye_height = model.eye_height or 0.76,
		})
		player_anim[name] = nil
		bc_core.player_set_animation(player, "stand")
	else
		player_model[name] = nil
		player:set_properties({
			textures = { "player.png", "player_back.png", },
			visual = "upright_sprite",
		})
	end
end

function bc_core.player_set_textures(player, textures)
	local name = player:get_player_name()
	player_textures[name] = textures
	player:set_properties({textures = textures,})
end

function bc_core.player_set_animation(player, anim_name, speed)
	local name = player:get_player_name()
	if player_anim[name] == anim_name then
		return
	end
	local model = player_model[name] and models[player_model[name]]
	if not (model and model.animations[anim_name]) then
		return
	end
	local anim = model.animations[anim_name]
	player_anim[name] = anim_name
	player:set_animation(anim, speed or model.animation_speed, animation_blend)
end

function bc_core.player_sit(player)
	if not player or not player:is_player() then return end
	local name = player:get_player_name()
	if not player_model[name] then return end
	bc_core.player_stop_dance(player)
	player_sitting[name] = true
	player_anim[name] = nil
	bc_core.player_set_animation(player, "sit")
end

-- The player is shown from the front while dancing.
function bc_core.player_dance(player, dance)
	local name = player:get_player_name()
	local model = player_model[name] and models[player_model[name]]
	if bc_core.player_attached[name] or not (model and model.animations[dance]) then
		return false
	end
	player_sitting[name] = nil
	player_dancing[name] = {animation = dance, grace = 0.5}
	player_anim[name] = nil
	bc_core.player_set_animation(player, dance)
	if player.set_camera then player:set_camera({mode = "third_front"}) end
	return true
end

function bc_core.player_stop_dance(player)
	local name = player:get_player_name()
	if not player_dancing[name] then return end
	player_dancing[name] = nil
	player_anim[name] = nil
	bc_core.player_set_animation(player, "stand")
	if player.set_camera then
		local mode = player:get_attribute("blockcolor:camera_mode")
		player:set_camera({mode = (mode == "first" or mode == "third") and mode or "any"})
	end
end

function bc_core.player_get_dance(player)
	local dance = player_dancing[player:get_player_name()]
	return dance and dance.animation
end

function bc_core.player_interact_seat(player, itemstack, pointed_thing)
	if itemstack and not itemstack:is_empty() then return itemstack end
	bc_core.player_sit(player)
	return itemstack
end

-- Seats a player on a vehicle; height is in tenths of a node from its center.
function bc_core.player_board(player, vehicle, height, pose)
	local name = player:get_player_name()
	bc_core.player_stop_dance(player)
	player:set_attach(vehicle, "", {x = 0, y = height, z = 0}, {x = 0, y = 0, z = 0})
	bc_core.player_attached[name] = true
	player:set_eye_offset({x = 0, y = -4, z = 0}, {x = 0, y = -4, z = 0})
	minetest.after(0.2, function()
		if bc_core.player_attached[name] then
			bc_core.player_set_animation(player, pose or "sit", 30)
		end
	end)
end

function bc_core.player_unboard(player)
	player:set_detach()
	bc_core.player_attached[player:get_player_name()] = false
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	bc_core.player_set_animation(player, "stand", 30)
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

-- Soft pinkish clouds in fair weather, darker and denser ones under the rain.
function bc_core.set_clouds(player, raining)
	if not player.set_clouds then return end
	player:set_clouds({
		density = raining and 0.62 or 0.36,
		color = raining and "#9aa6b8f0" or "#fff1f7eb",
		ambient = raining and "#20242c" or "#4a3a52",
		thickness = 22,
		height = 140,
		speed = {x = 0.8, z = 0.4},
	})
end

-- The smiling sun and the sleeping moon. The engine shows them upside down in
-- the second half of the day: they are turned back then.
local turned_skies = {}
local function set_faces(player)
	local turned = (minetest.get_timeofday() or 0) > 0.5
	local name = player:get_player_name()
	if turned_skies[name] == turned then return end
	turned_skies[name] = turned
	local turn = turned and "^[transformR180" or ""
	-- An empty tonemap keeps their colours at sunrise and sunset.
	player:set_sun({texture = "bc_sky_sun.png" .. turn, tonemap = "", scale = 1.8})
	player:set_moon({texture = "bc_sky_moon.png" .. turn, tonemap = "", scale = 1.8})
end

local function set_sky(player)
	if not (player.set_sky and player.set_sun) then return end
	player:set_sky({
		fog = {
			fog_distance = 200,
			fog_start = 0.72,
		},
	})
	turned_skies[player:get_player_name()] = nil
	set_faces(player)
	bc_core.set_clouds(player, false)
end

if minetest.register_globalstep then
	local sky_timer = 0
	minetest.register_globalstep(function(dtime)
		sky_timer = sky_timer + dtime
		if sky_timer < 2 then return end
		sky_timer = 0
		for _, player in ipairs(minetest.get_connected_players()) do
			if player.set_sun then set_faces(player) end
		end
	end)
end

-- Update appearance when the player joins
minetest.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	bc_core.player_attached[name] = false
	bc_core.player_set_model(player, bc_core.character_models.female)
	set_sky(player)
	player:set_local_animation({x=0, y=0}, {x=0, y=0}, {x=0, y=0}, {x=0, y=0}, 0)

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
	interaction_huds[name] = player:hud_add({
		hud_elem_type = "text",
		name = "interaction_prompt",
		number = 0xFFFFFF,
		scale = {x = 100, y = 20},
		text = "",
		position = {x = 0.5, y = 0.82},
		offset = {x = 0, y = 0},
		alignment = {x = 0, y = 0},
	})
	interaction_texts[name] = ""
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	player_model[name] = nil
	player_anim[name] = nil
	player_textures[name] = nil
	player_sitting[name] = nil
	player_dancing[name] = nil
	interaction_huds[name] = nil
	interaction_texts[name] = nil
	bc_core.player_attached[name] = nil
end)

-- Localize for better performance.
local player_set_animation = bc_core.player_set_animation
local player_attached = bc_core.player_attached

local function is_seat(name, def)
	if def.groups and (def.groups.seat or 0) > 0 then return true end
	return name:find("^ma_pops_furniture:chair") ~= nil
end

local function is_interactable(name, def)
	return is_seat(name, def) or type(def.on_rightclick) == "function"
end

local function pointed_interaction(player)
	if not minetest.raycast then return end
	local pos = player:get_pos()
	local eye = vector.offset(pos, 0, 1.35, 0)
	local finish = vector.add(eye, vector.multiply(player:get_look_dir(), 4))
	for pointed in minetest.raycast(eye, finish, false, false) do
		if pointed.type == "node" and pointed.under then
			local node = minetest.get_node_or_nil(pointed.under)
			local def = node and minetest.registered_nodes[node.name]
			if def and is_interactable(node.name, def) then
				return node.name, pointed.under, is_seat(node.name, def)
			end
		end
	end
end

local function nearby_seat(player)
	local pos = vector.round(player:get_pos())
	local minp = vector.offset(pos, -2, -1, -2)
	local maxp = vector.offset(pos, 2, 1, 2)
	local seats = minetest.find_nodes_in_area(minp, maxp, {
		"group:seat", "group:furniture", "group:stair",
	})
	local nearest, nearest_distance
	for _, seat_pos in ipairs(seats) do
		local node = minetest.get_node_or_nil(seat_pos)
		local def = node and minetest.registered_nodes[node.name]
		if def and is_seat(node.name, def) then
			local distance = vector.distance(pos, seat_pos)
			if distance <= 2.5 and (not nearest_distance or distance < nearest_distance) then
				nearest, nearest_distance = {node.name, seat_pos, true}, distance
			end
		end
	end
	if nearest then return nearest[1], nearest[2], nearest[3] end
end

local function interaction_target(player)
	local name, pos, seat = pointed_interaction(player)
	if name then return name, pos, seat end
	return nearby_seat(player)
end

local interaction_timer = 0
minetest.register_globalstep(function(dtime)
	interaction_timer = interaction_timer + dtime
	local refresh = interaction_timer >= 0.12
	if refresh then interaction_timer = 0 end

	for _, player in ipairs(minetest.get_connected_players()) do
		local name = player:get_player_name()
		if refresh then
			local node_name, _, seat = interaction_target(player)
			local hud = interaction_huds[name]
			if hud then
				local text = node_name and (seat
					and "[RMB / Tap] " .. S("Sit")
					or "[RMB / Tap] " .. S("Interact")) or ""
				if interaction_texts[name] ~= text then
					player:hud_change(hud, "text", text)
					interaction_texts[name] = text
				end
			end
		end
	end
end)

-- Check each player and apply animations
minetest.register_globalstep(function(dtime)
	for _, player in pairs(minetest.get_connected_players()) do
		local name = player:get_player_name()
		local model_name = player_model[name]
		local model = model_name and models[model_name]
		if model and not player_attached[name] then
			local controls = player:get_player_control()
			local moving = false
			local animation_speed_mod = model.animation_speed or 30

			-- Clear a seated pose when the player starts moving.
			if controls.up or controls.down or controls.left or controls.right
					or controls.jump or controls.LMB then
				player_sitting[name] = nil
			end
			local dance = player_dancing[name]
			if dance then
				dance.grace = dance.grace - dtime
				if player:get_hp() == 0 or dance.grace <= 0 and (controls.up
						or controls.down or controls.left or controls.right
						or controls.jump or controls.sneak or controls.LMB) then
					bc_core.player_stop_dance(player)
				end
			end

			if player_sitting[name] then
				player_set_animation(player, "sit")
			elseif controls.up or controls.down or controls.left or controls.right then
				moving = true
			end

			-- Determine if the player is sneaking, and reduce animation speed if so
			if controls.sneak then
				animation_speed_mod = animation_speed_mod / 2
			end

			-- Apply animations based on what the player is doing
			if player:get_hp() == 0 then
				player_sitting[name] = nil
				player_set_animation(player, "die")
			elseif player_dancing[name] then
				player_set_animation(player, player_dancing[name].animation)
			elseif player_sitting[name] then
				player_set_animation(player, "sit")
			elseif controls.jump then
				player_set_animation(player, "jump", animation_speed_mod)
			elseif moving then
				if player_sneak[name] ~= controls.sneak then
					player_anim[name] = nil
					player_sneak[name] = controls.sneak
				end
				if controls.LMB then
					player_set_animation(player, "walk_mine", animation_speed_mod)
				elseif controls.aux1 and not controls.sneak then
					player_set_animation(player, "run", animation_speed_mod)
				else
					player_set_animation(player, "walk", animation_speed_mod)
				end
			elseif controls.LMB then
				player_set_animation(player, "mine")
			else
				player_set_animation(player, "stand", animation_speed_mod)
			end
		end
	end
end)
