-- Run in Studio's command bar in Edit mode. All geometry lives in a detached folder.
local source = game.StarterPlayer.StarterPlayerScripts.Pico
local Bench = require(source.Bench)
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local Repairs = require(game.ReplicatedStorage.Shared.Repairs)
local container = Instance.new("Folder")
local bench = Bench.new(container)
local count, contacts = 0, 0
local function draw(state, aim)
	bench:update(state)
	bench:point(aim, aim ~= nil)
	bench:step(0.04)
	bench:step(0.09)
end
for i, fault in ipairs(Catalog.order) do
	local steps = Repairs.plan(fault)
	local state = {
		job = Catalog.job(i - 1),
		steps = steps,
		phase = "repair",
		owned = if i % 2 == 0 then { iron = true, driver = true, heat = true, lights = true } else {},
	}
	for index, step in ipairs(steps) do
		state.index, state.step, state.progress = index, step, {}
		draw(state)
		bench:step(0.5)
		local targets = bench:targets()
		assert(#targets == #step.ids, step.title)
		for j, id in ipairs(step.ids) do
			local point = targets[j]
			assert(point.id == id and point.radius > 0, id)
			assert(math.abs(point.position.Z - 1500) < 6 and math.abs(point.position.X) < 5, id)
			if step.seconds then
				state.progress[id] = 0.5
				draw(state, point.position)
			end
			state.progress[id] = 1
			draw(state, point.position)
			contacts += 1
		end
		draw(state)
		bench:step(0.58)
		count += 1
	end
	state.phase, state.step, state.progress, state.index = "fixed", nil, {}, #steps + 1
	draw(state)
	local diag = bench.scene.phone.display
	assert(diag.diag.Visible and diag.status.Text == "All checks passed", fault)
	assert(#bench:targets() == 0 and bench.tool == nil, "Stale tool after " .. fault)
	bench:destroy()
	assert(#container:GetChildren() == 0, "Geometry leak after " .. fault)
end
container:Destroy()
return string.format(
	"PASS  %d models, %d steps, %d targets and final diagnostics",
	#Catalog.order,
	count,
	contacts
)
