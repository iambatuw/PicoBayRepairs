local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Repairs = require(game:GetService("ReplicatedStorage").Shared.Repairs)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local U = UDim2.fromOffset
local Hand = {}
Hand.__index = Hand

local function xy(v)
	return Vector2.new(v.X, v.Y)
end

function Hand.new(ui)
	local self = setmetatable({ ui = ui, points = {}, cursor = 1, pending = 0, lock = 0 }, Hand)
	UIS.InputChanged:Connect(function(input)
		if input == self.touch then
			self.mouse = xy(input.Position)
		elseif not self.touch and input.UserInputType == Enum.UserInputType.MouseMovement then
			self.mouse = xy(input.Position)
			if not self.held then
				self.pad = false
			end
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if self.touch and input == self.touch then
			self:release()
			self.mouse = nil
		elseif self.click and input.UserInputType == Enum.UserInputType.MouseButton1 then
			self:release()
		end
	end)
	UIS.WindowFocusReleased:Connect(function()
		self:release(true)
		self.mouse = nil
	end)
	return self
end

-- Preserve the final few frames when sweeping through a short strip.
function Hand:flush()
	if self.contact and self.pending > 0 and self.ui.state.progress[self.contact] ~= 1 then
		self.ui:send("work", self.contact, math.min(self.pending, 0.125))
	end
	self.pending = 0
end

function Hand:release(cancel)
	if not cancel and self.ui:isWorking() then
		if self.iron then
			self.ui:send("up", self.iron.id)
		else
			self:flush()
		end
	end
	self.held, self.click, self.touch, self.iron = nil, nil, nil, nil
	self.contact, self.pending, self.heating = nil, 0, false
	if self.ui.foley then
		self.ui.foley:loop("heat", false)
	end
end

function Hand:reset()
	self:release(true)
	self.cursor, self.lock, self.contact, self.pending = 1, os.clock() + 0.23, nil, 0
	self.pad = UIS.PreferredInput == Enum.PreferredInput.Gamepad
end

function Hand:next(delta)
	if not self.ui:isWorking() or #self.points == 0 then
		return
	end
	self:release(true)
	self.pad = true
	for _ = 1, #self.points do
		self.cursor = (self.cursor + delta - 1) % #self.points + 1
		local t = self.points[self.cursor]
		if self.ui.state.progress[t.id] ~= 1 then
			return
		end
	end
end

function Hand:press(input)
	if not self.ui:isWorking() or os.clock() < self.lock or self.held then
		return
	end
	if input then
		if input.UserInputType == Enum.UserInputType.Touch then
			self.touch = input
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			self.click = true
		else
			return
		end
		self.mouse = xy(input.Position)
		self.pad = false
	else
		self.pad = true
		local selected = self.points[self.cursor]
		if selected and self.ui.state.progress[selected.id] == 1 then
			self:next(1)
		end
	end
	self.held = true
	local state = self.ui.state
	local step = state.step
	local hit = self:hit()
	if not hit or state.progress[hit.id] == 1 then
		if not step.seconds then
			self:release(true)
			self.ui:notice("Use the highlighted spot.", 1.3)
		end
		return
	end
	if Repairs.isIron(step) then
		self.iron = hit
		self.started = os.clock()
		self.ui:send("down", hit.id)
		self.ui.foley:play("iron")
	elseif not step.seconds then
		self.ui:send("tap", hit.id)
	else
		self.contact = hit.id
		self.pending = 0
	end
end

function Hand:hit()
	if self.pad then
		return self.points[self.cursor]
	end
	if not self.mouse then
		return
	end
	local cam = workspace.CurrentCamera
	local nearest, score
	local ground = cam:ScreenPointToRay(self.mouse.X, self.mouse.Y)
	if math.abs(ground.Direction.Y) < 0.01 then
		return
	end
	local aim = ground.Origin - ground.Direction * (ground.Origin.Y / ground.Direction.Y)
	if math.abs(aim.Z - 1500) > 6.7 or math.abs(aim.X) > 5.8 then
		return
	end
	local unit = self.unit
	local tolerance = if self.touch or UIS.PreferredInput == Enum.PreferredInput.Touch then 25 else 16
	local p = self.ui.state
	for _, t in ipairs(self.points) do
		local center = xy(cam:WorldToScreenPoint(t.position))
		local d = self.mouse - center
		local dx, dz = math.abs(d.X), math.abs(d.Y)
		local distance = math.sqrt(dx ^ 2 + dz ^ 2)
		local threshold = math.max(t.radius * unit, tolerance)
		if t.axis then
			local l = t.length * unit / 2
			if t.axis == "x" then
				dx = math.max(0, dx - l)
			else
				dz = math.max(0, dz - l)
			end
			distance = math.sqrt(dx ^ 2 + dz ^ 2)
			threshold = math.max(threshold, unit * 0.48)
		end
		if distance <= threshold then
			local weight = distance + (if p.progress[t.id] == 1 and not t.axis then tolerance * 0.8 else 0)
			if not score or weight < score then
				nearest = t
				score = weight
			end
		end
	end
	return nearest, aim
end

function Hand:view()
	local ui = self.ui
	local viewport = workspace.CurrentCamera.ViewportSize
	local safe = ui.safe.AbsoluteSize
	local aspect = viewport.X / viewport.Y
	local start = ui.safe.AbsolutePosition + GuiService:GetGuiInset()
	local x, y, fraction
	if ui.portrait then
		local above, below = 96 * ui.scale, 116 * ui.scale
		local available = safe.Y - above - below
		local kind = ui.state.step and ui.state.step.kind
		local opened = kind and kind ~= "heat" and kind ~= "lift" and kind ~= "test"
		-- The hinged panel projects almost five studs left of the phone center.
		local fit = if opened then 1.12 else 1.55
		fraction = math.min(safe.X * fit / viewport.Y, available / viewport.Y, 0.77)
		local shift = if opened then math.min(safe.X * 0.14, fraction * viewport.Y * 0.135) else 0
		x = (start.X + safe.X / 2 + shift) / viewport.X
		y = (start.Y + above + available / 2) / viewport.Y
	else
		local rear = ui.state.job and ui.state.job.rearAccess
		x = (start.X + safe.X * (if rear then 0.588 else 0.567)) / viewport.X
		-- All four edges have to accept a touch start inside the Core UI safe area.
		local margin = math.min(18, safe.Y * 0.06)
		fraction = math.min(0.81, safe.X * 0.53 / viewport.Y, (safe.Y - 2 * margin) / viewport.Y)
		local inset = margin + fraction * viewport.Y / 2
		local offset = math.max(0, safe.Y / 2 - inset)
		local middle = start.Y + safe.Y / 2
		y = math.clamp(viewport.Y * 0.503, middle - offset, middle + offset) / viewport.Y
	end
	fraction = math.clamp(fraction, 0.10, 0.84)
	self.unit = fraction * viewport.Y / 9
	return ui.bench:view(aspect, x, y, fraction)
end

local function meter(hand, box, w, y)
	local a, state = hand.ui.kit, hand.ui.state
	local low, high, total = Repairs.window(state.owned)
	local rail = a.frame(box, "Temperature", 0, y, w, 20, c.lemon, 7)
	a.frame(rail, "Ready", w * low / total, 0, w * (high - low) / total, 20, c.aqua, 3)
	a.frame(rail, "TooHot", w * high / total, 0, w * (total - high) / total, 20, c.coral, 5)
	a.center(rail, "OK", w * low / total, 0, w * (high - low) / total, 20, f.title, 14, c.ink)
	hand.needle = a.frame(rail, "Needle", 0, -4, 5, 28, c.ink, 2)
	hand.needleSize = w - 4
end

local names =
	{ heat = "heat", screw = "driver", unscrew = "driver", solder = "iron", desolder = "iron", test = "phone" }

function Hand:draw()
	local ui = self.ui
	local a, state, w, h = ui.kit, ui.state, ui.w, ui.h
	local step = state.step
	local touch = a.frame(a.root, "Mat", 0, 0, w, h)
	touch.Active = true
	touch.InputBegan:Connect(function(input)
		self:press(input)
	end)
	local iron = Repairs.isIron(step)
	self.needle = nil
	local portrait = ui.portrait
	local slim = w < 825 and not portrait
	local width = if portrait
		then w - 26
		elseif slim then math.floor(w * 0.30)
		else math.min(320, math.floor(w * 0.292))
	local rear = not portrait and state.job.rearAccess
	if rear then
		width = math.min(width, 248)
	end
	local compact = width < 232
	local x = if portrait then 13 elseif rear then 16 else math.max(14, w * 0.033)
	local height = if portrait then 82 elseif iron then 258 elseif rear then 244 else 230
	local y = if portrait then 5 else (h - height) * 0.44
	if not portrait and compact then
		height = if iron then 241 else 210
	end
	local sheet = a:sheet(a.root, "JobTicket", x, y, width, height, c.paper, 16, false)
	if state.assistant and not portrait then
		local strip = a.frame(sheet, "SecondBench", 0, height + 10, width, 34, c.deep, 11)
		ui.staffClock = a.center(strip, "", 0, 0, width, 34, f.bold, 17, c.mint)
	end
	local pad = if compact then 12 else 17
	local right = width - pad
	local inner = width - 2 * pad
	local head = if portrait then 33 else 40
	a.frame(sheet, "TicketTop", 0, 0, width, head, c.deep, 15)
	a.frame(sheet, "SquareEdge", 0, head - 14, width, 14, c.deep)
	local number = string.format("%02d / %02d", state.index, #state.steps)
	local kitName = if state.job.material == "master"
		then "Master"
		elseif state.job.material == "precision" then "Pro"
		else nil
	local brand = if state.job.resale then "Trade" else Catalog.customers[state.job.customer].name
	local caption = if compact then state.job.model else state.job.model .. "  /  " .. brand
	a.fit(a.label(sheet, caption, pad, 0, inner - 77, head, f.bold, if compact then 15 else 17, c.paper), 12)
	a.right(sheet, number, right - 97, 0, 97, head, f.mono, if compact then 14 else 16, c.aqua)
	local action = step.title
	local stepY = if portrait then 37 else 46
	local trailing = if portrait then 68 else 0
	if compact then
		a.label(sheet, action, pad, stepY - 3, inner, 48, f.title, 18, c.ink, nil, true)
	else
		a.fit(
			a.label(sheet, action, pad, stepY, inner - trailing, 38, f.title, if portrait then 22 else 24),
			16
		)
	end
	local hintBox = sheet
	local countY
	if portrait then
		hintBox = a:sheet(a.root, "Guide", x, h - 105, width, 97, c.paper, 15, false)
		countY = 40
	else
		countY = height - 65
	end
	local hintY = if portrait then 6 elseif compact then 88 else 84
	local text = step.hint
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		text = if iron
			then "Hold A. Release on green."
			elseif step.seconds then "Select with the D-pad. Hold A."
			else "Select with the D-pad. Press A."
	end
	local hintH = if portrait then (if iron then 40 else 49) elseif compact then 55 elseif rear then 82 else 67
	self.hint = a.label(
		hintBox,
		text,
		pad,
		hintY,
		inner,
		hintH,
		f.body,
		if compact then 15 elseif portrait then 17 else 18,
		c.gray,
		nil,
		true
	)
	local meterBox = a.frame(hintBox, "Progress", pad, if portrait then 61 else countY + 3, inner, 31)
	self.readout = a.right(
		if portrait then sheet else meterBox,
		"",
		if portrait then right - 72 else inner - 67,
		if portrait then countY else 0,
		67,
		28,
		f.title,
		18,
		c.teal
	)
	if iron then
		meter(self, meterBox, if portrait then inner else inner - 70, 2)
	else
		local rail = a.frame(meterBox, "Track", 0, 7, if portrait then inner else inner - 68, 13, c.tan, 6)
		self.fill = a.frame(rail, "Fill", 0, 0, 0, 13, c.teal, 6)
		self.full = if portrait then inner else inner - 68
		if #step.ids <= 9 then
			for i = 1, #step.ids - 1 do
				a.frame(rail, "Gap", self.full * i / #step.ids - 1, 0, 2, 13, c.paper)
			end
		end
	end
	if not portrait then
		a.icon(sheet, names[step.kind] or "tool", pad, height - 34, 23)
		local tool = if kitName and not compact then kitName .. " · " .. step.tool else step.tool
		a.fit(
			a.label(
				sheet,
				tool,
				pad + 28,
				height - 37,
				inner - (if compact then 26 else 76),
				28,
				f.bold,
				16,
				c.teal
			),
			12
		)
		if not compact then
			a.right(sheet, "$" .. state.job.quote, width - 85, height - 37, 68, 28, f.mono, 16, c.teal)
		end
	end
	self.points = ui.bench:targets()
	self.rings = {}
	for i, t in ipairs(self.points) do
		local diameter = if iron then 21 elseif t.axis then 22 else 31
		local obj = a.frame(a.root, "Target_" .. t.id, 0, 0, diameter, diameter, nil, diameter)
		obj.AnchorPoint = Vector2.new(0.5, 0.5)
		local border = a.outline(obj, 4.2, c.ink)
		local ring = a.frame(obj, "Guide", 0, 0, diameter, diameter, nil, diameter)
		ring.Size = UDim2.fromScale(1, 1)
		local stroke = a.outline(ring, 2.2, c.gold)
		self.rings[i] = { object = obj, stroke = stroke, border = border, d = diameter }
	end
	self:feedback()
end

function Hand:feedback()
	local p = self.ui.state
	local step = p.step
	local count = Repairs.count(step, p.progress)
	local n = #step.ids
	self.readout.Text = count .. " / " .. n
	if not self.needle then
		local completed = 0
		for _, id in ipairs(step.ids) do
			completed += p.progress[id] or 0
		end
		self.fill.Size = U(self.full * completed / n, 13)
	end
	if step.kind == "heat" and count >= 11 then
		self.hint.Text = if n - count == 1
			then "One strip is still stuck. Heat the marked edge."
			else "Go back over the orange sections until they turn mint."
	end
	if self.pad and self.points[self.cursor] and p.progress[self.points[self.cursor].id] == 1 then
		self:next(1)
	end
end

function Hand:tick(dt)
	local ui = self.ui
	local p = ui.state
	local step = p.step
	local cam = workspace.CurrentCamera
	local hit, aim = self:hit()
	if self.iron and not self.pad then
		local point = xy(cam:WorldToScreenPoint(self.iron.position))
		local limit = math.max(self.unit * 0.62, if self.touch then 32 else 20)
		if not self.mouse or (hit and hit ~= self.iron) or (self.mouse - point).Magnitude > limit then
			self:release(true)
			ui:notice("Keep the iron on one pad.", 1.2)
		end
	end
	if self.iron then
		hit = self.iron
	end
	if hit and (self.pad or not hit.axis or not aim) then
		aim = hit.position
	end
	if self.iron then
		local low, high, total = Repairs.window(p.owned)
		local elapsed = os.clock() - self.started
		self.needle.Position = U(math.min(1, elapsed / total) * self.needleSize, -4)
		self.needle.BackgroundColor3 = if elapsed >= low and elapsed <= high then c.teal else c.ink
		if elapsed >= total then
			self:release()
		end
	elseif self.needle then
		self.needle.Position = U(0, -4)
	end
	local using = self.held and hit and p.progress[hit.id] ~= 1
	if self.held and step.seconds then
		local key = if using then hit.id else nil
		if key ~= self.contact then
			self:flush()
			self.contact = key
		end
		if using then
			self.pending += math.min(dt, 0.08)
			if self.pending >= 0.053 then
				self:flush()
			end
		end
	end
	local heating = step.kind == "heat" and using and true or false
	if self.heating ~= heating then
		ui.foley:loop("heat", heating)
		self.heating = heating
	end
	ui.bench:point(aim, using and true or false)
	local time = os.clock()
	local done = Repairs.count(step, p.progress)
	local left = #step.ids - done
	local origin = ui.safe.AbsolutePosition
	for i, t in ipairs(self.points) do
		local ring = self.rings[i]
		local finished = p.progress[t.id] == 1
		local selected = hit == t
		local show = not finished and (not t.axis or selected or left <= 4)
		ring.object.Visible = show
		local point = xy(cam:WorldToScreenPoint(t.position))
		local pos = (point - origin) / ui.scale
		if show then
			local pulse = if ui.kit.still or self.held then 0 else 2.4 * math.sin(time * 4.2)
			local d = ring.d + pulse + (if selected then 4 else 0)
			local diameter = math.min(d, if self.needle then math.max(12, self.unit * 0.45 / ui.scale) else 44)
			ring.object.Position = U(pos.X, pos.Y)
			if t.axis == "x" then
				diameter = math.min(diameter, math.max(11, self.unit * 0.34 / ui.scale))
			end
			ring.object.Size = U(diameter, diameter)
			ring.stroke.Color = if selected then c.aqua else c.gold
		elseif finished then
			ring.object.Position = U(pos.X, pos.Y)
		end
	end
end

return Hand
