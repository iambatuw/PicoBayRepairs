local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
-- State-driven physical choreography. A fresh client can enter at any
-- ticket index, including a partly completed row, without replaying taps.
local B = require(script.Parent.Shape)
local Mat = require(script.Parent.Mat)
local Phone = require(script.Parent.Phone)
local Targets = require(script.Parent.Targets)
local Rear = require(script.Parent.Turnover)
local cf, rot, v = CFrame.new, CFrame.Angles, Vector3.new
local Sequence = {}
Sequence.__index = Sequence
local pi = math.pi
local hinge = cf(-2.168, 0, 0)
local opening = 2.072
local function key(kind, part)
	return kind .. "/" .. part
end

local function poseAt(angle)
	return hinge * rot(0, 0, angle) * hinge:Inverse()
end

local function ribbon(parent)
	local m = B.model(parent, "Display cable")
	local links = {}
	for i = 1, 10 do
		links[i] = {
			B.box(m, "Flex", 0, 0, 0, 0.29, 0.024, 0.204, "B85636"),
			B.box(m, "Conductor", 0, 0, 0, 0.29, 0.019, 0.035, "F3A856"),
		}
	end
	return links
end

-- Both ends travel independently while the glass swings in and the ZIF
-- clip seats. Keep the cable bowed over the battery clip during that move.
function Sequence:routeFlex()
	if not self.flexVisible then
		return
	end
	local start = (self.phone.screen:GetPivot() * cf(-1.894, -0.192, -1.066)).Position
	local finish = (self.phone.contacts.ribbon.model:GetPivot() * cf(0, 0.016, -0.178)).Position
	if start == self.flexStart and finish == self.flexEnd then
		return
	end
	self.flexStart, self.flexEnd = start, finish
	-- The long route crosses the open battery latch on right-rail boards.
	-- Leave room for its full 0.812 width and the ribbon's half-width.
	local bow = if self.phone.layout.rail > 0 then 0.655 else 0.404
	local last = start
	for i, pair in self.flex do
		local t = i / #self.flex
		local at = start:Lerp(finish, t) + v(0, 0.212, -bow) * math.sin(t * pi)
		local length = (at - last).Magnitude + 0.018
		local pose = B.between(last, at)
		pair[1].Size = v(length, 0.024, 0.204)
		pair[1].CFrame = pose
		pair[2].Size = v(length, 0.019, 0.035)
		pair[2].CFrame = pose * cf(0, 0.016, 0.02)
		last = at
	end
end

function Sequence.new(parent, job, origin)
	local self = setmetatable(
		{ origin = origin, job = job, pivots = {}, motions = {}, goals = {}, first = true },
		Sequence
	)
	local assembly = B.model(nil, "Pico  •  " .. Devices.identify(job).title)
	self.model = assembly
	self.mat, self.finish = Mat.build(assembly, job), job.finish
	self.phone = Phone.build(assembly, job)
	if self.phone.back then
		Rear.build(self)
	end
	self.rim = Targets.build(assembly)
	self.corners = Targets.outline(assembly)
	self.flex = if self.core then {} else ribbon(assembly)
	self.tape = {}
	for i, p in self.phone.layout.tabs do
		local part = B.box(assembly, "Adhesive tail", p[1], 0, p[2], 0.408, 0.023, 0.057, "FFEBC4")
		part.Transparency = 1
		self.tape[i] = part
	end
	self.pad = B.disc(
		self.phone.back or self.phone.screen,
		"Press",
		0,
		if self.core then 0.27 else 0.074,
		0,
		1.494,
		0.126,
		"79EBB1"
	)
	self.pad.Transparency = 1
	local lightBase = B.box(assembly, "Task lamp", 1.11, 4.737, -2.556, 0.06, 0.05, 0.05, "FFFFFF")
	lightBase.Transparency = 1
	local lamp = Instance.new("PointLight")
	lamp.Color = B.ink("FFF5DD")
	lamp.Range = 11
	lamp.Brightness = 0.54
	lamp.Parent = lightBase
	self.lamp = lamp
	assembly:PivotTo(cf(origin))
	for _, obj in assembly:GetDescendants() do
		if obj:IsA("Model") and obj ~= self.mat and not obj:IsDescendantOf(self.mat) then
			self.pivots[obj] = obj:GetPivot()
		end
	end
	assembly.Parent = parent
	return self
end

-- Keep destinations separate from actual poses. Repeated progress packets
-- must not restart a flight while another component is still moving.
function Sequence:move(obj, destination, seconds, arc, spin)
	if self.goals[obj] == destination then
		return
	end
	self.goals[obj] = destination
	if self.first or not seconds or seconds == 0 then
		self.motions[obj] = nil
		obj:PivotTo(destination)
		return
	end
	self.motions[obj] = {
		start = obj:GetPivot(),
		finish = destination,
		life = seconds,
		elapsed = 0,
		arc = arc or 0,
		spin = spin or 0,
	}
end

function Sequence:motion(dt)
	local posing = self.core and (self.turnTo ~= self.roll or next(self.motions) ~= nil)
	if posing then
		Rear.neutral(self)
	end
	for obj, anim in self.motions do
		anim.elapsed += dt
		local f = math.min(1, anim.elapsed / anim.life)
		if f == 1 then
			obj:PivotTo(anim.finish)
			self.motions[obj] = nil
		else
			local t = f * f * (3 - 2 * f)
			local frame = anim.start:Lerp(anim.finish, t) + v(0, math.sin(t * pi) * anim.arc, 0)
			if anim.spin ~= 0 then
				frame *= rot(0, t * anim.spin * 2 * pi, 0)
			end
			obj:PivotTo(frame)
		end
	end
	if self.hingeGoal and self.angle ~= self.hingeGoal then
		local delta = self.hingeGoal - self.angle
		self.angle += delta * (1 - math.exp(-dt * 17))
		if math.abs(delta) < 0.002 then
			self.angle = self.hingeGoal
		end
		self.phone.screen:PivotTo(cf(self.origin) * poseAt(self.angle))
	end
	if posing then
		Rear.turn(self, dt)
	end
	self:routeFlex()
	Targets.animate(self.rim, dt)
	if self.showPanel then
		self.phone.display:step(dt)
	end
end

function Sequence:swing(angle)
	local screen = self.phone.screen
	if self.first then
		self.angle = angle
		screen:PivotTo(cf(self.origin) * poseAt(angle))
	elseif not self.hingeGoal then
		self:move(screen, cf(self.origin) * poseAt(angle), 0.342, 0.289)
		self.angle = angle
	end
	self.hingeGoal = angle
	self.goals[screen] = nil
end

local function amount(progress, id)
	return math.clamp(progress[id] or 0, 0, 1)
end

function Sequence:glass(kind, done, progress, passed)
	local p = self.phone
	local fresh = done[if p.old then "install/display" else "install/" .. self.job.fault] or passed
	local open = done["lift/glass"] and not done["close/glass"]
	local loose = done["unplug/display"] and not done["plug/display"]
	if kind == "lift" then
		self:swing(opening * amount(progress, "glass"))
	elseif kind == "close" then
		self:swing(opening * (1 - amount(progress, "glass")))
	elseif loose and kind == "install" and self.active.part == "display" then
		local f = amount(progress, "display")
		self.hingeGoal = nil
		local tray = cf(self.origin) * Mat.display
		local seat = cf(self.origin) * poseAt(opening)
		self:move(
			p.screen,
			tray:Lerp(seat, f) + v(0, math.sin(f * pi) * 0.731, 0),
			if f > 0 then 0.125 else 0.33,
			if f > 0 then 0 else 0.361
		)
	elseif loose and kind ~= "plug" then
		self.hingeGoal = nil
		self:move(p.screen, cf(self.origin) * Mat.display, 0.433, 0.4)
	else
		self:swing(if open then opening else 0)
	end
	if p.old then
		local ready = fresh or amount(progress, "display") > 0.121
		local tray = cf(self.origin) * Mat.display
		local under = tray + v(0, -6, 0)
		if ready and not self.shownOld and not self.first then
			-- Catch the outgoing panel under the incoming one.
			p.old:PivotTo(tray + v(0, -0.265, 0))
		end
		self.shownOld = ready
		self:move(p.old, if ready then tray else under, 0.147)
	end
	local press = kind == "close" and amount(progress, "glass") or 0
	self.pad.Transparency = 1 - 0.39 * math.clamp((press - 0.51) * 4, 0, 1)
	p.display:set(fresh, kind == "test", passed, progress)
	local visible = done["unscrew/shield"] and (not loose or kind == "plug") and not done["plug/battery"]
		or false
	if visible ~= self.flexVisible then
		self.flexVisible = visible
		for _, pair in self.flex do
			for _, part in pair do
				part.Transparency = if visible then 0 else 1
			end
		end
	end
end

function Sequence:hardware(kind, done, progress)
	local p = self.phone
	local unshielded = done["unscrew/shield"]
		and not (if self.core then done["install/shield"] else done["plug/battery"])
	local shut = not done["lift/glass"] or done["close/glass"]
	local sink = if shut and not self.core then v(0, -0.374, 0) else v(0, 0, 0)
	if not self.core then
		local cover = if unshielded then cf(self.origin) * Mat.shield else self.pivots[p.shield] + sink
		self:move(p.shield, cover, if shut then 0.12 else 0.404, if unshielded then 0.92 else 0.23)
	end
	local wells = if self.core then Mat.rearScrews else Mat.screws
	for i, screw in p.screws do
		local turn = amount(progress, "s" .. i)
		local loose = unshielded or (kind == "unscrew" and turn >= 1) or (kind == "screw" and turn == 0)
		local bin = cf(self.origin) * wells[i]
		if loose then
			self:move(screw, bin, 0.352, 0.857, 1)
		else
			local up = if kind == "screw" then 1 - turn elseif kind == "unscrew" then turn else 0
			-- A single turn stays within the shortest-arc interpolation range
			-- even for the faster motorized driver.
			local pose = self.pivots[screw] * rot(0, up * 2 * pi, 0) + v(0, up * 0.376, 0) + sink
			local fromBin = self.goals[screw] == bin
			self:move(screw, pose, if fromBin then 0.123 else 0.079, if fromBin then 0.639 else 0)
		end
	end
	for id, plug in p.contacts do
		local part = if id == "power" then "battery" else "display"
		local lifted = done["unplug/" .. part] and not done["plug/" .. part]
		local target = if lifted then Phone.lidOpen else CFrame.identity
		self:move(plug.model, self.pivots[plug.model] * target, 0.162, 0.117)
	end
end

function Sequence:tabs(kind, done, progress)
	for i, tab in self.phone.tabs do
		local fraction = if done["peel/battery"] then 1 else amount(progress, "tab" .. i)
		local fresh = done["install/battery"]
		local removed = fraction >= 1 and not fresh
		local pull = if kind == "peel" and not removed then fraction else 0
		local offset = if removed
			then cf(0, -6, 0)
			else cf(0, pull * 0.482, pull * 1.527) * rot(pull * 0.799, 0, 0)
		self:move(tab, self.pivots[tab] * offset, if removed then 0 else 0.061)
		local tail = self.tape[i]
		tail.Transparency = if pull > 0.015 then 0 else 1
		if tail.Transparency == 0 then
			local a = self.pivots[tab].Position
			local b = a + offset.Position
			local width = (if self.core then 0.71 else 0.367) * (1 - pull * 0.53)
			tail.Size = v((b - a).Magnitude, 0.019, width)
			tail.CFrame = B.between(a, b)
		end
	end
end

function Sequence:components(kind, part, done, progress)
	local p = self.phone
	local fault = self.job.fault
	local installed = done["install/" .. fault]
	for _, mark in p.marks do
		mark.Transparency = if installed
				or (kind == "install" and part == fault and amount(progress, part) > 0)
			then 1
			else 0
	end
	for i, joint in p.pads do
		local cleared = done["desolder/" .. fault] and not done["solder/" .. fault]
		local target = if cleared then 1 else 0
		if kind == "desolder" then
			target = amount(progress, "pad" .. i)
		elseif kind == "solder" then
			target = 1 - amount(progress, "pad" .. i)
		end
		joint.Transparency = target
		joint.Color = B.ink(if target > 0 and target < 1 then "FF9953" else "BFCED5")
	end
	if fault == "display" then
		return
	end
	for name, component in p.parts do
		if
			fault == name or (fault == "frame" and (name == "camera" or name == "board" or name == "battery"))
		then
			local off = done["remove/" .. name] and not done["install/" .. name]
			local pose = self.pivots[component]
			local slot = if fault == "frame" then Mat.parts[name] else Mat.parts.default
			-- The board pivot follows the processor on each revision. Put the
			-- whole board upright in its own well regardless of processor side.
			if name == "board" then
				local datum = p.layout.slots.board
				slot = cf(4.988 + datum[1], -0.4, 1.804 + datum[2])
			elseif fault == "frame" and name == "battery" then
				slot = cf(8.49, -0.4, 1.045)
			elseif fault == "frame" and name == "camera" then
				slot = cf(8.49, -0.413, 3.982)
			elseif fault == "battery" then
				slot = Mat.parts.cell
			end
			local onTray = cf(self.origin) * slot
			local amountMoved = if part == name then amount(progress, name) else 0
			if p.reject then
				local show = installed or (kind == "install" and amountMoved > 0.081)
				self:move(p.reject, if show then onTray else onTray + v(0, -6, 0))
			end
			if kind == "remove" and amountMoved > 0 then
				local tilt = math.sin(math.pi * amountMoved)
				local travel = amountMoved * amountMoved * (3 - 2 * amountMoved)
				-- Break contact at one edge before carrying the part away.
				local lever = if name == "battery" then 1.49 elseif name == "camera" then 0.57 else 0.33
				pose *= cf(0, travel * 0.93, 0) * cf(0, 0, -lever) * rot(-tilt * 0.167, 0, tilt * 0.059) * cf(
					0,
					0,
					lever
				)
				self:move(component, pose, 0.088)
			elseif kind == "install" and amountMoved > 0 then
				local f = math.clamp((amountMoved - 0.08) / 0.71, 0, 1)
				local height = math.sin(amountMoved * pi)
				local destination = onTray:Lerp(pose, f * f * (3 - 2 * f))
						* rot(-0.12 * height, 0, 0.048 * height)
					+ v(0, height * 1.266, 0)
				self:move(component, destination, 0.092)
			else
				local flyingIn = not off and self.goals[component] and self.goals[component] ~= onTray
				self:move(
					component,
					if off then onTray else pose,
					if flyingIn then 0.118 else 0.408,
					if flyingIn then 0.079 else 0.952
				)
			end
		end
	end
end

function Sequence:update(state)
	-- An ownership reply can arrive after resuming a saved repair. Swap only
	-- the mat so an iron, a held tool or a moving display stays in place.
	if self.finish ~= state.job.finish then
		local nextMat = Mat.build(nil, state.job)
		nextMat:PivotTo(cf(self.origin))
		self.mat:Destroy()
		nextMat.Parent = self.model
		self.mat, self.finish = nextMat, state.job.finish
	end
	local step = state.step
	local kind = step and step.kind or "fixed"
	local progress = state.progress or {}
	self.active = step
	self.progress = progress
	self.showPanel = kind == "heat" or kind == "lift" or kind == "test" or kind == "fixed"
	local done = {}
	for i, entry in state.steps do
		if i >= state.index then
			break
		end
		done[key(entry.kind, entry.part)] = true
	end
	self.lamp.Brightness = if state.owned and state.owned.lights and not state.atHome then 1.13 else 0.54
	Targets.paint(self.rim, kind, progress, self.core ~= nil)
	Targets.place(self.corners, step, progress, self.origin, self.phone.layout)
	if self.core then
		self.still = state.settings and state.settings.still
		Rear.neutral(self)
		Rear.update(self, kind, done, progress, kind == "fixed")
	else
		self:glass(kind, done, progress, kind == "fixed")
	end
	self:hardware(kind, done, progress)
	self:routeFlex()
	self:tabs(kind, done, progress)
	self:components(kind, step and step.part, done, progress)
	if self.core then
		Rear.turn(self, 0)
	end
	self.first = false
end

-- Only the tool follows a moving assembly. The hit region stays where the
-- player pressed, so holding the cup or the pull tab never loses a touch.
local function nearest(points, localPoint)
	local best, distance = 1, math.huge
	for index, pt in points do
		local d = (pt[1] - localPoint.X) ^ 2 + (pt[2] - localPoint.Z) ^ 2
		if d < distance then
			best, distance = index, d
		end
	end
	return best
end

function Sequence:grasp(point)
	local step = self.active
	if not point or not step then
		return point
	end
	local kind = step.kind
	if self.core then
		if kind == "lift" then
			local pose = self.phone.back:GetPivot() * cf(0, 0.2, 0)
			return pose.Position, pose.Rotation
		elseif step.part == "shield" and (kind == "remove" or kind == "install") then
			local offset =
				self.pivots[self.phone.shield]:ToObjectSpace(cf(self.origin) * cf(-0.18, 0.069, 2.35))
			return (self.phone.shield:GetPivot() * offset).Position
		elseif step.part == "display" and (kind == "remove" or kind == "install") then
			local pose = self.phone.screen:GetPivot()
			return pose.Position, pose.Rotation
		end
	end
	if kind == "lift" then
		local pose = self.phone.screen:GetPivot()
		return pose.Position, pose.Rotation
	elseif kind == "peel" then
		local index = nearest(self.phone.layout.tabs, point - self.origin)
		if amount(self.progress, "tab" .. index) < 1 then
			return (self.phone.tabs[index]:GetPivot() * cf(0, 0.047, 0)).Position
		end
	elseif kind == "remove" or kind == "install" then
		local component = self.phone.parts[step.part]
		if step.part == "display" then
			-- Grip the exposed foil on the back, even while the panel rolls
			-- upright. The world-space slot remains the finger target.
			return (self.phone.screen:GetPivot() * cf(-1.64, -0.218, -0.995)).Position
		elseif component then
			local grip = if step.part == "frame" then cf(2.16, 0.096, 0) else cf(0, 0.111, 0)
			return (component:GetPivot() * grip).Position
		end
	elseif kind == "unscrew" or kind == "screw" then
		local index = nearest(self.phone.layout.screws, point - self.origin)
		if amount(self.progress, "s" .. index) < 1 then
			local screw = self.phone.screws[index]:GetPivot()
			local spin = math.atan2(-screw.XVector.Z, screw.XVector.X) + index * 0.307
			local model = self.phone.screws[index]
			local depth = if model["Screw head"]:IsA("MeshPart") then 0.059 else 0.087
			return screw.Position + v(0, depth, 0), nil, spin, model:GetAttribute("Slotted")
		end
	elseif kind == "plug" or kind == "unplug" then
		local id = if step.part == "battery" then "power" else "ribbon"
		return (self.phone.contacts[id].model:GetPivot() * Phone.lidTip).Position
	elseif kind == "solder" or kind == "desolder" then
		local index = nearest(self.phone.layout.pads[step.part], point - self.origin)
		local joint = self.phone.pads[index]
		return joint.Position + v(0, if kind == "solder" then -0.017 else 0.029, 0)
	end
	return point
end

function Sequence:destroy()
	self.model:Destroy()
	table.clear(self.motions)
end

return Sequence
