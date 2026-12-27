-- Target geometry and hit positions share the same source. The client can
-- project the short axis as a finger tolerance without guessing rim width.
local B = require(script.Parent.Shape)
local Phone = require(script.Parent.Phone)
local cf, v = CFrame.new, Vector3.new
local Targets = {}
local function edge(i)
	if i <= 3 then
		return (i - 2) * 1.305, -4.316, "x", 1.237
	end
	if i <= 8 then
		return 2.108, (i - 6) * 1.656, "z", 1.579
	end
	if i <= 11 then
		return (10 - i) * 1.305, 4.316, "x", 1.237
	end
	return -2.108, (14 - i) * 1.656, "z", 1.579
end

local function add(list, id, origin, x, y, z, radius, axis, length)
	table.insert(
		list,
		{ id = id, position = origin + v(x, y, z), radius = radius, axis = axis, length = length }
	)
end

function Targets.list(step, job, origin)
	local list = {}
	if not step then
		return list
	end
	local layout = Phone.layout(job)
	for i, id in step.ids do
		local kind = step.kind
		if kind == "heat" or kind == "seal" then
			local x, z, axis, length = edge(i)
			add(
				list,
				id,
				origin,
				x,
				if kind == "heat" then (if layout.rear then 0.239 else 0.037) else -0.053,
				z,
				0.396,
				axis,
				length
			)
		elseif kind == "screw" or kind == "unscrew" then
			local p = layout.screws[i]
			add(list, id, origin, p[1], 0.086, p[2], 0.31)
		elseif kind == "solder" or kind == "desolder" then
			local p = layout.pads[job.fault][i]
			add(list, id, origin, p[1], -0.024, p[2], 0.294)
		elseif kind == "plug" or kind == "unplug" then
			local tilt = if kind == "plug" then Phone.lidOpen else CFrame.identity
			local p = (Phone.lidPivot(id, layout) * tilt * Phone.lidTip).Position
			add(list, id, origin, p.X, p.Y, p.Z, 0.434)
		elseif kind == "peel" then
			local p = layout.tabs[i]
			add(list, id, origin, p[1], -0.038, p[2], 0.456)
		elseif kind == "test" then
			add(list, id, origin, (i - 2) * 1.2, 0.003, 1.45, 0.458)
		elseif kind == "lift" or kind == "close" then
			add(list, id, origin, 0, if layout.rear then 0.2 else 0, 0, 0.914)
		elseif step.part == "shield" then
			add(list, id, origin, -0.18, 0.069, 2.35, 0.64)
		else
			local p = layout.slots[step.part]
			add(list, id, origin, p[1], -0.059, p[2], p[3])
		end
	end
	return list
end

function Targets.build(parent)
	local rim = {}
	for i = 1, 16 do
		local x, z, axis, length = edge(i)
		local width = if axis == "x" then length else 0.158
		local depth = if axis == "z" then length else 0.158
		local strip = B.box(parent, "Seal " .. i, x, 0.017, z, width, 0.049, depth, "FF642E")
		local pin = B.disc(parent, "Marker " .. i, x, 0.047, z, 0.082, 0.021, "FFF3B7")
		rim[i] = { strip = strip, pin = pin }
	end
	return rim
end

local idle, seal, hot, done = B.ink("FF642E"), B.ink("F69F39"), B.ink("FFF3AF"), B.ink("2DECA8")
function Targets.paint(rim, kind, progress, rear)
	local heating = kind == "heat" or kind == "lift"
	local reseal = kind == "seal" or kind == "close"
	local visible = heating or reseal
	local all = kind == "lift" or kind == "close"
	for i, row in rim do
		local n = if all then 1 else math.clamp(progress["h" .. i] or 0, 0, 1)
		local base = if heating then idle else seal
		row.next = if n >= 1 then done else base:Lerp(hot, n)
		row.strip.Transparency = if visible then 0 else 1
		row.pin.Transparency = if visible and n < 1 then 0 else 1
		row.strip.Material = if n > 0 and n < 1 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		local y = if heating then (if rear then 0.234 else 0.017) else -0.074
		if row.height ~= y then
			local pos = row.strip.CFrame.Position
			row.strip.CFrame = cf(pos.X, y, pos.Z)
			local top = row.pin.CFrame.Position
			row.pin.CFrame = cf(top.X, y + 0.031, top.Z) * CFrame.Angles(0, 0, math.pi / 2)
			row.height = y
		end
	end
end

-- A recessed slot remains legible when its part is absent. Four small
-- register marks sit below the replacement, fading as it is lowered.
local bounds = {
	camera = { 1.675, 2.106 },
	battery = { 2.91, 4.036 },
	frame = { 4.572, 9.044 },
	board = { 2.298, 1.237 },
	notch = { 2.247, 0.982 },
	speaker = { 1.205, 1.187 },
	button = { 0.737, 2.286 },
	port = { 1.667, 1.197 },
	display = { 4.26, 8.734 },
}
function Targets.outline(parent)
	local corners = {}
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do
			local arm = B.box(parent, "Slot corner", 0, 0, 0, 0.234, 0.031, 0.051, "7FE1C7")
			local foot = B.box(parent, "Slot corner", 0, 0, 0, 0.051, 0.031, 0.234, "7FE1C7")
			table.insert(corners, { a = a, b = b, arm = arm, foot = foot })
		end
	end
	return corners
end

function Targets.place(corners, step, progress, origin, layout)
	local fitting = step and step.kind == "install" and step.part ~= "shield"
	local alpha = if fitting then math.min((progress[step.part] or 0) * 1.5, 1) else 1
	for _, c in corners do
		c.arm.Transparency = alpha
		c.foot.Transparency = alpha
		if alpha < 1 then
			local target = layout.slots[step.part]
			local extent = if step.part == "notch"
				then { layout.sensorWidth + 0.07, layout.sensorHeight + 0.07 }
				elseif step.part == "camera" and layout.rear then {
					layout.cageWidth + 0.07,
					layout.cageHeight + 0.07,
				}
				elseif step.part == "camera" then {
					1.6 * layout.optics + 0.07,
					2.01 * layout.optics + 0.07,
				}
				elseif step.part == "board" then { 1.14, 1.12 }
				elseif step.part == "battery" and layout.rear then { 3.47, 3.83 }
				else bounds[step.part]
			local x = target[1] + extent[1] * c.a / 2
			local z = target[2] + extent[2] * c.b / 2
			local y = if step.part == "frame" then -0.757 else 0.012
			c.arm.CFrame = cf(origin + v(x - 0.094 * c.a, y, z))
			c.foot.CFrame = cf(origin + v(x, y, z - 0.094 * c.b))
		end
	end
end

function Targets.animate(rim, dt)
	local blend = 1 - math.exp(-dt * 18)
	for _, row in rim do
		if row.current ~= row.next then
			local current = row.current or row.next
			local result = current:Lerp(row.next, blend)
			if
				math.abs(result.R - row.next.R)
					+ math.abs(result.G - row.next.G)
					+ math.abs(result.B - row.next.B)
				< 0.007
			then
				result = row.next
			end
			row.current = result
			row.strip.Color = result
		end
	end
end

return Targets
