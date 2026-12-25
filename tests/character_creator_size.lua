-- Run from the repository root with: lua tests/character_creator_size.lua
local join
function table.indexof(list, value)
	for index, item in ipairs(list) do
		if item == value then return index end
	end
	return -1
end

minetest = {
	get_modpath = function(name)
		if name == "character_creator" then return "mods/Player/character_creator" end
	end,
	get_translator = function() return function(text) return text end end,
	global_exists = function() return false end,
	register_on_joinplayer = function(callback) join = callback end,
	register_on_leaveplayer = function() end,
	register_on_player_receive_fields = function() end,
	register_chatcommand = function() end,
	after = function(_, callback, player) callback(player) end,
}
bc_core = {
	player_set_model = function(player, model) player.model = model end,
	player_set_textures = function(player, textures) player.textures = textures end,
	character_texture = function(...) return table.concat({...}, ":") end,
}
dofile("mods/Player/character_creator/init.lua")

local function check_size(version, width, height, expected_width, expected_height)
	local prefix = "character_creator:"
	local attributes = {
		[prefix .. "size_version"] = version,
		[prefix .. "width"] = width,
		[prefix .. "height"] = height,
		[prefix .. "tshirt"] = "red",
		[prefix .. "pants"] = "green",
	}
	local player = {
		get_attribute = function(_, key) return attributes[key] end,
		set_attribute = function(_, key, value) attributes[key] = tostring(value) end,
		set_properties = function(self, props) self.size = props.visual_size end,
	}
	join(player)
	assert(player.size.x == expected_width and player.size.z == expected_width)
	assert(player.size.y == expected_height)
	assert(tonumber(attributes[prefix .. "width"]) == expected_width)
	assert(tonumber(attributes[prefix .. "height"]) == expected_height)
	assert(player.model == "character_animated.b3d")
	local colors = character_creator.skins
	assert(player.textures[1] ==
		table.concat({colors.skin.light, colors.tshirt.red, colors.pants.green}, ":"))
end

check_size("3", "0.48", "0.75", 3.8, 3.8)
check_size("4", "1", "1", 3.8, 3.8)
check_size("6", "0.75", "2.7", 3.8, 2.7)
check_size("6", "1", "4.2", 1, 4.2)
print("Character creator size migration passed")
