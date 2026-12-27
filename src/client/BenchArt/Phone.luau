local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
local Build = require(script.Parent.Shape)
local Display = require(script.Parent.Display)
local box, disc, round, stamp = Build.box, Build.disc, Build.rounded, Build.stamp
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local alloy, gold, graphite, copper, pcb = "BFCED5", "F7C16D", "263446", "DB7842", "115359"
local metal = Enum.Material.Metal
local Phone = {}

local Layout = require(script.Parent.Layout)
function Phone.layout(job)
	return Layout.forDevice(Devices.identify(job))
end
Phone.lidOpen = cf(0, 0.147, -0.214) * rot(-0.618, 0, 0)
Phone.lidTip = cf(0, 0.059, 0)
function Phone.lidPivot(id, layout)
	local pt = layout.contacts[id]
	return cf(pt[1], -0.095, pt[2])
end

local function traces(m, x, z, y, w, d)
	box(m, "Trace field", x, y, z, w, 0.014, d, pcb)
	for i = 1, 6 do
		local xp = x + (i - 3.5) * w / 7.8
		box(m, "Via", xp, y + 0.013, z + d * 0.39, 0.05, 0.018, 0.074, gold, metal)
		box(m, "Track", xp, y + 0.014, z + d * 0.22, 0.021, 0.011, d * 0.29, "7EB594")
	end
end

-- The separate button flex stays on the board side at the original repair target.
function Phone.keys(m, device, y, shade)
	if device.raisedKeys then
		round(
			m,
			"Key shelf",
			Layout.forDevice(device).rail * 2.265,
			y,
			-0.65,
			0.148,
			0.29,
			4.85,
			0.074,
			device.rim,
			metal
		)
	end
	local x = Layout.forDevice(device).rail * (if device.raisedKeys then 2.366 else 2.291)
	round(m, "Key", x, y, 1.14, 0.144, 0.164, 1.08, 0.072, shade, metal)
	if device.layout == 1 or device.layout == 5 then
		box(m, "Mute switch", -x, y, -3.04, 0.116, 0.154, 0.384, device.rim, metal)
		for _, z in { -2.17, -1.12 } do
			round(m, "Volume key", -x, y, z, 0.12, 0.174, 0.86, 0.06, shade, metal)
		end
	else
		local length = if device.layout == 3 then 1.96 else 1.58
		round(m, "Rocker", x, y, -1.61, 0.13, 0.174, length, 0.065, shade, metal)
		box(m, "Divider", x + 0.01, y, -1.61, 0.137, 0.18, 0.064, device.rim, metal)
	end
end

local function frame(m, accent, device, l)
	local shade = accent:Lerp(Build.ink("0A253A"), 0.48)
	local shine = accent:Lerp(Build.ink("FFF6D9"), 0.52)
	round(m, "Edge shade", 0.101, -0.786, 0.106, 4.764, 0.019, 9.272, 0.616, "10464B")
	round(m, "Contact shade", 0.074, -0.775, 0.064, 4.619, 0.021, 9.122, 0.57, "10333C")
	round(m, "Lower chamfer", 0, -0.745, 0, 4.4, 0.134, 8.91, 0.53, shade, metal)
	round(m, "Housing", 0, -0.643, 0, 4.5, 0.13, 9, 0.55, accent)
	round(m, "Inner tub", 0, -0.527, 0, 4.27, 0.105, 8.76, 0.45, "182733")
	for side = -1, 1, 2 do
		box(m, "Long bezel", side * 2.168, -0.36, 0, 0.162, 0.438, 8.05, accent, metal)
		box(m, "Rim", side * 2.158, -0.135, 0, 0.048, 0.018, 8, shine)
		box(m, "End bezel", 0, -0.36, side * 4.414, 3.59, 0.438, 0.17, accent, metal)
		box(m, "Rim", 0, -0.135, side * 4.414, 3.59, 0.018, 0.043, shine)
		for endSign = -1, 1, 2 do
			local prev
			for i = 0, 6 do
				local a = i * math.pi / 12
				local point = v(side * (1.76 + 0.409 * math.cos(a)), -0.363, endSign * (4 + 0.41 * math.sin(a)))
				if prev then
					Build.line(m, "Rounded bezel", prev, point, 0.165, 0.44, accent, metal)
				end
				prev = point
			end
			box(m, "Antenna seam", side * 2.178, -0.354, endSign * 3.14, 0.157, 0.437, 0.055, shine)
		end
	end
	Phone.keys(m, device, -0.344, shade)
	box(m, "Copper foil", -0.33 * l.rail, -0.458, 0.86, 2.59, 0.02, 4.04, "A65F42", metal)
	for x = -1, 1 do
		box(m, "Thermal strip", x * 0.4 - 0.44 * l.rail, -0.444, 1.09, 0.19, 0.026, 3.39, "D9CC9F")
	end
	round(m, "Insulator", -1.46 * l.sound, -0.375, 3.52, 1.05, 0.20, 1.21, 0.13, graphite)
	box(m, "Taptic motor", -1.48 * l.sound, -0.246, 3.58, 0.79, 0.066, 0.93, alloy, metal)
	disc(m, "Motor weight", -1.49 * l.sound, -0.186, 3.59, 0.56, 0.074, graphite, metal)
	disc(m, "Motor spindle", -1.49 * l.sound, -0.135, 3.59, 0.17, 0.044, gold, metal)
	for _, point in l.screws do
		disc(m, "Thread", point[1], -0.288, point[2], 0.29, 0.361, alloy, metal)
		disc(m, "Hole", point[1], -0.103, point[2], 0.16, 0.018, "0B1F26")
	end
end

local function battery(m, _, device, l)
	local x = l.slots.battery[1]
	local skin = if l.cell == "twin" then "233751" elseif l.cell == "split" then "313040" else "192B3B"
	round(m, "Battery seam", x, -0.321, 1.04, 2.85, 0.207, 3.95, 0.18, "6E7C79", metal)
	if l.cell == "twin" then
		for _, s in { -1, 1 } do
			round(m, "Half cell", x + s * 0.708, -0.262, 1.04, 1.34, 0.224, 3.84, 0.11, skin)
			for i = 1, 3 do
				box(m, "Weld", x + s * 0.708 + (i - 2) * 0.20, -0.139, 2.19, 0.13, 0.02, 0.11, alloy, metal)
			end
		end
	elseif l.cell == "split" then
		for _, s in { -1, 1 } do
			round(m, "Series cell", x, -0.262, 1.04 + s * 0.97, 2.76, 0.224, 1.852, 0.119, skin)
			box(m, "Series link", x + s * 0.9, -0.142, 1.04, 0.31, 0.042, 0.37, copper, metal)
		end
	else
		round(m, "Cell", x, -0.262, 1.04, 2.76, 0.224, 3.84, 0.16, skin)
	end
	box(m, "Power flex", l.contacts.power[1], -0.176, -0.947, 0.44, 0.06, 0.47, copper)
	box(m, "Top tape", x, -0.145, -0.36, 2.64, 0.014, 0.086, "485160")
	box(m, "Bottom tape", x, -0.145, 2.4, 2.64, 0.014, 0.08, "485160")
	local coil = l.cell == "coil"
	if coil then
		disc(m, "Ferrite", x, -0.131, 1.26, 2.14, 0.032, "0F2030")
		for i = 1, 6 do
			disc(
				m,
				"Induction winding",
				x,
				-0.12 + i * 0.008,
				1.26,
				2.06 - i * 0.117,
				0.019,
				if i % 2 == 0 then "EC9D62" else "974D35",
				metal
			)
		end
		disc(m, "Coil core", x, -0.064, 1.26, 1.21, 0.016, graphite)
	end
	local labelZ = if coil then -0.088 else 0.23
	if l.cell == "twin" then
		box(m, "Band", x, -0.134, 0.37, 2.48, 0.026, 0.921, "172639")
	end
	stamp(
		m,
		"Cell name",
		cf(x, -0.102, labelZ),
		2.02,
		0.34,
		string.upper(device.brand),
		"DFEADF",
		Enum.Font.GothamBold
	)
	if not coil then
		stamp(
			m,
			"Battery type",
			cf(x, -0.098, 0.655),
			2.08,
			0.203,
			"Li-ion  /  " .. l.chip .. " • " .. (if l.cell == "pouch" then "1S" else "2S"),
			"A4BFC1",
			Enum.Font.Code
		)
	end
	local z = if coil then 1.26 else 1.60
	for _, p in { { 0.18, -0.36, -0.11, 0 }, { -0.11, 0, 0.11, 0 }, { 0.11, 0, -0.19, 0.36 } } do
		Build.line(
			m,
			"Lightning",
			v(x + p[1], -0.042, z + p[2]),
			v(x + p[3], -0.042, z + p[4]),
			0.096,
			0.02,
			"FFD264"
		)
	end
	if not coil and l.cell ~= "twin" then
		for i = 1, 7 do
			box(
				m,
				"Charge scale",
				x + (i - 4) * 0.19,
				-0.136,
				2.16,
				0.141,
				0.025,
				0.07,
				if i <= 5 then "A0CCBF" else "445E63"
			)
		end
	end
end

-- Build in the same plane for both the cartridge and the larger rear cover.
function Phone.optics(m, device, x0, y, z0, k, accent, extension)
	local cluster = device.cluster
	local mounting = accent:Lerp(Build.ink("F6F8FF"), 0.35)
	local extra = extension or 0
	if cluster == "plateau" then
		-- The sensor strip extends across the back, then narrows to the
		-- camera cartridge once it is removed from the enclosure.
		round(
			m,
			"Camera shelf",
			x0 + extra / 2,
			y,
			z0,
			1.52 * k + extra,
			0.1,
			1.89 * k,
			0.32 * k,
			device.rim,
			metal
		)
		round(
			m,
			"Enamel shelf",
			x0 + extra / 2,
			y + 0.043,
			z0,
			1.45 * k + extra,
			0.034,
			1.82 * k,
			0.29 * k,
			mounting
		)
		disc(m, "Depth sensor", x0 + extra + 0.4 * k, y + 0.075, z0 + 0.59 * k, 0.28 * k, 0.04, "2C394C")
		disc(m, "Microphone", x0 + extra + 0.53 * k, y + 0.076, z0 + 0.35 * k, 0.071 * k, 0.041, "473538")
	elseif cluster == "spine" then
		round(m, "Camera spine", x0 - 0.34 * k, y, z0, 0.69 * k, 0.094, 1.91 * k, 0.345 * k, device.rim, metal)
		round(m, "Rear track", x0 - 0.34 * k, y + 0.04, z0, 0.63 * k, 0.038, 1.85 * k, 0.315 * k, mounting)
		disc(m, "Rangefinder", x0 + 0.29 * k, y + 0.018, z0 + 0.18 * k, 0.26 * k, 0.114, graphite)
		disc(m, "Emitter", x0 + 0.29 * k, y + 0.079, z0 + 0.18 * k, 0.105 * k, 0.023, "6D5280")
	elseif cluster == "dial" or cluster == "halo" then
		local dial = cluster == "dial"
		disc(m, "Lens barrel", x0, y, z0, 1.52 * k, 0.1, if dial then graphite else device.rim, metal)
		disc(m, "Inner bevel", x0, y + 0.041, z0, 1.415 * k, 0.04, if dial then "649C91" else "A67F54", metal)
		disc(m, "Optical plate", x0, y + 0.054, z0, 1.35 * k, 0.037, if dial then "0B1820" else "302C44")
		if dial then
			for i = 0, 15 do
				local angle = i * math.pi / 8
				local mark = box(
					m,
					"Dial index",
					x0 + 0.717 * k * math.cos(angle),
					y + 0.067,
					z0 + 0.717 * k * math.sin(angle),
					0.078 * k,
					0.021,
					0.025 * k,
					if i % 4 == 0 then "FB9B64" else device.rim
				)
				mark.CFrame *= rot(0, -angle, 0)
			end
		else
			disc(m, "Crystal", x0, y + 0.077, z0, 0.123 * k, 0.035, device.rim, metal)
		end
	elseif cluster == "rings" then
		for _, offset in { -0.47, 0.47 } do
			disc(m, "Orbit", x0 - 0.1 * k, y, z0 + offset * k, 0.93 * k, 0.102, device.rim, metal)
			disc(m, "Inlay", x0 - 0.1 * k, y + 0.04, z0 + offset * k, 0.85 * k, 0.04, "172338")
		end
	elseif cluster ~= "stack" then
		local radius = if cluster == "capsule" then 0.75 elseif cluster == "diagonal" then 0.4 else 0.18
		local face = if cluster == "square" or cluster == "capsule" then "162136" else mounting
		round(m, "Camera trim", x0, y, z0, 1.52 * k, 0.096, 1.91 * k, radius * k, device.rim, metal)
		round(m, "Inlay", x0, y + 0.048, z0, 1.46 * k, 0.025, 1.85 * k, (radius - 0.03) * k, face)
		if cluster == "split" then
			box(m, "Divide", x0 + 0.16 * k, y + 0.061, z0, 0.027 * k, 0.012, 1.84 * k, device.rim)
		elseif cluster == "diagonal" then
			disc(m, "Microphone", x0 - 0.43 * k, y + 0.069, z0 + 0.51 * k, 0.113 * k, 0.023, graphite)
		end
	end
	for index, lens in device.lenses do
		local x, z, d = x0 + lens[1] * k, z0 + lens[2] * k, lens[3] * k
		disc(m, "Lens rim", x, y + 0.066, z, d, 0.135, device.rim, metal)
		disc(m, "Lens gasket", x, y + 0.134, z, d * 0.89, 0.039, "091424")
		disc(m, "Glass", x, y + 0.16, z, d * 0.66, 0.03, "28577B")
		if (cluster == "halo" and index == 3) or (cluster == "spine" and index == 4) then
			box(m, "Prism", x, y + 0.181, z, d * 0.49, 0.021, d * 0.36, "09152A")
		else
			disc(m, "Iris", x, y + 0.181, z, d * 0.46, 0.021, "09152A")
		end
		disc(m, "Coating", x + d * 0.1, y + 0.197, z - d * 0.14, d * 0.18, 0.016, "78D8DB")
		disc(m, "Pin light", x - d * 0.11, y + 0.2, z + d * 0.12, d * 0.089, 0.012, "D5F3FF")
	end
	local light = device.flash
	local x, z = x0 + extra + light[1] * k, z0 + light[2] * k
	disc(m, "Flash bezel", x, y + 0.05, z, light[3] * k, 0.105, "E4A84A", metal)
	disc(m, "Flash", x, y + 0.106, z, light[3] * k * 0.81, 0.032, "FFF3BB")
end

local function camera(m, accent, device, l)
	local x = l.slots.camera[1]
	round(m, "Optics mount", x, -0.33, -3.13, 1.6, 0.21, 2.01, 0.223, "536978", metal)
	Phone.optics(m, device, x, -0.269, -3.13, 1, accent)
end

local function notch(m, _, device, l)
	local x = l.slots.notch[1]
	local s = if device.cutout == "corner" then -1 else l.side
	local wide = not l.centered
	local length = if wide then 2.12 else 1.15
	round(m, "Front sensor", x, -0.29, -3.76, length, 0.245, 0.91, 0.145, graphite)
	local function lens(pos, d)
		disc(m, "Selfie lens", pos, -0.163, -3.76, d, 0.124, alloy, metal)
		disc(m, "Aperture", pos, -0.099, -3.76, d * 0.8, 0.037, "13293A")
		disc(m, "Glass", pos, -0.075, -3.758, d * 0.47, 0.019, "244475")
		disc(m, "Glint", pos + 0.043, -0.062, -3.819, 0.085, 0.009, "81C1EA")
	end
	local twin = device.cutout == "dual" or device.cutout == "pill"
	lens(x + s * (if wide then 0.66 elseif twin then 0.245 else 0), if wide then 0.624 else 0.468)
	if twin then
		lens(x + s * (if wide then 0.08 else -0.246), 0.37)
	end
	if wide then
		local ear = x - s * 0.553
		box(m, "Earpiece", ear, -0.154, -3.837, 0.85, 0.054, 0.345, "060F17")
		for i = -3, 3 do
			box(m, "Filter", ear + i * 0.103, -0.119, -3.837, 0.046, 0.024, 0.267, "516272")
		end
	end
	box(m, "Signal flex", x, -0.275, -3.22, 0.60, 0.048, 0.32, copper)
end

local function board(m, _, _, l)
	local x = l.cpu
	local z = -2.51
	local side = l.side
	local r = l.rail
	-- The top board wraps the camera, with a shield either side of a central lens.
	if l.centered then
		for _, s in { -1, 1 } do
			box(m, "Optics wing", 1.42 * s, -0.337, -2.44, 1.17, 0.20, 1.28, l.mask)
		end
		box(m, "Antenna can", -x, -0.178, z, 0.99, 0.1, 0.88, l.shield, metal)
		for i = 1, 4 do
			box(m, "Vent", -x - 0.35 + i * 0.14, -0.119, z, 0.058, 0.02, 0.54, graphite)
		end
	else
		box(m, "Main board", 0.805 * side, -0.337, -2.15, 2.413, 0.20, 1.91, l.mask)
		local rx = if l.package == "pair" then 0.18 * side else 1.54 * side
		traces(m, rx, z, -0.224, 0.82, 0.971)
		for i = 1, 4 do
			box(
				m,
				"Capacitor",
				rx,
				-0.184,
				-2.974 + 0.143 * i,
				0.47,
				0.069,
				0.082,
				if i % 2 == 1 then graphite else l.shield,
				metal
			)
		end
	end
	box(m, "Bridge", 0, -0.337, -1.324, 3.32, 0.198, 1.252, l.mask)
	local short = l.package == "split"
	box(
		m,
		"Side board",
		r * 1.485,
		-0.337,
		if short then -0.1 else 1.048,
		1.128,
		0.20,
		if short then 1.6 else 3.725,
		l.mask
	)
	if short then
		box(m, "Daughterboard", r * 1.485, -0.337, 2.46, 1.128, 0.20, 0.91, l.mask)
		box(m, "Flex bridge", r * 1.51, -0.354, 1.28, 0.73, 0.07, 1.84, copper)
	end
	traces(m, r * 1.468, 2.548, -0.224, 1.01, 0.71)
	local w = if l.centered then 0.91 else 1.11
	round(m, "RF shield", x, -0.184, z, w, 0.105, 0.94, 0.092, l.shield, metal)
	box(m, "Silicon", x, -0.127, z, w - 0.17, 0.03, 0.693, graphite)
	stamp(m, "Core", cf(x, -0.103, z), 0.67, 0.304, l.chip, "E7EAD9")
	for k = 0, 5 do
		for _, sign in { -1, 1 } do
			box(m, "Edge pad", x + (k - 2.5) * w / 6, -0.19, z + 0.535 * sign, 0.071, 0.051, 0.084, gold, metal)
		end
	end
	if l.package == "stack" then
		round(m, "Memory shield", r * 1.114, -0.196, 0.86, 0.303, 0.073, 2.56, 0.052, l.shield, metal)
		for i = 1, 3 do
			box(m, "Memory", r * 1.111, -0.144, -0.72 + i * 0.78, 0.239, 0.032, 0.58, graphite)
		end
	else
		box(m, "Side rail", r * 1.088, -0.211, 0.823, 0.16, 0.083, 2.88, if short then copper else "30333C")
		for i = 1, 5 do
			box(m, "Data trace", r * (0.97 + i * 0.044), -0.165, 0.848, 0.016, 0.023, 2.747, gold)
		end
	end
	box(m, "Display lead", l.contacts.ribbon[1], -0.35, -1.401, 0.41, 0.24, 0.527, copper)
	for _, c in l.contacts do
		box(m, "ZIF", c[1], -0.212, c[2], 0.77, 0.115, 0.461, "0B252E")
		for i = 1, 7 do
			box(m, "Pin", c[1] - 0.38 + i * 0.096, -0.138, c[2], 0.047, 0.061, 0.312, gold)
		end
	end
end

local function speaker(m, _, _, l)
	round(m, "Speaker module", 1.428 * l.sound, -0.286, 3.62, 1.139, 0.246, 1.101, 0.19, graphite)
	disc(m, "Coil", 1.424 * l.sound, -0.158, 3.575, 0.878, 0.083, alloy, metal)
	disc(m, "Coil gasket", 1.424 * l.sound, -0.105, 3.575, 0.722, 0.041, "0C2236")
	disc(m, "Magnet", 1.424 * l.sound, -0.076, 3.575, 0.466, 0.032, "436172", metal)
	for i = -1, 1 do
		disc(m, "Outlet", 1.427 * l.sound + 0.198 * i, -0.149, 4.045, 0.077, 0.075, gold)
	end
end

local function port(m, _, _, l)
	box(m, "Charge board", 0, -0.318, 3.61, 1.555, 0.206, 1.088, l.mask)
	round(m, "USB-C socket", 0, -0.205, 3.952, 1.18, 0.195, 0.856, 0.088, alloy, metal)
	box(m, "USB-C shield", 0, -0.099, 4.26, 1.101, 0.029, 0.083, "304153")
	for side = -1, 1, 2 do
		box(m, "Key slot", side * 0.352, -0.102, 3.845, 0.115, 0.041, 0.19, "38475B")
	end
end

local function button(m, _, _, l)
	round(m, "Button flex", 1.61 * l.rail, -0.183, 1.151, 0.577, 0.088, 2.155, 0.118, copper)
	box(m, "Dome switch", 1.947 * l.rail, -0.173, 1.16, 0.16, 0.13, 0.601, alloy, metal)
	for _, offset in { -0.844, 0.85 } do
		box(m, "Stiffener", 1.61 * l.rail, -0.109, 1.16 + offset, 0.535, 0.035, 0.066, gold)
	end
end

local function glass(m, job)
	round(m, "Aluminum plate", 0, -0.077, 0, 4.276, 0.065, 8.77, 0.447, "778D9A", metal)
	round(m, "Cover glass", 0, -0.031, 0, 4.29, 0.047, 8.81, 0.487, "09192E")
	round(m, "Backing", 0, -0.119, 0, 4.08, 0.028, 8.524, 0.366, "24394D")
	for side = -1, 1, 2 do
		box(m, "Shield tape", 1.873 * side, -0.131, 0, 0.116, 0.028, 7.42, "A7BEC2", metal)
	end
	round(m, "Touch IC", 0, -0.156, -2.605, 2.8, 0.052, 1.141, 0.181, "556E76", metal)
	box(m, "Flex foil", -0.402, -0.189, -1.645, 0.677, 0.044, 1.912, copper)
	box(m, "Flex foil", -1.044, -0.192, -0.995, 1.758, 0.046, 0.557, copper)
	box(m, "Shield QR", 0.536, -0.191, -2.596, 0.704, 0.034, 0.704, "B1BAB9")
	for i = 1, 9 do
		box(
			m,
			"Barcode",
			0.239 + i * 0.059,
			-0.219,
			-2.596,
			if i % 3 == 0 then 0.047 else 0.023,
			0.029,
			0.56,
			graphite
		)
	end
	return Display.new(m, job)
end

-- The rejected panel is left face down on the felt with a crossed sticker.
function Phone.spareGlass(parent)
	local m = Build.model(parent, "Removed display")
	round(m, "Delaminated rim", 0, -0.096, 0, 4.291, 0.117, 8.815, 0.481, "6B7D8D", metal)
	round(m, "Backing", 0, -0.159, 0, 4.081, 0.042, 8.529, 0.349, "1D2D43")
	box(m, "Controller", 0, -0.203, -2.573, 2.8, 0.093, 1.172, "4E6474")
	box(m, "Broken flex", -0.43, -0.238, -1.688, 0.633, 0.062, 1.751, copper)
	box(m, "Broken flex", -1.095, -0.245, -0.971, 1.832, 0.066, 0.545, copper)
	disc(m, "Reject", 0, -0.218, 1.151, 1.325, 0.069, "E95845")
	for sign = -1, 1, 2 do
		local mark = box(m, "Reject mark", 0, -0.263, 1.151, 0.82, 0.024, 0.164, "FFE8CA")
		mark.CFrame *= rot(0, sign * math.pi / 4, 0)
	end
	return m
end

local builders = {
	frame = frame,
	camera = camera,
	board = board,
	notch = notch,
	battery = battery,
	speaker = speaker,
	port = port,
	button = button,
}

function Phone.build(parent, job)
	local phone = { parts = {}, pads = {}, tabs = {}, screws = {}, contacts = {}, marks = {} }
	local device = Devices.identify(job)
	local l = Layout.forDevice(device)
	phone.layout = l
	local accent = Build.ink(job.color or device.color)
	for _, part in { "frame", "camera", "board", "notch", "battery", "speaker", "port", "button" } do
		-- A housing transfer carries its pre-installed controls and lower modules.
		local attached = job.fault == "frame"
			and (part == "button" or part == "speaker" or part == "port" or part == "notch")
		local slot = l.slots[part]
		local m = Build.model(if attached then phone.parts.frame else parent, part, cf(slot[1], -0.22, slot[2]))
		builders[part](m, accent, device, l)
		phone.parts[part] = m
		if part == job.fault then
			local x, z = slot[1], slot[2]
			if part == "frame" then
				for i, offset in { -0.25, -0.04, 0.17 } do
					local nick = box(
						m,
						"Scrape",
						-2.159,
						-0.119,
						offset + 1.64,
						0.247,
						0.036,
						0.081,
						if i == 2 then "544151" else "FAE1B9"
					)
					nick.CFrame *= rot(0, -0.46, 0)
					table.insert(phone.marks, nick)
				end
			elseif part == "button" or part == "port" then
				-- Fractured copper on the failed flex, or lint in the old socket.
				-- The reject retains these marks after the fresh part flies in.
				for i = 1, 3 do
					local mark
					if part == "button" then
						mark = box(
							m,
							"Split",
							(1.403 + i * 0.097) * l.rail,
							-0.126,
							0.796 + 0.043 * (i % 2),
							0.143,
							0.018,
							0.043,
							graphite
						)
						mark.CFrame *= rot(0, if i % 2 == 0 then 0.48 else -0.48, 0)
					else
						mark = box(
							m,
							"Debris",
							i * 0.124 - 0.369,
							-0.071,
							4.252,
							0.112,
							0.042,
							0.097,
							if i == 2 then "7E5746" else "966443"
						)
						mark.CFrame *= rot(0, i * 0.53, 0)
					end
					table.insert(phone.marks, mark)
				end
			else
				table.insert(
					phone.marks,
					disc(m, "Damage indicator", x + 0.29, -0.044, z + 0.16, 0.206, 0.03, "FF6755")
				)
			end
		end
	end
	phone.screen = Build.model(parent, "Glass")
	-- The internal album view has no display or diagnostic instrument.
	if job.fault ~= "preview" then
		phone.display = glass(phone.screen, job)
	end
	if job.fault == "display" then
		phone.old = Phone.spareGlass(parent)
	end

	for part, points in l.pads do
		local m = phone.parts[part]
		for i, pt in points do
			disc(m, "Gold land", pt[1], -0.119, pt[2], 0.391, 0.064, gold, metal)
			local blob = disc(m, "Solder", pt[1], -0.068, pt[2], 0.254, 0.058, alloy, metal)
			if job.fault == part then
				phone.pads[i] = blob
			end
		end
	end

	local shield = Build.model(parent, "Shield", cf(0, -0.056, -1.265))
	round(shield, "Connector guard", 0, -0.057, -1.265, 3.572, 0.049, 1.393, 0.213, "8BA2B3", metal)
	round(shield, "Stamped plate", 0, -0.027, -1.265, 3.422, 0.025, 1.271, 0.154, "C6D2D1", metal)
	box(shield, "Dust seal", 0, -0.01, -1.265, 2.29, 0.021, 0.841, graphite)
	stamp(
		shield,
		"Service",
		cf(0, 0.011, -1.265),
		1.959,
		0.311,
		string.upper(device.name),
		"D9F0DC",
		Enum.Font.GothamBlack
	)
	phone.shield = shield
	for i, point in l.screws do
		local x, z = point[1], point[2]
		disc(shield, "Recess", x, -0.007, z, 0.397, 0.038, graphite)
		local screw = Build.model(parent, "Screw " .. i, cf(x, 0, z))
		disc(screw, "Thread", x, -0.13, z, 0.125, 0.247, graphite, metal)
		disc(screw, "Screw head", x, 0.019, z, 0.329, 0.095, alloy, metal)
		for a = 0, 1 do
			local slot = box(screw, "Driver slot", x, 0.074, z, 0.242, 0.029, 0.058, "182431")
			slot.CFrame *= rot(0, a * math.pi / 2 + i * 0.307, 0)
		end
		phone.screws[i] = screw
	end
	for i, pt in l.tabs do
		local tab = Build.model(parent, "Pull tab " .. i, cf(pt[1], -0.096, pt[2]))
		box(tab, "Release film", pt[1], -0.104, pt[2], 0.494, 0.054, 0.508, "F9EFE1")
		for _, sign in { -1, 1 } do
			Build.line(
				tab,
				"Pull",
				v(pt[1] + sign * 0.143, -0.063, pt[2] - 0.056),
				v(pt[1], -0.063, pt[2] + 0.079),
				0.039,
				0.025,
				"E78A46"
			)
		end
		phone.tabs[i] = tab
	end
	for id, pt in l.contacts do
		local tab = Build.model(phone.parts.board, id, Phone.lidPivot(id, l))
		box(tab, "Lid", pt[1], -0.095, pt[2], 0.812, 0.056, 0.389, "BA642C")
		local cap = box(
			tab,
			"Stiffener",
			pt[1],
			-0.053,
			pt[2],
			0.684,
			0.034,
			0.253,
			if id == "power" then "F3894C" else "2C8191"
		)
		phone.contacts[id] = { model = tab, cap = cap }
	end
	if phone.parts[job.fault] and job.fault ~= "frame" then
		local reject = phone.parts[job.fault]:Clone()
		reject.Name = "Removed " .. job.fault
		if job.fault == "port" or job.fault == "button" then
			for _, p in reject:GetChildren() do
				if p.Name == "Solder" then
					p.Transparency = 1
				end
			end
		end
		reject.Parent = parent
		phone.reject = reject
	end
	return phone
end

return Phone
