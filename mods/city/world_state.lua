return function(storage, deserialize, serialize)
	local saved_string = storage:get_string("city")
	local saved = deserialize(saved_string)
	if type(saved) == "table" then
		return saved, saved.island_world == true
	end

	if saved_string == "" then
		local world_settings = Settings(core.get_worldpath() .. "/world.mt")
		if world_settings:get_bool("blockcolor_city_island_world") ~= true then
			return saved, false
		end

		saved = {sites = {}, island_world = true}
		storage:set_string("city", serialize(saved))
		return saved, true
	end

	return saved, false
end
