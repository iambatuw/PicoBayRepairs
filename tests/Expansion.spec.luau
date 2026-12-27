-- Exercise expansion intents through the same server entry points as a live session.
local Workshop = require("../src/server/Workshop")
local Vault = require("../src/server/Vault")
local Catalog = require("../src/shared/Catalog")
local Bugs = require("../src/shared/BugBox")
local Repairs = require("../src/shared/Repairs")

local function first()
	return 1
end
local sim = Workshop.new(Catalog, Repairs, nil, first)
local p = sim.data
local now = 500

local function resume()
	local record
	local store = {}
	function store:UpdateAsync(_, update)
		record = update(record)
		return record
	end
	local vault = Vault.new(store, 1, "before")
	assert(vault:load() == "ok")
	assert(vault:save(p, true) == "ok")
	local status, saved = Vault.new(store, 1, "after"):load()
	assert(status == "ok" and saved ~= p)
	sim = Workshop.new(Catalog, Repairs, saved, first)
	p = sim.data
end

local function send(verb, key, seconds)
	now += 0.125
	return sim:act(now, verb, key, if p.job then p.job.id else 0, p.index, seconds)
end

local function act(verb, key, seconds)
	assert(send(verb, key, seconds), verb .. " " .. tostring(key))
end

local function buy(key, price)
	local cash = p.cash
	act("buy", key)
	assert(not send("buy", key))
	assert(p.owned[key] and p.cash == cash - price and p.cash >= 0)
end

local function visit(delay)
	assert(p.due == now + delay)
	now = p.due
	assert(sim:advance(now))
end

local function repair(staff)
	for index, step in sim.steps do
		assert(p.index == index)
		if step.kind == "screw" or step.kind == "unscrew" then
			assert(Repairs.count(step, p.progress) == (if staff then 2 else 0))
		end
		local duration = step.seconds
		if step.kind == "seal" or step.kind == "install" then
			duration *= if p.owned.master then 0.52 elseif p.owned.precision then 0.76 else 1
			assert(Repairs.duration(step, p.owned) == duration)
		end
		for _, id in step.ids do
			if p.index ~= index then
				break
			end
			if p.progress[id] == 1 then
				continue
			end
			if Repairs.isIron(step) then
				act("down", id)
				now += 0.625
				act("up", id)
			elseif duration then
				local remaining = duration * (1 - (p.progress[id] or 0))
				for _ = 1, math.ceil(remaining / 0.125) do
					act("work", id, 0.125)
				end
			else
				act("tap", id)
			end
		end
		assert(p.index == index + 1, step.title)
	end
	assert(p.phase == "fixed")
end

-- Keep expected bonuses independent of Catalog.reward and Catalog.atShop.
local function customer(staff)
	local cash, xp, jobs, serial = p.cash, p.xp, p.jobs, p.serial
	act("post")
	local job = p.job
	assert(job.id == serial + 1 and not job.resale)
	assert(
		job.material
			== (if p.owned.master then "master" elseif p.owned.precision then "precision" else "standard")
	)
	assert(not sim:act(now, "travel", if staff then "home" else "shop", job.id))
	visit(if staff then 3 else 5)
	act("take")
	for _, id in p.job.probes do
		act("measure", id)
	end
	act("diagnose", p.job.fault)
	act("supply", "original")
	repair(staff)
	assert(not send("sell"))
	act("ready")
	if p.owned.report then
		assert(p.lastReport ~= job and p.lastReport.id == job.id and p.lastReport.device == job.device)
		assert(#Catalog.checklist[p.lastReport.fault] == 3)
	else
		assert(not p.lastReport)
	end
	visit(if staff then 2 else 3)
	act("pay")
	local r = p.receipt
	assert(r.cases == 0 and r.sales == (if staff then 18 else 0))
	assert(r.report == (if p.owned.report then 14 else 0))
	assert(r.material == (if p.owned.master then 48 elseif p.owned.precision then 22 else 0))
	local extra = if p.owned.master then 20 elseif p.owned.precision then 10 else 0
	assert(p.xp == xp + job.xp + extra + (if staff then 20 else 0))
	assert(p.cash == cash + job.quote + 10 + r.material + r.report + r.cases + r.sales)
	assert(p.jobs == jobs + 1)
	act("next")
end

local function puzzle(key, moves, payout, experience)
	local cash, xp, claims = p.cash, p.xp, p.claims
	act("sample", key)
	assert(not send("sample", key))
	assert(not send("eject", tostring(p.lab.id - 1)))
	local initial = p.lab.board
	assert(initial > 0 and initial < 512)
	-- The deterministic draw selects cells 1..moves. A corner toggles only 1, 2, 4.
	local stale = Bugs.code(p.lab, 1)
	act("tile", stale)
	assert(p.lab.board == bit32.bxor(initial, 11))
	assert(not send("tile", stale) and not send("tile", Bugs.code(p.lab, 10)))
	assert(not send("tile", "garbage1") and not send("tile", Bugs.code(p.lab, 0)))
	resume()
	assert(p.lab.turns == 1 and p.lab.board == bit32.bxor(initial, 11))
	for tile = 2, moves do
		assert(Bugs.hint(p.lab) == tile)
		act("tile", Bugs.code(p.lab, tile))
	end
	assert(not p.lab and p.result.turns == moves and not send("tile", stale))
	assert(p.result.cash == payout and p.result.xp == experience)
	assert(p.cash == cash + payout and p.xp == xp + experience)
	assert(p.claims == claims + (if payout > 0 then 1 else 0))
end

assert(not send("buy", "bugbox") and not send("sample", "mite"))
assert(not send("source", "0/1") and not send("travel", "shop"))
customer()
buy("bugbox", 45)
assert(not send("sample", "unknown"))
act("sample", "jelly")
local discarded = Bugs.code(p.lab, 1)
act("eject", tostring(p.lab.id))
assert(not p.lab and p.claims == 0)
act("sample", "mite")
assert(not send("tile", discarded))
act("eject", tostring(p.lab.id))
puzzle("mite", 2, 30, 14)
puzzle("jelly", 5, 0, 0)
customer()
puzzle("gull", 3, 45, 18)
buy("report", 135)
assert(not send("buy", "exchange"))
customer()
puzzle("jelly", 5, 65, 24)
assert(p.claims == p.jobs)
buy("exchange", 110)
local short = table.clone(p)
short.cash = 49
local broke = Workshop.new(Catalog, Repairs, short)
assert(not broke:act(now, "source", "0/1") and short.cash == 49 and not short.job)
assert(not send("buy", "precision") and not send("buy", "master"))
customer()
customer()
buy("precision", 240)
assert(not send("buy", "master"))

-- The ferry offers are stable until a sale. Only one can be in progress.
local lots = {}
for slot = 1, 3 do
	local lot = Catalog.lot(p, slot)
	assert(lot.lot == "0/" .. slot and lot.cost == 25 + 25 * slot)
	assert(lot.quote == lot.cost + Catalog.faults[lot.fault].fee + 15 * slot)
	lots[slot] = lot
end
for _, invalid in { false, 2, {}, "0/0", "0/4", "0/1/1", "1/2", string.rep("a", 25) } do
	assert(not send("source", invalid) and not send("tile", invalid))
end
local cash, xp, jobs, serial = p.cash, p.xp, p.jobs, p.serial
local lot = lots[3]
local previousReport = p.lastReport.id
local prior = p.records[lot.device] or 0
act("source", lot.lot)
assert(p.phase == "repair" and p.job.resale and p.job.id == serial + 1)
assert(not send("source", lots[1].lot) and not send("sell") and not send("buy", "master"))
act("work", "h1", 0.125)
resume()
assert(p.progress.h1 > 0 and p.progress.h1 < 1 and p.cash == cash - lot.cost)
assert(p.job.device == lot.device and p.job.material == "precision")
repair(false)
assert(not send("pay") and not send("ready") and not sim:act(now, "sell", nil, serial))
resume()
act("sell")
resume()
assert(not send("sell") and not send("pay") and p.phase == "receipt")
assert(p.flips == 1 and p.jobs == jobs and p.records[lot.device] == prior + 1)
assert(p.cash == cash - lot.cost + lot.quote + 10 + 22 and p.xp == xp + lot.xp + 10)
assert(p.receipt.report == 0 and not p.receipt.egg)
assert(p.lastReport.id == previousReport)
act("next")
for slot, old in lots do
	assert(not send("source", old.lot) and Catalog.lot(p, slot).device ~= old.device)
end
customer()
customer()
assert(not send("buy", "master"))
customer()
local missingKit = table.clone(p)
missingKit.owned = table.clone(p.owned)
missingKit.owned.precision = nil
assert(not Workshop.new(Catalog, Repairs, missingKit):act(now, "buy", "master"))
buy("master", 540)
customer()
buy("shop", 350)
assert(Catalog.atShop(p) and not send("travel", "shop"))
-- Earn the rest of the fixtures with no active staff.
for _ = 1, 4 do
	customer()
end
buy("shelves", 155)
buy("lights", 180)
buy("clerk", 235)
buy("tech", 310)
customer(true)
act("travel", "home")
resume()
assert(not Catalog.atShop(p) and not send("travel", "home") and not send("travel", "dock"))
customer(false)
act("travel", "shop")
customer(true)

-- An older profile has no device code, counters, materials or explicit commute state.
local legacy = Workshop.new(Catalog, Repairs).data
legacy.serial, legacy.records, legacy.claims, legacy.samples, legacy.flips = nil, nil, nil, nil, nil
legacy.owned.shop = true
legacy.jobs, legacy.phase, legacy.index = 4, "repair", 1
legacy.job = { id = 5, fault = "display", model = "Reef Mini", quote = 95, xp = 50, customer = 2 }
legacy.progress = { h1 = 1 }
sim = Workshop.new(Catalog, Repairs, legacy)
p = sim.data
assert(Catalog.atShop(p) and p.job.device == "xiaomi14" and p.job.material == "standard")
assert(p.serial == 5 and p.claims == 0 and p.samples == 0 and p.flips == 0)
assert(p.progress.h1 == 1 and not next(p.records))
repair(false)
act("ready")
visit(3)
act("pay")
assert(p.cash == 105 and p.records.xiaomi14 == 1)
act("next")
act("post")
assert(p.job.id == 6)
for i, device in Catalog.devices.order do
	assert(Catalog.job(i - 1).device == device)
	assert(Catalog.lot({ flips = i - 1 }, 1).device == device)
end
print("PASS  Bug Box contracts, ferry sales, reports, kits, commuting, saved tickets and legacy migration")
