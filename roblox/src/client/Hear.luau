--!strict
-- Plays a single sound (Sounds.ONCE), each time a little different.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sounds = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sounds"))

return function(name: string)
	local from = Sounds.ONCE[name]
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = "rbxassetid://" .. from.ids[math.random(#from.ids)]
	sound.Volume = from.volume
	sound.PlaybackSpeed = 0.94 + math.random() * 0.12
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 12)
end
