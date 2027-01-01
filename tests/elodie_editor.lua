-- Run from the repository root with: lua tests/elodie_editor.lua
local commands, handlers, stored, form = {}, {}, {}, nil
local owner = true

core = {
	register_chatcommand = function(name, def) commands[name] = def end,
	register_on_player_receive_fields = function(f) handlers[#handlers + 1] = f end,
	register_on_joinplayer = function() end,
	register_on_leaveplayer = function() end,
	register_globalstep = function() end,
	register_node = function() end,
	register_entity = function() end,
	registered_nodes = {},
	serialize = function(value) return value end,
	deserialize = function(value) return value end,
	get_player_by_name = function() return {get_player_name = function() return "p" end} end,
	show_formspec = function(_, _, text) form = text end,
	formspec_escape = function(text) return text end,
	explode_textlist_event = function() return {} end,
	chat_send_player = function() end,
}
vector = {}
bc_core = {
	character_models = {female = "f.b3d", male = "m.b3d"},
	registered_player_models = {["m.b3d"] = {textures = {}, animations = {}}},
	furniture_tiles = function() return {} end,
	gui_base = function() return "" end,
}

local city = {
	S = function(message, a)
		return (message:gsub("@1", function() return a or "@1" end))
	end,
	V = function(x, y, z) return {x = x, y = y, z = z} end,
	sites = {}, bonds = {}, live = {},
	storage = {
		get_string = function(_, key) return stored[key] or "" end,
		set_string = function(_, key, value) stored[key] = value end,
	},
	can_change_world_settings = function() return owner end,
}
for _, file in ipairs({"dialogue", "residents", "dialogue_editor"}) do
	dofile("mods/world/bc_city/life/" .. file .. ".lua")(city)
end

local answers = function(param) return commands.elodie_answers.func("p", param) end
local rename = function(param) return commands.elodie_name.func("p", param) end
local count = #city.chat_entries()

assert(answers("add pizza | tu aimes la pizza = Oh oui !"))
assert(#city.chat_entries() == count + 1)
assert(city.custom_reply("Tu aimes la pizza ?") == "Oh oui !")
assert(answers("edit 1 pizza = Beurk."))
assert(city.custom_reply("pizza") == "Beurk." and #city.chat_entries() == count + 1)
assert(not answers("add sans reponse") and not answers("edit 999 a = b"))
assert(not answers("delete 999"))
assert(answers("delete 1"))
assert(#city.chat_entries() == count and city.custom_reply("pizza") == nil)
assert(answers("delete 1") and answers("reset"))
assert(#city.chat_entries() == count)

assert(rename("  Marie-Hélène  "))
assert(city.mayor_name() == "Marie-Hélène")
assert(city.display_name({role = 4, name_ = "Elodie"}) == "Marie-Hélène")
assert(city.display_name({role = 1, name_ = "Alex"}) == "Alex")
-- A villager takes a new name; their identifier stays, an empty name undoes it.
local alex = {role = 1, city_id = 1, name_ = "Alex"}
city.set_villager_name("1:Alex", " Zoé ")
assert(city.display_name(alex) == "Zoé" and city.resident_id(alex) == "1:Alex")
city.set_villager_name("1:Alex", "")
assert(city.display_name(alex) == "Alex")
rename(string.rep("é", 30))
assert(city.mayor_name() == string.rep("é", 20), "long names are cut on a letter")
assert(rename("reset"))
assert(city.mayor_name() == "Elodie")

assert(answers(""))

-- The same changes from the phone page.
minetest = {
	get_translator = function() return city.S end,
	formspec_escape = core.formspec_escape,
	explode_textlist_event = function(value)
		return {type = "CHG", index = tonumber(value:match("%d+"))}
	end,
	register_on_leaveplayer = function() end,
}
blockcolor_city = city
local page = dofile("mods/player/bc_phone/apps/mayor.lua")
local player = {get_player_name = function() return "p" end}
local function press(fields)
	assert(page.handle(player, fields))
	form = page.draw("", player, false)
end
press({mayor = "x"})
assert(form:find("qa_rename", 1, true) and page.draw("", player, true):find("qa_list", 1, true))
press({qa_rename = "x", qa_name = "Lina"})
assert(city.mayor_name() == "Lina")
press({qa_save = "x", qa_questions = "Des crêpes ?", qa_answers = "Avec joie !"})
assert(city.custom_reply("des crêpes") == "Avec joie !")
press({qa_save = "x", qa_questions = "Des crêpes ?", qa_answers = "Non."})
assert(city.custom_reply("des crêpes") == "Non." and #city.chat_entries() == count + 1)
press({qa_delete = "x"})
assert(#city.chat_entries() == count)
press({qa_list = "CHG:1"})
assert(form:find(city.chat_entries()[1].questions[1], 1, true))
press({qa_reset = "x"})
assert(form:find("Confirm?", 1, true))
assert(not page.handle(player, {quit = "true", qa_name = "Zoé"}))

owner = false
assert(not answers("reset") and not rename("Pirate"))
assert(not page.handle(player, {qa_rename = "x", qa_name = "Pirate"}))
assert(not page.draw("", player, false):find("qa_name", 1, true))
assert(city.mayor_name() == "Lina")
print("Elodie editor OK")
