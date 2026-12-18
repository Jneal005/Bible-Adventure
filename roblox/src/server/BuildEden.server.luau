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

local S = Layout.STUDS_PER_METRE
local CELL = 4 -- studs; the size of Roblox's terrain blocks
local RISE = 2 -- Roblox draws sloping ground this many studs above what it is given (measured)
local LOW, HIGH = -4, 12 -- cells below and above the water's surface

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

-- The middle, on the edge between two blocks.
local midX = math.round(Eden.ORIGIN[1] * S / CELL) * CELL
local midZ = math.round(Eden.ORIGIN[2] * S / CELL) * CELL
local shiftX, shiftZ = midX - Eden.ORIGIN[1] * S, midZ - Eden.ORIGIN[2] * S
local reach = math.ceil(Eden.GROUND * S / CELL) -- blocks from the middle to the edge

local STRIP = 16
for first = -reach, reach - 1, STRIP do
	local wide = math.min(STRIP, reach - first)
	local material, solid, water = {}, {}, {}
	for i = 1, wide do
		material[i], solid[i], water[i] = {}, {}, {}
		for j = 1, HIGH - LOW do
			material[i][j], solid[i][j], water[i][j] = table.create(reach * 2), table.create(reach * 2), table.create(reach * 2)
		end
		for k = 1, reach * 2 do
			local x = ((first + i - 1 + 0.5) * CELL + shiftX) / S
			local z = ((k - 0.5 - reach) * CELL + shiftZ) / S
			local height = Eden.height(x, z)
			local kind = if height < 0.35 and Eden.sandy(x, z) then Enum.Material.Sand else Enum.Material.LeafyGrass
			for j = 1, HIGH - LOW do
				local floor = (LOW + j - 1) * CELL
				local full = math.clamp((height * S - RISE - floor) / CELL, 0, 1)
				material[i][j][k] = if full > 0 then kind else Enum.Material.Air
				solid[i][j][k] = full
				water[i][j][k] = if floor < 0 and full < 1 then 1 else 0
			end
		end
	end
	local from = Vector3.new(midX + first * CELL, LOW * CELL, midZ - reach * CELL)
	terrain:WriteVoxelChannels(
		Region3.new(from, from + Vector3.new(wide, HIGH - LOW, reach * 2) * CELL),
		CELL,
		{ SolidMaterial = material, SolidOccupancy = solid, LiquidOccupancy = water }
	)
	task.wait() -- a little at a time, so nobody already playing feels it
end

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
