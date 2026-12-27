-- Local chart of the four destinations. All offsets and pins are authored in island.py.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sculpt = require(script.Parent.Sculpt)

local Island = {}
Island.__index = Island

local V = Vector3.new
local sin, cos = math.sin, math.cos
local moving =
	{ Swell = true, Trawler = true, Sailboat = true, Cloud = true, Glint = true, Lens = true, Gull = true }

function Island.new(parent)
	local model = ReplicatedStorage:WaitForChild("BayArt"):WaitForChild("Island"):Clone()
	local self = setmetatable({
		model = model,
		pins = {},
		motion = {},
		time = 0,
		nextTick = 0,
	}, Island)
	for _, key in { "home", "shop", "supplies", "resale" } do
		self.pins[key] = model[key].Position
	end
	for _, item in model:GetChildren() do
		if moving[item.Name] then
			table.insert(self.motion, {
				item = item,
				rest = item:GetPivot(),
				name = item.Name,
				direction = if item.Name == "Swell" then item.Crest.CFrame.ZVector else nil,
			})
		end
	end
	Sculpt.trees(model)
	model.Parent = parent
	return self
end

function Island:view(aspect)
	local aim = V(640, 4, 0)
	local eye = aim + V(8, 52, 69)
	local fov =
		math.deg(2 * math.atan(math.tan(math.rad(15)) * math.max(1, 1.55 / math.max(0.4, aspect or 16 / 9))))
	return CFrame.lookAt(eye, aim), math.min(fov, 82)
end

function Island:anchors()
	return self.pins
end

function Island:step(dt, still)
	if still or not self.model.Parent then
		return
	end
	self.time += dt
	local t = self.time
	if t < self.nextTick then
		return
	end
	self.nextTick = t + 1 / 30
	for i, entry in self.motion do
		local phase = i * 2.4
		local pose = entry.rest
		if entry.direction then
			-- Each crest travels shoreward, then dips under the surface on its return.
			local cycle = t * (1.17 + i % 3 * 0.09) + phase
			pose += entry.direction * (0.83 * sin(cycle)) + V(0, 0.18 * cos(cycle) - 0.12, 0)
		elseif entry.name == "Cloud" then
			pose += V(2.1 * sin(t * 0.21 + phase), 0.19 * sin(t * 0.45 + phase), 0)
		elseif entry.name == "Gull" then
			pose += V(3.2 * sin(t * 0.53 + phase), 0.4 * sin(t * 1.38 + phase), 1.6 * cos(t * 0.53 + phase))
		elseif entry.name == "Lens" then
			pose += V(1.8 * sin(t * 1.75), 0, 1.8 * (cos(t * 1.75) - 1))
		elseif entry.name == "Glint" then
			pose += V(0.83 * sin(t * 0.95 + phase), 0.2 * sin(t * 2.3 + phase), 0)
		else
			local wave = sin(t * 1.4 + phase)
			pose *= CFrame.new(0.1 * wave, 0.11 * sin(t * 1.9 + phase), 0) * CFrame.Angles(
				0.036 * wave,
				0,
				0.023 * wave
			)
		end
		entry.item:PivotTo(pose)
	end
end

function Island:destroy()
	self.model:Destroy()
	table.clear(self.motion)
end

return Island
