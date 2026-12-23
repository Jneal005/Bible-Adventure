--!strict
-- Builds the land of GEN 1. It lies bare, under a sea that each player's own
-- screen draws (World), so each can watch the days at their own pace. What grows
-- on it waits out of sight in ReplicatedStorage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NewLand = require(Shared:WaitForChild("NewLand"))
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Shapes = require(Shared:WaitForChild("Shapes"))
local assemble = require(script.Parent:WaitForChild("Assemble"))
local fillGround = require(script.Parent:WaitForChild("FillGround"))

local S = Layout.STUDS_PER_METRE

local growth = Instance.new("Folder")
growth.Name = "Growth"
for i, plant in NewLand.growth() do
	local kit = Shapes()
	local x, z = plant.at[1], plant.at[2]
	local foot = NewLand.height(x, z)
	kit.start(plant.kind, NewLand.ORIGIN[1] + x, NewLand.ORIGIN[2] + z, false, foot)
	plant.draw(kit)
	local built, model = Instance.new("Model"), Instance.new("Model")
	assemble(kit.specs, built, built)
	for _, part in built:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			part.Parent = model
		end
	end
	built:Destroy()
	model.Name = plant.kind .. i
	model.WorldPivot = CFrame.new(Vector3.new(NewLand.ORIGIN[1] + x, foot, NewLand.ORIGIN[2] + z) * S)
	model.Parent = growth
end
growth.Parent = ReplicatedStorage

-- "FirstEarth" (in default.project.json) is Slate with no pictures on it. Only
-- this land uses it, so a player's screen can turn it green on the third day.
workspace.Terrain:SetMaterialColor(Enum.Material.Slate, Color3.fromRGB(Palette.rgb("dry")))
fillGround(NewLand.ORIGIN, NewLand.GROUND, NewLand.height, function(x, z, height)
	return if height < 0.5 then Enum.Material.Sand else Enum.Material.Slate
end, false, -11)
