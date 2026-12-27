local Vault = require("../src/server/Vault")
local now = 100
local record, users
local broken = false
local pauseWrite = false
local store = {}
function store:UpdateAsync(key, callback)
	assert(key == "User_23")
	if broken then
		error("temporary failure")
	end
	local new, ids = callback(record)
	if new then
		if pauseWrite then
			coroutine.yield()
		end
		record, users = new, ids
		return new
	end
	return nil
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

-- A payout while the autosave is in flight belongs in the final write.
record = nil
assert(first:load() == "ok")
pauseWrite = true
local autosave = coroutine.create(function()
	assert(first:save(data, false) == "ok")
end)
assert(coroutine.resume(autosave))
data.cash += 105
pauseWrite = false
assert(coroutine.resume(autosave))
assert(record.profile.cash == 28)

-- The store stays down past the usual four attempts, then recovers.
broken = true
local offline = 0
local function waitForRecovery(seconds)
	now += seconds
	offline += seconds
	broken = offline < 10
end
assert(first:release(data, waitForRecovery) == "ok")
status, saved = second:load()
assert(status == "ok" and saved.cash == 133 and saved.owned.shop)

-- A stale final write must stop if another server takes over during the outage.
now = record.expiry - 1
broken = true
local function takeover(seconds)
	now += seconds
	broken = false
	assert(first:load() == "ok")
end
assert(second:release({ version = 1, cash = 0 }, takeover) == "lost")
assert(record.profile.cash == 133 and record.owner == "A")

-- A prolonged outage cannot retain a disconnected player indefinitely.
broken = true
local start = now
assert(first:release(data, function(seconds)
	now += seconds
	assert(now <= start + 240)
end) == "error")
assert(now == start + 240)
print("PASS  Save ownership, late payouts, disconnect recovery, expiry, schema and deletion")
