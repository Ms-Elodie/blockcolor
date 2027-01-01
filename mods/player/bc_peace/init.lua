-- Nobody gets hurt in BlockColor: players are immortal, and players holding
-- the "nokill" privilege cannot hit other players.

core.register_privilege("nokill", "Per-player hit prevention")

core.register_on_joinplayer(function(player)
	local groups = player:get_armor_groups()
	groups.immortal = 1
	player:set_armor_groups(groups)
	player:set_hp(player:get_properties().hp_max)
end)

local admin = core.settings:get("name")

-- Returning true cancels the punch.
core.register_on_punchplayer(function(target, hitter)
	if not (hitter and hitter:is_player() and target:is_player()) then
		return false
	end
	local name = hitter:get_player_name()
	return name ~= admin and core.check_player_privs(name, {nokill = true})
end)
