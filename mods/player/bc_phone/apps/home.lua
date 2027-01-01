-- The house of the player: remember this place, or come back to it.
local S = minetest.get_translator("bc_phone")

local home = {}

function home.draw(formspec, player, wide)
	local areas = wide
		and {set = "2,2.6;6,2", go = "9,2.6;6,2",
			hint = "2,5;13,0.6", back = "9.1,6.4;5.5,0.85"}
		or {set = "0.45,2;5.5,1.6", go = "0.45,3.85;5.5,1.6",
			hint = "0.45,5.8;5.5,0.6", back = "0.45,9.95;5.5,0.75"}
	local function card(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end
	local pos = bc_home.get(player:get_player_name())
	local hint = pos and S("Home: @1", math.floor(pos.x + 0.5) .. ", "
		.. math.floor(pos.z + 0.5)) or S("No home yet.")
	return formspec
		.. card(areas.set, "home_set", S("My home is here"), "#2E7D32")
		.. card(areas.go, "home_go", S("Go home"), "#1565C0")
		.. "label[" .. areas.hint:match("^[^;]+") .. ";"
		.. minetest.formspec_escape(hint) .. "]"
		.. card(areas.back, "main", S("Back to menu"), "#455A64")
end

function home.handle(player, fields)
	if not fields.home_set and not fields.home_go then return false end
	local name = player:get_player_name()
	if not minetest.check_player_privs(name, {home = true}) then
		minetest.chat_send_player(name, S("You are not allowed to do this."))
		return true
	end
	-- Getting up first: a sleeping player is attached to the bed.
	if bc_core.player_wake then bc_core.player_wake(player) end
	if bc_core.player_attached[name] then
		minetest.chat_send_player(name, S("Get out of your vehicle first."))
	elseif fields.home_set then
		bc_home.set(name)
		minetest.chat_send_player(name, S("This is now your home."))
	elseif not bc_home.get(name) then
		minetest.chat_send_player(name, S("No home yet."))
	else
		bc_home.go(name)
		minetest.close_formspec(name, "")
	end
	return true
end

return home
