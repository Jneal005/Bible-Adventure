--!strict
-- Builds the Garden of Eden when the game starts: ground and water from
-- Eden.height, then the plants and stones. It stands 600 m from the test area,
-- so a player's computer only loads the one they are in.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Eden = require(Shared:WaitForChild("Eden"))
local EdenPlants = require(Shared:WaitForChild("EdenPlants"))
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local assemble = require(script.Parent:WaitForChild("Assemble"))
local fillGround = require(script.Parent:WaitForChild("FillGround"))

local S = Layout.STUDS_PER_METRE

local terrain = workspace.Terrain
local function color(key: string): Color3
	return Color3.fromRGB(Palette.rgb(key))
end
-- Not "Grass": Roblox grows tall blades on that, which hide the flowers and small
-- animals and cost a lot of speed.
terrain:SetMaterialColor(Enum.Material.LeafyGrass, color("lawn"))
-- "Lawn" (in default.project.json) is this surface with no pictures on it: an
-- even, painted green, without the brown fallen leaves Roblox draws.
terrain:SetMaterialColor(Enum.Material.Sand, color("riverBed"))
terrain.WaterColor = color("river")
terrain.WaterTransparency = 0.55
terrain.WaterReflectance = 0.15
terrain.WaterWaveSize = 0.08
terrain.WaterWaveSpeed = 6

fillGround(Eden.ORIGIN, Eden.GROUND, Eden.height, function(x, z, height)
	return if height < 0.35 and Eden.sandy(x, z) then Enum.Material.Sand else Enum.Material.LeafyGrass
end, true)

local area = Instance.new("Model")
area.Name = "Eden"
local barriers = Instance.new("Model")
barriers.Name = "EdenBarriers"
assemble(EdenPlants.build(), area, barriers)

-- The sound of the water. "Stream Small River 1 (SFX)" by Pro Sound Effects,
-- free in Roblox's Creator Store. See ASSET_LICENSES.md.
for i, at in Eden.sounds() do
	local source = Instance.new("Part")
	source.Name = "RiverSound" .. i
	source.Anchored, source.CanCollide, source.CanQuery, source.CanTouch = true, false, false, false
	source.Transparency, source.CastShadow = 1, false
	source.Size = Vector3.one
	source.Position = Vector3.new(Eden.ORIGIN[1] + at[1], 0, Eden.ORIGIN[2] + at[2]) * S
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://9119646932"
	sound.Looped = true
	sound.Volume = 0.35
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance, sound.RollOffMaxDistance = 5 * S, 24 * S
	sound.PlaybackSpeed = 0.94 + 0.04 * (i % 4) -- so neighbours never sound the same
	sound.Parent = source
	source.Parent = barriers
	sound:Play()
end
barriers.Parent = workspace
area.Parent = workspace
