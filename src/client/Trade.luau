local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Paper = require(script.Parent.Paper)
local PhoneStand = require(script.Parent.PhoneStand)
local c, f = Paper.c, Paper.f
local Trade = {}

-- Keep the proportions of the prints and columns on shorter desktop windows.
local function page(ui, name, title, width, height, back, destination)
	local a = ui.kit
	local shade = a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark)
	shade.BackgroundTransparency = 0.42
	local fit = math.min(1, (ui.w - 32) / width, (ui.h - 34) / height)
	local center = a.frame(a.root, name, (ui.w - width * fit) / 2, (ui.h - height * fit) / 2, width, height)
	local scale = Instance.new("UIScale")
	scale.Scale = fit
	scale.Parent = center
	local p = a:sheet(center, "Ledger", 0, 0, width, height, c.paper, 21)
	a:button(p, "Back", back, 20, 13, 112, 43, function()
		ui:go(destination)
	end, { icon = "left", iconSize = 19, fill = c.cream, size = 18, border = false })
	a.fit(a.label(p, title, 148, 9, width - 384, 51, f.display, 31))
	a:cross(p, width, function()
		ui:go()
	end, c.tan)
	if name ~= "Album" then
		local wallet = a.frame(p, "Wallet", width - 209, 13, 132, 43, c.lemon, 12)
		a.icon(wallet, "coin", 8, 7, 28)
		a.fit(a.label(wallet, "$" .. ui.state.cash, 42, 0, 83, 43, f.title, 21))
	end
	return p
end

-- A small coastal print behind each handset, with the horizon below its midpoint.
local function preview(a, parent, x, y, w, h, phone, view)
	local sky = a.frame(parent, "Harbor", x, y, w, h, c.sky, 15)
	local sun = math.min(w, h) * 0.21
	a.frame(sky, "Sun", w * 0.71, h * 0.13, sun, sun, c.lemon, sun)
	for _, cloud in { { 0.09, 0.23, 0.22 }, { 0.16, 0.27, 0.21 }, { 0.7, 0.4, 0.24 } } do
		a.frame(sky, "Cloud", w * cloud[1], h * cloud[2], w * cloud[3], h * 0.027, c.paper, 8)
	end
	local ocean = a.frame(sky, "Sea", 0, h * 0.67, w, h * 0.33, c.teal, 15)
	a.frame(ocean, "Horizon", 0, 0, w, h * 0.14, c.teal)
	for _, wave in { { 0.06, 0.04, 0.21 }, { 0.75, 0.08, 0.17 }, { 0.64, 0.11, 0.18 }, { 0.12, 0.21, 0.18 } } do
		a.frame(ocean, "Foam", w * wave[1], h * wave[2], w * wave[3], 3, c.aqua, 2)
	end
	if view == "Front" then
		PhoneStand.front(sky, phone, w, h)
		return sky
	end
	local viewport = a.view(sky, "Handset", 0, 0, w, h)
	viewport:SetAttribute("Still", a.still == true)
	PhoneStand.mount(viewport, phone, if view == "Coil" then view else view == "Inside")
	return sky
end

local function amount(p, x, y, width, text, value, color)
	Paper.label(p, text, x, y, width - 84, 29, f.body, 18, color or c.gray)
	Paper.right(p, value, x + width - 86, y, 86, 29, f.title, 20, color or c.ink)
end

function Trade.market(ui)
	local a, data = ui.kit, ui.state
	local p = page(ui, "FerryMarket", "Ferry market", 832, 538, "Map", "map")
	local open = data.owned.exchange
	local review = a.frame(p, "Order", 20, 467, 792, 54)
	local hint = a.label(
		review,
		"Choose a phone to repair and resell. New stock arrives after each sale.",
		0,
		0,
		792,
		54,
		f.body,
		19,
		c.gray
	)
	-- Keep one pair of controls. The active selection lives only for this visit.
	local row = a.frame(review, "Confirmation", 0, 0, 792, 54)
	local question = a.fit(a.label(row, "", 0, 0, 441, 54, f.title, 22))
	local selected, cancel, confirm
	local function selectLot(offer)
		if selected then
			selected.edge.Color, selected.edge.Thickness = c.rule, 1.5
			selected.button:SetAttribute("Tint", nil)
			selected.button.BackgroundColor3 = c.cream
			selected.button:FindFirstChildOfClass("TextLabel").Text = "Select"
		end
		selected = offer
		hint.Visible = offer == nil
		row.Visible = offer ~= nil
		cancel.Selectable, confirm.Selectable = row.Visible, row.Visible
		cancel.Interactable, confirm.Interactable = row.Visible, row.Visible
		if offer then
			offer.edge.Color, offer.edge.Thickness = c.teal, 3
			offer.button:SetAttribute("Tint", c.mint)
			offer.button.BackgroundColor3 = c.mint
			offer.button:FindFirstChildOfClass("TextLabel").Text = "Selected"
			question.Text = "Buy " .. Catalog.devices.identify(offer.lot).title .. "?"
			confirm:FindFirstChildOfClass("TextLabel").Text = "Confirm  $" .. offer.lot.cost
		end
	end
	cancel = a:button(row, "Cancel", "Cancel", 450, 3, 117, 48, function()
		selectLot(nil)
	end, { fill = c.tan, border = false, size = 19 })
	confirm = a:button(row, "Confirm", "Confirm", 580, 3, 212, 48, function()
		if selected and ui.state.cash >= selected.lot.cost then
			local lot = selected.lot
			selectLot(nil)
			ui:send("source", lot.lot)
		end
	end, { icon = "coin" })
	selectLot(nil)
	for slot = 1, 3 do
		local lot = Catalog.lot(data, slot)
		local panel = a.frame(p, "Lot" .. slot, 20 + (slot - 1) * 268, 73, 256, 380, c.white, 16)
		local edge = a.outline(panel, 1.5, c.rule)
		preview(a, panel, 8, 8, 240, 148, lot)
		a.fit(a.center(panel, Catalog.devices.identify(lot).title, 9, 162, 238, 30, f.title, 22))
		a.center(panel, Catalog.faults[lot.fault].title, 8, 192, 240, 24, f.bold, 17, c.rust)
		a.dash(panel, 14, 223, 228)
		amount(panel, 16, 229, 224, "Cost", "$" .. lot.cost)
		amount(panel, 16, 258, 224, "Base resale", "$" .. lot.quote)
		amount(panel, 16, 287, 224, "Base profit", "+$" .. (lot.quote - lot.cost), c.teal)
		if not open then
			a.center(panel, "Trade Desk required", 8, 323, 240, 44, f.bold, 17, c.gray)
		elseif data.cash < lot.cost then
			a:button(
				panel,
				"Short",
				"Need $" .. (lot.cost - data.cash) .. " more",
				13,
				323,
				230,
				43,
				nil,
				{ border = false, size = 18 }
			)
		else
			local offer = { lot = lot, edge = edge }
			offer.button = a:button(panel, "Select" .. slot, "Select", 13, 323, 230, 43, function()
				selectLot(if selected == offer then nil else offer)
			end, { fill = c.cream, size = 19 })
		end
	end
	if not open then
		hint.Text = "Install Trade Desk on your computer to buy used phones."
		hint.Size = UDim2.fromOffset(504, 54)
		a.fit(hint)
		a:button(
			review,
			"Programs",
			"Get Trade Desk  $" .. Catalog.price(data, "exchange"),
			518,
			3,
			274,
			48,
			function()
				ui:go("apps")
			end,
			{ icon = "computer", primary = true, size = 19 }
		)
	end
end

function Trade.sell(ui)
	local a, data = ui.kit, ui.state
	local job = data.job
	local payout = Catalog.reward(data)
	local p = page(ui, "Resale", "Trade Desk", 744, 470, "Home", nil)
	preview(a, p, 20, 76, 282, 315, job)
	a.fit(a.center(p, Catalog.devices.identify(job).title, 16, 400, 290, 33, f.title, 22))
	a.center(p, "Refurbished", 16, 433, 290, 24, f.bold, 17, c.teal)

	local x, w = 326, 396
	local buyer = a.frame(p, "Buyer", x, 76, w, 66, c.mint, 13)
	a.icon(buyer, "check", 14, 19, 28, c.teal)
	a.label(buyer, "Guaranteed buyer", 55, 5, 323, 31, f.title, 22, c.teal)
	a.fit(
		a.label(
			buyer,
			Catalog.customers[job.customer].name .. " on BayNet",
			55,
			34,
			322,
			24,
			f.body,
			17,
			c.deep
		)
	)
	amount(p, x, 157, w, "Buyer offer", "$" .. payout.base)
	amount(p, x, 190, w, "Bonuses", "+$" .. (payout.total - payout.base))
	a.dash(p, x, 228, w)
	amount(p, x, 236, w, "Gross payout", "$" .. payout.total)
	amount(p, x, 269, w, "Already paid", "−$" .. job.cost)
	a.frame(p, "Rule", x, 308, w, 2, c.rule)
	a.label(p, "Net profit", x, 321, 190, 40, f.title, 24, c.teal)
	a.right(p, "+$" .. (payout.total - job.cost), x + 190, 321, w - 190, 40, f.display, 29, c.teal)
	a:button(p, "Sell", "Sell for $" .. payout.total, x, 389, w, 60, function()
		ui:send("sell")
	end, { icon = "coin", primary = true, size = 23 })
end

function Trade.album(ui)
	local a, data = ui.kit, ui.state
	local p = page(ui, "Album", "Phone album", 774, 530, "Log", "log")
	local records = data.records or {}
	local perPage = 6
	local total = #Catalog.devices.order
	local index = math.clamp(ui.albumIndex or 1, 1, total)
	local sheet, pages = math.ceil(index / perPage), math.ceil(total / perPage)
	local offset = (sheet - 1) * perPage
	local phone = Catalog.phone(index)
	local count = records[phone.device] or 0
	local seen = 0
	local view = ui.albumView or "Back"
	local rear = Catalog.devices.identify(phone).rear
	if view == "Coil" and not rear then
		view = "Inside"
	end
	phone.customer, phone.fault = 1, "preview"
	preview(a, p, 20, 74, 304, 300, phone, view)
	local strip = a.frame(p, "Inspect", 20, 384, 304, 48, c.tan, 13)
	local views = if rear then { "Back", "Front", "Coil", "Inside" } else { "Back", "Front", "Inside" }
	local width = 300 / #views
	for position, side in views do
		local x = 2 + (position - 1) * width
		if side == view then
			a.frame(strip, "Selected", x + 1, 3, width - 2, 42, c.deep, 10)
		else
			a:target(strip, "View" .. side, x, 0, width, 48, nil, nil, function()
				ui.albumView = side
				ui:redraw()
			end)
		end
		a.center(strip, side, x, 0, width, 48, f.title, 18, if side == view then c.paper else c.ink)
	end
	a.fit(a.center(p, Catalog.devices.identify(phone).title, 16, 442, 312, 35, f.title, 24))
	local status = if count == 0 then "No repairs yet" elseif count == 1 then "1 repair" else count .. " repairs"
	a.center(p, status, 20, 478, 304, 32, f.bold, 19, c.teal)
	for i, key in Catalog.devices.order do
		local times = records[key] or 0
		if times > 0 then
			seen += 1
		end
		if i <= offset or i > offset + perPage then
			continue
		end
		local active = i == index
		local row = a:target(
			p,
			key,
			342,
			74 + (i - offset - 1) * 63,
			412,
			54,
			if active then c.deep else c.cream,
			11,
			function()
				ui.albumIndex = i
				ui:redraw()
			end
		)
		local tint = if active then c.paper else c.ink
		local swatch = a.frame(row, "Paint", 14, 17, 20, 20, Color3.fromHex(Catalog.phone(i).color), 10)
		a.outline(swatch, 1.5, tint)
		a.fit(a.label(row, Catalog.devices.models[key].title, 46, 0, 268, 54, f.bold, 19, tint))
		if times > 0 then
			a.icon(row, "check", 320, 17, 20, if active then c.aqua else c.teal)
		end
		a.fit(a.right(row, "×" .. times, 343, 0, 54, 54, f.mono, 17, tint))
	end
	local function turn(direction)
		ui.albumIndex = ((sheet - 1 + direction) % pages) * perPage + 1
		ui:redraw()
	end
	a:button(p, "Previous", "Previous", 342, 464, 132, 45, function()
		turn(-1)
	end, { icon = "left", size = 17, fill = c.tan, border = false })
	a.center(p, "Page " .. sheet .. " / " .. pages, 475, 464, 144, 45, f.bold, 18, c.gray)
	a:button(p, "Next", "Next", 620, 464, 134, 45, function()
		turn(1)
	end, { arrow = true, size = 18, fill = c.mint, border = false })
	local stamp = a.frame(p, "Collection", 542, 13, 151, 43, c.mint, 10)
	a.center(stamp, seen .. " / " .. #Catalog.devices.order .. " repaired", 0, 0, 151, 43, f.title, 18, c.teal)
end

return Trade
