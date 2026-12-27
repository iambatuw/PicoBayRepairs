-- Back-entry phones lie display-down on the jig. The rear glass, coil and
-- removed fasteners stay on the mat when the chassis rolls over for service.
local B = require(script.Parent.Shape)
local Rear = {}
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local pi = math.pi
local function ease(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Rear.build(scene)
	local p = scene.phone
	local core = B.model(scene.model, "Service cradle")
	scene.core = core
	scene.windows = {}
	for _, pane in p.back:GetChildren() do
		if pane.Name == "Window tint" then
			table.insert(scene.windows, pane)
		end
	end
	for _, part in p.parts do
		if part.Parent == scene.model then
			part.Parent = core
		end
	end
	for _, tab in p.tabs do
		tab.Parent = core
	end
	for _, item in p.parts.frame:GetChildren() do
		if item.Name == "Edge shade" or item.Name == "Contact shade" then
			item.Parent = scene.model
		end
	end
	p.screen.Parent = core
	p.screen:PivotTo(cf(0, -0.897, 0) * rot(0, 0, pi))
	scene.roll = 0
end

-- Place components in jig coordinates before applying the wrist rotation.
-- This keeps every saved pose independent of frame rate and camera angle.
function Rear.neutral(scene)
	if scene.roll ~= 0 then
		scene.core:PivotTo(cf(scene.origin))
	end
end

function Rear.turn(scene, dt)
	local to = scene.turnTo or 0
	if scene.first or scene.still then
		scene.roll = to
	else
		scene.roll += math.clamp(to - scene.roll, -dt / 0.52, dt / 0.52)
	end
	local f = ease(scene.roll)
	local lift = 2.39 * math.sin(pi * f)
	scene.core:PivotTo(cf(scene.origin) * cf(0, lift - 0.4485, 0) * rot(0, 0, pi * f) * cf(0, 0.4485, 0))
end

local function travel(seat, tray, t, height, tilt)
	-- Separate along the normal before sliding sideways to clear the bosses.
	local slide = ease((t - 0.19) / 0.70)
	local rise = ease(t / 0.32) * (1 - ease((t - 0.67) / 0.33))
	return seat:Lerp(tray, slide) * rot(tilt * rise, 0, -0.047 * rise) + v(0, height * rise, 0)
end

function Rear.update(scene, kind, done, progress, passed)
	local p = scene.phone
	local finished = kind == "test" or passed
	local display = scene.active and scene.active.part == "display" and (kind == "remove" or kind == "install")
	scene.turnTo = if finished or display then 1 else 0
	if finished and not scene.assembled then
		p.back.Parent = scene.core
		p.shield.Parent = scene.core
		for _, screw in p.screws do
			screw.Parent = scene.core
		end
		scene.assembled = true
	end
	local opened = done["lift/glass"] and not done["close/glass"]
	local away = if kind == "lift"
		then progress.glass or 0
		elseif kind == "close" then 1 - (progress.glass or 0)
		elseif opened then 1
		else 0
	local base = cf(scene.origin)
	local tray = base * cf(-5.52, -0.59, 0)
	-- Once separated, the empty optical windows show the blue mat underneath.
	for _, pane in scene.windows do
		pane.Color = B.ink("090E1C"):Lerp(B.ink("397579"), ease(away * 2))
	end
	scene:move(p.back, travel(base, tray, away, 1.09, 0.145), 0.105)
	local off = done["remove/shield"] and not done["install/shield"]
	local t = if kind == "remove" and scene.active.part == "shield"
		then progress.shield or 0
		elseif kind == "install" and scene.active.part == "shield" then 1 - (progress.shield or 0)
		elseif off then 1
		else 0
	local shieldSeat = scene.pivots[p.shield]
	local coilTray = shieldSeat + v(-5.52, -0.073, 0.45)
	scene:move(p.shield, travel(shieldSeat, coilTray, t, 1.01, 0.196), 0.109)
	local new = done["install/display"] or passed
	if p.old then
		local replacing = display and kind == "install"
		local slide = if display and kind == "remove"
			then progress.display or 0
			elseif replacing then 1 - (progress.display or 0)
			else 0
		local seat = scene.pivots[p.screen]
		local right = seat + v(-5.31, 0.37, 0)
		scene:move(p.screen, travel(seat, right, slide, -1.07, 0.09), 0.09)
		local showOld = new or (replacing and slide < 0.94)
		local bin = base * cf(if p.reject then 10.18 else 5.31, -0.605, 0) * rot(0, 0, pi)
		scene:move(p.old, if showOld then bin else bin + v(0, -6, 0), 0.13)
		new = new or (replacing and slide < 0.94)
	end
	p.display:set(new, kind == "test", passed, progress)
	scene.pad.Transparency = if kind == "close"
		then 1 - 0.38 * ease(((progress.glass or 0) - 0.69) / 0.28)
		else 1
end

return Rear
