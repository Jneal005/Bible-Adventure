--!strict
-- Remembers the last checkpoint a player reached and brings them back there.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("CheckpointRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local S = Layout.STUDS_PER_METRE
local FEET = 3 -- studs from the middle of a standing character to the ground
local showMessage = Remotes.event("ShowMessage")

-- Roblox places a new character before this runs, so move it once it is ready.
local function bringBack(player: Player, character: Model)
	local checkpoint = Rules.find(Layout.CHECKPOINTS, Session.get(player).checkpoint)
	if not checkpoint then
		return
	end
	character:WaitForChild("HumanoidRootPart")
	local at = Vector3.new(checkpoint.at[1], checkpoint.at[2], checkpoint.at[3]) * S + Vector3.new(0, FEET + 0.2, 0)
	-- Face the middle of the area.
	character:PivotTo(CFrame.lookAt(at, Vector3.new(0, at.Y, 0)))
	character:SetAttribute("Placed", true)
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function(character)
		bringBack(player, character)
	end)
	if player.Character then
		bringBack(player, player.Character)
	end
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	watch(player)
end

while true do
	task.wait(0.25)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			local p = root.Position
			local here = Rules.reached(Layout.CHECKPOINTS, p.X / S, (p.Y - FEET) / S, p.Z / S)
			local data = Session.get(player)
			if here and data.checkpoint ~= here.id then
				data.checkpoint = here.id
				task.spawn(Session.save, player) -- do not hold up the others
				showMessage:FireClient(player, here.name, "If you fall, you will come back to this place.")
			end
		end
	end
end
