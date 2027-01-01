-- BlocQuiz: questions about the road and the game, each right answer scores a point.
local ui = ...
local S = minetest.get_translator("bc_phone")

local quiz = {}

-- The first answer is the right one; the page shows them in another order.
local questions = {
	{S("At a zebra crossing, what does a car do?"),
		S("It stops to let people cross"), S("It honks and speeds up"), S("It turns around")},
	{S("At a junction without signs, who goes first?"),
		S("The car coming from the right"), S("The biggest car"), S("The fastest car")},
	{S("What should you do before crossing the road?"),
		S("Look left and right"), S("Close your eyes"), S("Run without looking")},
	{S("Where should people walk?"),
		S("On the pavement"), S("In the middle of the road"), S("On the roofs of cars")},
	{S("Which traffic light means stop?"), S("The red one"), S("The green one"), S("The blue one")},
	{S("Which animal follows you when you hold a red block?"),
		S("A dog"), S("A cat"), S("A fish")},
	{S("What does the brush do?"),
		S("It repaints a block"), S("It breaks a block"), S("It makes you fly")},
	{S("How do you open a door?"), S("Right-click it"), S("Jump on it"), S("Shout at it")},
	{S("What does the GPS do?"),
		S("It takes you back to your plot"), S("It makes it rain"), S("It bakes bread")},
	{S("What can you see from far away?"),
		S("The beam of a beacon"), S("A flower"), S("A chair")},
}

-- The answer shown at each of the three places.
local function order(number)
	local shift = number % 3
	return {shift + 1, (shift + 1) % 3 + 1, (shift + 2) % 3 + 1}
end

function quiz.draw(player, state, area)
	state.question = state.question or math.random(#questions)
	local question = questions[state.question]
	local places = order(state.question)
	local form = ui.text({x = area.x, y = area.y, width = area.width, height = 0.55},
			"web_score", "<b>" .. S("Score: @1", state.score or 0) .. "</b>", player)
		.. ("box[%.2f,%.2f;%.2f,1.3;#26364C]"):format(area.x, area.y + 0.65, area.width)
		.. ui.text({x = area.x + 0.15, y = area.y + 0.75, width = area.width - 0.3,
			height = 1.15}, "web_question", question[1], player)
	for place, answer in ipairs(places) do
		local color = "#31455F"
		if state.answer then
			color = answer == 1 and "#2E7D32" or place == state.answer and "#C62828" or color
		end
		form = form .. ui.card(area.x, area.y + 2.1 + (place - 1) * 0.75, area.width, 0.65,
			"web_answer_" .. place, question[answer + 1], color)
	end
	if state.answer then
		local right = places[state.answer] == 1
		form = form .. ui.text({x = area.x, y = area.y + 4.35, width = area.width - 2.4,
				height = 0.6}, "web_quiz_result",
				right and S("Well done!") or S("Not quite, look at the green one."),
				player)
			.. ui.card(area.x + area.width - 2.25, area.y + 4.35, 2.25, 0.65,
				"web_next_question", S("Next"), "#1565C0")
	end
	return form
end

-- Returns true when the page must be redrawn.
function quiz.handle(state, fields)
	if fields.web_next_question and state.answer then
		state.question = state.question % #questions + 1
		state.answer = nil
		return true
	end
	for place = 1, 3 do
		if fields["web_answer_" .. place] and state.question and not state.answer then
			state.answer = place
			if order(state.question)[place] == 1 then state.score = (state.score or 0) + 1 end
			return true
		end
	end
	return false
end

return quiz
