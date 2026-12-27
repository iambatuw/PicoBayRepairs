local Workshop = require("../src/server/Workshop")
local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local Vault = require("../src/server/Vault")
local Stock = require("../src/shared/NightStock")
local sim = Workshop.new(Catalog, Repairs)
local p = sim.data

local function send(verb, key, ticket)
	return sim:act(100, verb, key, ticket or (if p.job then p.job.id else 0), p.index)
end

local function resume()
	local record
	local store = {}
	function store:UpdateAsync(_, update)
		record = update(record)
		return record
	end
	local vault = Vault.new(store, 1, "session")
	assert(vault:load() == "ok")
	assert(vault:save(p, true) == "ok")
	local status, saved = vault:load()
	assert(status == "ok" and saved ~= p)
	sim = Workshop.new(Catalog, Repairs, saved)
	p = sim.data
end

-- Loading old profiles must initialize an empty collection without unlocking anything.
p.nightBugs = nil
resume()
assert(not next(p.nightBugs))
assert(not send("nightBuy", "unknown"))
assert(not send("nightBuy", nil))
assert(not send("nightStamp", "crab"))
assert(#Stock.order == 3)
for _, key in ipairs(Stock.order) do
	local price = Stock.items[key].price
	p.cash = price - 1
	assert(not send("nightBuy", key))
	assert(p.cash == price - 1)
	p.cash += 1
	assert(not send("nightBuy", key, 42))
	local ok, event = send("nightBuy", key)
	assert(ok and event == "nightBuy" and p.cash == 0)
	p.cash = price
	resume()
	assert(p.nightBugs[key])
	assert(not send("nightBuy", key) and p.cash == price)
	assert(send("post"))
	assert(not send("nightStamp", key))
	-- The progression suite covers physical repair. Exercise the fixed ticket boundary here.
	p.phase, p.due = "fixed", nil
	local job = p.job
	assert(not send("nightBuy", "squid"))
	assert(not send("nightStamp", key, job.id - 1))
	if key == "crab" then
		assert(not send("nightStamp", "moth"))
	end
	job.resale = true
	assert(not send("nightStamp", key))
	job.resale, job.warranty = nil, true
	assert(not send("nightStamp", key))
	job.warranty, job.fit = nil, 1
	assert(not send("nightStamp", key))
	job.fit = nil
	local expected = Catalog.reward(p)
	local stamped, result = send("nightStamp", key)
	assert(stamped and result == "nightStamp" and job.bug == key)
	assert(not send("nightStamp", key))
	assert(not send("nightStamp", "crab"))
	assert(send("ready"))
	resume()
	assert(p.job.bug == key and p.cash == price)
	assert(sim:advance(110))
	assert(Catalog.message(p.job, true) == Stock.items[key].reaction)
	assert(send("pay"))
	assert(p.cash == price + expected.total and p.receipt.xp == expected.xp)
	assert(send("next"))
end
for _, key in ipairs(Stock.order) do
	assert(p.nightBugs[key])
end
assert(send("post"))
assert(p.job.bug == nil)
p.phase, p.due = "fixed", nil
assert(send("nightStamp", "crab"))
print("PASS  Black Market purchases, permanent stamps, eligible tickets and pickup reactions")
