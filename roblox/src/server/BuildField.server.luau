--!strict
-- Builds the ground outside the garden (Field) when the game starts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Field = require(Shared:WaitForChild("Field"))
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local assemble = require(script.Parent:WaitForChild("Assemble"))
local fillGround = require(script.Parent:WaitForChild("FillGround"))

local S = Layout.STUDS_PER_METRE

-- "DryGround" (in default.project.json) is this surface with no pictures on it.
workspace.Terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(Palette.rgb("dry")))
fillGround(Field.ORIGIN, Field.GROUND, Field.height, function(x, z)
	return if Field.green(x, z) then Enum.Material.LeafyGrass else Enum.Material.Mud
end, false)

local area, barriers = Instance.new("Model"), Instance.new("Model")
area.Name, barriers.Name = "Field", "FieldBarriers"
assemble(Field.build(), area, barriers)

-- The keepers of the way shine: shapes too bright to see into.
for _, part in area:GetDescendants() do
	if part:IsA("BasePart") then
		if part.Name == "Cherub" then
			part.Material, part.Transparency, part.CastShadow = Enum.Material.Neon, 0.6, false
		elseif part.Name == "Sword" then
			part.Material, part.CastShadow = Enum.Material.Neon, false
		elseif string.find(part.Name, "^After") then
			part.Transparency = 1 -- each player's own screen shows what they have tilled
		end
	end
end
for _, z in { -3.1, 0, 3.1 } do
	local glow = Instance.new("Part")
	glow.Name = "Glow"
	glow.Anchored, glow.CanCollide, glow.CanQuery, glow.CanTouch, glow.CastShadow = true, false, false, false, false
	glow.Transparency, glow.Size = 1, Vector3.one
	glow.Position = Vector3.new(Field.ORIGIN[1] + Field.GATE[1] + 0.6, Field.height(Field.GATE[1], z) + 3, Field.ORIGIN[2] + z) * S
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(Palette.rgb("glory"))
	light.Range, light.Brightness, light.Shadows = 34, 0.7, false
	light.Parent = glow
	glow.Parent = barriers
end
barriers.Parent = workspace
area.Parent = workspace
