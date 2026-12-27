local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local Workshop = require("../src/server/Workshop")

-- Keep the old step numbers independent of the current plan. These are the
-- actions stored by version-one saves before a back cover could be lifted.
local middle = {
	display = "install.display",
	battery = "peel.battery remove.battery install.battery",
	port = "desolder.port remove.port install.port solder.port",
	notch = "remove.notch install.notch",
	frame = "remove.camera remove.board peel.battery remove.battery remove.frame install.frame install.battery install.board install.camera",
	speaker = "remove.speaker install.speaker",
	camera = "remove.camera install.camera",
	button = "desolder.button remove.button install.button solder.button",
}

local function order(fault, rear)
	local ribbon = not rear or fault == "display" or fault == "frame"
	local actions = "heat.glass lift.glass unscrew.shield "
		.. (if rear then "remove.shield " else "")
		.. "unplug.battery "
		.. (if ribbon then "unplug.display " else "")
		.. (if rear and fault == "display" then "remove.display " else "")
		.. middle[fault]
		.. (if ribbon then " plug.display" else "")
		.. " plug.battery"
		.. (if rear then " install.shield" else "")
		.. " screw.shield seal.glass close.glass test."
		.. fault
	return string.split(actions, " ")
end

local function name(step)
	return step.kind .. "." .. step.part
end

local function load(saved)
	return Workshop.new(Catalog, Repairs, saved)
end

local function resume(p)
	local copy = table.clone(p)
	copy.job, copy.progress = table.clone(p.job), table.clone(p.progress)
	return load(copy)
end

local function migrate(device, fault)
	local legacy = order(fault, false)
	for i, action in ipairs(legacy) do
		local p = load().data
		p.phase, p.index = "repair", i
		p.job = { id = 8, model = device.name, fault = fault }
		local removed = fault ~= "display"
			and fault ~= "frame"
			and (action == "unplug.display" or action == "plug.display")
		if removed then
			action = legacy[i + 1]
		elseif action == "unscrew.shield" or action == "screw.shield" then
			p.progress = { s1 = 1, s2 = 0.25, s3 = 1 }
		elseif action == "seal.glass" then
			p.progress = { h1 = 1, h2 = 0.5 }
		end
		local sim = resume(p)
		local migrated = sim.data
		assert(migrated.job.rearAccess and migrated.job.device == device.key)
		assert(name(sim.steps[migrated.index]) == action, fault .. " legacy step " .. i)
		for key, value in p.progress do
			assert(migrated.progress[key] == value)
		end
		if removed then
			assert(next(migrated.progress) == nil)
		end
		assert(resume(migrated).data.index == migrated.index, "Applied migration twice")
	end
end

local function run(device, fault, tech, home)
	local sim = load()
	local p, now = sim.data, 10
	p.owned = { shop = true, tech = tech }
	p.atHome = home
	sim:issue({ device = device.key, fault = fault })
	assert(p.job.rearAccess == device.rear)
	p.phase = "dropoff"
	local function act(verb, key, index)
		now += if verb == "up" then 0.75 else 0.1
		return sim:act(now, verb, key, p.job.id, index or p.index, 0.1)
	end
	assert(act("take"))
	local expected = order(fault, device.rear)
	assert(#sim.steps == #expected)
	for index, action in ipairs(expected) do
		local step = sim.steps[index]
		assert(p.phase == "repair" and p.index == index and name(step) == action, fault .. " " .. action)
		local screws = step.kind == "unscrew" or step.kind == "screw"
		if screws then
			local assisted = tech and not home
			assert(
				#step.ids == device.fasteners and Repairs.count(step, p.progress) == (if assisted then 2 else 0)
			)
			for n = 1, device.fasteners do
				local key = "s" .. n
				assert(table.find(step.ids, key))
				assert((p.progress[key] == 1) == (assisted and (n == 1 or n == 3)))
			end
			assert(not act("work", "s" .. (device.fasteners + 1)) and not act("tap", "s2"))
		elseif step.part == "shield" then
			assert(#step.ids == 1 and step.ids[1] == "shield")
			assert(not act("work", "s9") and not act("tap", "power"))
			assert(act("work", "shield"))
			local partial = p.progress.shield
			assert(partial > 0 and partial < 1)
			sim = resume(p)
			p = sim.data
			assert(p.index == index and p.progress.shield == partial)
		end
		-- Leave a middle screw until last, even with both technician credits.
		local targets = if not screws
			then step.ids
			elseif device.rear then { "s1", "s3", "s5", "s4", "s2" }
			else { "s1", "s3", "s2" }
		for _, key in ipairs(targets) do
			assert(p.index == index, "Advanced before completing " .. action)
			if p.progress[key] == 1 then
				assert(not act("work", key))
				continue
			end
			if screws and key == "s2" then
				assert(Repairs.count(step, p.progress) == device.fasteners - 1)
				local nextKey = sim.steps[index + 1].ids[1]
				assert(not act("work", nextKey) and not act("work", nextKey, index + 1))
				assert(not act("work", "s1") and p.index == index)
			end
			if Repairs.isIron(step) then
				assert(act("down", key) and act("up", key))
			elseif step.seconds then
				for _ = 1, 20 do
					assert(act("work", key), action .. " " .. key)
					if p.index ~= index or p.progress[key] == 1 then
						break
					end
				end
			else
				assert(act("tap", key))
			end
		end
		assert(p.index == index + 1, action)
	end
	assert(p.phase == "fixed")
end

local count = 0
for _, device in Catalog.devices.models do
	if device.rear then
		count += 1
	end
	for fault in middle do
		if device.rear then
			migrate(device, fault)
		end
		run(device, fault, false, false)
		run(device, fault, true, false)
		run(device, fault, true, true)
	end
end
assert(count == 24)
print("PASS  36 model screw gates, technician credits and legacy migration on " .. count .. " rear models")
