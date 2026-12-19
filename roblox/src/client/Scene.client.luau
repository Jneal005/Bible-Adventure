--!strict
-- The feel of being there: the world fades in, the air has sound, far outlines
-- soften, and the view opens a little when you run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local player = Players.LocalPlayer

-- Fade in from the colour of cloth at the start, and after a fall.
local gui = Instance.new("ScreenGui")
gui.Name = "Fade"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10
local sheet = Instance.new("Frame")
sheet.Size = UDim2.fromScale(1, 1)
sheet.BorderSizePixel = 0
sheet.BackgroundColor3 = Ui.color("cloth")
sheet.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

local function fadeIn(seconds: number)
	sheet.BackgroundTransparency = 0
	TweenService:Create(sheet, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
end
fadeIn(1.6)
-- Covered while travelling, until the new place is ready.
local travel = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Travel") :: RemoteEvent
travel.OnClientEvent:Connect(function(covered, at, facing)
	if covered and at then
		-- Tell the server once there is ground here to stand on.
		local look = RaycastParams.new()
		look.IgnoreWater = true
		look.FilterDescendantsInstances = { player.Character }
		local began = os.clock()
		while not workspace:Raycast(at, Vector3.new(0, -12, 0), look) and os.clock() - began < 30 do
			task.wait(0.1)
		end
		-- Arrive looking the way you face, not the way you looked before.
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAt(at, Vector3.new(facing.X, at.Y, facing.Z))
		travel:FireServer()
	elseif covered then
		TweenService:Create(sheet, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
	else
		fadeIn(1.2)
	end
end)
player.CharacterAdded:Connect(function()
	fadeIn(0.9)
end)

-- "Mountain Birds 2 (SFX)" by Pro Sound Effects, free in Roblox's Creator
-- Store: light, distant birds and air. See ASSET_LICENSES.md.
local air = Instance.new("Sound")
air.Name = "OpenAir"
air.SoundId = "rbxassetid://9112832297"
air.Looped = true
air.Volume = 0
air.Parent = SoundService
air:Play()
TweenService:Create(air, TweenInfo.new(4), { Volume = 0.35 }):Play()

-- Outlines: crisp close by, faint far away.
local outlines: { Highlight } = {}
local function keep(thing: Instance)
	if thing:IsA("Highlight") then
		table.insert(outlines, thing)
	end
end
for _, place in { "TestArea", "Eden", "Field" } do
	task.spawn(function()
		local area = workspace:WaitForChild(place, 120) :: Instance -- the garden takes a few seconds to build
		for _, thing in area:GetDescendants() do
			keep(thing)
		end
		area.DescendantAdded:Connect(keep)
	end)
end
task.spawn(function()
	while true do
		local eye = workspace.CurrentCamera.CFrame.Position
		for i, outline in outlines do
			if i % 4 == 0 then -- a few each frame, so no frame does it all
				task.wait()
			end
			local model = outline.Parent
			if model and model:IsA("Model") and model.Name ~= "Walls" and model.Name ~= "Ground" then
				local box, size = model:GetBoundingBox()
				local near = math.max(0, (box.Position - eye).Magnitude - size.Magnitude / 2)
				outline.OutlineTransparency = Rules.outlineFade(near / S)
				outline.Enabled = near < 150 * S -- only the place you are in
			elseif model then
				outline.OutlineTransparency = 0.45
			end
		end
		task.wait(0.1)
	end
end)

-- A slightly wider view while running.
local WALK_VIEW, RUN_VIEW = 70, 75
local view = WALK_VIEW
RunService.RenderStepped:Connect(function(dt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local speed = 0
	if root and root:IsA("BasePart") then
		local v = root.AssemblyLinearVelocity
		speed = Vector3.new(v.X, 0, v.Z).Magnitude
	end
	view = Rules.follow(view, if speed > 4.5 * S then RUN_VIEW else WALK_VIEW, 5, dt)
	workspace.CurrentCamera.FieldOfView = view
end)
