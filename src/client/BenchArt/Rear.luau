-- The receiver coil and upper cover are bonded. They lift as one part.
local Build = require(script.Parent.Shape)
local box, disc, round, stamp = Build.box, Build.disc, Build.rounded, Build.stamp
local cf, v = CFrame.new, Vector3.new
local metal = Enum.Material.Metal
local Rear = {}

function Rear.shield(parent, device)
	local m = Build.model(parent, "Graphite and receiver", cf(0, -0.056, -0.68))
	round(m, "Connector cover", 0, -0.017, -1.265, 4.04, 0.03, 1.42, 0.17, "171B20")
	round(m, "Logic cover", 1, -0.019, -3.01, 2.04, 0.03, 2.36, 0.18, "171B20")
	box(m, "Bridge", 1, -0.018, -1.93, 1.96, 0.029, 0.39, "171B20")
	box(m, "Graphite", 0.99, 0.003, -2.99, 1.11, 0.022, 2.22, "303438")
	box(m, "RF foam", 0.99, 0.019, -3.74, 0.91, 0.018, 0.29, "101519")
	box(m, "Lot sticker", 0.99, 0.019, -3.21, 0.74, 0.018, 0.27, "D5DAD6")
	stamp(m, "Lot", cf(0.99, 0.035, -3.21), 0.68, 0.17, "RX  /  07", "222328", Enum.Font.Code)
	for _, s in { -1, 1 } do
		box(m, "Lock rib", 1 + s * 0.8, 0.005, -3.12, 0.06, 0.024, 0.97, "43474B")
		box(m, "Pressure strip", s * 1.34, 0.011, -1.24, 0.2, 0.024, 1.16, "373B3F")
		box(m, "Flex lead", s * 0.11, 0.018, -0.49, 0.134, 0.024, 0.47, "CA7D42", metal)
	end
	stamp(m, "Service", cf(0, 0.009, -1.41), 1.79, 0.26, string.upper(device.name), "BEC4CA")
	round(m, "Heat spreader", 0, -0.021, 1.02, 3.45, 0.029, 3.59, 0.28, "21262A")
	local z = 1.08
	disc(m, "NFC rim", 0, 0.004, z, 3.31, 0.019, "484B50")
	disc(m, "Ferrite", 0, 0.014, z, 3.24, 0.019, "10161B")
	for i = 0, 19 do
		disc(
			m,
			"Receiver winding",
			0,
			0.023 + i * 0.0026,
			z,
			3.04 - 0.065 * i,
			0.011,
			if i % 2 == 1 then "72391F" elseif i % 4 == 0 then "E4A366" else "CC7940",
			metal
		)
	end
	disc(m, "Core", 0, 0.077, z, 1.75, 0.013, "181D21")
	disc(m, "Flux sheet", 0, 0.084, z, 1.5, 0.012, "292F33")
	stamp(m, "Winding code", cf(0, 0.095, z), 0.89, 0.16, "NFC   /   RX", "989F9F", Enum.Font.Code)
	return m
end

function Rear.back(parent, device, l, accent)
	local m = Build.model(parent, "Rear glass")
	round(m, "Seal", 0, 0.109, 0, 4.34, 0.018, 8.84, 0.49, "17242C")
	round(m, "Bevel", 0, 0.135, 0, 4.41, 0.05, 8.91, 0.51, device.rim, metal)
	round(m, "Satin glass", 0, 0.167, 0, 4.34, 0.046, 8.84, 0.49, accent)
	stamp(m, "Signature", cf(0, 0.199, 3.34), 1.88, 0.279, string.upper(device.brand), "F8F7ED")
	local x, z, k = l.slots.camera[1], l.slots.camera[2], l.optics
	round(m, "Diamond cut", x, 0.219, z, 2.05, 0.085, 2.05, 0.34, device.rim, metal)
	round(m, "Optical window", x, 0.263, z, 1.98, 0.043, 1.98, 0.31, "12171E")
	for _, lens in device.lenses do
		local a, b, d = x + lens[1] * k, z + lens[2] * k, lens[3] * k
		disc(m, "Polished rim", a, 0.302, b, d + 0.023, 0.043, "70777B", metal)
		disc(m, "Light trap", a, 0.324, b, d - 0.026, 0.023, "050B10")
		disc(m, "Coating", a, 0.338, b, d * 0.78, 0.019, "1F3448")
		disc(m, "Window tint", a, 0.35, b, d * 0.67, 0.015, "090E1C")
		disc(m, "Reflection", a - d * 0.13, 0.361, b - d * 0.14, d * 0.13, 0.011, "83B7CE")
		disc(m, "Ghost", a + d * 0.19, 0.361, b + d * 0.19, d * 0.07, 0.011, "8371BF")
	end
	local f = device.flash
	disc(m, "Flash diffuser", x + f[1] * k, 0.303, z + f[2] * k, f[3] * k, 0.042, "FFF2C8")
	disc(m, "Microphone", x + 0.77, 0.299, z + 0.4, 0.083, 0.031, "05080C")
	stamp(
		m,
		"Glass code",
		cf(x + 0.411, 0.291, z + 0.73),
		0.647,
		0.109,
		"1:1.4 / ASPH",
		"D3D6D8",
		Enum.Font.Code
	)
	return m
end

function Rear.board(m, l, can, passives)
	for _, y in { -0.402, -0.273 } do
		box(m, "Logic substrate", 1.009, y, -2.636, 1.976, 0.072, 1.39, l.mask)
		box(m, "Connector substrate", 0, y, -1.312, 3.92, 0.072, 1.257, l.mask)
	end
	box(m, "Interposer", 1.01, -0.338, -2.61, 1.93, 0.066, 1.34, "AB925E", metal)
	box(m, "Interposer", 0, -0.338, -1.32, 3.88, 0.066, 1.22, "AB925E", metal)
	can(m, 1.21, -2.6, 0.82, 1.055, "ADB7BD")
	can(m, 0.411, -2.854, 0.574, 0.66, "C1C3BA")
	can(m, -0.655, -1.73, 1.454, 0.34, "B6C3C2")
	box(m, "Graphite pad", 1.21, -0.097, -2.633, 0.693, 0.038, 0.73, "2A3036")
	stamp(m, "SoC", cf(1.21, -0.069, -2.633), 0.49, 0.21, l.chip, "D1D3CE", Enum.Font.Code)
	passives(m, 1.22, -0.202, -3.223, 8, 0.098)
	passives(m, 0.68, -0.202, -1.752, 9, 0.102)
	for _, s in { -1, 1 } do
		local x = if s == 1 then 2.005 else -1.965
		Build.rod(
			m,
			"Coax",
			v(x, -0.245, -1.14),
			v(x, -0.245, 3.01),
			0.053,
			if s == 1 then "E4E8DB" else "566F87"
		)
		for _, z in { -1.14, 3.01 } do
			disc(m, "Coax snap", x, -0.211, z, 0.136, 0.09, "DFA657", metal)
			disc(m, "Socket", x, -0.159, z, 0.069, 0.022, "354559")
		end
	end
end
return Rear
