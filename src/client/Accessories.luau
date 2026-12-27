local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Paper = require(script.Parent.Paper)
local PhoneStand = require(script.Parent.PhoneStand)
local Cast = require(script.Parent.Cast)
local c, f, U = Paper.c, Paper.f, UDim2.fromOffset
local Accessories = {}

local function ticket(ui, name, w, h)
	local a = ui.kit
	a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark).BackgroundTransparency = 0.48
	local k = math.min(1, (ui.w - 30) / w, (ui.h - 32) / h)
	local center = a.frame(a.root, name, (ui.w - w * k) / 2, (ui.h - h * k) / 2, w, h)
	local scale = Instance.new("UIScale")
	scale.Scale = k
	scale.Parent = center
	return a:sheet(center, "Slip", 0, 0, w, h, c.paper, 21, false)
end

local function sample(a, parent, key, x, y)
	local case = key == "case"
	local privacy = key == "privacy"
	local color = if case then c.coral elseif privacy then c.deep else c.sky
	local shadow = a.frame(parent, "Edge", x + 3, y + 4, 37, 69, if case then c.rust else c.teal, 8)
	shadow.Rotation = 10
	local shell = a.frame(parent, "Sample", x, y, 37, 69, color, 8)
	shell.Rotation = 10
	a.outline(shell, 1.8, c.ink)
	if case then
		a.frame(shell, "Lens opening", 4, 5, 17, 17, c.paper, 5)
		a.outline(a.frame(shell, "Ring", 8, 29, 21, 21, nil, 12), 2, c.cream)
		a.frame(shell, "Mark", 17, 53, 3, 8, c.cream, 2)
	else
		a.frame(shell, "Receiver", 13, 3, 11, 2, c.ink, 1)
		for i = 1, 2 do
			local glint = a.frame(
				shell,
				"Glint",
				if i == 1 then 4 else 14,
				20 + i * 7,
				if i == 1 then 28 else 19,
				3,
				c.white,
				2
			)
			glint.Rotation = -45
			glint.BackgroundTransparency = if privacy then 0.65 else 0.12
		end
		a.frame(shell, "Pull tab", 17, 61, 15, 11, c.gold, 3)
	end
end

local function orderOne(ui, key)
	if ui.pendingOrder and os.clock() - ui.pendingOrder < 4 then
		return
	end
	ui.pendingOrder = os.clock()
	ui:send("order", key)
end

function Accessories.stock(ui)
	local a, p = ui.kit, ui.state
	local w, h = 598, 462
	local panel = ticket(ui, "Accessories", w, h)
	a.label(panel, "Accessory orders", 25, 12, 338, 52, f.display, 30)
	a.right(panel, "$" .. p.cash, w - 211, 16, 135, 44, f.title, 23, c.teal)
	a:cross(panel, w, function()
		ui:go("showroom")
	end)
	a.label(panel, "Order one at a time. Delivery is instant.", 26, 62, w - 52, 26, f.body, 18, c.gray)
	for i, key in ipairs(Catalog.stockOrder) do
		local item = Catalog.accessories[key]
		local y = 99 + (i - 1) * 116
		a.dash(panel, 24, y, w - 48)
		sample(a, panel, key, 35, y + 21)
		a.label(panel, item.name, 99, y + 12, 175, 31, f.title, 22)
		a.right(
			panel,
			p.stock[key] .. " / " .. Catalog.stockLimit .. " in stock",
			266,
			y + 12,
			143,
			31,
			f.bold,
			16,
			if p.stock[key] == 0 then c.red else c.teal
		)
		a.fit(a.label(panel, item.detail, 99, y + 45, 310, 25, f.body, 16, c.gray))
		a.label(panel, "Sell for $" .. item.price, 99, y + 72, 230, 26, f.bold, 16, c.teal)
		local full = p.stock[key] >= Catalog.stockLimit
		local afford = p.cash >= item.cost
		local order = if full or not afford
			then nil
			else function()
				orderOne(ui, key)
			end
		a:button(
			panel,
			"Order" .. key,
			if full then "Fully stocked" else "Order  $" .. item.cost,
			w - 167,
			y + 32,
			144,
			50,
			order,
			{ size = 18 }
		)
	end
end

local requests = {
	case = "Could you put a coral case on it? I keep dropping it on the pier.",
	glass = "Could you fit clear glass too? My keys scratched the last screen.",
	privacy = "Can you fit privacy glass? I read my messages on the ferry.",
}

local corners = { { 42, 48 }, { 408, 48 }, { 408, 852 }, { 42, 852 } }
local instructions = {
	"Seat the top left corner.",
	"Snap the top right into place.",
	"Press the lower right corner.",
	"Clip the last corner in.",
}
local strokes =
	{ "Line up the top edge.", "Smooth out the upper half.", "Push the bubbles down.", "Seal the bottom edge." }

local function install(ui, key, item, job)
	local a = ui.kit
	local panel = ticket(ui, "Fitting", 624, 466)
	local mat = a.frame(panel, "Mat", 14, 14, 270, 438, c.deep, 14)
	local mount = a.frame(mat, "Mount", 0, 12, 270, 414)
	PhoneStand.front(mount, job, 270, 414)
	local phone = mount.Front
	local radius = math.max(44, Catalog.devices.identify(job).radius * 100)
	local step = job.fit + 1
	local case = key == "case"
	local privacy = key == "privacy"
	if case then
		local bumper = a.frame(phone, "Bumper", -5, -5, 460, 910, nil, radius + 5)
		a.outline(bumper, 21, c.coral)
		for i, point in ipairs(corners) do
			local x, y = point[1], point[2]
			local tab = a.frame(phone, "Corner", x - 44, y - 42, 88, 84, c.coral, 36)
			tab.BackgroundTransparency = if i <= job.fit then 0.15 else 0.75
			if i == job.fit then
				tab.Position = U(x - 44 + (if x > 225 then 20 else -20), y - 42 + (if y > 450 then 20 else -20))
				a:tween(tab, 0.18, { Position = U(x - 44, y - 42) })
			end
			if i <= job.fit then
				a.center(phone, "✓", x - 33, y - 36, 66, 72, f.title, 43, c.white)
			end
		end
	else
		local sheet =
			a.frame(phone, "Protector", 14, 14, 422, 872, if privacy then c.dark else c.sky, radius - 14)
		sheet.BackgroundTransparency = if privacy then 0.13 else 0.76
		a.outline(sheet, 5, if privacy then c.gray else c.white)
		local grad = Instance.new("UIGradient")
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.89),
			NumberSequenceKeypoint.new(1, 0),
		})
		grad.Parent = sheet
		local y = 10 + job.fit * 215
		local backing = a.frame(phone, "Liner", 14, y, 422, 886 - y, c.sky, 36)
		backing.BackgroundTransparency = 0.56
		for i = job.fit + 1, 4 do
			for n = 1, 3 do
				local size = 14 + ((n * i * 11) % 29)
				local bubble = a.frame(
					backing,
					"Air",
					36 + ((i * 41 + n * 105) % 307),
					(i - job.fit - 1) * 215 + 38 + n * 31,
					size,
					size,
					c.white,
					30
				)
				bubble.BackgroundTransparency = 0.67
				a.outline(bubble, 2, c.white)
			end
		end
		if job.fit > 0 then
			local blade = a.frame(phone, "Squeegee", 5, y - 220, 440, 20, c.gold, 9)
			a:tween(blade, 0.27, { Position = U(5, y - 10) })
		end
	end
	local x, y =
		if case then corners[step][1] else 225, if case then corners[step][2] else 118 + (step - 1) * 215
	local factor = phone.UIScale.Scale
	local px, py = 135 + (x - 225) * factor, 219 + (y - 450) * factor
	local hit = a:target(mat, "Press" .. step, px - 25, py - 25, 50, 50, c.gold, 25, function()
		ui:send("press", tostring(step))
	end, true)
	a.outline(hit, 3, c.ink)
	a.center(hit, tostring(step), 0, 0, 50, 50, f.display, 25)
	local left = 311
	a.fit(a.label(panel, Catalog.devices.identify(job).title, left, 40, 283, 34, f.bold, 18, c.teal))
	a.label(panel, item.name, left, 78, 293, 50, f.display, 33)
	a.dash(panel, left, 147, 284)
	a.label(panel, if case then "Snap on the case" else "Apply the protector", left, 173, 292, 37, f.title, 23)
	a.label(
		panel,
		if case then instructions[step] else strokes[step],
		left,
		215,
		282,
		62,
		f.body,
		20,
		c.ink,
		nil,
		true
	)
	for i = 1, 4 do
		a.frame(
			panel,
			"Step",
			left + (i - 1) * 72,
			303,
			63,
			9,
			if i < step then c.teal elseif i == step then c.gold else c.tan,
			5
		)
	end
	a.label(panel, "Press point " .. step .. " of 4", left, 320, 282, 33, f.bold, 18, c.teal)
	a.label(panel, "+$" .. item.price .. " at pickup", left, 388, 280, 38, f.title, 21)
end

function Accessories.request(ui)
	local a, p = ui.kit, ui.state
	local job = p.job
	local key = job.request
	local item = Catalog.accessories[key]
	if job.fit ~= nil then
		install(ui, key, item, job)
		return
	end
	local panel = ticket(ui, "CustomerRequest", 516, 394)
	Cast.portrait(a.view(panel, "Portrait", 22, 20, 70, 70, c.sky), job.customer)
	a.label(panel, Catalog.customers[job.customer].name, 108, 19, 378, 38, f.display, 29)
	a.fit(a.label(panel, job.model .. "   /   Repair complete", 108, 56, 381, 28, f.bold, 17, c.teal))
	local bubble = a.frame(panel, "Message", 22, 103, 472, 83, c.mint, 15)
	a.label(bubble, requests[key], 17, 3, 438, 77, f.body, 20, c.deep, nil, true)
	sample(a, panel, key, 39, 209)
	a.label(panel, item.name, 103, 207, 230, 33, f.title, 22)
	a.label(panel, p.stock[key] .. " in stock", 103, 243, 213, 28, f.bold, 17, c.gray)
	a.right(panel, "+$" .. item.price .. " at pickup", 304, 211, 186, 32, f.title, 19, c.teal)
	a.right(panel, "Balance  $" .. p.cash, 304, 244, 186, 26, f.body, 16, c.gray)
	a.dash(panel, 22, 295, 472)
	a:button(panel, "Skip", "Repair only", 22, 316, 174, 54, function()
		ui:go("computer")
	end, { fill = c.cream, size = 18 })
	local have = p.stock[key] > 0
	local afford = p.cash >= item.cost
	local action = if have or afford
		then function()
			if have then
				ui:send("fit", key)
			else
				orderOne(ui, key)
			end
		end
		else nil
	a:button(
		panel,
		if have then "Fit" else "Restock",
		if have
			then "Fit " .. string.lower(item.name)
			elseif afford then "Order one  $" .. item.cost
			else "Need $" .. item.cost .. " to order",
		211,
		316,
		283,
		54,
		action,
		{ primary = true, arrow = action ~= nil }
	)
end

return Accessories
