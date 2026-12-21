--!strict
-- The reading-aloud button (Gameplay addition): N, pressing the left stick, or a
-- tap goes round off, each voice, and off again (shared/Voice). The choice is
-- kept with the player's progress; client/Narrate does the reading.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Keys = require(Shared:WaitForChild("Keys"))
local Voice = require(Shared:WaitForChild("Voice"))
local Device = require(script.Parent:WaitForChild("Device"))
local Narrate = require(script.Parent:WaitForChild("Narrate"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Voice") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "VoiceButton"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
Ui.safe(gui)

local button = Instance.new("TextButton")
button.Name = "Voice"
button.Size = UDim2.fromOffset(0, 32)
button.AutomaticSize = Enum.AutomaticSize.X
button.Font = Enum.Font.GothamBold
button.TextSize = Ui.size(15)
button.TextColor3 = Ui.color("outline")
Ui.style(button, 6)
button.Parent = gui
Ui.fit(button)

local function write()
	button.Text = Keys.label("voice", "Voice: " .. Voice.name(Narrate.choice()), Device.kind())
end
Device.watch(function(kind)
	local touch = kind == "touch" -- the bottom of the screen is for the thumbs
	button.AnchorPoint = Vector2.new(0, if touch then 0 else 1)
	button.Position = if touch then UDim2.new(0, 16, 0, 96) else UDim2.new(0, 16, 1, -16 - 84 * Ui.grow()) -- above the journal
	write()
end)
player:GetAttributeChangedSignal("VoiceOn"):Connect(write)
player:GetAttributeChangedSignal("VoiceId"):Connect(write)
write()

local function change()
	local choice = Voice.next(Narrate.choice())
	-- Shown at once; the server keeps it and says the same back.
	player:SetAttribute("VoiceOn", choice.on)
	player:SetAttribute("VoiceId", choice.id)
	remote:FireServer(choice)
	if choice.on then
		Narrate.say("This voice will read the words aloud.")
	else
		Narrate.stop()
	end
end
Device.on("voice", change)
button.Activated:Connect(change)
