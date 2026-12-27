local Workshop = require("../src/server/Workshop")
local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local function draw(n)
	assert(n == 100)
	return 10
end
local sim = Workshop.new(Catalog, Repairs, nil, draw)
local p = sim.data
local t = 100
local function act(verb, key, seconds)
	t += 0.125
	return sim:act(t, verb, key, p.job and p.job.id or 0, p.index, seconds)
end
local function resume()
	sim = Workshop.new(Catalog, Repairs, p, draw)
end
local function intake(grade)
	t = p.due
	assert(sim:advance(t) and act("take"))
	local j = p.job
	assert(p.phase == "diagnosis" and not act("supply", grade) and not act("diagnose", j.fault))
	assert(not act("measure", "missing") and not act("measure"))
	local wrong
	for _, id in j.probes do
		assert(act("measure", id) and not act("measure", id))
		if id ~= j.fault and not (j.shattered and id == "display") then
			wrong = id
		end
		resume()
	end
	local ok, event = act("diagnose", wrong)
	assert(ok and event == "incorrect" and p.phase == "diagnosis")
	if j.shattered then
		assert(act("diagnose", "display") and not act("diagnose", "display"))
		assert(not act("supply", "original") and p.phase == "diagnosis")
		resume()
	end
	assert(act("diagnose", j.fault) and p.phase == "parts")
	resume()
	if j.warranty then
		assert(not act("supply", "economy"))
	end
	assert(not act("supply", "free"))
	assert(act("supply", grade) and not act("supply", grade))
end
local function finish()
	while p.phase == "repair" do
		local i = p.index
		local step = sim.steps[i]
		for _, key in step.ids do
			if Repairs.isIron(step) then
				assert(act("down", key))
				t += 0.5
				assert(act("up", key))
			elseif step.seconds then
				repeat
					assert(act("work", key, 0.125))
				until p.index ~= i or p.progress[key] == 1
			else
				assert(act("tap", key))
			end
		end
		if p.phase == "scope" then
			assert(step.kind == "unplug" and step.part == "battery" and not act("scrub", "inspect"))
			assert(not act("tap", sim.steps[p.index].ids[1]))
			for _, site in { "C", "A", "B" } do
				for stroke = 1, 3 do
					local key = site .. stroke
					assert(act("scrub", key) and not act("scrub", key))
					resume()
				end
			end
			assert(act("scrub", "inspect") and not act("scrub", "inspect"))
			assert(p.phase == "repair" and p.index == i + 1 and p.job.cleaned)
		end
	end
	assert(p.phase == "fixed" and act("ready"))
	t = p.due
	assert(sim:advance(t) and act("pay") and not act("pay"))
	assert(act("next"))
end
for i, fault in Catalog.order do
	local grade = if i % 2 == 0 then "refurb" else "economy"
	local cash = p.cash
	assert(act("post", "water") and p.job.fault == fault)
	local j = p.job
	intake(grade)
	finish()
	assert(
		j.cleaned
			and p.warranty
			and p.jobs == i
			and p.cash == cash + j.quote + 10 + 35 + Catalog.diagnostics.stock[grade].margin
	)
	cash = p.cash
	local xp = p.xp
	assert(not sim:act(t, "post", nil, j.id))
	assert(not sim:act(t, "sideCrate", "1", j.id))
	resume()
	assert(act("post") and p.job.customer == j.customer and p.job.device == j.device and p.job.id ~= j.id)
	intake("original")
	finish()
	assert(not p.warranty and p.cash == cash and p.xp == xp and p.jobs == i and p.stamps[fault] == 1)
end
for _, fault in Catalog.overhauls do
	local cash, xp, stamps = p.cash, p.xp, p.stamps.display
	assert(act("post", "overhaul"))
	local job = p.job
	assert(job.shattered and job.wet and job.fault == fault)
	intake("original")
	local seen = {}
	for _, step in sim.steps do
		local name = step.kind .. "/" .. step.part
		assert(not seen[name])
		seen[name] = true
	end
	assert(seen["install/display"] and seen["install/" .. fault] and seen["unplug/display"])
	finish()
	assert(p.cash == cash + 95 + Catalog.faults[fault].fee + 35 + 10 and p.stamps.display == stamps + 1)
	assert(p.xp == xp + 50 + Catalog.faults[fault].xp and job.cleaned)
end
print("PASS  Four full overhauls with two diagnoses, three clean contacts and one seal")
for _, device in Catalog.devices.order do
	local job = Catalog.job(0)
	job.device = device
	sim:issue(job)
	for i, step in sim.steps do
		if step.kind == "unscrew" or step.kind == "screw" then
			sim:enter(i, t)
			for _, key in step.ids do
				p.progress[key] = 1
			end
			p.progress.s9 = 0.7
			resume()
			assert(p.index == i + 1 and not p.progress.s9)
		end
	end
end
print("PASS  All eight wet repairs, diagnosis, orders, warranty returns, old fastener saves and stale events")
