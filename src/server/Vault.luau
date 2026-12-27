-- One owner per player. An expired owner can never write over a later session.
local Vault = {}
Vault.__index = Vault
local leaseSeconds = 240

local function snapshot(t)
	local copy = {}
	for k, v in pairs(t) do
		copy[k] = if type(v) == "table" then snapshot(v) else v
	end
	return copy
end

function Vault.new(store, uid, token, clock)
	return setmetatable({
		store = store,
		uid = uid,
		key = "User_" .. uid,
		token = token,
		clock = clock or os.time,
	}, Vault)
end

function Vault:load()
	local status = "error"
	local ok, record = pcall(function()
		return self.store:UpdateAsync(self.key, function(old)
			local now = self.clock()
			if old and old.owner and old.owner ~= self.token and now < old.expiry then
				status = "busy"
				return nil
			end
			if old and old.profile and old.profile.version ~= 1 then
				status = "version"
				return nil
			end
			status = "ok"
			return { owner = self.token, expiry = now + leaseSeconds, profile = old and old.profile }, {
				self.uid,
			}
		end)
	end)
	if not ok then
		return "error"
	end
	return status, record and record.profile
end

function Vault:save(profile, release)
	local frozen = snapshot(profile)
	local status = "error"
	local ok = pcall(function()
		self.store:UpdateAsync(self.key, function(old)
			if not old or old.owner ~= self.token then
				status = "lost"
				return nil
			end
			status = "ok"
			if release then
				return { profile = frozen }, { self.uid }
			end
			return { owner = self.token, expiry = self.clock() + leaseSeconds, profile = frozen }, { self.uid }
		end)
	end)
	return if ok then status else "error"
end

-- Unlike an autosave, the final write has no later periodic save to recover it.
-- Retry transient failures for at most one lease, checking ownership on every attempt.
function Vault:release(profile, waitForRetry)
	local deadline = self.clock() + leaseSeconds
	local delay = 1
	while true do
		local result = self:save(profile, true)
		local remaining = deadline - self.clock()
		if result ~= "error" or remaining <= 0 then
			return result
		end
		waitForRetry(math.min(delay, remaining))
		delay = math.min(delay * 2, 12)
	end
end

return Vault
