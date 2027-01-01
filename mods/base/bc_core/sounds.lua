-- The sounds of the blocks. Each function fills the sounds a block does not set.
local defaults = {footstep = 1.0, dig = 0.25, dug = 0.25, place = 1.0}

local function sounds(overrides)
	local result = overrides or {}
	for action, gain in pairs(defaults) do
		result[action] = result[action]
			or {name = "default_" .. action .. "_blockcolor", gain = gain}
	end
	return result
end

-- One function per material, so that each can get its own sounds later.
bc_core.sound = sounds
for _, material in ipairs({"water", "wood", "glass", "stone", "leaves", "metal"}) do
	bc_core["sound_" .. material] = sounds
end
