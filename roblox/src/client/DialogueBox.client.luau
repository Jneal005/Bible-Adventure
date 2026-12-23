--!strict
-- Shows a conversation. Answer by clicking, tapping or pressing 1 to 4.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local Narrate = require(script.Parent:WaitForChild("Narrate"))
local Keys = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Keys"))
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Dialogue") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "Dialogue"
gui.ResetOnSpawn = false
gui.DisplayOrder = 2 -- above short messages
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local panel = Ui.bottomPanel(gui)
Ui.safe(gui)
local speaker = Ui.text(panel, 1, 16, true, "red")
local words = Ui.text(panel, 2, 19, false, "outline")
local citation = Ui.text(panel, 3, 14, true, "indigo")

local buttons: { TextButton } = {}
local open = false
local KEYS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
}

local function choose(i: number)
	if open and buttons[i] then
		remote:FireServer(i)
	end
end

remote.OnClientEvent:Connect(function(view: any)
	open = view ~= nil
	ProximityPromptService.Enabled = not open -- no prompts while talking
	if not view then
		Ui.fade(panel, false)
		Device.focus(nil)
		Narrate.stop()
		return
	end
	for _, button in buttons do
		button:Destroy()
	end
	table.clear(buttons)
	speaker.Text = view.speaker
	words.Text = Keys.words(view.text, Device.kind())
	citation.Text = view.citation or ""
	citation.Visible = view.citation ~= nil
	for i, text in view.choices do
		local button = Instance.new("TextButton")
		button.Name = "Choice" .. i
		button.LayoutOrder = 10 + i
		button.Size = UDim2.new(1, 0, 0, 36)
		button.Font = Enum.Font.GothamMedium
		button.TextSize = Ui.size(16)
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.TextColor3 = Ui.color("outline")
		button.Text = if Device.kind() == "keys" then i .. "   " .. text else text
		Ui.style(button, 6)
		button.Activated:Connect(function()
			choose(i)
		end)
		button.Parent = panel
		buttons[i] = button
	end
	words:SetAttribute("FullTextTransparency", 0) -- what the fade returns to
	words.TextTransparency = 1 -- each new line of speech fades in
	Ui.fade(panel, true)
	Device.focus(buttons[1])
	Narrate.say(words.Text, view.citation)
end)

-- B goes back: the last answer is always the one that takes leave.
Device.on("back", function()
	choose(#buttons)
end)
Device.on("use", function()
	if Device.kind() == "pad" then
		choose(1)
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and KEYS[input.KeyCode] then
		choose(KEYS[input.KeyCode])
	end
end)
