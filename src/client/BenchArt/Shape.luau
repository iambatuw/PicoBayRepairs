-- The model authoring plane is XZ. Larger Z moves down the work mat.
-- Small inlays never take part in raycasts, collisions or shadow mapping.
local Shape = {}
local cf, rot, vec = CFrame.new, CFrame.Angles, Vector3.new
local vertical = rot(0, 0, math.pi / 2)
local printFace = CFrame.fromMatrix(Vector3.zero, -Vector3.xAxis, -Vector3.zAxis, -Vector3.yAxis)
local sin, cos = math.sin, math.cos
local palette = {}

function Shape.ink(value)
	if type(value) ~= "string" then
		return value
	end
	local c = palette[value]
	if not c then
		c = Color3.fromHex(value)
		palette[value] = c
	end
	return c
end

function Shape.model(parent, name, pivot)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = pivot or CFrame.identity
	m.Parent = parent
	return m
end

function Shape.part(parent, name, frame, size, color, material, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = size.Y > 0.075 and math.max(size.X, size.Z) > 0.42
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = frame
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = Shape.ink(color)
	p.Parent = parent
	return p
end

function Shape.box(parent, name, x, y, z, sx, sy, sz, color, material)
	return Shape.part(parent, name, cf(x, y, z), vec(sx, sy, sz), color, material)
end

function Shape.disc(parent, name, x, y, z, diameter, height, color, material)
	local p = Shape.part(
		parent,
		name,
		cf(x, y, z) * vertical,
		vec(height, diameter, diameter),
		color,
		material,
		Enum.PartType.Cylinder
	)
	p.CastShadow = height > 0.075 and diameter > 0.42
	return p
end

function Shape.rounded(parent, name, x, y, z, w, h, d, radius, color, material)
	local xEdge, zEdge = w / 2 - radius, d / 2 - radius
	local face
	if xEdge > 0.001 then
		face = Shape.box(parent, name, x, y, z, xEdge * 2, h, d, color, material)
	end
	if zEdge > 0.001 then
		if face then
			for side = -1, 1, 2 do
				Shape.box(
					parent,
					name,
					x + side * (xEdge + radius / 2),
					y,
					z,
					radius,
					h,
					zEdge * 2,
					color,
					material
				)
			end
		else
			face = Shape.box(parent, name, x, y, z, w, h, zEdge * 2, color, material)
		end
	end
	for ix = -1, if xEdge > 0.001 then 1 else -1, 2 do
		for iz = -1, if zEdge > 0.001 then 1 else -1, 2 do
			local corner =
				Shape.disc(parent, name, x + ix * xEdge, y, z + iz * zEdge, 2 * radius, h, color, material)
			face = face or corner
		end
	end
	return face
end

-- Part cylinders point along their local X axis.
function Shape.between(a, b)
	local axis = (b - a).Unit
	local guide = if math.abs(axis.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
	local back = axis:Cross(guide).Unit
	return CFrame.fromMatrix((a + b) * 0.5, axis, back:Cross(axis), back)
end

function Shape.rod(parent, name, a, b, diameter, color, material)
	local p = Shape.part(
		parent,
		name,
		Shape.between(a, b),
		vec((a - b).Magnitude, diameter, diameter),
		color,
		material,
		Enum.PartType.Cylinder
	)
	p.CastShadow = diameter > 0.08
	return p
end

function Shape.line(parent, name, a, b, width, height, color, material)
	return Shape.part(parent, name, Shape.between(a, b), vec((a - b).Magnitude, height, width), color, material)
end

function Shape.arc(parent, name, x, y, z, radius, from, to, count, width, color, material)
	local function position(i)
		local t = from + (to - from) * i / count
		return vec(x + radius * cos(t), y, z + radius * sin(t))
	end
	local previous = position(0)
	for i = 1, count do
		local nextPoint = position(i)
		Shape.rod(parent, name, previous, nextPoint, width, color, material)
		previous = nextPoint
	end
end

function Shape.surface(parent, name, frame, w, h, resolution, light)
	local plate = Shape.part(parent, name, frame * printFace, vec(w, h, 0.005), "FFFFFF")
	plate.CastShadow = false
	plate.Transparency = 1
	local ui = Instance.new("SurfaceGui")
	ui.Name = name
	ui.Face = Enum.NormalId.Front
	ui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	ui.CanvasSize = resolution
	ui.MaxDistance = 125
	ui.Active = false
	ui.LightInfluence = light or 0
	ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ui.Parent = plate
	return ui
end

function Shape.stamp(parent, name, frame, w, h, text, color, font)
	local ui = Shape.surface(parent, name, frame, w, h, Vector2.new(math.round(60 * w / h), 60), 0.72)
	local label = Instance.new("TextLabel")
	label.Name = "Ink"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.Font = font or Enum.Font.GothamBold
	label.TextColor3 = Shape.ink(color)
	label.TextScaled = true
	label.Parent = ui
	return label
end

return Shape
