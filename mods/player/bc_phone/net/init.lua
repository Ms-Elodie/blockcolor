-- Blockcolor Social: the offline "internet" of the game (accounts, blogs, feed,
-- BBCode and static HTML pages). Everything is kept in the mod storage.
-- Loaded once by the browser: `loadfile(".../net/init.lua")(services_list)`.
local list = ...
local path = minetest.get_modpath("bc_phone") .. "/net/"

local net = {}
net.bbcode = assert(loadfile(path .. "bbcode.lua"))()
net.store = assert(loadfile(path .. "store.lua"))()
net.auth = assert(loadfile(path .. "auth.lua"))(net.bbcode, net.store)
net.content = assert(loadfile(path .. "content.lua"))(net.store, net.bbcode)
net.export = assert(loadfile(path .. "export.lua"))(net.store, net.bbcode, net.content)
net.export.setup(list)

return net
