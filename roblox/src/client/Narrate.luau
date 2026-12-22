--!strict
-- Reads the words of a window aloud, on this player's own computer only, in the
-- voice they chose (shared/Voice). A new window, or the window going away, stops
-- the reading. If the voice cannot be had, nothing is heard and the words still
-- show.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Voice = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Voice"))

local player = Players.LocalPlayer
local Narrate = {}

local speech: AudioTextToSpeech? = nil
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
end

-- Reads the words; first "Genesis, chapter 2" when a new chapter begins.
function Narrate.say(text: string, citation: string?)
	Narrate.stop()
	local choice = Narrate.choice()
	if not choice.on then
		return
	end
	local pieces = Voice.pieces(text)
	local heading
	heading, chapter = Voice.heading(citation, chapter)
	if heading then
		table.insert(pieces, 1, heading)
	end
	local mine = reading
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
				voice.VoiceId = choice.id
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
