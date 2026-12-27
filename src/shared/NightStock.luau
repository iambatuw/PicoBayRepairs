-- Cosmetic stamps live in the player's collection. A ticket stores only its chosen key.
local NightStock = {}
NightStock.order = { "crab", "moth", "squid" }
NightStock.items = {
	crab = {
		name = "Pinch Bit",
		price = 950,
		detail = "A tiny crab with a taste for pixels.",
		reaction = "Did that crab just pinch my battery bar? Give it back!",
	},
	moth = {
		name = "Lamp Moth",
		price = 1650,
		detail = "Follows the brightest screen in town.",
		reaction = "I turned down the brightness and now it looks offended.",
	},
	squid = {
		name = "Ink Blink",
		price = 2800,
		detail = "Leaves a trail of electric ink.",
		reaction = "Eight arms and it still types slower than my grandma!",
	},
}

function NightStock.init(p)
	p.nightBugs = p.nightBugs or {}
end

function NightStock.act(p, verb, key)
	local item = NightStock.items[key]
	if not item then
		return false
	end
	if verb == "nightBuy" then
		if p.phase ~= "idle" or p.job or p.nightBugs[key] or p.cash < item.price then
			return false
		end
		p.cash -= item.price
		p.nightBugs[key] = true
	elseif verb == "nightStamp" then
		local job = p.job
		if p.phase ~= "fixed" or not p.nightBugs[key] or not job or job.bug or job.warranty or job.resale then
			return false
		end
		if job.fit ~= nil and not job.fitted then
			return false
		end
		job.bug = key
	else
		return false
	end
	return true, verb
end

return NightStock
