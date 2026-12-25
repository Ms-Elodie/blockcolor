return function(storage, deserialize, serialize, island_world_opt_in)
	local saved_string = storage:get_string("city")
	local saved = deserialize(saved_string)
	if type(saved) == "table" then
		return saved, saved.island_world == true
	end

	if saved_string == "" and island_world_opt_in then
		saved = {sites = {}, island_world = true}
		storage:set_string("city", serialize(saved))
		return saved, true
	end

	return saved, false
end
