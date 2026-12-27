-- The static sets are ordinary Roblox models, authored in art/bay.
-- Only visible, moving set pieces receive local transforms at runtime.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bay = {}
Bay.__index = Bay

local V, CF = Vector3.new, CFrame.new
local sin, rad = math.sin, math.rad
local function forward(x, y, z, yaw)
	return CF(x, y, z) * CFrame.Angles(0, math.pi + rad(yaw or 0), 0)
end

local function clone(name, parent)
	local copy = ReplicatedStorage:WaitForChild("BayArt"):WaitForChild(name):Clone()
	copy.Parent = parent
	return copy
end

local function move(self, dt)
	if self.paused or self.reduced or not self.model.Parent then
		return
	end
	self.time += dt
	if self.time < self.nextTick then
		return
	end
	local t = self.time
	self.nextTick = t + 1 / 30
	for i, item in self.tide do
		local wave = sin(t * 1.37 + i * 2.79)
		if item.glint then
			item.part:PivotTo(item.rest + V(wave * 0.84, 0.184 * wave, 0))
		else
			local bob = sin(t * 1.7 + i)
			item.part:PivotTo(
				item.rest
					* CFrame.new(0.125 * wave, 0.13 * bob, 0)
					* CFrame.Angles(wave * 0.018, 0, bob * 0.017)
			)
		end
	end
	if self.bell then
		local angle = (0.039 + 0.041 * sin(t * 0.623)) * sin(t * 2.385)
		self.bell:PivotTo(self.hook * CFrame.Angles(0, angle * 4, angle) * CF(0, -0.57, 0))
	end
end

function Bay.new(parent)
	local self = setmetatable({}, Bay)
	self.model = Instance.new("Model")
	self.model.Name = "Pico Bay"
	self.model.Parent = parent
	self.tide = {}
	self.time, self.nextTick = 0, 0
	self.additions = {}
	local harbor = clone("Harbor", self.model)
	for _, part in harbor:GetChildren() do
		if part.Name == "Trawler" or part.Name == "Sailboat" or part.Name == "Glint" then
			table.insert(self.tide, { part = part, rest = part:GetPivot(), glint = part.Name == "Glint" })
		end
	end
	self:update({ owned = {} })
	self.connection = RunService.Heartbeat:Connect(function(dt)
		move(self, dt)
	end)
	return self
end

function Bay:update(state)
	local owned = state.owned or {}
	local shop = owned.shop == true and not state.atHome
	if self.shop ~= shop then
		self.shop = shop
		if self.room then
			self.room:Destroy()
			table.clear(self.additions)
		end
		self.room = clone(if shop then "Shop" else "Home", self.model)
		self.bell = self.room:FindFirstChild("Breeze", true)
		if self.bell then
			self.hook = self.bell:GetPivot() * CF(0, 0.57, 0)
		end
	end
	for key, name in { shelves = "Shelves", lights = "Lights", clerk = "Clerk", tech = "Tech" } do
		if shop and owned[key] then
			if not self.additions[key] then
				self.additions[key] = clone(name, self.room)
			end
		elseif self.additions[key] then
			self.additions[key]:Destroy()
			self.additions[key] = nil
		end
	end
end

function Bay:anchors()
	return {
		path = { V(22, 0, -7.8), V(7.4, 0, -7.8), V(5.9, 0, -6.3), V(5.9, 0, 1.8) },
		staff = { forward(9.65, 0.7, -0.94, -9), forward(-8.76, 0.7, -0.94) },
		pet = if self.shop then forward(-2.98, 0.07, 4.45, 12) else forward(-3.55, 0.07, 4.1, 12),
		computer = if self.shop then V(-4.73, 4.279, -0.987) else V(-5.68, 4.377, -1.034),
		bench = if self.shop then V(0.012, 2.815, 2.174) else V(-0.013, 2.964, -0.079),
		door = V(5.9, 3.07, 1.8),
	}
end

function Bay:view(name, aspect)
	local a = math.clamp(aspect or 16 / 9, 0.37, 3.6)
	local p = math.clamp((1.4 - a) / 0.73, 0, 1)
	if name == "opening" then
		local eye = V(3.6 - 2.8 * p, 6.8, 16)
		local look = V(1.8 - 1.25 * p, 3.8, 0)
		return CFrame.lookAt(eye, look), math.clamp(math.deg(2 * math.atan(0.33 / a)), 41, 79)
	elseif name == "door" then
		local eye = V(8 - 1.9 * p, 5.4, 14)
		local look = V(7.75 - 1.85 * p, 2.6 - 1.15 * p, 1.8)
		return CFrame.lookAt(eye, look), 37 + 12 * p
	elseif name == "computer" then
		local at = self:anchors().computer
		return CFrame.lookAt(at + V(1.02, 1.243, 6.9), at), 37 + 26 * p
	end
	-- Frame the room vertically on narrow devices. Do not crop either
	-- interaction when the phone rotates or the Studio viewport is resized.
	local narrow = math.clamp((0.46 - a) / 0.09, 0, 1)
	if self.shop then
		-- The pickup and parts desks flank the central workbench.
		local eye = V(4.85 - 3.45 * p, 9.85 + 6.35 * p + 3.1 * narrow, 20.2 + 1.2 * p + 3.9 * narrow)
		local look = V(0.27 - 0.38 * p, 3.6 - 0.8 * p, 0.25 - 0.5 * p)
		local fov = math.clamp(math.deg(2 * math.atan(0.595 / a)), 37.6, 79)
		return CFrame.lookAt(eye, look), fov
	end
	local eye = V(5.4 - 4 * p, 9.8 + 6.4 * p + 3.1 * narrow, 19.2 + 2.2 * p + 3.9 * narrow)
	local look = V(-0.15 + 0.04 * p, 3.6 - 0.8 * p, 0.25 - 0.5 * p)
	local fov = math.clamp(math.deg(2 * math.atan(0.39 / a)), 36, 79)
	return CFrame.lookAt(eye, look), fov
end

function Bay:destroy()
	self.connection:Disconnect()
	self.model:Destroy()
	table.clear(self.additions)
	table.clear(self.tide)
end

return Bay
