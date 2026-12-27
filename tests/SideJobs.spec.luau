local Workshop = require("../src/server/Workshop")
local Vault = require("../src/server/Vault")
local Catalog = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local SideJobs = Catalog.side

local sim = Workshop.new(Catalog, Repairs)
local p = sim.data
local now = 1000
local function accept(verb, key)
	local ok, event = sim:act(now, verb, key, p.job and p.job.id or 0, p.index)
	assert(ok and event == verb, verb)
end
local function reject(verb, key)
	local cash = p.cash
	assert(not sim:act(now, verb, key, p.job and p.job.id or 0, p.index), verb)
	assert(cash == p.cash)
end
local function resume()
	local record
	local store = {}
	function store:UpdateAsync(_, update)
		record = update(record)
		return record
	end
	local vault = Vault.new(store, 1, "session")
	assert(vault:load() == "ok")
	assert(vault:save(p, true) == "ok")
	local status, saved = vault:load()
	assert(status == "ok" and saved ~= p)
	sim = Workshop.new(Catalog, Repairs, saved)
	p = sim.data
end

p.cash = SideJobs.cost
reject("sideCrate", "1")
p.jobs = 1
p.cash -= 1
reject("sideCrate", "1")
p.cash += 1
reject("sideAssign", "1/1")
p.owned.shop = true
reject("sideAssign", "1/1")
p.owned.tech = true
p.atHome = true
reject("sideAssign", "1/1")
p.atHome = false
reject("sideAssign", "1/4")
local job = SideJobs.offer(p, Catalog, 2)
accept("sideAssign", job.id)
reject("sideAssign", job.id)
reject("sideAssign", "1/3")
reject("sideCollect", job.id)
accept("sideCrate", "1")
reject("sideCrate", "1")
assert(p.cash == 0 and SideJobs.available(p) == 0)
reject("sideBoot", "1/1")
reject("sideSell", "1/1")
local used = {}
for i = 1, 3 do
	local token = "1/" .. i
	local donor = SideJobs.donor(p.build)
	assert(not used[donor])
	used[donor] = true
	reject("sideFit", token)
	reject("sidePull", token .. "/" .. (donor % 3 + 1))
	accept("sidePull", token .. "/" .. donor)
	resume()
	reject("sidePull", token .. "/" .. donor)
	accept("sideFit", token)
	reject("sideFit", token)
end
reject("sideSell", "1/4")
accept("sideBoot", "1/4")
reject("sideBoot", "1/4")
resume()
accept("sideSell", "1/4")
reject("sideSell", "1/4")
assert(p.cash == SideJobs.sale and p.rebuilds == 1 and p.flips == 0)
reject("sideCrate", "2")
p.flips += 1
reject("sideCrate", "1")
assert(SideJobs.available(p) == 1)
now += job.duration - 0.01
reject("sideCollect", job.id)
now += 0.01
reject("sideCollect", "1/1")
accept("sideCollect", job.id)
reject("sideCollect", job.id)
reject("sideAssign", job.id)
assert(p.cash == SideJobs.sale + job.pay and p.assists == 1 and p.jobs == 1)
accept("sideAssign", "2/1")
p.owned.exchange = true
accept("source", Catalog.lot(p, 1).lot)
now += 60
resume()
assert(p.phase == "repair" and p.assistant.due <= now and p.job)
reject("sideCollect", "2/1")
reject("sideCrate", "2")
print("PASS  Sora's second bench, donor selection, rebuilds, replay rejection and saved progress")
