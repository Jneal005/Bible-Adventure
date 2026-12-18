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
local Scenery = require(Shared:WaitForChild("Scenery"))
local makePart = require(script.Parent:WaitForChild("MakePart"))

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
		group.Parent = area
		groups[groupName] = group
		if groupName == StyleSample.SOFT then
			return group
		end
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = color("outline")
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = group
	end
	return group
end

local specs = Layout.build()
for _, more in { StyleSample.build(), Scenery.build() } do
	table.move(more, 1, #more, #specs + 1, specs)
end
for _, spec in specs do
	local part = makePart(spec.shape, spec.size, spec.position, spec.color, spec.axis, true)
	part.Name = spec.name
	part.Anchored = true
	part.CanCollide = spec.collide
	if spec.tiltX then
		part.CFrame *= CFrame.Angles(spec.tiltX, 0, 0)
	end
	if spec.move then
		part:SetAttribute("Move", spec.move)
		part:SetAttribute("Person", spec.person)
		part.CanQuery, part.CanTouch = false, false -- cheaper to move
		if spec.pivot then
			part:SetAttribute("Pivot", Vector3.new(spec.pivot[1], spec.pivot[2], spec.pivot[3]) * S)
		end
	end
	-- Shadows are redrawn whenever something casting one moves, and tiny shadows
	-- cannot be seen, so leaves, grass and small details cast none.
	local widest = math.max(spec.size[1], spec.size[2], spec.size[3])
	if spec.move == "leaves" or spec.move == "grass" or widest < 0.2 then
		part.CastShadow = false
	end
	if spec.hidden or spec.ghost then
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

-- Warm afternoon light, long soft shadows, and haze that fades far things.
Lighting.ClockTime = 14.6
Lighting.GeographicLatitude = 31.5 -- the land of Israel
Lighting.Brightness = 2.4
Lighting.ShadowSoftness = 0.6
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(200, 184, 158)
local function effect(className: string, parent: Instance, values: { [string]: any })
	local made = parent:FindFirstChildOfClass(className) or Instance.new(className :: any)
	for key, value in values do
		(made :: any)[key] = value
	end
	made.Parent = parent
end
effect("Atmosphere", Lighting, {
	Density = 0.3,
	Offset = 0.1,
	Color = Color3.fromRGB(246, 236, 216),
	Decay = Color3.fromRGB(238, 216, 184),
	Glare = 0.15,
	Haze = 0.9,
})
effect("ColorCorrectionEffect", Lighting, { Brightness = 0.02, Contrast = 0.06, Saturation = 0.1, TintColor = Color3.fromRGB(255, 248, 235) })
effect("BloomEffect", Lighting, { Intensity = 0.25, Size = 20, Threshold = 1.6 })
effect("SunRaysEffect", Lighting, { Intensity = 0.05, Spread = 0.6 })
effect("Clouds", workspace.Terrain, { Cover = 0.45, Density = 0.35, Color = Color3.fromRGB(255, 250, 240) })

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
