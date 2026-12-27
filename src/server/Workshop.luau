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

function Workshop.new(catalog, repairs, saved, draw)
	local p = saved or fresh()
	assert(p.version == 1, "Unreadable profile version")
	local self = setmetatable({
		catalog = catalog,
		repairs = repairs,
		data = p,
		draw = draw or math.random,
		steps = if p.job then repairs.plan(p.job.fault) else {},
		budget = 0,
		last = 0,
	}, Workshop)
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
	p.progress = if step then self.repairs.start(step, p.owned) else {}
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
		return true, "step"
	end
	return true, "mark"
end

function Workshop:idle(now, verb, key)
	local p, catalog = self.data, self.catalog
	if verb == "post" then
		if key and (p.jobs < #catalog.order or not catalog.faults[key]) then
			return false
		end
		p.job = catalog.job(p.jobs, key)
		self.steps = self.repairs.plan(p.job.fault)
		p.phase = "arriving"
		p.due = now + (if p.owned.clerk then 3 else 5)
		p.errors = 0
	elseif verb == "buy" then
		if catalog.lock(p, key) then
			return false
		end
		p.cash -= catalog.price(p, key)
		p.owned[key] = true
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

function Workshop:act(now, verb, key, ticket, index, seconds)
	if type(verb) ~= "string" or #verb > 16 then
		return false
	end
	if key ~= nil and (type(key) ~= "string" or #key > 24) then
		return false
	end
	local p = self.data
	if verb == "setting" then
		if key ~= "quiet" and key ~= "still" then
			return false
		end
		p.settings[key] = not p.settings[key]
		return true, verb
	end
	if p.phase == "idle" then
		return self:idle(now, verb, key)
	end
	if not p.job or p.job.id ~= ticket then
		return false
	end
	if p.phase == "dropoff" and verb == "take" then
		self:enter(1, now)
	elseif p.phase == "repair" then
		return self:work(now, verb, key, index, seconds)
	elseif p.phase == "fixed" and verb == "ready" then
		p.phase = "returning"
		p.due = now + (if p.owned.clerk then 2 else 3)
	elseif p.phase == "pickup" and verb == "pay" then
		local reward = self.catalog.reward(p)
		p.phase = "receipt"
		p.receipt = reward
		p.cash += reward.total
		p.xp += reward.xp
		p.jobs += 1
		p.stamps[p.job.fault] = (p.stamps[p.job.fault] or 0) + 1
	elseif p.phase == "receipt" and verb == "next" then
		p.phase = "idle"
		p.job, p.receipt = nil, nil
		p.index, p.progress, self.steps = 0, {}, {}
	else
		return false
	end
	return true, verb
end

return Workshop
