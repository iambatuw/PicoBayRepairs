-- Run in Studio's command bar in Edit mode. All geometry lives in a detached folder.
-- Set exhaustive to false for a quick pass with one fault per phone.
local exhaustive = true
local source = game.StarterPlayer.StarterPlayerScripts.Pico
local Bench = require(source.Bench)
local Phone = require(source.BenchArt.Phone)
local Display = require(source.BenchArt.Display)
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

assert(#Catalog.devices.order == 36 and #Catalog.order == 8, "Review bench coverage")
local function exercise(i, device, fault, overhaul)
	local job = if overhaul then Catalog.overhaul(i - 1) else Catalog.job(i - 1, fault)
	local album = Catalog.phone(i)
	album.fault, album.customer = "preview", 1
	local holder = Instance.new("WorldModel")
	local sample = Phone.build(holder, album)
	assert(sample.parts.board and not sample.display and not sample.reject, device)
	local front = Instance.new("Frame")
	Display.preview(front, album)
	assert(front:FindFirstChild("Lens") and front:FindFirstChild("Battery"), device)
	assert((front:FindFirstChild("Live capsule") ~= nil) == (Catalog.devices.models[device].cutout == "pill"))
	front:Destroy()
	holder:Destroy()
	assert(job.device == device and job.fault == fault, "Unexpected job for " .. device)
	local spec = Catalog.devices.models[device]
	local steps = Repairs.plan(fault, spec, job.shattered)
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
		if spec.rear then
			local scene = bench.scene
			local phone = scene.phone
			assert(phone.back and #phone.screws == spec.fasteners and scene.core, "Missing rear assembly")
			bench:step(0.55)
			if step.kind == "unscrew" then
				assert(phone.back:GetPivot().X < -4 and math.abs(phone.shield:GetPivot().X) < 0.1, "Cover park")
			elseif step.kind == "unplug" and step.part == "battery" then
				assert(phone.shield:GetPivot().X < -4, "Coil not clear")
			elseif step.kind == "screw" then
				assert(
					math.abs(phone.shield:GetPivot().X) < 0.1 and phone.screws[spec.fasteners]:GetPivot().X > 3,
					"Missing tray screws"
				)
			elseif step.kind == "test" then
				assert(
					phone.screen:GetPivot().UpVector.Y > 0.99 and math.abs(phone.screen:GetPivot().Y) < 0.02,
					"Screen face-up"
				)
			end
		end
		local targets = bench:targets()
		assert(#targets == #step.ids, step.title)
		for j, id in ipairs(step.ids) do
			local point = targets[j]
			assert(point.id == id and point.radius > 0, id)
			if step.kind == "unscrew" or step.kind == "screw" then
				local scene = bench.scene
				local screw = scene.phone.screws[j]
				assert(#step.ids == #scene.phone.screws and id == "s" .. j, device)
				local seat = scene.pivots[screw]
				assert(
					math.abs(seat.X - point.position.X) < 0.01 and math.abs(seat.Z - point.position.Z) < 0.01,
					device .. " screw alignment"
				)
				if step.kind == "unscrew" then
					assert((screw:GetPivot().Position - seat.Position).Magnitude < 0.01, "Missing shield screw")
				else
					assert(screw:GetPivot().X > 3, "Missing screw in parts tray")
				end
			end
			assert(math.abs(point.position.Z - 1500) < 6 and math.abs(point.position.X) < 5, id)
			if step.seconds then
				state.progress[id] = 0.5
				draw(state, point.position)
				if step.kind == "unscrew" or step.kind == "screw" then
					local screw = bench.scene.phone.screws[j]
					local grip = bench.tool.grip
					local slot = screw["Driver slot"]
					local tip = grip:GetPivot()
					local offset = slot.CFrame:PointToObjectSpace(tip.Position)
					assert(math.abs(offset.X) + math.abs(offset.Z) < 0.001, "Driver off center")
					assert(math.abs(offset.Y) < 0.005, "Bit above socket")
					assert(tip.XVector.Y > 0.999, "Tilted shaft")
					local blade = grip.Blade.CFrame.YVector
					local slotted = screw:GetAttribute("Slotted")
					assert((grip["Cross wing"].Transparency == 1) == slotted, "Wrong bit")
					local alignment = math.abs(blade:Dot(slot.CFrame.XVector))
					assert(alignment > 0.999 or (not slotted and alignment < 0.001), "Bit slipped")
				end
				if not overhaul and i == 1 and step.kind == "heat" and j == 2 then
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
local runs = if exhaustive then #Catalog.order else 1
for i, device in ipairs(Catalog.devices.order) do
	for pass = 1, runs do
		exercise(i, device, Catalog.order[(i + pass - 2) % #Catalog.order + 1])
	end
	if exhaustive then
		exercise(i, device, Catalog.overhaul(i - 1).fault, true)
	end
	if i % 4 == 0 then
		task.wait()
	end
end
container:Destroy()
assert(swaps == 2 * runs, "Missing finish swap coverage")
return string.format(
	"PASS  %d models with album views, %d steps, %d targets, %d mat swaps and final diagnostics",
	#Catalog.devices.order,
	count,
	contacts,
	swaps
)
