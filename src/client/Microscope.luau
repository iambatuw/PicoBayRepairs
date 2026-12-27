local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Corrosion = require(game:GetService("ReplicatedStorage").Shared.Corrosion)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local frame, hex, U, V = Paper.frame, Color3.fromHex, UDim2.fromOffset, Vector2.new
local Microscope = {}

-- Optical coordinates, independent of the size of the eyepiece.
local center = V(280, 280)
local sites = {
	{ id = "A", pos = V(153, 205), label = "Power" },
	{ id = "B", pos = V(408, 231), label = "Display" },
	{ id = "C", pos = V(280, 409), label = "Charge" },
}
local gold, copper, trace = hex("F5B855"), hex("8B521F"), hex("459A76")
local solder, steel = hex("B7DBD1"), hex("567880")

local function gradient(obj, a, b, angle)
	local shade = Instance.new("UIGradient")
	shade.Color = ColorSequence.new(a, b)
	shade.Rotation = angle
	shade.Parent = obj
	return obj
end

local function disc(parent, name, x, y, r, color)
	return frame(parent, name, x - r, y - r, r * 2, r * 2, color, r)
end

local function line(parent, a, b, width, color)
	local d = b - a
	local mid = (a + b) / 2
	local bar = frame(parent, "Line", mid.X - d.Magnitude / 2, mid.Y - width / 2, d.Magnitude, width, color, 1)
	bar.Rotation = math.deg(math.atan2(d.Y, d.X))
	return bar
end

local function via(parent, p)
	disc(parent, "Annulus", p.X, p.Y, 5, gold)
	disc(parent, "Bore", p.X, p.Y, 3, c.dark)
end

local function chip(board)
	for _, sign in { -1, 1 } do
		for n = -3, 3 do
			local offset = n * 12
			for _, across in { true, false } do
				local function xy(distance)
					return if across
						then V(280 + sign * distance, 270 + offset)
						else V(280 + offset, 270 + sign * distance)
				end
				local endPoint = xy(84 + (3 - math.abs(n)) * 5)
				line(board, xy(46), endPoint, 4, trace)
				if n % 2 == 0 then
					via(board, endPoint)
				end
				line(board, xy(46), xy(68), 9, steel)
				line(board, xy(47), xy(66), 6, solder)
				line(board, xy(59), xy(62), 6, c.white)
			end
		end
	end
	frame(board, "Shadow", 224, 218, 116, 115, c.dark, 7)
	gradient(frame(board, "IC", 224, 214, 112, 112, c.white, 6), hex("405157"), hex("101C25"), 65)
	frame(board, "Bevel", 230, 215, 99, 2, steel, 1)
	disc(board, "Pin1", 238, 229, 5, c.dark)
	Paper.center(board, "PICO", 228, 243, 104, 30, f.title, 24, solder)
	Paper.center(board, "B7  041", 228, 274, 104, 21, f.mono, 15, solder)
end

local function optics(lens)
	gradient(disc(lens, "Barrel", 280, 280, 279, c.white), steel, c.dark, 72)
	disc(lens, "Rubber", 280, 280, 273, c.dark)
	for i = 1, 72 do
		local angle = math.rad(i * 5)
		local dir = V(math.cos(angle), math.sin(angle))
		local major = i % 6 == 0
		line(
			lens,
			center + dir * 253,
			center + dir * (if major then 267 else 259),
			2,
			if major then gold else steel
		)
	end
	disc(lens, "Brass", 280, 280, 248, gold)
	local board = gradient(disc(lens, "Board", 280, 280, 245, c.white), hex("26775A"), hex("053439"), 53)
	-- Draw on the lens itself so every component shares the same coordinate space.
	board.Name = "SolderMask"
	for sign = -1, 1, 2 do
		for i = 0, 4 do
			local x = 280 + sign * (55 + i * 12)
			local start = V(x, 195)
			local bend = V(x, 141 + i * 7)
			local stop = bend + V(-sign * 42, -42)
			line(lens, start, bend, 5, trace)
			line(lens, bend, stop, 5, trace)
			via(lens, stop)
			local foot = V(x, 354)
			local elbow = foot + V(sign * 51, 51)
			line(lens, foot, elbow, 5, trace)
			line(lens, elbow, elbow + V(0, 37 - i * 9), 5, trace)
			via(lens, elbow + V(0, 37 - i * 9))
		end
		for i = 0, 6 do
			local x, y = 280 + sign * 164, 274 + i * 16
			line(lens, V(x - sign * 23, y), V(x + sign * 34, y), 5, trace)
			gradient(frame(lens, "Terminal", x - 20, y - 6, 40, 12, c.white, 3), c.cream, steel, 88)
			frame(lens, "Ceramic", x - 11, y - 7, 22, 14, if i % 3 == 0 then c.dark else hex("A26C40"), 2)
			frame(lens, "Glaze", x - 9, y - 5, 18, 2, c.tan, 1).BackgroundTransparency = 0.42
		end
	end
	frame(lens, "Connector", 222, 82, 116, 55, c.dark, 6)
	for i = 0, 8 do
		gradient(frame(lens, "Finger", 230 + i * 11.5, 91, 8, 47, c.white, 2), c.lemon, gold, 80)
	end
	Paper.center(lens, "J04", 230, 139, 100, 20, f.mono, 16, solder)
	Paper.center(lens, "PB • 02", 220, 465, 120, 19, f.mono, 15, solder)
	chip(lens)
	for _, site in sites do
		local x, y = site.pos.X, site.pos.Y
		disc(lens, "MaskOpening", x, y, 34, c.dark)
		disc(lens, "Contact", x, y, 30, copper)
		gradient(disc(lens, "Plating", x, y - 2, 28, c.white), hex("FFFABA"), hex("E49623"), 59)
		for i = 0, 3 do
			line(lens, V(x - 18, y + 4 * i), V(x + 16, y - 13 + 4 * i), 1, c.cream).BackgroundTransparency = 0.5
		end
		via(lens, site.pos)
	end
	for i = 1, 5 do
		Paper.outline(disc(lens, "Falloff", 280, 280, 245 - i * 6, nil), 6, c.dark).Transparency = 0.57
			+ i * 0.08
	end
end

local function deposits(lens, site, count, inspect)
	local x, y = site.pos.X, site.pos.Y
	local clean = count == Corrosion.passes
	local selected = inspect and site.id == "C"
	local color = if selected then c.gold elseif clean then c.aqua else c.cream
	if not clean then
		-- A stable spiral of oxide nodules recedes toward the contact with each pass.
		for i = (Corrosion.passes - count) * 10, 1, -1 do
			local a = i * 2.4 + x
			local r = math.sqrt(i) * 6.5
			local px, py = x + math.cos(a) * r, y + math.sin(a) * r
			local size = 6 + (i * 7 % 9)
			disc(lens, "Oxide", px, py + 2, size, hex("075A50"))
			disc(lens, "Bloom", px, py, size - 1, if i % 3 == 0 then hex("71F7C0") else hex("21CEAC"))
			disc(lens, "Salt", px - 2, py - 3, i % 4 + 1, c.mint)
		end
	end
	local badge = disc(lens, site.id, x - 39, y - 37, 14, color)
	Paper.outline(badge, 2, c.dark)
	if clean and not selected then
		Paper.icon(badge, "check", 5, 5, 18, c.teal)
	else
		Paper.center(badge, site.id, 0, 0, 28, 28, f.title, 17)
	end
	if selected then
		Paper.outline(disc(lens, "TestPoint", x, y, 43, nil), 3, color)
		for n = 0, 3 do
			local dir = V(math.cos(n * math.pi / 2), math.sin(n * math.pi / 2))
			line(lens, site.pos + dir * 35, site.pos + dir * 51, 3, color)
		end
	end
end

local function brush(lens)
	local tool = frame(lens, "Brush", 0, 0, 0, 0, nil, nil, 5)
	frame(tool, "Shade", -11, -162, 31, 170, c.dark, 15).BackgroundTransparency = 0.7
	for i = -6, 6 do
		line(tool, V(i * 1.6, -37), V(i * 3, 3 - (i % 3)), 4, if i % 2 == 0 then c.cream else c.tan)
	end
	gradient(frame(tool, "Handle", -12, -184, 24, 123, c.white, 10), c.gold, c.rust, 0)
	frame(tool, "Gloss", -8, -177, 4, 99, c.lemon, 3)
	gradient(frame(tool, "Ferrule", -14, -73, 28, 44, c.white, 4), c.white, steel, 10)
	for _, y in { -67, -62, -37 } do
		frame(tool, "Ridge", -14, y, 28, 2, steel)
	end
	tool.Rotation = 36
	tool.Visible = false
	return tool
end

local function notes(ui, page, x, y, counts, inspect, gamepad)
	local kit = ui.kit
	local card = kit:sheet(page, "Inspection", x, y, 302, 340, c.paper, 15)
	frame(card, "Tape", 100, -9, 102, 21, c.lemon, 2).Rotation = -3
	Paper.label(card, "MICROSCOPE   /   40×", 23, 25, 260, 23, f.mono, 16, c.teal)
	Paper.label(card, if inspect then "Final check" else "Water damage", 22, 52, 260, 41, f.display, 33)
	local hint = if inspect
		then "Click the gold contact at C to finish the inspection."
		else "Hold and drag the brush back and forth over each green patch."
	if gamepad then
		hint = if inspect
			then "Press A to inspect the gold contact at C."
			else "Move the left stick back and forth. The brush moves to each patch."
	end
	Paper.label(card, hint, 23, 96, 258, 60, f.body, 18, c.ink, nil, true)
	Paper.dash(card, 22, 166, 258)
	local bars = {}
	for i, site in sites do
		local top = 184 + (i - 1) * 46
		local count = counts[site.id]
		local badge =
			disc(card, site.id, 37, top + 16, 15, if count == Corrosion.passes then c.mint else c.lemon)
		Paper.center(badge, site.id, 0, 0, 30, 30, f.title, 17)
		Paper.label(card, site.label, 62, top, 108, 32, f.bold, 19)
		bars[site.id] = {}
		for pass = 1, Corrosion.passes do
			local bar = frame(
				card,
				"Progress",
				165 + (pass - 1) * 31,
				top + 11,
				27,
				10,
				if pass <= count then c.teal else c.tan,
				4
			)
			bars[site.id][pass] = bar
		end
		if count == Corrosion.passes then
			Paper.icon(card, "check", 259, top + 6, 20, c.teal)
		end
	end
	return bars
end

local function flick(kit, lens, pos, direction)
	if kit.still then
		return
	end
	for i = -2, 2 do
		local particle = disc(lens, "Flake", pos.X, pos.Y, 2 + (i % 3), if i % 2 == 0 then c.mint else c.aqua)
		local dest = pos + direction * (22 + i * i * 3) + V(-direction.Y, direction.X) * i * 12
		kit:tween(particle, 0.29, { Position = U(dest.X, dest.Y), BackgroundTransparency = 1 })
		task.delay(0.33, function()
			particle:Destroy()
		end)
	end
end

local function operate(ui, lens, bars, counts, inspect, gamepad)
	-- Only physical motion survives a redraw. Server state determines which
	-- deposits remain, and disconnecting a view stops its sampling loop.
	local job = ui.state.job
	local motion = ui.scopeMotion
	if not motion or motion.ticket ~= job.id then
		motion = { ticket = job.id, distance = {}, lastSent = 0, lastFlick = 0 }
		ui.scopeMotion = motion
	end
	local function finish()
		ui.foley:play("check")
		ui:send("scrub", "inspect")
	end
	local function localPoint(point)
		return (point - lens.AbsolutePosition) * (560 / math.max(1, lens.AbsoluteSize.X))
	end
	local function cursor()
		if motion.touch then
			local p = motion.touch.Position
			return localPoint(V(p.X, p.Y))
		end
		return localPoint(UIS:GetMouseLocation() - GuiService:GetGuiInset())
	end

	lens.Active = true
	lens.InputBegan:Connect(function(input)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local p = localPoint(V(input.Position.X, input.Position.Y))
		if inspect then
			if (p - sites[3].pos).Magnitude < 52 then
				finish()
			end
			return
		end
		motion.touch = if touch then input else nil
		motion.previous = p
	end)
	if inspect then
		ui.kit.primary = finish
		return
	end
	local tool = brush(lens)

	local function scrub(pos, delta)
		local now = os.clock()
		for _, site in sites do
			local id = site.id
			local count = counts[id]
			if count == Corrosion.passes or (pos - site.pos).Magnitude > 52 then
				continue
			end
			local distance = math.min(71, (motion.distance[id] or 0) + math.min(28, delta.Magnitude))
			local bar = bars[id][count + 1]
			bar.BackgroundColor3 = c.honey
			bar.Size = U(math.max(3, distance / 71 * 27), 10)
			if now - motion.lastFlick > 0.09 then
				flick(ui.kit, lens, pos, delta.Unit)
				motion.lastFlick = now
			end
			if distance >= 71 and now - motion.lastSent >= 0.14 then
				ui.foley:play(if count == Corrosion.passes - 1 then "pop" else "swipe", 1 + count * 0.13)
				ui:send("scrub", id .. (count + 1))
				motion.lastSent = now
				distance = 0
			end
			motion.distance[id] = distance
		end
	end

	-- Center the stick on each dirty contact in turn. Ignore stick drift
	-- and reset the reference point when advancing to a fresh contact.
	if gamepad then
		local origin
		for _, site in sites do
			if counts[site.id] < Corrosion.passes then
				origin = site.pos
				break
			end
		end
		tool.Visible = true
		task.spawn(function()
			local previous
			while lens.Parent and UIS:GetGamepadConnected(gamepad) do
				local offset = V(0, 0)
				for _, input in UIS:GetGamepadState(gamepad) do
					if input.KeyCode == Enum.KeyCode.Thumbstick1 then
						local raw = V(input.Position.X, -input.Position.Y)
						if raw.Magnitude > 0.2 then
							offset = raw.Unit * (math.min(1, raw.Magnitude) - 0.2) * 52
						end
						break
					end
				end
				local p = origin + offset
				tool.Position = U(p.X, p.Y)
				if previous and (p - previous).Magnitude >= 2 then
					scrub(p, p - previous)
					previous = p
				elseif not previous then
					previous = p
				end
				RunService.RenderStepped:Wait()
			end
		end)
		return
	end

	task.spawn(function()
		while lens.Parent do
			local touch = motion.touch
			if
				touch
				and (
					touch.UserInputState == Enum.UserInputState.End
					or touch.UserInputState == Enum.UserInputState.Cancel
				)
			then
				motion.touch = nil
				motion.previous = nil
			elseif not touch and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				motion.previous = nil
			end
			local p = cursor()
			tool.Visible = (p - center).Magnitude < 246
			tool.Position = U(p.X, p.Y)
			local delta = if motion.previous then p - motion.previous else V(0, 0)
			if motion.previous then
				motion.previous = p
				if tool.Visible and delta.Magnitude > 0.01 then
					scrub(p, delta)
				end
			end
			if not ui.kit.still then
				tool.Rotation = 36 - math.clamp(delta.X, -10, 10)
			end
			RunService.RenderStepped:Wait()
		end
	end)
end

function Microscope.show(ui)
	local counts = ui.state.job.corrosion
	local inspect = Corrosion.clean(counts)
	local backdrop = frame(ui.kit.root, "Microscope", 0, 0, ui.w, ui.h, c.dark)
	backdrop.BackgroundTransparency = 0.14
	local stacked = ui.portrait
	local width, height = if stacked then 560 else 898, if stacked then 937 else 560
	local factor = math.min((ui.w - 24) / width, (ui.h - 24) / height, 1.3)
	local page =
		frame(backdrop, "Optics", (ui.w - width * factor) / 2, (ui.h - height * factor) / 2, width, height)
	local scale = Instance.new("UIScale")
	scale.Scale = factor
	scale.Parent = page
	local lens = frame(page, "Eyepiece", 0, 0, 560, 560)
	optics(lens)
	for _, site in sites do
		deposits(lens, site, counts[site.id], inspect)
	end
	local gamepad = if UIS.PreferredInput == Enum.PreferredInput.Gamepad
		then UIS:GetConnectedGamepads()[1]
		else nil
	local bars =
		notes(ui, page, if stacked then 129 else 596, if stacked then 593 else 110, counts, inspect, gamepad)
	operate(ui, lens, bars, counts, inspect, gamepad)
end

return Microscope
