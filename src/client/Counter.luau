local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Paper = require(script.Parent.Paper)
local Cast = require(script.Parent.Cast)
local PhoneStand = require(script.Parent.PhoneStand)
local Rooms = require(script.Parent.Rooms)
local NightMarket = require(script.Parent.NightMarket)
local c, f = Paper.c, Paper.f
local Counter = {}

local function brand(a, x, y, compact, shop)
	local width = if compact then 52 else 213
	local p = a.frame(a.root, "ShopSign", x, y, width, 54, c.paper, if compact then 26 else 17)
	a.outline(p, 2.4)
	a.icon(p, "bay", -2, -2, 57)
	if not compact then
		a.label(p, "Pico Bay", 64, 1, 141, 32, f.display, 25)
		a.label(p, if shop then "Harbor Repairs" else "Home workshop", 65, 28, 142, 21, f.bold, 15, c.teal)
	end
end

local function wallet(ui, compact)
	local a, p = ui.kit, ui.state
	local w = if compact then 201 else 264
	local bar = a.frame(a.root, "Earnings", ui.w - w - 15, 14, w, 54, c.paper, 18)
	a.outline(bar, 2.5)
	local half = if compact then 94 else 116
	a.icon(bar, "coin", 9, 11, 31)
	a.fit(a.label(bar, "$" .. p.cash, 44, 0, half - 45, 54, f.title, 23))
	a.frame(bar, "Divider", half + 3, 11, 2, 32, c.rule, 1)
	local level = Catalog.level(p.xp)
	local x = half + 15
	a.label(bar, "Lv. " .. level, x, 6, 72, 24, f.title, 18)
	if not compact then
		a.right(bar, (p.xp % 100) .. " XP", w - 90, 6, 75, 24, f.bold, 15, c.teal)
	end
	local track = a.frame(bar, "Experience", x, 33, w - x - 14, 10, c.tan, 5)
	if p.xp % 100 > 0 then
		a.frame(track, "Earned", 0, 0, (w - x - 14) * ((p.xp % 100) / 100), 10, c.teal, 5)
	end
end

local function dock(ui)
	local a, p = ui.kit, ui.state
	local portrait = ui.portrait
	local compact = ui.w < 706
	local unit = if compact then 75 else 92
	local w = unit * 3 + 12
	local height = if compact then 64 else 74
	local x, y = 16, ui.h - height - 17
	local strip = a.frame(a.root, "Dock", x, y, w, height, c.paper, 19)
	a.outline(strip, 2.6)
	local eggs = Catalog.egg(p)
	for i, item in ipairs({
		{ "upgrade", "shop", "Upgrades" },
		{ "buddies", "paw", "Buddies" },
		{
			"log",
			"book",
			"Logbook",
		},
	}) do
		local bx = 6 + (i - 1) * unit
		local b = a:target(strip, item[1], bx, 4, unit, height - 8, c.paper, 14, function()
			ui:go(item[1])
		end)
		local size = if compact then 29 else 34
		a.icon(b, item[2], (unit - size) / 2, 5, size, if i == 2 then c.teal else c.ink)
		a.center(b, item[3], 0, height - 33, unit, 24, f.bold, if compact then 14 else 16)
		if i == 2 and eggs > 0 then
			local badge = a.frame(b, "Eggs", unit / 2 + 10, 2, 23, 23, c.gold, 12)
			a.outline(badge, 1.6)
			a.center(badge, tostring(eggs), 0, 0, 23, 23, f.title, 15)
		end
		if i > 1 then
			a.frame(strip, "Divider", bx - 1, 15, 1, height - 30, c.rule)
		end
	end
	local side = a:touchSize(50)
	a:button(
		a.root,
		"Settings",
		"",
		if portrait then ui.w - side - 12 else x + w + 11,
		y + (height - side) / 2,
		side,
		side,
		function()
			ui:go("settings")
		end,
		{ icon = "sliders", iconSize = 25, r = side / 2, fill = c.cream }
	)
	local mapX = if ui.w < 810 then 79 else 242
	local mapW = if ui.w < 590 then 53 else 124
	a:button(a.root, "Map", if mapW > 64 then "Map" else "", mapX, 14, mapW, 54, function()
		ui:go("map")
	end, { icon = "map", iconSize = 36, size = 20, fill = c.paper, r = 16 })
	local label = ui.w >= 815
	local styleW = if label then 139 else 48
	local styleX = ui.w - (if ui.w < 640 then 201 else 264) - styleW - 27
	local wide = styleX > mapX + mapW + 5
	local fits = styleX - mapX - mapW > 158
	local sideButton = a:button(
		a.root,
		"SideDesk",
		if p.assistant then "" else "Salvage",
		if fits then mapX + mapW + 12 else 16,
		if fits then 14 else 78,
		138,
		if fits then 54 else 42,
		function()
			ui:go("side", if p.assistant then "staff" else "salvage")
		end,
		{ fill = c.mint, size = 19, r = 16 }
	)
	if p.assistant then
		ui.staffClock = a.center(sideButton, "", 0, 0, 138, if fits then 54 else 42, f.title, 17)
	end
	a:button(
		a.root,
		"Perks",
		if label then "Perks" else "",
		if wide then styleX else ui.w - 65,
		if wide then 16 else y - 60,
		styleW,
		50,
		function()
			ui:go("boutique")
		end,
		{ icon = "star", iconSize = 26, size = 18, fill = c.lemon, r = 17 }
	)
end

local function objective(ui)
	local a, p = ui.kit, ui.state
	local goal, note, count
	if p.jobs == 0 then
		goal, note = "Your first repair", "Post a listing to find a neighbor."
	elseif p.jobs == 1 and not p.owned.bugbox then
		goal, note = "Bug Box unlocked", "Open Programs on your computer."
	elseif p.jobs < 4 then
		goal, note, count = "Open the shop", "Finish four jobs and save $350.", p.jobs .. "/4"
	elseif not p.owned.shop then
		goal, note =
			"Harbor storefront",
			if p.cash >= 350
				then "Open Map and choose Shop."
				else "Save $" .. (350 - p.cash) .. " more for the lease."
	elseif not p.owned.precision and p.cash >= 240 and Catalog.level(p.xp) >= 4 then
		goal, note = "Better parts", "Visit Supplies on the map."
	elseif not p.owned.exchange and p.cash >= 110 then
		goal, note = "Ferry market", "Get Trade Desk in Programs."
	elseif p.jobs < 8 then
		goal, note, count = "Local specialist", "Unlock custom listings at 8 jobs.", p.jobs .. "/8"
	elseif p.owned.precision and not p.owned.master and p.cash >= 540 and Catalog.level(p.xp) >= 7 then
		goal, note = "Master kit available", "Visit Supplies on the map."
	else
		goal, note = "Open for business", "Choose a repair on BayNet."
	end
	local w = math.min(340, ui.w - 400)
	local y = ui.h - 87
	if ui.portrait then
		w = math.min(ui.w - 32, 325)
		y = ui.h - 177
	end
	if w < 278 or (ui.portrait and ui.h < 580) then
		return
	end
	local sheet = a.frame(a.root, "Goal", ui.w - 16 - w, y, w, 71, c.deep, 15)
	a.outline(sheet, 2, c.ink)
	a.icon(sheet, "pin", 14, 11, 22, c.gold)
	a.label(sheet, goal, 43, 6, w - 59, 32, f.title, 20, c.paper)
	if count then
		a.right(sheet, count, w - 64, 7, 47, 30, f.mono, 17, c.aqua)
	end
	a.fit(a.label(sheet, note, 17, 36, w - 31, 26, f.body, 17, c.paper), 14)
end

function Counter.home(ui, fixed)
	local a, data = ui.kit, ui.state
	local resale = fixed and data.job.resale
	brand(a, 15, 14, ui.w < 810, Catalog.atShop(data))
	wallet(ui, ui.w < 640)
	if not fixed then
		dock(ui)
		if Catalog.atShop(data) then
			Rooms.nav(ui)
		else
			objective(ui)
		end
	else
		local w = math.min(412, ui.w - 30)
		local bar = a.frame(a.root, "MessageHint", (ui.w - w) / 2, ui.h - 83, w, 58, c.deep, 15)
		a.outline(bar, 2)
		a.fit(
			a.center(
				bar,
				if resale
					then "Your " .. data.job.model .. " is ready to sell."
					else "Tell " .. Catalog.customers[data.job.customer].name .. " the phone is ready.",
				11,
				0,
				w - 22,
				58,
				f.title,
				20,
				c.paper
			)
		)
	end
	local action = function()
		ui:go(if resale then "sell" else "computer")
	end
	local center = a:target(a.root, "Monitor", 0, 0, 122, 86, nil, nil, action)
	center.Selectable = false
	local w = if ui.w < 600 then 192 else 222
	local marker = a.frame(a.root, "Callout", 0, 0, w, 68)
	local arrow = a.frame(marker, "Point", w / 2 - 8, 45, 16, 16, c.gold, 2)
	arrow.Rotation = 45
	a.outline(arrow, 2.5)
	local btn = a:button(
		marker,
		if resale then "SellPhone" elseif fixed then "Inbox" else "OpenComputer",
		if resale
			then "Sell phone"
			elseif fixed then "Open inbox"
			elseif data.warranty then "Warranty call"
			else "Open computer",
		0,
		0,
		w,
		53,
		action,
		{
			icon = if fixed then "mail" else "computer",
			iconSize = 27,
			primary = true,
			size = if w > 200 then 21 else 19,
		}
	)
	a.frame(btn, "ArrowSeam", w / 2 - 8, 50, 16, 5, c.gold, 2)
	ui.spot = { frame = marker, hot = center, width = w }
end

function Counter.travel(ui)
	local a, data = ui.kit, ui.state
	local person = Catalog.customers[data.job.customer]
	local pick = data.phase == "returning"
	local w = math.min(ui.w - 28, 425)
	local panel = a:sheet(a.root, "OnTheWay", (ui.w - w) / 2, ui.h - 115, w, 88, c.paper, 18, true)
	Cast.portrait(a.view(panel, "Neighbor", 10, 9, 69, 69, c.sky), data.job.customer)
	a.fit(a.label(panel, person.name .. " is on the way", 91, 10, w - 101, 32, f.title, 22))
	a.fit(
		a.label(
			panel,
			if pick then "Pickup message sent" else "Listing posted on BayNet",
			91,
			43,
			w - 101,
			23,
			f.body,
			17,
			c.teal
		)
	)
	local track = a.frame(panel, "Route", 92, 71, w - 113, 6, c.tan, 4)
	ui.travel = {
		bar = a.frame(track, "Walk", 0, 0, 0, 6, c.teal, 4),
		w = w - 113,
		time = os.clock(),
		duration = math.max(0.03, data.travel),
	}
end

function Counter.meet(ui)
	local a, data, w, h = ui.kit, ui.state, ui.w, ui.h
	local person = Catalog.customers[data.job.customer]
	local item = Catalog.faults[data.job.fault]
	local pick = data.phase == "pickup"
	local low = ui.portrait or h < 400
	local width = if ui.portrait then math.min(w - 28, 478) else math.min(w * 0.46, 478)
	local height = if low then 266 else 321
	local x = if ui.portrait then (w - width) / 2 else w - width - math.max(18, w * 0.055)
	local y = if ui.portrait then h - height - 19 else (h - height) * 0.48
	local sheet = a:sheet(a.root, "Neighbor", x, y, width, height, c.paper, 22, true)
	local tongue = a.frame(
		sheet,
		"Tail",
		if ui.portrait then width / 2 - 12 else -11,
		if ui.portrait then -10 else height * 0.42,
		23,
		23,
		c.paper,
		3
	)
	tongue.Rotation = 45
	local left = 21
	a.label(sheet, person.name, left, if low then 5 else 11, width - 148, 45, f.display, if low then 29 else 33)
	a.fit(a.right(sheet, person.trade, width - 154, if low then 7 else 15, 132, 38, f.bold, 17, c.teal))
	a.label(
		sheet,
		Catalog.message(data.job, pick),
		left,
		if low then 48 else 61,
		width - 42,
		if low then 65 else 78,
		f.body,
		if low then 17 else 21,
		c.ink,
		nil,
		true
	)
	local line = if low then 120 else 152
	a.dash(sheet, left, line, width - left * 2)
	if data.job.bug then
		local screen = a.frame(sheet, "Glitch", left, line + 6, 180, 320, c.dark, 8)
		local scale = Instance.new("UIScale")
		scale.Scale = 0.18
		scale.Parent = screen
		NightMarket.screen(a, screen, data.job.bug, a.still)
	else
		local tag = a.view(sheet, "Device", left - 5, line + 7, 44, 56)
		tag:SetAttribute("Still", a.still == true)
		PhoneStand.mount(tag, data.job)
	end
	a.fit(
		a.label(
			sheet,
			if data.job.bug
				then Catalog.night.items[data.job.bug].name .. " active"
				elseif pick and data.job.fitted then Catalog.accessories[data.job.request].name .. " fitted"
				elseif pick then "Ready to collect"
				elseif data.job.warranty then "Warranty return"
				elseif data.job.shattered then "Full overhaul"
				elseif data.job.wet then "Water damage"
				elseif data.job.probes then "Run diagnostics"
				else item.title,
			left + 46,
			line + 9,
			width - 150,
			28,
			f.title,
			20
		)
	)
	a.fit(
		a.label(
			sheet,
			Catalog.devices.identify(data.job).title,
			left + 46,
			line + 34,
			width - 161,
			25,
			f.body,
			16,
			c.gray
		),
		12
	)
	local cash = if pick then Catalog.reward(data).total else data.job.quote
	a.fit(a.right(sheet, "$" .. cash, width - 101, line + 10, 81, 44, f.display, 28, c.teal))
	local verb = if pick then "pay" else "take"
	a:button(
		sheet,
		if pick then "Collect" else "TakePhone",
		if pick and data.job.warranty
			then "Return under warranty"
			elseif pick then "Return phone  +$" .. cash
			else "Take phone",
		left,
		height - 72,
		width - 42,
		52,
		function()
			ui:send(verb)
		end,
		{ arrow = true, primary = true, fill = if pick then c.aqua else c.gold }
	)
end

local function computerFrame(ui, title)
	local a = ui.kit
	local w = math.min(ui.w - 24, 596)
	local h = math.min(ui.h - 20, 438)
	local p = a:sheet(a.root, "BayNet", (ui.w - w) / 2, (ui.h - h) / 2, w, h, c.paper, 19, true)
	a.frame(p, "Title", 0, 0, w, 56, c.deep, 18)
	a.frame(p, "Trim", 0, 33, w, 23, c.deep)
	a.icon(p, "bay", 11, 6, 44)
	a.label(p, "BayNet", 63, 1, 105, 53, f.display, 25, c.paper)
	local listings = ui.state.phase == "idle"
	if not listings and w >= 410 then
		a.frame(p, "Divider", 169, 16, 2, 24, c.aqua)
		a.fit(a.label(p, title, 187, 2, w - (if listings then 420 else 262), 52, f.bold, 18, c.mint))
	end
	local side = a:touchSize(44)
	if listings then
		local width = if w < 460 then 74 else 148
		local left = if w < 510 then 118 else 179
		a:button(
			p,
			"NightMarket",
			if w < 510 then "Market" else "Black Market",
			left,
			6,
			w - side - width - 30 - left,
			44,
			function()
				ui:go("night")
			end,
			{ fill = c.dark, color = c.aqua, border = false, size = 18 }
		)
		a:button(
			p,
			"Programs",
			if width < 100 then "Apps" else "Programs",
			w - side - width - 19,
			6,
			width,
			44,
			function()
				ui:go("apps")
			end,
			{
				icon = if width > 100 then "apps" else nil,
				iconSize = 26,
				fill = c.mint,
				border = false,
				size = 18,
			}
		)
	end
	a:button(p, "Close", "", w - side - 7, (56 - side) / 2, side, side, function()
		ui:go()
	end, { icon = "close", iconSize = 21, border = false, fill = c.pine, color = c.paper })
	return p, w, h
end

function Counter.computer(ui)
	local a, p = ui.kit, ui.state
	local fixed = p.phase == "fixed"
	local panel, w, h = computerFrame(ui, if fixed then "Messages" else "Local listings")
	local short = h < 389
	local small = w < 460
	local pad = if small then 20 else 29
	if fixed then
		local person = Catalog.customers[p.job.customer]
		local size = if short then 55 else 72
		Cast.portrait(a.view(panel, "Portrait", pad, 72, size, size, c.sky), p.job.customer)
		local left = pad + size + 14
		a.label(panel, person.name, left, if short then 66 else 72, w - left - 20, 38, f.display, 26)
		a.fit(
			a.label(
				panel,
				p.job.model .. "  /  " .. Catalog.faultTitle(p.job),
				left,
				if short then 98 else 108,
				w - left - pad,
				28,
				f.bold,
				17,
				c.gray
			)
		)
		a.dash(panel, pad, if short then 136 else 160, w - pad * 2)
		local y = if short then 147 else 178
		a.fit(
			a.label(
				panel,
				if p.job.fitted then Catalog.accessories[p.job.request].name .. " fitted" else "Pickup message",
				pad,
				y,
				w - pad * 2 - (if p.owned.report then 149 else 0),
				27,
				f.bold,
				17,
				c.teal
			)
		)
		if p.owned.report then
			a:button(panel, "ViewReport", "View report", w - pad - 143, y - 6, 143, 34, function()
				ui:go("report")
			end, { icon = "report", iconSize = 22, size = 16, fill = c.lemon, border = false })
		end
		local bubble = a.frame(panel, "Draft", pad, y + 31, w - 2 * pad, h - y - 119, c.mint, 14)
		local location = if Catalog.atShop(p) then "the shop" else "my place"
		a.label(
			bubble,
			"Hey "
				.. person.name
				.. ", your "
				.. p.job.model
				.. (if p.owned.report
					then " passed. I've attached your report. Pick it up at "
					else " passed all three checks. You can pick it up at ")
				.. location
				.. " now.",
			15,
			0,
			w - 2 * pad - 30,
			h - y - 119,
			f.body,
			if short or small then 17 else 21,
			c.deep,
			nil,
			true
		)
		local sendWidth = w - 2 * pad
		if not p.job.warranty and next(p.nightBugs) then
			local bugWidth = if small then 106 else 182
			sendWidth -= bugWidth + 10
			local bx = pad + sendWidth + 10
			if p.job.bug then
				local strip = a.frame(panel, "ActiveBug", bx, h - 72, bugWidth, 52, c.dark, 12)
				NightMarket.art(a, strip, p.job.bug, 4, 5, 42)
				a.fit(
					a.center(
						strip,
						if small then "On" else Catalog.night.items[p.job.bug].name,
						45,
						0,
						bugWidth - 51,
						52,
						f.title,
						18,
						c.aqua
					)
				)
			else
				a:button(
					panel,
					"AddBug",
					if small then "Virus" else "Install virus",
					bx,
					h - 72,
					bugWidth,
					52,
					function()
						ui:go("night")
					end,
					{ fill = c.dark, color = c.aqua, size = 19 }
				)
			end
		end
		a:button(
			panel,
			"Send",
			if small then "Send message" else "Send pickup message",
			pad,
			h - 72,
			sendWidth,
			52,
			function()
				ui:send("ready")
			end,
			{ icon = "mail", primary = true }
		)
	else
		local x = pad
		local unlocked = not p.warranty and p.jobs >= #Catalog.order
		local title = if p.warranty
			then "Warranty return"
			elseif Catalog.atShop(p) then "Pico Bay Repairs"
			else "Phone repairs at home"
		a.fit(
			a.label(
				panel,
				title,
				x,
				if short then 65 else 78,
				w - 2 * pad,
				if short then 40 else 47,
				f.display,
				if small then 27 else 33
			)
		)
		local y = if short then 110 else 137
		local copy = if p.warranty
			then Catalog.customers[p.warranty.customer].name
				.. "'s "
				.. p.warranty.model
				.. " failed again. Fit a free original replacement. There is no second payment."
			else "Post a regular job or take a water repair. An overhaul adds a shattered screen and a second fault to a wet phone."
		a.label(
			panel,
			copy,
			x,
			y,
			w - 2 * pad,
			if short then 62 else 76,
			f.body,
			if short or small then 17 else 20,
			c.ink,
			nil,
			true
		)
		local line = if short then 177 else 226
		a.dash(panel, x, line, w - 2 * pad)
		local pick = a.frame(panel, "Listing", x, line + 12, w - 2 * pad, h - line - 98, c.mint, 12)
		local height = h - line - 98
		local inner = w - 2 * pad
		if unlocked then
			local id = Catalog.order[ui.focus]
			local label = if id then Catalog.faults[id].title else "Any repair"
			local side = a:touchSize(44)
			local count = #Catalog.order + 1
			a:button(pick, "Previous", "", 6, (height - side) / 2, side, side, function()
				ui.focus = (ui.focus - 1) % count
				ui:redraw()
			end, { icon = "left", iconSize = 18, fill = c.paper, border = false })
			a:button(pick, "Next", "", inner - side - 6, (height - side) / 2, side, side, function()
				ui.focus = (ui.focus + 1) % count
				ui:redraw()
			end, { icon = "right", iconSize = 18, fill = c.paper, border = false })
			local half = side + 10
			a.fit(a.center(pick, label, half, height / 2 - 26, inner - half * 2, 29, f.title, 20, c.deep))
			local terms = if id
				then "$" .. Catalog.faults[id].fee .. "  /  " .. Catalog.faults[id].xp .. " XP"
				else "Choose a specialty"
			a.fit(a.center(pick, terms, half, height / 2 + 3, inner - half * 2, 24, f.bold, 16, c.teal))
		else
			local side = math.min(84, height - 16, inner * 0.24)
			local titleX = side + 26
			a.icon(pick, "map", 10, (height - side) / 2, side)
			a.fit(
				a.label(
					pick,
					if Catalog.atShop(p) then "Pier storefront" else "Home workshop",
					titleX,
					height / 2 - 27,
					inner - titleX - 14,
					30,
					f.title,
					21,
					c.deep
				)
			)
			a.fit(
				a.label(
					pick,
					if p.warranty then "Covered by warranty" else "Pico Bay  /  Free listing",
					titleX,
					height / 2 + 3,
					inner - titleX - 14,
					25,
					f.bold,
					16,
					c.teal
				)
			)
		end
		local third = math.floor((inner - 20) / 3)
		if not p.warranty then
			a:button(
				panel,
				"Water",
				if small then "Water" else "Water damage",
				x + third + 10,
				h - 72,
				third,
				52,
				function()
					ui:send("post", "water")
				end,
				{ fill = c.sky, size = 19 }
			)
			a:button(
				panel,
				"Overhaul",
				"Overhaul",
				x + third * 2 + 20,
				h - 72,
				inner - third * 2 - 20,
				52,
				function()
					ui:send("post", "overhaul")
				end,
				{ fill = c.mint, size = 19 }
			)
		end
		a:button(
			panel,
			"Post",
			if p.warranty then "Invite back" elseif small then "Post" else "Post listing",
			x,
			h - 72,
			if p.warranty then inner else third,
			52,
			function()
				ui:send("post", Catalog.order[ui.focus])
			end,
			{ arrow = not small, primary = true, size = 19 }
		)
	end
end

function Counter.receipt(ui)
	local a, p = ui.kit, ui.state
	local r = p.receipt
	local short = ui.h < 475
	local w, h = math.min(428, ui.w - 26), math.min(if short then 385 else 495, ui.h - 18)
	local x = if ui.portrait or p.job.resale then (ui.w - w) / 2 else math.min(ui.w - w - 25, ui.w * 0.54)
	local sheet = a:sheet(a.root, "Receipt", x, (ui.h - h) / 2, w, h, c.paper, 17, true)
	local z = if short then 9 else 15
	local y = if short then 62 else 88
	a.icon(sheet, "bay", 18, z, if short then 44 else 54)
	a.label(
		sheet,
		if p.job.warranty then "Covered" elseif p.job.resale then "Phone sold" else "Paid in full",
		if short then 73 else 81,
		z,
		w - 149,
		if short then 44 else 54,
		f.display,
		if short then 26 else 30
	)
	a.fit(
		a.right(
			sheet,
			string.format("#%03d", p.job.id),
			w - 90,
			z,
			68,
			if short then 44 else 54,
			f.mono,
			17,
			c.gray
		)
	)
	a.dash(sheet, 21, y, w - 42)
	local line = if short then 23 else 33
	local rows = {
		{ if p.job.resale then "Buyer offer" else Catalog.faultTitle(p.job), r.base },
		{ "Care bonus", r.bonus },
	}
	if (r.allowance or 0) > 0 then
		table.insert(rows, { "Parts allowance", r.allowance })
		table.insert(rows, {
			Catalog.diagnostics.stock[p.job.grade].name .. (if p.job.shattered then " parts" else " part"),
			-r.cost,
		})
	end
	if (r.cleaning or 0) > 0 then
		table.insert(rows, { "Board cleaning", r.cleaning })
	end
	if (r.report or 0) + (r.material or 0) > 0 then
		table.insert(rows, {
			if r.report > 0 and r.material > 0
				then "Parts & report"
				elseif r.report > 0 then "CheckPrint report"
				else "Premium parts",
			r.report + r.material,
		})
	end
	local vip = r.vip or 0
	if r.tip + r.sales > vip then
		table.insert(rows, { "Shop sales & tips", r.tip + r.sales - vip })
	end
	if vip > 0 then
		table.insert(rows, { "VIP tip", vip })
	end
	if r.cases > 0 then
		table.insert(
			rows,
			{ if p.job.fitted then Catalog.accessories[p.job.request].name else "Case sale", r.cases }
		)
	end
	line = math.min(line, math.floor((h - y - (if short then 173 else 200)) / #rows))
	for i, item in rows do
		a.fit(
			a.label(sheet, item[1], 22, y + 5 + line * (i - 1), w - 146, line, f.body, if short then 17 else 19)
		)
		a.right(
			sheet,
			(if item[2] < 0 then "-$" else "$") .. math.abs(item[2]),
			w - 110,
			y + 5 + line * (i - 1),
			86,
			line,
			f.mono,
			math.min(line, 18)
		)
	end
	y += 12 + line * #rows
	a.dash(sheet, 21, y, w - 42)
	local size = if short then 42 else 60
	a.label(sheet, "+$" .. r.total, 23, y + 4, w - 140, size, f.display, if short then 30 else 39, c.teal)
	a.right(sheet, "+" .. r.xp .. " XP", w - 148, y + 4, 124, size, f.title, 23, c.teal)
	local bottom = h - 74
	local note = if p.job.warranty
		then "Warranty fulfilled. No charge."
		elseif p.job.resale then "Net profit  $"
			.. (r.total - p.job.cost)
			.. "   /   "
			.. p.flips
			.. (if p.flips == 1 then " resale" else " resales")
		elseif r.egg then "An egg is ready in Buddies!"
		elseif r.up then "Level " .. Catalog.level(p.xp) .. " reached!"
		elseif p.jobs == 1 then "One more job earns your first egg."
		else "Your balance is now $" .. p.cash .. "."
	a.center(
		sheet,
		note,
		15,
		y + size + 5,
		w - 30,
		bottom - y - size - 8,
		f.bold,
		if short then 16 else 19,
		c.gray,
		true
	)
	local nextX = 20
	local auto = (p.passes or {}).customers == true and p.settings.autoPost
	if (p.passes or {}).customers == true then
		local toggleW = math.min(155, (w - 52) / 2)
		a:button(
			sheet,
			"AutoPost",
			if auto then "Auto-post on" else "Auto-post off",
			20,
			h - 70,
			toggleW,
			50,
			function()
				ui:send("setting", "autoPost")
			end,
			{ fill = if auto then c.aqua else c.tan, size = 17 }
		)
		nextX += toggleW + 12
	end
	a:button(
		sheet,
		"NextJob",
		if auto then "Post next" else "Back to work",
		nextX,
		h - 70,
		w - nextX - 20,
		50,
		function()
			ui:send("next")
		end,
		{ primary = true, arrow = true }
	)
	if ui.celebrate then
		ui.celebrate = false
		a:burst(sheet, w / 2, y + 18)
	end
end

return Counter
