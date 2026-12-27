local Paper = require(script.Parent.Paper)
local c, f = Paper.c, Paper.f
local Rooms = {}
local rooms = { { "studio", "Studio" }, { "showroom", "Showroom" }, { "labRoom", "Tech lab" } }

function Rooms.nav(ui)
	local a = ui.kit
	local w = math.min(356, ui.w - 32)
	local y = ui.h - (if ui.w < 770 then 155 else 76)
	local dock = a.frame(a.root, "Rooms", ui.w - w - 16, y, w, 58, c.paper, 18)
	a.outline(dock, 2.5)
	local chunk = (w - 12) / 3
	for i, room in ipairs(rooms) do
		local key = room[1]
		local x = 6 + (i - 1) * chunk
		if (ui.page or "studio") == key then
			local active = a.frame(dock, "Here", x, 6, chunk, 46, c.deep, 13)
			a.center(active, room[2], 0, 0, chunk, 46, f.title, 17, c.paper)
		else
			a:button(dock, key, room[2], x, 6, chunk, 46, function()
				ui:go(if key == "studio" then nil else key)
			end, { fill = c.paper, size = 17, border = false })
		end
	end
end

function Rooms.show(ui)
	local a, owned = ui.kit, ui.state.owned
	Rooms.nav(ui)
	local lab = ui.page == "labRoom"
	local function team()
		ui:go("upgrade", "Team")
	end
	local y = ui.h - 74
	if lab then
		if not owned.tech then
			a:button(a.root, "HireTech", "Hire Sora", 16, y, 164, 54, team, { arrow = true, primary = true })
		else
			local duty = a.frame(a.root, "OnDuty", 16, y, math.min(345, ui.w - 32), 54, c.paper, 15)
			a.outline(duty, 2)
			a.fit(
				a.center(
					duty,
					"Sora handles two screws per pass.",
					10,
					0,
					math.min(345, ui.w - 32) - 20,
					54,
					f.bold,
					17,
					c.teal
				)
			)
		end
	else
		a:button(
			a.root,
			"Accessories",
			if owned.shelves then "Manage stock" else "Add display",
			16,
			y,
			180,
			54,
			function()
				if owned.shelves then
					ui:go("stock")
				else
					ui:go("upgrade", "Shop")
				end
			end,
			{ icon = "shop", primary = true, size = 18 }
		)
		if not owned.clerk then
			a:button(
				a.root,
				"HireClerk",
				"Hire Yui",
				207,
				y,
				127,
				54,
				team,
				{ fill = c.paper, arrow = true, size = 17 }
			)
		end
	end
end

return Rooms
