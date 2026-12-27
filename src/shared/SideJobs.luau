-- Both benches run independently of the active customer ticket.
local SideJobs = {}
SideJobs.cost = 35
SideJobs.sale = 92
SideJobs.parts = {
	{ name = "Logic board", good = "Boots normally", bad = "Short circuit" },
	{ name = "Battery", good = "96% capacity", bad = "Dead cell" },
	{ name = "Display", good = "Touch OK", bad = "Dead pixels" },
}

function SideJobs.init(p)
	p.assists = p.assists or 0
	p.rebuilds = p.rebuilds or 0
end

function SideJobs.offer(p, catalog, slot)
	local n = p.assists + 1
	local job = catalog.job(n + 3 * slot)
	-- A short errand, a regular ticket and an extended service.
	local seconds = 45 * slot
	local fee = catalog.faults[job.fault].fee
	return {
		id = n .. "/" .. slot,
		device = job.device,
		model = job.model,
		color = job.color,
		fault = job.fault,
		pay = 23 * slot + math.floor(fee / 8),
		duration = seconds,
	}
end

function SideJobs.available(p)
	return p.jobs + p.flips - p.rebuilds - (if p.build then 1 else 0)
end

-- Exactly one working donor for each socket. Rotate them between crates.
function SideJobs.donor(build)
	return (build.number + 2 * build.step) % 3 + 1
end

function SideJobs.token(build)
	return build.number .. "/" .. build.step
end

function SideJobs.act(p, catalog, now, verb, key)
	if p.phase ~= "idle" then
		return false
	end
	local job, build = p.assistant, p.build
	if verb == "sideAssign" or verb == "sideCollect" then
		if not (p.owned.tech and catalog.atShop(p)) then
			return false
		end
		if verb == "sideAssign" then
			if job then
				return false
			end
			for slot = 1, 3 do
				local offer = SideJobs.offer(p, catalog, slot)
				if offer.id == key then
					offer.started, offer.due = now, now + offer.duration
					p.assistant = offer
					return true, verb
				end
			end
			return false
		end
		if not job or job.id ~= key or now < job.due then
			return false
		end
		p.cash += job.pay
		p.assists += 1
		p.assistant = nil
	elseif verb == "sideCrate" then
		local number = p.rebuilds + 1
		if build or key ~= tostring(number) or SideJobs.available(p) < 1 or p.cash < SideJobs.cost then
			return false
		end
		p.cash -= SideJobs.cost
		p.build = { number = number, step = 1 }
	elseif not build then
		return false
	elseif verb == "sidePull" then
		if
			build.pulled
			or not SideJobs.parts[build.step]
			or key ~= SideJobs.token(build) .. "/" .. SideJobs.donor(build)
		then
			return false
		end
		build.pulled = true
	elseif key ~= SideJobs.token(build) then
		return false
	elseif verb == "sideFit" and build.pulled then
		build.pulled = nil
		build.step += 1
	elseif verb == "sideBoot" and build.step == #SideJobs.parts + 1 and not build.booted then
		build.booted = true
	elseif verb == "sideSell" and build.booted then
		p.cash += SideJobs.sale
		p.rebuilds += 1
		p.build = nil
	else
		return false
	end
	return true, verb
end

return SideJobs
