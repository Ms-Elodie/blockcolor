-- Two pieces of different colours in one node: a slab placed on another slab
-- of another colour makes a bicolor block, and on one of its own colour a
-- whole block. bc_bicolor_stairs uses the same machinery for stairs.

bc_bicolor = {}

local function short_name(name)
	return name:match(":(.*)$")
end

local function first_tile(definition)
	local tile = definition.tiles[1]
	return type(tile) == "table" and tile.name or tile
end

-- options: prefix (mod of the new nodes), mesh, box (optional node box) and
-- pieces, a list of {whole block, piece} pairs: the piece placed on another
-- one makes the whole block when both have the same colour.
function bc_bicolor.register(options)
	local known = {}
	for _, pair in ipairs(options.pieces) do
		known[pair[2]] = true
	end

	for _, top in ipairs(options.pieces) do
		local top_def = core.registered_nodes[top[2]]
		for _, bottom in ipairs(options.pieces) do
			if top == bottom then
				-- One colour above and below is the whole block. Worlds and the
				-- map generator still use these names.
				core.register_alias(options.prefix .. ":" .. short_name(top[2])
					.. "_onc_" .. short_name(top[2]), top[1])
			else
				local bottom_def = core.registered_nodes[bottom[2]]
				local groups = table.copy(top_def.groups)
				groups.not_in_creative_inventory = 1
				core.register_node(options.prefix .. ":" .. short_name(top[2])
						.. "_onc_" .. short_name(bottom[2]), {
					description = top_def.description .. " on " .. bottom_def.description,
					drawtype = "mesh",
					mesh = options.mesh,
					tiles = {first_tile(top_def), first_tile(bottom_def)},
					paramtype = "light",
					paramtype2 = "facedir",
					selection_box = options.box,
					collision_box = options.box,
					sounds = top_def.sounds,
					groups = groups,
					drop = {items = {{items = {top[2]}}, {items = {bottom[2]}}}},
				})
			end
		end
	end

	for _, piece in ipairs(options.pieces) do
		local whole, name = piece[1], piece[2]
		local previous = core.registered_nodes[name].on_place or core.item_place
		core.override_item(name, {
			on_place = function(itemstack, placer, pointed_thing)
				if pointed_thing.type ~= "node" or not placer then
					return previous(itemstack, placer, pointed_thing)
				end
				local under = pointed_thing.under
				if core.is_protected(under, placer:get_player_name()) then
					return itemstack
				end
				local node = core.get_node(under)
				local result
				if node.name == name then
					result = {name = whole, param2 = 0}
				elseif known[node.name] then
					result = {name = options.prefix .. ":" .. short_name(name)
						.. "_onc_" .. short_name(node.name), param2 = node.param2}
				else
					return previous(itemstack, placer, pointed_thing)
				end
				core.swap_node(under, result)
				if not core.is_creative_enabled(placer:get_player_name()) then
					itemstack:take_item()
				end
				return itemstack
			end,
		})
	end
end

local pieces = {}
for _, entry in ipairs(source_list) do
	pieces[#pieces + 1] = {"bc_color:" .. entry[1], "bc_stairs:slab_" .. entry[1]}
end

bc_bicolor.register({prefix = "bc_bicolor", mesh = "test.obj", pieces = pieces})
