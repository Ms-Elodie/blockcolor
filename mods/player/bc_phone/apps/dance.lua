-- The player picks a dance; moving stops it.
local S = minetest.get_translator("bc_phone")

local dance = {}

local moves = {
	{"wave", S("Wave"), "#00897B"},
	{"disco", S("Disco"), "#8E24AA"},
	{"robot", S("Robot"), "#546E7A"},
	{"sway", S("Sway"), "#1565C0"},
	{"windmill", S("Windmill"), "#EF6C00"},
	{"kick", S("High kicks"), "#C2185B"},
	{"star", S("Star jumps"), "#F9A825"},
}

function dance.draw(formspec, player, wide)
	local grid = wide
		and {x = 0.9, y = 1.9, columns = 4, step_x = 4.1, step_y = 1.5,
			width = 3.9, height = 1.3, stop = "3,6.4;5.5,0.85",
			hint = "0.9,5.5;15,0.6", back = "9.1,6.4;5.5,0.85"}
		or {x = 0.45, y = 1.7, columns = 2, step_x = 2.8, step_y = 1.45,
			width = 2.7, height = 1.3, stop = "0.45,8.6;5.5,0.85",
			hint = "0.45,7.75;5.5,0.6", back = "0.45,9.95;5.5,0.75"}
	local function card(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end
	local function place(index)
		return ("%.2f,%.2f;%.2f,%.2f"):format(
			grid.x + ((index - 1) % grid.columns) * grid.step_x,
			grid.y + math.floor((index - 1) / grid.columns) * grid.step_y,
			grid.width, grid.height)
	end
	for index, move in ipairs(moves) do
		formspec = formspec .. card(place(index), "dance_" .. move[1],
			move[2], move[3])
	end
	return formspec
		.. card(place(#moves + 1), "say_hello", S("Say hello"), "#2E7D32")
		.. "label[" .. grid.hint:match("^[^;]+") .. ";"
		.. minetest.formspec_escape(S("Move to stop.")) .. "]"
		.. card(grid.stop, "dance_stop", S("Stop"), "#B71C1C")
		.. card(grid.back, "main", S("Back to menu"), "#455A64")
end

-- The phone closes so that the dance can be seen.
function dance.handle(player, fields)
	local name = player:get_player_name()
	if fields.say_hello then
		bc_core.player_wave(player)
		minetest.close_formspec(name, "")
		return true
	end
	if fields.dance_stop then
		bc_core.player_stop_dance(player)
		minetest.close_formspec(name, "")
		return true
	end
	for _, move in ipairs(moves) do
		if fields["dance_" .. move[1]] then
			local animation = "dance_" .. move[1]
			if not bc_core.player_dance(player, animation) then
				minetest.chat_send_player(name, S("You cannot dance in a vehicle."))
			elseif blockcolor_city and blockcolor_city.join_dance then
				blockcolor_city.join_dance(player, animation)
			end
			minetest.close_formspec(name, "")
			return true
		end
	end
	return false
end

return dance
