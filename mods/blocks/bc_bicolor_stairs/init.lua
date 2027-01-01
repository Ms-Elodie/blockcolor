-- Stairs of two colours: see bc_bicolor.

local pieces = {}
for _, entry in ipairs(source_list) do
	pieces[#pieces + 1] = {"bc_color:" .. entry[1], "bc_stairs:stair_" .. entry[1]}
end

bc_bicolor.register({
	prefix = "bc_bicolor_stairs",
	mesh = "stair.obj",
	box = {
		type = "fixed",
		fixed = {
			{-0.5, -0.5, -0.5, 0.5, 0, 0.5},
			{-0.5, 0, 0, 0.5, 0.5, 0.5},
		},
	},
	pieces = pieces,
})
