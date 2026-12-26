-- Nobody gets hurt in BlockColor. A world can turn damage on, overriding the
-- game's minetest.conf, so make every player immortal: no damage from falls,
-- drowning or punches.
minetest.register_on_joinplayer(function(player)
	local groups = player:get_armor_groups()
	groups.immortal = 1
	player:set_armor_groups(groups)
	-- Heal anyone who was hurt before.
	player:set_hp(player:get_properties().hp_max)
end)

-- Prevent certain players from killing / PvP

minetest.register_privilege("nokill", "Per-player hit prevention")

-- The admin always has all privileges, including the hit prevention
-- so we track the admin as a special case
local ADMIN = minetest.settings:get("name")

local ALLOWPUNCH = false
local DENYPUNCH = true

minetest.register_on_punchplayer(function(target, hitter, time_from_last_punch, tool_capabilities, dir, damage)
	if not hitter:is_player() then
		return ALLOWPUNCH
	end

	local hittername = hitter:get_player_name()

	local preventkill = minetest.check_player_privs(hitter:get_player_name(), {nokill=true})
	local isplayer = target:is_player()

	return isplayer and preventkill and hittername ~= ADMIN
end)

--[[ Truth study

	PLAYER		NOKILL-on	DENY
	true		true		true
	false		true		false
	true		false		false
	false		false		false

	Operation:			AND
--]]
