local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")

local shared = ReplicatedStorage:WaitForChild("Shared")
local source = script.Parent
local Paper = require(source:WaitForChild("Paper"))
local c, f = Paper.c, Paper.f
local U = UDim2.fromOffset
local function layer(name, order, insets)
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.ScreenInsets = insets
	gui.DisplayOrder = order
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent
	return gui
end

local safe = layer("PicoBay", 10, Enum.ScreenInsets.CoreUISafeInsets)
local cover = layer("Transition", 20, Enum.ScreenInsets.None)
local fade = Paper.frame(cover, "Shutter", 0, 0, 1, 1, c.deep)
fade.Size = UDim2.fromScale(1, 1)
local logo = Paper.frame(fade, "Loading", 0, 0, 300, 162)
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.Position = UDim2.fromScale(0.5, 0.5)
Paper.icon(logo, "bay", 110, 0, 80)
Paper.center(logo, "Pico Bay Repairs", 0, 81, 300, 48, f.display, 31, c.paper)
local loading = Paper.center(logo, "Opening the workshop...", 0, 130, 300, 27, f.body, 17, c.mint)
task.delay(8, function()
	if logo.Parent then
		loading.Text = "Connecting to your workshop..."
	end
end)

local Catalog = require(shared:WaitForChild("Catalog"))
local Repairs = require(shared:WaitForChild("Repairs"))
local Counter = require(source:WaitForChild("Counter"))
local Desk = require(source:WaitForChild("Desk"))
local Hand = require(source:WaitForChild("Hand"))
local Foley = require(source:WaitForChild("Foley"))
local Bay = require(source:WaitForChild("Bay"))
local Cast = require(source:WaitForChild("Cast"))
local Bench = require(source:WaitForChild("Bench"))
local Chart = require(source:WaitForChild("Chart"))
local Programs = require(source:WaitForChild("Programs"))
local Trade = require(source:WaitForChild("Trade"))
local Boutique = require(source:WaitForChild("Boutique"))
local Accessories = require(source:WaitForChild("Accessories"))
local Rooms = require(source:WaitForChild("Rooms"))
local Intake = require(source:WaitForChild("Intake"))
local SideDesk = require(source:WaitForChild("SideDesk"))
local Microscope = require(source:WaitForChild("Microscope"))
local NightMarket = require(source:WaitForChild("NightMarket"))
local pages = {
	night = NightMarket.show,
	side = SideDesk.show,
	showroom = Rooms.show,
	labRoom = Rooms.show,
	stock = Accessories.stock,
	map = Chart.draw,
	supplies = Programs.shop,
	apps = Programs.shop,
	lab = Programs.lab,
	report = Programs.report,
	boutique = Boutique.draw,
	market = Trade.market,
	sell = Trade.sell,
	album = Trade.album,
}
local line = ReplicatedStorage:WaitForChild("PicoLine")
local world = Instance.new("Folder")
world.Name = "MyWorkshop"
world.Parent = workspace

local unit = Paper.frame(safe, "Layout", 0, 0, 1, 1)
local scale = Instance.new("UIScale")
scale.Parent = unit
local root = Paper.frame(unit, "Page", 0, 0, 1, 1)
local foley = Foley.new()
local ui = {
	safe = safe,
	kit = Paper.new(root, foley),
	foley = foley,
	bay = Bay.new(world),
	cast = Cast.new(world),
	bench = Bench.new(world),
	tab = "Tools",
	focus = 0,
	scale = 1,
	selection = 0,
	nextGull = os.clock() + 9,
	stage = "home",
}

ui.hand = Hand.new(ui)
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

function ui:isWorking()
	return self.state and self.state.phase == "repair" and self.stage == "bench" and not self.busy
end

function ui:send(verb, key, seconds)
	local state = self.state
	if not state or self.busy then
		return
	end
	line:FireServer(verb, key, if state.job then state.job.id else 0, state.index, seconds)
end

function ui:notice(text, seconds)
	if not self.w then
		return
	end
	if self.toast then
		self.toast:Destroy()
	end
	local w = math.min(self.w - 28, math.max(230, #text * 9.4 + 34))
	local y = if self.stage == "bench" and self.portrait then 95 else 16
	local label = Paper.frame(unit, "Toast", (self.w - w) / 2, y, w, 49, c.ink, 15, 50)
	Paper.outline(label, 1.8, c.lemon)
	Paper.fit(Paper.center(label, text, 10, 1, w - 20, 46, f.bold, 18, c.paper))
	self.toast = label
	task.delay(seconds or 2.1, function()
		if self.toast == label then
			self.toast = nil
		end
		label:Destroy()
	end)
end

function ui:layout()
	local size = self.safe.AbsoluteSize
	if size.X < 2 or size.Y < 2 then
		return
	end
	self.portrait = size.X < size.Y * 1.03
	local factor
	if self.portrait then
		factor = math.clamp(size.X / 425, 0.79, 1.65)
	else
		factor = math.clamp(math.min(size.X / 1060, size.Y / 615), 0.81, 1.65)
	end
	factor = math.min(factor, size.X / 360, size.Y / 362)
	self.scale = factor
	self.w, self.h = math.floor(size.X / factor), math.floor(size.Y / factor)
	unit.Size = U(self.w, self.h)
	root.Size = U(self.w, self.h)
	scale.Scale = factor
	self.kit.scale = factor
end

function ui:select(delta)
	local list = self.kit.buttons
	if #list == 0 then
		return
	end
	for _ = 1, #list do
		self.selection = (self.selection - 1 + delta) % #list + 1
		local b = list[self.selection].object
		if b.Parent and b.Selectable then
			GuiService.SelectedObject = b
			return
		end
	end
end

function ui:redraw()
	if not self.state or not self.w then
		return
	end
	local a = self.kit
	root:ClearAllChildren()
	self.staffClock = nil
	self.spot, self.travel, self.pins = nil, nil, nil
	a.buttons, a.primary, a.main = {}, nil, nil
	self.selection = 0
	local phase = self.state.phase
	local page = self.page
	Chart.show(self, world)
	if pages[page] then
		pages[page](self)
	elseif page == "computer" then
		Counter.computer(self)
	elseif page then
		Desk[page](self)
	elseif phase == "fixed" and self.state.job.request and not self.state.job.fitted then
		Accessories.request(self)
	elseif phase == "idle" or phase == "fixed" then
		Counter.home(self, phase == "fixed")
	elseif phase == "arriving" or phase == "returning" then
		Counter.travel(self)
	elseif phase == "dropoff" or phase == "pickup" then
		Counter.meet(self)
	elseif phase == "diagnosis" or phase == "parts" then
		Intake.show(self)
	elseif phase == "scope" then
		Microscope.show(self)
	elseif phase == "repair" then
		self.hand:draw()
	elseif phase == "receipt" then
		Counter.receipt(self)
	end
	safe:SetAttribute("Page", page or phase)
	safe:SetAttribute("Step", self.state.step and self.state.step.kind or nil)
	safe:SetAttribute("Index", self.state.index)
	safe:SetAttribute("Jobs", self.state.jobs)
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad and not self:isWorking() then
		if a.main then
			GuiService.SelectedObject = a.main
		else
			self:select(1)
		end
	end
end

function ui:cameraName()
	if self.island then
		return "island"
	end
	if self.page == "showroom" or self.page == "stock" then
		return "showroom"
	elseif self.page == "labRoom" or (self.page == "side" and self.bay.shop) then
		return "labRoom"
	end
	if
		self.page == "computer"
		or self.page == "night"
		or self.page == "apps"
		or self.page == "report"
		or self.page == "lab"
		or self.page == "sell"
	then
		return "computer"
	end
	if self.stage == "bench" then
		return "bench"
	end
	if not self.state then
		return "home"
	end
	local phase = self.state.phase
	if self.bay.shop and (phase == "arriving" or phase == "returning") then
		return "showroom"
	end
	if self.state.job and self.state.job.resale then
		return "home"
	end
	if self.busy and phase == "repair" then
		return "door"
	end
	if phase == "dropoff" or phase == "pickup" or phase == "receipt" then
		return "door"
	end
	return "home"
end

function ui:go(name, tab)
	if self.busy then
		return
	end
	self.page = name
	if name == "boutique" then
		self.boutiqueTab = tab or "Perks"
	end
	if name == "side" then
		self.sideTab = tab or "salvage"
	end
	self.reveal, self.showResult, self.installClip, self.tilePressed = nil, nil, nil, nil
	if name == "upgrade" then
		self.tab = tab or (if self.state.jobs >= 4 and not self.state.owned.shop then "Shop" else "Tools")
	end
	if name == "buddies" then
		self.petPreview = nil
	end
	self.foley:play(if name then "open" else "swipe")
	self:redraw()
end

local function fadeTo(value, duration)
	fade.Visible = true
	local tween = TweenService:Create(
		fade,
		TweenInfo.new(duration, Enum.EasingStyle.Quad),
		{ BackgroundTransparency = value }
	)
	tween:Play()
	tween.Completed:Wait()
	if value == 1 then
		fade.Visible = false
	end
end

function ui:changeStage(data, initial)
	local target = if data.phase == "repair" or data.phase == "scope" then "bench" else "home"
	self.busy = true
	self.hand:reset()
	self.spot, self.travel = nil, nil
	root:ClearAllChildren()
	local function switch()
		if not initial and not self.kit.still then
			task.wait(if target == "bench" then 0.73 else 0.85)
			self.foley:play("open")
			fadeTo(0, 0.17)
		end
		self.stage = target
		self.bay.paused = target == "bench"
		if target == "bench" then
			self.bench:update(self.state)
		else
			self.bench:destroy()
		end
		self.jump = true
		self.busy = false
		self:layout()
		self:redraw()
		if initial then
			logo:Destroy()
		end
		if initial or not self.kit.still then
			RunService.RenderStepped:Wait()
			fadeTo(1, if self.kit.still then 0.01 else 0.26)
		else
			fade.Visible = false
		end
	end
	task.spawn(switch)
end

local stepSounds =
	{ unscrew = "driver", screw = "driver", peel = "peel", heat = "check", seal = "check", test = "pop" }

function ui:openShop()
	self.page = nil
	self.busy = true
	self.spot, self.pins = nil, nil
	self.kit.buttons, self.kit.primary = {}, nil
	self.opening = os.clock()
	self.jump = true
	root:ClearAllChildren()
	Chart.show(self, world)
	self.foley:play("bell")
	local width = math.min(388, self.w - 34)
	local banner =
		self.kit:sheet(root, "Opening", (self.w - width) / 2, self.h - 96, width, 70, c.lemon, 17, true)
	self.kit.icon(banner, "shop", 13, 10, 50)
	self.kit.fit(self.kit.label(banner, "Open for business!", 74, 0, width - 88, 70, f.display, 28))
	self.kit:burst(banner, width / 2, 13)
	task.delay(1.85, function()
		self.opening = nil
		self.busy = false
		self.page = "showroom"
		self:redraw()
	end)
end

local function applyFinish(data)
	if data.job then
		local selection = data.settings.finish
		data.job.finish = if data.passes and data.passes[selection] then selection else nil
	end
end

function ui:receive(data, event)
	local before = self.state
	local initial = before == nil
	self.state = data
	applyFinish(data)
	local repair = data.phase == "repair" or data.phase == "scope"
	data.steps = if data.job and data.job.fault
		then Repairs.plan(data.job.fault, Catalog.devices.identify(data.job), data.job.shattered)
		else {}
	data.step = if repair then data.steps[data.index] else nil
	self.kit.still = data.settings.still or GuiService.ReducedMotionEnabled
	self.bay.reduced = self.kit.still
	self.bay:update(data)
	self.anchors = self.bay:anchors()
	self.cast:update(data, self.anchors)
	self.foley:set(data.settings.quiet, repair)
	if event == "post" or event == "ready" then
		self.page = nil
		self.foley:play("post")
	elseif event == "arrived" then
		self.foley:play("bell")
	elseif event == "order" then
		self.pendingOrder = nil
		self.foley:play("pay")
		for key, count in data.stock do
			if count > before.stock[key] then
				self:notice(Catalog.accessories[key].name .. " delivered. In stock  " .. count, 1.2)
			end
		end
	elseif event == "fit" then
		self.page = nil
		self.foley:play("peel")
	elseif event == "press" then
		self.foley:play("snap", 0.92 + data.job.fit * 0.05)
		if data.job.fitted then
			local item = Catalog.accessories[data.job.request]
			self:notice(item.name .. " fitted  +$" .. item.price .. " at pickup")
		end
	elseif event == "nightBuy" then
		self.foley:play("pay")
	elseif event == "nightStamp" then
		self.page = "computer"
		self.foley:play("snap")
	elseif event == "found" then
		self.foley:play("check")
	elseif event == "incorrect" then
		self:notice("Compare each reading with its target and try again.")
	elseif event == "measure" or event == "scrub" then
		self.foley:play("pop")
	elseif event == "diagnose" or event == "cleaned" or event == "sideBoot" then
		self.foley:play("check")
	elseif event == "sideSell" or event == "sideCollect" then
		self.foley:play("pay")
		self:notice(
			(if event == "sideSell" then "Rebuilt phone sold" else "Sora finished a repair")
				.. "  +$"
				.. (data.cash - before.cash)
		)
	elseif event == "sidePull" or event == "sideFit" or event == "sideCrate" or event == "sideAssign" then
		self.foley:play("snap")
	elseif event == "take" or event == "scope" or event == "supply" then
		self.foley:play("swipe")
	elseif event == "source" then
		self.page = nil
		Chart.show(self, world)
		self.foley:play("swipe")
	elseif event == "pay" or event == "sell" then
		self.page = nil
		self.celebrate = true
		self.foley:play("pay")
	elseif event == "hatch" then
		self.page = "hatch"
	elseif event == "equip" then
		self.page = nil
		self:notice(Catalog.pets[data.pet].name .. " is on duty.")
	elseif event == "buy" then
		self.foley:play("pay")
		local name = self.purchase
		local item = Catalog.item(name)
		self.purchase = nil
		if before and not before.owned.shop and data.owned.shop and not self.kit.still then
			self:openShop()
			return
		end
		if Catalog.atShop(data) and (name == "shelves" or name == "clerk" or name == "shop") then
			self.page = "showroom"
		elseif Catalog.atShop(data) and name == "tech" then
			self.page = "labRoom"
		elseif self.page ~= "apps" and self.page ~= "supplies" then
			self.page = nil
		end
		if item then
			self:notice(
				item.name
					.. (
						if item.tab == "Software"
							then " installed."
							elseif item.tab == "Team" then " hired."
							else " unlocked."
					)
			)
		end
	elseif event == "travel" then
		self.page = nil
		self.foley:play("bell")
		self:notice(if Catalog.atShop(data) then "Back at the shop." else "Back at the home workshop.")
	elseif event == "finish" then
		self.foley:play("check")
		self:notice("Your next repair will use this theme.")
	elseif event == "sample" or event == "eject" then
		self.installClip = event == "sample"
		self.reveal, self.showResult = false, false
		self.foley:play(if event == "sample" then "open" else "swipe")
	elseif event == "tile" then
		self.reveal = false
		self.tilePressed = true
		self.foley:play("pop", 1.1)
	elseif event == "cleared" then
		self.showResult, self.labBurst = true, true
		self.foley:play(if data.result.cash > 0 then "pay" else "check")
	elseif event == "step" and before and before.step then
		self.foley:play(stepSounds[before.step.kind] or "snap")
	end
	if initial or (repair ~= (self.stage == "bench")) then
		if not repair and self.stage == "bench" then
			self.bench:update(data)
		end
		self:changeStage(data, initial)
		return
	end
	if self.busy then
		return
	end
	if repair then
		self.hand:reset()
		self.bench:point(nil, false)
		self.bench:update(data)
	end
	self:redraw()
end

line.OnClientEvent:Connect(function(kind, data, extra, key, value)
	if kind == "state" then
		ui:receive(data, extra)
	elseif kind == "passes" and ui.state then
		ui.state.passes = data
		applyFinish(ui.state)
		if ui:isWorking() and ui.bench.scene and ui.bench.scene.finish ~= ui.state.job.finish then
			ui.bench:update(ui.state)
		end
		if
			ui.page == "boutique"
			or (not ui.page and (ui.state.phase == "pickup" or ui.state.phase == "receipt"))
		then
			ui:redraw()
		end
	elseif kind == "mark" then
		local p = ui.state
		if not p or not p.job or data ~= p.job.id or extra ~= p.index or not p.step then
			return
		end
		p.progress[key] = value
		ui.bench:update(p)
		ui.hand:feedback()
		if value == 1 then
			local n = Repairs.count(p.step, p.progress)
			foley:play(stepSounds[p.step.kind] or "snap", 1 + (n % 4) * 0.04)
		end
	elseif kind == "miss" then
		ui.state.errors = extra
		ui:notice(if data == "hot" then "Too hot. Let go sooner." else "Too early. Wait for green.", 1.5)
	elseif kind == "notice" then
		ui.pendingOrder = nil
		ui:notice(data)
	end
end)

local function resize()
	ui:layout()
	ui.jump = true
	if ui.state and not ui.busy then
		ui.hand:release(true)
		ui:redraw()
	end
end
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	if ui.state and not ui.busy and not ui.hand.held then
		ui.hand.pad = UIS.PreferredInput == Enum.PreferredInput.Gamepad
		ui:redraw()
	end
end)

local function controls()
	local context = Instance.new("InputContext")
	context.Name = "WorkshopInput"
	context.Priority = 2000
	context.Sink = true
	context.Enabled = true
	local function bind(name, keys, down, up)
		local action = Instance.new("InputAction")
		action.Type = Enum.InputActionType.Bool
		action.Name = name
		for _, key in ipairs(keys) do
			local b = Instance.new("InputBinding")
			b.KeyCode = key
			b.Name = key.Name
			b.Parent = action
		end
		action.Pressed:Connect(function()
			if not ui.state or ui.busy or UIS:GetFocusedTextBox() then
				return
			end
			down()
		end)
		if up then
			action.Released:Connect(up)
		end
		action.Parent = context
	end
	local K = Enum.KeyCode
	bind("Use", { K.E, K.Space, K.ButtonR2 }, function()
		if ui:isWorking() then
			ui.hand:press()
		elseif ui.kit.primary then
			ui.kit.primary()
		end
	end, function()
		if ui.hand.pad then
			ui.hand:release()
		end
	end)
	bind("Back", { K.Q, K.ButtonB }, function()
		if ui.page and ui.page ~= "hatch" then
			ui:go(if ui.page == "stock" then "showroom" else nil)
		end
	end)
	bind("Next", { K.Right, K.Down, K.DPadRight, K.DPadDown }, function()
		if ui:isWorking() then
			ui.hand:next(1)
		else
			ui:select(1)
		end
	end)
	bind("Previous", { K.Left, K.Up, K.DPadLeft, K.DPadUp }, function()
		if ui:isWorking() then
			ui.hand:next(-1)
		else
			ui:select(-1)
		end
	end)
	bind("Choose", { K.ButtonA, K.Return }, function()
		if ui:isWorking() then
			ui.hand:press()
			return
		end
		for _, b in ipairs(ui.kit.buttons) do
			if b.object == GuiService.SelectedObject then
				b.run()
				return
			end
		end
		if ui.kit.primary then
			ui.kit.primary()
		end
	end, function()
		if ui.hand.pad then
			ui.hand:release()
		end
	end)
	context.Parent = ReplicatedStorage
end

local function followMarker(dt, cam)
	local s = ui.spot
	if not s then
		return
	end
	local point = cam:WorldToScreenPoint(ui.anchors.computer)
	local pos = (Vector2.new(point.X, point.Y) - safe.AbsolutePosition) / ui.scale
	local x = math.clamp(pos.X - s.width / 2, 10, ui.w - s.width - 10)
	local y = math.max(if ui.portrait then 86 else 79, pos.Y - math.clamp(ui.h * 0.19, 97, 156))
	local bob = if ui.kit.still then 0 else 2.4 * math.sin(os.clock() * 2.8)
	s.frame.Position = U(x, y + bob)
	s.hot.Position = U(pos.X - 61, pos.Y - 43)
end

ui:layout()
RunService:BindToRenderStep("PicoView", Enum.RenderPriority.Camera.Value + 5, function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Scriptable
	local name = ui:cameraName()
	-- Only interpolate between cameras that share the same physical room.
	local zone = if name == "bench" or name == "island"
		then name
		elseif not ui.bay.shop then "home"
		elseif name == "labRoom" then "labRoom"
		elseif ui.opening or name == "door" or name == "showroom" then "retail"
		else "studio"
	if zone ~= ui.zone then
		ui.zone, ui.jump = zone, true
	end
	local size = cam.ViewportSize
	local cf, angle
	local aspect = size.X / math.max(1, size.Y)
	if name == "island" then
		cf, angle = Chart.view(ui, dt, cam)
	elseif name == "bench" then
		cf, angle = ui.hand:view()
	elseif ui.opening then
		local close, near = ui.bay:view("opening", aspect)
		local far, wide = ui.bay:view("showroom", aspect)
		local t = math.clamp((os.clock() - ui.opening - 0.21) / 1.22, 0, 1)
		t = t * t * (3 - 2 * t)
		cf, angle = close:Lerp(far, t), near + (wide - near) * t
	else
		cf, angle = ui.bay:view(name, aspect)
	end
	local alpha = if ui.jump
			or ui.kit.still
			or ui.opening
			or name == "bench"
			or name == "island"
		then 1
		else 1 - math.exp(-dt * 9.2)
	ui.jump = false
	cam.CFrame = cam.CFrame:Lerp(cf, alpha)
	cam.FieldOfView = cam.FieldOfView + (angle - cam.FieldOfView) * alpha
	cam.Focus = cam.CFrame
		* CFrame.new(0, 0, -(if name == "bench" then cf.Y elseif name == "island" then 86 else 14))
	if not ui.state then
		return
	end
	if ui.stage ~= "bench" or (ui.cast.guest and ui.cast.guest.exit) then
		ui.cast:step(dt, zone)
	end
	if ui.stage == "bench" then
		if ui:isWorking() then
			ui.hand:tick(dt)
		end
		ui.bench:step(dt)
	end
	followMarker(dt, cam)
	if ui.staffClock and ui.staffClock.Parent then
		ui.staffClock.Text = SideDesk.status(ui.state) or ""
	end
	Chart.project(ui, cam)
	if ui.travel then
		local v = ui.travel
		v.bar.Size = U(v.w * math.min(1, (os.clock() - v.time) / v.duration), 6)
	end
	if os.clock() > ui.nextGull then
		ui.nextGull = os.clock() + math.random(44, 70)
		if ui.stage == "home" then
			ui.foley:play("gull")
		end
	end
end)

controls()
repeat
	line:FireServer("sync")
	task.wait(1.5)
until ui.state
