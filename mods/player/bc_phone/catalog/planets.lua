-- Teleport buttons of the planets page.

local DESTINATIONS = {
	earth = {y = 27, label = "Earth"},
	mars = {y = 7027, label = "Mars"},
	moon = {y = 5027, label = "Moon"},
}

minetest.register_on_player_receive_fields(function(player, _, fields)
	for field, destination in pairs(DESTINATIONS) do
		if fields[field] then
			player:set_pos({x = 0, y = destination.y, z = 0})
			minetest.chat_send_player(player:get_player_name(),
				"Teleported to " .. destination.label .. "!")
		end
	end
end)
