-- Client-only actors for Pico Bay's tabletop set. Nothing here awards a job, changes a timer
-- on the server, or writes to the profile. Rejoining can start on any page of a ticket.
local RunService = game:GetService("RunService")
local Art = require(script.Parent.CastArt)
local NightMarket = require(script.Parent.NightMarket)
local Paper = require(script.Parent.Paper)

local Cast = {}
Cast.__index = Cast

local V, CF, rotate = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local tau = 2 * pi
local floorHeight = 0.241
local up = Vector3.yAxis
local ahead = Vector3.zAxis

local function ease(value)
	local a = math.clamp(value, 0, 1)
	return a * a * (3 - 2 * a)
end

local function beat(t, start, endAt, slope)
	return ease((t - start) / slope) * ease((endAt - t) / slope)
end

local function blink(rig, closed)
	if rig.closed == closed then
		return
	end
	rig.closed = closed
	for _, eye in rig.eyes do
		eye.mesh.Scale = if closed then V(1.15, 0.134, 0.84) else Vector3.one
		eye.glint.Transparency = if closed then 1 else 0
		if eye.hidden then
			for _, part in eye.hidden do
				part.Transparency = if closed then 1 else 0
			end
		end
	end
end

local function orient(root, origin, endpoint)
	local axis = (origin - endpoint).Unit
	local right = if math.abs(axis.Z) > 0.97 then up:Cross(axis).Unit else axis:Cross(ahead).Unit
	return root * CFrame.fromMatrix(origin:Lerp(endpoint, 0.5), right, axis)
end

-- Two-bone solver with a bend plane, used for both the knee and the elbow. The contact
-- point is fixed throughout stance, even as the toy's hips rise and turn.
local function bend(a, b, pole, length)
	local axis = (b - a).Unit
	local side = pole - axis * pole:Dot(axis)
	local dist = math.sqrt(math.max(0, length * length - (a - b):Dot(a - b) * 0.25))
	if side.Magnitude < 0.001 then
		return a:Lerp(b, 0.5)
	end
	return a:Lerp(b, 0.5) + side.Unit * dist
end

local function arm(rig, root, s, shoulder, target, waving)
	local limb = rig.limbs[s]
	local elbow = bend(shoulder, target, V(s * (0.68 + waving), -0.69, -0.42), 0.663)
	limb.upper:PivotTo(orient(root, shoulder, elbow))
	limb.fore:PivotTo(orient(root, elbow, target))
	local roll = if s == 1 then waving * (2.82 + 0.17 * sin((rig.elapsed or 0) * 12)) else 0
	limb.hand:PivotTo(root * CF(target) * rotate(-0.26, s * -0.2, roll - s * 0.13))
end

local function leg(rig, root, s, hip, phase, walking, stride)
	-- In the first half the planted shoe moves backward in local space at exactly the speed
	-- of travel. During swing it clears the floor and meets the ground at the next contact.
	local u = (phase + (if s == -1 then 0.5 else 0)) % 1
	local z, rise, pitch = (0.25 - u) * stride, 0, 0
	if u > 0.5 then
		local t = (u - 0.5) * 2
		z += ease(t) * stride
		rise = 0.259 * sin(t * pi) ^ 1.45
		pitch = sin(t * tau) * 0.372
	end
	local ankle = V(s * 0.356, floorHeight + walking * rise, walking * z + (1 - walking) * s * 0.049)
	local knee = bend(hip, ankle, V(s * 0.184, 0, 1), if rig.id <= 8 then 0.894 else 0.725)
	local limb = rig.limbs[s]
	limb.thigh:PivotTo(orient(root, hip, knee))
	limb.calf:PivotTo(orient(root, knee, ankle))
	limb.foot:PivotTo(root * CF(ankle) * rotate(pitch * walking, s * 0.143, 0))
end

-- Each path segment is measured in studs, so turning the corner doesn't speed up the stride.
local function along(path, distance)
	if distance <= 0 then
		return path[1]
	end
	for i = 2, #path do
		local segment = path[i] - path[i - 1]
		local length = segment.Magnitude
		if distance < length then
			return path[i - 1] + segment * (distance / length)
		end
		distance -= length
	end
	return path[#path]
end

local function trip(path, t, seconds, leaving)
	local total = 0
	for i = 2, #path do
		total += (path[i] - path[i - 1]).Magnitude
	end
	local u = math.clamp(t / seconds, 0, 1)
	local ramp = math.min(0.2, 0.3 / seconds)
	local progress = u - ramp * 0.5
	if u < ramp then
		progress = u ^ 2 / (2 * ramp)
	elseif u > 1 - ramp then
		progress = 1 - ramp - (1 - u) ^ 2 / (2 * ramp)
	end
	progress /= 1 - ramp

	local length = math.min(total, math.max(14.3, seconds * 5.452))
	local d = total - (if leaving then progress else 1 - progress) * length
	local forward = along(path, d + 0.76) - along(path, d - 0.76)
	local yaw = math.atan2(forward.X, forward.Z)
	if leaving then
		yaw += pi
	end
	local speed = math.min(1, u / ramp, (1 - u) / ramp)
	local stride = math.clamp(length / seconds * 0.489, 2.35, 2.966)
	return CF(along(path, d)) * rotate(0, yaw, 0), progress * length / stride, speed, stride
end

local function visitor(job, returning, travel)
	local rig = Art.person(job.customer, false, not returning)
	rig.phone = Art.phone(
		job.color,
		not returning and (job.brokenGlass or job.shattered or job.fault == "display"),
		job
	)
	rig.grip = Art.grip(rig)
	if returning then
		rig.payment = Art.payment()
		rig.payment.Parent = rig.model
	else
		rig.phone.Parent = rig.model
	end
	rig.returning = returning
	rig.ticket = job.id
	rig.travel = math.max(0, travel or 0)
	rig.elapsed = 0
	return rig
end

local function animateVisitor(rig, path, dt, still)
	rig.elapsed += dt
	local arriving = rig.elapsed < rig.travel
	local atDoor = rig.elapsed - rig.travel
	local exit = rig.exit
	local returning = rig.returning
	local handoff = if returning then 1.13 else 0.763
	local root, phase, walking, stride = CF(path[#path]), 0, 0, 2.7
	local t = if still then 0 else rig.elapsed + rig.id
	if exit then
		if returning and rig.bug and rig.phone.Parent and not rig.animated then
			local panel = rig.phone.Wallpaper
			rig.phone.Sun.Transparency = 1
			rig.phone.Wave.Transparency = 1
			local ui = Instance.new("SurfaceGui")
			ui.Face = Enum.NormalId.Back
			ui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			ui.CanvasSize = Vector2.new(180, 320)
			ui.LightInfluence = 0
			ui.Parent = panel
			NightMarket.screen(Paper, ui, rig.bug, still)
			rig.animated = true
		end
		exit += dt
		rig.exit = exit
		if exit >= handoff + 0.427 then
			local elapsed = exit - handoff - 0.427
			if elapsed > 2.697 then
				return false
			end
			root, phase, walking, stride = trip(path, elapsed, 2.696, true)
		else
			root *= rotate(0, pi * ease((exit - handoff) / 0.427), 0)
		end
	elseif arriving then
		root, phase, walking, stride = trip(path, rig.elapsed, rig.travel, false)
	end
	-- The entrance mat has a raised edge at Z = -0.95 in both sets. Ease the sole and
	-- contact shadow up together when the guest crosses the woven border.
	root *= CF(0, 0.05 * ease((root.Position.Z + 1.157) / 0.344), 0)

	local sway = cos(phase * tau) * walking
	local planting = sin(phase * tau) * walking
	local rise = -0.055 * cos(phase * tau * 2) * walking
	-- Give the quieter neighbors a shorter greeting, leaving time to show the fault.
	local lively = rig.id == 2 or rig.id == 4 or rig.id == 8
	local wave = if still then 0 else beat(atDoor, -0.154, if lively then 1.54 else 1.118, 0.393)
	if exit then
		wave *= 1 - ease(exit / 0.258)
	end
	local offer = ease((atDoor + 0.224) / 0.59)
	local reach = if exit then sin(pi * math.clamp(exit / 0.58, 0, 1)) else 0
	local nod = if exit then sin(pi * math.clamp((exit - 0.308) / 0.462, 0, 1)) else 0
	local accept = if returning and exit then ease((exit - 0.118) / 0.395) else 0
	local admire = if returning and exit then beat(exit, 0.663, 1.237, 0.218) else 0
	local check = if returning
			or still
			or arriving
			or exit
		then 0
		else beat(atDoor % (5.9 + rig.id * 0.16), 1.61, 2.94, 0.412)
	if exit then
		offer *= 1 - ease((exit - 0.358) / 0.635)
	end
	local bounce = if returning then nod * 0.112 else 0
	local breath = 0.029 * sin(t * 2.755) * (1 - walking)
	local pelvis = CF(0.068 * planting + 0.025 * sin(t * 1.8), 1.88 + rise + bounce, 0)
	local torso = pelvis
		* CF(0, 0.72 + breath, 0.095 * reach)
		* rotate(
			0.055 * walking + 0.109 * reach + 0.047 * nod,
			0.148 * sway - 0.118 * offer,
			0.049 * planting - wave * 0.079
		)
	rig.body:PivotTo(root * torso)
	local glance = 0.112 * sin(t * 1.317) * (1 - walking)
	local head = torso
		* CF(0, 1.535, 0.011)
		* rotate(
			-0.065 + 0.153 * nod + 0.259 * admire + 0.249 * check + 0.023 * sin(t * 2.47),
			glance - 0.089 * sway + 0.117 * offer + 0.26 * admire - 0.314 * check,
			0.049 * sin(t * 2.163) + 0.051 * wave - 0.083 * check
		)
	rig.head:PivotTo(root * head)
	rig.shadow.CFrame = root * CF(0, 0.012, 0.025)
	blink(rig, not still and ((t + 0.364) % 3.738 < 0.115 or nod > 0.87))

	local offerHand, otherHand
	for s = -1, 1, 2 do
		local hip = pelvis * V(0.326 * s, 0, 0)
		leg(rig, root, s, hip, phase, walking, stride)
		local shoulder = torso * V(s * 0.652, 0.373, 0)
		local hand = shoulder + V(s * 0.163, -1.11 + 0.13 * math.abs(sway), 0.157 - s * sway * 0.557)
		if s == 1 then
			local greeting = (if lively then 13.37 else 10.1) * atDoor
			local lift = V(1.384 + 0.191 * sin(greeting), 3.59 + 0.071 * cos(greeting), 0.713)
			hand = hand:Lerp(lift, wave)
			if returning and exit then
				local takeHand = V(0.672, 2.728 + 0.183 * admire, 1.165 - 0.117 * admire)
				local carry = V(0.812, 2.296 + rise, 0.629)
				hand = hand:Lerp(takeHand:Lerp(carry, ease((exit - 0.886) / 0.411)), accept)
			end
			otherHand = root * CF(hand)
		else
			local carry = V(-0.779, 2.286 + breath + rise, 0.639)
			local front = V(-0.781 + 0.084 * check, 2.739 + breath + 0.109 * check, 1.033 + reach * 0.243)
			hand = carry:Lerp(front, offer)
			if exit then
				hand =
					hand:Lerp(shoulder + V(-0.152, -1.14, 0.161 + sway * 0.557), ease((exit - 0.581) / 0.511))
			end
			offerHand = root * CF(hand)
		end
		arm(rig, root, s, shoulder, hand, if s == 1 then wave else 0)
	end

	local send = if exit then ease((exit - 0.114) / 0.463) else 0
	local take = if exit then ease((exit - 0.393) / 0.393) else 0
	local hold = if returning then ease((take - 0.78) / 0.22) else 1 - ease(send / 0.22)
	local heldBy = if returning then otherHand else offerHand
	-- Measure fingers from the edge of the case. Follow the wrist tilt while
	-- holding, then curl the tips back into the palm as the handset releases.
	local side = if returning then 1 else -1
	local rest = CF(-side * 0.206, 0.206, 0.122)
		* rotate(-0.214 - 0.246 * (admire + check), -side * 0.126, -side * 0.103)
	local edge = rest * CF(side * 0.244, -0.214, 0.097)
	rig.grip:PivotTo(heldBy * CFrame.identity:Lerp(edge, hold))
	if rig.payment then
		if send < 1 then
			rig.payment:PivotTo(
				offerHand
					* CF(0.206 - 0.269 * send, 0.141 + 0.379 * sin(send * pi), 0.135 + send * 1.846)
					* rotate(-0.23, send * 0.519, send * 0.58)
			)
		else
			rig.payment:Destroy()
			rig.payment = nil
		end
	end
	if rig.phone then
		if not returning and send >= 1 then
			rig.phone:Destroy()
			rig.phone = nil
		elseif not returning or take > 0 then
			local arc = if returning then 1 - take else send
			local delivery = CF(arc * 0.317, 0.236 * sin(arc * pi), arc * 1.797)
			rig.phone:PivotTo(heldBy * delivery * rest * rotate(-arc * 0.323, 0.336 * arc, arc * 0.281))
			if not rig.phone.Parent then
				rig.phone.Parent = rig.model
			end
		end
	end
	return true
end

local function face(anchor)
	-- Bay provides normal Roblox LookVectors. Toys have their faces along local +Z.
	return anchor * rotate(0, pi, 0)
end

local function animateStaff(rig, anchor, clock, still)
	local clerk = rig.id == 9
	local t = if still then 0 else clock + rig.id
	local root = face(anchor)
	-- The service desk is on the shop floor. The staff stand on a low riser behind it.
	local step = anchor.Position.Y
	if rig.station ~= anchor then
		rig.station = anchor
		rig.shadow.CFrame = root * CF(0, 0.012, 0)
		local desk = root * CF(0, -step, 0)
		rig.item:PivotTo(
			desk * (if clerk then CF(0.001, 2.707, 1.471) else CF(0, 2.723, 1.566) * rotate(-pi / 2, 0, 0))
		)
		for s = -1, 1, 2 do
			leg(rig, root, s, V(s * 0.326, 1.528, 0), 0, 0, 2.7)
		end
	end
	local attention = beat(t % 6.742, if clerk then 2.42 else 3.993, 6.672, 0.684)
	local sweep = sin(2.58 * t)
	local focus = 1 - attention
	local cycle = (t % 2.67) / 2.67
	local turn = beat(cycle, 0.086, 0.894, 0.135) * focus
	local side = if t % 5.34 > 2.67 then 1 else -1
	local torso = CF(0, 2.267 + 0.021 * sin(t * 2.43), 0.119 * focus)
		* rotate(0.109 * focus, -0.19 * attention, 0.024 * sweep)
	rig.body:PivotTo(root * torso)
	rig.head:PivotTo(
		root
			* torso
			* CF(0, 1.613, 0.043)
			* rotate(0.342 * focus - 0.056, 0.451 * attention + 0.071 * sweep, 0.037 * sin(t * 1.78))
	)
	blink(rig, not still and t % 3.168 < 0.113)

	local target
	if clerk then
		target = V(-0.283 + 0.113 * sweep, 3.014 - step + 0.09 * sin(t * 5.16) + 0.154 * attention, 1.035)
		rig.tool:PivotTo(root * CF(target) * rotate(0.226, 0.128 + sweep * 0.091, 0))
	else
		local tip = V(-0.187, 3.235 - step + 0.113 * (1 - turn), 1.226 + 0.109 * side * turn)
		target = tip + V(-0.106, 0.027, -0.086)
		rig.tool:PivotTo(root * CF(tip) * rotate(-0.038, 0.981 * sin(t * 14.528) * turn, 0.043))
	end
	for s = -1, 1, 2 do
		local shoulder = torso * V(s * 0.632, 0.371, 0)
		local hand = if s == -1 then target else V(0.421, 2.904 - step + 0.061 * attention, 1.134)
		arm(rig, root, s, shoulder, hand, 0)
	end
end

local function animatePet(rig, root, clock, still, celebrating)
	local t = if still then 0 else clock
	local bird = rig.id == "bird"
	local beatTime = (t + 1.987) % 4.718
	local jump = sin(pi * math.min(1, beatTime / 0.563))
	local look = beat(t % 6.235, 1.131, 3.46, 0.63)
	local lift = jump * (if bird then 0.373 else 0.156)
	local breath = sin(t * 3.637) * 0.019
	local body = root * CF(0, 0.477 + lift + breath, 0)
	rig.body:PivotTo(body)
	rig.head:PivotTo(
		body
			* CF(0, 0.564 + breath + (if bird then 0.026 else 0), 0.078)
			* rotate(
				-0.089 + 0.081 * sin(t * 2.46),
				0.408 * look + 0.064 * sin(t * 1.756),
				0.145 * look + 0.065 * sin(t * 2.19)
			)
	)
	if rig.tail then
		local cat = rig.id == "cat"
		local base = if cat then CF(-0.228, -0.211, -0.176) else CF(-0.077, -0.324, -0.236)
		rig.tail:PivotTo(body * base * rotate(0, 0.291 * sin(t * 3.494), -0.219 * sin(t * 4.395)))
	end
	if rig.wings then
		local amplitude = if celebrating then 1.36 else jump * 1.12
		for s = -1, 1, 2 do
			local flap = 0.052 + 0.087 * cos(t * 3.369) + amplitude * (0.74 + 0.602 * sin(t * 22))
			rig.wings[s]:PivotTo(body * CF(0.379 * s, 0.13, 0) * rotate(0, 0, s * flap))
		end
	end
	blink(rig, not still and t % 3.92 > 3.758)
end

local function release(rig)
	if not rig then
		return
	end
	if rig.phone and not rig.phone.Parent then
		rig.phone:Destroy()
	end
	rig.model:Destroy()
end

function Cast.new(parent)
	local folder = Instance.new("Folder")
	folder.Name = "Neighbors"
	folder.Parent = parent
	return setmetatable({
		folder = folder,
		clock = 0,
		accrued = 0,
		staff = {},
	}, Cast)
end

function Cast:update(state, anchors)
	if self.dead then
		return
	end
	self.anchors = anchors
	self.still = state.settings and state.settings.still
	local phase, job = state.phase, state.job
	local traveling = phase == "arriving" or phase == "returning"
	local returning = phase == "returning" or phase == "pickup"
	if job and (traveling or phase == "dropoff" or phase == "pickup") then
		local rig = self.guest
		if not rig or rig.ticket ~= job.id or rig.returning ~= returning or rig.exit then
			release(rig)
			rig = visitor(job, returning, if traveling then state.travel else 0)
			rig.bug = job.bug
			rig.model.Parent = self.folder
			self.guest = rig
		end
		if not traveling then
			rig.elapsed = math.max(rig.elapsed, rig.travel)
		end
	elseif self.guest and not self.guest.exit then
		self.guest.exit = 0
	end

	for slot, key in ipairs({ "clerk", "tech" }) do
		local hired = state.owned[key] and not state.atHome
		if hired and not self.staff[slot] then
			local rig = Art.person(8 + slot)
			Art.equipment(rig, slot == 1)
			rig.model.Parent = self.folder
			self.staff[slot] = rig
		elseif not hired and self.staff[slot] then
			release(self.staff[slot])
			self.staff[slot] = nil
		end
	end
	if self.pet and self.pet.id ~= state.pet then
		release(self.pet)
		self.pet = nil
	end
	if state.pet and not self.pet then
		self.pet = Art.pet(state.pet)
		self.pet.model.Parent = self.folder
	end

	self.dirty = true
	self:step(0)
end

function Cast:step(dt, zone)
	if not self.anchors or self.dead then
		return
	end
	self.clock += dt
	local guest = self.guest
	if guest and (self.dirty or not self.still or guest.exit or guest.elapsed < guest.travel + 0.442) then
		if not animateVisitor(self.guest, self.anchors.path, dt, self.still) then
			release(self.guest)
			self.guest = nil
		end
	end
	-- Only the foreground visitor needs to follow the render frame. Keep background
	-- motion on a regular animation cadence even on high-refresh screens.
	self.accrued += dt
	if not self.dirty and (self.still or self.accrued < 1 / 30) then
		return
	end
	self.dirty = false
	self.accrued %= 1 / 30
	for slot, rig in self.staff do
		if not zone or (slot == 1 and zone == "retail") or (slot == 2 and zone == "labRoom") then
			animateStaff(rig, self.anchors.staff[slot], self.clock, self.still)
		end
	end
	if self.pet and (not zone or zone == "home" or zone == "studio") then
		animatePet(self.pet, face(self.anchors.pet), self.clock, self.still, false)
	end
end

function Cast:destroy()
	if self.dead then
		return
	end
	self.dead = true
	release(self.guest)
	self.folder:Destroy()
	self.guest, self.pet = nil, nil
	table.clear(self.staff)
end

local function frame(parent, lookAt, distance, fov)
	if not parent:IsA("ViewportFrame") then
		return
	end
	local camera = Instance.new("Camera")
	camera.Name = "PortraitCamera"
	camera.FieldOfView = fov
	camera.CFrame = CFrame.lookAt(lookAt + V(0.385, 0.459, distance), lookAt)
	camera.Parent = parent
	parent.Ambient = Color3.fromRGB(192, 185, 191)
	parent.LightDirection = V(0.58, -0.67, -0.818)
	parent.LightColor = Color3.fromRGB(255, 244, 219)
	parent.CurrentCamera = camera
end

function Cast.portrait(parent, index)
	local rig = Art.person(index, true)
	rig.body:PivotTo(CF(0, -1.575, 0))
	rig.head:PivotTo(rotate(-0.043, -0.11, 0.039))
	rig.model.Parent = parent
	frame(parent, V(0, 0.061, 0), 5.787, 28.4)
	return rig.model
end

function Cast.companion(parent, id)
	local rig = Art.pet(id)
	animatePet(rig, rotate(0, -0.168, 0), 0, true, false)
	rig.model.Parent = parent
	frame(parent, V(0, 0.885, 0), 4.746, 24.7)
	return rig.model
end

-- A self-contained collectible reveal. Closing the view, destroying the frame, or calling
-- the returned function releases the render callback. The final pet remains as a portrait.
function Cast.hatch(parent, id, onReveal, still)
	local stage = Instance.new("Model")
	stage.Name = "Hatching"
	stage.Parent = parent
	local egg = Art.egg(stage)
	local pet = Art.pet(id)
	frame(parent, V(0, 1.014, 0), 5.298, 27.4)
	local event
	local elapsed = 0
	local revealed, done = false, false
	local function stop()
		if done then
			return
		end
		done = true
		if event then
			event:Disconnect()
		end
		if not revealed then
			pet.model:Destroy()
		end
		stage:Destroy()
	end
	local function render(dt)
		if done then
			return
		end
		if stage.Parent ~= parent or not parent:IsDescendantOf(game) then
			stop()
			return
		end
		elapsed += dt
		if elapsed < 1.012 and not still then
			local rock = sin(elapsed * 19.024) * (0.084 + elapsed ^ 2 * 0.218)
			local y = 0.932
				+ 0.096 * math.abs(sin(elapsed * 9.512))
				- 0.134 * beat(elapsed, 0.798, 1.013, 0.113)
			egg.model:PivotTo(CF(0, y, 0) * rotate(0, 0.087 * cos(elapsed * 17), rock))
			for i, piece in egg.cracks do
				if elapsed >= 0.35 + 0.069 * i then
					piece.Transparency = 0
				end
			end
			return
		end
		local age = if still then 1.342 else elapsed - 1.012
		if not revealed then
			revealed = true
			egg.model:Destroy()
			pet.model.Parent = parent
			if onReveal then
				task.defer(onReveal, id)
			end
		end
		local hop = sin(pi * math.min(1, age / 0.635))
		local rebound = sin(pi * math.clamp((age - 0.635) / 0.307, 0, 1))
		local base = CF(0, 0.031 + 0.406 * hop + 0.099 * rebound, 0)
			* rotate(0, 0.488 * sin(age * 6) * math.exp(-2.474 * age) - 0.094, -0.084 * hop)
		animatePet(pet, base, age, still, age < 0.916)
		for i, piece in egg.pieces do
			local theta = 2.39996 * i
			local r = 0.426 + age * (1.609 + (i % 4) * 0.632)
			local pos = V(
				cos(theta) * r,
				0.853 + sin(theta) * r + age * (1.24 + i % 3) - 4.11 * age ^ 2,
				sin(theta * 4) * 0.3
			)
			piece.CFrame = CF(pos) * rotate(age * 7, theta + age * 6, theta + age * 4)
			piece.Transparency = ease((age - 0.209 - (i % 3) * 0.087) / 0.568)
		end
		if age > 1.31 then
			stop()
		end
	end
	event = RunService.PreRender:Connect(render)
	return stop
end

return Cast
