local Passes = require("../src/server/Passes")
local Catalog = require("../src/shared/PassCatalog")
local player = { UserId = 12 }
local market = { PromptGamePassPurchaseFinished = {} }
local finished, pause, errorCount, calls, changes = nil, false, 0, 0, 0
local inventory, delayed = {}, {}
local function runRetry()
	assert(#delayed == 1)
	table.remove(delayed, 1)()
end
function market.PromptGamePassPurchaseFinished:Connect(callback)
	finished = callback
end
function market:UserOwnsGamePassAsync(uid, id)
	assert(uid == player.UserId and (id == 25 or id == 32))
	calls += 1
	if errorCount > 0 then
		errorCount -= 1
		error("service offline")
	end
	local result = inventory[id] == true
	if pause and id == 25 then
		coroutine.yield()
	end
	return result
end

local function setup(catalog, preview)
	return Passes.new(function(user, flags)
		assert(user == player)
		changes += 1
		flags.sunset = false -- callbacks cannot mutate server access
	end, {
		catalog = catalog,
		preview = preview,
		market = market,
		defer = function(callback)
			callback()
		end,
		wait = function() end,
		delay = function(seconds, callback)
			assert(seconds >= 8)
			table.insert(delayed, callback)
		end,
	})
end

local studio = setup(Catalog, true)
studio:load(player)
assert(studio.preview and studio:owns(player, "sunset") and studio:owns(player, "deepsea"))
assert(studio:flags(player).customers and studio:flags(player).vip)
assert(not studio:owns(player, "bogus") and calls == 0 and not finished)
studio:remove(player)
assert(not studio:owns(player, "sunset"))

for _, config in ipairs({
	{ sunset = { id = 0 }, deepsea = { id = -2 } },
	{ sunset = { id = 25 }, deepsea = { id = 25 } },
}) do
	local disabled = setup(config, false)
	disabled:load(player)
	finished(player, 25, true)
	assert(not disabled:owns(player, "sunset") and calls == 0)
end

local live = setup({ sunset = { id = 25 }, deepsea = { id = 32 } }, false)
inventory[32] = true
live:load(player)
assert(live:flags(player).sunset == false and live:owns(player, "deepsea"))
local before = calls
finished(player, 25, false)
finished(player, 16, true)
assert(calls == before)
finished(player, 25, true)
assert(not live:owns(player, "sunset"), "prompt alone cannot grant access")
inventory[25] = true
errorCount = 1
finished(player, 25, true)
before = calls
runRetry()
assert(calls == before, "new purchase supersedes earlier retry")
assert(live:owns(player, "sunset"))
inventory[25] = false
assert(not live:owns(player, "sunset"), "revoked before application")

pause = true
local join = coroutine.create(function()
	live:load(player)
end)
assert(coroutine.resume(join))
pause, inventory[25] = false, true
finished(player, 25, true)
assert(coroutine.resume(join))
assert(live:flags(player).sunset, "slow join cannot undo purchase")

pause = true
local stale = coroutine.create(function()
	assert(not live:owns(player, "sunset"))
end)
assert(coroutine.resume(stale))
before = changes
live:remove(player)
assert(coroutine.resume(stale))
assert(changes == before and not next(live:flags(player)))
-- Resolve the saved mat first even when join verification initially fails.
pause, errorCount = false, 3
live:load(player, "sunset")
assert(live:flags(player).sunset == nil and live:flags(player).deepsea)
runRetry()
assert(live:flags(player).sunset)

-- A stale negative after checkout should not present another Buy button.
inventory[25] = false
live:load(player)
finished(player, 25, true)
assert(live:flags(player).sunset == nil)
runRetry()
inventory[25] = true
runRetry()
assert(live:flags(player).sunset and #delayed == 0)

-- A sustained outage must not cause an unbounded polling loop.
errorCount = 20
before = calls
assert(not live:owns(player, "sunset"))
for _ = 1, 3 do
	runRetry()
end
assert(calls == before + 6 and #delayed == 0 and live:flags(player).sunset == nil)

-- A delayed callback for an old session must not touch a rejoining player.
errorCount = 3
live:load(player, "sunset")
live:remove(player)
live:load(player)
before = calls
runRetry()
assert(calls == before and live:flags(player).sunset)

-- Profile preferences survive, verified permissions do not. Use the same flags
-- as the server receives after a join check or a completed purchase.
local Workshop = require("../src/server/Workshop")
local Jobs = require("../src/shared/Catalog")
local Repairs = require("../src/shared/Repairs")
local benefits = setup({ customers = { id = 25 }, vip = { id = 32 } }, false)
inventory[25], inventory[32] = false, false
benefits:load(player)
local sim = Workshop.new(Jobs, Repairs)
local p = sim.data
sim.passes = benefits:flags(player)
assert(not sim:act(0, "setting", "autoPost"))
assert(sim:act(0, "post") and p.due == 5)
p.phase = "fixed"
assert(sim:act(5, "ready", nil, 1) and p.due == 8)
inventory[25], inventory[32] = true, true
finished(player, 25, true)
finished(player, 32, true)
sim.passes = benefits:flags(player)
assert(sim:act(6, "setting", "autoPost"))
p.pet = "cat"
assert(sim:advance(8))
local preview = table.clone(p)
preview.passes = sim.passes
local quote = Jobs.reward(preview)
assert(quote.total == Jobs.reward(p).total + 25)
assert(sim:act(8, "pay", nil, 1) and p.cash == quote.total and p.receipt.tip == 40 and p.receipt.vip == 25)
assert(not sim:act(8, "pay", nil, 1))
local ok, event = sim:act(9, "next", nil, 1)
assert(ok and event == "post" and p.phase == "arriving" and p.job.id == 2 and p.due == 11.5)
assert(not sim:act(9, "next", nil, 1) and not sim:act(9, "post"))
assert(not sim:advance(11.4) and sim:advance(11.5))
p.phase = "fixed"
assert(sim:act(12, "ready", nil, 2) and p.due == 13.5)
assert(sim:advance(13.5) and sim:act(14, "pay", nil, 2))
p.owned.shop, p.owned.clerk = true, true
assert(sim:act(15, "next", nil, 2) and p.due == 16.5)
assert(sim:advance(16.5))
p.phase = "fixed"
assert(sim:act(17, "ready", nil, 3) and p.due == 18)
assert(sim:advance(18))
p.job.resale = true
assert(Jobs.reward(p, sim.passes).tip == 0)
p.job.resale, p.job.warranty = nil, true
assert(sim:act(18, "pay", nil, 3) and p.receipt.total == 0 and p.receipt.vip == 0)
assert(p.settings.autoPost and not p.passes)
sim = Workshop.new(Jobs, Repairs, p)
assert(sim:act(19, "next", nil, 3) and p.phase == "idle")
assert(sim:act(20, "post") and p.due == 23)
print("PASS  Studio previews, verified passes, deferred recovery, revocation and session races")
