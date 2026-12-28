local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
-- A box of jointed toys. Coordinates are local to each pivot, with +Z facing the viewer.
-- SpecialMesh ellipsoids keep the squash and taper intact in both Workspace and ViewportFrames.
local Art = {}
local Sculpt = if script then require(script.Parent.Sculpt) else nil

local V, CF = Vector3.new, CFrame.new
local function tilt(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local ink, paper, cream, gold = "202239", "FFFCF4", "FFE9BD", "FFBA36"
local sea, lagoon, red, dusk = "148E8E", "50DCC4", "EE514A", "325070"
local paints = {}
local function paint(hex)
	if not paints[hex] then
		paints[hex] = Color3.fromHex(hex)
	end
	return paints[hex]
end

local function group(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = CFrame.identity
	model.Parent = parent
	return model
end

local function piece(parent, name, color, frame, width, height, depth, shape)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = width * height * depth > 0.045
	part.Color = paint(color)
	part.Material = Enum.Material.SmoothPlastic
	part.Size = V(width, height, depth)
	part.CFrame = frame
	if shape == "oval" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	elseif shape == "tube" then
		part.Shape = Enum.PartType.Cylinder
	elseif shape == "wedge" then
		part.Shape = Enum.PartType.Wedge
	end
	part.Parent = parent
	return part
end

local function oval(parent, name, color, x, y, z, w, h, d, rotation)
	local cf = CF(x, y, z)
	return piece(parent, name, color, if rotation then cf * rotation else cf, w, h, d, "oval")
end

local function bar(parent, name, color, a, b, size)
	local frame = CFrame.lookAt(a:Lerp(b, 0.5), b) * tilt(0, 90, 0)
	return piece(parent, name, color, frame, (b - a).Magnitude + size * 0.38, size, size, "tube")
end

-- Place small details flush to a curved face instead of attaching them to a flat plane.
local function surface(radius, x, y, raise)
	local z = radius.Z * math.sqrt(math.max(0, 1 - (x / radius.X) ^ 2 - (y / radius.Y) ^ 2))
	local normal = V(x / radius.X ^ 2, y / radius.Y ^ 2, z / radius.Z ^ 2).Unit
	local pos = V(x, y, z) + normal * raise
	return CFrame.lookAt(pos, pos - normal)
end

local function eye(rig, parent, cf, size)
	if type(rig.id) == "number" and size > 0.25 then
		local white = piece(parent, "Sclera", "FFF1DC", cf, size * 1.01, size * 0.84, size * 0.41, "oval")
		local rim = piece(
			parent,
			"Iris",
			if rig.id % 3 == 0 then "305C5E" else "754633",
			cf * CF(0, 0.014 * size, 0.126 * size),
			size * 0.65,
			size * 0.77,
			size * 0.32,
			"oval"
		)
		local pupil = piece(
			parent,
			"Pupil",
			"241B2A",
			cf * CF(0, 0.043 * size, 0.226 * size),
			size * 0.47,
			size * 0.59,
			size * 0.204,
			"oval"
		)
		local glint = piece(
			parent,
			"Catchlight",
			paper,
			cf * CF(-0.115 * size, 0.155 * size, 0.325 * size),
			size * 0.167,
			size * 0.164,
			size * 0.071,
			"oval"
		)
		local lid = piece(
			parent,
			"Lash",
			ink,
			cf * CF(0, 0.31 * size, 0.122 * size),
			size * 0.84,
			size * 0.108,
			size * 0.132,
			"oval"
		)
		table.insert(
			rig.eyes,
			{ mesh = pupil:FindFirstChildOfClass("SpecialMesh"), glint = glint, hidden = { white, rim, lid } }
		)
		return
	end
	local pupil = piece(parent, "Ink", ink, cf, size * 0.75, size, size * 0.39, "oval")
	local glint = piece(
		parent,
		"Catchlight",
		paper,
		cf * CF(-0.095 * size, 0.165 * size, 0.175 * size),
		0.21 * size,
		0.21 * size,
		0.105 * size,
		"oval"
	)
	table.insert(rig.eyes, { mesh = pupil:FindFirstChildOfClass("SpecialMesh"), glint = glint })
end

local function flower(parent, base, scale, color)
	for i = 1, 5 do
		local cf = base * tilt(0, 0, i * 72) * CF(0, 0.23 * scale, 0)
		piece(parent, "Petal", color, cf, 0.26 * scale, 0.43 * scale, 0.21 * scale, "oval")
	end
	piece(
		parent,
		"Pollen",
		gold,
		base * CF(0, 0, 0.082 * scale),
		0.34 * scale,
		0.34 * scale,
		0.23 * scale,
		"oval"
	)
end

local function spectacles(head, color)
	for s = -1, 1, 2 do
		local base = CF(s * 0.385, -0.064, 0.924) * tilt(4, s * 16, 0)
		local point = base * V(0.311, 0, 0)
		for i = 1, 16 do
			local angle = i * math.pi / 8
			local nextPoint = base * V(math.cos(angle) * 0.311, math.sin(angle) * 0.269, 0)
			bar(head, "Frame", color, point, nextPoint, 0.044)
			point = nextPoint
		end
		bar(head, "Hinge", color, base * V(s * 0.311, 0, 0), V(s * 0.98, 0, 0.1), 0.044)
	end
	oval(head, "Bridge", color, 0, -0.057, 1.009, 0.219, 0.052, 0.063)
end

-- Palette and cut identify the neighbors even at the scale of a small contact portrait.
local looks = {
	{ "Hana", "FFBC88", "733E31", "A75838", "FFEBAC", "1C8D83", "EF5149", true },
	{ "Kai", "C97749", "2E2537", "49354C", "51D3CA", "305471", "FFB839", true },
	{ "Jun", "F2A877", "362842", "51405C", "EAA13B", "343754", "794640" },
	{ "Nori", "AA5B3C", "342134", "522B3E", "FFF2D8", "E44753", "653246", true },
	{ "Ren", "935439", "231F31", "39304A", "FF8D28", "315571", "234965" },
	{ "Aya", "FFCC99", "332F54", "525184", "526DC1", "2F405D", "394975" },
	{ "Ken", "D88758", "65617A", "A296A3", "388D68", "204A54", "FFB430" },
	{ "Emi", "EBA173", "7A2C48", "B5445F", "834F97", "353453", "FF777D" },
	{ "Yui", "DB895C", "352337", "693244", "FDE6B9", "187B82", "215563", true },
	{ "Sora", "F5AE79", "233650", "37576F", "284B61", "159B96", "E78038", true },
}

local function hair(head, id, dark, mid)
	local bob = id == 1 or id == 6
	local covered = id == 1 or id == 3 or id == 7
	oval(head, "Hair", dark, 0, if covered then 0.04 else 0.14, -0.205, 2.19, if covered then 1.88 else 2.12, 1.89)
	-- Sweep away from an off-centre part, following the forehead.
	local part = if id % 2 == 0 then -0.17 else 0.16
	for i = -3, 3 do
		local x = i * 0.248
		local side = if x < part then -1 else 1
		local y = (if covered then 0.518 else 0.628) - 0.206 * x * x
		local z = 0.92 * math.sqrt(1 - x * x - y * y)
		local strand = oval(head, "Sweep", if i % 3 == 0 then mid else dark,
			x, y, z, 0.345, if covered then 0.343 else 0.488, 0.363, tilt(-18, x * 38, side * 38))
		if Sculpt then
			Sculpt.lock(strand)
		end
	end
	if bob then
		oval(head, "Bob", dark, 0, -0.23, -0.43, 2.22, 1.82, 1.44)
	end
	for s = -1, 1, 2 do
		if bob then
			oval(head, "Turned ends", dark, s * 0.934, -0.17, 0.175, 0.445, 1.4, 0.76, tilt(4, 0, s * 7))
			oval(head, "Lock", mid, s * 0.91, 0.185, 0.406, 0.32, 1.11, 0.53, tilt(0, 0, s * 8))
		else
			oval(head, "Sideburn", dark, s * 0.89, 0.288, 0.267, 0.335, 0.787, 0.58, tilt(0, 0, s * 12))
		end
	end
	if id == 2 or id == 4 then
		-- A row of soft curls, with staggered size and depth.
		for i = -2, 2 do
			local r = 0.604 + 0.092 * math.sin(i * 2.37 + id)
			oval(
				head,
				"Curl",
				if i % 2 == 0 then dark else mid,
				0.402 * i,
				0.68 - 0.077 * math.abs(i),
				0.673 - i ^ 2 * 0.065,
				r,
				r * (1 + 0.07 * i),
				r,
				tilt(-11, 0, i * 17)
			)
		end
		if id == 2 then
			for i = -1, 1 do
				oval(
					head,
					"Tousle",
					if i == 0 then mid else dark,
					i * 0.48,
					0.994 - i * 0.095,
					0.19,
					0.85,
					0.84,
					1.1
				)
			end
			oval(head, "Sun tip", "A36B52", 0.34, 0.797, 0.895, 0.29, 0.095, 0.071, tilt(-17, 29, -16))
		else
			for s = -1, 1, 2 do
				for i = 0, 2 do
					oval(
						head,
						"Braid",
						if i == 1 then mid else dark,
						s * (1.01 + 0.07 * i),
						-0.17 - 0.27 * i,
						-0.27,
						0.69 - i * 0.1,
						0.64 - i * 0.105,
						0.68
					)
				end
				oval(head, "Tie", gold, s * 1.14, -0.656, -0.25, 0.46, 0.137, 0.5, tilt(0, 0, s * 20))
			end
		end
	elseif id == 6 then
		for i = -2, 2 do
			oval(
				head,
				"Fringe",
				if i == -1 then mid else dark,
				0.334 * i,
				0.624,
				0.604 - i ^ 2 * 0.046,
				0.535,
				0.728 - 0.038 * math.abs(i),
				0.602,
				tilt(-15, 0, -4)
			)
		end
	elseif id == 7 then
		-- Ken's brushed-back silver waves sit low under the knit cap.
		for s = -1, 1, 2 do
			oval(head, "Wave", mid, s * 0.717, 0.427, 0.494, 0.764, 0.43, 0.584, tilt(-19, s * 27, -s * 41))
			oval(
				head,
				"Silver tip",
				"D8C9BC",
				s * 0.828,
				0.307,
				0.592,
				0.104,
				0.486,
				0.195,
				tilt(12, s * 28, s * 33)
			)
		end
		oval(head, "Widow's peak", dark, -0.069, 0.525, 0.722, 0.671, 0.35, 0.34, tilt(0, 0, -14))
	elseif id == 3 or id == 9 or id == 10 then
		oval(head, "Sweep", dark, -0.446, 0.522, 0.539, 1.142, 0.532, 0.571, tilt(-16, -15, 31))
		oval(head, "Fringe", mid, 0.505, 0.538, 0.541, 1.09, 0.526, 0.546, tilt(-12, 24, -36))
		oval(head, "Flick", dark, 0.088, 0.546, 0.659, 0.572, 0.328, 0.361, tilt(-11, 15, -42))
		if id == 9 then
			oval(head, "Bun", dark, -0.842, 0.838, -0.3, 0.93, 0.984, 0.99)
			oval(head, "Coil", mid, -0.882, 0.928, -0.135, 0.594, 0.661, 0.798, tilt(0, 23, -32))
		end
	elseif id == 5 then
		oval(head, "Sweatband", dark, 0, 0.51, 0.472, 1.906, 0.346, 0.936, tilt(-6, 0, 0))
		for i = 0, 2 do
			oval(
				head,
				"Twist",
				if i == 1 then mid else dark,
				-0.774 + 0.207 * i,
				0.392 + 0.049 * i,
				0.58 + 0.119 * i,
				0.244,
				0.456,
				0.291,
				tilt(-10, -21, -23)
			)
		end
	else
		oval(head, "Sweep", dark, -0.349, 0.63, 0.615, 1.31, 0.59, 0.63, tilt(-16, -15, 28))
		oval(head, "Fringe", mid, 0.464, 0.615, 0.593, 1.14, 0.645, 0.604, tilt(-12, 24, -31))
		oval(head, "Flick", dark, 0.123, 0.651, 0.734, 0.788, 0.41, 0.42, tilt(-11, 15, -44))
		if id == 8 then
			for s = -1, 1, 2 do
				oval(head, "Bun", dark, s * 0.842, 0.838, -0.3, 0.93, 0.984, 0.99)
				oval(head, "Coil", mid, s * 0.882, 0.928, -0.135, 0.594, 0.661, 0.798, tilt(0, 23, -32))
			end
		end
	end

	if id == 1 then
		-- A loose curl peeks around the cheek under Hana's straw brim.
		oval(head, "Curl", mid, 0.895, -0.33, 0.392, 0.364, 0.72, 0.412, tilt(10, 13, -24))
		oval(head, "Copper strand", "CD7546", 0.955, 0.023, 0.63, 0.088, 0.493, 0.103, tilt(4, 19, 9))
		for s = -1, 1, 2 do
			oval(
				head,
				"Leaf clip",
				if s < 0 then sea else lagoon,
				-0.838 + s * 0.081,
				0.316,
				0.683,
				0.155,
				0.299,
				0.118,
				tilt(-8, -29, -s * 39)
			)
		end
	elseif id == 2 then
		oval(head, "Windswept lock", mid, -0.623, 1.192, 0.281, 0.915, 0.414, 0.49, tilt(-4, 9, -26))
		oval(head, "Sun tip", "A36B52", -0.817, 1.317, 0.456, 0.342, 0.107, 0.115, tilt(-7, 11, -29))
	elseif id == 3 then
		oval(head, "Loose lock", mid, -0.664, 0.399, 0.683, 0.607, 0.213, 0.263, tilt(0, -26, 44))
		oval(head, "Under curl", dark, -0.949, -0.308, -0.186, 0.375, 0.51, 0.511, tilt(13, 0, 22))
	elseif id == 4 then
		for s = -1, 1, 2 do
			oval(
				head,
				"Braid ribbon",
				red,
				s * 1.086,
				-0.495,
				0.022,
				0.448,
				0.15,
				0.194,
				tilt(0, s * 18, s * 18)
			)
		end
	elseif id == 6 then
		for s = -1, 1, 2 do
			oval(head, "Flipped ends", mid, s * 1.007, -0.741, 0.156, 0.665, 0.29, 0.507, tilt(0, 14, s * 19))
		end
	elseif id == 8 then
		for s = -1, 1, 2 do
			oval(head, "Bun ribbon", gold, s * 0.873, 0.698, 0.092, 0.595, 0.101, 0.19, tilt(0, 0, -s * 44))
			oval(
				head,
				"Rose strand",
				"DB6672",
				s * 0.97,
				1.083,
				0.191,
				0.259,
				0.101,
				0.112,
				tilt(-19, 18, -s * 32)
			)
		end
	end
end

local function hat(head, id)
	if id == 1 then
		oval(head, "Brim binding", "BD6938", 0, 0.791, -0.022, 2.785, 0.16, 2.452, tilt(-6, 1, -6))
		oval(head, "Sun brim", "FFCA59", 0, 0.844, -0.022, 2.795, 0.177, 2.46, tilt(-6, 1, -6))
		oval(head, "Straw", "F5AC38", 0.028, 0.966, -0.085, 1.824, 0.704, 1.766, tilt(-6, 1, -6))
		oval(head, "Ribbon", sea, 0.019, 0.993, -0.027, 1.876, 0.316, 1.769, tilt(-6, 1, -6))
		flower(head, CF(0.708, 1.083, 0.832) * tilt(-14, 33, 9), 0.565, paper)
	elseif id == 3 or id == 7 then
		local base, trim = sea, lagoon
		if id == 7 then
			base, trim = "D65534", "F2793E"
		end
		oval(head, "Beanie", base, 0.048, 0.813, -0.104, 2.153, 1.168, 1.994, tilt(-2, 3, -5))
		oval(head, "Rib knit", trim, 0.008, 0.668, -0.001, 2.289, 0.486, 2.061, tilt(-6, 3, -5))
		piece(head, "Patch", paper, CF(-0.431, 0.795, 0.936) * tilt(-8, -17, -5), 0.274, 0.22, 0.046)
		oval(head, "Patch mark", base, -0.44, 0.798, 0.965, 0.149, 0.12, 0.029, tilt(-8, -17, -5))
	elseif id == 4 then
		oval(head, "Bandanna", red, 0.026, 0.839, -0.046, 2.076, 0.867, 1.881, tilt(-8, 0, -7))
		for s = -1, 1, 2 do
			oval(
				head,
				"Bow",
				red,
				0.662 + s * 0.233,
				1.159 + s * 0.079,
				0.357,
				0.66,
				0.413,
				0.422,
				tilt(-22, 10, s * 36)
			)
			oval(head, "Dot", paper, 0.655 + s * 0.302, 1.212 + s * 0.061, 0.554, 0.104, 0.104, 0.063)
		end
		oval(head, "Knot", "B83447", 0.649, 1.135, 0.512, 0.322, 0.314, 0.271)
		for i = -3, 0 do
			oval(head, "Dot", paper, i * 0.22, 1.014 - 0.023 * i, 0.805 - 0.033 * i ^ 2, 0.096, 0.093, 0.078)
		end
	elseif id == 5 then
		oval(head, "Helmet", "FFAE24", 0, 0.806, -0.045, 2.356, 1.143, 2.24)
		oval(head, "Reflector", cream, 0, 0.813, -0.038, 0.328, 1.183, 2.345)
		oval(head, "Helmet lip", "EA632C", 0, 0.539, 0.014, 2.369, 0.233, 2.357, tilt(-7, 0, 0))
		oval(head, "Peak", "FFAC27", 0, 0.628, 0.649, 2.133, 0.12, 1.42, tilt(-7, 0, 0))
		oval(head, "Badge", sea, 0, 0.892, 1.151, 0.379, 0.35, 0.124, tilt(-14, 0, 0))
		piece(head, "Stripe", cream, CF(0, 0.887, 1.217) * tilt(-14, 0, -25), 0.242, 0.076, 0.021)
		for s = -1, 1, 2 do
			oval(head, "Ear guard", "F3812C", s * 1.012, 0.272, -0.064, 0.418, 0.944, 0.927)
		end
	elseif id == 6 then
		oval(head, "Sailor cap", paper, 0.02, 0.991, -0.087, 2.027, 0.803, 1.937, tilt(-4, 0, -6))
		oval(head, "Band", "314D85", 0.008, 0.827, 0, 1.954, 0.354, 1.887, tilt(-5, 0, -6))
		oval(head, "Button", gold, 0.363, 0.872, 0.868, 0.218, 0.227, 0.125, tilt(-13, 20, -6))
		for i = 1, 2 do
			oval(
				head,
				"Hair clip",
				gold,
				-0.805 - i * 0.039,
				0.439 - i * 0.104,
				0.66 - 0.025 * i,
				0.296,
				0.058,
				0.069,
				tilt(-6, -18, -25)
			)
		end
	elseif id == 8 then
		oval(head, "Headband", "6C388A", 0, 0.57, -0.21, 2.243, 1.425, 0.393)
		for s = -1, 1, 2 do
			oval(head, "Cushion", ink, s * 1.047, -0.027, 0.077, 0.414, 0.79, 0.763)
			oval(head, "Ear cup", "BF91F5", s * 1.174, -0.022, 0.085, 0.409, 0.685, 0.69)
			oval(head, "Disc", "FFCF6D", s * 1.323, -0.022, 0.132, 0.141, 0.382, 0.445)
			oval(head, "Stud", paper, s * 1.198, -0.022, 0.416, 0.098, 0.192, 0.049)
		end
	elseif id == 9 or id == 10 then
		oval(head, "Cap", sea, 0, 0.714, -0.058, 2.196, 1.046, 2.062)
		oval(head, "Peak", lagoon, 0, 0.63, 0.618, 2.198, 0.176, 1.412, tilt(-5, 0, -4))
		oval(head, "Cap pin", gold, 0.271, 0.905, 0.911, 0.254, 0.24, 0.169)
	end
end

-- Nose and inner ear, then cheek rouge. Key these by the skin paint so
-- a change of costume or haircut never changes a neighbor's complexion.
local complexion = {
	FFBC88 = { "EF966D", "F78A78" },
	C97749 = { "D8835C", "E6765E" },
	F2A877 = { "E88A62", "EF806B" },
	AA5B3C = { "C57150", "D96956" },
	["935439"] = { "B7674B", "CD695A" },
	FFCC99 = { "F4A37A", "FF927F" },
	D88758 = { "E28B60", "EA7961" },
	EBA173 = { "E68960", "F57E6B" },
	DB895C = { "E78A66", "F37F68" },
	F5AE79 = { "EE8E66", "F3846E" },
}

local function mouth(head, radius, id, worried)
	local outgoing = id == 2 or id == 4 or id == 8 or id == 9
	if worried and outgoing then
		piece(head, "Gasp", "502330", surface(radius, 0, -0.343, 0.002), 0.145, 0.137, 0.083, "oval")
		return
	end
	-- Follow the chin in depth as well as height. Ken needs space between
	-- the lower edge of his whiskers and the tip of his beard.
	local width = if worried then 0.112 elseif outgoing then 0.177 else 0.146
	local y = if id == 7 then -0.449 elseif worried then -0.328 else -0.377
	local curve = if worried then -0.036 elseif id == 7 then 0.043 else 0.075
	local name = if worried then "Concern" else "Smile"
	local last
	for i = -3, 3 do
		local u = i / 3
		local p = surface(radius, u * width, y + curve * u * u, 0.006).Position
		if last then
			bar(head, name, "461F31", last, p, 0.049)
		end
		if math.abs(i) == 3 then
			piece(head, "Corner", "461F31", CF(p), 0.052, 0.052, 0.052, "oval")
		end
		last = p
	end
end

local function makeHead(rig, id, look, worried)
	local head = group(rig.model, "Head")
	rig.head = head
	local skin, dark, mid = look[2], look[3], look[4]
	local tone = complexion[skin]
	local glasses = id == 3 or id == 10
	local radius = V(1.02, 0.958, 0.9)
	oval(head, "Face", skin, 0, 0, 0, 2 * radius.X, 2 * radius.Y, 2 * radius.Z)
	if Sculpt then
		Sculpt.face(head)
	end
	hair(head, id, dark, mid)
	hat(head, id)
	for s = -1, 1, 2 do
		oval(head, "Ear", skin, s * 0.98, -0.109, 0.036, 0.355, 0.472, 0.364)
		if id ~= 1 and id ~= 6 and id ~= 8 then
			oval(head, "Inner ear", tone[1], s * 1.038, -0.122, 0.188, 0.132, 0.201, 0.087, tilt(0, s * 18, 0))
		end
		if id == 4 or id == 9 then
			oval(head, "Earring", gold, s * 1.044, -0.329, 0.171, 0.152, 0.176, 0.129)
		end
		local size = if id == 7 then 0.279 elseif glasses then 0.304 else 0.337
		eye(rig, head, surface(radius, s * 0.369, -0.05, 0.008), size)
		local browY = if glasses then 0.279 else 0.211
		piece(
			head,
			"Brow",
			dark,
			surface(radius, s * 0.375, browY, 0.002) * tilt(0, 0, s * (if worried then -19 else -6) + (id % 3 - 1) * 4),
			0.227,
			0.072,
			0.084,
			"oval"
		)
		-- Sink the center just beneath the skin. The outer edge cuts into
		-- the head instead of grazing it when the guest turns in profile.
		piece(
			head,
			"Blush",
			tone[2],
			surface(radius, s * 0.583, if glasses then -0.343 else -0.267, -0.014),
			0.275,
			0.147,
			0.096,
			"oval"
		)
	end
	piece(head, "Nose", tone[1], surface(radius, 0, -0.166, 0.009), 0.136, 0.093, 0.118, "oval")
	mouth(head, radius, id, worried)
	if glasses then
		spectacles(head, if id == 3 then "502E34" else ink)
	elseif id == 7 then
		for s = -1, 1, 2 do
			piece(
				head,
				"Whiskers",
				mid,
				surface(radius, s * 0.154, -0.267, 0.032) * tilt(0, 0, -22 * s),
				0.367,
				0.177,
				0.162,
				"oval"
			)
		end
		for i = -1, 1 do
			piece(
				head,
				"Goatee",
				if i == 0 then mid else dark,
				surface(radius, i * 0.092, -0.691, 0.004) * tilt(0, 0, i * -22),
				0.133,
				0.31 - 0.077 * math.abs(i),
				0.139,
				"oval"
			)
		end
	end
end

local function apron(body, id, color)
	oval(body, "Apron skirt", color, 0, -0.596, 0.169, 1.452, 0.864, 0.98)
	oval(body, "Bib", color, 0, 0.042, 0.41, 1.105, 1.188, 0.518)
	for s = -1, 1, 2 do
		local strap = CF(s * 0.387, 0.439, 0.403) * tilt(-29, 0, 0)
		piece(body, "Strap", color, strap, 0.118, 0.511, 0.145)
		oval(body, "Brass fastener", gold, s * 0.387, 0.247, 0.595, 0.105, 0.105, 0.072)
	end
	if id == 1 then
		flower(body, CF(0.008, 0.092, 0.674), 0.53, paper)
	elseif id == 4 then
		for i = -1, 1 do
			oval(
				body,
				"Brioche",
				if i == 0 then gold else "EC8928",
				i * 0.128,
				0.036 - i ^ 2 * 0.036,
				0.688,
				0.187,
				0.274 - i ^ 2 * 0.061,
				0.145,
				tilt(0, 0, -i * 32)
			)
		end
	elseif id == 7 then
		oval(body, "Fish", lagoon, -0.04, 0.036, 0.684, 0.437, 0.19, 0.098)
		oval(body, "Fin", lagoon, 0.143, 0.04, 0.691, 0.115, 0.181, 0.062, tilt(0, 0, 25))
		oval(body, "Eye", ink, -0.147, 0.065, 0.738, 0.045, 0.045, 0.038)
	else
		-- The little patch shared by both employees is a sunset over a wave.
		oval(body, "Sun", gold, -0.04, 0.066, 0.664, 0.354, 0.354, 0.123)
		oval(body, "Wave", cream, -0.016, -0.018, 0.708, 0.502, 0.107, 0.079, tilt(0, 0, 7))
	end
	local binding = if id > 8 then lagoon else cream
	oval(body, "Pocket", color, 0, -0.475, 0.641, 0.744, 0.427, 0.189)
	bar(body, "Bound edge", binding, V(-0.337, -0.364, 0.698), V(0.337, -0.364, 0.698), 0.058)
	for s = -1, 1, 2 do
		oval(body, "Rivet", gold, s * 0.309, -0.421, 0.697, 0.065, 0.065, 0.059)
	end
	if id == 1 then
		oval(body, "Sprig", lagoon, 0.231, -0.259, 0.655, 0.148, 0.281, 0.085, tilt(0, 0, -35))
		oval(body, "Sprig", "A4DC71", 0.118, -0.302, 0.662, 0.108, 0.198, 0.087, tilt(0, 0, 36))
	elseif id == 4 then
		oval(body, "Spoon handle", "BE6834", 0.274, -0.245, 0.63, 0.076, 0.382, 0.088, tilt(0, 0, -17))
		oval(body, "Wooden spoon", "D98A48", 0.325, -0.098, 0.633, 0.167, 0.236, 0.093, tilt(0, 0, -17))
	elseif id == 7 then
		oval(body, "Float", paper, 0.229, -0.287, 0.65, 0.159, 0.218, 0.111)
		oval(body, "Float tip", red, 0.229, -0.212, 0.647, 0.138, 0.126, 0.114)
	end
end

local function makeBody(rig, id, look)
	local skin, shirt, pants = look[2], look[5], look[6]
	local body = group(rig.model, "Jacket")
	rig.body = body
	oval(body, "Neck", skin, 0, 0.797, -0.02, 0.582, 0.647, 0.497)
	oval(body, "Shirt", shirt, 0, 0, 0, 1.516, 1.743, 1.162)
	oval(body, "Collar", if id == 3 then cream else paper, 0, 0.671, 0.023, 1.041, 0.386, 0.948)
	oval(body, "Waist", pants, 0, -0.703, -0.016, 1.379, 0.665, 1.051)
	if id == 1 or id == 4 or id == 7 or id > 8 then
		apron(body, id, pants)
	elseif id == 2 then
		oval(body, "Hood", "228B99", 0, 0.549, -0.287, 1.496, 0.587, 0.939)
		for s = -1, 1, 2 do
			bar(
				body,
				"Drawstring",
				cream,
				V(s * 0.138, 0.587, 0.444),
				V(s * 0.105, 0.287 + 0.061 * s, 0.583),
				0.042
			)
		end
		oval(body, "Breakers", paper, 0, -0.043, 0.102, 1.398, 0.408, 1.018, tilt(1, 0, -16))
		oval(body, "Wave", "287583", 0, -0.166, 0.123, 1.416, 0.237, 1.035, tilt(1, 0, -16))
		oval(body, "Sun", gold, -0.224, 0.22, 0.531, 0.317, 0.312, 0.16, tilt(-20, -15, 0))
	elseif id == 3 then
		for s = -1, 1, 2 do
			bar(body, "Camera sling", ink, V(s * 0.402, 0.623, 0.344), V(s * 0.326, -0.1, 0.616), 0.068)
		end
		piece(body, "Camera", "28304A", CF(0, -0.201, 0.647), 0.797, 0.476, 0.309)
		piece(body, "Top plate", "9EB1B6", CF(0, 0.014, 0.654), 0.798, 0.086, 0.325)
		piece(body, "Hot shoe", ink, CF(-0.026, 0.089, 0.676), 0.217, 0.122, 0.227)
		piece(body, "Shutter", red, CF(0.272, 0.073, 0.662) * tilt(0, 0, 90), 0.084, 0.132, 0.132, "tube")
		for i, spec in ipairs({ { "C8DFD9", 0.402 }, { ink, 0.323 }, { "3A7B94", 0.226 } }) do
			piece(
				body,
				"Lens",
				spec[1],
				CF(0, -0.19, 0.805 + i * 0.038) * tilt(0, 90, 0),
				0.089,
				spec[2],
				spec[2],
				"tube"
			)
		end
		oval(body, "Lens flare", paper, -0.04, -0.148, 0.969, 0.062, 0.062, 0.034)
	elseif id == 5 then
		local function sling(t)
			return surface(V(0.758, 0.872, 0.581), 0.395 - 0.83 * t, 0.654 - 1.062 * t, 0.012).Position
		end
		for i = 1, 6 do
			local a, b = sling((i - 1) / 6), sling(i / 6)
			bar(body, "Sling", "794337", a, b, 0.139)
			bar(body, "Reflective tape", cream, a + V(0, 0, 0.058), b + V(0, 0, 0.058), 0.047)
		end
		oval(body, "Mail pouch", "88442E", -0.514, -0.489, 0.489, 0.922, 0.831, 0.568, tilt(-2, -16, -4))
		oval(body, "Pouch flap", "BB6130", -0.512, -0.396, 0.626, 0.914, 0.595, 0.353, tilt(-2, -16, -4))
		oval(body, "Snap", gold, -0.536, -0.523, 0.798, 0.121, 0.124, 0.079)
		local envelope = CF(-0.474, -0.197, 0.627) * tilt(-6, -16, 9)
		piece(body, "Letter", paper, envelope, 0.526, 0.334, 0.042)
		piece(body, "Stamp", red, envelope * CF(0.172, 0.081, 0.021), 0.114, 0.132, 0.023)
	elseif id == 6 then
		for s = -1, 1, 2 do
			bar(body, "Sailor lapel", cream, V(s * 0.405, 0.609, 0.294), V(s * 0.044, 0.141, 0.56), 0.205)
			bar(body, "Piping", "314D85", V(s * 0.405, 0.609, 0.388), V(s * 0.044, 0.141, 0.666), 0.044)
			oval(body, "Brass button", gold, s * 0.299, -0.244, 0.501, 0.109, 0.109, 0.072)
		end
		oval(body, "Knot", red, 0, 0.162, 0.56, 0.289, 0.314, 0.197)
		oval(body, "Neckerchief", red, -0.048, -0.163, 0.579, 0.214, 0.485, 0.132, tilt(-4, 0, -12))
	else
		oval(body, "Zipper", cream, 0, -0.072, 0.447, 0.103, 1.108, 0.335)
		oval(body, "Scarf", "FFC45A", 0, 0.556, 0.148, 1.352, 0.503, 1.226, tilt(2, 5, -7))
		oval(body, "Scarf end", "FFA041", 0.312, 0.192, 0.553, 0.355, 0.861, 0.234, tilt(5, 0, 13))
		for i = -1, 1 do
			oval(
				body,
				"Tassel",
				gold,
				0.393 + 0.086 * i,
				-0.207 + 0.021 * i,
				0.526,
				0.073,
				0.192,
				0.089,
				tilt(5, 0, 13 - i * 9)
			)
		end
	end
end

local function limbs(rig, look, s)
	local skin, shirt, pants, shoe, short = look[2], look[5], look[6], look[7], look[8]
	local side = if s == 1 then "Left" else "Right"
	local upper = group(rig.model, side .. " sleeve")
	local fore = group(rig.model, side .. " forearm")
	local hand = group(rig.model, side .. " hand")
	oval(upper, "Sleeve", shirt, 0, 0.024, 0, 0.534, 0.999, 0.535)
	oval(upper, "Hem", if short then cream else shirt, 0, -0.194, 0, 0.488, 0.313, 0.485)
	oval(fore, "Forearm", if short then skin else shirt, 0, 0.072, 0, 0.396, 0.873, 0.385)
	if not short then
		oval(fore, "Cuff", cream, 0, -0.135, 0, 0.431, 0.246, 0.425)
	end
	oval(hand, "Palm", skin, 0, 0, 0, 0.35, 0.388, 0.304)
	for i = 1, 4 do
		oval(
			hand,
			"Finger",
			skin,
			(i - 2.5) * 0.081,
			-0.164 + 0.016 * math.abs(i - 2),
			0.025,
			0.101,
			0.23 - 0.028 * math.abs(i - 2),
			0.144,
			tilt(12, 0, (i - 2.5) * 3)
		)
	end
	oval(hand, "Thumb", skin, -s * 0.168, 0.04, 0.082, 0.187, 0.234, 0.195, tilt(0, 0, -s * 30))
	local thigh = group(rig.model, side .. " thigh")
	local calf = group(rig.model, side .. " calf")
	local foot = group(rig.model, side .. " sneaker")
	oval(thigh, "Pants", pants, 0, 0, 0, 0.577, 1.016, 0.614)
	oval(calf, "Trouser", pants, 0, 0.066, 0, 0.481, 0.963, 0.52)
	if rig.id <= 8 then
		thigh.Pants.Size = V(0.567, 1.205, 0.58)
		calf.Trouser.Size = V(0.479, 1.156, 0.504)
	end
	if Sculpt then
		Sculpt.clothes(upper, thigh, calf)
	end
	oval(calf, "Cuff", if short then cream else pants, 0, -0.155, 0, 0.504, 0.295, 0.566)
	oval(foot, "Sole", cream, 0, -0.139, 0.104, 0.586, 0.207, 0.948)
	oval(foot, "Shoe", shoe, 0, -0.019, 0.102, 0.596, 0.404, 0.948, tilt(6, 0, 0))
	for i = 1, 2 do
		oval(foot, "Lace", paper, 0, 0.172 - 0.044 * i, 0.119 + 0.105 * i, 0.316, 0.044, 0.057, tilt(14, 0, 0))
	end
	return { upper = upper, fore = fore, hand = hand, thigh = thigh, calf = calf, foot = foot }
end

function Art.person(id, portrait, worried)
	local look = looks[id] or looks[1]
	local rig = { model = group(nil, look[1]), eyes = {}, id = id }
	makeHead(rig, id, look, worried)
	makeBody(rig, id, look)
	if not portrait then
		rig.head:ScaleTo(if id > 8 then 0.868 elseif id == 7 then 0.705 else 0.735)
		rig.limbs = { [-1] = limbs(rig, look, -1), [1] = limbs(rig, look, 1) }
		rig.shadow = oval(rig.model, "Contact shadow", "3C3343", 0, 0, 0, 1.915, 0.022, 1.073)
		rig.shadow.Transparency = 0.75
	end
	return rig
end

function Art.phone(color, cracked, job)
	local device = Devices.identify(job)
	local model = group(nil, "Handset")
	local fitted = job and job.fitted and job.request
	piece(model, "Case", if fitted == "case" then "FF7959" else color or "58C8B3", CF(), 0.554, 1.006, 0.111)
	piece(model, "Glass", ink, CF(0, 0, 0.042), 0.519, 0.969, 0.044)
	local display = if cracked then "2A445C" elseif fitted == "privacy" then "173147" else "20BFB0"
	piece(model, "Wallpaper", display, CF(0, -0.002, 0.068), 0.474, 0.876, 0.022)
	oval(model, "Sun", gold, 0.062, 0.159, 0.081, 0.255, 0.251, 0.027)
	oval(model, "Wave", "158596", 0, -0.011, 0.087, 0.464, 0.164, 0.027, tilt(0, 0, 8))
	if device.cutout == "corner" then
		oval(model, "Camera", ink, 0.18, 0.399, 0.081, 0.042, 0.042, 0.023)
	elseif device.cutout == "drop" then
		oval(model, "Drop", ink, 0, 0.423, 0.081, 0.052, 0.063, 0.023)
	elseif device.cutout == "dot" then
		oval(model, "Camera", ink, 0, 0.399, 0.081, 0.042, 0.042, 0.023)
	elseif device.cutout == "dual" or device.cutout == "pill" then
		oval(
			model,
			"Sensors",
			ink,
			0,
			0.396,
			0.081,
			if device.cutout == "dual" then 0.084 else 0.132,
			0.043,
			0.027
		)
	else
		piece(model, "Notch", ink, CF(0, 0.431, 0.083), 0.203, 0.053, 0.027)
	end
	piece(model, "Home indicator", paper, CF(0, -0.383, 0.084), 0.161, 0.023, 0.023)
	local cx, cy, scale, extra = 0.135, 0.331, 0.15, 0
	local cover = device.cover
	if cover then
		cx, cy, scale = -cover.x * 0.114, -cover.z * 0.109, cover.scale * 0.111
		extra = (cover.extension or 0) * 0.114
		if device.cluster == "plateau" then
			piece(model, "Camera shelf", device.rim, CF(0, cy, -0.057), 0.455, 0.303, 0.017)
		elseif device.cluster == "spine" then
			oval(
				model,
				"Camera spine",
				device.rim,
				cx + 0.34 * scale,
				cy,
				-0.057,
				0.72 * scale,
				1.91 * scale,
				0.025
			)
		else
			piece(
				model,
				"Barrel",
				device.rim,
				CF(cx, cy, -0.057) * tilt(0, 90, 0),
				0.019,
				1.52 * scale,
				1.52 * scale,
				"tube"
			)
			piece(
				model,
				"Optical plate",
				"172637",
				CF(cx, cy, -0.066) * tilt(0, 90, 0),
				0.011,
				1.38 * scale,
				1.38 * scale,
				"tube"
			)
		end
	end
	for _, lens in device.lenses do
		local x, y, d = cx - lens[1] * scale, cy - lens[2] * scale, lens[3] * scale
		oval(model, "Lens rim", device.rim, x, y, -0.072, d, d, 0.047)
		oval(model, "Back lens", ink, x, y, -0.085, d * 0.81, d * 0.81, 0.039)
	end
	local flash = device.flash
	oval(
		model,
		"Flash",
		cream,
		cx - flash[1] * scale - extra,
		cy - flash[2] * scale,
		-0.072,
		flash[3] * scale,
		flash[3] * scale,
		0.026
	)
	if cracked then
		local hit = V(-0.104, 0.171, 0.12)
		for _, edge in ipairs({
			V(-0.253, 0.335, 0.12),
			V(0.227, 0.404, 0.12),
			V(0.245, 0.123, 0.12),
			V(-0.245, 0.027, 0.12),
			V(0.085, -0.385, 0.12),
		}) do
			local corner = hit:Lerp(edge, 0.487) + V(0.051, 0.022, 0)
			bar(model, "Fracture", paper, hit, corner, 0.019)
			bar(model, "Fracture", paper, corner, edge, 0.019)
		end
	end
	return model
end

-- A separate pivot lets the fingertips close over the near edge of the case and open
-- again when it is passed across the counter. The handle and the screen stay visible.
function Art.grip(rig)
	local grip = group(rig.model, "Grip")
	local skin = (looks[rig.id] or looks[1])[2]
	for i = -1, 1 do
		local y = i * 0.096
		oval(grip, "Knuckle", skin, 0, y, -0.057, 0.139, 0.105, 0.194, tilt(i * 6, 0, 0))
		oval(grip, "Fingertip", skin, 0, y, 0.033, 0.175 - i * i * 0.024, 0.102, 0.109)
	end
	return grip
end

function Art.payment()
	local model = group(nil, "Fare")
	for i = 0, 2 do
		local base = CF(i * 0.058, i * 0.043, 0.042 * i) * tilt(0, 0, -i * 9)
		piece(model, "Note", "1F8867", base, 0.792, 0.437, 0.023)
		piece(model, "Pattern", "8BEEAE", base * CF(0, 0, 0.014), 0.711, 0.353, 0.022)
		piece(model, "Mark", "239876", base * CF(0, 0, 0.029), 0.244, 0.259, 0.034, "oval")
	end
	oval(model, "Seal", gold, 0.126, 0.085, 0.144, 0.105, 0.119, 0.029)
	return model
end

function Art.equipment(rig, clerk)
	local tool = group(rig.model, if clerk then "Card reader" else "Precision driver")
	local item
	if clerk then
		piece(tool, "Reader", ink, CF(0, -0.036, 0.214), 0.357, 0.211, 0.61)
		piece(tool, "Display", lagoon, CF(0, 0.076, 0.328), 0.288, 0.027, 0.244)
		piece(tool, "Light", gold, CF(0, 0.069, 0.124), 0.154, 0.028, 0.07)
		item = group(rig.model, "Ledger")
		piece(item, "Cover", sea, CF(), 0.908, 0.093, 0.697)
		for s = -1, 1, 2 do
			piece(item, "Page", paper, CF(s * 0.219, 0.055, 0) * tilt(0, 0, s * 3), 0.411, 0.075, 0.658)
			for i = 0, 3 do
				piece(
					item,
					"Entry",
					dusk,
					CF(s * 0.227, 0.102, 0.21 - 0.131 * i) * tilt(0, 0, s * 3),
					0.261,
					0.02,
					0.027
				)
			end
		end
	else
		bar(tool, "Grip", "EE6928", V(0, 0.347, 0), V(0, -0.207, 0), 0.189)
		bar(tool, "Cap", ink, V(0, 0.385, 0), V(0, 0.304, 0), 0.209)
		bar(tool, "Tip", "BFD3DF", V(0, -0.209, 0), V(0, -0.443, 0), 0.059)
		item = Art.phone("FFB226", false)
		item.Parent = rig.model
	end
	rig.tool, rig.item = tool, item
end

local function muzzle(head, radius, animal)
	local cat = animal == "cat"
	local width = if cat then 0.179 else 0.255
	for s = -1, 1, 2 do
		piece(
			head,
			"Muzzle",
			if cat then paper else "FFD99E",
			surface(radius, s * width * 0.344, -0.122, 0.032),
			width,
			0.153,
			0.13,
			"oval"
		)
		for i = 1, 2 do
			local base =
				surface(radius, s * (0.315 + i * 0.016), -0.082 - 0.056 * i, if cat then 0.006 else 0.056)
			piece(
				head,
				"Whisker",
				if cat then ink else "8C5038",
				base * tilt(0, 0, s * (21 - 16 * i)),
				if cat then 0.162 else 0.122,
				0.023,
				0.022,
				"oval"
			)
		end
	end
	piece(
		head,
		"Nose",
		if cat then "EF8678" else ink,
		surface(radius, 0, -0.06, 0.101),
		0.126,
		0.089,
		0.071,
		"oval"
	)
end

local function makeCat(rig)
	local head, body = rig.head, rig.body
	local radius = V(0.608, 0.501, 0.528)
	local orange, charcoal = "FC8B30", "493748"
	oval(head, "Cream", paper, 0, 0, 0, 1.216, 1.002, 1.056)
	for s = -1, 1, 2 do
		local fur = if s == -1 then charcoal else orange
		-- Rounded, tapered ear with the tips visible against the head.
		oval(head, "Ear", fur, s * 0.398, 0.389, -0.02, 0.39, 0.627, 0.4, tilt(3, 0, -s * 36))
		oval(head, "Tuft", fur, s * 0.515, 0.564, -0.031, 0.223, 0.322, 0.303, tilt(8, 0, -s * 22))
		oval(head, "Inner ear", "FF9E92", s * 0.451, 0.474, 0.094, 0.18, 0.322, 0.176, tilt(7, 0, -s * 35))
		piece(
			head,
			"Patch",
			fur,
			surface(radius, s * 0.303, 0.309, -0.048) * tilt(0, 0, s * 18),
			0.593,
			0.493,
			0.209,
			"oval"
		)
		eye(rig, head, surface(radius, s * 0.226, 0.003, 0.021), 0.183)
		piece(head, "Rose", "FF9C94", surface(radius, s * 0.379, -0.066, 0.015), 0.119, 0.073, 0.051, "oval")
		oval(body, "Haunch", fur, s * 0.245, -0.201, -0.036, 0.452, 0.5, 0.59)
		oval(body, "Foreleg", paper, s * 0.144, -0.145, 0.21, 0.256, 0.537, 0.302, tilt(-12, 0, 3 * s))
		oval(body, "Paw", cream, s * 0.146, -0.4, 0.327, 0.281, 0.166, 0.307)
	end
	muzzle(head, radius, "cat")
	oval(body, "Belly", paper, 0, 0.005, 0, 0.817, 0.909, 0.764)
	oval(body, "Collar", red, 0, 0.19, 0.02, 0.865, 0.205, 0.812)
	oval(body, "Bell", gold, 0, 0.106, 0.427, 0.217, 0.235, 0.227)
	oval(body, "Slot", "94572E", 0, 0.073, 0.536, 0.106, 0.028, 0.023)
	local tail = group(rig.model, "Striped tail")
	oval(tail, "Curl", orange, -0.238, 0.053, 0, 0.666, 0.194, 0.214, tilt(0, 0, -13))
	oval(tail, "Stripe", charcoal, -0.458, 0.189, -0.03, 0.224, 0.388, 0.212, tilt(-18, 0, 18))
	oval(tail, "Tip", cream, -0.461, 0.38, -0.102, 0.221, 0.287, 0.223, tilt(-23, 0, -17))
	rig.tail = tail
end

local function makeOtter(rig)
	local head, body = rig.head, rig.body
	local coat, sand = "894530", "FFD191"
	local radius = V(0.601, 0.483, 0.496)
	oval(head, "Coat", coat, 0, 0, 0, 1.202, 0.966, 0.992)
	oval(head, "Cheeks", sand, 0, -0.151, 0.159, 1.023, 0.641, 0.658)
	for s = -1, 1, 2 do
		oval(head, "Ear", coat, s * 0.486, 0.253, -0.035, 0.347, 0.374, 0.238)
		oval(head, "Inner ear", "C47758", s * 0.504, 0.288, 0.049, 0.207, 0.207, 0.112)
		eye(rig, head, surface(radius, s * 0.245, 0.018, 0.036), 0.173)
		oval(body, "Foot", "5C2D27", s * 0.301, -0.358, 0.214, 0.345, 0.246, 0.5, tilt(-4, 15 * s, 6 * s))
		oval(body, "Flipper", "71382B", s * 0.265, 0.008, 0.311, 0.241, 0.497, 0.274, tilt(-24, 0, -s * 44))
	end
	muzzle(head, radius, "otter")
	oval(body, "Belly", coat, 0, 0, 0, 0.899, 0.943, 0.872)
	oval(body, "Bib", sand, 0, -0.053, 0.216, 0.651, 0.717, 0.542)
	-- Five ridges on the scallop that Pip carries.
	for i = -2, 2 do
		oval(
			body,
			"Shell",
			if i % 2 == 0 then "FF8072" else "FFAE8D",
			i * 0.078,
			-0.024 - i ^ 2 * 0.012,
			0.483,
			0.137,
			0.344 - 0.017 * i ^ 2,
			0.15,
			tilt(0, 0, -i * 21)
		)
	end
	oval(body, "Shell hinge", red, 0, -0.197, 0.491, 0.239, 0.083, 0.123)
	local tail = group(rig.model, "Rudder")
	oval(tail, "Tail", coat, -0.232, 0, -0.303, 0.448, 0.235, 1.049, tilt(0, 52, 0))
	rig.tail = tail
end

local function makeGull(rig)
	local head, body = rig.head, rig.body
	local radius = V(0.536, 0.491, 0.489)
	oval(head, "Down", paper, 0, 0, 0, 1.072, 0.982, 0.978)
	oval(head, "Bill", "ED6A22", 0, -0.132, 0.503, 0.32, 0.132, 0.354)
	oval(head, "Beak", "FFB124", 0, -0.066, 0.517, 0.376, 0.15, 0.366)
	oval(head, "Sailor cap", "245B94", 0.053, 0.423, -0.039, 0.907, 0.369, 0.812, tilt(-7, 0, -13))
	oval(head, "Piping", lagoon, 0.023, 0.373, 0.011, 0.929, 0.146, 0.878, tilt(-7, 0, -13))
	oval(head, "Pom", gold, 0.087, 0.624, -0.063, 0.215, 0.217, 0.219)
	oval(body, "Breast", paper, 0, 0.042, 0, 0.911, 0.767, 0.937)
	oval(body, "Collar", "EC5647", 0, 0.224, 0, 0.929, 0.185, 0.923)
	oval(body, "Knot", red, -0.212, 0.173, 0.413, 0.212, 0.184, 0.154)
	rig.wings = {}
	for s = -1, 1, 2 do
		eye(rig, head, surface(radius, s * 0.184, 0.044, 0.026), 0.166)
		piece(head, "Blush", "FFAB87", surface(radius, s * 0.336, -0.031, 0.016), 0.151, 0.09, 0.049, "oval")
		oval(body, "Foot", "FF9634", s * 0.218, -0.373, 0.104, 0.341, 0.191, 0.451, tilt(0, s * 11, -4 * s))
		local wing = group(rig.model, "Wing")
		for j = 1, 3 do
			oval(
				wing,
				"Flight feather",
				if j == 1 then "516C91" else "AFCBE1",
				s * 0.081,
				-0.184 - j * 0.024,
				0.19 - j * 0.148,
				0.229,
				0.573,
				0.278,
				tilt(16, 0, s * 11)
			)
		end
		oval(wing, "Wing", "DBEDF4", s * 0.047, -0.066, -0.035, 0.314, 0.435, 0.554)
		rig.wings[s] = wing
	end
end

function Art.pet(id)
	local rig = {
		id = id,
		model = group(nil, if id == "bird" then "Sunny" elseif id == "otter" then "Pip" else "Miso"),
		eyes = {},
	}
	rig.head = group(rig.model, "Head")
	rig.body = group(rig.model, "Body")
	if id == "bird" then
		makeGull(rig)
	elseif id == "otter" then
		makeOtter(rig)
	else
		makeCat(rig)
	end
	return rig
end

-- Egg, hand-painted spots, a crack assembled in stages, and two rings of shell fragments.
function Art.egg(parent)
	local egg = { model = group(parent, "Bay egg"), cracks = {}, pieces = {} }
	oval(egg.model, "Shell", "89ECD4", 0, -0.078, 0, 1.379, 1.507, 1.379)
	oval(egg.model, "Crown", "89ECD4", 0, 0.147, 0, 1.266, 1.521, 1.266)
	local center = CF(0, -0.078, 0)
	local radius = V(0.69, 0.754, 0.69)
	for i = 0, 7 do
		local x = -0.57 + (i % 4) * 0.356 + math.floor(i / 4) * 0.093
		local y = if i > 3 then -0.414 else -0.158
		piece(
			egg.model,
			"Spot",
			if i % 3 == 0 then gold else paper,
			center * surface(radius, x, y, 0.003),
			0.174,
			0.181,
			0.061,
			"oval"
		)
	end
	flower(egg.model, CF(0.058, 0.39, 0.59) * tilt(-14, 6, 0), 0.72, paper)
	local prev = V(-0.56, 0.176, 0.419)
	for i = 1, 7 do
		local target = center * surface(radius, i * 0.153 - 0.561, 0.074 + (i % 2) * 0.156, 0.026).Position
		local line = bar(egg.model, "Crack", "2A8990", prev, target, 0.034)
		line.Transparency = 1
		table.insert(egg.cracks, line)
		prev = target
	end
	for i = 1, 22 do
		local color = ({ cream, "89ECD4", "47C9BA", paper, gold, red })[(i % 6) + 1]
		local width = if i <= 9 then 0.306 else 0.094
		local piecePart =
			piece(parent, "Fragment", color, CF(), width, width * 1.4, 0.097, if i <= 9 then "wedge" else nil)
		piecePart.Transparency = 1
		table.insert(egg.pieces, piecePart)
	end
	return egg
end

return Art
