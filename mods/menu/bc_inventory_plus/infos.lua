-- What the game is and who made it.
local S = minetest.get_translator("bc_inventory_plus")

local infos = {}

function infos.draw(formspec, player, wide)
	local model, text = "2.3,1.15;1.8,1.8", {0.45, 3.05, 5.5, 6.75}
	local back, paw = "0.45,9.95;5.5,0.75", "5.45,2.45;0.4,0.4"
	local gap = "\n"
	if wide then
		model, text = "2.4,1.6;4.2,6.3", {7.2, 1.6, 8.4, 6.3}
		back, paw = "6.05,8.2;5.5,0.85", "15.1,8.35;0.5,0.5"
		gap = "\n\n"
	end
	local size = math.floor(15 * bc_core.text_scale(player))
	local content = ("<global color=#F5F7FA halign=center size=%d>"
		.. "<style size=%d color=#FFD54F><b>BlockColor</b></style>\n"):format(size, size + 8)
		.. "Version 2.4.0 — Call & Drive" .. gap
		.. S("A simple and creative game for children and adults, without violence and easy to use.")
		.. gap
		.. S("Build in eight colors, furnish your houses, drive around and visit the villagers.")
		.. gap .. "<b><style color=#FF80AB>"
		.. S("Created by Ms Elodie") .. " (Elodie Soulignac)"
		.. "</style></b>" .. gap
		.. S("In the village, Mayor Elodie is a nekomimi: she has cat ears and a tail.")
	return formspec
		.. "box[" .. model .. ";#26364C]"
		.. "model[" .. model .. ";infos_elodie;bc_character_elodie.b3d;"
		.. "bc_character_elodie.png;0,195;false;true;0,59;24]"
		.. ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(text[1], text[2], text[3], text[4])
		.. ("hypertext[%.2f,%.2f;%.2f,%.2f;infos_text;%s]"):format(
			text[1] + 0.2, text[2] + 0.2, text[3] - 0.4, text[4] - 0.3,
			minetest.formspec_escape(content))
		.. "box[" .. back .. ";#455A64]"
		.. "button[" .. back .. ";main;"
		.. minetest.formspec_escape(S("Back to menu")) .. "]"
		-- A secret: no frame and no tooltip.
		.. "style[paw;border=false]"
		.. "image_button[" .. paw .. ";bc_paw.png;paw;]"
end

function infos.handle(player, fields)
	if fields.paw and character_creator then
		character_creator.toggle_mayor(player)
		return true
	end
	return false
end

return infos
