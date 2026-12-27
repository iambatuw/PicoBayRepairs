-- XZ coordinates on the service jig. These datums drive meshes, guides and the moving tools.
local Layout = {}
local profiles = {
	-- Mask, board revision, side rail, speaker side, processor package, cell geometry, RF shield.
	{ "135858", "M4", 1, -1, "stack", "pouch", "B4C9D7" },
	{ "223B57", "S7", -1, 1, "pair", "twin", "D1A971" },
	{ "244D39", "V9", 1, 1, "split", "coil", "8495A8" },
	{ "382F58", "K2", -1, -1, "split", "stepped", "C3BCD2" },
	{ "155E62", "O6", 1, -1, "pair", "split", "E2BF89" },
	{ "203750", "B5", -1, 1, "stack", "loop", "9ABCC6" },
}
local cache = {}
function Layout.forDevice(device)
	if cache[device] then
		return cache[device]
	end
	local n = device.layout
	local mask, chip, rail, sound, package, cell, shield = table.unpack(profiles[n])
	local centered = device.cluster == "dial" or device.cluster == "halo"
	-- Looking through the opened glass reverses the back cover horizontally.
	local camera = if centered then 0 else 1.32
	local cameraZ = if centered then -2.86 else -3.13
	local optics = if centered then 0.82 else 0.9
	local corner = device.cutout == "corner"
	local sensor = if centered then (if corner then -0.55 else 0) else -0.65
	local sensorZ = if centered then -3.998 else -3.79
	local sensorWidth = if centered then (if corner then 2.66 else 1.57) else 2.39
	local sensorHeight = if centered then 0.5 else 0.87
	local cpu = if centered then 1.44 elseif package == "pair" then -1.39 else -0.32
	local x = -0.52 * rail
	local delta = (n - 3.5) * 0.06
	local dx = 1.42 + (n % 3) * 0.062
	local tabs = 0.62 + (n % 3) * 0.10
	local pitch = 0.51 + (n % 3) * 0.048
	local button = rail * 1.61
	local power = -rail * (0.62 + delta)
	local data = {
		rear = device.rear == true,
		mask = mask,
		chip = chip,
		rail = rail,
		sound = sound,
		package = package,
		cell = cell,
		shield = shield,
		centered = centered,
		optics = optics,
		sensorWidth = sensorWidth,
		sensorHeight = sensorHeight,
		revision = n,
		cpu = cpu,
		slots = {
			frame = { 0, 0, 1.24 },
			display = { 0, 0, 1.24 },
			battery = { x, 1.04, 1.05 },
			camera = { camera, cameraZ, 0.7 },
			board = { cpu, -2.51, 0.69 },
			notch = { sensor, sensorZ, 0.55 },
			port = { 0, 3.68, 0.64 },
			speaker = { sound * 1.42, 3.66, 0.54 },
			button = { button, 1.16, 0.5 },
		},
		screws = { { -dx, -1.76 }, { 1.58, -1.265 }, { -dx, -0.78 } },
		contacts = { power = { power, -1.26 }, ribbon = { rail * (0.66 - delta), -1.26 } },
		tabs = { { x - tabs, 2.68 }, { x + tabs, 2.68 } },
		pads = {
			port = { { -pitch, 3.32 }, { 0, 3.32 + delta }, { pitch, 3.32 } },
			button = { { button, 0.48 + delta }, { button, 1.16 }, { button, 1.84 - delta } },
		},
	}
	if data.rear then
		-- A round camera divides the upper board into two wings. Offset cameras
		-- leave a single broad board to the right of the removable carriage.
		local narrow = device.cluster == "stack" or device.cluster == "spine" or device.cluster == "rings"
		data.rail, data.cpu = 1, if centered then 1.51 else 1.21
		data.optics = if centered then 1.18 elseif narrow then 1.04 else 1.12
		data.cageWidth = if narrow then 1.61 else 1.89
		data.cageHeight = 2.04
		data.cell = if centered then "twin" else "pouch"
		data.package = "sandwich"
		data.sensorWidth, data.sensorHeight = if centered then 0.93 else 1.11, 0.71
		data.slots.camera = { if centered then 0 else -1.06, -3.05, if narrow then 0.75 else 0.87 }
		data.slots.notch = { if centered then -1.51 else 1.01, -3.73, 0.52 }
		data.slots.board = { data.cpu, -2.6, 0.69 }
		data.slots.battery = { -0.18, 1.21, 1.22 }
		data.slots.button = { 1.79, 1.16, 0.46 }
		data.contacts = { power = { -0.72, -1.26 }, ribbon = { 0.72, -1.26 } }
		data.tabs = { { -1.14, 2.57 }, { 0.78, 2.57 } }
		for _, pad in data.pads.button do
			pad[1] = data.slots.button[1]
		end
		data.screws = {
			{ if centered then -1.77 else 0.21, if centered then -3.1 else -3.93 },
			{ 1.79, -3.93 },
			{ 1.79, -0.81 },
			{ -1.79, -0.81 },
			{ -1.79, -1.76 },
		}
	end
	cache[device] = data
	return data
end
return Layout
