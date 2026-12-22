--!strict
-- The Narration button and menu (Gameplay addition): N, pressing the left stick,
-- or a tap opens a small menu to turn reading aloud on or off and to choose the
-- voice and the speed (shared/Voice). A picks, B closes. The choice is kept with
-- the player's progress; client/Narrate does the reading.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Keys = require(Shared:WaitForChild("Keys"))
local Voice = require(Shared:WaitForChild("Voice"))
local Verses = require(Shared:WaitForChild("Verses"))
local Readings = require(Shared:WaitForChild("Readings"))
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

Device.watch(function(kind)
	local touch = kind == "touch" -- the bottom of the screen is for the thumbs
	button.AnchorPoint = Vector2.new(0, if touch then 0 else 1)
	button.Position = if touch then UDim2.new(0, 16, 0, 96) else UDim2.new(0, 16, 1, -16 - 84 * Ui.grow()) -- above the journal
end)

local panel = Instance.new("Frame")
panel.Name = "Menu"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(470, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Visible = false
Ui.style(panel, 14)
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel
panel.Parent = gui
Ui.fit(panel, true)

local order = 0
local function label(text: string)
	order += 1
	local made = Ui.text(panel, order, if order == 1 then 22 else 16, true, if order == 1 then "red" else "outline")
	made.Text = text
end
local function row(): Frame
	order += 1
	local made = Instance.new("Frame")
	made.BackgroundTransparency = 1
	made.Size = UDim2.new(1, 0, 0, 0)
	made.AutomaticSize = Enum.AutomaticSize.Y
	made.LayoutOrder = order
	local across = Instance.new("UIListLayout")
	across.FillDirection = Enum.FillDirection.Horizontal
	across.Padding = UDim.new(0, 8)
	across.Wraps = true
	across.SortOrder = Enum.SortOrder.LayoutOrder
	across.VerticalAlignment = Enum.VerticalAlignment.Center
	across.Parent = made
	made.Parent = panel
	return made
end
local function choice(parent: Instance, text: string): TextButton
	local made = Instance.new("TextButton")
	made.Size = UDim2.fromOffset(0, 36)
	made.AutomaticSize = Enum.AutomaticSize.X
	made.Font = Enum.Font.GothamBold
	made.TextSize = Ui.size(16)
	made.Text = text
	Ui.style(made, 8)
	made.Parent = parent
	return made
end

-- Each button with what it sets; the one in use is marked in red.
local picks: { { button: TextButton, key: string, value: any } } = {}
label("Narration")
label("Read the words aloud")
local onRow = row()
table.insert(picks, { button = choice(onRow, "On"), key = "on", value = true })
table.insert(picks, { button = choice(onRow, "Off"), key = "on", value = false })
label("Choose a voice")
-- The library: every voice on its own line, with what it reads and a sample.
-- One not yet ready is shown faded, as "Coming soon", and cannot be chosen.
local samples: { TextButton } = {}
for _, voice in Voice.LIBRARY do
	local line = row()
	line.Name = "Voice_" .. voice.id
	local pick = choice(line, voice.name)
	pick.Name = "Pick"
	pick.Size = UDim2.fromOffset(160, 36)
	pick.AutomaticSize = Enum.AutomaticSize.None
	pick.LayoutOrder = 1
	if voice.ready then
		table.insert(picks, { button = pick, key = "id", value = voice.id })
		local listen = choice(line, "▶ Listen")
		listen.Name = "Listen"
		listen.LayoutOrder = 2
		listen.Activated:Connect(function()
			Narrate.sample(voice.id, Narrate.choice().speed)
		end)
		table.insert(samples, listen)
	else
		pick.Selectable = false
		pick.AutoButtonColor = false
		pick.TextTransparency = 0.5
		pick.BackgroundTransparency = 0.5
	end
	local note = Instance.new("TextLabel")
	note.Name = "About"
	note.BackgroundTransparency = 1
	note.LayoutOrder = 3
	note.Size = UDim2.fromOffset(if voice.ready then 150 else 260, 36)
	note.TextWrapped = true
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.Font = Enum.Font.Gotham
	note.TextSize = Ui.size(14)
	note.TextColor3 = Ui.color(if voice.ready then "outline" else "leather")
	note.Text = if voice.ready then voice.about else voice.about .. " · Coming soon"
	note.Parent = line
end
label("Speed")
local speedRow = row()
for _, speed in Voice.SPEEDS do
	table.insert(picks, { button = choice(speedRow, speed.name), key = "speed", value = speed.id })
end
local closeRow = row()
local close = choice(closeRow, "Close")

local function write()
	local now = Narrate.choice()
	button.Text = Keys.label("voice", "Narration: " .. (if now.on then "On" else "Off"), Device.kind())
	for _, pick in picks do
		local used = (now :: any)[pick.key] == pick.value
		pick.button.TextColor3 = Ui.color(if used then "red" else "outline")
		pick.button.Text = (if used then "• " else "") .. string.gsub(pick.button.Text, "^• ", "")
	end
end
Device.watch(function()
	write()
end)
player:GetAttributeChangedSignal("VoiceOn"):Connect(write)
player:GetAttributeChangedSignal("VoiceId"):Connect(write)
player:GetAttributeChangedSignal("VoiceSpeed"):Connect(write)
write()

local function set(key: string, value: any)
	local now = Narrate.choice() :: any
	now[key] = value
	local chosen = Voice.clean(now)
	-- Shown at once; the server keeps it and says the same back.
	player:SetAttribute("VoiceOn", chosen.on)
	player:SetAttribute("VoiceId", chosen.id)
	player:SetAttribute("VoiceSpeed", chosen.speed)
	remote:FireServer(chosen)
	if chosen.on and not Voice.spoken(chosen.id) then -- a reader: a verse they recorded
		for _, ref in { "GEN 1:1", "JOS 1:1", "LUK 2:1", "1SA 3:4" } do
			local verses = Readings.VERSES[chosen.id]
			if verses and verses[ref] then
				Narrate.say(Verses.find(ref) or "", nil, { ref })
				break
			end
		end
	elseif chosen.on then
		Narrate.say("This voice will read the words aloud.")
	else
		Narrate.stop()
	end
end
for _, pick in picks do
	pick.button.Activated:Connect(function()
		set(pick.key, pick.value)
	end)
end

local showing = false
local function show(on: boolean)
	showing = on
	Ui.fade(panel, on)
	Device.focus(if on then picks[1].button else nil)
	gui.DisplayOrder = if on then 9 else 3 -- over the other windows while open
end
local function toggle()
	show(not showing)
end
button.Activated:Connect(toggle)
close.Activated:Connect(function()
	show(false)
end)
Device.on("voice", toggle)
Device.on("back", function()
	if showing then
		show(false)
	end
end)
