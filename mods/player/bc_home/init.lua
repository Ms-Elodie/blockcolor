-- Blockcolor sethome: /sethome stores a personal home, /home teleports to it.

local storage = core.get_mod_storage()
local legacy_file = core.get_worldpath() .. "/homes"

local function get_home(name)
	local raw = storage:get_string("home:" .. name)
	if raw == "" then
		return nil
	end
	return core.string_to_pos(raw)
end

local function set_home(name, pos)
	storage:set_string("home:" .. name, core.pos_to_string(pos, 1))
end

-- One-time import of homes saved by the previous implementation
-- (one "name x y z" entry per line).
local function import_legacy()
	if storage:get_string("legacy_imported") == "1" then
		return
	end
	local file = io.open(legacy_file, "r")
	if file then
		for line in file:lines() do
			local name, x, y, z = line:match(
				"^(%S+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
			x, y, z = tonumber(x), tonumber(y), tonumber(z)
			if name and x and y and z and not get_home(name) then
				set_home(name, vector.new(x, y, z))
			end
		end
		file:close()
	end
	storage:set_string("legacy_imported", "1")
end

import_legacy()

-- Also used by the phone.
bc_home = {get = get_home}

function bc_home.set(name)
	local player = core.get_player_by_name(name)
	if not player then
		return false, "Player not found."
	end
	set_home(name, player:get_pos())
	return true, "Home set!"
end

function bc_home.go(name)
	local player = core.get_player_by_name(name)
	if not player then
		return false, "Player not found."
	end
	local pos = get_home(name)
	if not pos then
		return false, "You don't have a home yet. Use /sethome first."
	end
	player:set_pos(pos)
	return true, "Teleported to home!"
end

core.register_privilege("home", {
	description = "Can use /sethome and /home",
	give_to_singleplayer = true,
})

core.register_chatcommand("sethome", {
	description = "Set your home to your current position",
	privs = {home = true},
	func = bc_home.set,
})

core.register_chatcommand("home", {
	description = "Teleport to your home",
	privs = {home = true},
	func = bc_home.go,
})
