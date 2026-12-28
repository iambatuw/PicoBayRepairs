-- All tips share a local contact point at the origin and a handle along +X.
local B = require(script.Parent.Shape)
local box, disc, rod = B.box, B.disc, B.rod
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local glow, metal = Enum.Material.Neon, Enum.Material.Metal
local carbon, steel, titanium, orange, gold = "192F40", "CBD6DA", "657988", "FF7144", "FFBC42"
local Tools = {}
Tools.__index = Tools

local function barrel(m, name, a, b, d, color, material)
	return rod(m, name, v(a, 0, 0), v(b, 0, 0), d, color, material)
end

local function ribs(m, x, count, spacing, d, c)
	for i = 0, count - 1 do
		barrel(m, "Rib", x + spacing * i, x + spacing * (i + 0.39), d, c)
	end
end

local function endCable(m, x)
	barrel(m, "Strain relief", x, x + 0.54, 0.28, titanium)
	ribs(m, x, 4, 0.136, 0.313, carbon)
	local last = v(x + 0.54, 0, 0)
	for i = 1, 10 do
		local p = v(x + 0.54 + 0.45 * i, -0.023 * i * i, 0.045 * i * i)
		rod(m, "Cord", last, p, 0.158, carbon)
		last = p
	end
end

local function hotAir(m, pro)
	local color = if pro then "11BCAB" else orange
	local barrelColor = if pro then "203D61" else carbon
	local tip = barrel(m, "Heating ring", 0, 0.102, 0.372, "FF9153", glow)
	barrel(m, "Nozzle", 0.076, 0.554, 0.414, steel, metal)
	barrel(m, "Nozzle collar", 0.544, 0.674, 0.559, titanium, metal)
	barrel(m, "Ceramic tube", 0.674, 1.306, 0.643, "DFE6DA", metal)
	ribs(m, 0.781, 5, 0.098, 0.655, titanium)
	barrel(m, "Guard", 1.265, 1.51, 0.886, barrelColor)
	barrel(m, "Barrel", 1.496, 3.067, 1.077, color)
	barrel(m, "Cuff", 1.552, 1.674, 1.099, "FFDB87")
	barrel(m, "Body", 3.067, 4.156, 1.097, barrelColor)
	ribs(m, 3.318, 5, 0.137, 1.113, titanium)
	barrel(m, "Dust filter", 4.147, 4.294, 0.894, color)
	barrel(m, "Filter grill", 4.29, 4.362, 0.736, carbon)
	for _, s in { -1, 1 } do
		box(m, "Switch housing", 2.415, 0.403, s * 0.144, 0.831, 0.221, 0.328, barrelColor)
		box(m, "LED", 2.581, 0.523, s * 0.079, 0.332, 0.048, 0.119, "83FCD2", glow)
		box(m, "Button", 2.142, 0.524, s * 0.063, 0.128, 0.058, 0.103, gold)
	end
	-- Pistol grip and trigger lean into the operator's palm.
	local a, b = v(3.255, -0.154, 0.133), v(3.512, -0.661, 1.493)
	rod(m, "Grip", a, b, 0.657, color)
	rod(m, "Rubber", a:Lerp(b, 0.36), a:Lerp(b, 0.93), 0.691, barrelColor)
	rod(m, "Trigger", v(2.914, -0.208, 0.435), v(2.919, -0.323, 0.813), 0.25, gold)
	endCable(m, 4.35)
	return tip
end

local function driver(m, pro)
	-- Cross wings clear the 0.238 by 0.060 socket, including at full depth.
	for i = 0, 1 do
		local wing = box(m, if i == 0 then "Blade" else "Cross wing", 0.034, 0, 0, 0.068, 0.222, 0.051, titanium, metal)
		wing.CFrame *= rot(i * math.pi / 2, 0, 0)
	end
	barrel(m, "Bit shoulder", 0.068, 0.126, 0.156, carbon, metal)
	barrel(m, "Bit", 0.126, 0.945, 0.193, steel, metal)
	barrel(m, "Chuck", 0.905, 1.379, 0.323, titanium, metal)
	ribs(m, 1.022, 3, 0.09, 0.337, carbon)
	local tint = if pro then "55DCCA" else gold
	barrel(m, "Cap", 1.363, 1.622, 0.431, tint)
	barrel(m, "Precision grip", 1.611, 3.78, 0.568, carbon)
	ribs(m, 1.706, 8, 0.081, 0.589, titanium)
	ribs(m, 3.354, 3, 0.05, 0.584, titanium)
	for i = 1, 6 do
		local a = i * math.pi / 3
		local p = box(
			m,
			"Grip flute",
			2.876,
			0.279 * math.cos(a),
			0.279 * math.sin(a),
			0.898,
			0.039,
			0.078,
			if i % 2 == 0 then tint else titanium
		)
		p.CFrame *= rot(a, 0, 0)
	end
	barrel(m, "Button", 3.502, 3.696, 0.581, tint)
	barrel(m, "Swivel", 3.78, 3.966, 0.420, steel, metal)
	barrel(m, "Finger rest", 3.966, 4.193, 0.683, tint)
	if pro then
		barrel(m, "Power LED", 1.535, 1.61, 0.468, "A0FEAE", glow)
	end
end

local function iron(m, pro)
	local tip = barrel(m, "Copper tip", 0, 0.348, 0.107, "FFD080", glow)
	barrel(m, "Bit", 0.348, 0.516, 0.167, "BC8756", metal)
	barrel(m, "Ceramic", 0.516, 1.356, 0.218, steel, metal)
	barrel(m, "Sleeve", 1.356, 1.848, 0.295, titanium, metal)
	ribs(m, 1.45, 3, 0.105, 0.324, carbon)
	local tint = if pro then "6ED6B6" else "EE8752"
	barrel(m, "Heat stop", 1.808, 1.997, 0.634, tint)
	barrel(m, "Grip", 1.997, 3.716, 0.582, carbon)
	ribs(m, 2.056, 6, 0.107, 0.601, titanium)
	barrel(m, "Tail", 3.716, 4.488, 0.58, tint)
	box(m, "Display", 3.209, 0.272, 0, 0.732, 0.09, 0.311, "0F1629")
	for i = 1, 3 do
		box(m, "Dial", 2.932 + 0.13 * i, 0.333, 0, 0.062, 0.043, 0.155, "FFCF79", glow)
	end
	endCable(m, 4.488)
	return tip
end

local function suction(m)
	disc(m, "Silicone lip", 0, 0.035, 0, 1.054, 0.061, carbon)
	disc(m, "Cup", 0, 0.106, 0, 0.927, 0.136, "31515C")
	disc(m, "Cup", 0, 0.197, 0, 0.711, 0.143, carbon)
	disc(m, "Pump", 0, 0.296, 0, 0.448, 0.165, orange)
	disc(m, "Plunger", 0, 0.428, 0, 0.203, 0.194, steel, metal)
	rod(m, "Bar", v(-0.671, 0.53, 0), v(0.671, 0.53, 0), 0.249, gold)
	barrel(m, "Housing", -0.311, 0.311, 0.32, orange).CFrame *= cf(0, 0.53, 0)
end

local function spudger(m)
	box(m, "Blade", 0.14, 0, 0, 0.28, 0.055, 0.248, "D5F5D5")
	box(m, "Neck", 0.502, 0, 0, 0.48, 0.082, 0.191, "47CFB5")
	barrel(m, "Nylon", 0.717, 3.265, 0.259, "2EB8AB")
	ribs(m, 0.837, 6, 0.093, 0.285, "1D7778")
	barrel(m, "Grip", 1.625, 2.994, 0.331, carbon)
end

local function tweezers(m)
	local jaws = {}
	for sign = -1, 1, 2 do
		local jaw = B.model(m, "Spring", cf(2.973, 0, 0))
		rod(jaw, "Tip", v(0, 0, sign * 0.046), v(0.449, 0, sign * 0.152), 0.064, steel, metal)
		B.line(jaw, "Arm", v(0.437, 0, sign * 0.153), v(2.972, 0, 0), 0.087, 0.157, titanium, metal)
		B.line(jaw, "Grip", v(1.004, 0, sign * 0.152), v(2.475, 0, sign * 0.048), 0.119, 0.175, "EC8842")
		disc(jaw, "Dimple", 1.197, 0.098, sign * 0.131, 0.08, 0.034, carbon)
		jaws[sign] = jaw
	end
	barrel(m, "Spring end", 2.927, 3.189, 0.179, steel, metal)
	return nil, jaws
end

local function roller(m)
	rod(m, "Gasket roller", v(0, 0.194, -0.242), v(0, 0.194, 0.242), 0.384, "99E9B8")
	for s = -1, 1, 2 do
		rod(m, "Axle", v(0, 0.19, s * 0.279), v(0.475, 0.355, 0), 0.078, steel, metal)
	end
	rod(m, "Neck", v(0.445, 0.351, 0), v(0.902, 0.33, 0), 0.138, "C2D9DA", metal)
	rod(m, "Roller grip", v(0.89, 0.33, 0), v(2.636, 0.33, 0), 0.386, gold)
	rod(m, "End", v(2.631, 0.33, 0), v(2.873, 0.33, 0), 0.354, carbon)
end

local builders = {
	heat = hotAir,
	driver = driver,
	iron = iron,
	lift = suction,
	plug = spudger,
	tweezers = tweezers,
	seal = roller,
}
local keyFor = {
	unscrew = "driver",
	screw = "driver",
	solder = "iron",
	desolder = "iron",
	unplug = "plug",
	peel = "tweezers",
	remove = "tweezers",
	install = "tweezers",
}

function Tools.new(parent, step, owned)
	local key = keyFor[step.kind] or step.kind
	if step.kind == "remove" and step.part == "display" then
		key = "lift"
	end
	if not builders[key] then
		return
	end
	local self = setmetatable(
		{ kind = key, part = step.part, wicking = step.kind == "desolder", clock = 0, spin = 0 },
		Tools
	)
	self.model = B.model(nil, "Tool")
	self.grip = B.model(self.model, step.tool or key)
	self.tip, self.jaws = builders[key](self.grip, owned and owned[key])
	if key ~= "lift" then
		-- A soft, short contact shadow remains readable at low graphics quality
		-- where tiny parts can fall below the shadow-map threshold.
		local shadow = box(
			self.model,
			"Tool shade",
			0,
			0,
			0,
			1.939,
			0.015,
			if key == "heat" then 0.498 else 0.174,
			"0B1B28"
		)
		shadow.Transparency = 1
		self.shadow = shadow
	end
	self.particles = {}
	if key == "iron" then
		local bead = disc(self.model, "Molten solder", 0, 0, 0, 0.214, 0.048, "FFD698", glow)
		bead.Transparency = 1
		self.bead = bead
	end
	if self.tip then
		local light = Instance.new("PointLight")
		light.Color = B.ink("FF963F")
		light.Range = if key == "heat" then 2.361 else 1.209
		light.Brightness = 0
		light.Parent = self.tip
		self.light = light
		for i = 1, if key == "heat" then 8 else 6 do
			local p = box(
				self.model,
				"Air",
				0,
				0,
				0,
				0.167,
				0.023,
				0.033,
				if i % 2 == 0 then "FFF8C1" else "FFA752",
				glow
			)
			p.Transparency = 1
			self.particles[i] = p
		end
	end
	self.model.Parent = parent
	return self
end

local function flow(self, pos, down)
	local hot = self.kind == "heat"
	if self.bead then
		-- Local tool feedback only. The actual joint changes on release
		-- after a successful temperature check.
		local warm = math.min(self.contactTime * 2.4, 1)
		self.bead.Transparency = if down then 0.8 - 0.68 * warm else 1
		if down then
			local diameter = 0.11
				+ 0.155 * (if self.wicking then 1 - warm else warm)
				+ 0.012 * math.sin(self.clock * 25)
			self.bead.Size = v(0.047, diameter, diameter)
			self.bead.CFrame = cf(pos) * rot(0, 0, math.pi / 2)
		end
	end
	self.light.Brightness = if down then (if hot then 1.43 else 1.8) else 0
	self.tip.Color = B.ink(if down then "FFE7AB" else "FF9D51")
	for i, p in self.particles do
		if down then
			local t = (self.clock * (if hot then 2.77 else 3.83) + i * 0.373) % 1
			local a = i * 2.4 + 0.254 * math.sin(t * 2.15 + i)
			local edge = if hot then 0.313 + 0.25 * t else 0.071 + t * 0.456
			local height = if hot then 0.719 * (1 - t) else 0.284 * math.sin(t * 2.821)
			local offset = v(math.cos(a) * edge, height + 0.059, math.sin(a) * edge)
			if hot then
				offset += v(0.209, 0, 0.161) * (1 - t)
			end
			p.CFrame = cf(pos + offset) * rot(0, -a, if hot then -0.915 else -0.73 + 1.68 * t)
			p.Transparency = 0.138 + 0.822 * math.abs(2 * t - 1)
		else
			p.Transparency = 1
		end
	end
end

function Tools:step(dt, worldPoint, down, orientation, spin, slotted)
	self.clock += dt
	self.contactTime = if down then (self.contactTime or 0) + dt else 0
	local kind = self.kind
	local parked = worldPoint == nil
	local goal = worldPoint or v(2.863, 0.443, 1504.173)
	local idle = if not down then 0.052 * math.sin(self.clock * 2.307) else 0
	local reach = if down then 0 else (if parked then 0 else 0.225)
	local vertical = if kind == "heat" then 0.616 elseif down then 0.003 else 0.051
	local target = goal + v(reach, vertical + idle + reach, reach * 0.45)
	local aim = self.position or target
	-- Ease into the grip once. After contact the object already provides
	-- a smoothed trajectory, so easing again would leave the tip behind.
	local tracking = down and kind ~= "heat" and kind ~= "seal"
	aim = if tracking and self.contactTime >= 0.074
		then target
		else aim:Lerp(target, 1 - math.exp(-dt * (if down then 58 else 21)))
	self.position = aim
	local side = if goal.X < -0.48 then -1 else 1
	local heading = if parked then 0.529 else -0.617
	if not down then
		heading += 0.032 * math.sin(self.clock * 1.926)
	end
	if down and kind == "tweezers" and self.part == "display" then
		heading = -2.619
	end
	if not parked and (kind == "heat" or kind == "seal" or kind == "iron" or kind == "driver") then
		-- Keep the handle out of the center of the phone while tracing a rim.
		local incline = if math.abs(goal.Z - 1500) > 3.17 then 0.236 else 0.617
		heading = if side < 0 then -math.pi + incline else -incline
	end
	self.heading = if self.heading
		then self.heading + (heading - self.heading) * (1 - math.exp(-dt * 17))
		else heading
	local pitch = if kind == "driver" then 1.082 + 0.32 * math.min(self.contactTime * 10, 1) else 0.537
	if kind == "lift" then
		pitch = 0
	end
	if kind == "seal" then
		pitch = 0.246
	end
	if spin then
		self.spin = spin
		self.grip["Cross wing"].Transparency = if slotted then 1 else 0
	end
	if self.jaws then
		for sign, jaw in self.jaws do
			local gap = 0.037 * (1 - math.min(1, self.contactTime * 12))
			jaw:PivotTo(self.grip:GetPivot() * cf(2.973, 0, 0) * rot(0, sign * gap, 0))
		end
	end
	-- The bit's local X maps to world Y. Applying the handle heading here
	-- would rotate the wings a second time relative to the socket.
	local engaged = kind == "driver" and down and spin ~= nil
	if engaged then
		aim = goal
		self.position = aim
		pitch = math.pi / 2
	end
	local tilt = if engaged then CFrame.identity else rot(0, self.heading, 0)
	self.grip:PivotTo(
		cf(aim) * (orientation or CFrame.identity) * tilt * rot(0, 0, pitch) * rot(self.spin, 0, 0)
	)
	if self.shadow then
		self.shadow.Transparency = if parked or aim.Y > 1.6 then 1 else (if down then 0.815 else 0.904)
		self.shadow.CFrame = cf(aim.X + 0.099, 0.084, aim.Z + 0.122) * tilt * cf(1.067, 0, 0)
	end
	if self.tip then
		flow(self, aim - v(0, vertical, 0), down and not parked)
	end
end

function Tools:destroy()
	self.model:Destroy()
end
return Tools
