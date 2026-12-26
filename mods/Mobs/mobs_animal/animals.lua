local core = core
local S = core.get_translator("mobs_animal")

local WALK_SPEED = 0.8
local HOME_RADIUS = 10
local THINK_INTERVAL = 0.5
local ROAD = "color:black"
local GRASS = "color:green"

local function definition(pos)
	local name = core.get_node(pos).name
	return core.registered_nodes[name], name
end

local function is_free(pos)
	local def = definition(pos)
	return def ~= nil and def.walkable == false
		and (def.liquidtype or "none") == "none"
end

-- Returns the name of the node an animal would stand on in this cell.
local function floor_of(cell)
	if not is_free(cell) or not is_free({x = cell.x, y = cell.y + 1, z = cell.z}) then
		return
	end
	local def, name = definition({x = cell.x, y = cell.y - 1, z = cell.z})
	if def and def.walkable ~= false then return name end
end

local function find_spot(pos, radius, wanted_floor)
	local origin = vector.round(pos)
	for r = 0, radius do
		for dx = -r, r do
			for dz = -r, r do
				if math.max(math.abs(dx), math.abs(dz)) == r then
					for _, dy in ipairs({0, 1, -1, 2, -2, 3, -3}) do
						local cell = {x = origin.x + dx, y = origin.y + dy, z = origin.z + dz}
						local floor = floor_of(cell)
						if floor and (not wanted_floor or floor == wanted_floor) then
							return cell
						end
					end
				end
			end
		end
	end
end

local Animal = {}

function Animal:feet_cell(pos)
	local box = self.initial_properties.collisionbox
	return {
		x = math.floor(pos.x + 0.5),
		y = math.floor(pos.y + box[2] + 0.51),
		z = math.floor(pos.z + 0.5),
	}
end

-- Moves an animal that is buried, floating or standing on a road to a safe spot.
-- Returns false while the surrounding map is not loaded yet.
function Animal:settle()
	local pos = self.object:get_pos()
	if core.get_node(vector.round(pos)).name == "ignore" then return false end
	local cell = self:feet_cell(pos)
	local floor = floor_of(cell)
	local on_road = floor == ROAD and not self.placed
	if not floor or on_road then
		cell = find_spot(pos, 12, GRASS) or find_spot(pos, 8)
		if not cell then return true end
		local box = self.initial_properties.collisionbox
		self.object:set_pos({x = cell.x, y = cell.y - 0.49 - box[2], z = cell.z})
		self.home = nil
	end
	self.home = self.home or cell
	return true
end

-- Animals stay on lawns once they are on one, and never wander onto roads.
function Animal:can_walk(pos, yaw)
	local direction = core.yaw_to_dir(yaw)
	local reach = self.initial_properties.collisionbox[4] + 0.4
	local cell = self:feet_cell(pos)
	local current = floor_of(cell)
	local ahead = {
		x = math.floor(pos.x + direction.x * reach + 0.5),
		y = cell.y,
		z = math.floor(pos.z + direction.z * reach + 0.5),
	}
	local floor = floor_of(ahead)
		or floor_of({x = ahead.x, y = ahead.y - 1, z = ahead.z})
	if not floor then return false end
	if current == GRASS then return floor == GRASS end
	return floor ~= ROAD or current == ROAD
end

local function pet_mesh(model, frame)
	return "mobs_animal_" .. model .. "_" .. frame .. ".obj"
end

local function coat_textures(model, coat)
	local textures = {}
	for index, color in ipairs({coat[1], coat[2], coat[3], model.eyes, model.accent}) do
		textures[index] = "blank.png^[noalpha^[colorize:" .. color .. ":255"
	end
	return textures
end

-- Dogs and cats have one mesh per pose instead of a skeleton.
function Animal:animate(name)
	if self.animation_name == name then return end
	self.animation_name = name
	self.object:set_properties({mesh = pet_mesh(self.model.name,
		name == "walk" and "walk1" or "stand")})
end

function Animal:move(speed, yaw)
	local velocity = self.object:get_velocity()
	local direction = yaw and core.yaw_to_dir(yaw) or {x = 0, z = 0}
	if yaw then self.object:set_yaw(yaw) end
	self.object:set_velocity({
		x = direction.x * speed, y = velocity.y, z = direction.z * speed,
	})
	self.walking = speed > 0
	self:animate(self.walking and "walk" or "stand")
end

function Animal:food_holder(pos)
	for _, player in ipairs(core.get_connected_players()) do
		if player:get_wielded_item():get_name() == self.food
				and vector.distance(pos, player:get_pos()) < 8 then
			return player
		end
	end
end

function Animal:think()
	local pos = self.object:get_pos()
	local player = self:food_holder(pos)
	if player then
		local target = player:get_pos()
		local yaw = core.dir_to_yaw(vector.direction(pos, target))
		self.following = true
		if vector.distance(pos, target) > 2.5 and self:can_walk(pos, yaw) then
			self:move(WALK_SPEED, yaw)
		else
			self.object:set_yaw(yaw)
			self:move(0)
		end
		return
	end
	if self.following then
		-- wherever the player led it becomes its new home
		self.following = false
		self.home = self:feet_cell(pos)
		self:move(0)
	end

	self.patience = (self.patience or 0) - THINK_INTERVAL
	if self.walking then
		local velocity = self.object:get_velocity()
		local blocked = math.abs(velocity.x) + math.abs(velocity.z) < 0.1
		if self.patience <= 0 or blocked
				or not self:can_walk(pos, self.object:get_yaw()) then
			self:move(0)
			self.patience = math.random(2, 7)
		end
	elseif self.patience <= 0 then
		local homeward = self.home
			and vector.distance(pos, self.home) > HOME_RADIUS
		for attempt = 1, 8 do
			local yaw = homeward and attempt == 1
				and core.dir_to_yaw(vector.direction(pos, self.home))
				or math.random() * math.pi * 2
			if self:can_walk(pos, yaw) then
				self:move(WALK_SPEED, yaw)
				self.patience = math.random(2, 6)
				break
			end
		end
	end

	if math.random(40) == 1 then self:speak() end
end

function Animal:speak()
	core.sound_play(self.sound, {object = self.object, gain = 0.4,
		max_hear_distance = 12, pitch = self.pitch}, true)
end

function Animal:show_name(name)
	self.pet_name = name ~= "" and name or nil
	self.object:set_properties({nametag = self.pet_name or ""})
end

function Animal:on_activate(staticdata)
	local data = core.deserialize(staticdata or "") or {}
	self.object:set_armor_groups({immortal = 1})
	self.object:set_acceleration({x = 0, y = -9.81, z = 0})
	self.object:set_yaw(math.random() * math.pi * 2)
	self.home = data.home
	self.placed = data.placed
	self.coat = self.model.coats[data.coat] and data.coat
		or math.random(#self.model.coats)
	self.object:set_properties({textures =
		coat_textures(self.model, self.model.coats[self.coat])})
	-- "nametag" is what animals saved by the previous system used
	self:show_name(data.pet_name or data.nametag or "")
	self:animate("stand")
	self.timer = math.random() * THINK_INTERVAL
	self.settled = false
end

function Animal:get_staticdata()
	return core.serialize({home = self.home, placed = self.placed,
		coat = self.coat, pet_name = self.pet_name})
end

function Animal:on_step(dtime)
	if self.walking then
		self.stride = (self.stride or 0) + dtime
		if self.stride > 0.2 then
			self.stride = 0
			self.second_step = not self.second_step
			self.object:set_properties({mesh = pet_mesh(self.model.name,
				self.second_step and "walk2" or "walk1")})
		end
	end
	self.timer = self.timer + dtime
	if self.timer < THINK_INTERVAL then return end
	self.timer = 0
	if not self.settled then
		self.settled = self:settle()
		return
	end
	self:think()
end

function Animal:on_punch()
	self:speak()
	return true
end

local naming = {}

function Animal:on_rightclick(player)
	local item = player:get_wielded_item():get_name()
	local name = player:get_player_name()
	if item == "mobs_animal:lasso" then
		local leftover = player:get_inventory():add_item("main", self.name)
		if leftover:is_empty() then self.object:remove() end
		return
	end
	if item == "mobs_animal:nametag" then
		naming[name] = self.object
		core.show_formspec(name, "mobs_animal:name", "formspec_version[4]size[6,3]"
			.. "field[0.5,0.8;5,0.8;pet_name;" .. core.formspec_escape(S("Name")) .. ";"
			.. core.formspec_escape(self.pet_name or "") .. "]"
			.. "button_exit[1.5,1.9;3,0.8;save;" .. core.formspec_escape(S("Save")) .. "]")
		return
	end
	local pos = self.object:get_pos()
	core.add_particlespawner({
		amount = 6, time = 0.2,
		minpos = {x = pos.x - 0.4, y = pos.y + 0.4, z = pos.z - 0.4},
		maxpos = {x = pos.x + 0.4, y = pos.y + 0.8, z = pos.z + 0.4},
		minvel = {x = 0, y = 0.5, z = 0}, maxvel = {x = 0, y = 1, z = 0},
		minexptime = 0.8, maxexptime = 1.2, minsize = 2, maxsize = 3,
		texture = "heart.png",
	})
	self:speak()
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "mobs_animal:name" then return end
	local name = player:get_player_name()
	local object = naming[name]
	local animal = object and object:get_luaentity()
	if fields.pet_name and (fields.save or fields.key_enter_field) and animal then
		animal:show_name(fields.pet_name:sub(1, 40))
	end
	if fields.quit then naming[name] = nil end
	return true
end)

core.register_on_leaveplayer(function(player)
	naming[player:get_player_name()] = nil
end)

local function spawn_item(name, description, texture)
	core.register_craftitem(name, {
		description = description,
		inventory_image = "mobs_chicken_egg.png^((" .. texture
			.. ")^[resize:16x16^[mask:mobs_chicken_egg_overlay.png)",
		on_place = function(itemstack, placer, pointed_thing)
			if pointed_thing.type ~= "node" then return end
			local cell = pointed_thing.above
			local box = core.registered_entities[name].initial_properties.collisionbox
			local object = core.add_entity(
				{x = cell.x, y = cell.y - 0.49 - box[2], z = cell.z}, name,
				core.serialize({placed = true}))
			local player_name = placer and placer:get_player_name() or ""
			if object and not core.is_creative_enabled(player_name) then
				itemstack:take_item()
			end
			return itemstack
		end,
	})
end

local PETS = {
	dog = {name = "dog", eyes = "#1d1d1d", accent = "#d93a3a", scale = 1.2,
		box = {-0.4, -0.5, -0.4, 0.4, 0.45, 0.4}, food = "color:red",
		coats = {{"#b9804a", "#6b4426", "#f1dfc2"}, {"#f4efe6", "#2b2b2b", "#ffffff"},
			{"#3b332f", "#1f1a17", "#c99a63"}}},
	cat = {name = "cat", eyes = "#2f7d32", accent = "#f08aa0", scale = 1.1,
		box = {-0.3, -0.4, -0.3, 0.3, 0.35, 0.3}, food = "color:white",
		coats = {{"#e8953f", "#b5651d", "#fbeedb"}, {"#8d9096", "#55585e", "#e8e8ea"},
			{"#2e2b30", "#17151a", "#f2f2f2"}}},
}

local function register_pet(kind, description, model, baby)
	local name = "mobs_animal:" .. kind
	local scale = model.scale * (baby and 0.65 or 1)
	local box = {}
	for index, value in ipairs(model.box) do
		box[index] = value * (baby and 0.65 or 1)
	end
	-- the paws of the meshes touch the bottom of the collision box
	local coat = model.coats[1]
	local definition_table = {
		initial_properties = {
			physical = true,
			collide_with_objects = false,
			stepheight = 0.6,
			collisionbox = box,
			visual = "mesh",
			mesh = pet_mesh(model.name, "stand"),
			textures = coat_textures(model, coat),
			visual_size = {x = scale, y = scale},
			backface_culling = false,
			makes_footstep_sound = true,
		},
		model = model,
		food = model.food,
		sound = "mobs_animal_" .. model.name,
		pitch = baby and 1.5 or 1,
	}
	for key, value in pairs(Animal) do definition_table[key] = value end
	core.register_entity(name, definition_table)
	spawn_item(name, description, "[fill:16x16:" .. coat[1])
end

register_pet("adultdog", S("Dog"), PETS.dog)
register_pet("babydog", S("Puppy"), PETS.dog, true)
register_pet("adultcat", S("Cat"), PETS.cat)
register_pet("babycat", S("Kitten"), PETS.cat, true)

-- The pigs, pandas and aliens of older worlds are gone: their entities remove
-- themselves and their spawn items become dogs and cats.
for old, new in pairs({adultpig = "adultdog", babypig = "babydog",
		adultpanda = "adultcat", babypanda = "babycat",
		adultalien = "adultcat", babyalien = "babycat"}) do
	core.register_entity("mobs_animal:" .. old, {
		on_activate = function(self) self.object:remove() end,
	})
	core.register_alias("mobs_animal:" .. old, "mobs_animal:" .. new)
end

core.register_craftitem("mobs_animal:lasso", {
	description = S("Lasso (right-click an animal to pick it up)"),
	inventory_image = "mobs_magic_lasso.png",
	stack_max = 1,
})
core.register_craftitem("mobs_animal:nametag", {
	description = S("Name tag (right-click an animal to name it)"),
	inventory_image = "mobs_nametag.png",
})
core.register_alias("mobs:lasso", "mobs_animal:lasso")
core.register_alias("mobs:magic_lasso", "mobs_animal:lasso")
core.register_alias("mobs:nametag", "mobs_animal:nametag")

return {find_spot = find_spot}
