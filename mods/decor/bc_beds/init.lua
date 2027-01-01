-- Blockcolor beds: a two-node bed per palette color.
-- bc_beds:bed_bottom_<color> is the foot (the item), bc_beds:bed_top_<color> is the
-- head, placed one node ahead of the foot in its facing direction.

local FOOT_COLLISION = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}}
-- The foot is the only pointable part and covers both nodes.
local FOOT_SELECTION = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0.3125, 1.5}}

local function head_pos(pos, param2)
	return vector.add(pos, core.facedir_to_dir(param2))
end

local function is_buildable_to(pos)
	local def = core.registered_nodes[core.get_node(pos).name]
	return def ~= nil and def.buildable_to == true
end

local function is_protected(pos, player)
	local name = player and player:get_player_name() or ""
	if core.is_protected(pos, name) then
		core.record_protection_violation(pos, name)
		return true
	end
	return false
end

for _, entry in ipairs(source_list) do
	local color, desc, html = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. html .. ":70"
	local bottom_name = "bc_beds:bed_bottom_" .. color
	local top_name = "bc_beds:bed_top_" .. color
	local wield = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"

	core.register_node(bottom_name, {
		description = desc .. " bed",
		drawtype = "mesh",
		mesh = "bc_bed_foot.obj",
		tiles = bc_core.furniture_tiles(color),
		inventory_image = "beds.png" .. tint,
		wield_image = wield,
		wield_scale = {x = 1, y = 1, z = 0.5},
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		stack_max = 1,
		groups = {snappy = 1, choppy = 2, oddly_breakable_by_hand = 2, flammable = 3,
			bed = 1},
		sounds = bc_core.sound_wood(),
		collision_box = FOOT_COLLISION,
		selection_box = FOOT_SELECTION,

		on_rightclick = function(pos, node, clicker, itemstack)
			if clicker and clicker:is_player() then
				bc_core.player_sleep(clicker, pos, node.param2)
			end
			return itemstack
		end,

		on_place = function(itemstack, placer, pointed_thing)
			if not placer or pointed_thing.type ~= "node" then
				return itemstack
			end
			local pos = pointed_thing.under
			if not is_buildable_to(pos) then
				pos = pointed_thing.above
			end
			local param2 = core.dir_to_facedir(placer:get_look_dir())
			local head = head_pos(pos, param2)
			-- Check the head first so a bed is never placed half-way.
			if not is_buildable_to(head) or is_protected(head, placer) then
				return itemstack
			end
			return core.item_place(itemstack, placer, pointed_thing)
		end,

		after_place_node = function(pos)
			local node = core.get_node(pos)
			local head = head_pos(pos, node.param2)
			if is_buildable_to(head) then
				core.set_node(head, {name = top_name, param2 = node.param2})
			else
				core.remove_node(pos)
				return true
			end
		end,

		on_destruct = function(pos)
			local param2 = core.get_node(pos).param2
			local head = head_pos(pos, param2)
			local other = core.get_node(head)
			if other.name == top_name and other.param2 == param2 then
				core.remove_node(head)
			end
		end,
	})

	core.register_node(top_name, {
		drawtype = "mesh",
		mesh = "bc_bed_head.obj",
		tiles = bc_core.furniture_tiles(color),
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		pointable = false,
		drop = "",
		groups = {snappy = 1, choppy = 2, oddly_breakable_by_hand = 2, flammable = 3,
			not_in_creative_inventory = 1},
		sounds = bc_core.sound_wood(),
		collision_box = FOOT_COLLISION,
	})

	core.register_alias("bc_beds:bed_" .. color, bottom_name)
end

-- Double beds are four nodes: a foot and a head for each side, the right side
-- being on the right of someone standing at the foot. The left foot is the item.
local function double_parts(pos, param2, color)
	local ahead = core.facedir_to_dir(param2)
	local right = core.facedir_to_dir((param2 + 1) % 4)
	local function part(name, offset)
		return {pos = vector.add(pos, offset),
			name = "bc_beds:double_" .. name .. "_" .. color}
	end
	return {
		part("foot", vector.new(0, 0, 0)), part("footr", right),
		part("head", ahead), part("headr", vector.add(ahead, right)),
	}
end

bc_beds = {double_parts = double_parts}

for _, entry in ipairs(source_list) do
	local color, desc, html = entry[1], entry[2], entry[3]
	local tint = "^[colorize:#" .. html .. ":70"
	local item = "bc_beds:double_foot_" .. color

	-- The node position of the left foot, whichever part was dug.
	local function origin(pos, name, param2)
		for _, part in ipairs(double_parts(pos, param2, color)) do
			if part.name == name then
				return vector.subtract(pos, vector.subtract(part.pos, pos))
			end
		end
	end

	local function remove_others(pos)
		local node = core.get_node(pos)
		for _, part in ipairs(double_parts(origin(pos, node.name, node.param2),
				node.param2, color)) do
			local other = core.get_node(part.pos)
			if not vector.equals(part.pos, pos) and other.name == part.name
					and other.param2 == node.param2 then
				-- No callbacks: they would come back here.
				core.swap_node(part.pos, {name = "air"})
			end
		end
	end

	local function register(part, mesh, foot)
		local name = "bc_beds:double_" .. part .. "_" .. color
		local def = {
			drawtype = "mesh",
			mesh = mesh,
			tiles = bc_core.furniture_tiles(color),
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			pointable = foot,
			drop = foot and item or "",
			groups = {snappy = 1, choppy = 2, oddly_breakable_by_hand = 2, flammable = 3,
				bed = 1, not_in_creative_inventory = name ~= item and 1 or nil},
			sounds = bc_core.sound_wood(),
			collision_box = FOOT_COLLISION,
		}
		if foot then
			def.selection_box = FOOT_SELECTION
			def.on_destruct = remove_others
			def.on_rightclick = function(pos, node, clicker, itemstack)
				if clicker and clicker:is_player() then
					bc_core.player_sleep(clicker, pos, node.param2)
				end
				return itemstack
			end
		end
		if name == item then
			def.description = desc .. " double bed"
			def.inventory_image = "beds.png" .. tint
			def.wield_image = "color_handwhite.png^(color_handwhite2.png" .. tint .. ")"
			def.wield_scale = {x = 1.5, y = 1, z = 0.5}
			def.stack_max = 1
			def.on_place = function(itemstack, placer, pointed_thing)
				if not placer or pointed_thing.type ~= "node" then return itemstack end
				local pos = pointed_thing.under
				if not is_buildable_to(pos) then pos = pointed_thing.above end
				local param2 = core.dir_to_facedir(placer:get_look_dir())
				for _, other in ipairs(double_parts(pos, param2, color)) do
					if not is_buildable_to(other.pos) or is_protected(other.pos, placer) then
						return itemstack
					end
				end
				return core.item_place(itemstack, placer, pointed_thing)
			end
			def.after_place_node = function(pos)
				local param2 = core.get_node(pos).param2
				for _, other in ipairs(double_parts(pos, param2, color)) do
					core.set_node(other.pos, {name = other.name, param2 = param2})
				end
			end
		end
		core.register_node(name, def)
	end

	register("foot", "bc_bed_foot_left.obj", true)
	register("footr", "bc_bed_foot_right.obj", true)
	register("head", "bc_bed_head_left.obj", false)
	register("headr", "bc_bed_head_right.obj", false)
	core.register_alias("bc_beds:double_bed_" .. color, item)
end
