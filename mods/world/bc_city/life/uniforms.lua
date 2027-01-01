-- Work clothes are only worn at work: every public service has a locker where
-- villagers, and players who wish to join, change.
return function(city)
	local core, S = core, city.S

	-- The building, the uniform kept in its locker and the cell of the locker.
	local lockers = {
		police = {"police", 14, 13, S("Police locker")},
		hospital = {"hospital", 17, 13, S("Hospital locker")},
		fire = {"firetruck", 1, 13, S("Firefighter locker")},
		taxi = {"taxi", 16, 13, S("Taxi locker")},
		market = {"market", 1, 9, S("Market locker")},
		cafe = {"cafe", 1, 9, S("Cafe locker")},
		post = {"post", 1, 9, S("Post office locker")},
		school = {"school", 1, 9, S("School locker")},
		library = {"library", 1, 9, S("Library locker")},
		cityhall = {"cityhall", 9, 6, S("City hall locker")},
	}
	city.lockers = lockers

	local function node_name(key)
		return "bc_city:locker_" .. key
	end

	-- The uniform of a working adult; none for children and the mayor.
	function city.uniform_key(villager)
		if villager.role ~= 1 and villager.role ~= 2 then return end
		local site = city.get_site(villager.city_id)
		if not site then return end
		local job = city.job_of and city.job_of(site, villager.house, villager.role)
		if job then return city.service_liveries[job] end
		local h = city.workplace and city.workplace(site, villager)
		return h and lockers[h.key] and lockers[h.key][1]
	end

	-- The locker of a building, if it is still there.
	function city.locker_pos(h)
		local locker = lockers[h.key]
		if not locker then return end
		local pos = city.at(h, locker[2], locker[3], 0)
		if core.get_node(pos).name == node_name(h.key) then return pos end
	end

	-- Older buildings had an ordinary wardrobe, or nothing, at that place.
	function city.place_locker(h)
		local locker = lockers[h.key]
		if not locker then return end
		local pos = city.at(h, locker[2], locker[3], 0)
		local name = core.get_node(pos).name
		if name == "air" or name:find("^bc_home_furniture:armoire") then
			core.set_node(pos, {name = node_name(h.key), param2 = city.face(h, "back")})
		end
	end

	local box = {type = "fixed", fixed = {-0.5, -0.5, -0.3, 0.5, 1.5, 0.5}}

	for key, locker in pairs(lockers) do
		local uniform = bc_core.looks.uniforms[locker[1]]
		local door = "[fill:16x32:0,0:" .. uniform.outfit
			.. "^[fill:1x30:7,1:#000000^[fill:1x30:8,1:#ffffff"
			.. "^[fill:1x5:5,17:#dddddd^[fill:1x5:10,17:#dddddd"
			.. "^[fill:5x1:1,3:" .. uniform.pants .. "^[fill:5x1:10,3:" .. uniform.pants
			.. "^[fill:16x2:0,30:" .. uniform.pants
		core.register_node(node_name(key), {
			description = locker[4],
			drawtype = "mesh",
			mesh = "bc_locker.obj",
			tiles = {
				"[fill:16x16:0,0:" .. uniform.outfit .. "^[colorize:#000000:50",
				door,
				"bc_flags_frame_" .. key .. ".png",
			},
			use_texture_alpha = "clip",
			paramtype = "light",
			paramtype2 = "facedir",
			sunlight_propagates = true,
			groups = {cracky = 2, oddly_breakable_by_hand = 2},
			collision_box = box,
			selection_box = box,
			on_rightclick = function(_, _, clicker)
				if clicker and clicker:is_player() and character_creator
						and character_creator.toggle_uniform then
					character_creator.toggle_uniform(clicker, locker[1])
				end
			end,
		})
	end
end
