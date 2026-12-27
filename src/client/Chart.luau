-- Pins are attached to rooftops on the miniature harbor. The chart is a
-- different camera on the same player's scene, with no server-owned movement.
local Catalog = require(game:GetService("ReplicatedStorage").Shared.Catalog)
local Island = require(script.Parent.Island)
local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local U = UDim2.fromOffset
local Chart = {}
local locations = {
	{ "home", "Home", "bay", -1 },
	{ "shop", "Shop", "shop", 1 },
	{ "supplies", "Supplies", "tool", -1 },
	{ "resale", "Ferry market", "phone", 1 },
}

function Chart.show(ui, world)
	if ui.page == "map" or ui.page == "market" or ui.page == "supplies" then
		if not ui.island then
			ui.island = Island.new(world)
			ui.chartTime = os.clock()
			ui.jump = true
		end
	elseif ui.island then
		ui.island:destroy()
		ui.island, ui.pins = nil, nil
		ui.jump = true
	end
end

function Chart.draw(ui)
	local a, p, w, h = ui.kit, ui.state, ui.w, ui.h
	local atShop = Catalog.atShop(p)
	local function choose(key)
		if key == "supplies" then
			ui:go("supplies")
		elseif key == "resale" then
			ui:go("market")
		elseif key == "shop" and not p.owned.shop then
			ui:go("upgrade", "Shop")
		elseif (key == "home") == not atShop then
			ui:go()
		else
			ui:send("travel", key)
		end
	end
	local title = a.frame(a.root, "Postmark", 17, 12, math.min(w - 96, 268), 61, c.paper, 15)
	a.outline(title, 2)
	a.icon(title, "map", 9, 7, 47)
	a.label(title, "Pico Bay", 68, 3, 168, 33, f.display, 28)
	a.label(title, if atShop then "At the storefront" else "At home", 68, 31, 188, 25, f.bold, 16, c.teal)
	a:cross(a.root, w - 7, function()
		ui:go()
	end, c.paper)
	local budgetWidth = math.min(w - 36, 238)
	local budget = a.frame(a.root, "Wallet", (w - budgetWidth) / 2, h - 62, budgetWidth, 48, c.deep, 16)
	a.outline(budget, 2)
	a.icon(budget, "coin", 10, 9, 29)
	a.fit(a.label(budget, "$" .. p.cash, 46, 0, budgetWidth - 145, 48, f.title, 21, c.paper))
	a.right(budget, "Lv. " .. Catalog.level(p.xp), budgetWidth - 100, 0, 80, 48, f.title, 19, c.aqua)
	ui.pins = {}
	for _, place in locations do
		local key, label, icon, side = table.unpack(place)
		local current = (key == "home" and not atShop) or (key == "shop" and atShop)
		if key == "shop" and not p.owned.shop then
			label = "Shop · $350"
		end
		local width = if w < 590 then math.min(155, w * 0.38) elseif #label > 8 then 166 else 136
		local height = if h < 455 then 43 else 49
		local dot = a.frame(a.root, "Pin", 0, 0, 12, 12, if current then c.aqua else c.gold, 6)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		a.outline(dot, 2.4)
		local link = a.frame(a.root, "Pointer", 0, 0, 20, 3, c.ink, 2)
		link.AnchorPoint = Vector2.new(0.5, 0.5)
		local button = a:button(a.root, key, label, 0, 0, width, height, function()
			choose(key)
		end, {
			icon = icon,
			iconSize = if w < 590 then 21 else 27,
			size = 19,
			fill = if current then c.aqua elseif key == "shop" and not p.owned.shop then c.gold else c.paper,
		})
		table.insert(
			ui.pins,
			{ button = button, key = key, pin = dot, line = link, side = side, width = width, height = height }
		)
	end
end

function Chart.view(ui, dt, cam)
	local island = ui.island
	island:step(dt, ui.kit.still)
	local size = cam.ViewportSize
	local cf, angle = island:view(size.X / math.max(1, size.Y))
	if not ui.kit.still then
		local t = math.clamp((os.clock() - ui.chartTime) / 0.6, 0, 1)
		local back = (1 - t) ^ 3
		cf *= CFrame.new(0, 1.1 * back, 7 * back) * CFrame.Angles(0, -0.028 * back, 0)
	end
	return cf, angle
end

function Chart.project(ui, cam)
	if not ui.pins then
		return
	end
	local anchors = ui.island:anchors()
	for _, pin in ui.pins do
		local projected = cam:WorldToScreenPoint(anchors[pin.key])
		local screen = (Vector2.new(projected.X, projected.Y) - ui.safe.AbsolutePosition) / ui.scale
		local d = if ui.portrait then 14 else 22
		local x = math.clamp(
			screen.X + pin.side * d - (if pin.side < 0 then pin.width else 0),
			12,
			ui.w - pin.width - 12
		)
		local y = math.clamp(screen.Y - pin.height / 2, 77, ui.h - pin.height - 68)
		local endX = if pin.side < 0 then x + pin.width - 5 else x + 5
		local midY = y + pin.height / 2
		local delta = Vector2.new(endX - screen.X, midY - screen.Y)
		pin.button.Position = U(x, y)
		pin.pin.Position = U(screen.X, screen.Y)
		pin.line.Size = U(delta.Magnitude, 3)
		pin.line.Position = U(screen.X + delta.X / 2, screen.Y + delta.Y / 2)
		pin.line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	end
end

return Chart
