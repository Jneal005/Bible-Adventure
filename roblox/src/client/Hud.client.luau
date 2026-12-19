--!strict
-- Shows "press E" prompts over things, and short messages when they are used.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local MESSAGE_SECONDS = 5

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local message = Ui.bottomPanel(gui)
message.Name = "Message"
local heading = Ui.text(message, 1, 16, true, "red")
local body = Ui.text(message, 2, 18, false, "outline")

local shown = 0
local showMessage = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ShowMessage") :: RemoteEvent
showMessage.OnClientEvent:Connect(function(title: string, text: string)
	shown += 1
	local mine = shown
	heading.Text, body.Text = title, Keys.words(text, Device.kind())
	Ui.fade(message, true)
	task.delay(MESSAGE_SECONDS, function()
		if shown == mine then
			Ui.fade(message, false, 0.5)
		end
	end)
end)

-- The prompt is a button, so it also works by touch and mouse. It is drawn on
-- the screen and moved to sit above the thing, so it never hides behind objects.
local PROMPT_HEIGHT = 1.5 -- studs above the thing's top

local function topOf(part: BasePart): Vector3
	-- Measure the whole object, so the sign clears a person's head, not their robe.
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model.Name ~= "TestArea" then
		local box, size = model:GetBoundingBox()
		-- A long way above the player is no use: tree tops are out of view.
		local height = math.min(box.Position.Y + size.Y / 2, 7)
		return Vector3.new(part.Position.X, height + PROMPT_HEIGHT, part.Position.Z)
	end
	return part.Position + Vector3.new(0, PROMPT_HEIGHT, 0)
end

ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	end
	local button = Instance.new("TextButton")
	button.Name = "Prompt"
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Visible = false -- until it fades in
	button.Size = UDim2.fromOffset(0, 36)
	button.AutomaticSize = Enum.AutomaticSize.X
	button.Font = Enum.Font.GothamBold
	button.TextSize = 16
	button.TextColor3 = Ui.color("outline")
	local key = if inputType == Enum.ProximityPromptInputType.Keyboard
		then "E"
		elseif inputType == Enum.ProximityPromptInputType.Gamepad then "X"
		else "Tap"
	button.Text = key .. "   " .. prompt.ActionText
	Ui.style(button, 6)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldBegin()
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldEnd()
		end
	end)

	-- The holder follows the thing; the button inside fades and rises a little.
	local holder = Instance.new("Frame")
	holder.Name = "PromptHolder"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(0, 0)
	button.Position = UDim2.fromOffset(0, 10)
	button.Parent = holder

	local target = topOf(prompt.Parent :: BasePart)
	local function place()
		local camera = workspace.CurrentCamera
		local point = camera:WorldToScreenPoint(target)
		holder.Visible = point.Z > 0
		-- Keep it on the screen even when the thing's top is above the view.
		holder.Position = UDim2.fromOffset(point.X, math.max(point.Y, 50))
	end
	place()
	holder.Parent = gui
	Ui.fade(button, true, 0.2)
	TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()
	local moving = RunService.RenderStepped:Connect(place)
	prompt.PromptHidden:Wait()
	button.Name = "Leaving"
	Ui.fade(button, false, 0.15, function()
		moving:Disconnect()
		holder:Destroy()
	end)
end)
