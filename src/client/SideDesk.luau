local shared = game:GetService("ReplicatedStorage").Shared
local Catalog = require(shared.Catalog)
local SideJobs = require(shared.SideJobs)
local Paper = require(script.Parent.Paper)
local PhoneStand = require(script.Parent.PhoneStand)
local c, f = Paper.c, Paper.f
local SideDesk = {}

function SideDesk.status(p)
	local job = p.assistant
	if not job then
		return nil
	end
	local seconds = math.ceil(job.due - workspace:GetServerTimeNow())
	return "Sora · " .. (if seconds <= 0 then "Ready" else seconds .. "s")
end

local function preview(a, panel, job, x, y, w, h)
	local view = a.view(panel, "Device", x, y, w, h, c.mint)
	view:SetAttribute("Still", a.still == true)
	PhoneStand.mount(view, job)
end

local function ongoing(ui, panel, job)
	local a = ui.kit
	preview(a, panel, job, 24, 98, 202, 315)
	a.fit(a.label(panel, job.model, 252, 107, 342, 42, f.display, 30))
	a.label(panel, Catalog.faults[job.fault].title, 252, 149, 342, 31, f.bold, 21)
	a.label(panel, "Shop share   $" .. job.pay, 252, 190, 342, 29, f.title, 19, c.teal)
	local track = a.frame(panel, "Track", 252, 248, 342, 12, c.tan, 6)
	local bar = a.frame(track, "Progress", 0, 0, 0, 12, c.teal, 6)
	local phase = a.label(panel, "", 252, 265, 260, 32, f.title, 18)
	local clock = a.right(panel, "", 514, 265, 80, 32, f.mono, 17, c.teal)
	local stages = { "Opening case", "Replacing part", "Testing repair" }
	local function tickJob()
		local left = math.max(0, job.due - workspace:GetServerTimeNow())
		local ratio = math.clamp(1 - left / job.duration, 0, 1)
		bar.Size = UDim2.fromScale(ratio, 1)
		phase.Text = stages[1 + math.floor(3 * ratio)] or "Repair complete"
		clock.Text = if left > 0 then math.ceil(left) .. "s" else "Ready"
		return left <= 0
	end
	if tickJob() then
		a:button(panel, "Collect", "Collect  $" .. job.pay, 252, 349, 342, 57, function()
			ui:send("sideCollect", job.id)
		end, { primary = true })
	else
		a.label(panel, "Sora keeps working while you repair.", 252, 305, 350, 30, f.body, 17, c.gray)
		a:button(panel, "Return", "Back to work", 252, 349, 342, 57, function()
			ui:go(nil)
		end, { primary = true })
		task.spawn(function()
			while panel:IsDescendantOf(game) do
				task.wait(0.25)
				if panel:IsDescendantOf(game) and tickJob() then
					ui:redraw()
					return
				end
			end
		end)
	end
end

local function staff(ui, panel)
	local a, p = ui.kit, ui.state
	if not p.owned.tech or not Catalog.atShop(p) then
		local hire = not p.owned.tech
		a.center(panel, "A second pair of hands", 24, 124, 572, 50, f.display, 31)
		a.center(
			panel,
			if hire
				then "Hire Sora to take a second repair while you work."
				else "Visit your shop to manage Sora’s repairs.",
			24,
			184,
			572,
			40,
			f.body,
			20
		)
		a:button(panel, "StaffAccess", if hire then "View team" else "Go to shop", 158, 269, 304, 58, function()
			if hire then
				ui:go("upgrade", "Team")
			else
				ui:send("travel", "shop")
			end
		end, { primary = true })
	elseif p.assistant then
		ongoing(ui, panel, p.assistant)
	else
		a.label(panel, "Pick a repair for Sora. Your bench stays free.", 24, 83, 572, 36, f.body, 19, c.gray)
		for slot = 1, 3 do
			local job = SideJobs.offer(p, Catalog, slot)
			local y = 125 + (slot - 1) * 99
			a.dash(panel, 24, y, 572)
			preview(a, panel, job, 24, y + 11, 70, 78)
			a.fit(a.label(panel, job.model, 111, y + 10, 284, 31, f.title, 22))
			a.label(panel, Catalog.faults[job.fault].title, 111, y + 40, 284, 24, f.body, 17)
			a.label(
				panel,
				job.duration .. "s   ·   Your share $" .. job.pay,
				111,
				y + 64,
				284,
				24,
				f.bold,
				17,
				c.teal
			)
			a:button(panel, "Assign" .. slot, "Assign", 426, y + 23, 170, 53, function()
				ui:send("sideAssign", job.id)
			end, { primary = slot == 1, arrow = true })
		end
	end
end

-- Cutaway of the receiving phone. The fitted glass covers the board and cell.
local function chassis(ui, mat, build, phone)
	local a = ui.kit
	if build.booted then
		PhoneStand.front(mat, phone, 212, 320)
		return
	end
	local rim = a.frame(mat, "Housing", 34, 16, 144, 288, Color3.fromHex(phone.color), 21)
	a.outline(rim, 3, c.ink)
	local inside = a.frame(rim, "Chassis", 6, 6, 132, 276, c.ink, 16)
	local board = a.frame(inside, "Board", 8, 9, 116, 75, if build.step > 1 then c.teal else c.dark, 10)
	if build.step > 1 then
		for i = 1, 4 do
			a.frame(board, "Contact", 68 + i * 8, 55, 5, 15, c.gold, 2)
		end
		for i = 1, 2 do
			local lens = a.frame(board, "Lens", 9, i * 32 - 25, 26, 26, c.dark, 13)
			a.outline(lens, 2, c.sky)
			a.frame(lens, "Reflection", 5, 4, 7, 7, c.white, 4)
		end
		a.frame(board, "Chip", 47, 9, 55, 38, c.ink, 5)
		a.center(board, "PB", 47, 9, 55, 38, f.mono, 17, c.aqua)
	end
	local cell = a.frame(inside, "Cell", 8, 90, 116, 166, if build.step > 2 then c.gray else c.dark, 9)
	if build.step > 2 then
		a.frame(cell, "Tab", 45, -4, 26, 8, c.gold, 2)
		a.center(cell, "PICO", 0, 51, 116, 32, f.title, 22, c.white)
		a.center(cell, "Li-ion", 0, 84, 116, 24, f.mono, 15, c.sky)
	end
	if build.step > 3 then
		a.frame(rim, "Glass", 5, 5, 134, 278, c.dark, 17)
		a.frame(rim, "Receiver", 56, 14, 32, 4, c.gray, 2)
	elseif build.pulled then
		local y = ({ 23, 151, 119 })[build.step]
		a:button(rim, "Socket", "Fit here", 16, y, 112, 54, function()
			ui:send("sideFit", SideJobs.token(build))
		end, { primary = true, size = 19 })
	end
end

local function salvage(ui, panel)
	local a, p = ui.kit, ui.state
	local build = p.build
	local number = p.rebuilds + 1
	local phone = Catalog.phone(number)
	local mat = a.frame(panel, "Rebuild", 24, 97, 212, 320, c.deep, 16)
	a.fit(a.label(panel, phone.model, 256, 99, 340, 40, f.display, 29))
	if not build then
		preview(a, mat, phone, 0, 0, 212, 320)
		local available = SideJobs.available(p)
		a.label(panel, "Scrap crates available   " .. available, 256, 144, 340, 30, f.title, 20, c.teal)
		a.label(
			panel,
			"Each customer repair or trade-in sale unlocks a crate of three broken phones. Combine working parts to make one.",
			256,
			179,
			340,
			93,
			f.body,
			18,
			c.ink,
			nil,
			true
		)
		a.dash(panel, 256, 284, 340)
		a.label(
			panel,
			"BayNet offer   $" .. SideJobs.sale .. "   ·   Profit $" .. (SideJobs.sale - SideJobs.cost),
			256,
			297,
			340,
			35,
			f.bold,
			19,
			c.teal
		)
		local unlock = available > 0 and p.cash >= SideJobs.cost
		a:button(
			panel,
			"Crate",
			if available < 1
				then "Finish a repair first"
				elseif not unlock then "Need $" .. SideJobs.cost .. " for a crate"
				else "Buy crate   $" .. SideJobs.cost,
			256,
			353,
			340,
			57,
			if unlock
				then function()
					ui:send("sideCrate", tostring(number))
				end
				else nil,
			{ primary = unlock }
		)
		return
	end

	chassis(ui, mat, build, phone)
	local token = SideJobs.token(build)
	local part = SideJobs.parts[build.step]
	if not part then
		local ready = build.booted
		a.label(
			panel,
			if ready then "Boot test passed" else "Ready for a boot test",
			256,
			147,
			340,
			33,
			f.title,
			21,
			c.teal
		)
		for i, item in ipairs(SideJobs.parts) do
			local y = 198 + (i - 1) * 44
			a.label(panel, item.name, 256, y, 150, 35, f.bold, 18)
			a.right(panel, if ready then item.good else "Fitted", 410, y, 185, 35, f.bold, 17, c.teal)
		end
		a:button(
			panel,
			"Finish",
			if ready then "Sell on BayNet   $" .. SideJobs.sale else "Power on",
			256,
			353,
			340,
			57,
			function()
				ui:send(if ready then "sideSell" else "sideBoot", token)
			end,
			{ primary = true }
		)
		return
	end
	a.label(panel, build.step .. " / 3   ·   " .. part.name, 256, 141, 340, 32, f.title, 20, c.teal)
	a.label(
		panel,
		if build.pulled then "Fit the part in the highlighted slot." else "Pick a working part from the donors.",
		256,
		176,
		340,
		32,
		f.body,
		18
	)
	for donor = 1, 3 do
		local y = 222 + (donor - 1) * 67
		local good = donor == SideJobs.donor(build)
		local letter = string.char(64 + donor)
		local callback
		if not build.pulled then
			callback = function()
				if good then
					ui:send("sidePull", token .. "/" .. donor)
				else
					ui:notice(part.bad .. ". Try another donor.")
				end
			end
		end
		local row = a:target(
			panel,
			"Donor" .. letter,
			256,
			y,
			340,
			54,
			if build.pulled and good then c.mint else c.cream,
			12,
			callback
		)
		a.outline(row, 1.5, c.rule)
		a.center(row, letter, 6, 0, 41, 54, f.display, 22, c.teal)
		a.label(row, if good then part.good else part.bad, 52, 0, 187, 54, f.bold, 18)
		a.right(
			row,
			if not build.pulled then "Pull" elseif good then "Taken" else "",
			242,
			0,
			79,
			54,
			f.title,
			17,
			c.teal
		)
	end
end

function SideDesk.show(ui)
	local a = ui.kit
	local w, h = 620, 440
	a.frame(a.root, "Shade", -220, -220, ui.w + 440, ui.h + 440, c.dark).BackgroundTransparency = 0.48
	local k = math.min(1, (ui.w - 32) / w, (ui.h - 32) / h)
	local holder = a.frame(a.root, "SideDesk", (ui.w - w * k) / 2, (ui.h - h * k) / 2, w, h)
	local scale = Instance.new("UIScale")
	scale.Scale, scale.Parent = k, holder
	local panel = a:sheet(holder, "Bench", 0, 0, w, h, c.paper, 21, false)
	local isStaff = ui.sideTab == "staff"
	for i, tab in ipairs({ "salvage", "staff" }) do
		local active = (tab == "staff") == isStaff
		a:button(
			panel,
			tab,
			if i == 1 then "Salvage" else "Sora’s bench",
			22 + 165 * (i - 1),
			16,
			155,
			46,
			if active
				then nil
				else function()
					ui:go("side", tab)
				end,
			{
				fill = if active then c.deep else c.cream,
				color = if active then c.paper else c.ink,
				border = false,
				size = 19,
			}
		)
	end
	a.fit(a.right(panel, "$" .. ui.state.cash, 359, 16, 185, 46, f.title, 24, c.teal))
	a:cross(panel, w, function()
		ui:go(nil)
	end)
	a.dash(panel, 24, 77, w - 48)
	if isStaff then
		staff(ui, panel)
	else
		salvage(ui, panel)
	end
end

return SideDesk
