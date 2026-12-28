-- Pure state machine. The client names an action, never its price, reward or outcome.
local Workshop = {}
Workshop.__index = Workshop

local function fresh()
	return {
		version = 1,
		cash = 0,
		xp = 0,
		jobs = 0,
		phase = "idle",
		owned = {},
		pets = {},
		stamps = {},
		settings = {},
		index = 0,
		progress = {},
		errors = 0,
	}
end

local function initialStock(catalog, shelves)
	local stock = {}
	for _, key in ipairs(catalog.stockOrder) do
		stock[key] = if shelves then 1 else 0
	end
	return stock
end

function Workshop.new(catalog, repairs, saved, draw)
	local p = saved or fresh()
	assert(p.version == 1, "Unreadable profile version")
	p.passes = nil -- Entitlements belong to the current server session only.
	-- Add new collections lazily. Existing workshop profiles retain their current ticket.
	p.records = p.records or {}
	catalog.side.init(p)
	catalog.night.init(p)
	-- Only profiles predating the display have no stock table. Zero counts are final.
	p.stock = p.stock or initialStock(catalog, p.owned.shelves)
	p.flips = p.flips or 0
	p.samples = p.samples or 0
	p.claims = p.claims or 0
	p.serial = p.serial or math.max(p.jobs + p.flips, p.job and p.job.id or 0)
	if p.job then
		local spec = catalog.devices.identify(p.job)
		p.job.device = spec.key
		p.job.model = if #spec.name <= 3 then spec.title else spec.name
		p.job.material = p.job.material or "standard"
	end
	local steps = {}
	if p.job then
		local device = catalog.devices.identify(p.job)
		steps = repairs.plan(p.job.fault, device, p.job.shattered)
		if device.rear and not p.job.rearAccess then
			-- Match legacy tickets by action, not by a now-shifted step number.
			if p.phase == "repair" then
				local old = repairs.plan(p.job.fault)[p.index]
				local match = false
				for i, step in ipairs(steps) do
					if step.kind == old.kind and step.part == old.part then
						p.index, match = i, true
						break
					end
				end
				-- Battery-only jobs no longer disturb the display connector.
				if not match then
					for i, step in ipairs(steps) do
						if
							(old.kind == "unplug" and step.kind == "unplug" and step.part == "battery")
							or (old.kind == "plug" and step.kind == "plug" and step.part == "battery")
						then
							p.index, p.progress = if old.kind == "unplug" then i + 1 else i, {}
							break
						end
					end
				end
			end
			p.job.rearAccess = true
		end
	end
	local self = setmetatable({
		catalog = catalog,
		repairs = repairs,
		data = p,
		passes = {},
		draw = draw or math.random,
		steps = steps,
		budget = 0,
		last = 0,
	}, Workshop)
	local active = steps[p.index]
	if p.phase == "repair" and active and (active.kind == "screw" or active.kind == "unscrew") then
		for id in p.progress do
			if not table.find(active.ids, id) then
				p.progress[id] = nil
			end
		end
		if repairs.count(active, p.progress) == #active.ids then
			self:enter(p.index + 1, 0)
		end
	end
	return self
end

function Workshop:advance(now)
	local p = self.data
	if not p.due or now < p.due then
		return false
	end
	if p.phase == "arriving" then
		p.phase = "dropoff"
	elseif p.phase == "returning" then
		p.phase = "pickup"
	else
		return false
	end
	p.due = nil
	return true
end

function Workshop:enter(index, now)
	local p = self.data
	local step = self.steps[index]
	p.index = index
	local free = not p.assistant or now >= p.assistant.due
	p.progress = if free and step and self.catalog.atShop(p) then self.repairs.start(step, p.owned) else {}
	p.phase = if step then "repair" else "fixed"
	self.contact = nil
	self.last = now
	self.budget = 0.07
end

function Workshop:contactPad(now, verb, key)
	local p = self.data
	if verb == "down" then
		self.contact = { key = key, start = now }
		return true, "started"
	end
	if verb ~= "up" or not self.contact or self.contact.key ~= key then
		return false
	end
	local time = now - self.contact.start
	self.contact = nil
	local low, high = self.repairs.window(p.owned)
	if time < low then
		return false, "cold"
	end
	if time > high then
		p.errors += 1
		return false, "hot"
	end
	return true
end

function Workshop:work(now, verb, key, index, seconds)
	local p = self.data
	if p.index ~= index then
		return false
	end
	local step = self.steps[index]
	if not step or not table.find(step.ids, key) or p.progress[key] == 1 then
		return false
	end
	local value = 1
	if self.repairs.isIron(step) then
		local ok, reason = self:contactPad(now, verb, key)
		if not ok or reason then
			return ok, reason
		end
	elseif step.seconds then
		if verb ~= "work" or type(seconds) ~= "number" or not (seconds > 0 and seconds <= 0.125) then
			return false
		end
		-- Network jitter can move a few samples together. Credit never exceeds real time plus one short burst.
		self.budget = math.min(0.17, self.budget + math.max(0, now - self.last))
		self.last = now
		local credit = math.min(self.budget, seconds)
		if credit < 0.001 then
			return false
		end
		self.budget -= credit
		local required = self.repairs.duration(step, p.owned)
		value = math.min(1, (p.progress[key] or 0) + credit / required)
		if value >= 0.9999 then
			value = 1
		end
	elseif verb ~= "tap" then
		return false
	end
	p.progress[key] = value
	if value == 1 and self.repairs.count(step, p.progress) == #step.ids then
		self:enter(index + 1, now)
		if step.kind == "unplug" and step.part == "battery" and p.job.wet and not p.job.cleaned then
			self.catalog.corrosion.init(p.job)
			p.phase = "scope"
			return true, "scope"
		end
		return true, "step"
	end
	return true, "mark"
end

function Workshop:issue(job)
	local p = self.data
	p.serial += 1
	job.id = p.serial
	job.material = self.catalog.material(p)
	if not job.resale and not job.warranty and p.owned.shelves and self.catalog.atShop(p) then
		local order = self.catalog.stockOrder
		-- The first repeat customer after eight deliveries asks for a case.
		job.request = order[(p.jobs - 8) % #order + 1]
	end
	p.job = job
	p.errors = 0
	local device = self.catalog.devices.identify(job)
	job.rearAccess = device.rear
	self.steps = self.repairs.plan(job.fault, device, job.shattered)
end

function Workshop:lab(verb, key)
	local p, bugs = self.data, self.catalog.bugs
	if not p.owned.bugbox or not key then
		return false
	end
	if verb == "sample" then
		if p.lab then
			return false
		end
		for i, strain in ipairs(bugs.strains) do
			if key == strain.key then
				p.samples += 1
				p.lab = bugs.start(i, p.samples, self.draw)
				p.result = nil
				return true, "sample"
			end
		end
		return false
	end
	local lab = p.lab
	if not lab then
		return false
	end
	if verb == "eject" then
		if tostring(lab.id) ~= key then
			return false
		end
		p.lab = nil
		return true, "eject"
	end
	local tile = tonumber(string.sub(key, -1))
	if not tile or tile < 1 or tile > 9 or bugs.code(lab, tile) ~= key then
		return false
	end
	bugs.press(lab, tile)
	if lab.board ~= 0 then
		return true, "tile"
	end
	local paid = p.claims < p.jobs
	local strain = bugs.strains[lab.which]
	p.result = {
		which = lab.which,
		turns = lab.turns,
		cash = if paid then strain.reward else 0,
		xp = if paid then strain.xp else 0,
	}
	if paid then
		p.claims += 1
		p.cash += p.result.cash
		p.xp += p.result.xp
	end
	p.lab = nil
	return true, "cleared"
end

function Workshop:travelTime(seconds, withClerk)
	local p = self.data
	local duration = if self.catalog.atShop(p) and p.owned.clerk then withClerk else seconds
	return if self.passes.customers then duration * 0.5 else duration
end

function Workshop:idle(now, verb, key)
	local p, catalog = self.data, self.catalog
	if verb == "nightBuy" then
		return catalog.night.act(p, verb, key)
	end
	if string.sub(verb, 1, 4) == "side" then
		return catalog.side.act(p, catalog, now, verb, key)
	end
	if verb == "sample" or verb == "tile" or verb == "eject" then
		return self:lab(verb, key)
	elseif verb == "travel" then
		if not p.owned.shop or (key ~= "shop" and key ~= "home") or catalog.atShop(p) == (key == "shop") then
			return false
		end
		p.atHome = key == "home"
	elseif verb == "source" then
		if not p.owned.exchange then
			return false
		end
		for slot = 1, 3 do
			local lot = catalog.lot(p, slot)
			if key == lot.lot and p.cash >= lot.cost then
				p.cash -= lot.cost
				self:issue(lot)
				self:enter(1, now)
				return true, "source"
			end
		end
		return false
	elseif verb == "post" then
		if
			key
			and key ~= "water"
			and key ~= "overhaul"
			and (p.jobs < #catalog.order or not catalog.faults[key])
		then
			return false
		end
		local job = p.warranty
			or (
				if key == "overhaul"
					then catalog.overhaul(p.jobs)
					else catalog.job(p.jobs, if key == "water" then nil else key)
			)
		if p.warranty then
			p.warranty = nil
		elseif key == "water" then
			job.wet = true
		end
		self:issue(job)
		catalog.diagnostics.init(job)
		p.phase = "arriving"
		p.due = now + self:travelTime(5, 3)
	elseif verb == "buy" then
		if catalog.lock(p, key) then
			return false
		end
		p.cash -= catalog.price(p, key)
		p.owned[key] = true
		if key == "shop" then
			p.atHome = false
		elseif key == "shelves" then
			p.stock = initialStock(catalog, true)
		end
	elseif verb == "hatch" then
		local eggs, choices = catalog.egg(p)
		if eggs <= 0 or #choices == 0 then
			return false
		end
		p.pet = choices[self.draw(#choices)]
		p.pets[p.pet] = true
	elseif verb == "equip" then
		if not p.pets[key] or p.pet == key then
			return false
		end
		p.pet = key
	else
		return false
	end
	return true, verb
end

function Workshop:accessory(verb, key)
	local p, catalog = self.data, self.catalog
	if not p.owned.shelves or not catalog.atShop(p) then
		return false
	end
	if verb == "order" then
		local item = catalog.accessories[key]
		if not item or p.cash < item.cost or p.stock[key] >= catalog.stockLimit then
			return false
		end
		p.cash -= item.cost
		p.stock[key] += 1
	elseif verb == "fit" then
		local job = p.job
		if not job.request or key ~= job.request or job.fit ~= nil or job.fitted or p.stock[key] < 1 then
			return false
		end
		p.stock[key] -= 1
		job.fit = 0
	elseif verb == "press" then
		local job = p.job
		if not job.fit or job.fit >= 4 or key ~= tostring(job.fit + 1) then
			return false
		end
		job.fit += 1
		if job.fit == 4 then
			job.fitted = true
		end
	else
		return false
	end
	return true, verb
end

function Workshop:act(now, verb, key, ticket, index, seconds)
	if type(verb) ~= "string" or #verb > 16 then
		return false
	end
	if key ~= nil and (type(key) ~= "string" or #key > 24) then
		return false
	end
	local p = self.data
	if verb == "setting" then
		if key ~= "quiet" and key ~= "still" and not (key == "autoPost" and self.passes.customers) then
			return false
		end
		p.settings[key] = not p.settings[key]
		return true, verb
	end
	if p.phase == "idle" then
		if ticket ~= nil and ticket ~= 0 then
			return false
		end
		if verb == "order" then
			return self:accessory(verb, key)
		end
		return self:idle(now, verb, key)
	end
	if not p.job or p.job.id ~= ticket then
		return false
	end
	if p.phase == "dropoff" and verb == "take" then
		if p.job.probes then
			p.phase = "diagnosis"
			return true, verb
		end
		self:enter(1, now)
	elseif p.phase == "diagnosis" then
		local ok, event = self.catalog.diagnostics.act(p.job, verb, key)
		if event == "diagnose" then
			p.phase = "parts"
		end
		return ok, event
	elseif p.phase == "parts" and verb == "supply" then
		if not self.catalog.diagnostics.stock[key] or (p.job.warranty and key ~= "original") then
			return false
		end
		p.job.grade = key
		self:enter(1, now)
	elseif p.phase == "scope" and verb == "scrub" then
		local ok, done = self.catalog.corrosion.act(p.job, key)
		if not ok then
			return false
		end
		if done then
			p.job.cleaned = true
			p.phase = "repair"
			return true, "cleaned"
		end
		return true, verb
	elseif p.phase == "repair" then
		return self:work(now, verb, key, index, seconds)
	elseif p.phase == "fixed" and not p.job.resale then
		if verb == "nightStamp" then
			return self.catalog.night.act(p, verb, key)
		end
		if verb ~= "ready" then
			return self:accessory(verb, key)
		end
		if p.job.fit ~= nil and not p.job.fitted then
			return false
		end
		if p.owned.report then
			p.lastReport = table.clone(p.job)
		end
		p.phase = "returning"
		p.due = now + self:travelTime(3, 2)
	elseif
		(p.phase == "pickup" and not p.job.resale and verb == "pay")
		or (p.phase == "fixed" and p.job.resale and verb == "sell")
	then
		local reward = self.catalog.reward(p, self.passes)
		p.phase = "receipt"
		p.receipt = reward
		p.cash += reward.total
		p.xp += reward.xp
		if p.job.warranty then
			return true, verb
		end
		local grade = self.catalog.diagnostics.stock[p.job.grade]
		if grade and grade.risk > 0 and self.draw(100) <= grade.risk then
			local j = p.job
			p.warranty = {
				warranty = true,
				customer = j.customer,
				device = j.device,
				model = j.model,
				color = j.color,
				fault = j.fault,
				quote = 0,
				xp = 0,
			}
		end
		if p.job.resale then
			p.flips += 1
		else
			p.jobs += 1
		end
		local device = p.job.device
		p.records[device] = (p.records[device] or 0) + 1
		p.stamps[p.job.fault] = (p.stamps[p.job.fault] or 0) + 1
		if p.job.shattered then
			p.stamps.display = (p.stamps.display or 0) + 1
		end
	elseif p.phase == "receipt" and verb == "next" then
		p.phase = "idle"
		p.job, p.receipt = nil, nil
		p.index, p.progress, self.steps = 0, {}, {}
		if self.passes.customers and p.settings.autoPost then
			return self:idle(now, "post")
		end
	else
		return false
	end
	return true, verb
end

return Workshop
