-- The job board, price sheet and receipt all read the same catalog.
local Catalog = {}
local Devices = if script then require(script.Parent.Devices) else require("./Devices")
Catalog.devices = Devices
Catalog.night = if script then require(script.Parent.NightStock) else require("./NightStock")
Catalog.diagnostics = if script then require(script.Parent.Diagnostics) else require("./Diagnostics")
Catalog.side = if script then require(script.Parent.SideJobs) else require("./SideJobs")
Catalog.corrosion = if script then require(script.Parent.Corrosion) else require("./Corrosion")
Catalog.bugs = if script then require(script.Parent.BugBox) else require("./BugBox")

Catalog.customers = {
	{
		name = "Hana",
		trade = "Florist",
		intro = "My phone slipped off the flower cart. Can you save the screen?",
		thanks = "I can see every petal again!",
	},
	{
		name = "Kai",
		trade = "Surf coach",
		intro = "I leave home at 100%. By the second lesson it's dead.",
		thanks = "A full day at the beach on one charge!",
	},
	{
		name = "Jun",
		trade = "Photographer",
		intro = "The cable only works if I hold it sideways.",
		thanks = "That little click is music to my ears.",
	},
	{
		name = "Nori",
		trade = "Baker",
		intro = "During calls my cheek keeps pressing the mute button.",
		thanks = "Now I can take orders with flour on my hands.",
	},
	{
		name = "Ren",
		trade = "Bike courier",
		intro = "I took a tumble on the pier. Look at that bent corner.",
		thanks = "It fits my handlebar mount again!",
	},
	{
		name = "Aya",
		trade = "Sailor",
		intro = "I missed the morning ferry. My alarm was silent!",
		thanks = "I'll hear that alarm from the next cabin.",
	},
	{
		name = "Ken",
		trade = "Fishmonger",
		intro = "The photos of my catch all come out blurry.",
		thanks = "Look at those scales. Sharp as a pin!",
	},
	{
		name = "Emi",
		trade = "Musician",
		intro = "The side button's stuck. It keeps waking up in my pocket.",
		thanks = "No more pocket calls during rehearsal.",
	},
}

Catalog.order = { "display", "battery", "port", "notch", "frame", "speaker", "camera", "button" }
Catalog.faults = {
	display = {
		title = "Cracked screen",
		part = "Display",
		fee = 95,
		xp = 50,
		issue = "The screen cracked this morning. A piece of glass just fell out.",
		check = "Touch response",
	},
	battery = {
		title = "Battery drain",
		part = "Battery",
		fee = 110,
		xp = 55,
		issue = "The battery drops from full to empty before lunch.",
		check = "Battery health",
	},
	port = {
		title = "Loose charging port",
		part = "Charging port",
		fee = 145,
		xp = 70,
		issue = "I've tried three cables. None of them stay connected.",
		check = "Charging current",
	},
	notch = {
		title = "Faulty notch sensor",
		part = "Notch sensor",
		fee = 120,
		xp = 55,
		issue = "The screen stays on against my ear during calls.",
		check = "Proximity sensor",
	},
	frame = {
		title = "Bent housing",
		part = "Housing",
		fee = 175,
		xp = 80,
		issue = "I dropped it on the boardwalk. Can you straighten out this frame?",
		check = "Frame alignment",
	},
	speaker = {
		title = "Silent speaker",
		part = "Speaker",
		fee = 120,
		xp = 55,
		issue = "The phone rings, but all I feel is a buzz.",
		check = "Speaker output",
	},
	camera = {
		title = "Blurry rear lens",
		part = "Rear camera",
		fee = 130,
		xp = 60,
		issue = "Every photo is blurry, even after cleaning the lens.",
		check = "Camera focus",
	},
	button = {
		title = "Jammed side button",
		part = "Button flex",
		fee = 155,
		xp = 75,
		issue = "The side button won't spring back when I press it.",
		check = "Side button",
	},
}

-- The screen diagnostics and the printed report should always agree.
Catalog.checklist = {
	display = { "Touch detected", "No dead zones", "Colors verified" },
	battery = { "Battery detected", "Voltage stable", "Capacity verified" },
	port = { "Port detected", "Current stable", "Fast charge ready" },
	notch = { "Sensor detected", "Screen dims", "Wake restored" },
	frame = { "Corners aligned", "Buttons clear", "Seal flush" },
	speaker = { "Left channel", "Right channel", "Tone sweep clear" },
	camera = { "Focus locked", "Exposure stable", "Image sharp" },
	button = { "Switch detected", "Return spring OK", "Signal stable" },
}

function Catalog.checks(job)
	local checks = Catalog.checklist[job.fault]
	if job.shattered then
		return { "Touch grid passed", checks[3], "Contacts clean" }
	end
	return checks
end

function Catalog.faultTitle(job)
	return (if job.shattered then "Display + " else "") .. Catalog.faults[job.fault].title
end

function Catalog.phone(index)
	local key = Devices.order[(index - 1) % #Devices.order + 1]
	local spec = Devices.models[key]
	return {
		device = key,
		model = if #spec.name <= 3 then spec.title else spec.name,
		color = spec.color,
	}
end

-- The first eight open listings tour the neighborhood. Later rounds rotate who brings what.
function Catalog.job(completed, focus)
	local index = completed % #Catalog.order + 1
	local round = math.floor(completed / #Catalog.order)
	local person = (index + round * 3 - 1) % #Catalog.customers + 1
	local fault = focus or Catalog.order[index]
	local spec = Catalog.faults[fault]
	local phone = Catalog.phone(completed + 1)
	return {
		id = completed + 1,
		customer = person,
		fault = fault,
		color = phone.color,
		model = phone.model,
		device = phone.device,
		quote = spec.fee,
		xp = spec.xp,
	}
end

Catalog.overhauls = { "battery", "camera", "speaker", "port" }
function Catalog.overhaul(completed)
	local fault = Catalog.overhauls[completed % #Catalog.overhauls + 1]
	local job = Catalog.job(completed, fault)
	job.shattered, job.wet = true, true
	job.quote += Catalog.faults.display.fee
	job.xp += Catalog.faults.display.xp
	return job
end

function Catalog.message(job, pickup)
	if pickup and job.bug then
		return Catalog.night.items[job.bug].reaction
	end
	if not pickup and job.symptom then
		return job.symptom
	end
	if pickup and job.warranty then
		return "Thanks for putting this right under warranty."
	end
	local person = Catalog.customers[job.customer]
	if job.fault == Catalog.order[job.customer] then
		return if pickup then person.thanks else person.intro
	end
	if pickup then
		return "It's working again! I'll tell my friends at the pier."
	end
	return Catalog.faults[job.fault].issue
end

Catalog.stockOrder = { "case", "glass", "privacy" }
Catalog.stockLimit = 12
Catalog.accessories = {
	case = { name = "Case", cost = 12, price = 36, detail = "A snug shell with cushioned corners." },
	glass = { name = "Clear glass", cost = 8, price = 26, detail = "A clear protector that resists scratches." },
	privacy = { name = "Privacy glass", cost = 18, price = 52, detail = "Darkens the screen from side angles." },
}

Catalog.goods = {
	heat = {
		name = "Heat gun Mk II",
		tab = "Tools",
		price = 90,
		level = 1,
		detail = "Soften each strip in half the time.",
	},
	driver = {
		name = "Power driver",
		tab = "Tools",
		price = 125,
		level = 2,
		detail = "Turn shield screws twice as fast.",
	},
	iron = {
		name = "Digital iron",
		tab = "Tools",
		price = 155,
		level = 2,
		detail = "A wider timing window for solder joints.",
	},
	shop = {
		name = "Harbor storefront",
		tab = "Shop",
		price = 350,
		level = 3,
		jobs = 4,
		detail = "Move into the shop on the pier. Unlock staff and fixtures.",
	},
	shelves = {
		name = "Accessory display",
		tab = "Shop",
		price = 155,
		level = 3,
		needs = "shop",
		detail = "Fit cases and glass at the shop. Includes one of each.",
	},
	lights = {
		name = "Bench lights",
		tab = "Shop",
		price = 180,
		level = 3,
		needs = "shop",
		detail = "Earn 20 extra XP per repair.",
	},
	clerk = {
		name = "Yui",
		tab = "Team",
		price = 235,
		level = 4,
		needs = "shop",
		detail = "Your clerk speeds up visits and earns $18 per pickup.",
	},
	tech = {
		name = "Sora",
		tab = "Team",
		price = 310,
		level = 5,
		needs = "shop",
		detail = "Assign a second phone in the lab. When free, Sora handles two screws per pass.",
	},
}
Catalog.shelves =
	{ Tools = { "heat", "driver", "iron" }, Shop = { "shop", "shelves", "lights" }, Team = { "clerk", "tech" } }
Catalog.petOrder = { "cat", "otter", "bird" }
Catalog.pets = {
	cat = { name = "Miso", type = "Calico", detail = "Customers tip an extra $15." },
	otter = { name = "Pip", type = "Sea otter", detail = "Save 20% on all tools." },
	bird = { name = "Sunny", type = "Gull", detail = "Earn 15 extra XP per repair." },
}

function Catalog.level(xp)
	return 1 + math.floor(xp / 100)
end

Catalog.software = { "bugbox", "report", "exchange" }
Catalog.kits = { "precision", "master" }
Catalog.extras = {
	bugbox = {
		name = "Bug Box",
		tab = "Software",
		price = 45,
		level = 1,
		jobs = 1,
		detail = "Install a pixel virus on your lab phone. Solve the grid to earn up to $65.",
	},
	report = {
		name = "CheckPrint",
		tab = "Software",
		price = 135,
		level = 2,
		detail = "Send a diagnostic report with each pickup for $14 extra. Unlock Bug Box hints.",
	},
	exchange = {
		name = "Trade Desk",
		tab = "Software",
		price = 110,
		level = 3,
		detail = "Buy damaged phones at the ferry, rebuild them and sell them on BayNet.",
	},
	precision = {
		name = "Precision kit",
		tab = "Supplies",
		price = 240,
		level = 4,
		detail = "Better parts and a quick-fit seal. Earn $22 and 10 XP extra per job.",
		cash = 22,
		xp = 10,
	},
	master = {
		name = "Master kit",
		tab = "Supplies",
		price = 540,
		level = 7,
		needs = "precision",
		detail = "Premium parts, faster fitting and sealing. Earn $48 and 20 XP extra per job.",
		cash = 48,
		xp = 20,
	},
}

function Catalog.atShop(data)
	return data.owned.shop == true and data.atHome ~= true
end

function Catalog.material(data)
	return if data.owned.master then "master" elseif data.owned.precision then "precision" else "standard"
end

function Catalog.item(key)
	return Catalog.goods[key] or Catalog.extras[key]
end

-- A ferry brings a new trio after each sale. Costs and offers are server derived.
function Catalog.lot(data, slot)
	local cycle = data.flips or 0
	local offset = (slot - 1) * 3 + cycle
	local device = Catalog.phone(offset + 1)
	local fault = Catalog.order[(offset + 1) % #Catalog.order + 1]
	local spec = Catalog.faults[fault]
	local cost = 25 + slot * 25 + (offset % 3) * 5
	local margin = spec.fee + 15 * slot
	device.customer = offset % #Catalog.customers + 1
	device.fault, device.cost, device.quote = fault, cost, cost + margin
	device.resale, device.xp = true, spec.xp
	device.lot = tostring(cycle) .. "/" .. slot
	return device
end

function Catalog.price(data, key)
	local item = Catalog.item(key)
	if item.tab == "Tools" and data.pet == "otter" then
		return math.floor(item.price * 0.8)
	end
	return item.price
end

function Catalog.lock(data, key)
	local spec = Catalog.item(key)
	if not spec then
		return "Unknown item"
	end
	if data.owned[key] then
		return "Owned"
	end
	if spec.needs and not data.owned[spec.needs] then
		return if spec.needs == "precision" then "Get Precision first" else "Open the shop first"
	end
	if spec.jobs and data.jobs < spec.jobs then
		return if spec.jobs == 1 then "Finish one job" else "Finish " .. spec.jobs .. " jobs"
	end
	if Catalog.level(data.xp) < spec.level then
		return "Level " .. spec.level
	end
	local short = Catalog.price(data, key) - data.cash
	if short > 0 then
		return "Need $" .. short .. " more"
	end
	return nil
end

function Catalog.egg(data)
	local pool = {}
	for _, id in ipairs(Catalog.petOrder) do
		if not data.pets[id] then
			table.insert(pool, id)
		end
	end
	local earned = math.min(#Catalog.petOrder, math.floor(data.jobs / 2))
	return earned - (#Catalog.petOrder - #pool), pool
end

function Catalog.reward(data, passes)
	local job = data.job
	if job.warranty then
		return {
			base = 0,
			bonus = 0,
			cases = 0,
			sales = 0,
			tip = 0,
			vip = 0,
			material = 0,
			report = 0,
			total = 0,
			xp = 0,
		}
	end
	local grade = Catalog.diagnostics.stock[job.grade]
	local allowance = if grade then Catalog.diagnostics.allowance(job) else 0
	local cost = if grade then allowance - grade.margin else 0
	local cleaning = if job.cleaned then Catalog.diagnostics.cleanup else 0
	local bonus = if data.errors == 0 then 10 else 0
	local shop = Catalog.atShop(data)
	local accessory = shop
		and data.owned.shelves
		and not job.resale
		and job.fitted
		and Catalog.accessories[job.request]
	local cases = if accessory then accessory.price else 0
	local sales = if shop and data.owned.clerk then 18 else 0
	passes = passes or data.passes
	local vip = if passes and passes.vip and not job.resale then 25 else 0
	local tip = vip + (if data.pet == "cat" and not job.resale then 15 else 0)
	local kit = Catalog.extras[job.material]
	local material = if kit then kit.cash else 0
	local report = if data.owned.report and not job.resale then 14 else 0
	local xp = job.xp
		+ (if shop and data.owned.lights then 20 else 0)
		+ (if data.pet == "bird" then 15 else 0)
		+ (if kit then kit.xp else 0)
	return {
		base = job.quote,
		bonus = bonus,
		cases = cases,
		sales = sales,
		tip = tip,
		vip = vip,
		material = material,
		report = report,
		allowance = allowance,
		cost = cost,
		cleaning = cleaning,
		total = job.quote + bonus + cases + sales + tip + material + report + allowance - cost + cleaning,
		xp = xp,
		up = Catalog.level(data.xp + xp) > Catalog.level(data.xp),
		egg = not job.resale and data.jobs < 6 and data.jobs % 2 == 1,
	}
end

return Catalog
