-- The road kit of the phone, and the way vehicles obey it.
return function(city)
	local S, V = city.S, city.V
	local directions = {[0] = {x = 0, z = 1}, {x = 1, z = 0}, {x = 0, z = -1}, {x = -1, z = 0}}
	local names = {[0] = S("north"), S("east"), S("south"), S("west")}
	local surfaces = city.road_surfaces
	local kinds = city.road_kind

	-- The eight block colours, in the same shades as the paint brushes.
	local colors = {"white", "black", "red", "orange", "yellow", "pink", "green", "blue"}
	local tints = {
		white = "#F5F5F5", black = "#292421", red = "#FF0000", orange = "#FF6103",
		yellow = "#FFE000", pink = "#FF69B4", green = "#00C853", blue = "#0000FF",
	}
	local color_names = {
		white = S("white"), black = S("black"), red = S("red"), orange = S("orange"),
		yellow = S("yellow"), pink = S("pink"), green = S("green"), blue = S("blue"),
	}
	-- Textures whose white markings turn black on a white block.
	local marked = {bc_city_road_line = true, bc_city_crosswalk = true,
		bc_city_stop = true, bc_city_barrier = true, bc_city_start = true}

	-- "bc_city:road" in red is "bc_city:red_road"; no colour keeps the usual look.
	local function variant(name, color)
		return tints[color] and "bc_city:" .. color .. "_" .. name:sub(9) or name
	end

	local function painted(texture, color)
		local base = texture:match("^(.+)%.png$")
		if not color or not base or base == "blank" then return texture end
		local result = texture .. "^(" .. base .. "_paint.png^[multiply:" .. tints[color] .. ")"
		if color == "white" and marked[base] then
			result = result .. "^(" .. base .. "_marks.png^[multiply:" .. tints.black .. ")"
		end
		return result
	end

	local function extent(x, y, z, direction)
		local count = 0
		while count < 7 and surfaces[core.get_node(V(x + direction.x * (count + 1), y,
				z + direction.z * (count + 1))).name] do
			count = count + 1
		end
		return count
	end

	-- How many road blocks there are on the left and right of a vehicle.
	local function sides(x, y, z, heading)
		return extent(x, y, z, directions[(heading + 3) % 4]),
			extent(x, y, z, directions[(heading + 1) % 4])
	end

	local function can_pave(x, y, z, player_name)
		local pos = V(x, y, z)
		local node = core.get_node(pos)
		local def = core.registered_nodes[node.name]
		local above = core.registered_nodes[core.get_node(V(x, y + 1, z)).name]
		if node.name ~= "air" and not (def and def.walkable ~= false
				and (def.drawtype or "normal") == "normal") then
			return false
		end
		if not above or above.walkable ~= false then return false end
		if core.is_protected(pos, player_name) then
			core.record_protection_violation(pos, player_name)
			return false
		end
		return true
	end

	-- A stretch of road like those of the city: sidewalks, two blocks of road,
	-- the middle line and two blocks of road.
	local function lay_road(pos, heading, player_name, color)
		local asphalt = variant("bc_city:road", color)
		local line = variant("bc_city:road_line", color)
		local ahead, right = directions[heading], directions[(heading + 1) % 4]
		local shift = 0
		if surfaces[core.get_node(pos).name] then
			-- Extend the road in place, whichever of its blocks was clicked.
			local left_count, right_count = sides(pos.x, pos.y, pos.z, heading)
			if left_count + right_count == 6 then
				shift = math.floor((right_count - left_count) / 2)
			end
		end
		for step = 0, 3 do
			for offset = -3, 3 do
				local x = pos.x + ahead.x * step + right.x * (offset + shift)
				local z = pos.z + ahead.z * step + right.z * (offset + shift)
				if can_pave(x, pos.y, z, player_name) then
					core.set_node(V(x, pos.y, z), {
						name = math.abs(offset) == 3 and "bc_city:pavement"
							or offset == 0 and line or asphalt,
						param2 = heading % 2})
				end
			end
		end
	end

	-- Whether the road goes on for the length of a stretch from this block.
	local function continues(pos, heading)
		local ahead = directions[heading]
		for step = 1, 3 do
			if not surfaces[core.get_node(V(pos.x + ahead.x * step, pos.y,
					pos.z + ahead.z * step)).name] then
				return false
			end
		end
		return true
	end

	local function paint(itemstack, placer, pointed_thing)
		local pos = pointed_thing.type == "node" and pointed_thing.under
		local node = pos and core.get_node(pos)
		local name = itemstack:get_name()
		local kind = kinds[name]
		if not node or not placer or placer:get_player_control().sneak
				or (kind ~= "bc_city:road" and not surfaces[node.name]) then
			return core.item_place(itemstack, placer, pointed_thing)
		end
		local player_name = placer:get_player_name()
		local param2 = core.dir_to_facedir(placer:get_look_dir())
		local heading = param2 % 4
		-- Inside a road, only the clicked block is replaced; at its end or beside
		-- it, a whole stretch is laid.
		if kind == "bc_city:road" and not (surfaces[node.name] and continues(pos, heading)) then
			local def = core.registered_nodes[node.name]
			if def and def.buildable_to then pos = V(pos.x, pos.y - 1, pos.z) end
			lay_road(pos, heading, player_name, name:match("^bc_city:(%a+)_road$"))
			return itemstack
		end
		if core.is_protected(pos, player_name) then
			core.record_protection_violation(pos, player_name)
			return itemstack
		end
		-- Markings are painted into the road instead of being laid over it.
		-- A pedestrian crossing spans the whole road.
		local left_count, right_count = 0, 0
		if kind == "bc_city:road_crosswalk" then
			left_count, right_count = sides(pos.x, pos.y, pos.z, heading)
			if left_count + right_count > 6 then left_count, right_count = 0, 0 end
		end
		local right = directions[(heading + 1) % 4]
		for offset = -left_count, right_count do
			local p = V(pos.x + right.x * offset, pos.y, pos.z + right.z * offset)
			if not core.is_protected(p, player_name)
					and (offset == 0 or core.get_node(p).name ~= "bc_city:pavement") then
				core.set_node(p, {name = name, param2 = param2})
			end
		end
		return itemstack
	end

	local function face(pos, text)
		local direction = core.get_node(pos).param2 % 4
		core.get_meta(pos):set_string("infotext", S(text, names[direction]))
	end

	-- Registers a block and its eight coloured versions. The definition of a
	-- colour may be adapted by the customize function.
	local function register(name, description, definition, customize, name_of)
		definition.groups = definition.groups or {oddly_breakable_by_hand = 3, snappy = 2}
		definition.paramtype2 = definition.paramtype2 or "facedir"
		definition.stack_max = 99
		for index = 0, #colors do
			local color = colors[index]
			local def, groups, tiles = {}, {}, {}
			for key, value in pairs(definition) do def[key] = value end
			for key, value in pairs(definition.groups) do groups[key] = value end
			for i, texture in ipairs(definition.tiles) do tiles[i] = painted(texture, color) end
			def.groups, def.tiles, def.description = groups, tiles, description
			if color then
				def.description = S("@1 (@2)", description, color_names[color])
				def.groups.not_in_creative_inventory = 1
				if def.inventory_image then
					def.inventory_image = painted(def.inventory_image, color)
					def.wield_image = def.inventory_image
				end
			end
			if customize then customize(def, color) end
			local node_name = name_of and name_of(color) or variant(name, color)
			kinds[node_name] = name
			core.register_node(node_name, def)
		end
	end

	local function surface(name, description, texture)
		register(name, description, {tiles = {texture, "bc_city_road.png"}, on_place = paint},
			function(_, color) surfaces[variant(name, color)] = true end)
	end
	surface("bc_city:road", S("Road"), "bc_city_road.png")
	surface("bc_city:road_line", S("Road with center line"), "bc_city_road_line.png")
	surface("bc_city:road_crosswalk", S("Pedestrian crossing"), "bc_city_crosswalk.png")

	-- Painted by the city where vehicles wait before a crossroads.
	core.register_node("bc_city:road_stopline", {
		description = S("Road"), tiles = {"bc_city_stopline.png", "bc_city_road.png"},
		paramtype2 = "facedir", drop = "bc_city:road",
		groups = {oddly_breakable_by_hand = 3, snappy = 2, not_in_creative_inventory = 1},
	})
	-- The word painted before it, read by the driver: "ST" then "OP".
	for _, word in ipairs({"st", "op"}) do
		core.register_node("bc_city:road_paint_" .. word, {
			description = S("Road"),
			tiles = {"bc_city_paint_" .. word .. ".png", "bc_city_road.png"},
			paramtype2 = "facedir", drop = "bc_city:road",
			groups = {oddly_breakable_by_hand = 3, snappy = 2, not_in_creative_inventory = 1},
		})
	end

	-- The sidewalk of the city streets, level with the road.
	core.register_node("bc_city:pavement", {
		description = S("Sidewalk"), tiles = {"bc_city_sidewalk.png"},
		groups = {oddly_breakable_by_hand = 3, snappy = 2, not_in_creative_inventory = 1},
	})
	surfaces["bc_city:pavement"] = true

	local slab = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}}
	register("bc_city:sidewalk", S("Sidewalk"), {
		tiles = {"bc_city_sidewalk.png"}, drawtype = "nodebox", paramtype = "light",
		node_box = slab,
	})

	local function sign(name, description, texture, definition, customize, name_of)
		definition.drawtype = "mesh"
		definition.mesh = "bc_road_sign.obj"
		definition.tiles = {texture}
		definition.use_texture_alpha = "clip"
		definition.inventory_image = texture
		definition.wield_image = texture
		definition.paramtype = "light"
		definition.sunlight_propagates = true
		definition.walkable = false
		definition.selection_box = {type = "fixed",
			fixed = {-0.25, -0.5, -0.25, 0.25, 2.06, 0.25}}
		register(name, description, definition, customize, name_of)
	end
	sign("bc_city:road_stop", S("Stop sign"), "bc_city_stop.png", {
		after_place_node = function(pos) face(pos, "Stop for traffic going @1") end,
	})
	sign("bc_city:road_slow", S("Speed limit 30"), "bc_city_slow.png", {
		after_place_node = function(pos) face(pos, "Slow down for traffic going @1") end,
	})

	-- Crossing directions get opposite colours, so that junctions work alone.
	function city.light_is_red(param2)
		return (math.floor(core.get_gametime() / 8) + param2) % 2 == 0
	end
	-- The green state of a light is a separate node, also in each colour.
	local red_lights, green_lights = {}, {}
	local function switch_light(pos)
		local node = core.get_node(pos)
		local name = (city.light_is_red(node.param2) and red_lights or green_lights)[node.name]
		if name and node.name ~= name then
			core.swap_node(pos, {name = name, param2 = node.param2})
		end
	end
	local function light_names(color)
		local red = variant("bc_city:traffic_light", color)
		return red, color and red .. "_go" or "bc_city:traffic_light_green"
	end
	for index = 0, #colors do
		local red, green = light_names(colors[index])
		for _, name in ipairs({red, green}) do
			red_lights[name], green_lights[name] = red, green
		end
	end
	local function light(state, definition)
		definition.on_construct = function(pos) core.get_node_timer(pos):start(1) end
		definition.on_timer = function(pos)
			switch_light(pos)
			-- Swapping keeps the timer, which only needs restarting.
			return true
		end
		definition.after_place_node = function(pos)
			face(pos, "Traffic light for traffic going @1")
		end
		sign("bc_city:traffic_light", S("Traffic light"),
			"bc_city_light_" .. state .. ".png", definition, function(def, color)
				def.drop = light_names(color)
				if state == "green" then
					def.groups.not_in_creative_inventory = 1
				end
			end, state == "green" and function(color)
				return select(2, light_names(color))
			end or nil)
	end
	-- The lamps are seen from afar at night.
	light("red", {light_source = 7})
	light("green", {light_source = 7})

	local function marker(name, description, texture, definition)
		definition.drawtype = "nodebox"
		definition.tiles = {texture, texture, "blank.png", "blank.png", "blank.png", "blank.png"}
		definition.use_texture_alpha = "clip"
		definition.inventory_image = texture
		definition.wield_image = texture
		definition.paramtype = "light"
		definition.sunlight_propagates = true
		definition.walkable = false
		definition.node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.47, 0.5}}
		register(name, description, definition)
	end
	marker("bc_city:road_arrow", S("Direction arrow"), "bc_city_arrow.png", {
		after_place_node = function(pos) face(pos, "Vehicles turn @1") end,
	})
	marker("bc_city:road_start", S("Vehicle starting point"), "bc_city_start.png", {
		on_construct = function(pos) core.get_node_timer(pos):start(3) end,
		on_timer = function(pos)
			if city.spawn_from_start then city.spawn_from_start(pos) end
			return true
		end,
	})

	register("bc_city:road_barrier", S("Road barrier"), {
		tiles = {"bc_city_barrier.png"}, drawtype = "nodebox", paramtype = "light",
		node_box = {type = "fixed", fixed = {
			{-0.5, -0.1, -0.08, 0.5, 0.3, 0.08},
			{-0.38, -0.5, -0.1, -0.28, -0.1, 0.1},
			{0.28, -0.5, -0.1, 0.38, -0.1, 0.1},
		}},
	})

	local kit = {"bc_city:road", "bc_city:road_line", "bc_city:road_crosswalk",
		"bc_city:sidewalk", "bc_city:traffic_light", "bc_city:road_stop",
		"bc_city:road_slow", "bc_city:road_arrow", "bc_city:road_barrier",
		"bc_city:road_start"}
	core.register_on_player_receive_fields(function(player, _, fields)
		for _, name in ipairs(kit) do
			if fields[name:gsub(":", "_")] then
				-- The whole kit comes in the colour chosen on the phone.
				local color = player:get_attribute("blockcolor:road_color")
				local inventory = player:get_inventory()
				inventory:set_list("main", {})
				-- The chosen item comes first, ready in the hand.
				inventory:add_item("main", variant(name, color) .. " 99")
				for _, other in ipairs(kit) do
					if other ~= name then
						inventory:add_item("main", variant(other, color) .. " 99")
					end
				end
				return
			end
		end
	end)

	local function name_at(x, y, z)
		return core.get_node(V(x, y, z))
	end

	local function kind_at(x, y, z)
		return kinds[name_at(x, y, z).name]
	end

	-- The road under a vehicle going to this column, one step up or down at most.
	local function road_level(x, z, level)
		for _, y in ipairs({level + 1, level, level - 1}) do
			if surfaces[name_at(x, y, z).name] then
				local above = name_at(x, y + 1, z).name
				if kinds[above] ~= "bc_city:road_barrier" and not surfaces[above] then
					return y
				end
			end
		end
	end

	-- An arrow pointing back where a vehicle comes from is ignored, so that it
	-- cannot trap it on one side. Barriers are there to turn vehicles around.
	local function follows_arrow(node, heading)
		return kinds[node.name] == "bc_city:road_arrow"
			and node.param2 % 4 ~= (heading + 2) % 4
	end

	-- Where a free vehicle drives next from the middle of a road block:
	-- the arrow, else straight on, right, left and back.
	function city.next_road(x, level, z, heading)
		local marker_node = name_at(x, level + 1, z)
		if follows_arrow(marker_node, heading) then
			heading = marker_node.param2 % 4
		end
		local ahead = directions[heading]
		if not road_level(x + ahead.x, z + ahead.z, level) then
			-- At the end of a wide road, turn back into the other lane.
			local left_count, right_count = sides(x, level, z, heading)
			local width = left_count + right_count + 1
			if width >= 5 and width <= 7 and left_count ~= right_count then
				local left = directions[(heading + 3) % 4]
				local shift = left_count - right_count
				return V(x + left.x * shift, level + 1.25, z + left.z * shift), (heading + 2) % 4
			end
		end
		for _, turn in ipairs({0, 1, 3, 2}) do
			local direction = (heading + turn) % 4
			local nx, nz = x + directions[direction].x, z + directions[direction].z
			local y = road_level(nx, nz, level)
			if y then return V(nx, y + 1.25, nz), direction end
		end
	end

	local function heading_of(v)
		if math.abs(v.x) > math.abs(v.z) then return v.x > 0 and 1 or 3 end
		return v.z > 0 and 0 or 2
	end

	-- Reads the arrows, barriers, signs and crossings around a vehicle when it
	-- reaches a new block. Returns true while the vehicle has to wait.
	function city.obey_road(self, p, toward, dtime)
		local heading = heading_of(toward)
		local x, y, z = math.floor(p.x + 0.5), math.floor(p.y), math.floor(p.z + 0.5)
		local cell = x .. "," .. z .. "," .. heading
		if cell ~= self.cell then
			self.cell, self.light, self.crossing = cell, nil, nil
			self.slow = math.max(0, (self.slow or 0) - 1)
			local ahead, side = directions[heading], directions[(heading + 1) % 4]

			-- A vehicle leaves its loop at an arrow or a barrier, and then drives
			-- freely. Loops run between two blocks, so look at both of them.
			if not self.free and not self.fixed then
				for _, ax in ipairs({math.floor(p.x), math.ceil(p.x)}) do
					for _, az in ipairs({math.floor(p.z), math.ceil(p.z)}) do
						local node = name_at(ax, y, az)
						if follows_arrow(node, heading) then
							self.free, self.target = node.param2 % 4, nil
							self.object:set_pos(V(ax, p.y, az))
						end
						for distance = 1, 2 do
							if kind_at(ax + ahead.x * distance, y, az + ahead.z * distance)
									== "bc_city:road_barrier" then
								self.free, self.target = (heading + 2) % 4, nil
							end
						end
					end
				end
			end

			for offset = -3, 3 do
				for dy = -1, 1 do
					local sx, sy, sz = x + side.x * offset, y + dy, z + side.z * offset
					local node = name_at(sx, sy, sz)
					if node.param2 % 4 == heading then
						local kind = kinds[node.name]
						if kind == "bc_city:road_stop" then
							local key = sx .. "," .. sz
							if self.stopped_at ~= key then
								self.stopped_at, self.hold = key, 2
							end
						elseif kind == "bc_city:road_slow" then
							self.slow = 16
						elseif kind == "bc_city:traffic_light" then
							self.light = node.param2
						end
					end
				end
			end
			local cx, cz = x + ahead.x * 2, z + ahead.z * 2
			if kind_at(cx, y - 1, cz) == "bc_city:road_crosswalk" then
				self.crossing = V(cx, y, cz)
			end
		end

		if self.hold then
			self.hold = self.hold - dtime
			if self.hold > 0 then return true end
			self.hold = nil
		end
		if self.light and city.light_is_red(self.light) then return true end
		if self.crossing then
			-- Vehicles let people on the crossing pass.
			for _, obj in ipairs(core.get_objects_inside_radius(self.crossing, 4.5)) do
				local entity = obj:get_luaentity()
				if not (obj.get_attach and obj:get_attach())
						and (obj:is_player() or (entity and entity.name ~= "bc_city:car"
							and entity.name ~= "bc_city:village_car"
							and entity.name ~= "__builtin:item")) then
					local at = obj:get_pos()
					if kind_at(math.floor(at.x + 0.5), self.crossing.y - 1,
							math.floor(at.z + 0.5)) == "bc_city:road_crosswalk" then
						return true
					end
				end
			end
		end
		return false
	end
end
