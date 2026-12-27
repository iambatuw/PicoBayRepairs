-- XZ coordinates on the service jig. These datums drive meshes, guides and the moving tools.
local Layout = {}
local profiles = {
	-- Mask, board revision, side rail, speaker side, processor package, cell geometry, RF shield.
	{ "135858", "M4", 1, -1, "stack", "pouch", "B4C9D7" },
	{ "223B57", "S7", -1, 1, "pair", "twin", "D1A971" },
	{ "244D39", "V9", 1, 1, "split", "coil", "8495A8" },
	{ "382F58", "K2", -1, -1, "split", "split", "C3BCD2" },
	{ "155E62", "O6", 1, -1, "pair", "split", "E2BF89" },
	{ "203750", "B5", -1, 1, "stack", "coil", "9ABCC6" },
}
local cache = {}
function Layout.forDevice(device)
	if cache[device] then
		return cache[device]
	end
	local n = device.layout
	local mask, chip, rail, sound, package, cell, shield = table.unpack(profiles[n])
	local centered = device.cluster == "dial" or device.cluster == "halo"
	local side = if device.cutout == "corner" or n == 2 or n == 5 then -1 else 1
	local camera = if centered then 0 else -1.22 * side
	local sensor = if centered then 1.44 * side else 0.81 * side
	local cpu = if centered then -1.44 * side else side * (if package == "pair" then 1.39 else 0.32)
	local x = -0.52 * rail
	local delta = (n - 3.5) * 0.06
	local dx = 1.42 + (n % 3) * 0.062
	local tabs = 0.62 + (n % 3) * 0.10
	local pitch = 0.51 + (n % 3) * 0.048
	local button = rail * 1.61
	local power = -rail * (0.62 + delta)
	local data = {
		mask = mask,
		chip = chip,
		rail = rail,
		sound = sound,
		package = package,
		cell = cell,
		shield = shield,
		centered = centered,
		side = side,
		cpu = cpu,
		slots = {
			frame = { 0, 0, 1.24 },
			display = { 0, 0, 1.24 },
			battery = { x, 1.04, 1.05 },
			camera = { camera, -3.13, 0.7 },
			board = { cpu, -2.51, 0.69 },
			notch = { sensor, -3.76, 0.6 },
			port = { 0, 3.68, 0.64 },
			speaker = { sound * 1.42, 3.66, 0.54 },
			button = { button, 1.16, 0.5 },
		},
		screws = { { -dx, -1.76 }, { dx, -1.76 }, { dx, -0.78 }, { -dx, -0.78 } },
		contacts = { power = { power, -1.26 }, ribbon = { rail * (0.66 - delta), -1.26 } },
		tabs = { { x - tabs, 2.68 }, { x + tabs, 2.68 } },
		pads = {
			port = { { -pitch, 3.32 }, { 0, 3.32 + delta }, { pitch, 3.32 } },
			button = { { button, 0.48 + delta }, { button, 1.16 }, { button, 1.84 - delta } },
		},
	}
	cache[device] = data
	return data
end
return Layout
