-- A pocket calculator, opened from the Maths pages.
local S = minetest.get_translator("bc_inventory_plus")

local calculator = {}
local states = {}

local keys = {
	{"clear", "C"}, {"back", "<-"}, {"sign", "+/-"}, {"div", "÷"},
	{"7", "7"}, {"8", "8"}, {"9", "9"}, {"mul", "×"},
	{"4", "4"}, {"5", "5"}, {"6", "6"}, {"sub", "-"},
	{"1", "1"}, {"2", "2"}, {"3", "3"}, {"add", "+"},
	{"0", "0", 2}, {"comma", ","}, {"equal", "="},
}

local operators = {
	add = {"+", function(a, b) return a + b end},
	sub = {"-", function(a, b) return a - b end},
	mul = {"×", function(a, b) return a * b end},
	div = {"÷", function(a, b) if b ~= 0 then return a / b end end},
}

local function fresh_state()
	return {display = "0", fresh = true}
end

local function number(text)
	return tonumber((text:gsub(",", ".")))
end

local function text(value)
	if not value or value ~= value or math.abs(value) >= 1e12 then return end
	local result = string.format("%.10g", value)
	if result == "-0" then result = "0" end
	return (result:gsub("%.", ","))
end

local function calculate(state)
	local result = text(operators[state.op][2](state.total, number(state.display)))
	if not result then state.error = true end
	state.display = result or "0"
end

function calculator.press(state, key)
	if key == "clear" or state.error then
		state.error, state.total, state.op = nil, nil, nil
		state.display, state.fresh = "0", true
		if key == "clear" then return end
	end
	if key:match("^%d$") then
		if state.fresh or state.display == "0" then
			state.display = key
		elseif #state.display < 12 then
			state.display = state.display .. key
		end
		state.fresh = false
	elseif key == "comma" then
		if state.fresh then
			state.display, state.fresh = "0,", false
		elseif not state.display:find(",", 1, true) then
			state.display = state.display .. ","
		end
	elseif key == "back" then
		if not state.fresh then
			state.display = state.display:sub(1, -2)
			if state.display == "" or state.display == "-" then state.display = "0" end
		end
	elseif key == "sign" then
		if number(state.display) ~= 0 then
			state.display = state.display:sub(1, 1) == "-"
				and state.display:sub(2) or "-" .. state.display
		end
	elseif key == "equal" then
		if state.op then
			calculate(state)
			state.total, state.op, state.fresh = nil, nil, true
		end
	elseif operators[key] then
		if state.op and not state.fresh then
			calculate(state)
			if state.error then return end
		end
		state.total, state.op, state.fresh = number(state.display), key, true
	end
end

function calculator.draw(formspec, player, wide)
	local name = player:get_player_name()
	states[name] = states[name] or fresh_state()
	local state = states[name]
	local grid = wide
		and {screen_x = 5.8, screen_y = 1.35, screen_width = 6, screen_height = 1.3,
			x = 5.8, y = 2.8, step_x = 1.53, step_y = 0.98, width = 1.41, height = 0.88,
			maths = "3,8.2;5.5,0.85", back = "9.1,8.2;5.5,0.85"}
		or {screen_x = 0.45, screen_y = 1.8, screen_width = 5.5, screen_height = 1.6,
			x = 0.45, y = 3.65, step_x = 1.4, step_y = 1.15, width = 1.3, height = 1.03,
			maths = "0.45,9.95;2.65,0.75", back = "3.3,9.95;2.65,0.75"}
	local function card(area, field, label, color)
		return "box[" .. area .. ";" .. color .. "]"
			.. "button[" .. area .. ";" .. field .. ";"
			.. minetest.formspec_escape(label) .. "]"
	end
	local scale = bc_core.text_scale(player)
	local pending = state.op and text(state.total) .. " " .. operators[state.op][1] or ""
	formspec = formspec
		.. ("box[%.2f,%.2f;%.2f,%.2f;#101822]"):format(
			grid.screen_x, grid.screen_y, grid.screen_width, grid.screen_height)
		.. ("hypertext[%.2f,%.2f;%.2f,%.2f;calc_screen;%s]"):format(
			grid.screen_x + 0.15, grid.screen_y + 0.1,
			grid.screen_width - 0.3, grid.screen_height - 0.2,
			minetest.formspec_escape(("<global halign=right color=#90A4AE size=%d>%s\n"
				.. "<style color=#FFFFFF size=%d>%s</style>"):format(
				math.floor(14 * scale), pending, math.floor(28 * scale),
				state.error and S("Error") or state.display)))

	local column, row = 0, 0
	for _, key in ipairs(keys) do
		local span = key[3] or 1
		local color = (operators[key[1]] or key[1] == "equal") and "#EF6C00"
			or (key[1]:match("^%d$") or key[1] == "comma") and "#31455F" or "#607D8B"
		formspec = formspec .. card(("%.2f,%.2f;%.2f,%.2f"):format(
			grid.x + column * grid.step_x, grid.y + row * grid.step_y,
			grid.width + (span - 1) * grid.step_x, grid.height),
			"calc_" .. key[1], key[2], color)
		column = column + span
		if column >= 4 then column, row = 0, row + 1 end
	end
	return formspec
		.. card(grid.maths, "mathmenu", S("Maths"), "#1565C0")
		.. card(grid.back, "main", S("Back to menu"), "#455A64")
end

-- Returns true when the page must be redrawn.
function calculator.handle(player, fields)
	for _, key in ipairs(keys) do
		if fields["calc_" .. key[1]] then
			local name = player:get_player_name()
			states[name] = states[name] or fresh_state()
			calculator.press(states[name], key[1])
			return true
		end
	end
	return false
end

minetest.register_on_leaveplayer(function(player)
	states[player:get_player_name()] = nil
end)

return calculator
