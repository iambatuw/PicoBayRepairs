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

-- Simulate a finish entitlement arriving mid-sweep, then returning to the original mat.
local swaps = 0
local function changeFinish(state, finish)
	local scene, tool, aim = bench.scene, bench.tool, bench.aim
	local mat, phone = scene.mat, scene.phone
	assert(tool and bench.down and aim, "Expected a held heat gun")
	state.job = table.clone(state.job)
	state.job.finish = finish
	bench:update(state)
	assert(bench.scene == scene and scene.phone == phone, "Finish replaced the handset")
	assert(scene.mat ~= mat and mat.Parent == nil and scene.mat.Parent == scene.model, "Mat swap failed")
	assert(
		scene.finish == finish and (scene.mat:FindFirstChild("Sun spot", true) ~= nil) == (finish == "sunset"),
		"Wrong mat finish"
	)
	assert(bench.tool == tool and bench.down and bench.aim == aim, "Lost the held tool")
	assert(scene.progress.h1 == 1 and scene.progress.h2 == 0.5, "Lost heat progress")
	assert(
		scene.rim[1].pin.Transparency == 1 and scene.rim[2].strip.Material == Enum.Material.Neon,
		"Heat marks reset"
	)
	swaps += 1
end

assert(#Catalog.devices.order == 12 and #Catalog.order == 8, "Review bench coverage")
for i, device in ipairs(Catalog.devices.order) do
	local job = Catalog.job(i - 1)
	local fault = Catalog.order[(i - 1) % #Catalog.order + 1]
	assert(job.device == device and job.fault == fault, "Unexpected job for " .. device)
	local steps = Repairs.plan(fault)
	local state = {
		job = job,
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
				if i == 1 and step.kind == "heat" and j == 2 then
					local original = state.job.finish
					changeFinish(state, "sunset")
					changeFinish(state, original)
				end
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
assert(swaps == 2, "Missing finish swap coverage")
return string.format(
	"PASS  %d models, %d steps, %d targets, two mat swaps and final diagnostics",
	#Catalog.devices.order,
	count,
	contacts
)
