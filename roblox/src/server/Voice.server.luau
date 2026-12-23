--!strict
-- Keeps each player's reading-aloud choice (shared/Voice) with their progress, and
-- shows it to their own computer as attributes (client/Narrate reads them).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Voice = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Voice"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local function show(player: Player, choice: Voice.Choice)
	player:SetAttribute("VoiceOn", choice.on)
	player:SetAttribute("VoiceId", choice.id)
	player:SetAttribute("VoiceSpeed", choice.speed)
end

Remotes.event("Voice").OnServerEvent:Connect(function(player, raw)
	local choice = Voice.clean(raw)
	Session.get(player).voice = choice
	show(player, choice)
end)

local function arrive(player: Player)
	show(player, Voice.clean(Session.get(player).voice))
end
Players.PlayerAdded:Connect(arrive)
for _, player in Players:GetPlayers() do
	task.spawn(arrive, player)
end
