local Devices = require("../src/shared/Devices")
local legacy = { "Cove S", "Reef Mini", "Luma 8", "Cove Air", "Reef Pro", "Luma 7", "Tide X", "Cove Plus" }
local seen = {}
local keys = {
	"iphone15",
	"xiaomi14",
	"galaxyS24",
	"honor90",
	"iphone13",
	"galaxyA55",
	"redmi13pro",
	"honor200",
	"iphone17pro",
	"galaxyS26ultra",
	"xiaomi17ultra",
	"magic8pro",
}
local previous = {
	{ "Apple", "iPhone 15" },
	{ "Xiaomi", "14" },
	{ "Samsung", "Galaxy S24" },
	{ "HONOR", "90" },
	{ "Apple", "iPhone 13" },
	{ "Samsung", "Galaxy A55 5G" },
	{ "Xiaomi", "Redmi Note 13 Pro" },
	{ "HONOR", "200" },
	{ "Apple", "iPhone 17 Pro" },
	{ "Samsung", "Galaxy S26 Ultra" },
	{ "Xiaomi", "17 Ultra" },
	{ "HONOR", "Magic8 Pro" },
}
local rearByMaker = {}
local names, colors, counts, makers, cutouts = {}, {}, {}, {}, {}
assert(#Devices.order == 36)
for i, key in Devices.order do
	if keys[i] then
		assert(key == keys[i])
		local brand, name = previous[i][1], previous[i][2]
		assert(Devices.identify({ model = name }).key == key)
		assert(Devices.identify({ model = brand .. " " .. name }).key == key)
	end
	local device = Devices.models[key]
	assert(device.key == key and not seen[key])
	seen[key] = true
	assert(device.name:match("^%a+ .+") and not names[device.name], key)
	assert(device.color:match("^%x%x%x%x%x%x$") and not colors[device.color], key)
	assert(device.rim:match("^%x%x%x%x%x%x$"), key)
	names[device.name], colors[device.color] = true, true
	local layout = device.layout
	assert(device.fasteners == (if device.rear then 5 else 3), key)
	if device.rear then
		rearByMaker[layout] = true
	end
	assert(layout % 1 == 0 and layout >= 1 and layout <= 6)
	if i <= 6 then
		assert(layout == i)
	end
	if i == 1 or i == 9 then
		assert(device.cutout == "pill")
	end
	if i == 5 then
		assert(device.cutout == "notch")
	end
	assert(not makers[device.brand] or makers[device.brand] == layout)
	makers[device.brand] = layout
	counts[layout] = (counts[layout] or 0) + 1
	cutouts[device.cutout] = true
	for _, old in previous do
		assert(not string.find(device.title, old[1], 1, true), key)
		assert(device.name ~= old[2], key)
	end
	assert(device.title == device.brand .. " " .. device.name)
	assert(Devices.identify({ device = key, model = "Unknown" }) == device)
	if legacy[i] then
		assert(Devices.identify({ model = legacy[i] }) == device)
	end
	for _, model in { device.title, device.name } do
		assert(Devices.identify({ model = model }) == device)
	end
	-- Lens rims and flash stay inside the removable optics plate, with room
	-- between circles so a glint cannot leak into the adjacent camera.
	assert(#device.lenses >= 2 and #device.lenses <= 4, key)
	local circles = table.clone(device.lenses)
	table.insert(circles, device.flash)
	for j, a in circles do
		assert(a[3] > 0, key)
		assert(math.abs(a[1]) + a[3] / 2 <= 0.76 and math.abs(a[2]) + a[3] / 2 <= 0.96, key)
		local cover = device.cover
		if cover then
			local shift = if a == device.flash then cover.extension or 0 else 0
			local x = cover.x + shift + a[1] * cover.scale
			local z = cover.z + a[2] * cover.scale
			assert(
				math.abs(x) + a[3] * cover.scale / 2 < 2.18 and math.abs(z) + a[3] * cover.scale / 2 < 4.43,
				key
			)
		end
		for k = 1, j - 1 do
			local b = circles[k]
			assert((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 >= ((a[3] + b[3]) / 2) ^ 2, key)
		end
	end
end
assert(Devices.identify({ device = "unknown" }) == Devices.models[Devices.order[1]])
local brands = 0
for _ in makers do
	brands += 1
end
assert(brands == 6)
for layout = 1, 6 do
	assert(counts[layout] == 6 and rearByMaker[layout])
end
for _, kind in { "pill", "notch", "dot", "corner", "drop", "dual" } do
	assert(cutouts[kind])
end
print("PASS  36 fictional handsets, six makers, legacy orders, layouts and camera geometry")
