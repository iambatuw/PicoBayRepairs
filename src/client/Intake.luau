local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local D = Catalog.diagnostics
local Paper = require(script.Parent.Paper)
local PhoneStand = require(script.Parent.PhoneStand)
local c, f = Paper.c, Paper.f
local Intake = {}

local function meter(a, p, job)
	local body = a.frame(p, "Analyzer", 24, 139, 223, 290, c.honey, 24)
	a.outline(body, 3)
	a.frame(body, "Grip", 0, 0, 223, 276, c.gold, 24)
	for _, x in { 13, 202 } do
		for j = 1, 6 do
			a.frame(body, "Ridge", x, 119 + j * 13, 9, 5, c.rust, 2)
		end
	end
	local id = job.lastProbe
	local test = D.tests[id]
	local glass = a.frame(body, "LCD", 17, 19, 189, 89, c.mint, 10)
	a.outline(glass, 5)
	a.fit(a.center(glass, if test then test.tool else "PICO   /   D3", 6, 5, 177, 24, f.bold, 16, c.pine))
	a.fit(
		a.center(
			glass,
			if test then job.readings[id] .. " " .. test.unit else "– – –",
			6,
			25,
			177,
			50,
			f.mono,
			31,
			c.dark
		)
	)
	local ratio = if test then math.clamp(job.readings[id] / test.normal * 0.74, 0.06, 1) else 0
	local bar = a.frame(glass, "Signal", 10, 76, 0, 5, c.teal, 2)
	a:tween(bar, 0.36, { Size = UDim2.fromOffset(169 * ratio, 5) })
	for i = -4, 4 do
		local angle = math.rad(i * 28)
		a.frame(body, "Mark", 109 + math.sin(angle) * 57, 176 - math.cos(angle) * 57, 5, 10, c.ink, 2).Rotation = i
			* 28
	end
	local dial = a.frame(body, "Selector", 63, 133, 96, 96, c.ink, 48)
	a.frame(dial, "Knob", 9, 7, 78, 78, c.deep, 40)
	a.frame(dial, "Notch", 44, 3, 8, 29, c.paper, 4)
	dial.Rotation = -112
	a:tween(dial, 0.3, { Rotation = if id then ((table.find(job.probes, id) or 2) - 2) * 84 else -112 })
	for i, tint in { c.ink, c.red } do
		local x = if i == 1 then 46 else 145
		local socket = a.frame(body, "Socket", x, 233, 34, 34, tint, 17)
		a.outline(socket, 2)
		a.frame(socket, "Tip", 9, 7, 16, 16, c.paper, 8)
		a.frame(socket, "Lead", 12, 12, 10, 40, tint, 5)
	end
end

local function diagnose(ui, p, j)
	local a = ui.kit
	a.label(p, if j.shattered then "Find both faults" else "Find the fault", 24, 13, 410, 46, f.display, 33)
	a.fit(a.right(p, Catalog.devices.identify(j).title, 373, 17, 302, 42, f.title, 19, c.teal))
	local note = a.frame(p, "Symptom", 24, 70, 652, 53, c.mint, 13)
	a.fit(
		a.label(
			note,
			Catalog.customers[j.customer].name .. "   “" .. j.symptom .. "”",
			13,
			0,
			626,
			53,
			f.bold,
			19,
			c.deep
		)
	)
	meter(a, p, j)
	local ready = true
	for _, id in j.probes do
		if not j.readings[id] then
			ready = false
		end
	end
	for i, id in j.probes do
		local y = 139 + (i - 1) * 101
		local test = D.tests[id]
		local value = j.readings[id]
		local row = a.frame(p, "Probe" .. i, 267, y, 409, 88, if value then c.mint else c.cream, 13)
		a.outline(row, 1.5, if value then c.aqua else c.rule)
		a.label(row, test.tool, 14, 8, 212, 28, f.title, 21)
		a.label(row, "Target  " .. test.normal .. " " .. test.unit, 14, 38, 220, 20, f.body, 16, c.gray)
		a.label(
			row,
			if value then "Read    " .. value .. " " .. test.unit else "No reading",
			14,
			59,
			225,
			22,
			f.mono,
			16,
			c.deep
		)
		if j.found and j.found[id] then
			a.center(row, "Confirmed", 231, 18, 164, 52, f.title, 19, c.teal)
		elseif ready then
			a:button(row, "Choose" .. i, Catalog.faults[id].part, 231, 18, 164, 52, function()
				ui:send("diagnose", id)
			end, { size = 19 })
		elseif not value then
			a:button(row, "Probe" .. i, "Measure", 231, 18, 164, 52, function()
				ui:send("measure", id)
			end, { fill = c.lemon, size = 19 })
		else
			a.center(row, "Recorded", 231, 18, 164, 52, f.title, 19, c.teal)
		end
	end
	a.center(
		p,
		if j.shattered
			then (if ready
				then "Select both parts with readings outside their targets."
				else "Run all three tests to find the two faulty parts.")
			elseif ready then "Select the part whose reading differs from its target."
			else "Run all three tests, then choose the faulty part.",
		20,
		444,
		660,
		36,
		f.bold,
		19,
		c.deep
	)
end

local function supply(ui, p, j)
	local a = ui.kit
	local allowance = if j.warranty then 0 else D.allowance(j)
	local v = a.view(p, "Handset", 16, 13, 88, 105, c.mint)
	v:SetAttribute("Still", a.still == true)
	PhoneStand.mount(v, j)
	a.fit(
		a.label(p, if j.shattered then "Order both parts" else "Order a part", 121, 15, 535, 47, f.display, 33)
	)
	a.fit(
		a.label(
			p,
			Catalog.devices.identify(j).title
				.. "   /   "
				.. (if j.shattered then "Display + " else "")
				.. Catalog.faults[j.fault].part,
			121,
			66,
			535,
			30,
			f.title,
			21,
			c.teal
		)
	)
	a.dash(p, 24, 126, 652)
	a.label(
		p,
		if j.warranty
			then "Warranty covers one original replacement."
			else "Parts allowance  $" .. allowance .. "     /     Supplier cost comes out at pickup.",
		25,
		136,
		650,
		38,
		f.bold,
		19,
		c.deep
	)
	for i, key in D.grades do
		local grade = D.stock[key]
		local y = 182 + (i - 1) * 86
		local locked = j.warranty and i ~= 1
		local row = a.frame(p, "Bin" .. i, 24, y, 652, 76, if i == 1 then c.mint else c.cream, 13)
		a.frame(row, "Stripe", 12, 13, 7, 50, ({ c.teal, c.honey, c.coral })[i], 4)
		a.label(row, grade.name, 33, 7, 202, 34, f.title, 23)
		a.label(row, grade.risk .. "% return risk", 33, 39, 219, 28, f.body, 17, c.gray)
		if not j.warranty then
			a.label(row, "+$" .. grade.margin .. " profit", 269, 0, 175, 76, f.bold, 19, c.teal)
		end
		if not locked then
			a:button(
				row,
				"Order" .. i,
				if j.warranty then "Order free" else "Order  $" .. (allowance - grade.margin),
				453,
				12,
				185,
				52,
				function()
					ui:send("supply", key)
				end,
				{ primary = i == 1, arrow = true }
			)
		else
			a.center(row, "Not covered", 453, 12, 185, 52, f.bold, 18, c.gray)
		end
	end
	a.center(
		p,
		if j.wet
			then "Includes microscope cleaning   +$" .. D.cleanup
			else "Warranty returns require a free repair.",
		20,
		444,
		660,
		36,
		f.bold,
		18,
		c.deep
	)
end

function Intake.show(ui)
	local a = ui.kit
	a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark).BackgroundTransparency = 0.38
	local k = math.min(1.12, (ui.w - 32) / 700, (ui.h - 28) / 496)
	local host = a.frame(a.root, "Intake", (ui.w - 700 * k) / 2, (ui.h - 496 * k) / 2, 700, 496)
	local s = Instance.new("UIScale")
	s.Scale, s.Parent = k, host
	local sheet = a:sheet(host, "Service", 0, 0, 700, 496, c.paper, 21, false)
	if ui.state.phase == "parts" then
		supply(ui, sheet, ui.state.job)
	else
		diagnose(ui, sheet, ui.state.job)
	end
end
return Intake
