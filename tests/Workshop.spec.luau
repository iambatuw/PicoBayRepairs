local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local Workshop = require("../src/server/Workshop")
local function new(saved)
	return Workshop.new(Catalog, Repairs, saved, function(n)
		return n
	end)
end
local function clone(t)
	local copy = {}
	for k, v in t do
		copy[k] = if type(v) == "table" then clone(v) else v
	end
	return copy
end
local count = 0
local function expect(condition, note)
	count += 1
	assert(condition, note or ("Check " .. count .. " failed"))
end

local sim = new()
local p = sim.data
local now = 1000
local function act(verb, id, t)
	now += 0.08
	return sim:act(now, verb, id, if p.job then p.job.id else 0, p.index, t)
end
local function resume()
	local original = clone(p)
	sim = new(original)
	p = sim.data
end

local function readyAtDoor()
	expect(act("post"))
	expect(not act("post"))
	expect(not act("take"))
	expect(not act("pay"))
	expect(not sim:advance(now))
	now += 5
	expect(sim:advance(now))
	expect(p.phase == "dropoff")
	expect(act("take"))
	for _, id in p.job.probes do
		expect(act("measure", id))
	end
	expect(act("diagnose", p.job.fault))
	expect(act("supply", "original"))
	expect(p.phase == "repair")
end

local function finishStep()
	local step = sim.steps[p.index]
	local old = p.index
	for _, id in step.ids do
		if p.index ~= old then
			break
		end
		if p.progress[id] == 1 then
			continue
		end
		if Repairs.isIron(step) then
			expect(act("down", id))
			now += 0.65
			expect(act("up", id))
		elseif step.seconds then
			local limit = 30
			repeat
				expect(act("work", id, 0.08), step.title .. "/" .. id)
				limit -= 1
			until p.index ~= old or p.progress[id] == 1 or limit <= 0
			expect(limit > 0)
		else
			expect(act("tap", id))
		end
	end
	expect(p.index == old + 1, step.title)
end

expect(p.cash == 0 and p.jobs == 0 and not p.job)
expect(not act("post", "button"))
expect(not act("hatch"))
expect(not act("buy", "shop"))
expect(not act("equip", "cat"))
expect(not act("pay"))
for _, invalid in { false, {}, 1 / 0, 0 / 0, string.rep("a", 200) } do
	expect(not act("buy", invalid))
	expect(not act("equip", invalid))
	expect(not act("post", invalid))
end

for round, fault in ipairs(Catalog.order) do
	readyAtDoor()
	expect(p.job.fault == fault)
	expect(not act("buy", "heat"))
	expect(not act("ready"))
	expect(not act("pay"))
	expect(not act("work", "other", 0.08))
	expect(not act("work", "h2", 500))
	expect(not act("work", "h2", -0.04))
	expect(not act("work", "h2", 0 / 0))
	expect(not act("tap", "h1"))
	expect(not sim:act(now, "work", "h1", 800, p.index, 0.04))
	expect(not sim:act(now, "work", "h1", p.job.id, 500, 0.04))
	if round == 1 then
		for i = 1, 16 do
			if i == 7 then
				continue
			end
			for _ = 1, 4 do
				expect(act("work", "h" .. i, 0.08))
			end
		end
		expect(p.index == 1 and not p.progress.h7)
		expect(not act("work", "glass", 0.08))
		expect(not act("work", "h3", 0.08))
		expect(act("work", "h7", 0.08))
		resume()
		expect(p.index == 1 and p.progress.h7 > 0 and p.progress.h7 < 1)
		expect(Repairs.count(sim.steps[1], p.progress) == 15)
	end
	local burnt = false
	while p.phase == "repair" do
		local s = sim.steps[p.index]
		if s.kind == "solder" and not burnt then
			expect(not act("up", "pad1"))
			expect(act("down", "pad1"))
			local success, result = act("up", "pad1")
			expect(not success and result == "cold")
			expect(act("down", "pad1"))
			now += 2
			success, result = act("up", "pad1")
			expect(not success and result == "hot" and p.errors == 1)
			expect(not p.progress.pad1)
			burnt = true
		end
		finishStep()
	end
	expect(p.phase == "fixed")
	expect(not act("take") and not act("pay"))
	resume()
	expect(act("ready"))
	expect(not act("ready") and not act("pay"))
	now += 4
	expect(sim:advance(now))
	local money, xp = p.cash, p.xp
	expect(p.phase == "pickup" and act("pay"))
	local r = p.receipt
	expect(r.total >= p.job.quote and p.cash == money + r.total and p.xp == xp + r.xp)
	expect(r.bonus == (if burnt then 0 else 10))
	expect(not act("pay") and p.jobs == round)
	resume()
	expect(not act("pay"))
	expect(act("next"))
	expect(not p.job and p.phase == "idle")
	if round == 1 then
		expect(p.cash == 105 and p.xp == 50)
		expect(not act("buy", "shop"))
	elseif round == 2 then
		expect(act("hatch") and p.pet == "bird")
		expect(not act("hatch"))
	elseif round == 4 then
		expect(act("buy", "shop"))
		expect(p.owned.shop and not act("buy", "shop"))
		expect(act("hatch") and p.pet == "otter")
		local before = p.cash
		expect(act("buy", "heat") and p.cash == before - 72)
	elseif round == 6 then
		expect(act("hatch") and p.pet == "cat")
		expect(not act("buy", "tech") and Catalog.lock(p, "tech") == "Level 5")
		expect(not act("hatch"))
	elseif round == 7 then
		expect(act("buy", "tech"))
	elseif round == 8 then
		expect(act("equip", "otter") and p.pet == "otter")
		expect(not act("hatch"))
		expect(act("buy", "shelves") and act("buy", "lights"))
	end
end
expect(act("post", "port") and p.job.fault == "port")
local independent = new()
expect(independent.data.phase == "idle" and independent.data.cash == 0)
expect(Catalog.egg(p) == 0)
expect(Repairs.duration(Repairs.plan("display")[1], { heat = true }) < Repairs.plan("display")[1].seconds)
local fake = new()
fake:act(0, "post")
fake:advance(5)
fake:act(5, "take", nil, 1)
for _, id in fake.data.job.probes do
	assert(fake:act(5, "measure", id, 1))
end
assert(fake:act(5, "diagnose", "display", 1))
assert(fake:act(5, "supply", "original", 1))
for _ = 1, 100 do
	fake:act(5, "work", "h1", 1, 1, 0.1)
end
expect((fake.data.progress.h1 or 0) < 1, "Budget must cap work done at a single timestamp")
print(
	string.format(
		"PASS  %d checks, %d complete repair flows, shop, helpers, eggs, rejoin and duplicate payouts",
		count,
		#Catalog.order
	)
)
