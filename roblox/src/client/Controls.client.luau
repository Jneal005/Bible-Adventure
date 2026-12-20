--!strict
-- Running (6.5 m/s, as in Phase 1), and a small help panel.
-- Movement, jumping and the camera use Roblox's built-in controls.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Palette = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Palette"))
local Layout = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TestAreaLayout"))

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))

local S = Layout.STUDS_PER_METRE
local WALK, RUN = 3.2 * S, 6.5 * S
local player = Players.LocalPlayer
local equip = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Equip") :: RemoteEvent

local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

-- Reads the keys rather than tracking presses, so it stays right with two Shift
-- keys and when Shift is held through a respawn.
local function updateSpeed()
	local running = Device.down("run")
	local h = humanoid()
	if h then
		local slow = player:GetAttribute("Slow") -- a load between two, or a bite (NUM 13:23; 21:6)
		h.WalkSpeed = if slow then WALK * slow elseif running then RUN else WALK
	end
end

local function color(key: string): Color3
	local r, g, b = Palette.rgb(key)
	return Color3.fromRGB(r, g, b)
end

-- Start each life with the camera behind the character. Roblox's camera does not
-- turn to match the spawn point by itself.
local function onSpawn(character: Model)
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local h = character:WaitForChild("Humanoid") :: Humanoid
	updateSpeed()
	local camera = workspace.CurrentCamera
	while character.Parent and camera.CameraSubject ~= h do
		task.wait()
	end
	local function behind()
		task.wait() -- let the server's position arrive
		local target = root.Position + Vector3.new(0, 1.5, 0)
		camera.CFrame = CFrame.lookAt(target - root.CFrame.LookVector * 12 + Vector3.new(0, 4, 0), target)
	end
	-- The server sets this after moving the character to a checkpoint.
	character:GetAttributeChangedSignal("Placed"):Connect(behind)
	behind()
end
player:GetAttributeChangedSignal("Slow"):Connect(updateSpeed)
player.CharacterAdded:Connect(onSpawn)
if player.Character then
	task.spawn(onSpawn, player.Character)
end

-- Nobody types on a console, so its chat window only covers the world.
if Ui.tv() then
	pcall(function()
		local chat = game:GetService("TextChatService")
		for _, name in { "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
			(chat:WaitForChild(name, 10) :: any).Enabled = false
		end
	end)
end

-- Help panel
local HELP_SECONDS = 15 -- then it folds away by itself

local gui = Instance.new("ScreenGui")
gui.Name = "Help"
gui.DisplayOrder = 6 -- over the buttons under it on a phone
gui.ResetOnSpawn = false
local panel = Instance.new("Frame")
panel.Position = UDim2.new(0, 16, 0, 16)
panel.Size = UDim2.new(0, 230, 0, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.BackgroundColor3 = color("cloth")
panel.BackgroundTransparency = 0.1
panel.Parent = gui
Ui.safe(gui)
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
title.TextSize = Ui.size(18)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = color("red")
title.Text = "Bible: The Game"
title.Parent = panel

local lines: { TextLabel } = {}
for i in Keys.HELP do
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 20)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = Ui.size(15)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = color("outline")
	label.Parent = panel
	lines[i] = label
end
Ui.fit(panel)

-- What is left when the help is folded away.
local hint = Instance.new("TextButton")
hint.Name = "Hint"
hint.Position = panel.Position
hint.AutomaticSize = Enum.AutomaticSize.XY
hint.Font = Enum.Font.GothamMedium
hint.TextSize = Ui.size(15)
hint.TextColor3 = color("outline")
hint.Visible = false
Ui.style(hint, 6)
Device.name(hint, "help", "Help")
Ui.fit(hint)
hint.Parent = gui

local helpOpen = true
local function showHelp(on: boolean)
	helpOpen = on
	Ui.fade(panel, on)
	Ui.fade(hint, not on)
end
local touched = false
if Device.kind() == "touch" then
	showHelp(false) -- the left thumb needs the room
end
task.delay(HELP_SECONDS, function()
	if not touched then
		showHelp(false)
	end
end)
gui.Parent = player:WaitForChild("PlayerGui")

local function toggleHelp()
	touched = true
	showHelp(not helpOpen)
end
Device.on("help", toggleHelp)
hint.Activated:Connect(toggleHelp)
panel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch and helpOpen then
		toggleHelp()
	end
end)
Device.on("hold", function()
	equip:FireServer()
end)
Device.on("run", updateSpeed)
Device.on("run ended", updateSpeed)
Device.watch(function(kind)
	for i, row in Keys.help(kind) do
		lines[i].Text = row[1] .. "   " .. row[2]
	end
	updateSpeed()
end)

-- If the window loses focus while Shift is down, the release may never arrive.
UserInputService.WindowFocusReleased:Connect(function()
	local h = humanoid()
	if h then
		h.WalkSpeed = WALK
	end
end)
