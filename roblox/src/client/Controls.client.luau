--!strict
-- Hold Shift to run (6.5 m/s, as in Phase 1), and a small help panel (H hides it).
-- Movement, jumping and the camera use Roblox's built-in controls.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palette = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Palette"))
local Layout = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TestAreaLayout"))

local S = Layout.STUDS_PER_METRE
local WALK, RUN = 3.2 * S, 6.5 * S
local player = Players.LocalPlayer

local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function setRunning(on: boolean)
	local h = humanoid()
	if h then
		h.WalkSpeed = if on then RUN else WALK
	end
end

local function color(key: string): Color3
	local r, g, b = Palette.rgb(key)
	return Color3.fromRGB(r, g, b)
end

-- Start each life with the camera behind the character. Roblox's camera does not
-- turn to match the spawn point by itself.
local function cameraBehind(character: Model)
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local h = character:WaitForChild("Humanoid") :: Humanoid
	local camera = workspace.CurrentCamera
	while character.Parent and camera.CameraSubject ~= h do
		task.wait()
	end
	task.wait() -- let the server's spawn position arrive
	local target = root.Position + Vector3.new(0, 1.5, 0)
	camera.CFrame = CFrame.lookAt(target - root.CFrame.LookVector * 12 + Vector3.new(0, 4, 0), target)
end
player.CharacterAdded:Connect(cameraBehind)
if player.Character then
	task.spawn(cameraBehind, player.Character)
end

-- Help panel
local gui = Instance.new("ScreenGui")
gui.Name = "Help"
gui.ResetOnSpawn = false
local panel = Instance.new("Frame")
panel.Position = UDim2.new(0, 16, 0, 16)
panel.Size = UDim2.new(0, 230, 0, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.BackgroundColor3 = color("cloth")
panel.BackgroundTransparency = 0.1
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel
local stroke = Instance.new("UIStroke")
stroke.Color = color("outline")
stroke.Thickness = 2
stroke.Parent = panel
local pad = Instance.new("UIPadding")
pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
pad.Parent = panel
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, 0, 0, 24)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = color("red")
title.Text = "Bible: The Game"
title.Parent = panel

local rows = {
	{ "Move", "W A S D / arrows" },
	{ "Run", "Hold Shift" },
	{ "Jump", "Space" },
	{ "Camera", "Right-drag" },
	{ "Zoom", "Mouse wheel" },
	{ "Hide help", "H" },
}
for _, row in rows do
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 20)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 15
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = color("outline")
	label.Text = row[1] .. "   " .. row[2]
	label.Parent = panel
end
gui.Parent = player:WaitForChild("PlayerGui")

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setRunning(true)
	elseif input.KeyCode == Enum.KeyCode.H then
		panel.Visible = not panel.Visible
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setRunning(false)
	end
end)
