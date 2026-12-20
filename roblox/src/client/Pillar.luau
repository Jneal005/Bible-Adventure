--!strict
-- Draws the pillar of cloud and of fire (shared/Pillar) on this player's own
-- screen. It stands, goes along a path, or leads: keeps so far ahead of the
-- player, and waits for them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crowd = require(Shared:WaitForChild("Crowd"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Palette = require(Shared:WaitForChild("Palette"))
local Rules = require(Shared:WaitForChild("Pillar"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer
local Pillar = {}

local puffs: { Part } = {}
local model: Model? = nil
local light: PointLight? = nil
local drawing: RBXScriptConnection? = nil
local told: any = nil
local x, z, way, strength = 0, 0, 0, 0

local function color(name: string): Color3
	return Color3.fromRGB(Palette.rgb(name))
end

-- Fire or cloud, puff by puff. For "both" the side "toward" which it shines is fire.
local function dress(by: string)
	for i, part in puffs do
		local fire = by == "fire"
		if by == "both" then
			local px, _, pz = Rules.puff(i, 0)
			fire = px * told.toward[1] + pz * told.toward[2] > 0
		end
		if by == "glory" then -- EXO 16:10: a light in the cloud, and nothing more
			local bright = i % 2 == 0
			part.Material = if bright then Enum.Material.Neon else Enum.Material.SmoothPlastic
			part.Color = color(if bright then "flameLight" else "snow")
			part.Transparency = if bright then 0.35 else 0.25
			continue
		end
		part.Material = if fire then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Color = if fire then color(if i % 3 == 0 then "flameGlow" else "flameDeep") elseif by == "both" then color("storm") else color(if i % 4 == 0 then "snowShade" else "snow")
		part.Transparency = if fire then 0.25 else 0.12
	end
	if light then
		light.Enabled = by ~= "cloud"
	end
end

local function every(dt: number)
	local it = Lands.ALL[told.land]
	if told.path then
		local goal = Crowd.length(told.path)
		if told.ahead then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				goal = math.min(goal, Crowd.nearest(told.path, root.Position.X / S - it.ORIGIN[1], root.Position.Z / S - it.ORIGIN[2]) + told.ahead)
			end
		end
		way = math.max(way, math.min(goal, way + dt * (told.pace or 2.6)))
		x, z = Crowd.along(told.path, way)
	end
	strength = math.clamp(strength + (if told.leaving then -dt else dt) / 3, 0, 1)
	if strength == 0 and told.leaving then
		Pillar.set(nil)
		return
	end
	local foot = Vector3.new(it.ORIGIN[1] + x, it.height(x, z) - 0.5, it.ORIGIN[2] + z)
	local cloud = told.by == "cloud"
	local clock = if told.by == "both" then 0 elseif cloud then os.clock() else os.clock() * 4
	for i, part in puffs do
		local px, py, pz, wide = Rules.puff(i, clock)
		part.Size = Vector3.one * math.max(0.05, wide * strength * (if cloud then 1 else 0.8)) * S
		part.Position = (foot + Vector3.new(px, py, pz)) * S
	end
end

local function raise()
	local made = Instance.new("Model")
	made.Name = "Pillar"
	for i = 1, Rules.PUFFS do
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Size = Vector3.one * 0.05
		part.Parent = made
		puffs[i] = part
	end
	local lamp = Instance.new("PointLight")
	lamp.Range, lamp.Brightness, lamp.Color, lamp.Shadows = 60, 2, color("flameLight"), false
	lamp.Parent = puffs[3]
	light, model = lamp, made
	made.Parent = workspace
	drawing = RunService.PreRender:Connect(every)
end

-- { land, at or path, ahead, pace, by = "cloud", "fire" or "both", toward, leaving }.
-- A second telling changes only what it names; nothing at all takes it away.
function Pillar.set(view: any?)
	if not view then
		if drawing then
			drawing:Disconnect()
			drawing = nil
		end
		if model then
			model:Destroy()
			model = nil
		end
		table.clear(puffs)
		told, light, strength = nil, nil, 0
		return
	end
	local old = told or {}
	if not (view.land or old.land) then
		return -- nothing was said about where: it was never raised here
	end
	local same = told ~= nil and (view.land == nil or view.land == old.land)
	told = { land = view.land or old.land, by = view.by or old.by or "cloud", toward = view.toward or old.toward or { 1, 0 }, path = view.path, ahead = view.ahead, pace = view.pace, leaving = view.leaving }
	if view.at and same and view.fade ~= 0 then -- it goes there; it does not jump
		told.path, way = { { x, z }, view.at }, 0
	elseif view.at then
		x, z = view.at[1], view.at[2]
	elseif view.path then
		x, z, way = view.path[1][1], view.path[1][2], 0
	else
		told.path, told.ahead, told.pace = old.path, old.ahead, old.pace
	end
	if not model then
		strength = if view.fade == 0 then 1 else 0
		raise()
	end
	if view.fade == 0 then
		strength = 1
	end
	dress(told.by)
end

return Pillar
