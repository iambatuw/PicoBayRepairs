local Catalog = require("../src/shared/Catalog")
local Layout = require("../src/client/BenchArt/Layout")
local Workshop = require("../src/server/Workshop")
local Repairs = require("../src/shared/Repairs")
local chips, cuts = {}, {}
for i, key in Catalog.devices.order do
	local spec = Catalog.devices.models[key]
	local job = Catalog.job(i - 1)
	assert(job.color == spec.color and job.model == spec.name)
	local l = Layout.forDevice(spec)
	assert(l == Layout.forDevice(spec))
	chips[l.chip] = true
	cuts[spec.cutout] = true
	for _, points in { l.tabs, l.screws, l.pads.port, l.pads.button, l.contacts, l.slots } do
		for _, pt in points do
			assert(math.abs(pt[1]) <= 2.03 and math.abs(pt[2]) <= 4.15, key)
		end
	end
	assert(l.slots.battery[1] * l.slots.button[1] < 0)
	assert(l.contacts.power[1] * l.slots.battery[1] > 0)
	assert(math.abs(l.contacts.power[1] - l.contacts.ribbon[1]) >= 1.15)
	assert(math.abs(l.slots.notch[1] - l.slots.camera[1]) >= 1.4)
	for _, pt in l.tabs do
		assert(math.abs(pt[1] - l.slots.battery[1]) < 1.1)
	end
	for _, pt in l.pads.button do
		assert(pt[1] == l.slots.button[1])
	end
end
local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
assert(count(chips) == 6 and count(cuts) == 6)

local workshop = Workshop.new(Catalog, Repairs)
local p = workshop.data
p.cash, p.xp, p.jobs = 895, 400, 8
assert(not workshop:act(0, "buy", "tech"))
assert(workshop:act(0, "buy", "shop"))
assert(p.cash == 545 and not p.owned.tech and not p.owned.clerk)
assert(workshop:act(0, "buy", "clerk"))
assert(p.cash == 310 and p.owned.clerk and not p.owned.tech)
assert(not workshop:act(0, "buy", "clerk") and p.cash == 310)
assert(workshop:act(0, "buy", "tech"))
assert(p.cash == 0 and p.owned.clerk and p.owned.tech)
assert(not workshop:act(0, "buy", "tech") and p.cash == 0)
print("PASS  36 hardware layouts, matching colors, six sensor styles and two independent paid hires")
