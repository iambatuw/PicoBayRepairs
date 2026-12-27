local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
local Themes = require(game:GetService("ReplicatedStorage").Shared.PassCatalog)
-- Captive parts wells line the right side of the silicone mat. The free
-- left side is sized for the display, even when it is lying face down.
local B = require(script.Parent.Shape)
local box, disc, round, rod, stamp = B.box, B.disc, B.rounded, B.rod, B.stamp
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local Mat = {}
local marine, medium, mint, dark, deep = "0A5458", "20807D", "5AA89D", "103C46", "0A313A"
local coral, gold = "F56546", "FFBA43"
local alloy = Enum.Material.Metal

Mat.display = cf(-5.52, -0.56, 0) * rot(0, 0, math.pi)
Mat.shield = cf(5.24, -0.647, -2.54)
Mat.screws = {}
Mat.rearScrews = {}
for i = 1, 9 do
	local first = i <= 5
	Mat.rearScrews[i] =
		cf(5.24 + (if first then i - 3 else i - 7.5) * 0.846, -0.626, if first then -4.02 else -3.18)
end
for i = 1, 4 do
	Mat.screws[i] = cf(3.67 + (i - 1) * 1.044, -0.626, -3.947)
end
Mat.parts = {
	battery = cf(7.31, -0.426, 2.451),
	board = cf(3.74, -0.4, 0.124) * rot(0, math.pi / 2, 0),
	frame = cf(14.55, -0.12, -0.26) * rot(0, 0.19, 0),
	camera = cf(4.144, -0.413, 3.55) * rot(0, -0.1, 0),
	cell = cf(5.262, -0.465, 1.827) * rot(0, 0.06, 0),
	default = cf(5.32, -0.484, 1.08) * rot(0, -0.20, 0),
}

local function waveMark(m, x, z, y)
	local function gull(cx, cz, k)
		for sign = -1, 1, 2 do
			rod(m, "Gull", v(cx, y, cz), v(cx + 0.336 * k * sign, y, cz - 0.178 * k), 0.071 * k, mint)
			rod(
				m,
				"Gull",
				v(cx + 0.33 * k * sign, y, cz - 0.174 * k),
				v(cx + 0.551 * k * sign, y, cz - 0.163 * k),
				0.071 * k,
				mint
			)
		end
	end
	gull(x - 0.305, z - 0.516, 1)
	gull(x + 0.377, z - 0.945, 0.67)
	disc(m, "Sun", x + 0.406, y - 0.009, z + 0.269, 0.916, 0.03, mint)
	box(m, "Foam", x, y + 0.006, z + 0.55, 2.474, 0.021, 0.338, marine)
	for i = 1, 3 do
		round(
			m,
			"Wave",
			x - 0.078 + i * 0.029,
			y + 0.026,
			z + 0.442 + (i - 1) * 0.164,
			2.371 - i * 0.371,
			0.025,
			0.081,
			0.04,
			mint
		)
	end
end

local function mat(m, transfer, rear)
	-- Choose a joint in the desktop under the mat, never behind a sight line.
	box(m, "Countertop", 0, -1.91, 0, 110, 1.4, 58, "BC693F", Enum.Material.Wood)
	for i = -6, 6 do
		box(
			m,
			"Bamboo",
			0,
			-1.12,
			4.18 * i,
			92,
			0.182,
			4.164,
			({ "DEA065", "E3AA6C", "E7B578" })[i % 3 + 1],
			Enum.Material.Wood
		)
	end
	round(m, "Silicone", 0, -0.949, 0, 20.204, 0.17, 12.44, 0.671, deep)
	round(m, "Rolled edge", 0, -0.869, 0, 20.124, 0.083, 12.36, 0.672, medium)
	round(m, "ESD work surface", 0, -0.841, 0, 19.91, 0.044, 12.14, 0.58, marine)
	-- Debossed grid with heavier dividers every fifth interval.
	for i = -16, 16 do
		local weight = if i % 5 == 0 then 0.024 else 0.012
		local c = if i % 5 == 0 then "246766" else "125C5D"
		box(m, "Grid", i * 0.5, -0.814, 0, weight, 0.009, 11.83, c)
		if math.abs(i) <= 11 then
			box(m, "Grid", 0, -0.814, i * 0.5, 19.61, 0.009, weight, c)
		end
	end
	for _, sign in { -1, 1 } do
		for _, endSign in { -1, 1 } do
			local x, z = 2.569 * sign, 4.821 * endSign
			box(m, "Register", x, -0.787, z - 0.226 * endSign, 0.059, 0.032, 0.506, mint)
			box(m, "Register", x - 0.255 * sign, -0.787, z, 0.542, 0.032, 0.056, mint)
		end
	end
	for i = 0, 50 do
		local major = i % 5 == 0
		local w = if major then 0.254 else 0.112
		box(
			m,
			"Scale",
			-2.831 + w / 2,
			-0.785,
			5 - i * 0.201,
			w,
			0.029,
			if major then 0.036 else 0.019,
			if major then mint else medium
		)
	end
	for i = -15, 15 do
		local major = i % 5 == 0
		box(
			m,
			"Scale",
			i * 0.178,
			-0.789,
			5.62,
			0.022,
			0.028,
			if major then 0.284 else 0.112,
			if major then mint else medium
		)
	end
	-- Loose glass tray, molded alignment corners and the bay maker's mark.
	round(m, "Tray shadow", -5.44, -0.785, 0.08, 5.106, 0.029, 9.775, 0.649, dark)
	round(m, "Glass lip", -5.52, -0.724, 0, 4.989, 0.162, 9.642, 0.616, medium)
	round(m, "Gutter", -5.52, -0.644, 0, 4.832, 0.036, 9.486, 0.533, dark)
	round(m, "Glass felt", -5.52, -0.618, 0, 4.681, 0.038, 9.315, 0.465, marine)
	for side = -1, 1, 2 do
		for ends = -1, 1, 2 do
			local x, z = -5.52 + side * 1.903, 4.027 * ends
			for i = 1, 3 do
				disc(m, "Grip", x - i * 0.177 * side, -0.583, z, 0.078, 0.033, medium)
			end
		end
	end
	waveMark(m, -5.52, -0.976, -0.569)
	stamp(m, "Brand", cf(-5.52, -0.554, 0.83), 2.884, 0.99, "pico", mint, Enum.Font.GothamBlack)
	stamp(m, "Print", cf(-5.52, -0.554, 1.584), 2.878, 0.28, "GLASS   /   ESD SAFE", "77C2AF", Enum.Font.Code)
	-- Captive fasteners and electronics tray.
	round(m, "Tray shadow", 5.326, -0.783, -3.141, 4.856, 0.039, 3.225, 0.417, dark)
	round(m, "Parts rack", 5.241, -0.752, -3.214, 4.722, 0.149, 3.105, 0.381, medium)
	for _, holder in (if rear then Mat.rearScrews else Mat.screws) do
		local p = holder.Position
		disc(m, "Well", p.X, -0.673, p.Z, 0.877, 0.054, mint)
		disc(m, "Well", p.X, -0.655, p.Z, 0.783, 0.035, dark)
		disc(m, "Well", p.X, -0.64, p.Z, 0.566, 0.016, deep)
	end
	if rear then
		round(m, "Keeper", 5.24, -0.667, -2.272, 4.29, 0.044, 0.797, 0.204, dark)
		stamp(m, "Index", cf(5.24, -0.633, -2.29), 3.43, 0.35, "BOARD   /   09", "95CFBE", Enum.Font.Code)
	else
		round(m, "Keeper", 5.24, -0.667, -2.54, 4.29, 0.044, 1.551, 0.282, dark)
	end
	local extra = if transfer then 1.961 else 0
	local center = 5.24 + extra / 2
	round(m, "Bin shadow", center + 0.087, -0.782, 1.826, 4.863 + extra, 0.043, 6.295, 0.44, dark)
	round(m, "Bin lip", center, -0.766, 1.762, 4.706 + extra, 0.135, 6.131, 0.407, medium)
	round(m, "Bin", center, -0.697, 1.762, 4.486 + extra, 0.032, 5.912, 0.306, dark)
	round(m, "Scratch pad", center, -0.675, 1.762, 4.342 + extra, 0.037, 5.762, 0.243, "10545B")
	for row = 1, 4 do
		for column = 1, 5 do
			disc(m, "Dimples", 4.016 + column * 0.418, -0.639, 0.657 + row * 0.403, 0.084, 0.041, medium)
		end
	end
	-- The top row houses precision bits and the spare driver.
	for i = -3, 3 do
		local x = i * 0.691 - 5.531
		round(m, "Bit well", x, -0.715, -5.415, 0.577, 0.193, 0.747, 0.092, dark)
		disc(m, "Socket", x, -0.584, -5.415, 0.419, 0.084, deep)
		if i ~= 2 then
			disc(m, "Bit", x, -0.404, -5.415, 0.307, 0.322, "77898D", alloy)
			disc(m, "Bit end", x, -0.236, -5.415, 0.223, 0.064, "D0DFD8", alloy)
			box(m, "Bit tip", x, -0.17, -5.415, 0.142, 0.154, 0.041, "3C5364", alloy)
		end
	end
end

local function tag(m, job)
	local note = B.model(m, "Work order")
	box(note, "Paper shade", 0.065, -0.091, 0.064, 3.112, 0.029, 3.744, "A58260").Transparency = 0.47
	box(note, "Paper", 0, 0, 0, 3.072, 0.064, 3.704, "F9E6BE")
	box(note, "Binding", 0, 0.042, -1.54, 3.073, 0.021, 0.589, coral)
	stamp(
		note,
		"Order",
		cf(0, 0.08, -1.55),
		2.584,
		0.333,
		"PICO   /   " .. string.format("%03d", job.id or 1),
		"FFF9DF"
	)
	stamp(
		note,
		"Model",
		cf(0, 0.061, -0.787),
		2.394,
		0.298,
		Devices.identify(job).title,
		"193D42",
		Enum.Font.Code
	)
	for i = 1, 4 do
		local z = -0.63 + i * 0.46
		box(note, "Rule", 0.257, 0.054, z, 1.991, 0.023, 0.025, "87AB9D")
		disc(note, "Check mark", -1.037, 0.046, z, 0.186, 0.032, if i <= 2 then "418983" else "CAAD87")
	end
	local strip = box(note, "Washi tape", 0.898, 0.064, 1.626, 1.451, 0.054, 0.337, "FFAB46")
	strip.CFrame *= rot(0, 0.383, 0)
	local clip = box(note, "Clip", -1.021, 0.154, -1.912, 0.38, 0.177, 0.495, "2C4559")
	clip.CFrame *= rot(0, 0.26, 0)
	note:PivotTo(cf(9.62, -0.572, -3.416) * rot(0, -0.137, 0))
end

local function tools(m, transfer)
	local tray = B.model(m, "Accessories")
	round(tray, "Grooves", -8.871, -0.731, -0.66, 1.325, 0.273, 9.343, 0.35, medium)
	round(tray, "Gutter", -8.871, -0.627, -0.66, 1.039, 0.131, 9.119, 0.286, dark)
	for i = -1, 1 do
		rod(
			tray,
			"Brush tine",
			v(-8.80 + i * 0.154, -0.396, -4.7),
			v(-8.83 + i * 0.107, -0.395, -3.751),
			0.162,
			"AE8757"
		)
	end
	rod(tray, "Brush collar", v(-8.83, -0.367, -3.956), v(-8.83, -0.367, -3.286), 0.467, "DADDD3", alloy)
	rod(tray, "Brush grip", v(-8.83, -0.344, -3.293), v(-8.83, -0.344, 2.664), 0.437, gold)
	for i = 0, 4 do
		rod(
			tray,
			"Ridge",
			v(-8.83, -0.344, -2.751 + i * 0.174),
			v(-8.83, -0.344, -2.673 + i * 0.174),
			0.471,
			"D9772D"
		)
	end
	rod(tray, "End stop", v(-8.83, -0.344, 2.401), v(-8.83, -0.344, 2.874), 0.437, coral)
	-- Color-coded shell picks and a tiny enamel bay star.
	for i, c in { gold, coral, "98D8AF" } do
		local x, z = -7.14 + i * 0.99, 5.36
		local pick = B.model(tray, "Opening pick")
		round(pick, "Pick", 0, 0, 0, 0.969, 0.072, 0.926, 0.312, c)
		disc(pick, "Grip", 0, 0.037, 0, 0.457, 0.043, "FBF0C6")
		disc(pick, "Dimple", 0, 0.061, 0, 0.263, 0.019, c)
		pick:PivotTo(cf(x, -0.669 + i * 0.047, z) * rot(0, -i * 0.42, 0))
	end
	-- Flux, solder reel and a short unspooled silver tail.
	local reel = B.model(tray, "Solder reel")
	disc(reel, "Spool base", 9.166, -0.597, 3.689, 2.264, 0.116, deep)
	disc(reel, "Coil", 9.166, -0.28, 3.689, 2.101, 0.575, "AABCC7", alloy)
	disc(reel, "Flange", 9.166, 0.027, 3.689, 2.243, 0.094, deep)
	disc(reel, "Spool label", 9.166, 0.079, 3.689, 1.962, 0.023, "ED9330")
	disc(reel, "Reel", 9.166, 0.114, 3.689, 0.732, 0.115, deep)
	disc(reel, "Hole", 9.166, 0.176, 3.689, 0.519, 0.02, "081B24")
	stamp(reel, "Gauge", cf(9.166, 0.111, 4.255), 1.254, 0.238, "0.5 mm", dark, Enum.Font.Code)
	B.arc(reel, "Solder", 9.166, -0.371, 3.689, 1.104, 0.17, 1.93, 11, 0.06, "B1CAD2", alloy)
	rod(reel, "Tail", v(8.781, -0.37, 4.724), v(6.667, -0.694, 5.593), 0.067, "CAD8DF", alloy)
	if transfer then
		reel:PivotTo(cf(2.176, 0, 0))
	end
	disc(tray, "Jar shadow", -10.561, -0.993, 1.131, 2.336, 0.045, "9A5938")
	disc(tray, "Flux jar", -10.645, -0.658, 1.051, 2.17, 0.705, "D59C65")
	disc(tray, "Flux lid", -10.645, -0.226, 1.051, 2.26, 0.24, "304657")
	disc(tray, "Flux label", -10.645, -0.08, 1.051, 1.851, 0.073, "F8DAAA")
	for s = -1, 1, 2 do
		local x = -10.645 + s * 0.193
		local pz = 1.051 + s * 0.433
		local bar = box(tray, "Mark", x, -0.031, pz, 0.581, 0.025, 0.047, "E69C49")
		bar.CFrame *= rot(0, 0.41, 0)
	end
	stamp(
		tray,
		"Flux",
		cf(-10.645, -0.02, 1.051) * rot(0, 0.41, 0),
		1.322,
		0.424,
		"FLUX",
		coral,
		Enum.Font.GothamBlack
	)
end

function Mat.build(parent, job)
	local m = B.model(parent, "Pico mat")
	mat(m, job.fault == "frame", Devices.identify(job).rear)
	local theme = Themes[job.finish]
	if theme then
		local body, contrast = B.ink(theme.mat), B.ink(theme.deep)
		local edits = {
			[marine] = body,
			[deep] = contrast,
			[dark] = contrast:Lerp(body, 0.15),
			[medium] = B.ink(theme.accent),
			[mint] = B.ink(theme.light),
			["10545B"] = contrast:Lerp(body, 0.78),
			["246766"] = body:Lerp(B.ink(theme.light), 0.21),
			["125C5D"] = body:Lerp(B.ink(theme.light), 0.07),
		}
		for _, part in m:GetDescendants() do
			if part:IsA("BasePart") then
				local shade = edits[string.upper(part.Color:ToHex())]
				if shade then
					part.Color = shade
				end
			end
		end
		for i = 1, 4 do
			local z = -3.7 + 1.95 * (i - 1)
			local tint = if i % 2 == 0 then theme.light else theme.accent
			if job.finish == "sunset" then
				for k = 0, 2 do
					round(m, "Ray", -8.7, -0.78, z + 0.149 * k, 1.2 - k * 0.22, 0.014, 0.068, 0.033, tint)
				end
				disc(m, "Sun spot", -8.7, -0.779, z - 0.303, 0.417, 0.019, tint)
			else
				for j = 0, 2 do
					local x = -8.86 + j * 0.206
					disc(m, "Bubble", x, -0.78, z - j * 0.28, 0.38 - j * 0.075, 0.017, tint)
					disc(m, "Bubble center", x, -0.769, z - j * 0.28, 0.27 - j * 0.075, 0.012, body)
				end
			end
		end
	end
	if job.material == "precision" or job.material == "master" then
		local tint = if job.material == "master" then "FFE670" else "9CE8FF"
		local trayX = 5.237
		for i = 1, (if job.material == "master" then 3 else 2) do
			local x = trayX + 0.42 * (i - 2)
			local gem = box(m, "Kit grade", x, -0.636, -1.955, 0.212, 0.038, 0.212, tint, alloy)
			gem.CFrame *= rot(0, math.pi / 4, 0)
		end
	end
	tag(m, job)
	tools(m, job.fault == "frame")
	return m
end

return Mat
