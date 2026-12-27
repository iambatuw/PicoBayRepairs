-- The stroke number makes repeated packets harmless, even if two contacts
-- are being cleaned on the same drag. Sites may be brushed in any order.
local Corrosion = {}
Corrosion.passes = 3

function Corrosion.init(job)
	job.corrosion = { A = 0, B = 0, C = 0 }
end

function Corrosion.clean(sites)
	return sites.A == Corrosion.passes and sites.B == Corrosion.passes and sites.C == Corrosion.passes
end

function Corrosion.act(job, key)
	local sites = job.corrosion
	if not sites or sites.inspected or type(key) ~= "string" then
		return false
	end
	if key == "inspect" and Corrosion.clean(sites) then
		sites.inspected = true
		return true, true
	end
	local site, stroke = string.match(key, "^([ABC])([1-3])$")
	if not site or sites[site] ~= tonumber(stroke) - 1 then
		return false
	end
	sites[site] += 1
	return true, false
end

return Corrosion
