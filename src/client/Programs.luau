-- BayNet's program shelf and the fictional lights puzzle inside Bug Box.
local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Paper = require(script.Parent.Paper)
local PhoneStand = require(script.Parent.PhoneStand)
local c, f, U = Paper.c, Paper.f, UDim2.fromOffset
local bugs = Catalog.bugs
local Programs = {}

local function panel(ui, name, title, back, w, h, dark)
	local a, data = ui.kit, ui.state
	local shade = a.frame(a.root, "Shade", -240, -240, ui.w + 480, ui.h + 480, c.ink)
	shade.BackgroundTransparency = 0.55
	local box = a:sheet(
		a.root,
		name,
		(ui.w - w) / 2,
		(ui.h - h) / 2,
		w,
		h,
		if dark then c.dark else c.paper,
		20,
		not dark
	)
	local head = a.frame(box, "Title", 0, 0, w, 60, c.deep, 19)
	a.frame(head, "Trim", 0, 36, w, 24, c.deep)
	a:button(head, "Back", "", 9, 6, 48, 48, function()
		ui:go(back)
	end, { icon = "left", iconSize = 21, fill = c.pine, color = c.paper, border = false })
	a.fit(a.label(head, title, 67, 0, w - 256, 60, f.display, 27, c.paper), 15)
	a.icon(head, "coin", w - 174, 15, 31)
	a.fit(a.label(head, "$" .. data.cash, w - 138, 0, 76, 60, f.title, 22, c.lemon))
	a:button(head, "Close", "", w - 57, 6, 48, 48, function()
		ui:go()
	end, { icon = "close", iconSize = 20, fill = c.pine, color = c.paper, border = false })
	return box
end

function Programs.shop(ui)
	local a, data, apps = ui.kit, ui.state, ui.page == "apps"
	local order = if apps then Catalog.software else Catalog.kits
	local w = math.min(680, ui.w - 24)
	local narrow = w < 526
	local row = if narrow then 129 else 113
	local h = math.min(ui.h - 18, 114 + #order * row)
	local p = panel(
		ui,
		if apps then "Programs" else "Outfitters",
		if apps then "Programs" else "Supplies",
		if apps then "computer" else "map",
		w,
		h,
		false
	)
	local band = a.frame(p, "Subhead", 0, 60, w, 38, c.mint)
	local copy = if apps
		then "BayNet  /  One-time purchases with workshop cash"
		else "Pier Supply  /  The best kit you own applies to every new job."
	a.fit(a.label(band, copy, 17, 0, w - 34, 38, f.bold, 17, c.teal), 14)
	local list = Instance.new("ScrollingFrame")
	list.Name = "Shelf"
	list.Size = U(w - 10, h - 105)
	list.Position = U(5, 98)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.ScrollBarImageColor3 = c.teal
	list.CanvasSize = U(0, #order * row + 4)
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = p
	local reset
	for i, key in ipairs(order) do
		local item = Catalog.item(key)
		local y = (i - 1) * row
		local bw = if narrow then 106 else 126
		local bx = w - bw - 29
		local by = y + (if narrow then 10 else (row - 51) / 2)
		local icon = if narrow then 44 else 72
		local art = a.frame(
			list,
			key,
			13,
			y + (if narrow then 10 else (row - icon) / 2),
			icon,
			icon,
			if i % 2 == 1 then c.cream else c.mint,
			14
		)
		a.icon(art, key, icon * 0.1, icon * 0.1, icon * 0.8)
		local tx = icon + 26
		local tw = bx - tx - 9
		a.fit(a.label(list, item.name, tx, y + 10, tw, 32, f.title, 23, c.ink), 16)
		if narrow then
			a.fit(
				a.label(
					list,
					if data.owned[key] then "Installed" else "Level " .. item.level,
					tx,
					y + 38,
					tw,
					20,
					f.bold,
					15,
					c.teal
				),
				13
			)
		end
		a.label(
			list,
			item.detail,
			if narrow then 14 else tx,
			y + (if narrow then 60 else 42),
			if narrow then w - 38 else tw,
			61,
			f.body,
			if narrow then 16 else 17,
			c.gray,
			nil,
			true
		)
		local reason = Catalog.lock(data, key)
		if data.owned[key] then
			local active = key == "bugbox" or key == "exchange" or (key == "report" and data.lastReport ~= nil)
			local label = if key == "bugbox"
				then (if data.lab then "Resume" else "Open")
				elseif key == "exchange" then "Market"
				elseif key == "report" and active then "View report"
				elseif key == "precision" and data.owned.master then "Owned"
				else "Active"
			a:button(
				list,
				"Open" .. key,
				label,
				bx,
				by,
				bw,
				51,
				if active
					then function()
						ui:go(if key == "bugbox" then "lab" elseif key == "report" then "report" else "market")
					end
					else nil,
				{
					fill = if active then c.aqua else c.mint,
					icon = if active then nil else "check",
					iconSize = 18,
					color = c.deep,
					size = 18,
				}
			)
		elseif reason then
			a.center(list, "$" .. item.price, bx, by - 2, bw, 26, f.title, 20, c.ink)
			a.fit(a.center(list, reason, bx - 2, by + 24, bw + 4, 24, f.bold, 15, c.rust), 12)
		else
			local buy, caption
			buy = a:button(list, "Buy" .. key, "$" .. item.price, bx, by, bw, 51, function()
				if buy:GetAttribute("Tint") then
					ui.purchase = key
					ui:send("buy", key)
					return
				end
				if reset then
					reset()
				end
				buy:SetAttribute("Tint", c.aqua)
				caption.Text = "Confirm"
				a:tween(buy, 0.1, { BackgroundColor3 = c.aqua })
				reset = function()
					buy:SetAttribute("Tint", nil)
					caption.Text = "$" .. item.price
					a:tween(buy, 0.1, { BackgroundColor3 = c.gold })
				end
			end, { size = 19 })
			caption = buy:FindFirstChildOfClass("TextLabel")
		end
		if i < #order then
			a.dash(list, 17, y + row - 1, w - 44)
		end
	end
end

function Programs.report(ui)
	local a, data = ui.kit, ui.state
	local draft = data.phase == "fixed"
	local job = if draft then data.job else data.lastReport
	local w, h = math.min(570, ui.w - 24), math.min(450, ui.h - 20)
	local p = panel(ui, "Report", "CheckPrint", if draft then "computer" else "apps", w, h, false)
	local top = if h < 405 then 146 else 173
	local side = top - 75
	local phone = a.view(p, "Phone", 10, 68, side, side)
	phone:SetAttribute("Still", a.still == true)
	PhoneStand.mount(phone, job)
	local x = side + 18
	local room = w - x - 16
	local y = (top + 60) / 2 - 34
	local owner = Catalog.customers[job.customer].name
	local part = if job.material == "master"
		then "Master"
		elseif job.material == "precision" then "Precision"
		else "Standard"
	a.fit(a.label(p, string.format("#%03d  /  %s", job.id, owner), x, y, room, 19, f.mono, 16, c.teal))
	a.fit(a.label(p, Catalog.devices.identify(job).title, x, y + 18, room, 32, f.title, 24, c.ink))
	a.fit(
		a.label(
			p,
			Catalog.faults[job.fault].title .. "  /  " .. part .. " parts",
			x,
			y + 50,
			room,
			20,
			f.body,
			17,
			c.gray
		)
	)
	a.dash(p, 19, top, w - 38)
	local row = (h - top - 79) / 3
	for i, check in Catalog.checklist[job.fault] do
		local dy = top + (i - 1) * row + 6
		local line = a.frame(p, "Check" .. i, 19, dy, w - 38, row - 4, c.mint, 10)
		a.icon(line, "check", 12, (row - 26) / 2, 22, c.teal)
		a.fit(a.label(line, check, 44, 0, w - 153, row - 4, f.bold, 19, c.deep))
		a.right(line, "PASS", w - 116, 0, 61, row - 4, f.mono, 16, c.teal)
	end
	a:button(
		p,
		"Done",
		if draft then "Back to message" else "Back to Programs",
		19,
		h - 63,
		w - 38,
		46,
		function()
			ui:go(if draft then "computer" else "apps")
		end,
		{ primary = true, icon = if draft then "mail" else "apps" }
	)
end

local function samples(ui, p, w, h)
	local a, d = ui.kit, ui.state
	local available = d.jobs - d.claims
	local compact = h < 405
	local headline = if available > 0 then "Install a test virus" else "Try a practice run"
	a.fit(a.label(p, headline, 19, 66, w - 38, if compact then 37 else 44, f.title, 25, c.paper))
	local detail = if available > 0
		then "Lab phone only. Clear the grid to claim a bounty."
		else "Each customer pickup earns one paid lab run."
	a.fit(a.label(p, detail, 19, if compact then 100 else 107, w - 38, 28, f.body, 17, c.mint))
	local top = if compact then 135 else 155
	local bottom = h - 48
	local column = (w - 28) / 3
	for i, strain in ipairs(bugs.strains) do
		local x = 14 + (i - 1) * column
		local color = Color3.fromHex(strain.color)
		local width = column - 8
		local height = bottom - top
		local b = a:target(p, strain.key, x + 4, top, width, height, c.deep, 16, function()
			ui:send("sample", strain.key)
		end, i == 1)
		a.outline(b, 2, color)
		local side = math.min(width * 0.61, height * 0.44, 105)
		local art = a.icon(b, strain.key, (width - side) / 2, 8, side, c.ink)
		if art and not a.still then
			art.Rotation = if i == 2 then 6 else -6
			a:tween(art, 0.45, { Rotation = 0 })
		end
		a.fit(a.center(b, strain.name, 3, height * 0.46, width - 6, 29, f.title, 20, c.paper), 13)
		a.fit(
			a.center(
				b,
				if available > 0 then "$" .. strain.reward .. "  ·  " .. strain.xp .. " XP" else "Practice",
				4,
				height * 0.46 + 28,
				width - 8,
				22,
				f.bold,
				16,
				color
			),
			12
		)
		local ctl = a.frame(b, "Install", 7, height - 43, width - 14, 35, color, 10)
		a.center(ctl, "Install", 0, 0, width - 14, 35, f.title, 17, c.ink)
	end
	a.fit(
		a.center(
			p,
			if available > 0
				then available .. (if available == 1 then " bounty" else " bounties") .. " left  /  One per pickup"
				else "Practice pays no cash or XP.",
			10,
			h - 45,
			w - 20,
			41,
			f.bold,
			16,
			c.aqua
		)
	)
end

local function result(ui, p, w, h)
	local a, outcome = ui.kit, ui.state.result
	local strain = bugs.strains[outcome.which]
	local middle = math.floor(h * 0.49)
	a.icon(p, "check", w / 2 - 33, middle - 86, 66, c.aqua)
	a.fit(a.center(p, strain.name .. " cleared", 16, middle - 19, w - 32, 46, f.display, 32, c.paper))
	local text = outcome.turns
		.. " taps  /  "
		.. (
			if outcome.cash > 0
				then "+$" .. outcome.cash .. "  ·  +" .. outcome.xp .. " XP"
				else "Practice complete"
		)
	a.fit(a.center(p, text, 16, middle + 35, w - 32, 33, f.title, 22, c.lemon))
	a:button(p, "Again", "Choose another sample", 20, h - 73, w - 40, 53, function()
		ui.showResult = false
		ui:redraw()
	end, { primary = true, arrow = true })
	if ui.labBurst then
		ui.labBurst = nil
		a:burst(p, w / 2, middle)
	end
end

local function grid(ui, p, w, h)
	local a, d, lab = ui.kit, ui.state, ui.state.lab
	local strain = bugs.strains[lab.which]
	local tone = Color3.fromHex(strain.color)
	local compact = w < 485
	local span = math.floor(math.min(w * (if compact then 0.56 else 0.49), h - 113))
	local x = math.max(20, math.floor((w * 0.52 - span) / 2))
	local y = math.floor((h + 57 - span) / 2)
	local screen = a.frame(p, "LabPhone", x - 7, y - 20, span + 14, span + 40, c.ink, 24)
	a.outline(screen, 2.5, c.aqua)
	a.frame(screen, "Lens", span / 2 - 15, 6, 43, 7, c.dark, 4)
	a.frame(screen, "Home", span / 2 - 25, span + 27, 65, 4, c.mint, 2)
	local spacing = span / 3
	local side = spacing - 6
	local hint = if ui.reveal and d.owned.report then bugs.hint(lab) else nil
	for index = 1, 9 do
		local on = bugs.lit(lab.board, index)
		local btn = a:target(
			screen,
			"Tile" .. index,
			10 + ((index - 1) % 3) * spacing,
			23 + math.floor((index - 1) / 3) * spacing,
			side,
			side,
			if on then tone else c.deep,
			12,
			function()
				ui:send("tile", bugs.code(lab, index))
			end
		)
		if on then
			local icon = a.icon(btn, strain.key, side * 0.1, side * 0.1, side * 0.8, c.ink)
			if icon and not a.still and ui.tilePressed then
				icon.Rotation = -14
				a:tween(icon, 0.2, { Rotation = 0 })
			end
		else
			a.frame(btn, "Pixel", side / 2 - 4, side / 2 - 4, 8, 8, c.aqua, 4)
		end
		if index == hint then
			a.outline(btn, 4, c.lemon)
		end
	end
	local tx = x + span + (if compact then 15 else 29)
	local tw = w - tx - 16
	a.fit(a.label(p, strain.name, tx, 74, tw, 33, f.display, 26, tone), 15)
	a.fit(a.label(p, lab.turns .. " taps", tx, 107, tw, 24, f.mono, 17, c.mint))
	local text = if compact
		then "Flip a tile and its neighbors. Clear all bugs."
		else "Tap a tile to flip it and the tiles above, below and beside it. Clear every bug."
	local instructions =
		a.label(p, text, tx, 137, tw, h - 264, f.body, if compact then 15 else 18, c.paper, nil, true)
	if instructions.Size.Y.Offset < 92 then
		instructions.Text = "Flip a tile and its neighbors. Clear every bug."
	end
	if d.owned.report then
		a:button(p, "Hint", if hint then "Hint shown" else "Show hint", tx, h - 118, tw, 43, function()
			ui.reveal = not ui.reveal
			ui:redraw()
		end, { fill = c.aqua, size = 17 })
	else
		a.fit(
			a.label(
				p,
				if d.jobs > d.claims then "$" .. strain.reward .. " reward" else "Practice",
				tx,
				h - 112,
				tw,
				36,
				f.title,
				18,
				c.lemon
			),
			14
		)
	end
	a:button(p, "Eject", "Eject", tx, h - 64, tw, 43, function()
		ui:send("eject", tostring(lab.id))
	end, { fill = c.cream, size = 17 })
	if ui.installClip and not a.still then
		local shutter = a.frame(screen, "Install", 3, 15, span + 8, span + 10, c.dark, 12, 5)
		a.icon(shutter, strain.key, (span + 8) / 2 - 37, span / 2 - 67, 74, c.ink)
		a.fit(a.center(shutter, "Installing sample", 6, span / 2 + 11, span - 4, 32, f.title, 19, c.paper))
		local track = a.frame(shutter, "Progress", 17, span / 2 + 52, span - 26, 8, c.deep, 4)
		local fill = a.frame(track, "Bar", 0, 0, 2, 8, tone, 4)
		a:tween(fill, 0.72, { Size = U(span - 26, 8) }, Enum.EasingStyle.Linear)
		task.delay(0.8, function()
			shutter:Destroy()
		end)
		shutter.Active = true
	end
	ui.installClip, ui.tilePressed = nil, nil
end

function Programs.lab(ui)
	local w, h = math.min(630, ui.w - 24), math.min(452, ui.h - 18)
	local p = panel(ui, "BugBox", "Bug Box", "apps", w, h, true)
	if ui.state.lab then
		grid(ui, p, w, h)
	elseif ui.showResult and ui.state.result then
		result(ui, p, w, h)
	else
		samples(ui, p, w, h)
	end
end
return Programs
