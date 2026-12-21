--!strict
-- Takes a player to another place in the world (Gameplay addition). The screen
-- is covered, and they are held still, until their own computer has the ground
-- they will stand on. Letting go sooner drops them through the world.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eden = require(Shared:WaitForChild("Eden"))
local Field = require(Shared:WaitForChild("Field"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Naming = require(Shared:WaitForChild("Naming"))
local NewLand = require(Shared:WaitForChild("NewLand"))
local Stage = require(Shared:WaitForChild("StoryStage"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))

local S = Layout.STUDS_PER_METRE
local FEET = 3 -- studs from the middle of a standing character to the ground
local covered = Remotes.event("Travel")
local PATIENCE = 30 -- seconds to wait for a slow computer

type Place = { at: Vector3, facing: Vector3, ownEyes: boolean }
local function inEden(x: number, z: number): Vector3
	return Vector3.new(Eden.ORIGIN[1] + x, Eden.height(x, z), Eden.ORIGIN[2] + z) * S
end
local function inField(at: { number }): Vector3
	return Vector3.new(Field.ORIGIN[1] + at[1], Field.height(at[1], at[2]), Field.ORIGIN[2] + at[2]) * S
end
local Travel = {}
Travel.PLACES = {
	-- Seen through the player's own eyes: the provisional choice for everything
	-- before GEN 3:7 (DECISION_LOG.md).
	eden = { at = inEden(Eden.SPAWN[1], Eden.SPAWN[2]), facing = inEden(Eden.MIDST[1], Eden.MIDST[2]), ownEyes = true },
	lawn = { at = inEden(Naming.STAND[1], Naming.STAND[2]), facing = inEden(Naming.FACE[1], Naming.FACE[2]), ownEyes = true },
	tree = { at = inEden(Stage.WATCH[1], Stage.WATCH[2]), facing = inEden(Eden.KNOWLEDGE[1], Eden.KNOWLEDGE[2]), ownEyes = true },
	open = { at = inEden(Stage.OPEN[1], Stage.OPEN[2]), facing = inEden(Naming.FACE[1], Naming.FACE[2]), ownEyes = false },
	field = { at = inField(Field.SPAWN), facing = inField(Field.ROW), ownEyes = false },
	-- GEN 1 is watched from here; nobody is seen (Witness.client side).
	newland = {
		at = Vector3.new(NewLand.ORIGIN[1] + NewLand.TREE[1] - 12, NewLand.height(NewLand.TREE[1] - 12, NewLand.TREE[2]), NewLand.ORIGIN[2] + NewLand.TREE[2]) * S,
		facing = Vector3.new(NewLand.ORIGIN[1], 0, NewLand.ORIGIN[2] - 60) * S,
		ownEyes = false,
	},
	stone = { at = Vector3.new(Layout.STORY_STONE[1], 0, Layout.STORY_STONE[2] - 1.5) * S, facing = Vector3.new(0, 0, 20) * S, ownEyes = false }, -- before the story stone
	home = { at = Vector3.new(Layout.EDEN_WAY[1], 0, Layout.EDEN_WAY[2] - 1.6) * S, facing = Vector3.new(0, 0, 20) * S, ownEyes = false },
} :: { [string]: Place }
-- The newer lands list their own.
for name, place in Lands.places() do
	local ax, ay, az = Lands.point(place.land, place.at)
	local fx, fy, fz = Lands.point(place.land, place.face)
	Travel.PLACES[name] = { at = Vector3.new(ax, ay + (place.high or 0), az) * S, facing = Vector3.new(fx, fy, fz) * S, ownEyes = place.own == true }
end

-- Through their own eyes, or from behind. Roblox keeps the last distance, so
-- coming out of their eyes needs a push back.
function Travel.view(player: Player, ownEyes: boolean)
	if ownEyes then
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	elseif player.CameraMode ~= Enum.CameraMode.Classic then
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 13
		task.delay(0.6, function()
			player.CameraMinZoomDistance = 0.5
		end)
	end
end

local landed: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
covered.OnServerEvent:Connect(function(player)
	landed[player] = true
end)

local going: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function Travel.go(player: Player, name: string)
	local place = Travel.PLACES[name]
	-- A move asked for while another is still on its way waits for it, and then
	-- goes: skipping it would leave the player behind in the last place.
	local waited = os.clock()
	while going[player] and player.Parent and os.clock() - waited < PATIENCE + 15 do
		task.wait(0.1)
	end
	if going[player] or not place or not player.Character then
		return
	end
	going[player] = true
	covered:FireClient(player, true)
	local at = place.at + Vector3.new(0, FEET + 0.5, 0)
	pcall(function()
		player:RequestStreamAroundAsync(at, 6)
	end)
	task.wait(0.4) -- let the cover finish fading in
	-- A player who dies or resets on the way comes back to life here too, not in the village.
	for _ = 1, 3 do
		local character = player.Character
		if not character then
			local began = os.clock()
			repeat
				task.wait(0.2)
			until player.Character or not player.Parent or os.clock() - began > 10
			character = player.Character
		end
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not (character and humanoid and root and root:IsA("BasePart")) then
			break
		end
		if humanoid.Health > 0 then
			root.Anchored = true
			landed[player] = nil
			character:PivotTo(CFrame.lookAt(at, Vector3.new(place.facing.X, at.Y, place.facing.Z)))
			Travel.view(player, place.ownEyes)
			covered:FireClient(player, true, at, place.facing)
			local began = os.clock()
			while not landed[player] and player.Parent and player.Character == character and os.clock() - began < PATIENCE do
				task.wait(0.1)
			end
			root.Anchored = false
			if player.Character == character then
				break
			end
		else
			local began = os.clock()
			repeat
				task.wait(0.2)
			until player.Character ~= character or not player.Parent or os.clock() - began > 10
		end
		covered:FireClient(player, true)
	end
	covered:FireClient(player, false)
	going[player] = nil
end

return Travel
