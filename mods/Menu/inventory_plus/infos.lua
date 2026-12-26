-- What the game is and who made it.
local S = minetest.get_translator("inventory_plus")

local infos = {}

function infos.draw(formspec, player, wide)
	local model, text = "1.65,1.35;3.1,3.1", {0.45, 4.6, 5.5, 6.1}
	if wide then
		model, text = "2.4,1.6;4.2,7", {7.2, 1.6, 8.4, 7}
	end
	local size = math.floor(16 * bc_core.text_scale(player))
	local content = ("<global color=#F5F7FA halign=center size=%d>"
		.. "<style size=%d color=#FFD54F><b>BlockColor</b></style>\n"):format(size, size + 10)
		.. "Version 2.4.0 — Call & Drive\n\n"
		.. S("A simple and creative game for children and adults, without violence and easy to use.")
		.. "\n\n"
		.. S("Build in eight colors, furnish your houses, drive around and visit the villagers.")
		.. "\n\n<b><style color=#FF80AB>"
		.. S("Created by Ms Elodie")
		.. "</style></b>\n\n"
		.. S("In the village, Mayor Elodie is a nekomimi: she has cat ears and a tail.")
	return formspec
		.. "box[" .. model .. ";#26364C]"
		.. "model[" .. model .. ";infos_elodie;bc_character_elodie.b3d;"
		.. "bc_character_elodie.png;0,195;false;true;0,59;24]"
		.. ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(text[1], text[2], text[3], text[4])
		.. ("hypertext[%.2f,%.2f;%.2f,%.2f;infos_text;%s]"):format(
			text[1] + 0.2, text[2] + 0.2, text[3] - 0.4, text[4] - 0.3,
			minetest.formspec_escape(content))
end

function infos.handle()
	return false
end

return infos
