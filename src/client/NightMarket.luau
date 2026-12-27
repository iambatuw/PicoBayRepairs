local Stock = require(game:GetService("ReplicatedStorage").Shared.NightStock)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local NightMarket = {}

-- Half sprites, mirrored down the middle. Bright pixels, shadows and highlights
-- are kept separate so a stamp has exactly the same colors on a pickup screen.
local sprites = {
	crab = {
		colors = { c.coral, Color3.fromHex("CC4160"), c.lemon },
		rows = {
			".........",
			".........",
			"..a......",
			".ha.a....",
			"haa.a.ww.",
			"haaah.wd.",
			".aass.aa.",
			"..sa.ahhh",
			"...aaaaaa",
			".aaaaaaaa",
			"a..aahhad",
			"..aasaaad",
			".a..saaaa",
			"...a.ssss",
			"..s...s..",
			"..s....s.",
			".........",
			".........",
		},
	},
	moth = {
		colors = { Color3.fromHex("D1ACFF"), Color3.fromHex("8960D6"), c.gold },
		rows = {
			".........",
			".....h...",
			".aa...h..",
			"ahha...h.",
			"ahaaa..aa",
			"aasssawww",
			".aswhswdw",
			".aswhsaaw",
			"..assassh",
			"...aaassa",
			"..ssaassh",
			".sahhasaa",
			".saahasah",
			"..saaa..a",
			"...ss...s",
			"....a....",
			"....h....",
			".........",
		},
	},
	squid = {
		colors = { c.aqua, Color3.fromHex("2E9BAD"), c.lemon },
		rows = {
			"........h",
			".......ha",
			"......haa",
			".....haaa",
			"....ahaaa",
			"...aaaaaa",
			"..aaaawww",
			"...aawwwd",
			"....awhdd",
			"....saaww",
			".h..aaaaa",
			".a.aasasa",
			"..aa.s.as",
			"....a..a.",
			"...a.h.a.",
			"...s.a..s",
			"......s..",
			".........",
		},
	},
}

function NightMarket.tint(key)
	return sprites[key].colors[1]
end

function NightMarket.art(a, parent, key, x, y, size)
	local sprite = sprites[key]
	local palette =
		{ a = sprite.colors[1], s = sprite.colors[2], h = sprite.colors[3], w = c.white, d = c.dark }
	local art = a.frame(parent, "Stamp_" .. key, x, y, size, size)
	-- One rectangle per color run, with shared pixel edges at every scale.
	for i, half in ipairs(sprite.rows) do
		local row = half .. string.reverse(half)
		local start = 1
		while start <= #row do
			local tone = row:sub(start, start)
			local stop = start + 1
			while row:sub(stop, stop) == tone do
				stop += 1
			end
			if palette[tone] then
				local run = a.frame(art, "Ink", 0, 0, 0, 0, palette[tone])
				run.Position = UDim2.fromScale((start - 1) / #row, (i - 1) / #sprite.rows)
				run.Size = UDim2.fromScale((stop - start) / #row, 1 / #sprite.rows)
			end
			start = stop
		end
	end
	return art
end

-- Each creature changes the simulated handset's boot animation. No assets
-- or programs are loaded when the player makes a selection.
function NightMarket.screen(a, host, key, still)
	local tint = NightMarket.tint(key)
	local face = a.frame(host, "Boot", 0, 0, 180, 320, c.dark)
	face.ClipsDescendants = true
	local charge = a.frame(face, "Charge", 100, 33, 56, 10, tint, 4)
	local glyph = NightMarket.art(a, face, key, 10, 76, 160)
	local band = a.frame(face, "Scan", 0, 54, 180, 4, tint)
	band.BackgroundTransparency = 0.5
	a.center(face, "PICO OS", 0, 254, 180, 36, f.mono, 22, tint)
	if still then
		return
	end
	local ticks = 0
	task.defer(function()
		while face.Parent and face:IsDescendantOf(game) do
			local t = ticks / 20
			local wobble = math.sin(t * math.pi * 2)
			local phase = t % 2 / 2
			local jump = if ticks % 19 == 1 then 9 else 0
			band.Position = UDim2.fromOffset(0, 55 + phase * 184)
			glyph.Position = UDim2.fromOffset(10 + jump, 76 + wobble * 7)
			if key == "crab" then
				charge.Size = UDim2.fromOffset(56 - 48 * phase, 10)
			elseif key == "moth" then
				face.BackgroundColor3 = c.dark:Lerp(tint, 0.14 * (1 + wobble))
			else
				band.Size = UDim2.fromOffset(180, 4 + 35 * phase)
				glyph.Rotation = wobble * 9
			end
			ticks += 1
			task.wait(0.05)
		end
	end)
end

local function display(a, card, key, i, narrow)
	local w, h = if narrow then 118 else 198, if narrow then 124 else 149
	local tube = a.frame(card, "Preview", 10, 10, w, h, c.dark, 12)
	local tint = NightMarket.tint(key)
	for line = 1, math.floor((h - 8) / 7) do
		a.frame(tube, "Scan", 6, line * 7, w - 12, 1, tint).BackgroundTransparency = 0.91
	end
	for n = 1, 5 do
		local x = if n % 2 == 1 then w - 23 else 9
		local y = 12 + (i * 41 + n * 29) % (h - 25)
		a.frame(tube, "Noise", x, y, 6 + n, 3, tint).BackgroundTransparency = 0.32
	end
	local size = if narrow then 90 else 126
	local x, y = (w - size) / 2, (h - size) / 2
	local stamp = NightMarket.art(a, tube, key, x, y, size)
	if not a.still then
		stamp.Position = UDim2.fromOffset(x, y + 7)
		a:tween(stamp, 0.16 + 0.07 * i, { Position = UDim2.fromOffset(x, y) })
	end
	if not narrow then
		a.label(tube, "0" .. i, 10, 7, 28, 17, f.mono, 14, tint)
	end
end

local function cardFor(ui, panel, i, key, narrow, fixed)
	local a, p = ui.kit, ui.state
	local item, tint = Stock.items[key], NightMarket.tint(key)
	local x, y = if narrow then 16 else 20 + (i - 1) * 232, if narrow then 129 + (i - 1) * 156 else 114
	local width, height = if narrow then 376 else 218, if narrow then 144 else 320
	local card = a.frame(panel, key, x, y, width, height, c.ink, 16)
	local owned = p.nightBugs[key]
	a.outline(card, if owned then 2 else 1, if owned then tint else c.gray)
	display(a, card, key, i, narrow)
	local left = if narrow then 140 else 13
	local inner = width - left - 13
	a.label(card, item.name, left, if narrow then 6 else 165, inner, 33, f.display, 24, tint)
	a.label(card, item.detail, left, if narrow then 36 else 199, inner, 44, f.body, 17, c.paper, nil, true)
	local callback, text
	if fixed then
		if p.job.bug then
			text = if p.job.bug == key then "Stamped" else "Unavailable"
		elseif owned then
			text = "Install"
			callback = function()
				ui:send("nightStamp", key)
			end
		else
			text = "Not owned"
		end
	elseif owned then
		text = "In collection"
	elseif p.cash < item.price then
		text = "$" .. item.price .. "  ·  Need $" .. (item.price - p.cash)
	else
		text = "Buy  $" .. item.price
		callback = function()
			ui:send("nightBuy", key)
		end
	end
	a:button(card, "Action_" .. key, text, left, height - 61, inner, 49, callback, {
		fill = if callback then tint else c.dark,
		color = if callback then c.dark elseif owned then tint else c.sky,
		border = false,
		size = 18,
	})
end

function NightMarket.show(ui)
	local a, p = ui.kit, ui.state
	local fixed = p.phase == "fixed"
	local narrow = ui.h > ui.w * 1.1
	local w, h = if narrow then 408 else 722, if narrow then 663 else 516
	local shade = a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark)
	shade.BackgroundTransparency = 0.32
	local holder = a.frame(a.root, "BlackMarket", 0, 0, w, h)
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = math.min(1.15, (ui.w - 24) / w, (ui.h - 24) / h)
	scale.Parent = holder
	local panel = a:sheet(holder, "Night", 0, 0, w, h, c.dark, 21, false)
	local pad = if narrow then 16 else 20
	local title = if fixed then "Virus library" else "Black Market"
	a.label(panel, title, pad, 10, w - 172, 52, f.display, if narrow then 29 else 35, c.paper)
	local count = 0
	for _, key in ipairs(Stock.order) do
		if p.nightBugs[key] then
			count += 1
		end
	end
	a.fit(
		a.right(
			panel,
			if fixed then count .. " / 3 owned" else "$" .. p.cash,
			w - 149,
			14,
			127,
			44,
			f.title,
			22,
			c.gold
		)
	)
	a.label(
		panel,
		if fixed
			then "Pick one glitch for this phone. Your copy stays in the library."
			else "Buy a fictional virus once. Install it from the pickup message after a repair.",
		pad,
		58,
		w - 2 * pad,
		if narrow then 53 else 35,
		f.body,
		18,
		c.mint,
		nil,
		true
	)
	for i, key in ipairs(Stock.order) do
		cardFor(ui, panel, i, key, narrow, fixed)
	end
	local bw = if narrow then 191 else 227
	local footer = h - 66
	a.fit(
		a.label(
			panel,
			if fixed then "Optional  /  Free" else count .. " of 3 collected",
			pad,
			footer,
			w - bw - 3 * pad,
			49,
			f.mono,
			16,
			c.sky
		)
	)
	a:button(
		panel,
		"Back",
		if fixed and not p.job.bug then "Skip installation" else "Back to BayNet",
		w - bw - pad,
		footer,
		bw,
		49,
		function()
			ui:go("computer")
		end,
		{ fill = c.cream, border = false, size = 19, primary = true }
	)
end

return NightMarket
