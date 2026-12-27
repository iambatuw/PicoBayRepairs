local Repairs = {}

local function ids(prefix, count)
	local result = table.create(count)
	for i = 1, count do
		result[i] = prefix .. i
	end
	return result
end

local edge = ids("h", 16)
local screws = ids("s", 4)
local pads = ids("pad", 3)
local parts = {
	display = "display",
	battery = "battery",
	port = "charging port",
	notch = "notch sensor",
	frame = "housing",
	speaker = "speaker",
	camera = "rear camera",
	button = "button flex",
	board = "logic board",
}
local tests = {
	display = "Check touch response",
	battery = "Check the new battery",
	port = "Check charging",
	notch = "Check the sensor",
	frame = "Check frame fit",
	speaker = "Check speaker output",
	camera = "Check camera focus",
	button = "Check the side button",
}

function Repairs.plan(fault)
	assert(parts[fault] and tests[fault], "Unknown fault")
	local steps = {}
	local function add(kind, part, targets, tool, title, hint, seconds)
		table.insert(steps, {
			kind = kind,
			part = part,
			ids = targets,
			tool = tool,
			title = title,
			hint = hint,
			seconds = seconds,
		})
	end
	local function remove(part)
		add(
			"remove",
			part,
			{ part },
			"Tweezers",
			"Lift out the " .. parts[part],
			"Hold the marked part to lift it clear.",
			0.52
		)
	end
	local function install(part, transfer)
		local title = (if transfer then "Refit the " else "Fit the new ") .. parts[part]
		add(
			"install",
			part,
			{ part },
			"Tweezers",
			title,
			"Press and hold the marked slot to seat the part.",
			0.51
		)
	end
	add(
		"heat",
		"glass",
		edge,
		"Heat gun",
		"Soften the adhesive",
		"Hold and sweep around the rim. Reheat any orange strips.",
		0.275
	)
	add(
		"lift",
		"glass",
		{ "glass" },
		"Suction cup",
		"Lift the screen",
		"Hold the suction point to hinge the glass open.",
		0.62
	)
	add("unscrew", "shield", screws, "Driver", "Remove the shield", "Hold each screw until it comes out.", 0.5)
	add(
		"unplug",
		"battery",
		{ "power" },
		"Spudger",
		"Disconnect power",
		"Tap the battery connector to release it."
	)
	add(
		"unplug",
		"display",
		{ "ribbon" },
		"Spudger",
		"Unclip the ribbon",
		"Tap the display connector to free the screen."
	)
	if fault == "display" then
		install("display")
	elseif fault == "frame" then
		remove("camera")
		remove("board")
		add(
			"peel",
			"battery",
			{ "tab1", "tab2" },
			"Pull tabs",
			"Peel both strips",
			"Hold each tab until the adhesive pulls free.",
			0.72
		)
		remove("battery")
		remove("frame")
		install("frame")
		install("battery", true)
		install("board", true)
		install("camera", true)
	else
		local wired = fault == "port" or fault == "button"
		if wired then
			add(
				"desolder",
				fault,
				pads,
				"Soldering iron",
				"Clear the old solder",
				"Hold a joint. Release inside the green band."
			)
		elseif fault == "battery" then
			add(
				"peel",
				"battery",
				{ "tab1", "tab2" },
				"Pull tabs",
				"Peel both strips",
				"Hold each tab until the adhesive pulls free.",
				0.72
			)
		end
		remove(fault)
		install(fault)
		if wired then
			add(
				"solder",
				fault,
				pads,
				"Soldering iron",
				"Solder the new pads",
				"Hold a pad. Release inside the green band."
			)
		end
	end
	add(
		"plug",
		"display",
		{ "ribbon" },
		"Spudger",
		"Reconnect the ribbon",
		"Tap the display connector to snap it into place."
	)
	add(
		"plug",
		"battery",
		{ "power" },
		"Spudger",
		"Reconnect power",
		"Tap the battery connector to clip it down."
	)
	add("screw", "shield", screws, "Driver", "Secure the shield", "Hold each screw to tighten it.", 0.46)
	add(
		"seal",
		"glass",
		edge,
		"Seal roller",
		"Fit a fresh seal",
		"Hold and trace the entire rim to lay the gasket.",
		0.125
	)
	add(
		"close",
		"glass",
		{ "glass" },
		"Press",
		"Close the screen",
		"Hold the press point to seat the screen.",
		0.6
	)
	add("test", fault, ids("t", 3), "Diagnostics", tests[fault], "Tap all three test points on the screen.")
	return steps
end

function Repairs.isIron(step)
	return step.kind == "desolder" or step.kind == "solder"
end

function Repairs.window(owned)
	if owned.iron then
		return 0.32, 1.38, 1.65
	end
	return 0.56, 1.09, 1.5
end

function Repairs.duration(step, owned)
	if step.kind == "seal" or step.kind == "install" then
		return step.seconds * (if owned.master then 0.52 elseif owned.precision then 0.76 else 1)
	end
	if step.kind == "heat" and owned.heat then
		return step.seconds * 0.5
	end
	if (step.kind == "screw" or step.kind == "unscrew") and owned.driver then
		return step.seconds * 0.5
	end
	return step.seconds
end

function Repairs.start(step, owned)
	if owned.tech and (step.kind == "screw" or step.kind == "unscrew") then
		return { s1 = 1, s3 = 1 }
	end
	return {}
end

function Repairs.count(step, progress)
	local done = 0
	for _, id in ipairs(step.ids) do
		if progress[id] == 1 then
			done += 1
		end
	end
	return done
end

return Repairs
