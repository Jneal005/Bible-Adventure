--!strict
-- Takes a player to another place in the world (Gameplay addition). The screen
-- is covered, and they are held still, until their own computer has the ground
-- they will stand on. Letting go sooner drops them through the world.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eden = require(Shared:WaitForChild("Eden"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Naming = require(Shared:WaitForChild("Naming"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local S = Layout.STUDS_PER_METRE
local FEET = 3 -- studs from the middle of a standing character to the ground
local covered = Remotes.event("Travel")
local PATIENCE = 30 -- seconds to wait for a slow computer

type Place = { at: Vector3, facing: Vector3, ownEyes: boolean }
local function inEden(x: number, z: number): Vector3
	return Vector3.new(Eden.ORIGIN[1] + x, Eden.height(x, z), Eden.ORIGIN[2] + z) * S
end
local Travel = {}
Travel.PLACES = {
	-- Seen through the player's own eyes: the provisional choice for everything
	-- before GEN 3:7 (DECISION_LOG.md).
	eden = { at = inEden(Eden.SPAWN[1], Eden.SPAWN[2]), facing = inEden(Eden.MIDST[1], Eden.MIDST[2]), ownEyes = true },
	lawn = { at = inEden(Naming.STAND[1], Naming.STAND[2]), facing = inEden(Naming.FACE[1], Naming.FACE[2]), ownEyes = true },
	home = { at = Vector3.new(Layout.EDEN_WAY[1], 0, Layout.EDEN_WAY[2] - 1.6) * S, facing = Vector3.new(0, 0, 20) * S, ownEyes = false },
} :: { [string]: Place }

local landed: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
covered.OnServerEvent:Connect(function(player)
	landed[player] = true
end)

local going: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function Travel.go(player: Player, name: string)
	local place = Travel.PLACES[name]
	local character = player.Character
	if going[player] or not place or not character then
		return
	end
	going[player] = true
	covered:FireClient(player, true)
	local at = place.at + Vector3.new(0, FEET + 0.5, 0)
	pcall(function()
		player:RequestStreamAroundAsync(at, 6)
	end)
	task.wait(0.4) -- let the cover finish fading in
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if player.Character == character and humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		root.Anchored = true
		landed[player] = nil
		character:PivotTo(CFrame.lookAt(at, Vector3.new(place.facing.X, at.Y, place.facing.Z)))
		player.CameraMode = if place.ownEyes then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
		covered:FireClient(player, true, at, place.facing)
		local began = os.clock()
		while not landed[player] and player.Parent and os.clock() - began < PATIENCE do
			task.wait(0.1)
		end
		root.Anchored = false
	end
	covered:FireClient(player, false)
	going[player] = nil
end

return Travel
