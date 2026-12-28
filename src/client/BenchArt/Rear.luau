-- The receiver coil and upper cover are bonded. They lift as one part.
local Build = require(script.Parent.Shape)
local Sculpt = require(script.Parent.Parent.Sculpt)
local box, disc, round, stamp = Build.box, Build.disc, Build.rounded, Build.stamp
local cf, v = CFrame.new, Vector3.new
local metal = Enum.Material.Metal
local Rear = {}

function Rear.shield(parent, device, l)
	local m = Build.model(parent, "Graphite and receiver", cf(0, -0.056, -0.68))
	round(m, "Connector cover", 0, -0.017, -1.265, 4.04, 0.03, 1.42, 0.17, "171B20")
	local x = if l.centered then 1.52 else 1
	for _, side in (if l.centered then { -1, 1 } else { 1 }) do
		local cx = side * x
		local width = if l.centered then 1 else 2.04
		round(m, "Logic cover", cx, -0.019, -3.01, width, 0.03, 2.36, 0.18, "171B20")
		box(m, "Bridge", cx, -0.018, -1.93, width - 0.08, 0.029, 0.39, "171B20")
		box(m, "Graphite", cx, 0.003, -2.99, width * 0.61, 0.022, 2.22, "303438")
		box(m, "RF foam", cx, 0.019, -3.62, width * 0.51, 0.018, 0.23, "101519")
		box(m, "Lot sticker", cx, 0.019, -2.62, 0.74, 0.018, 0.27, "D5DAD6")
		stamp(
			m,
			"Lot",
			cf(cx, 0.035, -2.62),
			0.68,
			0.17,
			(if side == 1 then "RX / " else "RF / ") .. l.chip,
			"222328",
			Enum.Font.Code
		)
		for _, sign in { -1, 1 } do
			box(m, "Lock rib", cx + sign * width * 0.4, 0.005, -2.48, 0.06, 0.024, 0.68, "43474B")
		end
	end
	for _, s in { -1, 1 } do
		box(m, "Pressure strip", s * 1.34, 0.011, -1.24, 0.2, 0.024, 1.16, "373B3F")
	end
	stamp(m, "Service", cf(0, 0.009, -1.41), 1.79, 0.26, string.upper(device.name), "BEC4CA")
	round(m, "Heat spreader", 0, -0.021, 1.02, 3.45, 0.029, 3.59, 0.28, "21262A")
	local z = 1.08
	round(m, "Polyimide feed", 0, 0.017, z - 1.63, 0.46, 0.024, 0.64, 0.08, "8A4A23")
	for _, s in { -1, 1 } do
		box(m, "Conductor trace", s * 0.085, 0.031, z - 1.66, 0.043, 0.005, 0.38, "DA995E", metal)
		box(m, "Gold contact", s * 0.085, 0.033, z - 1.83, 0.10, 0.008, 0.12, "E9BF73", metal)
	end
	disc(m, "Graphite carrier", 0, 0.006, z, 3.29, 0.018, "535B60")
	disc(m, "Ferrite backing", 0, 0.018, z, 3.20, 0.014, "161C22")
	if not Sculpt.receiver(m, cf(0, 0.042, z)) then
		for i = 0, 13 do
			disc(m, "Receiver winding", 0, 0.024 + i * 0.003, z, 3 - 0.092 * i, 0.006,
				if i % 2 == 0 then "C38357" else "35231C", metal)
		end
	end
	disc(m, "Center insulation", 0, 0.058, z, 1.51, 0.013, "202A32")
	stamp(m, "Receiver marking", cf(0, 0.068, z - 0.018), 0.68, 0.31, "RX", "82959D", Enum.Font.GothamMedium)
	box(m, "Receiver index", 0, 0.067, z + 0.25, 0.28, 0.003, 0.023, "566872")
	return m
end

function Rear.back(parent, device, l, accent, mount)
	local m = Build.model(parent, "Rear glass")
	round(m, "Seal", 0, 0.109, 0, 4.34, 0.018, 8.84, 0.49, "17242C")
	round(m, "Bevel", 0, 0.135, 0, 4.41, 0.05, 8.91, 0.51, device.rim, metal)
	round(m, "Satin glass", 0, 0.167, 0, 4.34, 0.046, 8.84, 0.49, accent)
	stamp(m, "Signature", cf(0, 0.199, 3.34), 1.88, 0.279, string.upper(device.brand), "F8F7ED")
	local x, z, k = l.slots.camera[1], l.slots.camera[2], l.optics
	if device.cluster == "square" then
		round(m, "Diamond cut", x, 0.219, z, 2.05, 0.085, 2.05, 0.34, device.rim, metal)
		round(m, "Optical window", x, 0.263, z, 1.98, 0.043, 1.98, 0.31, "12171E")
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
	else
		mount(m, device, x, 0.218, z, k, accent)
	end
	for _, lens in device.lenses do
		local a, b, d = x + lens[1] * k, z + lens[2] * k, lens[3] * k
		disc(m, "Polished rim", a, 0.25, b, d, 0.147, "70777B", metal)
		disc(m, "Light trap", a, 0.324, b, d - 0.026, 0.023, "050B10")
		disc(m, "Coating", a, 0.338, b, d * 0.78, 0.019, "1F3448")
		disc(m, "Window tint", a, 0.35, b, d * 0.67, 0.015, "090E1C")
		disc(m, "Reflection", a - d * 0.13, 0.361, b - d * 0.14, d * 0.13, 0.011, "83B7CE")
		disc(m, "Ghost", a + d * 0.19, 0.361, b + d * 0.19, d * 0.07, 0.011, "8371BF")
	end
	local f = device.flash
	disc(m, "Flash diffuser", x + f[1] * k, 0.25, z + f[2] * k, f[3] * k, 0.148, "FFF2C8")
	return m
end

function Rear.board(m, l, can, passives)
	local function sandwich(x, width)
		for _, y in { -0.402, -0.273 } do
			box(m, "Logic substrate", x, y, -2.636, width, 0.072, 1.39, l.mask)
		end
		box(m, "Interposer", x, -0.338, -2.61, width - 0.04, 0.066, 1.34, "AB925E", metal)
	end
	for _, y in { -0.402, -0.273 } do
		box(m, "Connector substrate", 0, y, -1.312, 3.92, 0.072, 1.257, l.mask)
	end
	box(m, "Interposer", 0, -0.338, -1.32, 3.88, 0.066, 1.22, "AB925E", metal)
	if l.centered then
		sandwich(-1.51, 0.98)
		sandwich(1.51, 0.98)
		can(m, -1.51, -2.454, 0.823, 0.847, l.shield)
		for i = -2, 2 do
			box(m, "Vent", -1.51 + i * 0.11, -0.11, -2.46, 0.046, 0.021, 0.412, "242D34")
		end
		passives(m, -1.271, -0.202, -3.124, 4, 0.092)
		box(m, "RF tail", 1.465, -0.307, -3.662, 0.587, 0.069, 0.753, "BD7139")
		for i = -1, 1 do
			disc(m, "Gold land", 1.412 + i * 0.128, -0.237, -3.78, 0.099, 0.082, "E6B95D", metal)
		end
	else
		sandwich(1.009, 1.976)
		can(m, 0.411, -2.854, 0.574, 0.66, l.shield)
	end
	local cpu = l.cpu
	can(m, cpu, -2.6, 0.82, 1.055, l.shield)
	can(m, -0.655, -1.73, 1.454, 0.34, "B6C3C2")
	box(m, "Graphite pad", cpu, -0.097, -2.633, 0.693, 0.038, 0.73, "2A3036")
	stamp(m, "SoC", cf(cpu, -0.069, -2.633), 0.49, 0.21, l.chip, "D1D3CE", Enum.Font.Code)
	passives(m, cpu, -0.202, -3.223, 8, 0.098)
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
