--!strict
-- Shows this player's own work in the field (see Tilling.server): thorns gone,
-- ground turned, a bar for strength. Also moves the sword that "turned every
-- way" (GEN 3:24).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Effort = require(Shared:WaitForChild("Effort"))
local Field = require(Shared:WaitForChild("Field"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Tilling") :: RemoteEvent

-- Shapes by the place they belong to, and the sword's.
type Look = { before: { BasePart }, after: { BasePart } }
local looks: { Look } = {}
for i in Field.SPOTS do
	looks[i] = { before = {}, after = {} }
end
local done: { [number]: boolean } = {}
local sword: { { part: BasePart, base: CFrame } } = {}
local middle = CFrame.new(Vector3.new(Field.ORIGIN[1] + Field.GATE[1], Field.height(Field.GATE[1], Field.GATE[2]) + 2.9, Field.ORIGIN[2] + Field.GATE[2]) * S)

local function paint(i: number)
	for _, part in looks[i].before do
		part.Transparency = if done[i] then 1 else 0
	end
	for _, part in looks[i].after do
		part.Transparency = if done[i] then 0 else 1
	end
end
local function track(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	local kind, n = string.match(part.Name, "^(%a+)(%d+)$")
	local look = looks[tonumber(n) or 0]
	if part.Name == "Sword" then
		table.insert(sword, { part = part, base = middle:ToObjectSpace(part.CFrame) })
	elseif look and kind == "Before" then
		table.insert(look.before, part)
		part.Transparency = if done[tonumber(n) :: number] then 1 else 0
	elseif look and kind == "After" then
		table.insert(look.after, part)
		part.Transparency = if done[tonumber(n) :: number] then 0 else 1
	end
end
task.spawn(function()
	local area = workspace:WaitForChild("Field", 120) :: Instance
	area.DescendantAdded:Connect(track)
	for _, part in area:GetDescendants() do
		track(part)
	end
end)
local function prompt(i: number): ProximityPrompt?
	local barriers = workspace:FindFirstChild("FieldBarriers")
	local spot = barriers and barriers:FindFirstChild("Work" .. i)
	return spot and spot:FindFirstChildOfClass("ProximityPrompt")
end

-- Strength.
local gui = Instance.new("ScreenGui")
gui.Name = "Strength"
gui.ResetOnSpawn = false
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 14)
panel.Size = UDim2.fromOffset(240, 48)
panel.Visible = false
Ui.style(panel, 6)
Ui.fit(panel)
Ui.safe(gui)
panel.Parent = gui
Ui.text(panel, 1, 14, true, "outline").Text = "Strength"
local track0 = Instance.new("Frame")
track0.Position = UDim2.new(0, 0, 1, -10)
track0.Size = UDim2.new(1, 0, 0, 10)
track0.BackgroundColor3 = Ui.color("stoneDark")
track0.BorderSizePixel = 0
track0.Parent = panel
local bar = Instance.new("Frame")
bar.BackgroundColor3 = Ui.color("leaf")
bar.BorderSizePixel = 0
bar.Size = UDim2.fromScale(1, 1)
bar.Parent = track0
gui.Parent = player:WaitForChild("PlayerGui")

local hear = require(script.Parent:WaitForChild("Hear"))
local effort = Effort.new(0)
local bentAt = -10

-- Dust where the ground is struck.
local function dust(i: number)
	local spot = Field.SPOTS[i]
	local puff = Instance.new("Part")
	puff.Anchored, puff.CanCollide, puff.CanQuery, puff.Transparency = true, false, false, 1
	puff.Size = Vector3.new(1.4, 0.2, 1.4) * S
	puff.Position = Vector3.new(Field.ORIGIN[1] + spot.at[1], Field.height(spot.at[1], spot.at[2]) + 0.15, Field.ORIGIN[2] + spot.at[2]) * S
	local cloud = Instance.new("ParticleEmitter")
	cloud.Texture = "rbxasset://textures/particles/smoke_main.dds" -- built into Roblox
	cloud.Color = ColorSequence.new(Ui.color("dry"))
	cloud.Transparency = NumberSequence.new(0.5, 1)
	cloud.Size = NumberSequence.new(1, 3.5)
	cloud.Lifetime = NumberRange.new(0.6, 1.1)
	cloud.Speed = NumberRange.new(2, 5)
	cloud.SpreadAngle = Vector2.new(60, 60)
	cloud.Drag = 3
	cloud.Enabled = false
	cloud.Parent = puff
	puff.Parent = workspace
	cloud:Emit(14)
	hear("dig")
	task.delay(1.5, puff.Destroy, puff)
end

remote.OnClientEvent:Connect(function(view: any)
	if view.kind == "begin" then
		table.clear(done)
		effort = Effort.new(os.clock())
		for i in Field.SPOTS do
			paint(i)
			local p = prompt(i)
			if p then
				p.Enabled = true
			end
		end
		Ui.fade(panel, true)
	else
		effort = { left = view.left, at = os.clock() }
		bentAt = os.clock()
		dust(view.spot)
		if view.done then
			done[view.spot] = true
			paint(view.spot)
			local p = prompt(view.spot)
			if p then
				p.Enabled = false
			end
		end
	end
end)
player:GetAttributeChangedSignal("Tool"):Connect(function()
	if player:GetAttribute("Tool") ~= "stick" and panel.Visible then
		Ui.fade(panel, false)
	end
end)

RunService.PreRender:Connect(function()
	if panel.Visible then
		local share = Effort.left(effort, os.clock()) / Effort.FULL
		bar.Size = UDim2.fromScale(share, 1)
		bar.BackgroundColor3 = Ui.color(if share * Effort.FULL < Effort.STROKE then "red" else "leaf")
	end
	if (workspace.CurrentCamera.CFrame.Position - middle.Position).Magnitude < 120 * S then
		local t = os.clock()
		local turn = middle * CFrame.Angles(t * 1.1, t * 1.9, t * 0.7)
		for _, piece in sword do
			piece.part.CFrame = turn * piece.base
		end
	end
end)

-- Bending to the work: the body leans into each stroke.
RunService.PreSimulation:Connect(function()
	local since = os.clock() - bentAt
	local character = player.Character
	local torso = character and character:FindFirstChild("UpperTorso")
	local waist = torso and torso:FindFirstChild("Waist")
	if since < 0.7 and waist and (waist:IsA("AnimationConstraint") or waist:IsA("Motor6D")) then
		(waist :: any).Transform *= CFrame.Angles(-0.7 * math.sin(since / 0.7 * math.pi), 0, 0)
	end
end)
