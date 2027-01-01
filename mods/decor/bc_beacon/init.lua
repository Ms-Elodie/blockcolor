-- Beacons: a glass block with a lit core. The active ones shoot a beam of light
-- straight up.

local BEAM_HEIGHT = 180

local hand = "color_handwhite.png^(color_handwhite2.png^[colorize:#%s:70)"

local function tint(texture, hex)
	return texture .. "^[colorize:#" .. hex .. ":70"
end

local function is_beam(name)
	return name:find("^bc_beacon:%a+base$") ~= nil or name:find("^bc_beacon:%a+beam$") ~= nil
end

-- Clears the beam above a beacon, and nothing else.
local function remove_beam(pos)
	for step = 1, BEAM_HEIGHT do
		local above = {x = pos.x, y = pos.y + step, z = pos.z}
		if not is_beam(core.get_node(above).name) then
			return
		end
		core.remove_node(above)
	end
end

local function register_block(name, description, image, hex)
	core.register_node(name, {
		description = description,
		drawtype = "mesh",
		mesh = "block_in_block.obj",
		tiles = {tint("color_white.png", hex), "beacon_glass.png"},
		inventory_image = tint(image, hex),
		wield_image = hand:format(hex),
		wield_scale = {x = 1, y = 1, z = 0.5},
		paramtype = "light",
		light_source = 13,
		use_texture_alpha = "clip",
		is_ground_content = false,
		groups = {cracky = 3},
		sounds = bc_core.sound_stone(),
		selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0.5, 0.5}},
		on_destruct = remove_beam,
	})
end

local function register_beam_node(name, hex, light)
	core.register_node(name, {
		drawtype = "plantlike",
		tiles = {tint("beam.png", hex)},
		paramtype = "light",
		light_source = light,
		walkable = false,
		diggable = false,
		pointable = false,
		buildable_to = true,
		is_ground_content = false,
		groups = {not_in_creative_inventory = 1},
	})
end

core.register_node("bc_beacon:empty", {
	description = "Unactivated Beacon",
	drawtype = "mesh",
	mesh = "block_in_block.obj",
	tiles = {"color_white.png", "beacon_glass.png"},
	inventory_image = "beaconoff.png",
	wield_image = "color_handwhite.png",
	wield_scale = {x = 1, y = 1, z = 0.5},
	paramtype = "light",
	light_source = 3,
	use_texture_alpha = "clip",
	is_ground_content = false,
	groups = {cracky = 3},
	sounds = bc_core.sound_stone(),
})

for _, entry in ipairs(source_list) do
	local color, hex = entry[1], entry[3]
	local base, beam = "bc_beacon:" .. color .. "base", "bc_beacon:" .. color .. "beam"

	register_block("bc_beacon:off" .. color, "Beacon" .. color, "beaconoff.png", hex)
	register_block("bc_beacon:" .. color, "Beacon" .. color, "beaconon.png", hex)
	register_beam_node(base, hex, 13)
	register_beam_node(beam, hex, core.LIGHT_MAX)

	-- The beam stops at the first node that is not free.
	core.register_abm({
		label = "Beacon beam",
		nodenames = {"bc_beacon:" .. color},
		interval = 16,
		chance = 1,
		action = function(pos)
			for step = 1, BEAM_HEIGHT do
				local above = {x = pos.x, y = pos.y + step, z = pos.z}
				local current = core.get_node(above).name
				if current ~= "air" and current ~= base and current ~= beam then
					return
				end
				local wanted = step == 1 and base or beam
				if current ~= wanted then
					core.set_node(above, {name = wanted})
				end
			end
		end,
	})

	core.register_abm({
		label = "Beacon sparks",
		nodenames = {base},
		interval = 1,
		chance = 2,
		action = function(pos)
			core.add_particlespawner({
				amount = 32,
				time = 4,
				minpos = vector.subtract(pos, 0.25),
				maxpos = vector.add(pos, 0.25),
				minvel = {x = -0.8, y = -0.8, z = -0.8},
				maxvel = {x = 0.8, y = 0.8, z = 0.8},
				minexptime = 0.5,
				maxexptime = 1,
				minsize = 1,
				maxsize = 2,
				texture = tint("particle.png", hex),
			})
		end,
	})
end
