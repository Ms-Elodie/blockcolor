-- Console-style trophy banner: a round badge pops up, then unfolds into a pill.
awards = {}

local S = minetest.get_translator("bc_awards")

local WIDTH, RADIUS = 420, 40
local queues = {}

local function place(player, ids, fraction)
	player:hud_change(ids.pill, "scale", {x = fraction, y = 1})
	player:hud_change(ids.badge, "offset", {x = RADIUS - WIDTH * fraction / 2, y = 0})
end

local function element(player, def)
	def.position = {x = 0.5, y = 0.78}
	return player:hud_add(def)
end

local show_next

local function show(name, entry)
	local player = minetest.get_player_by_name(name)
	if not player then return end
	if entry.sound then
		minetest.sound_play(entry.sound, {to_player = name})
	end

	local ids = {
		pill = element(player, {hud_elem_type = "image", text = "blank.png",
			scale = {x = RADIUS * 2 / WIDTH, y = 1}, offset = {x = 0, y = 0},
			z_index = 100}),
		badge = element(player, {hud_elem_type = "image", text = "awards_popup_badge.png",
			scale = {x = 1, y = 1}, offset = {x = 0, y = 0}, z_index = 101}),
	}
	local texts = {}

	local function step(delay, action)
		minetest.after(delay, function()
			local current = minetest.get_player_by_name(name)
			-- A player who left and came back has lost these elements.
			if current and queues[name] and queues[name][1] == entry then
				action(current)
			end
		end)
	end

	local function text(current, y, value, color, style)
		texts[#texts + 1] = element(current, {hud_elem_type = "text", text = value,
			number = color, style = style, scale = {x = 100, y = 100},
			offset = {x = RADIUS * 2 + 14 - WIDTH / 2, y = y},
			alignment = {x = 1, y = 0}, z_index = 102})
	end

	step(0.35, function(current)
		current:hud_change(ids.pill, "text", "awards_popup_pill.png")
		place(current, ids, 0.55)
	end)
	step(0.45, function(current) place(current, ids, 0.8) end)
	step(0.55, function(current)
		place(current, ids, 1)
		text(current, -14, S("Achievement unlocked"), 0xBDBDBD, 0)
		text(current, 12, entry.title, 0xFFFFFF, 1)
	end)
	step(4.5, function(current)
		for _, id in ipairs(texts) do current:hud_remove(id) end
		place(current, ids, 0.55)
	end)
	step(4.65, function(current)
		current:hud_change(ids.pill, "text", "blank.png")
		current:hud_change(ids.badge, "offset", {x = 0, y = 0})
	end)
	step(5, function(current)
		current:hud_remove(ids.pill)
		current:hud_remove(ids.badge)
		show_next(name)
	end)
end

function show_next(name)
	table.remove(queues[name], 1)
	if queues[name][1] then
		show(name, queues[name][1])
	else
		queues[name] = nil
	end
end

-- Banners are shown one after the other. Pass false to keep one silent.
function awards.popup(name, title, sound)
	if sound == nil then
		sound = {name = "awards_trophy", gain = 0.5}
	end
	local entry = {title = title, sound = sound}
	if queues[name] then
		table.insert(queues[name], entry)
	else
		queues[name] = {entry}
		show(name, entry)
	end
end

minetest.register_on_leaveplayer(function(player)
	queues[player:get_player_name()] = nil
end)
