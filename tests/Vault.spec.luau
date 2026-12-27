local Vault = require("../src/server/Vault")
local now = 100
local record, users
local broken = false
local store = {}
function store:UpdateAsync(key, callback)
	assert(key == "User_23")
	if broken then
		error("temporary failure")
	end
	local new, ids = callback(record)
	if new then
		record, users = new, ids
		return new
	end
end
local function open(id)
	return Vault.new(store, 23, id, function()
		return now
	end)
end
local first, second = open("A"), open("B")
local status, saved = first:load()
assert(status == "ok" and not saved and users[1] == 23)
local data = { cash = 28, owned = { shop = false }, version = 1 }
assert(first:save(data, false) == "ok")
data.owned.shop = true
assert(not record.profile.owned.shop, "snapshots must not change while in flight")
assert(second:load() == "busy")
now += 50
assert(first:save(data, false) == "ok")
assert(record.profile.owned.shop)
now += 400
status, saved = second:load()
assert(status == "ok" and saved.cash == 28)
assert(first:save({ cash = 0 }, true) == "lost")
assert(record.profile.cash == 28)
broken = true
assert(second:save(data, false) == "error")
broken = false
assert(second:save(data, true) == "ok" and not record.owner)
status, saved = first:load()
assert(status == "ok" and saved.owned.shop)
record = nil
assert(first:save(data, true) == "lost", "Do not recreate a deleted record")
record = { profile = { version = 2 } }
assert(first:load() == "version")
print("PASS  Save ownership, expiry, update conflicts, outages, schema and deletion")
