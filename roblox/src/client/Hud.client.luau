--!strict
-- Shows "press E" prompts over things, and short messages when they are used.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ui = require(script.Parent:WaitForChild("Ui"))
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
	heading.Text, body.Text = title, text
	message.Visible = true
	task.delay(MESSAGE_SECONDS, function()
		if shown == mine then
			message.Visible = false
		end
	end)
end)

-- The prompt is a button, so it also works by touch and mouse.
ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	end
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Prompt"
	billboard.Adornee = prompt.Parent :: any
	billboard.AlwaysOnTop = true
	billboard.Active = true
	billboard.Size = UDim2.fromOffset(190, 44)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	billboard.ResetOnSpawn = false
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -4, 1, -4)
	button.Position = UDim2.fromOffset(2, 2)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 16
	button.TextColor3 = Ui.color("outline")
	local key = if inputType == Enum.ProximityPromptInputType.Keyboard
		then "E"
		elseif inputType == Enum.ProximityPromptInputType.Gamepad then "X"
		else "Tap"
	button.Text = key .. "   " .. prompt.ActionText
	Ui.style(button, 6)
	button.Parent = billboard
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
	billboard.Parent = playerGui
	prompt.PromptHidden:Wait()
	billboard:Destroy()
end)
