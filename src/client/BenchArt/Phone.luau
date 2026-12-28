local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
local Sculpt = require(script.Parent.Parent.Sculpt)
local Build = require(script.Parent.Shape)
local Display = require(script.Parent.Display)
local Rear = require(script.Parent.Rear)
local box, disc, round, stamp = Build.box, Build.disc, Build.rounded, Build.stamp
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local alloy, gold, graphite, copper = "BFCED5", "F7C16D", "263446", "CE753E"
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
	local lift = if l.rear then 0.237 else 0
	local shine = accent:Lerp(Build.ink("FFF6D9"), 0.52)
	round(m, "Edge shade", 0.101, -0.786, 0.106, 4.764, 0.019, 9.272, 0.616, "10464B")
	round(m, "Contact shade", 0.074, -0.775, 0.064, 4.619, 0.021, 9.122, 0.57, "10333C")
	round(m, "Lower chamfer", 0, -0.745, 0, 4.4, 0.134, 8.91, 0.53, shade, metal)
	round(m, "Housing", 0, -0.643, 0, 4.5, 0.13, 9, 0.55, accent)
	round(m, "Inner tub", 0, -0.527, 0, 4.27, 0.105, 8.76, 0.45, "182733")
	for side = -1, 1, 2 do
		box(m, "Long bezel", side * 2.168, -0.36 + lift / 2, 0, 0.162, 0.438 + lift, 8.05, accent, metal)
		box(m, "Rim", side * 2.158, -0.135 + lift, 0, 0.048, 0.018, 8, shine)
		box(m, "End bezel", 0, -0.36 + lift / 2, side * 4.414, 3.59, 0.438 + lift, 0.17, accent, metal)
		box(m, "Rim", 0, -0.135 + lift, side * 4.414, 3.59, 0.018, 0.043, shine)
		for endSign = -1, 1, 2 do
			local prev
			for i = 0, 6 do
				local a = i * math.pi / 12
				local point = v(
					side * (1.76 + 0.409 * math.cos(a)),
					-0.363 + lift / 2,
					endSign * (4 + 0.41 * math.sin(a))
				)
				if prev then
					Build.line(m, "Rounded bezel", prev, point, 0.165, 0.44 + lift, accent, metal)
				end
				prev = point
			end
			box(
				m,
				"Antenna seam",
				side * 2.178,
				-0.354 + lift / 2,
				endSign * 3.14,
				0.157,
				0.437 + lift,
				0.055,
				shine
			)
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

-- Each pouch has a bright folded foil edge below the dark shrink-wrap.
local function pouch(m, x, z, w, d, skin)
	round(m, "Crimped edge", x, -0.324, z, w, 0.201, d, 0.11, "7B8282", metal)
	round(m, "Cell laminate", x, -0.261, z, w - 0.063, 0.213, d - 0.083, 0.093, skin)
	for _, s in { -1, 1 } do
		box(m, "Fold", x + s * (w / 2 - 0.085), -0.149, z, 0.038, 0.018, d - 0.32, "515C66")
	end
end

local function winding(m, x, z, d, shield, loop)
	disc(m, "Ferrite", x, -0.133, z, d, 0.033, "11181F")
	-- Each disc masks the centre of the previous turn. Narrow alternating
	-- insulator and copper bands produce a single concentric winding.
	for i = 1, 12 do
		disc(
			m,
			"Induction winding",
			x,
			-0.123 + i * 0.004,
			z,
			d * (0.966 - i * 0.033),
			0.018,
			if i % 2 == 0 then "642E22" elseif loop then "C89354" else "BB6A43",
			metal
		)
	end
	disc(m, "Ferrite core", x, -0.071, z, d * 0.554, 0.022, "202630")
	for _, s in { -1, 1 } do
		box(m, "Winding tap", x + s * 0.071, -0.108, z - d / 2 - 0.104, 0.102, 0.019, 0.287, shield, metal)
	end
	if loop then
		for i = 0, 7 do
			local a = math.pi * i / 4
			local tab = box(
				m,
				"Flux guide",
				x + math.cos(a) * d * 0.492,
				-0.099,
				z + math.sin(a) * d * 0.492,
				0.115,
				0.044,
				0.238,
				"4D5965",
				metal
			)
			tab.CFrame *= rot(0, -a, 0)
		end
	end
end

local function battery(m, _, device, l)
	local x, r = l.slots.battery[1], l.rail
	local skin = ({ "20252D", "25333F", "232628", "292534", "193139", "262B36" })[l.revision]
	local coil = l.cell == "coil" or l.cell == "loop"
	local twin = l.cell == "twin"
	local stepped = l.cell == "stepped"
	local split = l.cell == "split"
	-- A narrow neck clears the screw posts on the connector bridge.
	box(m, "Cell protection PCB", x + 0.18 * r, -0.317, -0.612, 1.51, 0.181, 0.34, l.mask)
	box(m, "Thermistor", x + 0.55 * r, -0.204, -0.64, 0.31, 0.083, 0.204, graphite)
	box(m, "Power flex", l.contacts.power[1], -0.176, -0.833, 0.411, 0.059, 0.674, copper)
	for i = -1, 1 do
		box(m, "Bus", l.contacts.power[1] + i * 0.092, -0.141, -0.79, 0.034, 0.016, 0.404, gold)
	end
	if l.rear then
		if l.centered then
			for _, side in { -1, 1 } do
				pouch(m, x + side * 0.831, 1.21, 1.614, 3.56, skin)
			end
			box(m, "Cell bridge", x, -0.143, 2.591, 0.645, 0.037, 0.168, copper, metal)
		else
			pouch(m, x, 1.21, 3.276, 3.56, skin)
		end
		box(m, "Top seam", x, -0.139, -0.441, 2.998, 0.024, 0.143, "101719")
		stamp(
			m,
			"Cell rating",
			cf(x - 0.146, -0.105, 0.591),
			2.051,
			0.177,
			if l.centered then "2 x 2540 mAh   /   19.66 Wh" else "4880 mAh   /   18.89 Wh",
			"CBD0CE",
			Enum.Font.Code
		)
		stamp(
			m,
			"Safety",
			cf(x - 0.146, -0.105, 1.814),
			1.989,
			0.109,
			"DO NOT BEND OR PUNCTURE",
			"B1BCC5",
			Enum.Font.Code
		)
	elseif twin then
		for _, s in { -1, 1 } do
			pouch(m, x + s * 0.709, 1.21, 1.365, 3.56, skin)
			for i = -1, 1 do
				box(m, "Cell weld", x + s * 0.709 + i * 0.18, -0.141, 2.24, 0.117, 0.027, 0.104, alloy, metal)
			end
		end
	elseif split then
		pouch(m, x, 0.092, 2.814, 1.319, skin)
		pouch(m, x, 1.898, 2.814, 2.172, skin)
		for _, s in { -1, 1 } do
			box(m, "Series link", x + s * 0.884, -0.144, 0.767, 0.263, 0.038, 0.361, copper, metal)
			box(m, "Jumper", x + s * 0.884, -0.119, 0.767, 0.174, 0.021, 0.324, gold, metal)
		end
	elseif stepped then
		pouch(m, x - 0.35 * r, 1.21, 2.096, 3.56, skin)
		pouch(m, x + 1.06 * r, 1.79, 0.661, 2.399, "3D3B46")
		box(m, "Cell bridge", x + 0.76 * r, -0.143, 1.94, 0.53, 0.026, 0.18, copper)
	else
		pouch(m, x, 1.21, 2.817, 3.56, skin)
	end
	local labelX = x - (if stepped then 0.28 elseif coil then 0 else 0.146) * r
	local labelZ = if l.rear then 0.093 elseif coil then -0.185 elseif twin then 0.34 else 0.116
	local band = if stepped then 1.77 else 2.12
	box(m, "Pack label", labelX, -0.139, labelZ, band, 0.024, if coil then 0.36 else 0.652, "303944")
	stamp(
		m,
		"Manufacturer",
		cf(labelX, -0.114, labelZ - (if coil then 0 else 0.124)),
		band - 0.22,
		0.235,
		string.upper(device.brand),
		"E0E5E1",
		Enum.Font.GothamBold
	)
	if not coil then
		stamp(
			m,
			"Pack code",
			cf(labelX, -0.115, labelZ + 0.177),
			band - 0.179,
			0.144,
			"Li-ion  " .. l.chip .. " / " .. (if l.cell == "pouch" then "1S" else "2S"),
			"B8C4CF",
			Enum.Font.Code
		)
	end
	local cx = if coil then x else labelX
	local z = if coil then 1.313 elseif split then 1.501 else 1.39
	if coil then
		winding(m, x, z, if l.cell == "loop" then 1.864 else 2.07, l.shield, l.cell == "loop")
	else
		-- Serial strip and fine print remain visible
		-- as geometry in the album's viewport without SurfaceGui support.
		local codeX = labelX - 0.053 * r
		box(m, "Serial label", codeX, -0.127, 2.003, 1.157, 0.034, 0.27, "CBD1C9")
		for i = 1, 14 do
			box(
				m,
				"Serial bar",
				codeX + (i - 7.5) * 0.074,
				-0.103,
				2.003,
				if (i + l.revision) % 3 == 0 then 0.06 else 0.029,
				0.021,
				0.218,
				"1E2A34"
			)
		end
		for i, w in { 1.17, 0.96, 1.024 } do
			box(m, "Rating", codeX + (w - 1.17) / 2, -0.124, 0.68 + i * 0.084, w, 0.024, 0.033, "919FAA")
		end
	end
	local printY = if coil then -0.056 else -0.136
	disc(m, "Insulator", cx, printY, z, 0.724, 0.045, "111B24")
	local zigzag = { { 0.155, -0.273 }, { -0.093, 0 }, { 0.093, 0 }, { -0.156, 0.26 } }
	for i = 2, #zigzag do
		local a, b = zigzag[i - 1], zigzag[i]
		Build.line(
			m,
			"Warning",
			v(cx + a[1], printY + 0.031, z + a[2]),
			v(cx + b[1], printY + 0.031, z + b[2]),
			0.073,
			0.014,
			"F2CF79"
		)
	end
	-- The folded tail belongs to the cell and travels with it. Leave the
	-- gap between the pull tabs clear for the release animation.
	local lane = if l.rear then 1.37 elseif stepped then 0.515 elseif coil then 1.177 else 1.138
	local bx = x + r * lane
	local finish = if l.rear then 1.97 elseif coil then 2.119 else 2.333
	if stepped then
		finish = 1.486
	end
	local start = -0.481
	box(m, "Monitoring flex", bx, -0.113, (finish + start) / 2, 0.225, 0.04, finish - start, "A35C32")
	box(m, "Flex insulator", bx, -0.089, (finish + start) / 2, 0.151, 0.023, finish - start - 0.122, "211F24")
	local busX = x + r * 0.39
	box(m, "Folded tail", (bx + busX) / 2, -0.113, start, math.abs(bx - busX) + 0.224, 0.042, 0.186, copper)
	box(m, "Bond pad", busX, -0.119, start - 0.068, 0.17, 0.107, 0.149, gold, metal)
	box(m, "NTC pad", bx, -0.095, finish, 0.291, 0.045, 0.209, l.shield, metal)
	box(m, "Thermistor", bx, -0.065, finish, 0.176, 0.028, 0.111, graphite)
end

-- Build in the same plane for both the cartridge and the larger rear cover.
local function mount(m, device, x0, y, z0, k, accent, extension)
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
end

function Phone.optics(m, device, x0, y, z0, k, accent, extension)
	mount(m, device, x0, y, z0, k, accent, extension)
	local cluster, extra = device.cluster, extension or 0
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
	local x, z, k = l.slots.camera[1], l.slots.camera[2], l.optics
	if l.rear then
		round(m, "OIS cage", x, -0.324, z, l.cageWidth, 0.211, l.cageHeight, 0.185, "41494C", metal)
		for _, lens in device.lenses do
			local a, b, d = x + lens[1] * k, z + lens[2] * k, lens[3] * k
			disc(m, "Actuator", a, -0.194, b, d, 0.111, "14191F")
			disc(m, "Barrel", a, -0.134, b, d, 0.097, "4C555D", metal)
			disc(m, "Baffle", a, -0.077, b, d * 0.91, 0.042, "080E15")
			disc(m, "Optical stack", a, -0.042, b, d * 0.68, 0.037, "21415D")
			disc(m, "Iris", a, -0.018, b, d * 0.46, 0.022, "0A1122")
			disc(m, "Bloom", a - d * 0.099, -0.001, b - d * 0.137, d * 0.128, 0.014, "81E0DD")
			disc(m, "Glint", a + d * 0.18, -0.001, b + d * 0.147, d * 0.071, 0.014, "B9B4FD")
		end
		if device.cluster == "stack" or device.cluster == "spine" then
			local bx = x + 0.42 * k
			box(m, "Image link", bx, -0.204, z + 0.47 * k, 0.332, 0.052, 0.62, copper)
			box(m, "OIS driver", bx, -0.16, z + 0.47 * k, 0.253, 0.059, 0.369, "131E26")
			for i = -1, 1 do
				box(m, "Bond finger", bx + i * 0.089, -0.172, z + 0.71 * k, 0.041, 0.021, 0.083, gold)
			end
		end
		local fx, fz = x + device.flash[1] * k, z + device.flash[2] * k
		local flash = device.flash[3] * k
		box(m, "Flash flex", fx, -0.175, fz, flash, 0.106, flash, copper)
		disc(m, "Reflector", fx, -0.124, fz, flash, 0.107, alloy, metal)
		disc(m, "Emitter", fx, -0.068, fz, flash * 0.8, 0.035, "FFF1C4")
		return
	end
	round(m, "Optics mount", x, -0.33, z, 1.6 * k, 0.21, 2.01 * k, 0.17, "48545E", metal)
	local housing = Build.model(m, "OIS carriage", cf(x, 0, z))
	Phone.optics(housing, device, x, -0.269, z, k, accent)
	-- All lens parts are symmetric along local Z. Reflect X in the
	-- cartridge, retaining a right-handed basis for each individual part.
	local function mirror(vector)
		return v(-vector.X, vector.Y, vector.Z)
	end
	for _, part in housing:GetChildren() do
		local pose = part.CFrame
		part.CFrame =
			CFrame.fromMatrix(v(2 * x - pose.X, pose.Y, pose.Z), mirror(pose.XVector), mirror(pose.YVector))
	end
end

local function notch(m, _, device, l)
	local x, z = l.slots.notch[1], l.slots.notch[2]
	local kind = device.cutout
	round(m, "Sensor carrier", x, -0.29, z, l.sensorWidth, 0.245, l.sensorHeight, 0.121, graphite)
	local function lens(pos, d)
		disc(m, "Lens barrel", pos, -0.165, z, d, 0.111, "6A777F", metal)
		disc(m, "Aperture", pos, -0.105, z, d * 0.84, 0.037, "0C1522")
		disc(m, "Glass", pos, -0.081, z, d * 0.50, 0.02, "233F5D")
		disc(m, "Glint", pos + 0.036, -0.068, z - 0.034, d * 0.19, 0.011, "80C2E1")
	end
	if l.rear then
		if l.centered then
			lens(x - 0.197, 0.419)
			box(m, "Receiver", x + 0.229, -0.135, z, 0.317, 0.089, 0.476, alloy, metal)
			box(m, "Mesh", x + 0.229, -0.083, z, 0.226, 0.027, 0.392, "1B2229")
			return
		end
		lens(x - 0.253, 0.472)
		box(m, "Receiver", x + 0.242, -0.135, z, 0.412, 0.089, 0.476, alloy, metal)
		for i = -1, 1 do
			box(m, "Filter", x + 0.242, -0.083, z + i * 0.073, 0.282, 0.027, 0.032, "1B2229")
		end
		return
	elseif kind == "dual" then
		lens(-0.18, 0.33)
		lens(0.18, 0.33)
	elseif kind == "pill" then
		lens(0.33, 0.34)
		lens(-0.21, 0.26)
	elseif kind == "corner" then
		lens(-1.55, 0.49)
	else
		lens(if kind == "notch" then -0.59 else 0, if l.centered then 0.36 else 0.5)
	end
	if not l.centered then
		local ear = if kind == "corner" then -0.35 else -1.32
		box(m, "Receiver shield", ear, -0.15, z, 0.82, 0.066, 0.47, l.shield, metal)
		box(m, "Earpiece", ear, -0.11, z, 0.67, 0.035, 0.28, "12171C")
		for i = -3, 3 do
			box(m, "Filter", ear + i * 0.086, -0.088, z, 0.028, 0.019, 0.245, "697780")
		end
		box(m, "Signal flex", -0.78, -0.257, -3.24, 0.38, 0.048, 0.39, copper)
		for i = 1, 3 do
			box(m, "Receiver contact", -0.7 - i * 0.04, -0.228, -3.24, 0.02, 0.016, 0.31, gold)
		end
	else
		local lead = if kind == "corner" then -1 else 1
		box(m, "Signal link", lead * 1.09, -0.315, z, 0.79, 0.072, 0.21, copper)
		box(m, "Signal return", lead * 1.14, -0.315, -3.54, 0.27, 0.072, 0.93, copper)
		if kind == "corner" then
			box(m, "Selfie bracket", -1.55, -0.27, z, 0.61, 0.24, 0.56, graphite)
		end
	end
end

-- A row of ceramic passives with tinned ends and a coloured dielectric.
local function passives(m, x, y, z, count, pitch)
	for i = 1, count do
		local at = x + (i - (count + 1) / 2) * pitch
		box(m, "Solder ends", at, y, z, 0.065, 0.033, 0.145, alloy, metal)
		box(m, "MLCC", at, y + 0.014, z, 0.067, 0.039, 0.081, if i % 3 == 0 then "282D33" else "B78E62")
	end
end

local function can(m, x, z, w, d, tint)
	round(m, "EMI fence", x, -0.19, z, w, 0.094, d, 0.045, "6B777B", metal)
	box(m, "Stamped cover", x, -0.134, z, w - 0.058, 0.03, d - 0.055, tint, metal)
	box(m, "Fold line", x, -0.113, z + d / 2 - 0.089, w - 0.15, 0.012, 0.023, "68767D")
	for _, s in { -1, 1 } do
		disc(m, "Spot weld", x + s * (w / 2 - 0.09), -0.113, z - d / 2 + 0.084, 0.064, 0.016, "6D7986", metal)
	end
end

local function board(m, _, _, l)
	local x, z, r = l.cpu, -2.51, l.rail
	local short = l.package == "split"
	local pair = l.package == "pair"
	local w = if l.centered then 0.936 elseif pair then 0.992 else 1.121
	if l.rear then
		Rear.board(m, l, can, passives)
	else
		-- Follow the cutout for the lens cartridge rather than spanning it.
		if l.centered then
			for _, s in { -1, 1 } do
				box(m, "Optics wing", 1.375 * s, -0.337, -2.51, 1.279, 0.20, 1.303, l.mask)
			end
			can(m, -x, z, 1.017, 0.891, l.shield)
			for i = -2, 2 do
				box(m, "Vent", -x + 0.118 * i, -0.104, z, 0.05, 0.023, 0.478, graphite)
			end
		else
			box(m, "Main board", -0.725, -0.337, -2.59, 2.56, 0.20, 1.28, l.mask)
			local rx = if pair then -0.131 else -1.512
			if short then
				can(m, rx, -2.764, 0.836, 0.61, l.shield)
				passives(m, rx, -0.198, -2.312, 6, 0.116)
				box(m, "PMIC", rx, -0.173, -2.121, 0.789, 0.122, 0.164, "19242D")
			elseif pair then
				for _, s in { -1, 1 } do
					local px = rx + 0.265 * s
					box(m, "RF module", px, -0.183, -2.602, 0.448, 0.107, 0.701, "141F25")
					box(m, "Heat spreader", px, -0.117, -2.617, 0.363, 0.045, 0.542, l.shield, metal)
					passives(m, px, -0.202, -2.108, 4, 0.113)
				end
			else
				can(m, rx, z, 0.813, 0.964, l.shield)
				stamp(
					m,
					"RF revision",
					cf(rx, -0.093, z),
					0.51,
					0.173,
					l.chip .. " RF",
					"505C67",
					Enum.Font.Code
				)
				for i = -2, 2 do
					disc(m, "Vent", rx + 0.098 * i, -0.103, z + 0.186, 0.05, 0.03, graphite)
				end
			end
		end
		-- The frame posts occupy the ends of the connector bridge.
		box(m, "Connector bridge", 0, -0.337, -1.336, 3.64, 0.198, 1.245, l.mask)
		local lane = if short then 0.613 elseif pair then 0.828 else 1.117
		box(m, "Spine", r * (2.03 - lane / 2), -0.337, -0.463, lane, 0.2, 0.91, l.mask)
		if l.cell == "stepped" then
			can(m, r * 0.658, -0.034, 0.711, 0.917, l.shield)
			box(m, "Shield substrate", r * 0.946, -0.337, -0.04, 1.379, 0.198, 0.94, l.mask)
		end
		if short then
			box(m, "FPC bridge", r * 1.51, -0.354, 1.192, 0.81, 0.073, 2.465, "202936")
			box(m, "Secondary board", r * 1.485, -0.337, 2.543, 1.108, 0.2, 0.853, l.mask)
		else
			box(m, "Side board", r * 1.486, -0.337, 1.48, 1.095, 0.2, 2.966, l.mask)
		end
		-- Processor module, registration dot, thermal pad, bond pads and test header.
		can(m, x, z, w, 0.925, l.shield)
		box(m, "SoC package", x, -0.1, z, w - 0.228, 0.052, 0.589, "151E27")
		box(m, "Cut graphite", x, -0.067, z, w - 0.315, 0.024, 0.471, if pair then "263743" else "30353D")
		disc(m, "Pin one", x - w / 2 + 0.211, -0.046, z - 0.156, 0.059, 0.019, gold)
		stamp(m, "Core", cf(x, -0.04, z), 0.507, 0.213, l.chip, "E0E7E5", Enum.Font.Code)
		for sign = -1, 1, 2 do
			passives(m, x, -0.193, z + sign * 0.542, 7, w / 8)
		end
		for _, s in { -1, 1 } do
			for i = 0, 2 do
				disc(m, "Test point", s * (1.036 + i * 0.123), -0.214, -1.748, 0.073, 0.062, gold, metal)
			end
		end
		passives(m, 0, -0.184, -1.719, 5, 0.108)
		if l.package == "stack" then
			box(m, "Memory fence", r * 1.107, -0.196, 1.042, 0.302, 0.078, 2.372, l.shield, metal)
			for i = 0, 2 do
				local mz = 0.237 + i * 0.778
				box(m, "Memory", r * 1.109, -0.134, mz, 0.252, 0.057, 0.646, "19232C")
				box(m, "Lot code", r * 1.112, -0.099, mz - 0.143, 0.119, 0.023, 0.032, "AAB3AC")
			end
		else
			-- Two shielded antenna feeds run from the transceiver down to the
			-- charge board. Their outer braid is separate from the central ribbon.
			for i = 0, 1 do
				local px = r * (1.025 + i * 0.153)
				Build.rod(
					m,
					"Antenna cable",
					v(px, -0.166, -0.333),
					v(px, -0.166, 2.36),
					0.062,
					if i == 0 then "E4E2D8" else "212631"
				)
				for _, endZ in { -0.333, 2.36 } do
					disc(m, "Coax jack", px, -0.167, endZ, 0.139, 0.102, gold, metal)
					disc(m, "Snap cap", px, -0.109, endZ, 0.092, 0.026, alloy, metal)
				end
			end
		end
		local bx = r * 1.509
		if l.package ~= "stack" then
			box(m, "Coax header", r * 1.111, -0.318, -0.352, 0.357, 0.18, 0.318, l.mask)
			box(m, "Header neck", r * 1.131, -0.328, -0.579, 0.243, 0.164, 0.278, l.mask)
		end
		box(m, "Dock IC", bx, -0.177, 2.641, 0.431, 0.118, 0.302, "171F27")
		passives(m, bx, -0.18, 2.882, 6, 0.108)
		box(m, "RF switch", r * 1.88, -0.186, 2.62, 0.143, 0.089, 0.492, l.shield, metal)
	end
	for _, s in { -1, 1 } do
		local px = s * 1.319
		box(m, "Signal bus", px, -0.224, -1.255, 0.176, 0.03, 0.566, "142831")
		for i = -2, 2 do
			box(m, "Contact", px, -0.195, -1.255 + i * 0.103, 0.117, 0.038, 0.052, gold, metal)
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
	for _, sign in { -1, 1 } do
		disc(m, "Speaker rivet", 1.424 * l.sound + sign * 0.416, -0.146, 3.247, 0.107, 0.055, gold, metal)
		box(m, "Magnet slot", 1.424 * l.sound + sign * 0.076, -0.054, 3.575, 0.039, 0.022, 0.247, "1B2D39")
	end
	for i = -1, 1 do
		disc(m, "Outlet", 1.427 * l.sound + 0.198 * i, -0.149, 4.045, 0.077, 0.075, gold)
	end
end

local function port(m, _, _, l)
	round(m, "Charging daughterboard", 0, -0.322, 3.645, 1.61, 0.201, 1.134, 0.092, l.mask)
	local r = l.rail
	-- A low flex joins the dock to the bottom of the board, beyond the
	-- release tabs. It travels with the replaceable USB-C assembly.
	if l.rear then
		box(m, "Dock wing", 0, -0.345, 3.036, 3.938, 0.099, 0.084, l.mask)
		box(m, "Uplink flex", 0.47, -0.442, 1.132, 0.411, 0.024, 3.948, copper)
	else
		Build.line(
			m,
			"Dock flex",
			v(0.61 * r, -0.256, 3.198),
			v(1.151 * r, -0.256, 2.852),
			0.149,
			0.049,
			copper
		)
		box(m, "Connector", r * 1.108, -0.19, 2.85, 0.26, 0.079, 0.221, "222E39")
		for j = -1, 1 do
			box(m, "Dock finger", r * 1.108 + j * 0.063, -0.14, 2.85, 0.032, 0.034, 0.146, gold)
		end
	end
	for i = -5, 5 do
		box(m, "Socket pin", i * 0.069, -0.17, 3.558, 0.038, 0.058, 0.093, gold, metal)
	end
	round(m, "USB-C socket", 0, -0.205, 3.988, 1.123, 0.195, 0.763, 0.083, "87949C", metal)
	box(m, "Shield", 0, -0.099, 3.932, 1.054, 0.033, 0.572, alloy, metal)
	box(m, "Throat", 0, -0.094, 4.275, 1.02, 0.036, 0.109, "18252B")
	box(m, "Tongue", 0, -0.068, 4.277, 0.704, 0.021, 0.036, "8799A7")
	for side = -1, 1, 2 do
		box(m, "Locking slot", side * 0.337, -0.076, 3.883, 0.116, 0.021, 0.189, "414E54")
		box(m, "Seat", side * 0.646, -0.193, 3.936, 0.123, 0.069, 0.447, l.shield, metal)
		disc(m, "Dock rivet", side * 0.683, -0.132, 3.662, 0.109, 0.075, gold, metal)
	end
	stamp(m, "Port code", cf(0, -0.069, 3.971), 0.425, 0.148, l.chip, "3A4554", Enum.Font.Code)
end

local function button(m, _, _, l)
	if l.rear then
		round(m, "Switch ribbon", 1.79, -0.176, 1.151, 0.428, 0.088, 2.223, 0.095, copper)
		box(m, "Key dome", 1.997, -0.155, 1.16, 0.121, 0.122, 0.51, alloy, metal)
		box(m, "Switch bus", 1.79, -0.121, 1.151, 0.271, 0.032, 2.099, "513426")
		return
	end
	round(m, "Button flex", 1.61 * l.rail, -0.183, 1.151, 0.577, 0.088, 2.155, 0.118, copper)
	for _, sign in { -1, 1 } do
		box(m, "Etch", 1.61 * l.rail + sign * 0.242, -0.134, 1.151, 0.016, 0.014, 1.791, "834834")
	end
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
							l.slots.button[1] + (i - 2) * 0.097 * l.rail,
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
	if job.fault == "display" or job.shattered then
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

	local shield
	if l.rear then
		shield = Rear.shield(parent, device, l)
		if job.fault ~= "preview" then
			phone.back = Rear.back(parent, device, l, accent, mount)
		end
	else
		shield = Build.model(parent, "Shield", cf(0, -0.056, -1.265))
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
	end
	phone.shield = shield
	for i, point in l.screws do
		local x, z = point[1], point[2]
		disc(shield, "Recess", x, -0.007, z, 0.397, 0.038, graphite)
		disc(shield, "Countersink", x, 0.014, z, 0.362, 0.014, "070D12")
		local screw = Build.model(parent, "Screw " .. i, cf(x, 0, z))
		disc(screw, "Thread", x, -0.13, z, 0.125, 0.247, graphite, metal)
		local phase = i * 0.307
		local slotted = i % 2 == 0
		screw:SetAttribute("Slotted", slotted)
		local recessed = Sculpt.fastener(screw, cf(x, 0.037, z) * rot(0, phase, 0), slotted)
		if not recessed then
			disc(screw, "Screw head", x, 0.034, z, 0.329, 0.077, alloy, metal)
			disc(screw, "Bevel", x, 0.076, z, 0.285, 0.016, "909FAB", metal)
		end
		for a = 0, (if slotted then 0 else 1) do
			local y = if recessed then 0.056 else 0.085
			local slot = box(screw, "Driver slot", x, y, z, 0.236, 0.004, 0.059, "182431")
			slot.CFrame *= rot(0, a * math.pi / 2 + phase, 0)
		end
		phone.screws[i] = screw
	end
	for i, pt in l.tabs do
		local tab = Build.model(parent, "Pull tab " .. i, cf(pt[1], -0.096, pt[2]))
		if l.rear then
			box(tab, "Release film", pt[1], -0.117, pt[2], 0.856, 0.045, 0.719, "F5A34B")
			box(tab, "Grip", pt[1], -0.091, pt[2], 0.787, 0.023, 0.55, "FFF3DE")
			stamp(tab, "Tab number", cf(pt[1] - 0.264, -0.068, pt[2]), 0.14, 0.17, tostring(i), "9E472A")
		else
			box(tab, "Release film", pt[1], -0.104, pt[2], 0.494, 0.054, 0.508, "F9EFE1")
		end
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
