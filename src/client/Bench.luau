-- Public interface to the macro set. A client's scene has no physics or
-- remotes. The repair ticket remains the sole authority for visible changes.
local Art = script.Parent.BenchArt
local Sequence = require(Art.Sequence)
local Targets = require(Art.Targets)
local Tools = require(Art.Tools)
local Bench = {}
Bench.__index = Bench

local origin = Vector3.new(0, 0, 1500)
local verticalFov = 25
local panelHeight = 9

function Bench.new(parent)
	return setmetatable({ parent = parent, points = {}, down = false }, Bench)
end

function Bench:view(aspect, centerX, centerY, heightFraction)
	local span = panelHeight / math.max(0.08, heightFraction or 0.708)
	local pos = origin
		+ Vector3.new(
			(0.5 - (centerX or 0.5)) * span * aspect,
			span / (2 * math.tan(math.rad(verticalFov) / 2)),
			(0.5 - (centerY or 0.5)) * span
		)
	return CFrame.fromMatrix(pos, Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis), verticalFov
end

function Bench:update(state)
	local job = state.job
	if not job then
		self:destroy()
		return
	end
	local key = tostring(job.id or 0) .. "/" .. job.fault .. "/" .. tostring(job.customer)
	if key ~= self.job then
		self:destroy()
		self.job = key
		self.scene = Sequence.new(self.parent, job, origin)
	end
	local step = state.step
	local code = step and (step.kind .. "/" .. step.part) or "fixed"
	local owned = state.owned or {}
	local active = code .. tostring(owned.heat) .. tostring(owned.iron) .. tostring(owned.driver)
	if self.active ~= active then
		self.active = active
		self.down = false
		if self.tool then
			self.tool:destroy()
		end
		self.tool = if step then Tools.new(self.parent, step, owned) else nil
		self.points = Targets.list(step, job, origin)
		if self.tool then
			self.tool:step(0, self.aim, false)
		end
	end
	self.scene:update(state)
end

function Bench:step(dt)
	if self.scene then
		self.scene:motion(dt)
	end
	if self.tool then
		local contact, orientation, spin, slotted = self.aim, nil, nil, nil
		if self.down then
			contact, orientation, spin, slotted = self.scene:grasp(self.aim)
		end
		self.tool:step(dt, contact, self.down, orientation, spin, slotted)
	end
end

function Bench:point(worldPoint, isDown)
	self.aim = worldPoint
	self.down = isDown and worldPoint ~= nil
end

function Bench:targets()
	return self.points
end

function Bench:destroy()
	if self.tool then
		self.tool:destroy()
	end
	if self.scene then
		self.scene:destroy()
	end
	self.aim, self.tool, self.scene, self.active, self.job = nil, nil, nil, nil, nil
	self.points = {}
	self.down = false
end

return Bench
