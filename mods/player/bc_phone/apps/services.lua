-- The web sites of the public services, shown by the browser.
local ui = ...
local S = minetest.get_translator("bc_phone")

local services = {}

-- {key, name, what the people working there do}
local list = {
	{"police", S("Police station"), S("Police officers protect the village. They patrol"
		.. " in their car, watch the road and help anyone who is lost or in danger.")},
	{"hospital", S("Hospital"), S("Doctors and nurses look after the sick and the"
		.. " hurt. The ambulance brings them here quickly, day and night.")},
	{"fire", S("Fire station"), S("Firefighters put out fires and rescue people and"
		.. " animals. Their truck and equipment are always ready to leave.")},
	{"taxi", S("Taxi company"), S("Taxi drivers take you wherever you want in the"
		.. " village, safely and following the rules of the road.")},
	{"post", S("Post office"), S("Postal workers sort the letters and parcels, then"
		.. " deliver them to every home.")},
	{"school", S("School"), S("Teachers help the children learn to read, write,"
		.. " count and live together.")},
	{"library", S("Library"), S("The librarian lends books, helps you find"
		.. " information and keeps a quiet place to read.")},
	{"cityhall", S("City hall"), S("The mayor and the staff look after the village:"
		.. " registers, works and celebrations.")},
	{"market", S("Market"), S("Shopkeepers sell fresh food and everyday things to"
		.. " the people of the village.")},
	{"cafe", S("Cafe"), S("The cafe serves drinks and snacks. It is the place to"
		.. " meet friends and chat.")},
}

local by_key = {}
for _, service in ipairs(list) do by_key[service[1]] = service end

-- {key, name, description} of each service, for the static pages.
function services.entries()
	return list
end

function services.exists(key)
	return by_key[key] ~= nil
end

local function draw_index(area, wide)
	local form = ""
	local columns = 2
	local rows = math.ceil(#list / columns)
	local width = (area.width - 0.15) / columns
	local height = math.min(1, area.height / rows - 0.1)
	for index, service in ipairs(list) do
		form = form .. ui.card(area.x + (index - 1) % columns * (width + 0.15),
			area.y + math.floor((index - 1) / columns) * (height + 0.1), width, height,
			"web_service_" .. service[1], service[2], "#31455F")
	end
	return form
end

function services.draw(player, state, area, wide)
	local service = by_key[state.service]
	if not service then return draw_index(area, wide) end
	local key, name, job = service[1], service[2], service[3]
	local banner = wide and 1.2 or 2.2
	local banner_width = math.min(area.width, banner * 16 / 9)
	-- On a wide screen the head of the service sits beside the banner, to leave
	-- the height to the text.
	local banner_x = wide and area.x + 0.15 or area.x + (area.width - banner_width) / 2
	local form = ("box[%.2f,%.2f;%.2f,%.2f;#26364C]"):format(
			area.x, area.y, area.width, area.height - 1)
		.. ("image[%.2f,%.2f;%.2f,%.2f;bc_wall_service_%s.png]"):format(
			banner_x, area.y + 0.1, banner_width, banner, key)
	-- The head of the service, with their face.
	local chief = blockcolor_city and blockcolor_city.chief_of
		and blockcolor_city.chief_of(key)
	local bottom = area.y + area.height - 1.05
	if chief then
		local mesh, texture = blockcolor_city.portrait(chief)
		local x, y = area.x + 0.15, bottom - 1.2
		if wide then
			x, y = banner_x + banner_width + 0.2, area.y + 0.1
		else
			bottom = y
		end
		form = form
			.. ("model[%.2f,%.2f;1.2,1.2;web_service_face;%s;%s;0,200;false;false;0,0]")
				:format(x, y, mesh, minetest.formspec_escape(texture))
			.. ui.text({x = x + 1.3, y = y + 0.2, width = area.x + area.width - x - 1.45,
				height = 1}, "web_service_worker",
				(S("Head of the service: @1", chief.name):gsub("[\\<]", "\\%0")), player, 14)
	end
	return form
		.. ui.text({x = area.x + 0.15, y = area.y + banner + 0.15,
			width = area.width - 0.3, height = bottom - area.y - banner - 0.15},
			"web_service_page", "<style size=22 color=#FFD54F><b>" .. name
				.. "</b></style>\n" .. job, player, 14)
		.. ui.card(area.x, area.y + area.height - 0.85, area.width, 0.85,
			"web_site_services", S("All public services"), "#1565C0")
end

-- Returns true when the page must be redrawn.
function services.handle(state, fields)
	if fields.web_site_services then
		state.site, state.service = "services", nil
		return true
	end
	if state.site ~= "services" then return false end
	for _, service in ipairs(list) do
		if fields["web_service_" .. service[1]] then
			state.service = service[1]
			return true
		end
	end
	return false
end

return services
