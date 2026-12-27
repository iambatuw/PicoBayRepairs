-- Access lasts only for this session. The profile stores a preference, never ownership.
local Passes = {}
Passes.__index = Passes
local recoveryDelays = { 8, 25, 60 }

function Passes.new(onChanged, dependencies)
	local config = dependencies
		or {
			catalog = require(game:GetService("ReplicatedStorage").Shared.PassCatalog),
			market = game:GetService("MarketplaceService"),
			preview = game:GetService("RunService"):IsStudio() or game.GameId == 0,
			defer = task.defer,
			delay = task.delay,
			wait = task.wait,
		}
	local self = setmetatable({
		config = config,
		preview = config.preview,
		changed = onChanged,
		sessions = {},
		ids = {},
	}, Passes)
	for key, spec in pairs(config.catalog) do
		local id = spec.id
		if type(id) == "number" and id > 0 and id % 1 == 0 then
			self.ids[id] = if self.ids[id] == nil then key else false
		end
	end
	if not self.preview then
		config.market.PromptGamePassPurchaseFinished:Connect(function(player, id, success)
			local key = self.ids[id]
			if key and success and self.sessions[player] then
				self:_check(player, key, true)
			end
		end)
	end
	return self
end

function Passes:flags(player)
	local session = self.sessions[player]
	return if session then table.clone(session.flags) else {}
end

function Passes:remove(player)
	self.sessions[player] = nil
end

function Passes:_check(player, key, purchased, recovery)
	local session = self.sessions[player]
	local spec = self.config.catalog[key]
	if not session or not spec then
		return false
	end
	if self.preview then
		return true
	end
	if self.ids[spec.id] ~= key then
		return false
	end

	-- A slow join check must never overwrite a newer purchase or another session.
	local request = {}
	session.pending[key] = request
	local owned
	for attempt = 1, (if recovery then 1 else 3) do
		if attempt > 1 then
			self.config.wait(attempt - 1)
		end
		if self.sessions[player] ~= session or session.pending[key] ~= request then
			return false
		end
		local ok, result = pcall(function()
			return self.config.market:UserOwnsGamePassAsync(player.UserId, spec.id)
		end)
		if self.sessions[player] ~= session or session.pending[key] ~= request then
			return false
		end
		if ok and type(result) == "boolean" then
			owned = result
			if owned or not purchased then
				break
			end
		end
	end
	-- Retry in the background without holding the equip handler or letting a stale
	-- negative result offer the same pass again while Roblox confirms the purchase.
	local nextAttempt = (recovery or 0) + 1
	local delay = recoveryDelays[nextAttempt]
	if delay and (owned == nil or (purchased and not owned)) then
		owned = nil
		self.config.delay(delay, function()
			if self.sessions[player] == session and session.pending[key] == request then
				self:_check(player, key, purchased, nextAttempt)
			end
		end)
	else
		session.pending[key] = nil
	end
	if session.flags[key] ~= owned then
		session.flags[key] = owned
		self.changed(player, self:flags(player))
	end
	return owned == true
end

function Passes:owns(player, key)
	local session = self.sessions[player]
	if not session or session.flags[key] ~= true or session.pending[key] then
		return false
	end
	return self:_check(player, key, false)
end

function Passes:load(player, preferred)
	local session = { flags = {}, pending = {} }
	self.sessions[player] = session
	local function queue(key, spec)
		if self.preview then
			session.flags[key] = true
		elseif self.ids[spec.id] == key then
			self.config.defer(function()
				if
					self.sessions[player] == session
					and not session.pending[key]
					and session.flags[key] == nil
				then
					self:_check(player, key, false)
				end
			end)
		end
	end
	-- A repair may resume before the shop opens. Queue its mat first without
	-- making the initial state or repair inputs wait on MarketplaceService.
	local catalog = self.config.catalog
	if catalog[preferred] then
		queue(preferred, catalog[preferred])
	end
	for key, spec in pairs(catalog) do
		if key ~= preferred then
			queue(key, spec)
		end
	end
end

return Passes
