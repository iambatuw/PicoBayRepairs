-- One small instrument occupies the 400 x 80 strip above the results.
-- Only the current fault creates GUI objects. Display runs its dial at 14 Hz.
local U = UDim2.fromOffset
local mint, gold, slate, dark = "8CF4BC", "FFD77A", "396477", "102D40"
local function instrument(parent, fault, shape, text)
	local function mark(name, x, y, w, h, tint, radius, angle)
		return shape(parent, name, x, 365 + y, w, h, tint, radius, angle)
	end

	if fault == "display" then
		local pixels = {}
		for i, color in { "FF8476", mint, "7ACBFF" } do
			local x = 200 + (i - 2) * 54
			mark("Glass", x, 0, 48, 54, slate, 8)
			pixels[i] = mark("Subpixel", x, 0, 40, 46, color, 6)
		end
		local scan = mark("Scan line", 200, 0, 170, 4, "FFFFFF", 2)
		return function(t, n, checks)
			for i, pixel in pixels do
				pixel.BackgroundTransparency = if checks[i] then 0 else 0.55
			end
			scan.Position = U(200, 365 + math.round(21 * math.sin(t * 4)))
		end
	elseif fault == "battery" then
		mark("Cell", 197, 0, 128, 56, mint, 10)
		mark("Terminal", 267, 0, 10, 22, mint, 4)
		mark("Cavity", 197, 0, 118, 46, dark, 7)
		local cells = {}
		for i = 1, 3 do
			cells[i] = mark("Capacity", 197 + (i - 2) * 37, 0, 32, 36, mint, 5)
		end
		return function(t, n, checks)
			for i, cell in cells do
				cell.BackgroundTransparency = if checks[i] then 0 else 0.64 + 0.2 * math.cos(5 * t - i)
			end
		end
	elseif fault == "port" then
		mark("Bolt", 107, -12, 13, 33, gold, 3, 35)
		mark("Bolt", 107, 0, 30, 10, gold, 3)
		mark("Bolt", 107, 12, 13, 33, gold, 3, 35)
		mark("Current rail", 187, 0, 110, 22, slate, 9)
		local bar = mark("Current", 137, 0, 4, 14, mint, 7)
		bar.AnchorPoint = Vector2.new(0, 0.5)
		local amps = text(parent, 286, 365, 86, 25, "0.0 A", "FFFFFF", Enum.Font.Code)
		local previous, current
		return function(t, n)
			local target = if n == 0 then 0.15 + 0.1 * math.sin(t * 4) else n * 0.8
			if previous and n < 3 then
				current += (target - current) * (1 - math.exp(-8 * (t - previous)))
			else
				current = target
			end
			previous = t
			bar.Size = U(4 + math.round(current * 40), 14)
			amps.Text = string.format("%.1f A", current)
		end
	elseif fault == "notch" then
		mark("Sensor housing", 200, 0, 144, 52, slate, 26)
		mark("Earpiece", 179, 0, 66, 10, dark, 5)
		mark("Receiver", 241, 0, 40, 40, dark, 20)
		local pupil = mark("Proximity", 241, 0, 18, 18, "7ACBFF", 16)
		local pulse = mark("Reflected light", 241, 0, 9, 9, "FFFFFF", 5)
		return function(t, n, checks, last)
			local d = math.round(18 + 8 * math.sin(t * 4))
			pupil.Size = U(d, d)
			pulse.Position = U(241 + math.round(6 * math.cos(t * 4)), 360)
			pupil.BackgroundTransparency = if last == 2 and n < 3 then 0.74 else 0
		end
	elseif fault == "frame" or fault == "camera" then
		local focus = fault == "camera"
		local halfWidth = if focus then 34 else 67
		local guides = {}
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				table.insert(guides, {
					x = x,
					y = y,
					across = mark("Guide", 0, 0, 20, 5, mint, 2),
					upright = mark("Guide", 0, 0, 5, 16, mint, 2),
				})
			end
		end
		if focus then
			mark("Lens", 200, 0, 40, 40, "83BFFF", 20)
			mark("Iris", 200, 0, 28, 28, dark, 14)
			mark("Glint", 205, -5, 10, 10, "FFFFFF", 5)
		else
			mark("Housing", 200, 0, 122, 44, gold, 9)
			mark("Inset", 200, 0, 112, 34, dark, 5)
			mark("Side key", 246, 0, 6, 17, gold, 3)
		end
		return function(t, n)
			local gap = math.round((3 - n) * (1 + math.sin(t * 4)) * 1.5)
			for _, guide in guides do
				local x = 200 + (halfWidth + gap) * guide.x
				local y = 365 + (27 + gap) * guide.y
				guide.across.Position = U(x - 8 * guide.x, y)
				guide.upright.Position = U(x, y - 6 * guide.y)
			end
		end
	elseif fault == "speaker" then
		local bars = {}
		for i = 1, 15 do
			bars[i] = mark("Waveform", 200 + (i - 8) * 13, 0, 8, 8, if i % 4 == 0 then gold else mint, 4)
		end
		return function(t, n, checks, last)
			for i, bar in bars do
				local quiet = n < 3 and ((last == 1 and i > 8) or (last == 2 and i < 8))
				local amplitude = math.abs(math.sin(i * 0.84 + t * 2.7) + math.sin(t * 5.63 - i * 0.81))
				bar.Size = U(8, if quiet then 6 else 7 + math.round(amplitude * 11))
			end
		end
	elseif fault == "button" then
		mark("Switch bed", 200, 17, 136, 14, slate, 5)
		mark("Plunger", 200, 0, 30, 26, mint, 3)
		local key = mark("Side button", 200, -17, 96, 22, gold, 9)
		local contact = mark("Contact", 200, 17, 28, 8, "FFFFFF", 4)
		return function(t)
			local depth = math.max(0, math.sin(t * 5))
			key.Position = U(200, 348 + math.round(depth * 14))
			contact.BackgroundTransparency = if depth > 0.75 then 0 else 0.85
		end
	end
	error("Missing diagnostic for " .. fault)
end

return instrument
