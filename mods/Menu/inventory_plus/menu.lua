 --[[

Inventory Plus for Minetest

Copyright (c) 2012 cornernote, Brett O'Donnell <cornernote@gmail.com>
Source Code: https://github.com/cornernote/minetest-inventory_plus
License: BSD-3-Clause https://raw.github.com/cornernote/minetest-inventory_plus/master/LICENSE

Edited by TenPlus1 (23rd March 2016)

]]--

-- For Tooltip : First is name of button, Two is description

-- expose api
inventory_plus = {}
local S = minetest.get_translator("inventory_plus")

-- define buttons
inventory_plus.buttons = {}

-- default inventory page
inventory_plus.default = "main"

local page_titles = {
	nodes = S("Build"),
	nodes2 = S("Build / page 2"),
	nodes3 = S("Build / page 3"),
	animals = S("Animals and tools"),
	furnitures = S("Decorations"),
	furnitures2 = S("Decorations / page 2"),
	furnitures3 = S("Decorations / page 3"),
	vehicules = S("Vehicles"),
	planets = S("Planets"),
	trees = S("Trees"),
	mathmenu = S("Maths"),
	mathmenu2 = S("Maths / page 2"),
	lettermenu = S("Letters"),
	lettermenu2 = S("Letters / page 2"),
	lettermenu3 = S("Letters / page 3"),
}

local function cards(...)
	return {...}
end

local collection_pages = {
	trees = {items = cards(
		{field = "smalltrees", icon = "smalltrees.png", label = "Small tree"},
		{field = "normaltrees", icon = "normaltrees.png", label = "Tree"},
		{field = "bigtrees", icon = "bigtrees.png", label = "Big tree"}
	)},
	animals = {items = cards(
		{field = "panda", icon = "mobs.png",
			label = "Animals and tools"}
	)},
	nodes = {items = cards(
		{field = "blocks", icon = "blocks.png", label = "Blocks"},
		{field = "stairs", icon = "stairs.png", label = "Stairs"},
		{field = "slabs", icon = "slabs.png", label = "Slabs"},
		{field = "windows", icon = "windows.png", label = "Windows"},
		{field = "lights", icon = "lights.png", label = "Lights"},
		{field = "waters", icon = "waters.png", label = "Water"},
		{field = "doors", icon = "doors.png", label = "Doors"},
		{field = "carpets", icon = "carpets.png", label = "Carpets"},
		{field = "trapdoor", icon = "trapdoor.png", label = "Trapdoors"},
		{field = "fence", icon = "fence.png", label = "Fences"},
		{field = "cylinder", icon = "cylinder.png", label = "Cylinders"},
		{field = "triangle", icon = "triangle.png", label = "Triangles"}
	), next = "nodes2"},
	nodes2 = {items = cards(
		{field = "long", icon = "long.png", label = "Long triangles"},
		{field = "cone", icon = "cone.png", label = "Cones"},
		{field = "sphere", icon = "sphere.png", label = "Spheres"},
		{field = "outcorner", icon = "cornera.png", label = "Outer corners"},
		{field = "incorner", icon = "cornerb.png", label = "Inner corners"},
		{field = "arc", icon = "arc.png", label = "Arches"},
		{field = "inarc", icon = "arcin.png", label = "Inner arches"},
		{field = "outarc", icon = "arcout.png", label = "Outer arches"},
		{field = "fullpipe", icon = "fullpipe.png", label = "Full pipes"},
		{field = "fullpipeborder", icon = "fullpipeborder.png", label = "Pipe borders"},
		{field = "edge", icon = "edge.png", label = "Edges"}
	), previous = "nodes", next = "nodes3"},
	nodes3 = {items = cards(
		{field = "edgecorner", icon = "edgecorner.png", label = "Edge corners"}
	), previous = "nodes2"},
	furnitures = {items = cards(
		{field = "chair", icon = "chair.png", label = "Chair"},
		{field = "sofas", icon = "sofas.png", label = "Armchair"},
		{field = "table", icon = "table.png", label = "Table"},
		{field = "signs", icon = "signs.png", label = "Signs"},
		{field = "beds", icon = "beds.png", label = "Beds"},
		{field = "flowers", icon = "flowers.png", label = "Flowers"},
		{field = "flags", icon = "flag.png", label = "Flags"},
		{field = "computers", icon = "computer.png", label = "Computers"},
		{field = "desks", icon = "desk.png", label = "Desks"},
		{field = "bench", icon = "bench.png", label = "Benches"},
		{field = "armoire", icon = "armoire.png", label = "Cabinets"},
		{field = "frigo", icon = "frigo.png", label = "Fridges"}
	), next = "furnitures2"},
	furnitures2 = {items = cards(
		{field = "fbtrap", icon = "fbtrap.png", label = "Factory traps"},
		{field = "fbstair", icon = "fbstair.png", label = "Factory stairs"},
		{field = "fbladder", icon = "fbladder.png", label = "Factory ladders"},
		{field = "cgherse", icon = "cgherse.png", label = "Castle portcullises"},
		{field = "cgborder", icon = "cgborder.png", label = "Castle borders"},
		{field = "cgdoor", icon = "cgdoor.png", label = "Castle doors"},
		{field = "torch", icon = "torch.png", label = "Torches"},
		{field = "shieldcross", icon = "invcross.png", label = "Cross shields"},
		{field = "shieldslash", icon = "invslash.png", label = "Slashed shields"},
		{field = "shieldchevron", icon = "invchevron.png", label = "Chevron shields"},
		{field = "trampoline", icon = "trampo.png", label = "Trampolines"},
		{field = "beacon", icon = "beaconon.png", label = "Beacons"}
	), previous = "furnitures", next = "furnitures3"},
	furnitures3 = {items = cards(
		{field = "beaconoff", icon = "beaconoff.png", label = "Inactive beacons"}
	), previous = "furnitures2"},
	lettermenu = {items = cards(
		{field = "lettera", icon = "bc_ui_lettermenu.png", symbol = "A", label = "A"},
		{field = "letterb", icon = "bc_ui_lettermenu.png", symbol = "B", label = "B"},
		{field = "letterc", icon = "bc_ui_lettermenu.png", symbol = "C", label = "C"},
		{field = "letterd", icon = "bc_ui_lettermenu.png", symbol = "D", label = "D"},
		{field = "lettere", icon = "bc_ui_lettermenu.png", symbol = "E", label = "E"},
		{field = "letterf", icon = "bc_ui_lettermenu.png", symbol = "F", label = "F"},
		{field = "letterg", icon = "bc_ui_lettermenu.png", symbol = "G", label = "G"},
		{field = "letterh", icon = "bc_ui_lettermenu.png", symbol = "H", label = "H"},
		{field = "letteri", icon = "bc_ui_lettermenu.png", symbol = "I", label = "I"},
		{field = "letterj", icon = "bc_ui_lettermenu.png", symbol = "J", label = "J"},
		{field = "letterk", icon = "bc_ui_lettermenu.png", symbol = "K", label = "K"},
		{field = "letterl", icon = "bc_ui_lettermenu.png", symbol = "L", label = "L"}
	), next = "lettermenu2"},
	lettermenu2 = {items = cards(
		{field = "letterm", icon = "bc_ui_lettermenu.png", symbol = "M", label = "M"},
		{field = "lettern", icon = "bc_ui_lettermenu.png", symbol = "N", label = "N"},
		{field = "lettero", icon = "bc_ui_lettermenu.png", symbol = "O", label = "O"},
		{field = "letterp", icon = "bc_ui_lettermenu.png", symbol = "P", label = "P"},
		{field = "letterq", icon = "bc_ui_lettermenu.png", symbol = "Q", label = "Q"},
		{field = "letterr", icon = "bc_ui_lettermenu.png", symbol = "R", label = "R"},
		{field = "letters", icon = "bc_ui_lettermenu.png", symbol = "S", label = "S"},
		{field = "lettert", icon = "bc_ui_lettermenu.png", symbol = "T", label = "T"},
		{field = "letteru", icon = "bc_ui_lettermenu.png", symbol = "U", label = "U"},
		{field = "letterv", icon = "bc_ui_lettermenu.png", symbol = "V", label = "V"},
		{field = "letterw", icon = "bc_ui_lettermenu.png", symbol = "W", label = "W"},
		{field = "letterx", icon = "bc_ui_lettermenu.png", symbol = "X", label = "X"}
	), previous = "lettermenu", next = "lettermenu3"},
	lettermenu3 = {items = cards(
		{field = "lettery", icon = "bc_ui_lettermenu.png", symbol = "Y", label = "Y"},
		{field = "letterz", icon = "bc_ui_lettermenu.png", symbol = "Z", label = "Z"}
	), previous = "lettermenu2"},
	mathmenu = {items = cards(
		{field = "math0", icon = "bc_ui_mathmenu.png", symbol = "0", label = "0"},
		{field = "math1", icon = "bc_ui_mathmenu.png", symbol = "1", label = "1"},
		{field = "math2", icon = "bc_ui_mathmenu.png", symbol = "2", label = "2"},
		{field = "math3", icon = "bc_ui_mathmenu.png", symbol = "3", label = "3"},
		{field = "math4", icon = "bc_ui_mathmenu.png", symbol = "4", label = "4"},
		{field = "math5", icon = "bc_ui_mathmenu.png", symbol = "5", label = "5"},
		{field = "math6", icon = "bc_ui_mathmenu.png", symbol = "6", label = "6"},
		{field = "math7", icon = "bc_ui_mathmenu.png", symbol = "7", label = "7"},
		{field = "math8", icon = "bc_ui_mathmenu.png", symbol = "8", label = "8"},
		{field = "math9", icon = "bc_ui_mathmenu.png", symbol = "9", label = "9"},
		{field = "mathegale", icon = "bc_ui_mathmenu.png", symbol = "=", label = "Equal"},
		{field = "mathinferieure", icon = "bc_ui_mathmenu.png", symbol = "<", label = "Less than"}
	), next = "mathmenu2"},
	mathmenu2 = {items = cards(
		{field = "mathsuperieure", icon = "bc_ui_mathmenu.png", symbol = ">", label = "Greater than"},
		{field = "mathdiviser", icon = "bc_ui_mathmenu.png", symbol = "/", label = "Divide"},
		{field = "mathplus", icon = "bc_ui_mathmenu.png", symbol = "+", label = "Plus"},
		{field = "mathmoins", icon = "bc_ui_mathmenu.png", symbol = "-", label = "Minus"},
		{field = "mathmultiplier", icon = "bc_ui_mathmenu.png", symbol = "x", label = "Multiply"},
		{field = "mathvirgule", icon = "bc_ui_mathmenu.png", symbol = ",", label = "Comma"}
	), previous = "mathmenu"},
}

local function draw_collection(formspec, page)
	local collection = collection_pages[page]
	if not collection then return formspec end

	formspec = formspec
		.. "box[0.12,0.65;7.76,6.7;#121B2B]"
		.. "box[0.3,6.15;7.4,0.92;#1B2738]"

	for index, card in ipairs(collection.items) do
		local column = (index - 1) % 4
		local row = math.floor((index - 1) / 4)
		local x = 0.4 + column * 1.85
		local y = 0.85 + row * 1.68
		local field = minetest.formspec_escape(card.field)
		local label = minetest.formspec_escape(S(card.label))
		formspec = formspec
			.. "box[" .. x .. "," .. y .. ";1.65,1.55;#26364C]"
			.. "box[" .. x .. "," .. y .. ";0.07,1.55;"
			.. bc_core.gui_accent_color .. "]"
			.. "style[" .. field .. ";bgcolor=#31455F;border=false]"
			.. "image_button_exit[" .. (x + 0.35) .. "," .. (y + 0.08)
			.. ";0.95,0.95;" .. card.icon .. ";" .. field .. ";]"
		if card.symbol then
			local symbol = minetest.formspec_escape(card.symbol)
				:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
			formspec = formspec
				.. "hypertext[" .. (x + 0.35) .. "," .. (y + 0.08)
				.. ";0.95,0.95;" .. field .. "_symbol;"
				.. "<global color=\"#FFFFFF\" halign=\"center\" valign=\"middle\">"
				.. "<center><big><big>" .. symbol
				.. "</big></big></center></global>]"
		end
		formspec = formspec
			.. "hypertext[" .. x .. "," .. (y + 1.08)
			.. ";1.65,0.38;" .. field .. "_label;"
			.. "<global color=\"#F5F7FA\" halign=\"center\" valign=\"middle\">"
			.. "<center>" .. label .. "</center></global>]"
			.. "tooltip[" .. field .. ";" .. label .. "]"
	end

	formspec = formspec
		.. "style[main;bgcolor=#31455F;border=false]"
		.. "style[rotate;bgcolor=#31455F;border=false]"
		.. "style[none;bgcolor=#31455F;border=false]"
		.. "image_button[0.45,6.27;0.68,0.68;gauche.png;main;]"
		.. "tooltip[main;" .. minetest.formspec_escape(S("Back to Menu")) .. "]"
		.. "image_button_exit[1.32,6.27;0.68,0.68;rotate.png;rotate;]"
		.. "tooltip[rotate;" .. minetest.formspec_escape(S("Rotate")) .. "]"
		.. "image_button_exit[2.19,6.27;0.68,0.68;nones.png;none;]"
		.. "tooltip[none;" .. minetest.formspec_escape(S("None")) .. "]"

	if collection.previous then
		formspec = formspec
			.. "image_button[5.6,6.27;0.68,0.68;gauche.png;"
			.. collection.previous .. ";]"
	end
	if collection.next then
		formspec = formspec
			.. "image_button[6.75,6.27;0.68,0.68;droite.png;"
			.. collection.next .. ";]"
	end
	return formspec
end

-- register_button
inventory_plus.register_button = function(player, name, label)

	local player_name = player:get_player_name()

	if inventory_plus.buttons[player_name] == nil then
		inventory_plus.buttons[player_name] = {}
	end

	inventory_plus.buttons[player_name][name] = label
end

-- set_inventory_formspec
inventory_plus.set_inventory_formspec = function(player, formspec)

	 -- error checking
	if not formspec then
		return
	end

	if minetest.settings:get_bool("creative_mode") then

		-- if creative mode is on then wait a bit
		minetest.after(0.01,function()
			player:set_inventory_formspec(formspec)
		end)
	else
		player:set_inventory_formspec(formspec)
	end
end

-- create detached inventory for trashcan
local trashInv = minetest.create_detached_inventory(
	"trash", {
		on_put = function(inv, toList, toIndex, stack, player)
			inv:set_stack(toList, toIndex, ItemStack(nil))
		end
	})

trashInv:set_size("main", 1)

-- get_formspec
inventory_plus.get_formspec = function(player, page)

	if not player then
		return
	end

	local title = page ~= "main" and (page_titles[page] or "Blockcolor") or nil
	local formspec = bc_core.gui_base(8, 7.5, title)
	if collection_pages[page] then
		return draw_collection(formspec, page)
	end

	-- nodes page
	if page == "nodes" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;blocks.png;blocks;]"
 .. "tooltip[blocks;Block]"

 .. "image_button_exit[1,0.5;1,1;stairs.png;stairs;]"
 .. "tooltip[stairs;Stair]"

 .. "image_button_exit[2,0.5;1,1;slabs.png;slabs;]"
 .. "tooltip[slabs;Slab]"

 .. "image_button_exit[3,0.5;1,1;windows.png;windows;]"
 .. "tooltip[windows;Window]"

 .. "image_button_exit[4,0.5;1,1;lights.png;lights;]"
 .. "tooltip[lights;Light]"

 .. "image_button_exit[5,0.5;1,1;waters.png;waters;]"
 .. "tooltip[waters;Water]"

 .. "image_button_exit[6,0.5;1,1;doors.png;doors;] "
 .. "tooltip[doors;Door]"

 .. "image_button_exit[7,0.5;1,1;carpets.png;carpets;]"
 .. "tooltip[carpets;Carpet]"

 .. "image_button_exit[0,2.5;1,1;trapdoor.png;trapdoor;]"
 .. "tooltip[trapdoor;Trapdoor]"

 .. "image_button_exit[1,2.5;1,1;fence.png;fence;]"
 .. "tooltip[fence;Fence]"

 .. "image_button_exit[2,2.5;1,1;cylinder.png;cylinder;]"
 .. "tooltip[cylinder;Cylinder]"

 .. "image_button_exit[3,2.5;1,1;triangle.png;triangle;]"
 .. "tooltip[triangle;Triangle]"

 .. "image_button_exit[4,2.5;1,1;long.png;long;]"
 .. "tooltip[long;Long Triangle]"

 .. "image_button_exit[5,2.5;1,1;cone.png;cone;]"
 .. "tooltip[cone;Cone]"

 .. "image_button_exit[6,2.5;1,1;sphere.png;sphere;]"
 .. "tooltip[sphere;Sphere]"

 .. "image_button_exit[7,2.5;1,1;cornera.png;outcorner;]"
 .. "tooltip[outcorner;Out Corner]"

 .. "image_button_exit[0,4.5;1,1;cornerb.png;incorner;]"
 .. "tooltip[incorner;In Corner]"

 .. "image_button_exit[1,4.5;1,1;arc.png;arc;]"
 .. "tooltip[arc;Arc]"

 .. "image_button_exit[2,4.5;1,1;arcin.png;inarc;]"
 .. "tooltip[inarc;In Arc]"

 .. "image_button_exit[3,4.5;1,1;arcout.png;outarc;]"
 .. "tooltip[outarc;Out Arc]"

 .. "image_button_exit[4,4.5;1,1;fullpipe.png;fullpipe;]"
 .. "tooltip[fullpipe;Fullpipe]"

 .. "image_button_exit[5,4.5;1,1;fullpipeborder.png;fullpipeborder;]"
 .. "tooltip[fullpipeborder;Fullpipe Border]"

 .. "image_button_exit[6,4.5;1,1;edge.png;edge;]"
 .. "tooltip[edge;Edge]"

 .. "image_button[7,4.5;1,1;droite.png;nodes2;]"
 .. "tooltip[nodes2;Nodes Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"


.. ""

	end

-- nodes page2

	if page == "nodes2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;edgecorner.png;edgecorner;]"
 .. "tooltip[edgecorner;Edge corner]"

.. "image_button[0,6.5;1,1;gauche.png;nodes;]"
.. "tooltip[nodes;Nodes Page 1]"

.. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
.. "tooltip[rotate;Rotate]"

.. "image_button_exit[2,6.5;1,1;nones.png;none;]"
.. "tooltip[none;None]"

.. ""

	end

	if page == "animals" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec


.. "image_button_exit[0,0.5;1,1;mobs_chicken_egg_overlay.png;panda;]"
.. "tooltip[panda;Animals & Tools]"

.. "image_button[0,6.5;1,1;gauche.png;main;]"
.. "tooltip[main;Back to Menu]"

.. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
.. "tooltip[rotate;Rotate]"

.. "image_button_exit[2,6.5;1,1;nones.png;none;]"
.. "tooltip[none;None]"

.. ""

	end

-- furnitures page

if page == "furnitures" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. "image_button_exit[0,0.5;1,1;chair.png;chair;]"
.. "tooltip[chair;Chair]"

.. "image_button_exit[1,0.5;1,1;sofas.png;sofas;]"
.. "tooltip[sofas;Armchair]"

.. "image_button_exit[2,0.5;1,1;table.png;table;]"
.. "tooltip[table;Table]"

.. "image_button_exit[3,0.5;1,1;signs.png;signs;]"
.. "tooltip[signs;Sign]"

.. "image_button_exit[4,0.5;1,1;beds.png;beds;]"
.. "tooltip[beds;Bed]"

.. "image_button_exit[5,0.5;1,1;flowers.png;flowers;]"
.. "tooltip[flowers;Flower]"

.. "image_button_exit[6,0.5;1,1;flag.png;flags;]"
.. "tooltip[flags;Flag]"

.. "image_button_exit[7,0.5;1,1;computer.png;computers;]"
.. "tooltip[computers;Computer]"

.. "image_button_exit[0,2.5;1,1;desk.png;desks;]"
.. "tooltip[desks;Desk]"

.. "image_button_exit[1,2.5;1,1;bench.png;bench;]"
.. "tooltip[bench;Bench]"

.. "image_button_exit[2,2.5;1,1;armoire.png;armoire;]"
.. "tooltip[armoire;Cabinet]"

.. "image_button_exit[3,2.5;1,1;frigo.png;frigo;]"
.. "tooltip[frigo;Fridge]"

.. "image_button_exit[4,2.5;1,1;fbtrap.png;fbtrap;]"
.. "tooltip[fbtrap;Strap]"

.. "image_button_exit[5,2.5;1,1;fbstair.png;fbstair;]"
.. "tooltip[fbstair;Stair]"

.. "image_button_exit[6,2.5;1,1;fbladder.png;fbladder;]"
.. "tooltip[fbladder;Ladder]"

.. "image_button_exit[7,2.5;1,1;cgherse.png;cgherse;]"
.. "tooltip[cgherse;Cg Harrow]"

.. "image_button_exit[0,4.5;1,1;cgborder.png;cgborder;]"
.. "tooltip[cgborder;Cg Border]"

.. "image_button_exit[1,4.5;1,1;cgdoor.png;cgdoor;]"
.. "tooltip[cgdoor;Cg Door]"

.. "image_button_exit[2,4.5;1,1;torch.png;torch;]"
.. "tooltip[torch;Torch]"

.. "image_button_exit[3,4.5;1,1;invcross.png;shieldcross;]"
.. "tooltip[shieldcross;Shield cross]"

.. "image_button_exit[4,4.5;1,1;invslash.png;shieldslash;]"
.. "tooltip[shieldslash;Shield slash]"

.. "image_button_exit[5,4.5;1,1;invchevron.png;shieldchevron;]"
.. "tooltip[shieldchevron;Shield chevron]"

.."image_button_exit[6,4.5;1,1;trampo.png;trampoline;]"
.. "tooltip[trampoline;Trampoline]"

.. "image_button[7,4.5;1,1;droite.png;furnitures2;]"
.. "tooltip[furnitures2;Furnitures Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"
 .. ""

	end

-- furnitures page2

	if page == "furnitures2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. "image_button_exit[0,0.5;1,1;beaconon.png;beacon;]"
.. "tooltip[beacon;Beacon]"

.. "image_button_exit[1,0.5;1,1;beaconoff.png;beaconoff;]"
.. "tooltip[beaconoff;Beacon Off]"

.. "image_button[0,6.5;1,1;gauche.png;furnitures;]"
.. "tooltip[furnitures;Furnitures Page1]"

.. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
.. "tooltip[rotate;Rotate]"

.. "image_button_exit[2,6.5;1,1;nones.png;none;]"
.. "tooltip[none;None]"

.. ""

	end


-- Cars

	if page == "vehicules" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		formspec = formspec
			.. "box[0.12,0.65;7.76,6.7;#121B2B]"
			.. "box[0.3,6.15;7.4,0.92;#1B2738]"

		local vehicles = {
			{field = "cars", icon = "cars.png", label = "Car"},
			{field = "surfboard", icon = "surfboard.png", label = "Surfboard"},
			{field = "airboat", icon = "airboat_airboat_inv.png", label = "Airboat"},
			{field = "spaceship", icon = "spaceship_spaceship_inv.png", label = "Spaceship"},
			{field = "hovercraft", icon = "hovercraft_inv.png", label = "Hovercraft"},
			{field = "hotairballoon", icon = "hotair_inv.png",
				label = "Balloon", tooltip = "Hot Air Balloon"},
			{field = "carts", icon = "cart.png", label = "Cart"},
			{field = "rails", icon = "carts_rail_straight_pwr.png", label = "Rail"},
		}

		for index, vehicle in ipairs(vehicles) do
			local column = (index - 1) % 4
			local row = math.floor((index - 1) / 4)
			local x = 0.4 + column * 1.85
			local y = 1.0 + row * 2.05
			local field = minetest.formspec_escape(vehicle.field)
			local label = minetest.formspec_escape(S(vehicle.label))

			formspec = formspec
				.. "box[" .. x .. "," .. y .. ";1.65,1.75;#26364C]"
				.. "box[" .. x .. "," .. y .. ";0.07,1.75;"
				.. bc_core.gui_accent_color .. "]"
				.. "style[" .. field .. ";bgcolor=#31455F;border=false]"
				.. "image_button_exit[" .. (x + 0.35) .. "," .. (y + 0.12)
				.. ";0.95,0.95;" .. vehicle.icon .. ";" .. field .. ";]"
				.. "hypertext[" .. x .. "," .. (y + 1.25)
				.. ";1.65,0.38;" .. field .. "_label;"
				.. "<global color=\"#F5F7FA\" halign=\"center\" valign=\"middle\">"
				.. "<center>" .. label .. "</center></global>]"
				.. "tooltip[" .. field .. ";"
				.. minetest.formspec_escape(S(vehicle.tooltip or vehicle.label)) .. "]"
		end

		formspec = formspec
			.. "style[main;bgcolor=#31455F;border=false]"
			.. "style[rotate;bgcolor=#31455F;border=false]"
			.. "style[none;bgcolor=#31455F;border=false]"
			.. "image_button[0.45,6.27;0.68,0.68;gauche.png;main;]"
			.. "tooltip[main;" .. minetest.formspec_escape(S("Back to Menu")) .. "]"
			.. "image_button_exit[1.32,6.27;0.68,0.68;rotate.png;rotate;]"
			.. "tooltip[rotate;" .. minetest.formspec_escape(S("Rotate")) .. "]"
			.. "image_button_exit[2.19,6.27;0.68,0.68;nones.png;none;]"
			.. "tooltip[none;" .. minetest.formspec_escape(S("None")) .. "]"

	end

if page == "planets" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

.. ""

	end

if page == "trees" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;smalltrees.png;smalltrees;]"
 .. "tooltip[smalltrees;Small Tree]"
 .. "image_button_exit[1,0.5;1,1;normaltrees.png;normaltrees;]"
 .. "tooltip[normaltrees;Tree]"
 .. "image_button_exit[2,0.5;1,1;bigtrees.png;bigtrees;]"
 .. "tooltip[bigtrees;Big Tree]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- letters page
	if page == "mathmenu" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;0.png;math0;]"
 .. "tooltip[math0;0]"

 .. "image_button_exit[1,0.5;1,1;1.png;math1;]"
 .. "tooltip[math1;1]"

 .. "image_button_exit[2,0.5;1,1;2.png;math2;]"
 .. "tooltip[math2;2]"

 .. "image_button_exit[3,0.5;1,1;3.png;math3;]"
 .. "tooltip[math3;3]"

 .. "image_button_exit[4,0.5;1,1;4.png;math4;]"
 .. "tooltip[math4;4]"

 .. "image_button_exit[5,0.5;1,1;5.png;math5;]"
 .. "tooltip[math5;5]"

 .. "image_button_exit[6,0.5;1,1;6.png;math6;]"
 .. "tooltip[math6;6]"

 .. "image_button_exit[7,0.5;1,1;7.png;math7;]"
 .. "tooltip[math7;7]"

 .. "image_button_exit[0,2.5;1,1;8.png;math8;]"
 .. "tooltip[math8;8]"

 .. "image_button_exit[1,2.5;1,1;9.png;math9;]"
 .. "tooltip[math9;9]"

 .. "image_button_exit[2,2.5;1,1;egale.png;mathegale;]"
 .. "tooltip[mathegale;Equal to]"

 .. "image_button_exit[3,2.5;1,1;inferieure.png;mathinferieure;]"
 .. "tooltip[mathinferieure;Less than]"

 .. "image_button_exit[4,2.5;1,1;superieure.png;mathsuperieure;]"
 .. "tooltip[mathsuperieure;Greater than]"

 .. "image_button_exit[5,2.5;1,1;diviser.png;mathdiviser;]"
 .. "tooltip[mathdiviser;Divide]"

 .. "image_button_exit[6,2.5;1,1;plus.png;mathplus;]"
 .. "tooltip[mathplus;Plus]"

 .. "image_button_exit[7,2.5;1,1;moins.png;mathmoins;]"
 .. "tooltip[mathmoins;Minus]"

 .. "image_button_exit[0,4.5;1,1;multiplier.png;mathmultiplier;]"
 .. "tooltip[mathmultiplier;Multiply]"

 .. "image_button_exit[1,4.5;1,1;virgule.png;mathvirgule;]"
 .. "tooltip[mathvirgule;Comma]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- letters page
	if page == "lettermenu" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;a.png;lettera;]"
 .. "tooltip[lettera;A]"

 .. "image_button_exit[1,0.5;1,1;b.png;letterb;]"
 .. "tooltip[letterb;B]"

 .. "image_button_exit[2,0.5;1,1;c.png;letterc;]"
 .. "tooltip[letterc;C]"

 .. "image_button_exit[3,0.5;1,1;d.png;letterd;]"
 .. "tooltip[letterd;D]"

 .. "image_button_exit[4,0.5;1,1;e.png;lettere;]"
 .. "tooltip[lettere;E]"

 .. "image_button_exit[5,0.5;1,1;f.png;letterf;]"
 .. "tooltip[letterf;F]"

 .. "image_button_exit[6,0.5;1,1;g.png;letterg;]"
 .. "tooltip[letterg;G]"

 .. "image_button_exit[7,0.5;1,1;h.png;letterh;]"
 .. "tooltip[letterh;H]"

 .. "image_button_exit[0,2.5;1,1;i.png;letteri;]"
 .. "tooltip[letteri;I]"

 .. "image_button_exit[1,2.5;1,1;j.png;letterj;]"
 .. "tooltip[letterj;J]"

 .. "image_button_exit[2,2.5;1,1;k.png;letterk;]"
 .. "tooltip[letterk;K]"

 .. "image_button_exit[3,2.5;1,1;l.png;letterl;]"
 .. "tooltip[letterl;L]"

 .. "image_button_exit[4,2.5;1,1;m.png;letterm;]"
 .. "tooltip[letterm;M]"

 .. "image_button_exit[5,2.5;1,1;n.png;lettern;]"
 .. "tooltip[lettern;N]"

 .. "image_button_exit[6,2.5;1,1;o.png;lettero;]"
 .. "tooltip[lettero;O]"

 .. "image_button_exit[7,2.5;1,1;p.png;letterp;]"
 .. "tooltip[letterp;P]"

 .. "image_button_exit[0,4.5;1,1;q.png;letterq;]"
 .. "tooltip[letterq;Q]"

 .. "image_button_exit[1,4.5;1,1;r.png;letterr;]"
 .. "tooltip[letterr;R]"

 .. "image_button_exit[2,4.5;1,1;s.png;letters;]"
 .. "tooltip[letters;S]"

 .. "image_button_exit[3,4.5;1,1;t.png;lettert;]"
 .. "tooltip[lettert;T]"

 .. "image_button_exit[4,4.5;1,1;u.png;letteru;]"
 .. "tooltip[letteru;U]"

 .. "image_button_exit[5,4.5;1,1;v.png;letterv;]"
 .. "tooltip[letterv;V]"

 .. "image_button_exit[6,4.5;1,1;w.png;letterw;]"
 .. "tooltip[letterw;W]"

 .. "image_button[7,4.5;1,1;droite.png;lettermenu2;]"
 .. "tooltip[lettermenu2;Letters Page 2]"

 .. "image_button[0,6.5;1,1;gauche.png;main;]"
 .. "tooltip[main;Back to Menu]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- letters page 2

	if page == "lettermenu2" then

		local inv = player:get_inventory() or nil

		if not inv then
			print ("NO INVENTORY FOUND")
			return
		end

		 formspec = formspec

 .. "image_button_exit[0,0.5;1,1;x.png;letterx;]"
 .. "tooltip[letterx;X]"

 .. "image_button_exit[1,0.5;1,1;y.png;lettery;]"
 .. "tooltip[lettery;Y]"

 .. "image_button_exit[2,0.5;1,1;z.png;letterz;]"
 .. "tooltip[letterz;Z]"

 .. "image_button[0,6.5;1,1;gauche.png;lettermenu;]"
 .. "tooltip[lettermenu;Letters Page 1]"

 .. "image_button_exit[1,6.5;1,1;rotate.png;rotate;]"
 .. "tooltip[rotate;Rotate]"

 .. "image_button_exit[2,6.5;1,1;nones.png;none;]"
 .. "tooltip[none;None]"

.. ""

	end

	-- main page
	if page == "main" then
		local player_name = player:get_player_name()
		inventory_plus.buttons[player_name] = inventory_plus.buttons[player_name] or {}

		formspec = formspec
			.. "box[0.25,0.25;7.5,0.95;#243449]"
			.. "box[0.25,0.25;0.12,0.95;#00BCD4]"
			.. "label[0.58,0.34;" .. minetest.formspec_escape(S("BlockColor")) .. "]"
			.. "label[0.58,0.72;"
			.. minetest.formspec_escape(S("Choose a collection to fill your inventory")) .. "]"
			.. "box[5.72,0.58;0.18,0.18;#FFFFFF]"
			.. "box[5.97,0.58;0.18,0.18;#171717]"
			.. "box[6.22,0.58;0.18,0.18;#E53935]"
			.. "box[6.47,0.58;0.18,0.18;#FB8C00]"
			.. "box[6.72,0.58;0.18,0.18;#FDD835]"
			.. "box[6.97,0.58;0.18,0.18;#E91E63]"
			.. "box[7.22,0.58;0.18,0.18;#43A047]"
			.. "box[7.47,0.58;0.18,0.18;#1E88E5]"

		local cards = {
			{ name = "character_creator", label = S("Character"),
				icon = "bc_ui_character.png", color = "#6A1B9A" },
			{ name = "vehicules", label = S("Vehicles"),
				icon = "bc_ui_vehicules.png", color = "#C62828" },
			{ name = "trees", label = S("Trees"), icon = "bc_ui_trees.png", color = "#2E7D32" },
			{ name = "animals", label = S("Animals"),
				icon = "bc_ui_animals.png", color = "#0277BD" },
			{ name = "nodes", label = S("Build"), icon = "bc_ui_nodes.png", color = "#8D6E00" },
			{ name = "furnitures", label = S("Decorations"),
				icon = "bc_ui_furnitures.png", color = "#BF360C" },
			{ name = "lettermenu", label = S("Letters"),
				icon = "bc_ui_lettermenu.png", color = "#AD1457" },
			{ name = "mathmenu", label = S("Maths"),
				icon = "bc_ui_mathmenu.png", color = "#00838F" },
		}
		if type(inventory_plus.open_city_menu) == "function" then
			cards[#cards + 1] = {
				name = "village", label = S("Village"),
				icon = "bc_ui_village.png", color = "#558B2F",
			}
		end

		for index, card in ipairs(cards) do
			local column = (index - 1) % 3
			local row = math.floor((index - 1) / 3)
			local x = 0.25 + column * 2.58
			local y = 1.38 + row * 1.62
			local field = minetest.formspec_escape(card.name)
			local label = minetest.formspec_escape(card.label)

			formspec = formspec
				.. "box[" .. x .. "," .. y .. ";2.4,1.45;" .. card.color .. "]"
				.. "style[" .. field .. ";bgcolor=#00000000;border=false]"
				.. "image_button[" .. (x + 0.8) .. "," .. (y + 0.06)
				.. ";0.8,0.8;" .. card.icon .. ";" .. field .. ";]"
				.. "hypertext[" .. x .. "," .. (y + 0.93)
				.. ";2.4,0.4;" .. field .. "_label;"
				.. "<global color=\"#F5F7FA\" halign=\"center\" valign=\"middle\">"
				.. "<center>" .. label .. "</center></global>]"
				.. "tooltip[" .. field .. ";" .. label .. "]"
		end

		if type(player.set_camera) == "function" then
			local camera_mode = player:get_attribute("blockcolor:camera_mode")
			local camera_label = camera_mode == "third"
				and S("Third person") or S("First person")
			formspec = formspec
				.. "button[0.35,6.45;3.2,0.62;camera_toggle;"
				.. minetest.formspec_escape(camera_label) .. "]"
		end
		formspec = formspec
			.. "style[quit;bgcolor=#243449;textcolor=#F5F7FA;border=false]"
			.. "button_exit[4.45,6.45;3.2,0.62;quit;"
			.. minetest.formspec_escape(S("Back to game")) .. "]"
	end

	return formspec
end

-- register_on_joinplayer
minetest.register_on_joinplayer(function(player)
	local camera_mode = player:get_attribute("blockcolor:camera_mode")
	if type(player.set_camera) == "function"
			and (camera_mode == "first" or camera_mode == "third") then
		player:set_camera({mode = camera_mode})
	end

	minetest.after(1, function()

		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, inventory_plus.default))
	end)
end)

-- register_on_player_receive_fields
minetest.register_on_player_receive_fields(function(player, formname, fields)

	-- main

	if fields.main then

		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "main"))

		return
	end

	if fields.village and type(inventory_plus.open_city_menu) == "function" then
		inventory_plus.open_city_menu(player)
		return
	end

	if fields.camera_toggle and type(player.set_camera) == "function" then
		local current = player:get_attribute("blockcolor:camera_mode")
		local next_mode = current == "third" and "first" or "third"
		player:set_camera({mode = next_mode})
		player:set_attribute("blockcolor:camera_mode", next_mode)
		inventory_plus.set_inventory_formspec(player,
			inventory_plus.get_formspec(player, "main"))
		return
	end

	for _, page in ipairs({
		"nodes", "nodes2", "nodes3",
		"furnitures", "furnitures2", "furnitures3",
		"vehicules", "trees", "animals",
		"lettermenu", "lettermenu2", "lettermenu3",
		"mathmenu", "mathmenu2",
	}) do
		if fields[page] then
			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, page))
			return
		end
	end


	-- creative
	if fields.creative_prev
	or fields.creative_next then

		minetest.after(0.1, function()

			inventory_plus.set_inventory_formspec(player,
				inventory_plus.get_formspec(player, "creative"))
		end)

		return
	end
end)
