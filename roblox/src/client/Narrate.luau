--!strict
-- Reads the words of a window aloud, on this player's own computer only, in the
-- voice they chose (shared/Voice). A new window, or the window going away, stops
-- the reading. If the voice cannot be had, nothing is heard and the words still
-- show.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Voice = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Voice"))
local Readings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Readings"))

local player = Players.LocalPlayer
local Narrate = {}

local speech: AudioTextToSpeech? = nil
local recording: Sound? = nil -- a person reading (Voice.READERS)
local chapter: string? = nil -- the chapter last read from
local reading = 0 -- counts readings, so an old one stops when a new one starts

local function make(): AudioTextToSpeech?
	if speech then
		return speech
	end
	local ok = pcall(function()
		local voice = Instance.new("AudioTextToSpeech")
		voice.Name = "Narrator"
		voice.AutoLocalize = false -- the words exactly as written, never translated
		voice.Volume = 1.6
		local out = Instance.new("AudioDeviceOutput")
		out.Name = "NarratorOut"
		out.Player = player
		local wire = Instance.new("Wire")
		wire.SourceInstance, wire.TargetInstance = voice, out
		wire.Parent, out.Parent, voice.Parent = voice, voice, SoundService
		speech = voice
	end)
	return if ok then speech else nil
end

function Narrate.choice(): Voice.Choice
	return Voice.clean({ on = player:GetAttribute("VoiceOn"), id = player:GetAttribute("VoiceId"), speed = player:GetAttribute("VoiceSpeed") })
end

function Narrate.stop()
	reading += 1
	if speech then
		pcall(function()
			(speech :: AudioTextToSpeech):Pause()
		end)
	end
	if recording then
		(recording :: Sound):Stop()
	end
end

-- Plays the verses one after another from their recordings.
local function play(clips: { Voice.Clip }, rate: number, mine: number)
	local sound = recording
	if not sound then
		local made = Instance.new("Sound")
		made.Name = "Reader"
		made.Volume = 1.4
		made.PlaybackRegionsEnabled = true
		made.Parent = SoundService
		recording = made
		sound = made
	end
	local reader = sound :: Sound
	for _, clip in clips do
		if reading ~= mine then
			return
		end
		if reader.SoundId ~= clip.asset then
			reader.SoundId = clip.asset
			local began = os.clock()
			while not reader.IsLoaded and os.clock() - began < 10 and reading == mine do
				task.wait(0.1)
			end
		end
		if reading ~= mine or not reader.IsLoaded then
			return
		end
		reader.PlaybackSpeed = rate
		reader.PlaybackRegion = NumberRange.new(clip.from, clip.to)
		reader.TimePosition = clip.from
		reader:Play()
		local long = (clip.to - clip.from) / rate + 1
		local began = os.clock()
		task.wait(0.2)
		while reading == mine and reader.IsPlaying and os.clock() - began < long do
			task.wait(0.1)
		end
		reader:Stop()
	end
end

-- A few seconds of a voice, to hear it before choosing it: a reader's first
-- recorded verse, or a short line in Roblox's voice. Plays whether reading is on or not.
local SAMPLES = { "GEN 1:1", "JOS 1:1", "LUK 2:1", "1SA 3:4" }
function Narrate.sample(id: string, speed: string)
	Narrate.stop()
	local mine = reading
	local rate = Voice.rate({ on = true, id = id, speed = speed })
	if not Voice.spoken(id) then
		local verses = Readings.VERSES[id]
		for _, ref in SAMPLES do
			local clip = verses and verses[ref]
			local asset = clip and Readings.ASSETS[clip[1]] or ""
			if asset ~= "" then
				local stop = math.min(clip[3], clip[2] + 7)
				task.spawn(play, { { asset = "rbxassetid://" .. asset, from = clip[2], to = stop } }, rate, mine)
				return
			end
		end
		return
	end
	task.spawn(function()
		local voice = make()
		if not voice then
			return
		end
		local ok = pcall(function()
			voice.VoiceId = id
			voice.Speed = rate
			voice.Text = "This voice will read the words aloud."
			voice.TimePosition = 0
			if voice:LoadAsync() ~= Enum.AssetFetchStatus.Success then
				error("not loaded")
			end
		end)
		if ok and reading == mine then
			voice:Play()
		end
	end)
end

-- Reads the words; first "Genesis, chapter 2" when a new chapter begins. "refs"
-- are the verses the words are, when they are scripture: those can be read by a
-- person who recorded them (Voice.clips). Anything else is read by Roblox's voice.
function Narrate.say(text: string, citation: string?, refs: { string }?)
	Narrate.stop()
	local choice = Narrate.choice()
	if not choice.on then
		return
	end
	local heading
	heading, chapter = Voice.heading(citation, chapter)
	local mine = reading
	local clips = refs and Voice.clips(choice.id, refs)
	if clips then -- a person reads it; their reading has no heading of its own
		task.spawn(play, clips, Voice.rate(choice), mine)
		return
	end
	local pieces = Voice.pieces(text)
	if heading then
		table.insert(pieces, 1, heading)
	end
	local spoken = if Voice.spoken(choice.id) then choice.id else Voice.SPOKEN[1].id
	task.spawn(function()
		local voice = make()
		if not voice then
			return
		end
		for _, piece in pieces do
			if reading ~= mine then
				return
			end
			local ok = pcall(function()
				voice.VoiceId = spoken
				voice.Speed = Voice.rate(choice)
				voice.Text = piece
				voice.TimePosition = 0
				if voice:LoadAsync() ~= Enum.AssetFetchStatus.Success then
					error("not loaded")
				end
			end)
			if not ok or reading ~= mine then
				return
			end
			voice:Play()
			local began = os.clock()
			while reading == mine and not voice.IsPlaying and os.clock() - began < 2 do
				task.wait(0.05) -- it may take a moment to begin
			end
			while reading == mine and voice.IsPlaying and os.clock() - began < 60 do
				task.wait(0.1)
			end
		end
	end)
end

return Narrate
