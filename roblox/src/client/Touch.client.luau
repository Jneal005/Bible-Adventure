--!strict
-- Buttons for phones and tablets, beside Roblox's own stick and jump button: run,
-- hold what you carry, and in GEN 1 rise and sink.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "Touch"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function button(name: string, right: number, up: number): TextButton
	local made = Instance.new("TextButton")
	made.Name = name
	made.AnchorPoint = Vector2.new(1, 1)
	made.Position = UDim2.new(1, -right, 1, -up)
	made.Size = UDim2.fromOffset(64, 52)
	made.Font = Enum.Font.GothamBold
	made.TextSize = 15
	made.TextColor3 = Ui.color("outline")
	made.Text = name
	Ui.style(made, 4)
	made.BackgroundTransparency = 0.25
	made.Visible = false
	made.Parent = gui
	return made
end
local run = button("Run", 130, 14)
local hold = button("Hold", 204, 14)
local rise = button("Rise", 130, 74)
local sink = button("Sink", 130, 14)

-- Run stays on until it is tapped again: both thumbs are busy already.
run.Activated:Connect(function()
	Device.hold("run", not Device.held("run"))
	run.BackgroundColor3 = Ui.color(if Device.held("run") then "leaf" else "cloth")
	Device.press("run")
end)
hold.Activated:Connect(function()
	Device.press("hold")
end)
for action, made in { rise = rise, sink = sink } do
	made.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			Device.hold(action, true)
		end
	end)
	made.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			Device.hold(action, false)
		end
	end)
end

local something = false -- is there anything to hold?
local function arrange()
	local touch = Device.kind() == "touch"
	local witness = player:GetAttribute("World") ~= nil
	run.Visible = touch
	run.Position = UDim2.new(1, if witness then -204 else -130, 1, -14)
	hold.Visible = touch and something and not witness
	rise.Visible, sink.Visible = touch and witness, touch and witness
	if not touch then
		for _, action in { "run", "rise", "sink" } do
			Device.hold(action, false)
		end
		run.BackgroundColor3 = Ui.color("cloth")
	end
end
Device.watch(arrange)
player:GetAttributeChangedSignal("World"):Connect(arrange)
local progress = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Progress") :: RemoteEvent
progress.OnClientEvent:Connect(function(view: any)
	something = false
	for _, item in view.items do
		something = something or item.slot ~= nil
	end
	arrange()
end)
progress:FireServer() -- ask, in case the first message went to another script
