-- Teleports to the player's plot, the city and places the player saved.
local S = minetest.get_translator("bc_inventory_plus")

local gps = {limit = 4}

local function places(player)
	local list = {}
	for text in (player:get_attribute("blockcolor:places") or ""):gmatch("[^;]+") do
		list[#list + 1] = minetest.string_to_pos(text)
	end
	return list
end

local function save_places(player, list)
	local texts = {}
	for index, pos in ipairs(list) do
		texts[index] = minetest.pos_to_string(pos, 1)
	end
	player:set_attribute("blockcolor:places", table.concat(texts, ";"))
end

local function city_site()
	return blockcolor_city and blockcolor_city.sites[1]
end

-- The first spot above pos with room for a player.
local function free_spot(pos)
	minetest.load_area(pos, {x = pos.x, y = pos.y + 30, z = pos.z})
	local function free(y)
		local node = minetest.get_node({x = pos.x, y = y, z = pos.z})
		local def = minetest.registered_nodes[node.name]
		return def and not def.walkable
	end
	for y = pos.y, pos.y + 28 do
		if free(y) and free(y + 1) then
			return {x = pos.x, y = y, z = pos.z}
		end
	end
	return pos
end

local function teleport(player, pos)
	if player.get_attach and player:get_attach() then
		player:set_detach()
	end
	player:set_pos(pos)
	minetest.close_formspec(player:get_player_name(), "")
end

-- Like the teleport command, saved places need a privilege in multiplayer.
local function may_teleport(player)
	return minetest.is_singleplayer()
		or minetest.check_player_privs(player:get_player_name(), {teleport = true})
end

function gps.draw(formspec, player, wide)
	local function card(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end
	if city_site() then
		formspec = formspec
			.. card(wide and "1.8,2.2;6.8,1" or "0.45,2.2;2.65,1", "gps_home",
				S("My plot"), "#2E7D32")
			.. card(wide and "9,2.2;6.8,1" or "3.3,2.2;2.65,1", "gps_city",
				S("City"), "#1565C0")
	end
	local list = places(player)
	for index, place in ipairs(list) do
		local x, y = 0.45, 3.5 + (index - 1) * 0.95
		local width = 4.6
		if wide then
			x = 1.8 + (index - 1) % 2 * 7.2
			y, width = 3.6 + math.floor((index - 1) / 2) * 1.1, 5.9
		end
		formspec = formspec
			.. card(("%.2f,%.2f;%.2f,0.8"):format(x, y, width), "gps_go_" .. index,
				S("Place @1 (@2, @3)", index, math.floor(place.x + 0.5),
					math.floor(place.z + 0.5)), "#31455F")
			.. card(("%.2f,%.2f;0.8,0.8"):format(x + width + 0.1, y),
				"gps_del_" .. index, "X", "#8E2430")
	end
	if #list < gps.limit then
		formspec = formspec .. card(wide and "6.05,6.4;5.5,0.95" or "0.45,7.6;5.5,0.85",
			"gps_save", S("Save this place"), "#6A1B9A")
	end
	return formspec .. card(wide and "6.05,8.2;5.5,0.85" or "0.45,9.95;5.5,0.75",
		"main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function gps.handle(player, fields)
	local site = city_site()
	if fields.gps_home and site then
		teleport(player, blockcolor_city.player_start_position(site))
		return true
	end
	if fields.gps_city and site then
		teleport(player, free_spot({
			x = site.origin.x + math.floor(blockcolor_city.width / 2),
			y = site.origin.y + 1,
			z = site.origin.z + math.floor(blockcolor_city.depth / 2),
		}))
		return true
	end
	local list = places(player)
	if fields.gps_save and #list < gps.limit then
		list[#list + 1] = player:get_pos()
		save_places(player, list)
		return true
	end
	for index, place in ipairs(list) do
		if fields["gps_del_" .. index] then
			table.remove(list, index)
			save_places(player, list)
			return true
		end
		if fields["gps_go_" .. index] then
			if may_teleport(player) then
				teleport(player, place)
			else
				minetest.chat_send_player(player:get_player_name(),
					S("You need the teleport privilege."))
			end
			return true
		end
	end
	return false
end

return gps
