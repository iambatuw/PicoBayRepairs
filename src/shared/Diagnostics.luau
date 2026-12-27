-- Bench readings are simulated values in the world of Pico Bay.
local Diagnostics = {}
Diagnostics.tests = {
	display = {
		tool = "Touch grid",
		unit = "zones",
		normal = 24,
		bad = 13,
		symptom = "I dropped it. Half the keys won't type now.",
		others = { "frame", "notch" },
	},
	battery = {
		tool = "Cell tester",
		unit = "% health",
		normal = 96,
		bad = 54,
		symptom = "It dies on the ferry even after charging all night.",
		others = { "port", "button" },
	},
	port = {
		tool = "USB meter",
		unit = "A",
		normal = 2.1,
		bad = 0.1,
		symptom = "The charging icon keeps blinking on and off.",
		others = { "battery", "button" },
	},
	notch = {
		tool = "Proximity jig",
		unit = "hits",
		normal = 10,
		bad = 0,
		symptom = "My cheek keeps hanging up calls.",
		others = { "display", "speaker" },
	},
	frame = {
		tool = "Gap gauge",
		unit = "mm",
		normal = 0.1,
		bad = 2.4,
		symptom = "It rocks on the table since I sat on it.",
		others = { "display", "button" },
	},
	speaker = {
		tool = "Sound meter",
		unit = "dB",
		normal = 78,
		bad = 23,
		symptom = "I can barely hear my ringtone at full volume.",
		others = { "port", "notch" },
	},
	camera = {
		tool = "Focus chart",
		unit = "lines",
		normal = 80,
		bad = 12,
		symptom = "Every picture looks foggy, even in sunlight.",
		others = { "display", "frame" },
	},
	button = {
		tool = "Key tester",
		unit = "hits",
		normal = 10,
		bad = 2,
		symptom = "I have to press five times to wake it up.",
		others = { "battery", "frame" },
	},
}
Diagnostics.grades = { "original", "refurb", "economy" }
Diagnostics.stock = {
	original = { name = "Original", risk = 0, margin = 0 },
	refurb = { name = "Refurbished", risk = 10, margin = 10 },
	economy = { name = "Economy", risk = 30, margin = 20 },
}
Diagnostics.cleanup = 35
function Diagnostics.allowance(job)
	return math.floor(job.quote / 4) + 10
end
function Diagnostics.init(job)
	local test = Diagnostics.tests[job.fault]
	job.symptom = (if job.warranty then "It happened again! " elseif job.wet then "It got wet. " else "")
		.. test.symptom
	job.probes = table.clone(test.others)
	if job.shattered then
		local symptoms = {
			battery = "It dies in minutes.",
			camera = "Photos look foggy.",
			speaker = "I can't hear calls.",
			port = "It won't charge.",
		}
		job.symptom = "It fell in the bay. The glass is in pieces. " .. symptoms[job.fault]
		job.probes = if job.id % 2 == 0 then { "display", "frame" } else { "frame", "display" }
		job.found = {}
	end
	table.insert(job.probes, job.id % 3 + 1, job.fault)
	job.readings = {}
end
function Diagnostics.act(job, verb, key)
	if not table.find(job.probes, key) then
		return false
	end
	if verb == "measure" and not job.readings[key] then
		local test = Diagnostics.tests[key]
		job.readings[key] = if key == job.fault or (job.shattered and key == "display")
			then test.bad
			else test.normal
		job.lastProbe = key
		return true, "measure"
	end
	if verb ~= "diagnose" then
		return false
	end
	for _, id in job.probes do
		if not job.readings[id] then
			return false
		end
	end
	if job.shattered then
		if key ~= job.fault and key ~= "display" then
			return true, "incorrect"
		end
		if job.found[key] then
			return false
		end
		job.found[key] = true
		return true, if job.found.display and job.found[job.fault] then "diagnose" else "found"
	end
	return true, if key == job.fault then "diagnose" else "incorrect"
end
return Diagnostics
