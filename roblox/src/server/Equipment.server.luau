--!strict
-- Puts the equipped item in the character's hand, where everyone can see it.
-- While the arms are full (see Jars) it is put away for the moment.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Items = require(Shared:WaitForChild("Items"))
local EquipRules = require(Shared:WaitForChild("EquipRules"))
local Ready = require(Shared:WaitForChild("InteractionRules"))
local Remotes = require(script.Parent:WaitForChild("Remotes"))
local Session = require(script.Parent:WaitForChild("Session"))

local S = Layout.STUDS_PER_METRE
local remote = Remotes.event("Equip")
local lastUse: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

-- How each item looks: a rod, sizes in metres. "above" is how far its middle
-- sits above the hand, so its foot is near the ground.
local LOOKS = {
	stick = { length = 1.15, width = 0.055, above = 0.05, color = "bark" }, -- for digging, in a story
	staff = { length = 1.5, width = 0.06, above = 0.2, color = "wood" },
}

local function show(player: Player, character: Model)
	local old = character:FindFirstChild("InHand")
	if old then
		old:Destroy()
	end
	local id = player:GetAttribute("Tool") or Session.get(player).equipped.hand -- a story can hand them a tool, or "none"
	local look = id and LOOKS[id]
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not look or player:GetAttribute("ArmsFull") or not hand or not hand:IsA("BasePart") then
		return
	end
	local rod = Instance.new("Part")
	rod.Name = "InHand"
	rod.Shape = Enum.PartType.Cylinder
	rod.Size = Vector3.new(look.length, look.width, look.width) * S
	rod.Color = Color3.fromRGB(Palette.rgb(look.color))
	rod.Material = Enum.Material.SmoothPlastic
	rod.CanCollide, rod.CanQuery, rod.CanTouch = false, false, false
	rod.Massless = true
	rod.CFrame = hand.CFrame * CFrame.new(-0.55, look.above * S, -0.15) * CFrame.Angles(0, 0, math.rad(90))
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = hand, rod
	weld.Parent = rod
	rod.Parent = character
end

local function refresh(player: Player)
	if player.Character then
		show(player, player.Character)
	end
end

remote.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if not Ready.ready(lastUse[player], now) then
		return
	end
	lastUse[player] = now
	local data = Session.get(player)
	EquipRules.cycle(Items, data.items, data.equipped, "hand")
	Session.push(player)
	refresh(player)
end)

local function watch(player: Player)
	player:GetAttributeChangedSignal("ArmsFull"):Connect(function()
		refresh(player)
	end)
	player:GetAttributeChangedSignal("Tool"):Connect(function()
		refresh(player)
	end)
	local function ready(character: Model)
		if character:WaitForChild("HumanoidRootPart", 10) and (character:WaitForChild("RightHand", 5) or character:FindFirstChild("Right Arm")) then
			show(player, character)
		end
	end
	player.CharacterAdded:Connect(ready)
	if player.Character then
		ready(player.Character)
	end
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	task.spawn(watch, player)
end
