-- Free non-musical effects from Roblox and ProSoundEffects on the Creator Store.
local SoundService = game:GetService("SoundService")
local Foley = {}
Foley.__index = Foley
local library = {
	click = { 15675032796, 0.38 },
	check = { 15675059323, 0.32 },
	pop = { 15675055424, 0.38 },
	swipe = { 15675037413, 0.25 },
	open = { 15674975792, 0.2 },
	snap = { 9119727934, 0.35 },
	driver = { 9118855069, 0.23 },
	pay = { 9113728049, 0.34 },
	bell = { 9119081659, 0.31 },
	post = { 9113142993, 0.32 },
	peel = { 9113836270, 0.2 },
	iron = { 9119165650, 0.14 },
	heat = { 9114743130, 0.09, true },
	surf = { 9120570701, 0.065, true },
	gull = { 9118858279, 0.044 },
}

function Foley.new()
	local self = setmetatable({ tracks = {}, muted = false }, Foley)
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "PicoOutput"
	output.Parent = SoundService
	for key, spec in pairs(library) do
		local player = Instance.new("AudioPlayer")
		player.Name = key
		player.Volume = spec[2]
		player.Looping = spec[3] or false
		player.Asset = "rbxassetid://" .. spec[1]
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
		player.Parent = output
		self.tracks[key] = player
	end
	return self
end

function Foley:play(key, speed)
	local p = self.tracks[key]
	if self.muted or not p or not p.IsReady then
		return
	end
	if p.IsPlaying then
		p:Stop()
	end
	p.PlaybackSpeed = speed or 1
	p.TimePosition = 0
	p:Play()
end

function Foley:loop(key, on)
	local p = self.tracks[key]
	if on and not self.muted then
		if not p.IsPlaying then
			p:Play()
		end
	else
		p:Stop()
	end
end

function Foley:set(mute, working)
	self.muted = mute
	if mute then
		for _, p in self.tracks do
			p:Stop()
		end
	else
		self:loop("surf", not working)
	end
end

return Foley
