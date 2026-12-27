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
	local camera, sensor = l.slots.camera, l.slots.notch
	assert(if l.centered then camera[1] == 0 elseif l.rear then camera[1] < 0 else camera[1] > 0, key)
	assert(#l.screws == spec.fasteners, key)
	for i, p in l.screws do
		for j = 1, i - 1 do
			local q = l.screws[j]
			assert((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 > 0.72 ^ 2, key)
		end
		if l.rear then
			assert(
				math.abs(p[1] - camera[1]) > l.cageWidth / 2 + 0.2
					or math.abs(p[2] - camera[2]) > l.cageHeight / 2 + 0.2,
				key
			)
			assert(
				math.abs(p[1] - sensor[1]) > l.sensorWidth / 2 + 0.2
					or math.abs(p[2] - sensor[2]) > l.sensorHeight / 2 + 0.2,
				key
			)
		end
	end
	if l.rear then
		assert(l.cell == (if l.centered then "twin" else "pouch"), key)
		local apertures = table.clone(spec.lenses)
		table.insert(apertures, spec.flash)
		for _, aperture in apertures do
			assert((math.abs(aperture[1]) + aperture[3] / 2) * l.optics <= l.cageWidth / 2, key)
			assert((math.abs(aperture[2]) + aperture[3] / 2) * l.optics <= l.cageHeight / 2, key)
		end
		assert(camera[2] + l.cageHeight / 2 < -2 and camera[2] - l.cageHeight / 2 > -4.25, key)
	end
	assert(
		math.abs(camera[1] - sensor[1]) > l.sensorWidth / 2 + 0.8 * l.optics
			or math.abs(camera[2] - sensor[2]) > l.sensorHeight / 2 + 1.005 * l.optics,
		key
	)
	assert(math.abs(camera[1]) + 0.8 * l.optics < 2.08, key)
	assert(math.abs(sensor[2]) + l.sensorHeight / 2 < 4.32, key)
	assert(camera[2] + (if l.rear then 0.85 else 1.005) * l.optics < -2, key)
	assert(math.abs(l.slots.board[1] - camera[1]) > 0.8 * l.optics + 0.56, key)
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
