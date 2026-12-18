--!strict
-- Builds the Phase 1 test area, daylight and player settings when the game starts.
-- Built from code (not hand-placed) so the whole world lives in git.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Palette = require(Shared:WaitForChild("Palette"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local StyleSample = require(Shared:WaitForChild("StyleSample"))

local S = Layout.STUDS_PER_METRE

local function color(key: string): Color3
	local r, g, b = Palette.rgb(key)
	return Color3.fromRGB(r, g, b)
end

-- Remove the default template baseplate so only our area shows.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end

local area = Instance.new("Model")
area.Name = "TestArea"
-- Invisible walls live outside the outlined model so they are never drawn.
local barriers = Instance.new("Model")
barriers.Name = "Barriers"

-- Thin warm-brown cartoon outline, one Highlight per group. A Highlight only
-- outlines the silhouette of what it covers, so one for the whole area would
-- leave objects with no edge against the ground.
local groups: { [string]: Model } = {}
local function outlined(groupName: string): Model
	local group = groups[groupName]
	if not group then
		group = Instance.new("Model")
		group.Name = groupName
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = color("outline")
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = group
		group.Parent = area
		groups[groupName] = group
	end
	return group
end

local specs = Layout.build()
for _, spec in StyleSample.build() do
	table.insert(specs, spec)
end
for _, spec in specs do
	local part = Instance.new("Part")
	part.Name = spec.name
	part.Anchored = true
	part.CanCollide = spec.collide
	part.Material = Enum.Material.SmoothPlastic -- flat, no texture
	part.Color = color(spec.color)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	local w, h, d = spec.size[1] * S, spec.size[2] * S, spec.size[3] * S
	local pos = Vector3.new(spec.position[1] * S, spec.position[2] * S, spec.position[3] * S)
	if spec.shape == "Cylinder" then
		-- Roblox cylinders run along X; turn that to the way they should run.
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(h, w, d)
		local axis = if spec.axis then Vector3.new(spec.axis[1], spec.axis[2], spec.axis[3]) else Vector3.yAxis
		local side = if math.abs(axis.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
		part.CFrame = CFrame.fromMatrix(pos, axis, side:Cross(axis).Unit)
	elseif spec.shape == "Ball" then
		-- A squashed sphere: Ball parts must be round, so use a sphere mesh instead.
		part.Size = Vector3.new(w, h, d)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		part.CFrame = CFrame.new(pos)
	else
		part.Size = Vector3.new(w, h, d)
		part.CFrame = CFrame.new(pos) * CFrame.Angles(spec.tiltX or 0, 0, 0)
	end
	if spec.hidden then
		part.Transparency = 1
		part.CastShadow = false
	end
	part.Parent = if spec.hidden then barriers else outlined(spec.group or Layout.outlineGroup(spec.name))
end

area.Parent = workspace
barriers.Parent = workspace

local spawn = workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
spawn.Anchored = true
spawn.Size = Vector3.new(4, 0.2, 4)
spawn.Transparency = 1
spawn.CanCollide = false
local decal = spawn:FindFirstChildOfClass("Decal")
if decal then
	decal:Destroy()
end
-- Turned half round so the player starts facing the ledges, stairs and ramp (+Z).
spawn.CFrame = CFrame.new(Layout.SPAWN[1] * S, 0.1, Layout.SPAWN[3] * S) * CFrame.Angles(0, math.pi, 0)
spawn.Parent = workspace

-- Clean daylight with soft shadows and gentle haze, like the browser build.
Lighting.ClockTime = 13
Lighting.Brightness = 2
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(200, 184, 158)
Lighting.FogColor = color("sky")
Lighting.FogStart = 45 * S
Lighting.FogEnd = 110 * S

-- Walk speed matches Phase 1 (3.2 m/s). Set as the default for new characters so
-- it never overrides the client, which handles running.
StarterPlayer.CharacterWalkSpeed = 3.2 * S
-- Same furthest zoom as the browser build (14 m). Also set on anyone who joined
-- before this script ran, since the default is only copied at join.
local MAX_ZOOM = 14 * S
StarterPlayer.CameraMaxZoomDistance = MAX_ZOOM
for _, player in Players:GetPlayers() do
	player.CameraMaxZoomDistance = MAX_ZOOM
end
