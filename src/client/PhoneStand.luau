local RunService = game:GetService("RunService")
local Devices = require(game:GetService("ReplicatedStorage").Shared.Devices)
local B = require(script.Parent.BenchArt.Shape)
local Phone = require(script.Parent.BenchArt.Phone)
local Display = require(script.Parent.BenchArt.Display)
local Paper = require(script.Parent.Paper)
local PhoneStand = {}

local function handset(parent, job)
	local device = Devices.identify(job)
	local enamel = B.ink(job.color or "FA8261")
	local shine = enamel:Lerp(B.ink("FFF6E5"), 0.49)
	local shade = enamel:Lerp(B.ink("172840"), 0.54)
	local radius = device.radius
	local m = B.model(parent, device.title)
	B.rounded(m, "Glass edge", 0, -0.24, 0, 4.42, 0.13, 8.92, radius, "132236")
	B.rounded(m, "Brushed rail", 0, 0, 0, 4.5, 0.42, 9, radius, shade, Enum.Material.Metal)
	B.rounded(m, "Chamfer", 0, 0.205, 0, 4.48, 0.062, 8.98, radius, shine, Enum.Material.Metal)
	B.rounded(m, "Enamel", 0, 0.248, 0, 4.37, 0.065, 8.87, radius - 0.045, enamel)
	for _, side in { -1, 1 } do
		for _, z in { -3.36, 3.36 } do
			B.box(m, "Antenna", side * 2.245, 0, z, 0.025, 0.416, 0.094, shine)
		end
	end
	-- Reverse the left and right keys when viewed from behind.
	local keys = B.model(m, "Side controls")
	Phone.keys(keys, device, 0, shine)
	keys:PivotTo(CFrame.Angles(0, 0, math.pi))
	local stack = device.cluster == "stack" or device.cluster == "rings"
	local cover = device.cover
		or {
			x = if stack then -1.03 else -0.85,
			z = if stack then -2.55 else -2.82,
			scale = if stack then 1.65 else 1.38,
		}
	Phone.optics(m, device, cover.x, 0.275, cover.z, cover.scale, enamel, cover.extension)

	-- The shop's enamel sun and breaking wave in the lower corner.
	B.disc(m, "Sun", 0.99, 0.29, 2.91, 0.83, 0.022, "FFE097")
	for i, width in { 1.46, 1.09, 0.74 } do
		B.rounded(
			m,
			"Foam",
			0.99 - 0.12 * (i % 2),
			0.309,
			2.9 + i * 0.16,
			width,
			0.025,
			0.117,
			0.058,
			if i == 1 then "F9FFEE" else shine
		)
	end
end

-- A ViewportFrame does not draw the glass SurfaceGui. Use the same artwork
-- at its native 400 x 850 resolution inside a 450 x 900 case.
function PhoneStand.front(parent, job, width, height)
	local device = Devices.identify(job)
	local enamel = B.ink(job.color or device.color)
	local metal = enamel:Lerp(Paper.c.dark, 0.47)
	local radius = math.max(44, 100 * device.radius)
	local frame = Paper.frame
	local phone = frame(parent, "Front", width / 2, height / 2, 450, 900)
	phone.AnchorPoint = Vector2.new(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = math.min((width - 20) / 490, (height - 18) / 900)
	scale.Parent = phone
	local right = Phone.layout(job).rail == 1
	local keyX = if device.raisedKeys then 451 else 443
	if not right then
		keyX = 450 - keyX - 19
	end
	if device.raisedKeys then
		frame(phone, "Key shelf", if right then 434 else -10, 145, 26, 486, B.ink(device.rim), 13)
	end
	frame(phone, "Power", keyX, 510, 19, 108, metal, 9)
	if device.layout == 1 or device.layout == 5 then
		frame(phone, "Mute", -10, 127, 18, 38, metal, 8)
		frame(phone, "Volume up", -10, 190, 18, 86, metal, 9)
		frame(phone, "Volume down", -10, 295, 18, 86, metal, 9)
	else
		local length = if device.layout == 3 then 196 else 158
		frame(phone, "Volume", keyX, 289 - length / 2, 19, length, metal, 9)
		frame(phone, "Divider", keyX, 286, 19, 6, B.ink(device.rim), 2)
	end
	frame(phone, "Rail", 0, 0, 450, 900, metal, radius)
	frame(phone, "Finish", 3, 3, 444, 894, enamel, radius - 3)
	frame(phone, "Chamfer", 8, 8, 434, 884, B.ink(device.rim), radius - 8)
	frame(phone, "Glass", 11, 11, 428, 878, B.ink("09192E"), radius - 11)
	frame(phone, "Earpiece", 188, 16, 74, 5, B.ink("415568"), 3)
	local panel = frame(phone, "Wallpaper", 25, 25, 400, 850)
	panel.ClipsDescendants = true
	Display.preview(panel, job)
end

-- Build before attaching to the viewport, so no covered parts flash onscreen.
local function interior(world, job, covered)
	local phone = Phone.build(world, job)
	phone.screen:Destroy()
	if phone.back then
		phone.back:Destroy()
	end
	if not covered then
		phone.shield:Destroy()
		for _, screw in phone.screws do
			screw:Destroy()
		end
	end
	for _, tab in phone.tabs do
		tab:Destroy()
	end
	for _, part in phone.parts.frame:GetChildren() do
		if part.Name == "Edge shade" or part.Name == "Contact shade" then
			part:Destroy()
		end
	end
end

-- The market and counter only pay for the lightweight back view.
function PhoneStand.mount(viewport, job, inside)
	local old = viewport:FindFirstChild("Phone preview")
	if old then
		old:Destroy()
	end
	local camera = Instance.new("Camera")
	camera.Name = "Phone preview"
	camera.FieldOfView = 28
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	viewport.Ambient = B.ink("C4C8D6")
	viewport.LightColor = B.ink("FFF2D9")
	viewport.LightDirection = Vector3.new(0.64, -0.82, 0.45)
	local world = Instance.new("WorldModel")
	if inside then
		interior(world, job, inside == "Coil")
		camera.CFrame =
			CFrame.fromMatrix(Vector3.new(0, 19.25, 0), Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis)
		world.Parent = viewport
		camera.Destroying:Connect(function()
			world:Destroy()
		end)
		return camera
	end
	handset(world, job)
	world.Parent = viewport
	local t, elapsed = 0, 0
	local function pose()
		local size = viewport.AbsoluteSize
		local distance = math.max(22.4, 14.5 * size.Y / math.max(1, size.X))
		local direction = Vector3.new(-0.4 + 0.24 * math.sin(t * 1.08), 1, 0.21 + 0.084 * math.cos(t)).Unit
		local center = Vector3.new(0, 0, 0.13 * math.sin(t * 1.73))
		camera.CFrame = CFrame.lookAt(center + direction * distance, center, -Vector3.zAxis)
			* CFrame.Angles(0, 0, 0.16)
	end
	pose()
	local connection
	if viewport:GetAttribute("Still") then
		connection = viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(pose)
	else
		connection = RunService.RenderStepped:Connect(function(dt)
			elapsed += dt
			if elapsed >= 1 / 30 and viewport.Visible then
				t += elapsed
				elapsed = 0
				pose()
			end
		end)
	end
	camera.Destroying:Connect(function()
		connection:Disconnect()
		world:Destroy()
	end)
	return camera
end

return PhoneStand
