--!strict
-- The sounds all around this player. They follow the place, the hour and, in
-- GEN 1, the day (Sounds.mix), and always fade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Field = require(Shared:WaitForChild("Field"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Sounds = require(Shared:WaitForChild("Sounds"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer

local loops: { [string]: Sound } = {}
for name, heard in Sounds.LOOPS do
	local sound = Instance.new("Sound")
	sound.Name = "Around_" .. name
	sound.SoundId = "rbxassetid://" .. heard.id
	sound.Looped = true
	sound.Volume = 0
	sound.Parent = SoundService
	loops[name] = sound
end

local mix = Sounds.mix({})
local looked = 0
RunService.Heartbeat:Connect(function(dt)
	if os.clock() - looked > 0.3 then
		looked = os.clock()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local middle = Vector3.new(Field.ORIGIN[1], 0, Field.ORIGIN[2]) * S
		mix = Sounds.mix({
			world = player:GetAttribute("World") :: string?,
			high = player:GetAttribute("High") :: number?,
			mood = player:GetAttribute("Mood") :: string?,
			around = player:GetAttribute("Around") :: string?,
			field = root ~= nil and ((root.Position - middle) * Vector3.new(1, 0, 1)).Magnitude < 120 * S,
		})
	end
	for name, sound in loops do
		local want = Sounds.loopVolume(name, mix[name] or 0)
		-- A living thing that must not be heard here stops much sooner.
		local pace = if Sounds.LOOPS[name].alive and want == 0 then 3 else 0.8
		sound.Volume += (want - sound.Volume) * (1 - math.exp(-pace * dt))
		if want > 0 and not sound.Playing then
			sound:Play()
		elseif want == 0 and sound.Volume < Sounds.loopVolume(name, 0.004) and sound.Playing then
			sound:Pause()
		end
	end
end)
