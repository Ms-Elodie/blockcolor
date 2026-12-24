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

local character_animations = {
	stand = {x = 1, y = 19},
	walk = {x = 20, y = 38},
	work = {x = 39, y = 57},
	mine = {x = 39, y = 57},
	walk_mine = {x = 39, y = 57},
	sit = {x = 58, y = 76},
	sleep = {x = 77, y = 95},
	lay = {x = 77, y = 95},
	computer = {x = 96, y = 114},
	cook = {x = 115, y = 133},
	wash = {x = 134, y = 152},
	eat = {x = 153, y = 171},
	jump = {x = 172, y = 190},
	die = {x = 191, y = 210},
}

local original_character_animations = {
	stand = {x = 26, y = 266},
	walk = {x = 295, y = 320},
	work = {x = 426, y = 581},
	mine = {x = 268, y = 292},
	walk_mine = {x = 268, y = 292},
	sit = {x = 26, y = 266},
	sleep = {x = 339, y = 424},
	lay = {x = 339, y = 424},
	computer = {x = 426, y = 581},
	cook = {x = 426, y = 581},
	wash = {x = 426, y = 581},
	eat = {x = 426, y = 581},
	jump = {x = 295, y = 320},
	die = {x = 339, y = 424},
}

local function register_character_model(name, textures)
	bc_core.player_register_model(name, {
		animation_speed = 30,
		visual_size = 0.48,
		textures = textures,
		texture_layers = {skin = {1, 2, 4, 5}, hair = 3, outfit = 6, pants = 7},
		animations = table.copy(character_animations),
	})
end

register_character_model("character_male.b3d", {
	"tex_human_male_body_1.png",
	"tex_human_male_feet_1.png",
	"tex_human_male_hair_1.png",
	"tex_human_male_hands_1.png",
	"tex_human_male_head_1.png",
	"tex_human_male_light_armor_4.png",
	"tex_human_male_light_armor_4_skirt.png",
	"tex_human_female_light_boots.png",
})
register_character_model("character_female.b3d", {
	"tex_human_female_body_1.png",
	"tex_human_female_feet_1.png",
	"tex_human_female_hair_1.png",
	"tex_human_female_hands_1.png",
	"tex_human_female_head_1.png",
	"tex_human_female_light_armor_4.png",
	"tex_human_female_light_armor_4_skirt.png",
	"tex_human_female_light_boots.png",
})

-- Keep the previous model available to integrations that still request it.
bc_core.player_register_model("character.b3d", {
	animation_speed = 60,
	visual_size = 0.48,
	textures = {bc_core.character_texture("#f4d0ad", "#1e88e5", "#43a047")},
	animations = table.copy(original_character_animations),
})

-- Player stats and animations
local player_model = {}
local player_textures = {}
local player_anim = {}
local player_sneak = {}
local player_sitting = {}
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
	player_sitting[name] = true
	player_anim[name] = nil
	bc_core.player_set_animation(player, "sit")
end

function bc_core.player_interact_seat(player, itemstack, pointed_thing)
	if not itemstack or itemstack:is_empty() then
		bc_core.player_sit(player)
		return itemstack
	end
	return minetest.item_place(itemstack, player, pointed_thing)
end

-- Update appearance when the player joins
minetest.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	bc_core.player_attached[name] = false
	bc_core.player_set_model(player, "character.b3d")
	player:set_local_animation({x=0, y=0}, {x=0, y=0}, {x=0, y=0}, {x=0, y=0}, 0)

	player:hud_set_hotbar_image("gui_hotbar.png")
	player:hud_set_hotbar_selected_image("gui_hotbar_selected.png")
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
			local walking = false
			local animation_speed_mod = model.animation_speed or 30

			-- Determine if the player is walking
			if controls.up or controls.down or controls.left or controls.right
					or controls.jump or controls.LMB then
				player_sitting[name] = nil
			end
			if player_sitting[name] then
				player_set_animation(player, "sit")
			elseif controls.up or controls.down or controls.left or controls.right then
				walking = true
			end

			-- Determine if the player is sneaking, and reduce animation speed if so
			if controls.sneak then
				animation_speed_mod = animation_speed_mod / 2
			end

			-- Apply animations based on what the player is doing
			if player:get_hp() == 0 then
				player_sitting[name] = nil
				player_set_animation(player, "die")
			elseif player_sitting[name] then
				player_set_animation(player, "sit")
			elseif walking then
				if player_sneak[name] ~= controls.sneak then
					player_anim[name] = nil
					player_sneak[name] = controls.sneak
				end
				if controls.LMB then
					player_set_animation(player, "walk_mine", animation_speed_mod)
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
