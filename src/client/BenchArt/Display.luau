local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Devices = Catalog.devices
-- An illustrated lock screen, drawn directly on the moving display glass.
-- Coordinates use the physical panel's 400 x 850 artwork grid.
local Shape = require(script.Parent.Shape)
local Instrument = require(script.Parent.Instrument)
local ink = Shape.ink
local Display = {}
Display.__index = Display

local width, height = 400, 850
local function layer(parent, name)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundTransparency = 1
	f.Parent = parent
	return f
end

local function shape(parent, name, x, y, w, h, color, radius, angle, alpha)
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = ink(color)
	f.BackgroundTransparency = alpha or 0
	f.Rotation = angle or 0
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = f
	end
	f.Parent = parent
	return f
end

local function text(parent, x, y, w, h, words, color, font)
	local label = Instance.new("TextLabel")
	label.Name = words
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromOffset(x, y)
	label.Size = UDim2.fromOffset(w, h)
	label.BackgroundTransparency = 1
	label.Font = font or Enum.Font.GothamBold
	label.TextSize = h
	label.Text = words
	label.TextColor3 = ink(color)
	label.Parent = parent
	return label
end

local function gradient(parent, colors)
	local points = {}
	for _, pair in colors do
		table.insert(points, ColorSequenceKeypoint.new(pair[1], ink(pair[2])))
	end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(points)
	g.Rotation = 90
	g.Parent = parent
end

local function segment(parent, name, x1, y1, x2, y2, thickness, color, opacity)
	local dx, dy = x2 - x1, y2 - y1
	shape(
		parent,
		name,
		(x1 + x2) / 2,
		(y1 + y2) / 2,
		math.sqrt(dx * dx + dy * dy) + 1,
		thickness,
		color,
		nil,
		math.deg(math.atan2(dy, dx)),
		opacity
	)
end

local function coast(ui, customer, device)
	local reflections = {}
	local dusk = customer == 4 or customer == 7
	local skyTop = if dusk then "393769" else "115080"
	local skyMiddle = if dusk then "A473BD" else "27B4CA"
	if device.layout == 3 then
		skyTop, skyMiddle = "25315D", "7474D4"
	elseif device.layout == 2 then
		skyTop, skyMiddle = "144760", "32B5A5"
	elseif device.layout == 4 then
		skyTop, skyMiddle = "422D61", "CA6892"
	elseif device.layout == 5 then
		skyTop, skyMiddle = "1A365B", "6286A3"
	elseif device.layout == 6 then
		skyTop, skyMiddle = "4D2E4F", "B9706B"
	end
	local sky = shape(ui, "Sky", 200, 425, 400, 850, "FFFFFF", 36)
	gradient(sky, {
		{ 0, skyTop },
		{ 0.24, skyMiddle },
		{ 0.44, if dusk then "FF8F84" else "FFCF96" },
		{ 0.58, "FFC06C" },
		{ 1, "F18767" },
	})
	shape(ui, "Sun bloom", 115, 405, 178, 178, "FFE9AD", 95, 0, 0.75)
	shape(ui, "Sun", 115, 405, 146, 146, "FFF0AE", 80)
	for _, cloud in { { 67, 285, 128 }, { 315, 306, 166 }, { 242, 261, 58 }, { 50, 369, 98 }, { 313, 342, 96 } } do
		local x, y, w = cloud[1], cloud[2], cloud[3]
		shape(ui, "Cloud", x, y, w, 10, "FFF8EC", 8, 0, 0.38)
		shape(ui, "Cloud", x + w * 0.07, y - 6, w * 0.46, 18, "FFF8EC", 12, 0, 0.46)
	end
	for _, gull in { { 165, 306, 17 }, { 197, 338, 10 }, { 228, 296, 12 } } do
		local x, y, w = gull[1], gull[2], gull[3]
		shape(ui, "Gull", x - w * 0.44, y, w, 4, "224566", 2, 24)
		shape(ui, "Gull", x + w * 0.44, y, w, 4, "224566", 2, -24)
	end

	-- Headland and lookout. The striped lighthouse repeats the bay skyline.
	shape(ui, "Cape", 322, 491, 148, 148, "28748B", 80)
	shape(ui, "Cape", 253, 499, 118, 118, "2D8797", 67)
	shape(ui, "Cape", 370, 502, 58, 155, "174968", 26)
	shape(ui, "Cape", 266, 491, 110, 80, "27607A", 48)
	shape(ui, "Lighthouse", 306, 405, 38, 92, "FFEDC5", 3)
	shape(ui, "Band", 306, 390, 38, 22, "E04839")
	shape(ui, "Band", 306, 436, 38, 22, "E04839")
	shape(ui, "Gallery", 306, 359, 53, 8, "1E415B", 3)
	local lantern = shape(ui, "Lantern", 306, 345, 28, 21, "FFCD54")
	shape(ui, "Roof", 306, 334, 38, 11, "E04839", 3)
	shape(ui, "Finial", 306, 325, 5, 13, "1E415B")
	shape(ui, "Window", 306, 415, 11, 14, "22516B", 3)
	shape(ui, "Brush", 354, 458, 87, 60, "20516B", 34)
	shape(ui, "Brush", 287, 467, 109, 38, "20516B", 24)

	local water = shape(ui, "Sea", 200, 687, 400, 326, "FFFFFF", 36)
	gradient(water, { { 0, "40BFC7" }, { 0.45, "137D9A" }, { 1, "122D59" } })
	shape(ui, "Horizon", 200, 504, 400, 61, "40BFC7")
	shape(ui, "Skimming wave", 200, 476, 400, 4, "AFFAD8")
	for i, w in { 122, 72, 114, 71, 97, 50, 67, 48, 17 } do
		local x = 115 + math.sin(i * 7) * 13
		local band = shape(ui, "Reflection", x, 478 + i * 10, w, 6, "FFE49A", 4, 0, 0.02 + i * 0.07)
		table.insert(reflections, { band = band, home = x, y = 478 + i * 10 })
	end
	for _, wave in
		{
			{ 28, 495, 42 },
			{ 312, 509, 110 },
			{ 355, 548, 87 },
			{ 265, 557, 51 },
			{ 60, 604, 92 },
			{ 170, 648, 74 },
			{ 302, 691, 154 },
			{ 88, 738, 126 },
			{ 33, 529, 39 },
			{ 236, 589, 30 },
			{ 247, 751, 65 },
		}
	do
		shape(ui, "Wave", wave[1], wave[2], wave[3], 5, "9DFBF2", 3, 0, 0.47)
	end
	-- A small clinker boat with a cream sail.
	local craft = layer(ui, "Harbor sail")
	shape(craft, "Mast", 265, 591, 5, 81, "25395A")
	for i = 0, 7 do
		local w = 6 + i * 5
		shape(craft, "Mainsail", 270 + w / 2, 558 + i * 8, w, 8, "FFF3D4")
		shape(craft, "Jib", 260 - w * 0.32, 574 + i * 6, w * 0.64, 6, "FF966E")
	end
	shape(craft, "Hull", 273, 633, 90, 16, "203956", 9)
	shape(craft, "Wake", 284, 644, 113, 4, "E0FFF4", 3)
	shape(craft, "Wake", 251, 654, 68, 3, "E0FFF4", 3)

	for i = 1, 4 do
		shape(
			ui,
			"Signal",
			(if device.cutout == "corner" then 73 else 31) + 6 * i,
			40 - i * 1.5,
			4,
			3 + i * 3,
			"FFF8DF",
			1
		)
	end
	if device.layout == 2 then
		text(ui, 108, 107, 182, 59, "09:41", "FFFFFF", Enum.Font.GothamBold)
		text(ui, 116, 161, 210, 19, "Sunday in Pico Bay", "FEFDDB", Enum.Font.GothamMedium)
	elseif device.layout == 3 then
		text(ui, 200, 89, 340, 21, "Sunday in Pico Bay", "FEFDDB", Enum.Font.GothamMedium)
		text(ui, 200, 151, 360, 86, "09:41", "FFFFFF", Enum.Font.GothamBlack)
	else
		text(ui, 200, 110, 360, 73, "09:41", "FFFFFF", Enum.Font.GothamMedium)
		text(ui, 200, 170, 340, 21, "Sunday in Pico Bay", "FEFDDB", Enum.Font.GothamMedium)
	end
	return { reflections = reflections, craft = craft, lantern = lantern }
end

local function fractures(ui)
	-- Forks meet at one impact point. Dark borders lift the bright hairline
	-- against the sky as well as the deeper colors at the bottom of the LCD.
	local paths = {
		{ { 118, 327 }, { 129, 302 }, { 115, 258 }, { 74, 207 }, { 67, 157 }, { 4, 101 } },
		{ { 115, 258 }, { 103, 228 }, { 120, 183 }, { 104, 82 }, { 111, 2 } },
		{ { 118, 327 }, { 151, 304 }, { 179, 305 }, { 225, 260 }, { 320, 231 }, { 397, 144 } },
		{ { 179, 305 }, { 212, 314 }, { 261, 287 }, { 309, 284 } },
		{ { 118, 327 }, { 170, 352 }, { 188, 349 }, { 256, 420 }, { 299, 433 }, { 375, 492 }, { 399, 496 } },
		{ { 256, 420 }, { 274, 472 }, { 320, 493 }, { 335, 578 } },
		{ { 118, 327 }, { 121, 375 }, { 174, 502 }, { 152, 544 }, { 169, 617 }, { 151, 762 }, { 187, 848 } },
		{ { 121, 375 }, { 88, 420 }, { 32, 464 }, { 2, 528 } },
		{ { 174, 502 }, { 215, 528 }, { 225, 579 } },
		{ { 118, 327 }, { 73, 329 }, { 35, 311 }, { 2, 324 } },
		{ { 118, 327 }, { 88, 308 }, { 80, 283 }, { 2, 253 } },
		{ { 118, 327 }, { 92, 366 }, { 2, 399 } },
		{
			{ 88, 308 },
			{ 107, 292 },
			{ 129, 302 },
			{ 151, 304 },
			{ 170, 352 },
			{ 121, 375 },
			{ 92, 366 },
			{
				73,
				329,
			},
			{
				88,
				308,
			},
		},
		{ { 80, 283 }, { 88, 256 }, { 115, 258 }, { 166, 252 }, { 179, 305 } },
		{ { 35, 311 }, { 47, 358 }, { 83, 369 }, { 88, 420 } },
		{ { 170, 352 }, { 162, 383 }, { 143, 399 }, { 132, 402 } },
	}
	for run, path in paths do
		for i = 2, #path do
			local a, b = path[i - 1], path[i]
			local widthPx = if run % 2 == 0 or run > 12 then 1.3 else 2.4
			segment(ui, "Fissure", a[1], a[2] + 1, b[1], b[2] + 1, widthPx + 1, "102338", 0.25)
			segment(ui, "Glint", a[1], a[2], b[1], b[2], widthPx, "D9FFFF", 0.12)
		end
	end
	shape(ui, "Impact", 118, 327, 18, 23, "CDF0EF", 3, 36, 0.14)
	shape(ui, "Impact", 114, 333, 11, 17, "588F9F", 3, 67, 0.12)
	shape(ui, "Dead line", 147, 422, 3, 844, "FF8BA2", nil, 0, 0.2)
	shape(ui, "Dead line", 145, 422, 1, 844, "142946")
end

-- A second impact radiates from the lower right. Short connecting splinters
-- break up the rings while leaving the clock and edge guides legible.
local function shattered(ui)
	local rng = Random.new(912)
	local last = {}
	for ray = 1, 15 do
		local theta = (ray - 1) * math.pi / 7 + rng:NextNumber(-0.08, 0.08)
		local x, y = 297, 600
		for i, d in { 25, 54, 93, 150, 243, 368 } do
			local length = d * rng:NextNumber(0.86, 1.14)
			local bend = theta + rng:NextNumber(-0.11, 0.11)
			local nx = math.clamp(297 + math.cos(bend) * length, 7, 393)
			local ny = math.clamp(600 + math.sin(bend) * length, 15, 832)
			segment(ui, "Split", x, y + 1, nx, ny + 1, 3, "0B3244", 0.27)
			segment(ui, "Shard", x, y, nx, ny, 1.8, "EFFAFF", 0.13)
			if last[i] and last[i].ray == ray - 1 and (i < 3 or rng:NextNumber() < 0.42) then
				segment(ui, "Chip", nx, ny, last[i].x, last[i].y, 1.6, "C2F4FF", 0.23)
			end
			last[i] = { x = nx, y = ny, ray = ray }
			x, y = nx, ny
			if nx == 7 or nx == 393 or ny == 832 then
				break
			end
		end
	end
	shape(ui, "Dead pixels", 298, 601, 29, 18, "0C2238", 7, -24)
	shape(ui, "LCD bleed", 306, 609, 13, 15, "602670", 5, 30)
	for i = 1, 3 do
		shape(
			ui,
			"Pixel streak",
			307 + 3 * i,
			723,
			1.6,
			237,
			if i == 1 then "EF72DF" else "AFFFE0",
			nil,
			0,
			0.21
		)
	end
end

local names = {
	display = "Touch response",
	battery = "Battery health",
	port = "Charge current",
	notch = "Front sensor",
	frame = "Chassis fit",
	speaker = "Audio output",
	camera = "Rear camera",
	button = "Side key",
}

-- Native frame coordinates are shared by the mounted display and album viewer.
local function bezel(ui, device)
	local kind = device.cutout
	local function lens(x, y, d)
		shape(ui, "Lens", x, y, d, d, "11233B", d / 2)
		shape(ui, "Iris", x, y, d * 0.69, d * 0.69, "08111E", d / 2)
		shape(ui, "Reflection", x - 2, y - 2, 4, 4, "527699", 2)
	end
	local island
	if kind == "pill" then
		local body = shape(ui, "Live capsule", 200, 40, 107, 32, "060A10", 16)
		lens(233, 40, 18)
		local indicators = {}
		for i = 1, 3 do
			indicators[i] = shape(ui, "Check light", 124 + i * 15, 40, 9, 9, "39505A", 5)
			indicators[i].Visible = false
		end
		island = { body = body, lights = indicators, span = 107 }
	elseif kind == "dual" then
		shape(ui, "Twin camera", 200, 38, 69, 29, "060A10", 15)
		lens(182, 38, 17)
		lens(218, 38, 17)
	elseif kind == "notch" then
		-- Fill right up to the upper edge, leaving only the lower corners round.
		shape(ui, "Receiver", 200, 11, 160, 22, "09192E")
		shape(ui, "Receiver lip", 200, 24, 160, 38, "09192E", 19)
		shape(ui, "Ear grille", 200, 18, 64, 5, "324351", 3)
		lens(141, 24, 16)
	elseif kind == "drop" then
		shape(ui, "Collar", 200, 9, 42, 18, "09192E")
		shape(ui, "Tear drop", 200, 15, 42, 43, "09192E", 21)
		lens(200, 19, 19)
	else
		local x = if kind == "corner" then 45 else 200
		shape(ui, "Punch hole", x, 36, 25, 25, "060A10", 13)
		lens(x, 36, 16)
	end
	shape(ui, "Battery", 351, 36, 31, 16, "FFFFFF", 4)
	shape(ui, "Battery", 369, 36, 3, 8, "FFFFFF", 2)
	shape(ui, "Battery", 351, 36, 27, 12, "204462", 2)
	return shape(ui, "Charge", 351, 36, 23, 9, "D5FFAC", 2), island
end

function Display.preview(parent, job)
	local device = Devices.identify(job)
	coast(parent, job.customer or 1, device)
	bezel(parent, device)
	shape(parent, "Gesture bar", 200, 829, 124, 6, "FFFFFF", 4)
end

function Display.new(glass, job)
	local self = setmetatable({}, Display)
	local ui = Shape.surface(glass, "Lock screen", CFrame.new(0, 0, 0), 4, 8.5, Vector2.new(width, height))
	local device = Devices.identify(job)
	self.sky = coast(ui, job.customer, device)
	self.clock = 0
	self.accumulator = 0
	self.results = Catalog.checks(job)
	self.checks = {}
	self.charge, self.island = bezel(ui, device)
	self.cracks = layer(ui, "Broken glass")
	if job.fault == "display" or job.shattered then
		fractures(self.cracks)
		if job.shattered then
			shattered(self.cracks)
		end
	end
	self.diag = layer(ui, "Pico diagnostics")
	shape(self.diag, "Instrument", 200, 490, 372, 343, "092634", 32, 0, 0.07)
	self.instrument = Instrument(self.diag, job.fault, shape, text)
	text(
		self.diag,
		200,
		417,
		350,
		30,
		if job.shattered then "Overhaul check" else names[job.fault] or "Phone check",
		"F0FFF1"
	)
	self.result = text(self.diag, 200, 457, 350, 24, "Diagnostics", "CCF5EA", Enum.Font.GothamMedium)
	self.status = text(self.diag, 200, 494, 350, 20, "System check", "8CF4BC")
	self.cells = {}
	for i = 1, 3 do
		local x = 80 + (i - 1) * 120
		shape(self.diag, "Ring", x, 570, 83, 83, "7EC5C6", 42)
		local b = shape(self.diag, "Contact", x, 570, 77, 77, "234459", 40)
		local label = text(self.diag, x, 570, 60, 27, tostring(i), "FFFCE5")
		self.cells[i] = { b, label }
	end
	shape(ui, "Gesture bar", 200, 829, 124, 6, "FFFFFF", 4)
	self.battery = job.fault == "battery" or job.fault == "port"
	self:set(false, false, false, {})
	return self
end

function Display:set(fresh, testing, passed, progress)
	self.cracks.Visible = not fresh
	local low = self.battery and not fresh
	self.charge.Size = UDim2.fromOffset(if low then 6 else 23, 9)
	self.charge.Position = UDim2.fromOffset(if low then 343 else 351, 36)
	self.charge.BackgroundColor3 = ink(if low then "FF6047" else "C4FFA2")
	self.diag.Visible = testing or passed
	if not self.diag.Visible then
		return
	end
	local n = 0
	for i, cell in self.cells do
		local amount = if passed then 1 else progress["t" .. i] or 0
		local done = amount >= 1
		if done and not self.checks[i] then
			self.lastCheck = i
		end
		self.checks[i] = done
		if done then
			n += 1
		end
		cell[1].BackgroundColor3 = ink("234459"):Lerp(ink("8CF4BC"), math.clamp(amount, 0, 1))
		cell[2].TextColor3 = ink(if done then "133D3D" else "FFFCE5")
		cell[2].Text = if done then "OK" else tostring(i)
	end
	self.result.Text = if n == 0 then "Run all three checks" else self.results[self.lastCheck]
	self.status.Text = if n == 3 then "All checks passed" else n .. " / 3 passed"
	self.completed = n
	if self.island then
		for i, light in self.island.lights do
			light.BackgroundColor3 = ink(if self.checks[i] then "71EDB7" else "34434E")
		end
	end
	self.instrument(self.clock, n, self.checks, self.lastCheck)
end

-- A low update rate keeps the hand-drawn display lively without redrawing
-- the SurfaceGui every frame. The hidden panel does no work off the hinge.
function Display:step(dt)
	self.accumulator += dt
	if self.accumulator < 1 / 14 then
		return
	end
	self.clock += self.accumulator
	self.accumulator = 0
	local t = self.clock
	if self.island and self.diag.Visible then
		local island = self.island
		local target = if self.completed == 3 then 160 else 182
		island.span += (target - island.span) * 0.48
		island.body.Size = UDim2.fromOffset(island.span, 32)
		for _, light in island.lights do
			light.Visible = island.span > 152
		end
	end
	if self.diag.Visible then
		self.instrument(t, self.completed, self.checks, self.lastCheck)
	else
		self.sky.craft.Position =
			UDim2.fromOffset(math.round(10 * math.sin(t * 0.51)), math.round(4 * math.sin(t * 2.23)))
		self.sky.lantern.BackgroundColor3 =
			ink("FFCA51"):Lerp(ink("FFFBDF"), math.max(0, math.cos(t * 2.21)) ^ 12)
		for i, band in self.sky.reflections do
			band.band.Position = UDim2.fromOffset(math.round(band.home + 6 * math.sin(i + t * 1.84)), band.y)
		end
	end
end

return Display
