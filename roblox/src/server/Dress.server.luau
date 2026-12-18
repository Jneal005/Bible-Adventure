--!strict
-- Dresses every player's character in clothing of the time (see Costume). The
-- Roblox avatar underneath still walks, runs and jumps, but is not seen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Costume = require(Shared:WaitForChild("Costume"))
local makePart = require(script.Parent:WaitForChild("MakePart"))

local TURN = CFrame.Angles(0, math.pi, 0) -- Roblox characters face -Z; the data faces +Z

-- One finished set to copy from, grouped by limb.
local pattern: { [string]: { Part } } = {}
for _, piece in Costume.build() do
	local part = makePart(piece.shape, piece.size, piece.at, piece.color, piece.axis, true)
	part.Name = "Clothing"
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Massless = true
	part.CastShadow = math.max(part.Size.X, part.Size.Y, part.Size.Z) > 0.7
	pattern[piece.limb] = pattern[piece.limb] or {}
	table.insert(pattern[piece.limb], part)
end

local function dress(character: Model)
	local costume = Instance.new("Model")
	costume.Name = "Costume"
	local function cover(thing: Instance)
		if thing:IsDescendantOf(costume) then
			return
		elseif thing:IsA("Accessory") then
			task.defer(thing.Destroy, thing)
		elseif thing:IsA("Decal") and thing.Parent and thing.Parent.Name == "Head" then
			thing.Transparency = 1
		elseif thing:IsA("MeshPart") or thing:IsA("Part") then
			local pieces = pattern[thing.Name]
			if not pieces or thing.Parent ~= character then
				return
			end
			thing.Transparency = 1
			local usual = Costume.LIMB_HEIGHT[string.gsub(string.gsub(thing.Name, "^Left", ""), "^Right", "")]
			local lift = CFrame.new(0, if usual then (thing.Size.Y - usual) / 2 else 0, 0)
			for _, piece in pieces do
				local part = piece:Clone()
				part.CFrame = thing.CFrame * lift * TURN * piece.CFrame
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1 = thing, part
				weld.Parent = part
				part.Parent = costume
			end
		end
	end
	costume.Parent = character
	character.DescendantAdded:Connect(cover)
	for _, thing in character:GetDescendants() do
		cover(thing)
	end
end

local function watch(player: Player)
	player.CharacterAdded:Connect(dress)
	if player.Character then
		dress(player.Character)
	end
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	watch(player)
end
