local market = game:GetService("MarketplaceService")
local player = game:GetService("Players").LocalPlayer
local preview = game:GetService("RunService"):IsStudio() or game.GameId == 0
local Catalog = require(game:GetService("ReplicatedStorage").Shared.PassCatalog)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local Boutique = {}

-- Tiny bench samples use the same swatches as the repair mat.
local function sample(card, spec, w, h)
	local deep, mat = Color3.fromHex(spec.deep), Color3.fromHex(spec.mat)
	local accent, light = Color3.fromHex(spec.accent), Color3.fromHex(spec.light)
	local panel = Paper.frame(card, "Mat", 8, 8, w, h, mat, 10)
	Paper.outline(panel, 2, deep)
	local size = math.min(h - 6, w * 0.42)
	local x, y = (w - size) / 2, (h - size) / 2
	for i = 1, math.floor(w / 10) - 1 do
		local mark = Paper.frame(panel, "Tick", i * 10, 2, 2, if i % 5 == 0 then 8 else 4, light, 1)
		mark.BackgroundTransparency = 0.45
	end
	Paper.frame(panel, "Tray", 7, h * 0.32, w * 0.19, h * 0.53, deep, 6)
	Paper.icon(panel, "driver", 7, h * 0.32, math.min(w * 0.19, h * 0.53), light)
	local phone =
		Paper.frame(panel, "Phone", x + size * 0.22, y + size * 0.05, size * 0.56, size * 0.9, deep, 8)
	phone.Rotation = 11
	Paper.outline(phone, 2, light)
	Paper.frame(phone, "Speaker", size * 0.18, size * 0.06, size * 0.2, 2, accent, 2)
	Paper.icon(phone, "star", size * 0.08, size * 0.25, size * 0.4, accent)
	for i, color in ipairs({ deep, accent, light }) do
		local side = math.min(w * 0.098, h * 0.26)
		local dot = Paper.frame(
			panel,
			"Swatch",
			w * 0.79 + (i - 2) * side * 0.75,
			(h - side) * 0.56,
			side,
			side,
			color,
			side
		)
		Paper.outline(dot, 1, deep)
	end
end

local function offer(ui, card, key, w, y, active, perk)
	local a, spec = ui.kit, Catalog[key]
	local access = (ui.state.passes or {})[key]
	local function button(label, callback, fill)
		return a:button(card, key, label, 9, y, w - 18, 50, callback, {
			fill = fill,
			size = 19,
			min = 12,
			color = if fill then c.ink else nil,
		})
	end
	if perk and access == true then
		if key == "customers" then
			local auto = ui.state.settings.autoPost
			button(if auto then "Auto-post on" else "Auto-post off", function()
				ui:send("setting", "autoPost")
			end, if auto then c.aqua else c.tan)
		else
			button("Active", nil, c.mint)
		end
	elseif active then
		button("In use", nil, c.mint)
	elseif not perk and (preview or access == true) then
		button(if preview then "Try free" else "Equip", function()
			ui:send("finish", key)
		end, c.gold)
	elseif preview or access ~= false or type(spec.id) ~= "number" or spec.id <= 0 or spec.id % 1 ~= 0 then
		button("Unavailable")
	else
		local loading = button("Checking…")
		task.spawn(function()
			local ok, info = pcall(function()
				return market:GetProductInfoAsync(spec.id, Enum.InfoType.GamePass)
			end)
			if not card:IsDescendantOf(game) then
				return
			end
			loading:Destroy()
			local price = ok and info and info.IsForSale and info.PriceInRobux
			if type(price) ~= "number" or price <= 0 or price % 1 ~= 0 then
				button("Unavailable")
				return
			end
			button("Buy · " .. price .. " Robux", function()
				local prompted = pcall(function()
					market:PromptGamePassPurchase(player, spec.id)
				end)
				if not prompted then
					ui:notice("Roblox could not open the purchase window.")
				end
			end, c.gold)
		end)
	end
end

local function themes(ui, p, w, h)
	local a = ui.kit
	local width, height = (w - 46) / 2, h - 160
	local finish = ui.state.settings.finish
	for i, key in ipairs({ "sunset", "deepsea" }) do
		local spec = Catalog[key]
		local active = finish == key and (preview or (ui.state.passes or {})[key] == true)
		local card = a.frame(p, key, 16 + (i - 1) * (width + 14), 89, width, height, c.cream, 14)
		a.outline(card, if active then 3 else 1.5, if active then c.teal else c.rule)
		sample(card, spec, width - 16, height - 150)
		a.fit(a.center(card, spec.name, 5, height - 136, width - 10, 26, f.title, 22), 15)
		a.center(
			card,
			spec.description,
			7,
			height - 111,
			width - 14,
			50,
			f.body,
			if width < 190 then 14 else 17,
			c.gray,
			true
		)
		offer(ui, card, key, width, height - 59, active)
	end
	local classic = not finish or finish == "classic"
	a:button(
		p,
		"Classic",
		if classic then "Classic · In use" else "Use classic",
		16,
		h - 60,
		w - 32,
		48,
		if classic
			then nil
			else function()
				ui:send("finish", "classic")
			end,
		{ fill = if classic then c.mint else c.tan, color = c.ink, size = 18 }
	)
end

local function perks(ui, p, w, h)
	local a = ui.kit
	local width, height = w - 32, (h - 117) / 2
	local compact = width < 420
	local actionW = if compact then 146 else 190
	for i, key in ipairs({ "customers", "vip" }) do
		local spec = Catalog[key]
		local owned = (ui.state.passes or {})[key] == true
		local card = a.frame(p, key, 16, 89 + (i - 1) * (height + 12), width, height, c.cream, 14)
		a.outline(card, if owned then 2.5 else 1.5, if owned then c.teal else c.rule)
		local left = 13
		if not compact then
			local badge = a.frame(card, "Badge", left, 12, 46, 46, if i == 1 then c.sky else c.gold, 23)
			a.icon(badge, if i == 1 then "clock" else "star", 6, 6, 34, c.deep)
			left += 56
		end
		local titleW = width - left - actionW
		a.fit(a.label(card, spec.name, left, 6, titleW, 32, f.display, 25), 16)
		local status = if owned then (if preview then "Preview" else "Owned") else "Game pass"
		a.label(card, status, left, 35, titleW, 22, f.bold, 15, c.teal)
		local action = a.frame(card, "Action", width - actionW, 9, actionW, 50)
		offer(ui, action, key, actionW, 0, false, true)
		a.dash(card, 13, 66, width - 26)
		local size = if height < 130 then 15 elseif compact then 17 else 19
		a.label(card, spec.description, 13, 69, width - 26, height - 73, f.body, size, c.gray, nil, true)
	end
end

function Boutique.draw(ui)
	local a = ui.kit
	local w, h = math.min(600, ui.w - 24), math.min(426, ui.h - 18)
	local shade = a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark)
	shade.BackgroundTransparency = 0.46
	local p = a:sheet(a.root, "Boutique", (ui.w - w) / 2, (ui.h - h) / 2, w, h, c.paper, 21, true)
	local tabW = (w - a:touchSize(46) - 48) / 2
	for i, name in ipairs({ "Perks", "Themes" }) do
		local selected = (ui.boutiqueTab or "Perks") == name
		local function switch()
			ui:go("boutique", name)
		end
		a:button(p, name, name, 16 + (i - 1) * (tabW + 10), 10, tabW, 46, if selected then nil else switch, {
			fill = if selected then c.deep else c.cream,
			color = if selected then c.paper else c.ink,
			size = 21,
			border = false,
		})
	end
	a:cross(p, w, function()
		ui:go()
	end, c.tan)
	local note = if preview
		then "Studio preview · Free for this session"
		elseif ui.boutiqueTab == "Themes" then "Workbench themes · Buy once, keep forever"
		else "Permanent perks · One-time purchase"
	a.fit(a.label(p, note, 18, 59, w - 36, 24, f.bold, 16, c.teal), 12)
	if ui.boutiqueTab == "Themes" then
		themes(ui, p, w, h)
	else
		perks(ui, p, w, h)
	end
end

return Boutique
