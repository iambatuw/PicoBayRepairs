local TweenService = game:GetService("TweenService")
local Ink = require(script.Parent.Ink)
local Paper = {}
Paper.__index = Paper
local U = UDim2.fromOffset
local hex = Color3.fromHex
local C = {
	ink = hex("153545"),
	deep = hex("0D4650"),
	teal = hex("08695F"),
	pine = hex("124E51"),
	aqua = hex("66E0C2"),
	mint = hex("CDF3DF"),
	coral = hex("FF7959"),
	red = hex("AA3731"),
	cream = hex("FFF7DF"),
	paper = hex("FFFCF0"),
	white = hex("FFFFFF"),
	gold = hex("FFCA4D"),
	lemon = hex("FFE797"),
	rust = hex("923C1E"),
	tan = hex("EBD9B4"),
	rule = hex("D4C8AD"),
	honey = hex("EAA932"),
	gray = hex("4D6365"),
	sky = hex("B0E9E8"),
	dark = hex("092530"),
}
local F = {
	display = Font.fromEnum(Enum.Font.FredokaOne),
	title = Font.fromEnum(Enum.Font.BuilderSansExtraBold),
	bold = Font.fromEnum(Enum.Font.BuilderSansBold),
	body = Font.fromEnum(Enum.Font.BuilderSansMedium),
	mono = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium),
	hand = Font.fromEnum(Enum.Font.PatrickHand),
}
Paper.c, Paper.f, Paper.icon = C, F, Ink.draw

function Paper.new(root, foley)
	return setmetatable({ root = root, foley = foley, buttons = {}, scale = 1 }, Paper)
end

function Paper.round(object, r)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, r)
	corner.Parent = object
	return corner
end

function Paper.outline(object, thickness, color)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color or C.ink
	stroke.Parent = object
	return stroke
end

function Paper.frame(parent, name, x, y, w, h, fill, radius, z)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = U(x, y)
	f.Size = U(w, h)
	f.BorderSizePixel = 0
	if fill then
		f.BackgroundColor3 = fill
	else
		f.BackgroundTransparency = 1
	end
	if radius then
		Paper.round(f, radius)
	end
	if z then
		f.ZIndex = z
	end
	f.Parent = parent
	return f
end

function Paper.label(parent, value, x, y, w, h, font, pixels, color, align, wrap)
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.BackgroundTransparency = 1
	t.Position = U(x, y)
	t.Size = U(w, h)
	t.FontFace = font or F.body
	t.TextSize = pixels or 18
	t.TextColor3 = color or C.ink
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextWrapped = wrap or false
	t.Text = value
	t.Parent = parent
	return t
end

function Paper.fit(t, minimum)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = minimum or 14
	limit.MaxTextSize = t.TextSize
	limit.Parent = t
	t.TextScaled = true
	t.TextWrapped = false
	return t
end

function Paper.center(parent, value, x, y, w, h, font, size, color, wrap)
	return Paper.label(parent, value, x, y, w, h, font, size, color, Enum.TextXAlignment.Center, wrap)
end

function Paper.right(parent, value, x, y, w, h, font, size, color)
	return Paper.label(parent, value, x, y, w, h, font, size, color, Enum.TextXAlignment.Right)
end

function Paper.view(parent, name, x, y, w, h, fill)
	local v = Instance.new("ViewportFrame")
	v.Name = name
	v.Position = U(x, y)
	v.Size = U(w, h)
	v.BorderSizePixel = 0
	if fill then
		v.BackgroundColor3 = fill
		Paper.round(v, 16)
	else
		v.BackgroundTransparency = 1
	end
	v.Parent = parent
	return v
end

function Paper.dash(parent, x, y, width, tint)
	local d = Paper.frame(parent, "Perforation", x, y, width, 2)
	local count = math.floor(width / 12)
	for i = 0, count - 1 do
		Paper.frame(d, "Dash", i * width / count, 0, 6, 2, tint or C.rule, 1)
	end
	return d
end

function Paper:tween(obj, time, goal, style)
	if self.still then
		for key, value in pairs(goal) do
			obj[key] = value
		end
		return
	end
	local tween = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
end

function Paper:sheet(parent, name, x, y, w, h, fill, radius, animate)
	local r = radius or 19
	local group = Paper.frame(parent, name, x, y, w, h)
	for i = 3, 1, -1 do
		local d = Paper.frame(group, "Shadow", -i * 2, 3 - i, w + i * 4, h + 6 + i * 2, C.dark, r + i * 2)
		d.BackgroundTransparency = 0.9 - 0.03 * (3 - i)
	end
	local page = Paper.frame(group, "Stock", 0, 0, w, h, fill or C.paper, r)
	Paper.outline(page, 2.5)
	if animate and not self.still then
		group.Position = U(x, y + 23)
		self:tween(group, 0.32, { Position = U(x, y) })
	end
	return page, group
end

function Paper:target(parent, name, x, y, w, h, fill, r, callback, primary)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.Size = U(w, h)
	b.Position = U(x, y)
	b.BorderSizePixel = 0
	if fill then
		b.BackgroundColor3 = fill
	else
		b.BackgroundTransparency = 1
	end
	if r then
		Paper.round(b, r)
	end
	b.Parent = parent
	b.Selectable = callback ~= nil
	b.Interactable = callback ~= nil
	if callback then
		local function tint()
			return b:GetAttribute("Tint") or fill
		end
		local function highlight(on)
			if fill then
				local color = tint()
				self:tween(b, 0.12, { BackgroundColor3 = if on then color:Lerp(C.white, 0.19) else color })
			end
		end
		b.MouseEnter:Connect(function()
			highlight(true)
		end)
		b.MouseLeave:Connect(function()
			highlight(false)
		end)
		b.MouseButton1Down:Connect(function()
			if fill then
				self:tween(b, 0.06, { BackgroundColor3 = tint():Lerp(C.ink, 0.13) })
			end
		end)
		b.MouseButton1Up:Connect(function()
			highlight(false)
		end)
		local function run()
			if not b:IsDescendantOf(game) or not b.Interactable then
				return
			end
			self.foley:play("click")
			callback()
		end
		b.Activated:Connect(run)
		table.insert(self.buttons, { object = b, run = run })
		if primary then
			self.primary = run
			self.main = b
		end
	end
	return b
end

function Paper:button(parent, name, value, x, y, w, h, callback, options)
	local opt = options or {}
	local fill = opt.fill or (if callback then C.gold else C.tan)
	local text = opt.color or (if callback then C.ink else C.gray)
	local icon = opt.icon
	local b = self:target(parent, name, x, y, w, h, fill, opt.r or 13, callback, opt.primary)
	if opt.border ~= false then
		self.outline(b, if callback then 2.4 else 1.25, if callback then C.ink else C.rule)
	end
	local left, right = 9, 9
	if icon then
		local size = opt.iconSize or 25
		self.icon(b, icon, if value == "" then (w - size) / 2 else 13, (h - size) / 2, size, text)
		left = size + 19
	end
	if opt.arrow then
		self.icon(b, "right", w - 36, (h - 23) / 2, 23, text)
		right = 41
	end
	if value ~= "" then
		local label =
			self.center(b, value, left, 0, w - left - right, h, opt.font or F.title, opt.size or 21, text)
		self.fit(label, opt.min or 14)
	end
	return b
end

function Paper:touchSize(base)
	return math.clamp(math.ceil(42 / self.scale), base, 56)
end

function Paper:cross(parent, w, callback, color)
	local side = self:touchSize(46)
	return self:button(parent, "Close", "", w - side - 10, (66 - side) / 2, side, side, callback, {
		fill = color or C.cream,
		icon = "close",
		iconSize = 20,
		r = side / 2,
		border = false,
	})
end

function Paper:burst(parent, x, y)
	if self.still then
		return
	end
	local palette = { C.gold, C.coral, C.aqua, C.cream }
	for i = 1, 28 do
		local a = 2 * math.pi * i / 28
		local r = 66 + (i * 29 % 97)
		local p = self.frame(parent, "Confetti", x, y, 5 + i % 3, 9 + i % 5, palette[i % 4 + 1], 2, 15)
		p.Rotation = math.deg(a)
		self:tween(p, 0.55 + i % 3 * 0.1, {
			Position = U(x + r * math.cos(a), y + r * math.sin(a) - 30),
			Rotation = p.Rotation + 191,
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad)
		task.delay(0.8, function()
			p:Destroy()
		end)
	end
end

return Paper
