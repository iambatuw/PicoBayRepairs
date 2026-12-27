-- Hand-drawn 24-unit pictograms. Every mark is native UI, including the harbor stamp.
local Ink = {}
local U = UDim2.fromScale
local function hex(code)
	return Color3.fromHex(code)
end
local navy = hex("16384A")
local paper = hex("FFF8E5")
local sun = hex("FFBF43")
local coral = hex("FF7453")
local aqua = hex("52D7C0")
local sea = hex("118781")

local function rounded(f, amount)
	if amount == 0 then
		return
	end
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(amount, 0)
	c.Parent = f
end

function Ink.draw(parent, name, x, y, pixels, color)
	local root = Instance.new("Frame")
	root.Name = "Icon_" .. name
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(pixels, pixels)
	root.Position = UDim2.fromOffset(x, y)
	root.Parent = parent
	local ink = color or navy
	local function box(left, top, w, h, fill, radius, angle)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = U(w / 24, h / 24)
		f.Position = U((left + w * 0.5) / 24, (top + h * 0.5) / 24)
		f.BorderSizePixel = 0
		f.BackgroundColor3 = fill or ink
		f.Rotation = angle or 0
		rounded(f, radius or 0.2)
		f.Parent = root
		return f
	end
	local function dot(a, b, r, fill)
		return box(a - r, b - r, r * 2, r * 2, fill, 0.5)
	end
	local function stroke(a, b, c, d, th, fill)
		local w = math.sqrt((a - c) ^ 2 + (b - d) ^ 2) + th * 0.45
		return box((a + c - w) * 0.5, (b + d - th) * 0.5, w, th, fill, 0.5, math.deg(math.atan2(d - b, c - a)))
	end
	local function check(a, b, scale, fill)
		stroke(a, b, a + 4 * scale, b + 4 * scale, 2.6 * scale, fill)
		stroke(a + 4 * scale, b + 4 * scale, a + 13 * scale, b - 5 * scale, 2.6 * scale, fill)
	end
	if name == "bay" then
		dot(12, 12, 11.8, navy)
		dot(12, 12, 10.7, paper)
		dot(12, 12, 9.6, hex("8CE3DC"))
		dot(16, 8, 3, sun)
		box(8, 8.2, 5.7, 9.4, navy, 0.08)
		box(8.8, 9, 4.1, 7.7, paper, 0.05)
		box(8.7, 11.9, 4.2, 2.2, coral, 0)
		box(7.2, 8.1, 7.2, 1.2, navy, 0.35)
		box(8.8, 5.6, 4, 2.7, navy, 0.1)
		box(9.6, 6.2, 2.4, 1.8, sun, 0.2)
		box(8.2, 4.9, 5.1, 1.4, coral, 0.4)
		for i = 0, 2 do
			dot(7.3 + 4.7 * i, 17.3, 2.8, sea)
			dot(7.3 + 4.7 * i, 16.8, 1.9, sea)
			stroke(6 + 4.7 * i, 16.6, 8 + 4.7 * i, 16.2, 0.7, paper)
		end
		box(7.8, 18, 8.4, 2.9, sea, 0.5)
	elseif name == "map" then
		-- A postcard of the same bend in the pier seen through the window.
		box(0, 0, 24, 24, navy, 0.16)
		box(0.7, 0.7, 22.6, 22.6, hex("76D9E6"), 0.15)
		box(0.7, 0.7, 15, 22.6, hex("FFE1A9"), 0.16)
		box(0.7, 0.7, 19.5, 10.2, hex("FFE1A9"), 0.16)
		box(1.3, 8.2, 17.4, 1.7, paper, 0.12)
		box(5, 1.2, 1.8, 21.6, paper, 0.12)
		box(1.3, 16.3, 14.5, 1.8, paper, 0.12)
		box(7.6, 1.8, 5.3, 5.5, hex("80C47D"), 0.15)
		box(1.9, 11.4, 2.6, 3.8, hex("80C47D"), 0.16)
		box(2, 19, 2.4, 2.1, sun, 0.16)
		box(8.1, 19.1, 5.8, 2.7, hex("80C47D"), 0.13)
		stroke(14.4, 17.2, 20.6, 17.2, 1.6, hex("AF6635"))
		stroke(20.6, 15.4, 20.6, 19.1, 1.6, hex("AF6635"))
		stroke(17.5, 13.4, 20, 13.4, 0.64, paper)
		stroke(16.9, 21.2, 18.6, 21.2, 0.64, paper)
		box(9.1, 8.1, 6.7, 6.7, navy, 0.18, 45)
		dot(12.45, 8.45, 5.12, navy)
		box(9.85, 8.75, 5.2, 5.2, coral, 0.16, 45)
		dot(12.45, 8.45, 4.35, coral)
		dot(12.45, 8.45, 1.91, paper)
	elseif name == "coin" then
		dot(12, 12, 10.5, hex("B55A18"))
		dot(12, 11, 10.1, sun)
		dot(12, 11, 7.7, hex("E68726"))
		dot(12, 11.4, 6.5, hex("FFDA67"))
		box(10.9, 7, 2.2, 8.8, hex("B3551E"), 0.4, 16)
		stroke(5, 6, 8, 4.5, 1.4, paper)
	elseif name == "shop" then
		box(3, 8, 18, 13, navy, 0.16)
		box(4.8, 8, 14.4, 11.3, paper, 0.08)
		box(7, 12, 5, 5, sea, 0.18)
		box(13.2, 12, 4, 7.5, navy, 0.08)
		box(2, 3, 20, 7, navy, 0.29)
		for i = 0, 4 do
			local c = if i % 2 == 0 then coral else paper
			box(3 + i * 3.65, 4, 3.6, 5, c, 0.1)
			dot(4.8 + i * 3.65, 8.6, 1.85, c)
		end
	elseif name == "paw" then
		dot(5, 10, 2.8, ink)
		dot(9.5, 5.6, 2.8, ink)
		dot(15.6, 6.1, 2.8, ink)
		dot(19.5, 11, 2.65, ink)
		dot(9.3, 17.4, 4.2, ink)
		dot(15, 17.4, 4.2, ink)
		dot(12.3, 14.1, 4.4, ink)
	elseif name == "book" then
		box(4, 2, 17, 20, navy, 0.17)
		box(5, 3.5, 14.7, 17, hex("58CCBD"), 0.1)
		box(7, 17.5, 13, 3, paper, 0.24)
		box(4.6, 3.5, 2.7, 16.5, sea, 0.3)
		stroke(3, 7, 6, 7, 1.9)
		stroke(3, 13, 6, 13, 1.9)
		box(9.4, 6, 8.4, 6.6, paper, 0.12)
		check(10.9, 9.4, 0.43, sea)
	elseif name == "sliders" then
		for i = 1, 3 do
			local cy, cx = i * 6, if i == 2 then 16 else 8
			stroke(3, cy, 21, cy, 1.9)
			dot(cx, cy, 3.3)
			dot(cx, cy, 1.35, if ink == navy then paper else navy)
		end
	elseif name == "apps" then
		for n, tone in { coral, aqua, sun, hex("B69AF5") } do
			local px, py = 2 + (n - 1) % 2 * 10.8, 2 + math.floor((n - 1) / 2) * 10.8
			box(px, py, 9.2, 9.2, navy, 0.26)
			box(px + 1.3, py + 1.3, 6.6, 6.6, tone, 0.2)
			box(px + 2.1, py + 2.1, 3, 0.96, paper, 0.45)
		end
	elseif name == "bugbox" or name == "mite" or name == "gull" or name == "jelly" then
		local shell = if name == "jelly" then hex("C099FA") elseif name == "gull" then sun else coral
		if name == "gull" then
			box(0.6, 9, 6.2, 5, paper, 0.32, 12)
			box(17.2, 9, 6.2, 5, paper, 0.32, -12)
		elseif name ~= "jelly" then
			for i = 0, 1 do
				stroke(5 + i * 14, 3, 8 + i * 8, 7, 2, ink)
				dot(5 + 14 * i, 3, 1.9, sun)
			end
		end
		for i = 0, 2 do
			local xpos = 5.3 + i * 5.5
			box(xpos, 16, 2.45, 5.3, ink, 0.21)
			box(xpos + 0.2, 17, 1.8, 3.3, shell, 0.21)
		end
		box(3.1, 5, 17.8, 13.8, ink, 0.33)
		box(4.6, 6.5, 14.8, 10.8, shell, 0.29)
		box(6.4, 9.4, 11.2, 5.4, navy, 0.4)
		box(8.6, 10.5, 1.9, 2.9, paper, 0.3)
		box(13.5, 10.5, 1.9, 2.9, paper, 0.3)
		if name == "jelly" then
			box(7, 3, 10, 6, ink, 0.33)
			box(8, 4, 8, 5, shell, 0.32)
			box(7.6, 6.5, 8.8, 2, shell, 0.2)
		end
	elseif name == "report" then
		box(4.5, 1.7, 15.2, 20.5, navy, 0.16)
		box(6, 3.3, 12.2, 17.3, paper, 0.09)
		box(8, 5.5, 7, 1.7, coral, 0.35)
		box(8, 8.9, 9, 1.3, sea, 0.35)
		box(8, 11.9, 6, 1.3, sea, 0.35)
		dot(17.2, 17.6, 5.9, navy)
		dot(17.2, 17.6, 4.7, aqua)
		check(14.4, 17.5, 0.42, navy)
	elseif name == "exchange" then
		box(5.4, 1.7, 13.2, 20.6, navy, 0.21)
		box(7, 3.1, 10, 17.4, aqua, 0.16)
		stroke(1, 9.5, 20.5, 9.5, 2.4, navy)
		stroke(17, 5.5, 21.7, 9.5, 2.5, navy)
		stroke(22, 15, 3, 15, 2.5, navy)
		stroke(2.5, 15, 6, 18.4, 2.5, navy)
		dot(5.6, 5.6, 4.5, sun)
		stroke(5.3, 3.8, 5.9, 7, 1.8, coral)
	elseif name == "precision" or name == "master" then
		local trim = if name == "precision" then aqua else sun
		box(7, 1, 10, 7, navy, 0.28)
		box(8.9, 2.6, 6.2, 3.5, paper, 0.16)
		box(1, 5, 22, 16.3, navy, 0.20)
		box(2.6, 6.6, 18.8, 13.2, trim, 0.18)
		box(1.9, 11.8, 20.2, 2, navy, 0.07)
		box(9, 9.2, 6, 7.6, navy, 0.16)
		box(10.3, 10.5, 3.4, 4.9, paper, 0.16)
		if name == "master" then
			dot(19, 17.8, 3.5, coral)
			check(16.8, 17.5, 0.32, paper)
		end
	elseif name == "computer" then
		box(1, 3, 22, 15.5, ink, 0.19)
		box(3.1, 5, 17.8, 10.4, aqua, 0.12)
		box(10, 16.2, 4, 4, ink, 0.1)
		box(5.5, 19, 13, 2.2, ink, 0.5)
		stroke(6, 8, 9, 10, 1.65)
		stroke(9, 10, 6, 12.1, 1.65)
		stroke(11.5, 12, 15, 12, 1.65)
	elseif name == "mail" then
		box(1.5, 4, 21, 16, ink, 0.2)
		box(3.5, 6, 17, 12, paper, 0.1)
		stroke(3, 6, 12, 13, 1.8)
		stroke(21, 6, 12, 13, 1.8)
	elseif name == "right" or name == "left" then
		local a, b = 3.5, 20
		if name == "left" then
			a, b = b, a
		end
		stroke(a, 12, b, 12, 2.7)
		stroke(12.5, 4.7, b, 12, 2.7)
		stroke(12.5, 19.3, b, 12, 2.7)
	elseif name == "close" then
		stroke(5, 5, 19, 19, 2.8)
		stroke(5, 19, 19, 5, 2.8)
	elseif name == "check" then
		check(3, 12, 1.36, ink)
	elseif name == "pin" then
		dot(12, 9.5, 8)
		box(7.4, 10.5, 9.5, 9.5, ink, 0.1, 45)
		dot(12, 9.5, 3, paper)
	elseif name == "lock" then
		dot(12, 9, 6.8)
		dot(12, 9, 4, paper)
		box(3.5, 9, 17, 13, ink, 0.23)
		dot(12, 15, 1.8, paper)
		box(11, 15, 2, 3.7, paper, 0.3)
	elseif name == "star" then
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			stroke(12, 12, 12 + 8.2 * math.sin(a), 12 - 8.2 * math.cos(a), 5.1)
		end
	elseif name == "egg" then
		box(4, 1, 16, 22, navy, 0.5)
		box(5.6, 2.6, 12.8, 18.8, paper, 0.5)
		dot(8.8, 11.5, 2.4, coral)
		dot(15.6, 8.1, 1.5, sun)
		dot(14, 16.8, 2.6, aqua)
	elseif name == "phone" then
		box(5, 1, 14, 22, ink, 0.21)
		box(6.8, 3, 10.4, 16.6, aqua, 0.12)
		box(9.4, 2.5, 5.2, 1.7, ink, 0.45)
		stroke(10, 21, 14, 21, 1.1, paper)
	elseif name == "heat" then
		box(7, 7, 15, 8, navy, 0.28)
		box(8, 8, 12.7, 5.6, coral, 0.26)
		box(14, 12, 4.9, 10, navy, 0.23, -12)
		box(3.8, 8.5, 4.6, 5, navy, 0.1)
		stroke(1.3, 7, 3, 7.5, 1.2, coral)
		stroke(1, 11, 2, 11, 1.4, coral)
		stroke(1.3, 15, 3, 14.5, 1.2, coral)
	elseif name == "driver" or name == "iron" or name == "tool" then
		stroke(3, 21, 16, 8, 2.4)
		stroke(10, 14, 19.5, 4.5, 6.6)
		stroke(11.2, 12.8, 19.3, 4.7, 4.2, if name == "iron" then coral else sun)
		stroke(8, 12, 12, 16, 2.8)
		if name == "iron" then
			dot(3, 21, 2, coral)
		end
	elseif name == "shelves" then
		box(2, 3, 2, 19, ink, 0.4)
		box(20, 3, 2, 19, ink, 0.4)
		for i = 1, 2 do
			box(4, 1 + i * 9, 16, 2, ink, 0)
			box(6, i * 9 - 5, 4.8, 6, if i == 2 then aqua else coral, 0.2)
			box(12, i * 9 - 6, 6, 7, sun, 0.18)
		end
	elseif name == "lights" then
		dot(12, 9.6, 7.6, ink)
		dot(12, 9.6, 5.7, sun)
		box(8, 14, 8, 4, ink, 0.3)
		box(9, 19, 6, 2.4, ink, 0.5)
		dot(10, 7.5, 1.5, paper)
	elseif name == "clock" then
		dot(12, 12, 10.4)
		dot(12, 12, 8.1, paper)
		stroke(12, 12, 12, 5.9, 2.1)
		stroke(12, 12, 16.5, 14.5, 2.1)
	else
		error("Missing icon " .. name)
	end
	return root
end

return Ink
