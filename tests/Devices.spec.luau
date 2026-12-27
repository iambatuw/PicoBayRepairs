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
assert(#Devices.order == #keys)
for i, key in Devices.order do
	assert(key == keys[i])
	local device = Devices.models[key]
	assert(device.key == key and not seen[key])
	seen[key] = true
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
	local circles = table.clone(device.lenses)
	table.insert(circles, device.flash)
	for j, a in circles do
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
print("PASS  Twelve handset profiles, legacy orders and camera geometry")
