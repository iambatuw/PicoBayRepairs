-- Play from zero with a deterministic hatch order. No seeded money, tools or progress.
local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local Workshop = require("../src/server/Workshop")
local Vault = require("../src/server/Vault")

local function first()
	return 1
end
local sim = Workshop.new(Catalog, Repairs, nil, first)
local p = sim.data
local neighbor = Workshop.new(Catalog, Repairs)
local now = 100
local function act(verb, key, seconds)
	now += 0.1
	assert(
		sim:act(now, verb, key, if p.job then p.job.id else 0, p.index, seconds),
		verb .. " " .. tostring(key)
	)
end

local function visit(delay)
	assert(math.abs(p.due - now - delay) < 0.001)
	now = p.due
	assert(sim:advance(now))
end

local function repair(step)
	local index = p.index
	local screws = step.kind == "screw" or step.kind == "unscrew"
	assert(Repairs.count(step, p.progress) == (if screws and p.owned.tech then 2 else 0))
	for _, id in step.ids do
		if p.progress[id] == 1 then
			continue
		end
		if Repairs.isIron(step) then
			act("down", id)
			now += if p.owned.iron then 0.3 else 0.6
			act("up", id)
		elseif step.seconds then
			local faster = (screws and p.owned.driver) or (step.kind == "heat" and p.owned.heat)
			local samples = math.ceil(step.seconds * (if faster then 5 else 10))
			for _ = 1, samples do
				act("work", id, 0.1)
			end
		else
			act("tap", id)
		end
		if p.index ~= index then
			break
		end
	end
	assert(p.index == index + 1, step.title)
end

local function job(focus)
	local cash, xp, count = p.cash, p.xp, p.jobs
	act("post", focus)
	local fault = focus or Catalog.order[count + 1]
	assert(p.job.fault == fault and p.job.id == count + 1)
	visit(if p.owned.clerk then 3 else 5)
	act("take")
	for _, id in p.job.probes do
		act("measure", id)
	end
	act("diagnose", p.job.fault)
	act("supply", "original")
	for _, step in sim.steps do
		repair(step)
	end
	local accessory = 0
	if p.job.request and p.stock[p.job.request] > 0 then
		local prices = { case = 36, glass = 26, privacy = 52 }
		accessory = prices[p.job.request]
		act("fit", p.job.request)
		for i = 1, 4 do
			act("press", tostring(i))
		end
	end
	act("ready")
	visit(if p.owned.clerk then 2 else 3)
	act("pay")
	local earned = Catalog.faults[fault].fee + 10 + accessory
	earned += (if p.owned.clerk then 18 else 0) + (if p.pet == "cat" then 15 else 0)
	local experience = Catalog.faults[fault].xp
		+ (if p.owned.lights then 20 else 0)
		+ (if p.pet == "bird" then 15 else 0)
	assert(p.cash == cash + earned and p.xp == xp + experience)
	assert(p.receipt.egg == (count == 1 or count == 3 or count == 5))
	assert(p.receipt.up == (Catalog.level(p.xp) > Catalog.level(xp)))
	act("next")
end

local function buy(key, price)
	local cash = p.cash
	act("buy", key)
	assert(p.cash == cash - price and p.cash >= 0 and p.owned[key], key)
end

job()
job()
act("hatch")
assert(p.pet == "cat")
job()
job()
act("hatch")
assert(p.pet == "otter")
buy("heat", 72)
buy("driver", 100)
buy("iron", 124)
job()
buy("shop", 350)
job()
act("hatch")
assert(p.pet == "bird")
buy("lights", 180)
job()
buy("shelves", 155)
act("equip", "cat")
job()
job("port")
buy("clerk", 235)
job("button")
buy("tech", 310)
act("setting", "quiet")

-- Release and reopen the earned profile using an in-memory store.
local record
local store = {}
function store:UpdateAsync(_, update)
	record = update(record)
	return record
end
local vault = Vault.new(store, 1, "A")
assert(vault:load() == "ok")
assert(vault:save(p, true) == "ok")
local status, saved = Vault.new(store, 1, "B"):load()
assert(status == "ok" and saved.settings.quiet and saved.cash == p.cash and saved.xp == p.xp)
sim = Workshop.new(Catalog, Repairs, saved)
p = sim.data
for key in Catalog.goods do
	assert(p.owned[key], key)
end
for key in Catalog.pets do
	assert(p.pets[key], key)
end
act("equip", "bird")
for _, fault in { "frame", "display", "camera", "battery", "notch", "speaker" } do
	job(fault)
end
for fault in Catalog.faults do
	assert(p.stamps[fault] == 2, fault)
end
assert(p.jobs == 16 and Catalog.egg(p) == 0)
local other = neighbor.data
assert(not next(other.owned) and not next(other.pets) and not next(other.stamps) and not next(other.settings))
print("PASS  16 paid jobs, all focused listings, tools, fixtures, staff and pets across a saved session")
