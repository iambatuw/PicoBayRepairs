local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Repairs = require(Shared.Repairs)
local Workshop = require(script.Parent.Workshop)
local Vault = require(script.Parent.Vault)
local Passes = require(script.Parent.Passes)
local PassCatalog = require(Shared.PassCatalog)

-- The workshop uses a first-person workbench and a private diorama for each player.
Players.CharacterAutoLoads = false
local preview = workspace:FindFirstChild("BayPreview")
if preview then
	for _, model in preview:GetChildren() do
		model.Parent = ReplicatedStorage.BayArt
	end
	preview:Destroy()
end
local live = game.GameId > 0 and not RunService:IsStudio()
local store = if live then DataStoreService:GetDataStore("PicoBay_Workshops_v1") else nil
local line = Instance.new("RemoteEvent")
line.Name = "PicoLine"
local sessions = {}
local closing = false
local passes = Passes.new(function(player, flags)
	local session = sessions[player]
	if session and session.model and not session.leaving then
		session.model.passes = flags
		if session.requested then
			line:FireClient(player, "passes", flags)
		end
	end
end)

local function clock()
	return workspace:GetServerTimeNow()
end

local function sync(player, session, event)
	local data = table.clone(session.model.data)
	if
		data.job
		and data.job.probes
		and (data.phase == "arriving" or data.phase == "dropoff" or data.phase == "diagnosis")
	then
		data.job = table.clone(data.job)
		data.job.brokenGlass = data.job.fault == "display" or data.job.shattered
		data.job.fault = nil
	end
	data.travel = if data.due then math.max(0, data.due - clock()) else 0
	data.saving = live
	data.passes = session.model.passes
	line:FireClient(player, "state", data, event)
end

local function retry(f)
	local result, value
	for attempt = 1, 4 do
		result, value = f()
		if result ~= "error" and result ~= "busy" then
			break
		end
		if attempt < 4 then
			task.wait(2 ^ (attempt - 1) + math.random() * 0.4)
		end
	end
	return result, value
end

-- A leave during autosave queues exactly one final save behind the outstanding write.
local function flush(player, session)
	if session.flushing or not session.model then
		return
	end
	session.flushing = true
	if session.vault then
		repeat
			local release = session.leaving
			session.nextSave = os.clock() + 60 + math.random(0, 15)
			local result
			if release then
				result = session.vault:release(session.model.data, task.wait)
			else
				result = retry(function()
					if session.leaving then
						-- Stop backing off an autosave and proceed straight to the final write.
						return "leaving"
					end
					return session.vault:save(session.model.data, false)
				end)
			end
			if result == "lost" then
				session.leaving = true
				if player.Parent then
					player:Kick("Your workshop opened in another session. Please rejoin.")
				end
				break
			elseif result ~= "ok" and result ~= "leaving" then
				warn("Pico Bay could not save the workshop after retries")
				session.nextSave = math.min(session.nextSave, os.clock() + 12)
				if not release and not session.leaving then
					line:FireClient(player, "notice", "Save delayed. Retrying shortly.")
				end
			end
		until release or not session.leaving
	end
	session.flushing = false
	if session.leaving and sessions[player] == session then
		sessions[player] = nil
	end
end

local function leave(player)
	passes:remove(player)
	local session = sessions[player]
	if not session then
		return
	end
	if session.waiting then
		session.waiting:Disconnect()
	end
	session.leaving = true
	if session.loading then
		return
	end
	if session.model then
		flush(player, session)
	else
		sessions[player] = nil
	end
end

local function enter(player)
	if closing or sessions[player] then
		return
	end
	local session = {
		leaving = false,
		loading = false,
		tokens = 32,
		last = os.clock(),
		lastSync = -10,
		nextSave = os.clock() + 60 + math.random(0, 15),
	}
	sessions[player] = session
	local function load()
		if session.leaving or session.loading or session.model then
			return
		end
		if player.Presence ~= Enum.PlayerPresence.Connected then
			return
		end
		session.loading = true
		if session.waiting then
			session.waiting:Disconnect()
		end
		local saved
		if store then
			session.vault = Vault.new(store, player.UserId, HttpService:GenerateGUID(false))
			local status, profile = retry(function()
				return session.vault:load()
			end)
			if status ~= "ok" then
				sessions[player] = nil
				if player.Parent then
					player:Kick("Your workshop is still busy. Rejoin in a moment to keep your save safe.")
				end
				return
			end
			saved = profile
		end
		session.model = Workshop.new(Catalog, Repairs, saved)
		session.loading = false
		if session.leaving then
			flush(player, session)
			return
		end
		passes:load(player, session.model.data.settings.finish)
		session.model.passes = passes:flags(player)
		session.model:advance(clock())
		if session.requested then
			sync(player, session, "load")
		end
	end
	session.waiting = player:GetPropertyChangedSignal("Presence"):Connect(load)
	load()
end

line.OnServerEvent:Connect(function(player, verb, key, ticket, index, seconds)
	local session = sessions[player]
	if not session or session.leaving or closing then
		return
	end
	local now = os.clock()
	session.tokens = math.min(32, session.tokens + (now - session.last) * 30)
	session.last = now
	if session.tokens < 1 then
		return
	end
	session.tokens -= 1
	if verb == "sync" then
		session.requested = true
		if session.model and now - session.lastSync > 0.75 then
			session.lastSync = now
			sync(player, session, "sync")
		end
		return
	end
	local model = session.model
	if not model then
		return
	end
	if verb == "finish" then
		if
			model.data.phase ~= "idle"
			or type(key) ~= "string"
			or (key ~= "classic" and not (PassCatalog[key] and PassCatalog[key].mat))
		then
			return
		end
		if session.finishPending or now < (session.nextFinish or 0) then
			return
		end
		session.finishPending = true
		session.nextFinish = now + 0.45
		local ok = key == "classic" or passes:owns(player, key)
		session.finishPending = nil
		if sessions[player] ~= session or session.leaving or closing or model.data.phase ~= "idle" then
			return
		end
		if not ok then
			line:FireClient(player, "notice", "Could not verify that theme. Try again later.")
			return
		end
		model.data.settings.finish = if key == "classic" then nil else key
		sync(player, session, "finish")
		return
	end
	local ok, result = model:act(clock(), verb, key, ticket, index, seconds)
	if result == "hot" or result == "cold" then
		line:FireClient(player, "miss", result, model.data.errors)
	elseif ok then
		if result == "started" then
			return
		end
		if result == "mark" then
			line:FireClient(player, "mark", ticket, index, key, model.data.progress[key])
		else
			sync(player, session, result)
			if
				result == "pay"
				or result == "nightStamp"
				or result == "nightBuy"
				or result == "supply"
				or result == "scope"
				or result == "cleaned"
				or string.sub(result, 1, 4) == "side"
				or result == "buy"
				or result == "order"
				or result == "fit"
				or result == "press"
				or result == "hatch"
				or result == "source"
				or result == "sell"
				or result == "cleared"
				or result == "travel"
			then
				-- Coalesce purchases without writing for every frame or screw.
				session.nextSave = math.min(session.nextSave, now + 6)
			end
		end
	end
end)

Players.PlayerAdded:Connect(enter)
Players.PlayerRemoving:Connect(leave)
for _, player in Players:GetPlayers() do
	task.spawn(enter, player)
end
line.Parent = ReplicatedStorage

task.spawn(function()
	while not closing do
		task.wait(0.1)
		for player, session in pairs(sessions) do
			if session.model and not session.leaving then
				if session.model:advance(clock()) and session.requested then
					sync(player, session, "arrived")
				end
				if live and os.clock() >= session.nextSave and not session.flushing then
					task.spawn(flush, player, session)
				end
			end
		end
	end
end)

game:BindToClose(function()
	closing = true
	for player in pairs(sessions) do
		task.spawn(leave, player)
	end
	local deadline = os.clock() + 25
	while next(sessions) and os.clock() < deadline do
		task.wait(0.1)
	end
end)
