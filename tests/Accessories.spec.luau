local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local Workshop = require("../src/server/Workshop")
local Vault = require("../src/server/Vault")

local sim = Workshop.new(Catalog, Repairs)
local p = sim.data
local function send(verb, key, ticket)
	return sim:act(100, verb, key, ticket or (if p.job then p.job.id else 0), p.index)
end

local function act(verb, key)
	local ok, event = send(verb, key)
	assert(ok and event == verb, verb)
end

local function resume()
	local record
	local store = {}
	function store:UpdateAsync(_, update)
		record = update(record)
		return record
	end
	local old = Vault.new(store, 1, "A")
	assert(old:load() == "ok")
	assert(old:save(p, true) == "ok")
	local status, saved = Vault.new(store, 1, "B"):load()
	assert(status == "ok")
	sim = Workshop.new(Catalog, Repairs, saved)
	p = sim.data
end

-- Use the real ticket issuer. The progression suite plays the full repair steps.
local function fixed(request)
	act("post")
	assert(p.job.request == request and not send("order", "case") and not send("fit", request))
	sim:enter(#sim.steps + 1, 100)
	assert(p.phase == "fixed")
end

local function collect(price)
	local cash = p.cash
	act("ready")
	assert(not send("fit", p.job.request) and not send("order", "case"))
	assert(sim:advance(104))
	act("pay")
	assert(p.receipt.cases == price and p.cash == cash + p.job.quote + 10 + price)
	assert(not send("pay"))
	act("next")
end

p.jobs, p.cash, p.xp, p.owned.shop = 7, 2000, 700, true
assert(not send("order", "case"))
fixed(nil)
collect(0)
local start = p.cash
act("buy", "shelves")
assert(p.cash == start - 155 and not send("buy", "shelves"))
assert(p.stock.case == 1 and p.stock.glass == 1 and p.stock.privacy == 1)
local legacy = table.clone(p)
legacy.stock = nil
legacy = Workshop.new(Catalog, Repairs, legacy).data
assert(legacy.stock.case == 1 and legacy.stock.glass == 1 and legacy.stock.privacy == 1)
legacy.stock.case = 0
assert(Workshop.new(Catalog, Repairs, legacy).data.stock.case == 0)

for _, entry in ipairs({ { "case", 12, 36 }, { "glass", 8, 26 }, { "privacy", 18, 52 } }) do
	local key, cost, price = entry[1], entry[2], entry[3]
	fixed(key)
	local cash, stale = p.cash, p.job.id - 1
	assert(not send("order", key, stale) and not send("fit", key, stale))
	assert(not send("fit", if key == "glass" then "case" else "glass"))
	assert(not send("press", "1") and not send("fit", nil))
	act("fit", key)
	assert(p.stock[key] == 0 and p.job.fit == 0 and p.cash == cash)
	resume()
	assert(p.stock[key] == 0 and p.job.fit == 0 and not send("ready"))
	act("order", key)
	assert(p.stock[key] == 1 and p.cash == cash - cost and not send("fit", key))
	for i = 1, 4 do
		assert(not send("ready") and not send("press", tostring(i + 1)))
		assert(not send("press", tostring(i), stale))
		act("press", tostring(i))
		assert(not send("press", tostring(i)) and p.job.fit == i)
		resume()
		assert(p.job.fit == i and p.job.request == key and p.stock[key] == 1)
		assert(not send("fit", key) and not send("press", tostring(i)))
		assert((p.job.fitted == true) == (i == 4))
	end
	assert(p.job.fitted and p.stock[key] == 1 and not send("fit", key) and not send("press", "5"))
	collect(price)
end
fixed("case")
collect(0)
assert(p.stock.case == 1)
assert(not send("order", "case", p.serial), "late order for a closed ticket")
act("travel", "home")
assert(not send("order", "case"))
fixed(nil)
assert(not send("order", "case") and not send("fit", "case"))
collect(0)
act("travel", "shop")
p.owned.exchange = true
act("source", "0/1")
sim:enter(#sim.steps + 1, 100)
assert(not p.job.request and not send("fit", "case") and not send("order", "glass"))
act("sell")
assert(p.receipt.cases == 0)
act("next")
assert(not send("order", "invalid") and not send("order", nil))
p.cash = 11
assert(not send("order", "case") and p.stock.case == 1 and p.cash == 11)
p.cash = 200
for _ = 2, 12 do
	act("order", "case")
end
assert(not send("order", "case") and p.stock.case == 12 and p.cash == 68)
p.stock.privacy = 0
fixed("privacy")
assert(not send("fit", "privacy"))
act("order", "privacy")
act("fit", "privacy")
assert(p.stock.privacy == 0 and p.cash == 50)
-- A report and an in-progress ticket are independent across saves and handoff.
p.owned.report = true
for i = 1, 4 do
	act("press", tostring(i))
end
act("ready")
local ticket = p.job.id
resume()
assert(p.phase == "returning" and p.job ~= p.lastReport)
assert(p.lastReport.id == ticket and p.lastReport.fitted and p.lastReport.request == "privacy")
assert(not send("order", "privacy") and not send("fit", "privacy") and not send("ready"))
assert(sim:advance(104))
resume()
assert(p.phase == "pickup" and p.job.fit == 4)
local cash = p.cash
act("pay")
local paid = p.cash
assert(paid == cash + p.job.quote + 10 + 52 + 14)
resume()
assert(p.phase == "receipt" and p.receipt.cases == 52 and p.receipt.report == 14)
assert(not send("pay") and not send("press", "4") and not send("fit", "privacy"))
assert(p.cash == paid and p.stock.privacy == 0)
act("next")
resume()
assert(not p.job and p.lastReport.id == ticket and p.lastReport.fit == 4)

-- A legacy receipt already includes the old automatic case sale. Do not reprice
-- it, grant a second payout, or turn that historical charge into a new fitting.
fixed("case")
act("ready")
assert(sim:advance(104))
act("pay")
p.stock, p.job.request, p.lastReport.request = nil, nil, nil
p.receipt.cases = 24
p.receipt.total += 24
p.cash += 24
local original = p.cash
resume()
assert(p.phase == "receipt" and p.receipt.cases == 24 and not p.job.fitted)
assert(p.stock.case == 1 and not send("pay") and not send("fit", "case"))
act("next")
assert(p.cash == original and not p.lastReport.fitted)
print("PASS  Stock, fitting at 0–4 presses, reports, receipts, retries and legacy saves")
