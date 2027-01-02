-- Persistence of Blockcolor Social: one serialized table in the mod storage,
-- saved a moment after the last change and when the server stops.
local store = {}

local storage = minetest.get_mod_storage and minetest.get_mod_storage()
local db
local listeners = {}
local pending = false

local function fresh()
	return {version = 1, next_id = 1, accounts = {}, blogs = {}, feed = {}}
end

function store.db()
	if not db then
		local raw = storage and storage:get_string("db") or ""
		db = raw ~= "" and minetest.deserialize(raw) or nil
		if type(db) ~= "table" then db = fresh() end
		for key, value in pairs(fresh()) do
			if db[key] == nil then db[key] = value end
		end
	end
	return db
end

function store.flush()
	pending = false
	if storage and db then storage:set_string("db", minetest.serialize(db)) end
end

-- Calls fn(blog_name) after each change; the name is nil for changes to the feed only.
function store.subscribe(fn)
	listeners[#listeners + 1] = fn
end

-- To be called after every change. `blog` is the owner of the changed blog.
function store.touch(blog)
	if not pending then
		pending = true
		if minetest.after then minetest.after(2, store.flush) end
	end
	for _, fn in ipairs(listeners) do fn(blog) end
end

function store.next_id()
	local data = store.db()
	data.next_id = data.next_id + 1
	return data.next_id - 1
end

-- For tests: forget the loaded data.
function store.reset()
	db, pending = nil, false
end

if minetest.register_on_shutdown then
	minetest.register_on_shutdown(store.flush)
end

return store
