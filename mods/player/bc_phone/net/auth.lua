-- Sign-in to Blockcolor Social.
-- On a server, the player's game password is checked with the engine (SRP entry
-- of the auth handler). In single player, or for an account without password,
-- the game has none: the player creates a local profile with a pseudo and a
-- password or a PIN, stored as an SRP entry too, never in clear.
local bbcode, store = ...

local auth = {}

local MAX_FAILS, LOCK_SECONDS, IDLE_SECONDS = 5, 60, 1800
local sessions, fails = {}, {}

local function now()
	return os.time()
end

local function native_entry(name)
	local handler = minetest.get_auth_handler and minetest.get_auth_handler()
	local found = handler and handler.get_auth and handler.get_auth(name)
	return found and found.password or ""
end

local function solo()
	return minetest.is_singleplayer and minetest.is_singleplayer() or false
end

-- "native": the game password is used; "local": a Blockcolor OS profile.
function auth.mode(name)
	if solo() then return "local" end
	return native_entry(name) ~= "" and "native" or "local"
end

function auth.has_profile(name)
	return store.db().accounts[name] ~= nil
end

-- The name shown on the network: the pseudo of a local profile, else the player's.
function auth.handle(name)
	if auth.mode(name) == "native" then return name end
	local account = store.db().accounts[name]
	return account and account.alias or nil
end

-- Returns true, or nil and a reason: "pseudo", "taken", "secret".
function auth.check_new(name, alias, secret)
	if not bbcode.valid_name(alias) or #alias < 3 or #alias > 20 then return nil, "pseudo" end
	local lower = alias:lower()
	for owner, account in pairs(store.db().accounts) do
		if owner ~= name and account.alias:lower() == lower then return nil, "taken" end
	end
	for handle, blog in pairs(store.db().blogs) do
		if blog.owner ~= name and handle:lower() == lower then return nil, "taken" end
	end
	-- A local pseudo must not pass for the name of a real account.
	if lower ~= name:lower() and not solo() and native_entry(alias) ~= "" then
		return nil, "taken"
	end
	secret = secret or ""
	local pin = secret:match("^%d+$") and #secret >= 4 and #secret <= 8
	if not pin and (#secret < 6 or #secret > 64) then return nil, "secret" end
	return true
end

function auth.register(name, alias, secret)
	if auth.mode(name) ~= "local" or auth.has_profile(name) then return nil, "exists" end
	local ok, reason = auth.check_new(name, alias, secret)
	if not ok then return nil, reason end
	store.db().accounts[name] = {
		alias = alias,
		entry = minetest.get_password_hash(name, secret),
		pin = secret:match("^%d+$") ~= nil,
		created = now(),
	}
	store.touch()
	return auth.login(name, secret)
end

-- True when signed in, else nil and "locked", "wrong" or "profile".
function auth.login(name, secret)
	local failed = fails[name]
	if failed and failed.locked and failed.locked > now() then return nil, "locked" end
	local entry
	if auth.mode(name) == "native" then
		entry = native_entry(name)
	else
		local account = store.db().accounts[name]
		if not account then return nil, "profile" end
		entry = account.entry
	end
	if secret and secret ~= "" and minetest.check_password_entry(name, entry, secret) then
		fails[name] = nil
		sessions[name] = {handle = auth.handle(name), expires = now() + IDLE_SECONDS}
		return true
	end
	failed = failed or {count = 0}
	failed.count = failed.count + 1
	if failed.count >= MAX_FAILS then
		failed.count, failed.locked = 0, now() + LOCK_SECONDS
	end
	fails[name] = failed
	return nil, "wrong"
end

function auth.locked(name)
	local failed = fails[name]
	return failed and failed.locked and failed.locked > now() or false
end

-- The network name of a signed-in player; the session is renewed by use.
function auth.session(name)
	local session = sessions[name]
	if not session then return nil end
	if session.expires < now() then
		sessions[name] = nil
		return nil
	end
	session.expires = now() + IDLE_SECONDS
	return session.handle
end

function auth.logout(name)
	sessions[name] = nil
end

if minetest.register_on_leaveplayer then
	minetest.register_on_leaveplayer(function(player)
		local name = player:get_player_name()
		sessions[name], fails[name] = nil, nil
	end)
end

return auth
