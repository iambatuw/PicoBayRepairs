local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Cast = require(script.Parent.Cast)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local U = UDim2.fromOffset
local Desk = {}

local function header(ui, w, h, name, title, style)
	local screen = ui.kit
	local panel =
		screen:sheet(screen.root, name, (ui.w - w) / 2, (ui.h - h) / 2, w, h, style or c.paper, 21, true)
	local titleWidth = w - (if name == "UpgradeDesk" then 224 elseif name == "Logbook" then 204 else 99)
	screen.fit(screen.label(panel, title, 20, 12, titleWidth, 44, f.display, 30), 19)
	screen:cross(panel, w, function()
		ui:go()
	end, c.tan)
	return panel
end

local function dim(ui)
	local curtain = Paper.frame(ui.kit.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark)
	curtain.BackgroundTransparency = 0.46
end

function Desk.settings(ui)
	dim(ui)
	local a = ui.kit
	local w = math.min(470, ui.w - 26)
	local h = 314
	local p = header(ui, w, h, "Preferences", "Settings")
	for i, row in ipairs({ { "quiet", "Sound effects" }, { "still", "Reduce motion" } }) do
		local enabled = if row[1] == "quiet" then not ui.state.settings.quiet else ui.state.settings.still
		local y = 80 + (i - 1) * 67
		a.label(p, row[2], 24, y, w - 163, 50, f.bold, 21)
		a:button(p, row[1], if enabled then "On" else "Off", w - 126, y, 101, 48, function()
			ui:send("setting", row[1])
		end, { fill = if enabled then c.aqua else c.tan, icon = if enabled then "check" else nil })
	end
	a.dash(p, 22, 219, w - 44)
	local text = if ui.state.saving
		then "Progress saves automatically on this server."
		else "Studio playtest. Progress lasts until you stop Play."
	a.label(p, text, 24, 230, w - 48, 61, f.body, 18, c.gray, nil, true)
end

local function counter(a, p, state, w)
	local cash = a.frame(p, "Wallet", w - 200, 11, 115, 44, c.lemon, 12)
	a.icon(cash, "coin", 8, 8, 28)
	a.fit(a.label(cash, "$" .. state.cash, 42, 0, 67, 44, f.title, 21))
end

local function tabBar(ui, p, w, y)
	local a = ui.kit
	local width = (w - 40) / 3
	local strip = a.frame(p, "Sections", 20, y, w - 40, 49, c.tan, 12)
	for i, tab in ipairs({ "Tools", "Shop", "Team" }) do
		local active = ui.tab == tab
		local x = (i - 1) * width
		if active then
			a.frame(strip, "Selection", x + 3, 3, width - 6, 43, c.deep, 10)
		else
			a:target(strip, tab, x, 0, width, 49, nil, nil, function()
				ui.tab = tab
				ui:redraw()
			end)
		end
		a.center(strip, tab, x, 0, width, 49, f.title, 19, if active then c.paper else c.ink)
	end
end

local staff = {
	clerk = {
		portrait = 9,
		role = "Clerk",
		station = "Pickup desk · Right",
		benefit = "Faster visits and $18 extra per sale.",
		backdrop = c.lemon,
	},
	tech = {
		portrait = 10,
		role = "Technician",
		station = "Parts bench · Left",
		benefit = "Removes and refits two screws per job.",
		backdrop = c.sky,
	},
}

local function staffRow(a, list, key, y, w, row, narrow, hired)
	local member, item = staff[key], Catalog.goods[key]
	local size = if narrow then 72 else math.min(102, row - 24)
	local top = if narrow then 9 else (row - size) / 2
	local photo = a.view(list, item.name, 13, y + top, size, size, member.backdrop)
	a.outline(photo, 2, c.ink)
	Cast.portrait(photo, member.portrait)
	local x = size + 27
	local width = w - x - (if narrow then 38 else 190)
	local name = item.name .. " · " .. member.role
	a.fit(a.label(list, name, x, y + top, width, 29, f.title, 23), 15)
	a.fit(a.label(list, member.station, x, y + top + 28, width, 22, f.bold, 17, c.teal))
	if narrow then
		a.fit(a.label(list, member.benefit, 12, y + 85, w - 45, 27, f.body, 17, c.gray), 12)
	else
		a.label(list, member.benefit, x, y + top + 50, width, 48, f.body, 17, c.gray, nil, true)
	end
	local text = if hired then "Paid $" .. item.price else "Lv. " .. item.level .. " · One-time fee"
	if narrow then
		a.label(list, text, x, y + top + 49, width, 22, f.bold, 15, c.gray)
	else
		a.fit(a.center(list, text, w - 174, y + (row - 50) / 2 - 26, 139, 22, f.bold, 15, c.gray))
	end
end

function Desk.upgrade(ui)
	dim(ui)
	local a, data = ui.kit, ui.state
	local w = math.min(650, ui.w - 24)
	local short = ui.h < 480
	local narrow = w < 505
	local row = if narrow then 122 elseif short then math.clamp(math.floor((ui.h - 150) / 3), 70, 77) else 98
	local team = ui.tab == "Team"
	if team then
		row = if narrow then 178 else 132
	end
	local h = math.min(ui.h - 20, 135 + #Catalog.shelves[ui.tab] * row)
	local p = header(ui, w, h, "UpgradeDesk", "Upgrades")
	counter(a, p, data, w)
	tabBar(ui, p, w, 65)
	local list = Instance.new("ScrollingFrame")
	list.Name = "Items"
	list.Size = U(w - 20, h - 130)
	list.Position = U(10, 122)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.ScrollBarImageColor3 = c.teal
	list.CanvasSize = U(0, row * #Catalog.shelves[ui.tab])
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = p
	local cancelConfirm
	for i, key in ipairs(Catalog.shelves[ui.tab]) do
		local spec = Catalog.goods[key]
		local y = (i - 1) * row
		local bought = data.owned[key]
		local reason = Catalog.lock(data, key)
		local price = Catalog.price(data, key)
		if team then
			staffRow(a, list, key, y, w, row, narrow, bought)
		else
			local size = if narrow then 46 elseif short then 51 else 64
			local art = a.frame(
				list,
				key,
				10,
				y + (if narrow then 9 else (row - size) / 2),
				size,
				size,
				if bought then c.mint else c.cream,
				12
			)
			a.icon(art, key, 7, 7, size - 14)
			local tx = 22 + size
			local maxW = w - tx - (if narrow then 144 else 174)
			a.fit(
				a.label(
					list,
					spec.name,
					tx,
					y + (if narrow then 8 elseif short then 5 else 11),
					maxW,
					29,
					f.title,
					if narrow then 19 else 22
				)
			)
			if narrow then
				a.label(
					list,
					if bought then "In use" else "Level " .. spec.level,
					tx,
					y + 32,
					maxW,
					23,
					f.bold,
					16,
					c.gray
				)
			end
			a.label(
				list,
				spec.detail,
				if narrow then 11 else tx,
				y + (if narrow then 58 elseif short then 30 else 38),
				if narrow then w - 43 else maxW,
				if narrow then 54 elseif short then 41 else 50,
				f.body,
				if short then 16 else 18,
				c.gray,
				nil,
				true
			)
		end
		local bw = if team then 139 elseif narrow then 107 else 125
		local bx = w - bw - 35
		local side = a:touchSize(48)
		local by = y + (if team and narrow then 115 elseif narrow then 7 else (row - side) / 2)
		local offer = (if team then "Hire · $" else "$") .. price
		if team and narrow then
			if reason and not bought then
				a.fit(a.label(list, reason, 13, by, bx - 22, side, f.bold, 16, c.rust), 13)
			end
			if bought or not reason then
				bx, bw = 13, w - 48
			end
		end
		if bought then
			a:button(
				list,
				"Owned" .. key,
				if team then "Hired" else "Owned",
				bx,
				by,
				bw,
				46,
				nil,
				{ fill = c.mint, icon = "check", iconSize = 18, color = c.teal, border = false, size = 17 }
			)
		elseif reason then
			if team and narrow then
				a.center(list, offer, bx, by, bw, side, f.title, 20, c.ink)
			else
				a.center(list, offer, bx, by - 2, bw, 25, f.title, 20, c.ink)
				a.fit(a.center(list, reason, bx - 4, by + 23, bw + 8, 23, f.bold, 15, c.rust), 13)
			end
		else
			local buy, caption
			buy = a:button(list, "Buy" .. key, offer, bx, by, bw, side, function()
				if buy:GetAttribute("Tint") then
					ui.purchase = key
					ui:send("buy", key)
				else
					-- Keep the scroll position and controller focus on the chosen item.
					if cancelConfirm then
						cancelConfirm()
					end
					caption.Text = if team then "Confirm $" .. price else "Confirm"
					buy:SetAttribute("Tint", c.aqua)
					a:tween(buy, 0.09, { BackgroundColor3 = c.aqua })
					cancelConfirm = function()
						caption.Text = offer
						buy:SetAttribute("Tint", nil)
						a:tween(buy, 0.09, { BackgroundColor3 = c.gold })
					end
				end
			end, { fill = c.gold, size = 20 })
			caption = buy:FindFirstChildOfClass("TextLabel")
		end
		if i < #Catalog.shelves[ui.tab] then
			a.frame(list, "Rule", 10, y + row - 1, w - 42, 1, c.rule)
		end
	end
end

function Desk.log(ui)
	dim(ui)
	local a, data = ui.kit, ui.state
	local w = math.min(550, ui.w - 26)
	local short = ui.h < 485
	local h = if short then math.min(366, ui.h - 18) else math.min(506, ui.h - 18)
	local p = header(ui, w, h, "Logbook", "Repair log")
	a.right(p, tostring(data.jobs + data.flips) .. " repaired", w - 190, 15, 112, 38, f.title, 19, c.teal)
	local seen = 0
	local row = (h - 152) / 8
	for i, key in ipairs(Catalog.order) do
		local spec = Catalog.faults[key]
		local count = data.stamps[key] or 0
		local y = 67 + (i - 1) * row
		local color = if count > 0 then c.teal else c.gray
		if count > 0 then
			seen += 1
		end
		a.icon(p, if count > 0 then "check" else "phone", 22, y + (row - 19) / 2, 19, color)
		a.fit(a.label(p, spec.title, 53, y, w - 207, row, f.bold, if short then 17 else 19, color))
		a.right(p, "$" .. spec.fee, w - 145, y, 62, row, f.mono, 16, c.gray)
		a.right(p, "x" .. count, w - 68, y, 43, row, f.title, 18, color)
		a.frame(p, "Line", 23, y + row, w - 46, 1, c.tan)
	end
	local tip = if data.jobs < 8 then "Custom listings after 8 pickups." else "Custom listings unlocked."
	local bw = if w < 446 then w - 116 else 183
	a:button(p, "Album", "Phone album", 21, h - 65, bw, 47, function()
		ui:go("album")
	end, { icon = "phone", size = 17, fill = c.lemon })
	if w >= 446 then
		a.label(p, tip, 34 + bw, h - 76, w - bw - 121, 66, f.body, 16, c.gray, nil, true)
	end
	local stamp = a.frame(p, "Stamp", w - 80, h - 65, 55, 43, c.mint, 7)
	a.outline(stamp, 2, c.teal)
	a.center(stamp, seen .. "/8", 0, 0, 55, 43, f.title, 19, c.teal)
	stamp.Rotation = -6
end

function Desk.buddies(ui)
	dim(ui)
	local a, data = ui.kit, ui.state
	local w = math.min(586, ui.w - 20)
	local short = ui.h < 472
	local h = math.min(if short then 378 else 493, ui.h - 16)
	local p = header(ui, w, h, "Buddies", "Bench buddies")
	local eggs, pool = Catalog.egg(data)
	local each = (w - 34) / 3
	local artH = math.min(each - 3, if short then 88 else 149)
	local artY = if short then 61 else 72
	local above = artY + artH + 2
	local selected = ui.petPreview or data.pet or "cat"
	for i, id in ipairs(Catalog.petOrder) do
		local x = 17 + (i - 1) * each
		local pet = Catalog.pets[id]
		local open = data.pets[id]
		local isSelected = id == selected
		local bg = if isSelected then (if open then c.mint else c.lemon) else c.cream
		local b = a:target(p, id, x + 3, artY, each - 6, artH + 36, bg, 15, function()
			ui.petPreview = id
			ui:redraw()
		end)
		if isSelected then
			a.outline(b, 2.1, if open then c.teal else c.honey)
		end
		Cast.companion(a.view(b, "Preview", 0, 0, each - 6, artH), id)
		a.center(b, pet.name, 0, artH - 2, each - 6, 32, f.title, 19)
		if id == data.pet then
			local tag = a.frame(b, "Equipped", each - 38, 6, 26, 26, c.teal, 13)
			a.icon(tag, "check", 4, 4, 18, c.white)
		elseif not open then
			a.icon(b, "lock", each - 31, 6, 18, c.gray)
		end
	end
	local info = Catalog.pets[selected]
	a.center(p, info.type .. "  /  " .. info.detail, 14, above + 39, w - 28, 45, f.bold, 18, c.teal, true)
	local canEquip = selected ~= data.pet and data.pets[selected]
	local status, label, callback
	if canEquip then
		status = "Only one buddy can work with you at a time."
		label = "Equip " .. info.name
		callback = function()
			ui:send("equip", selected)
		end
	elseif eggs > 0 then
		local poolNames = {}
		for _, id in ipairs(pool) do
			table.insert(poolNames, Catalog.pets[id].name)
		end
		local odds = if #pool == 3 then "1 in 3 each" elseif #pool == 2 then "50% each" else "100%"
		status = table.concat(poolNames, " / ") .. "   " .. odds
		label = "Hatch egg  (" .. eggs .. ")"
		callback = function()
			ui:send("hatch")
		end
	elseif #pool > 0 then
		local left = 2 - (data.jobs % 2)
		status = "Earn an egg every two jobs. No duplicates."
		label = if left == 1 then "1 more pickup" else "2 more pickups"
	else
		status = "All three buddies have hatched."
		label = info.name .. " is on duty"
	end
	a.center(p, status, 16, h - 125, w - 32, 48, f.body, 17, c.gray, true)
	a:button(p, if canEquip then "Equip" else "Hatch", label, 22, h - 70, w - 44, 51, callback, {
		icon = if canEquip or #pool == 0 then "paw" else "egg",
		primary = true,
		fill = if callback then c.gold else c.tan,
	})
end

function Desk.hatch(ui)
	dim(ui)
	local a = ui.kit
	local w, h = math.min(ui.w - 20, 470), math.min(ui.h - 20, 480)
	local p = a:sheet(a.root, "Reveal", (ui.w - w) / 2, (ui.h - h) / 2, w, h, c.lemon, 25, true)
	local pet = Catalog.pets[ui.state.pet]
	local title = a.center(p, "A tiny tap...", 0, 12, w, 43, f.display, 30)
	local v = a.view(p, "Egg", 10, 52, w - 20, h - 172)
	local detail = a.center(p, "", 15, h - 123, w - 30, 47, f.bold, 18, c.deep, true)
	Cast.hatch(v, ui.state.pet, function()
		if not p:IsDescendantOf(game) then
			return
		end
		title.Text = "Meet " .. pet.name .. "!"
		detail.Text = pet.detail
		a.foley:play("pop")
		a:burst(p, w / 2, h * 0.41)
		a:button(p, "Continue", "Back to the bench", 22, h - 70, w - 44, 51, function()
			ui.petPreview = nil
			ui:go()
		end, { fill = c.aqua, arrow = true, primary = true })
	end, a.still)
end

return Desk
