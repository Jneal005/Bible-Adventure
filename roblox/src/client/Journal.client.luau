--!strict
-- The journal: every verse you have met, in Bible order, with its reference.
-- The same panel opens a scroll to read. The words come from the verse data.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Verses = require(Shared:WaitForChild("Verses"))
local Scrolls = require(Shared:WaitForChild("Scrolls"))
local Notes = require(Shared:WaitForChild("VerseNotes"))
local NoteRules = require(Shared:WaitForChild("NoteRules"))
local Naming = require(Shared:WaitForChild("Naming"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "Journal"
gui.ResetOnSpawn = false
gui.DisplayOrder = 3 -- above talk and short messages
Ui.safe(gui)

local function button(parent: Instance, name: string, text: string): TextButton
	local made = Instance.new("TextButton")
	made.Name = name
	made.Size = UDim2.fromOffset(0, 32)
	made.AutomaticSize = Enum.AutomaticSize.X
	made.Font = Enum.Font.GothamBold
	made.TextSize = Ui.size(15)
	made.TextColor3 = Ui.color("outline")
	made.Text = text
	Ui.style(made, 6)
	made.Parent = parent
	return made
end

local opener = button(gui, "Open", "Journal")
Device.name(opener, "journal", "Journal")
Device.watch(function(kind)
	local touch = kind == "touch" -- the bottom of the screen is for the thumbs
	opener.AnchorPoint = Vector2.new(0, if touch then 0 else 1)
	opener.Position = if touch then UDim2.new(0, 16, 0, 54) else UDim2.new(0, 16, 1, -16 - 42 * Ui.grow()) -- above "Change your look"
end)
Ui.fit(opener)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.9, 0.76)
panel.Visible = false
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(620, 560)
limit.Parent = panel
Ui.style(panel, 14)
Ui.fit(panel, true)
panel.Parent = gui

local title = Ui.text(panel, 0, 22, true, "red")
title.Name = "Title"
title.Size = UDim2.new(1, -90, 0, 0)
local close = button(panel, "Close", "Close")
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.fromScale(1, 0)

local page = Instance.new("ScrollingFrame")
page.Name = "Page"
page.BackgroundTransparency = 1
page.BorderSizePixel = 0
page.Position = UDim2.fromOffset(0, 42)
page.Size = UDim2.new(1, 0, 1, -42)
page.CanvasSize = UDim2.new()
page.AutomaticCanvasSize = Enum.AutomaticSize.Y
page.ScrollingDirection = Enum.ScrollingDirection.Y
page.ScrollBarThickness = 8
page.ScrollBarImageColor3 = Ui.color("leather")
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = page
page.Parent = panel

local met: { string } = {} -- references, in Bible order
local own: { [string]: string } = {} -- the player's own notes
local names: { [string]: string } = {} -- what they called each animal
local showing: string? = nil -- "journal", a scroll's id, or nil when shut

local lineCount = 0
local function write(text: string, size: number, bold: boolean, color: string, name: string): TextLabel
	lineCount += 1
	local label = Ui.text(page, lineCount, size, bold, color)
	label.Name = name
	label.Size = UDim2.new(1, -14, 0, 0) -- clear of the scroll bar
	label.Text = text
	return label
end

-- A line to write on. What is typed is kept when you click away or press Enter.
local noteRemote = remotes:WaitForChild("Note") :: RemoteEvent
local function writeNote(ref: string)
	lineCount += 1
	local box = Instance.new("TextBox")
	box.Name = "OwnNote"
	box.LayoutOrder = lineCount
	box.Size = UDim2.new(1, -14, 0, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundColor3 = Ui.color("white")
	box.BackgroundTransparency = 0.5
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamMedium
	box.TextSize = Ui.size(15)
	box.TextWrapped = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextColor3 = Ui.color("indigo")
	box.PlaceholderColor3 = Ui.color("leather")
	box.PlaceholderText = "Write your own note here"
	box.Text = own[ref] or ""
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = box
	box.FocusLost:Connect(function()
		local text = NoteRules.clean(box.Text) or ""
		box.Text = text
		if text ~= (own[ref] or "") then
			noteRemote:FireServer(ref, text)
		end
	end)
	box.Parent = page
end

local function writeVerses(refs: { string }, extras: boolean)
	local chapter = ""
	for _, ref in refs do
		local at = Verses.parse(ref) :: Verses.Place
		local heading = string.match(Verses.cite(ref), "^(.+):") :: string
		if heading ~= chapter then
			chapter = heading
			write(heading, 17, true, "indigo", "Chapter")
		end
		local line = write(at.verse .. "   " .. (Verses.find(ref) :: string), 18, false, "outline", "Verse")
		if Notes.stone(ref) then
			line.BackgroundColor3, line.BackgroundTransparency = Ui.color("stoneDark"), 0
		end
		if extras then
			local linked = {}
			for _, other in Notes.linked(ref) do
				table.insert(linked, Verses.cite(other))
			end
			if #linked > 0 then
				write("See also " .. table.concat(linked, ", "), 14, true, "leather", "Links")
			end
			for _, note in Notes.about(ref) do
				write(note.label .. ": " .. note.text .. " (" .. note.source .. ")", 14, false, "leather", "Note")
			end
			writeNote(ref)
		end
	end
end

local function fill()
	for _, old in page:GetChildren() do
		if old:IsA("TextLabel") or old:IsA("TextBox") then
			old:Destroy()
		end
	end
	lineCount = 0
	local scroll = if showing then Scrolls[showing] else nil
	if scroll then
		title.Text = scroll.title
		writeVerses(Verses.passage(scroll.from, scroll.to), false)
	else
		title.Text = "Journal"
		if #met == 0 then
			write("Nothing is written here yet. Verses you read or hear will be kept on these pages.", 17, false, "outline", "Empty")
		end
		writeVerses(met, true)
		if next(names) then
			write("The animals", 17, true, "indigo", "Chapter")
			for _, creature in Naming.CREATURES do
				if names[creature.kind] then
					write(creature.names[1] .. ": " .. names[creature.kind], 16, false, "outline", "AnimalName")
				end
			end
			write(Naming.LABEL .. ": " .. Naming.ABOUT, 14, false, "leather", "Note")
		end
	end
	if scroll or #met > 0 then
		write(Verses.translation, 14, true, "leather", "Translation")
	end
end

-- The character maker, talks and the story come first.
local function busy(): boolean
	local maker, talk = playerGui:FindFirstChild("Maker"), playerGui:FindFirstChild("Dialogue")
	local making = maker and maker:FindFirstChild("Panel") :: Frame?
	local talking = talk and talk:FindFirstChildOfClass("Frame")
	local story = playerGui:FindFirstChild("Story")
	local telling = story and story:FindFirstChild("Window") :: Frame?
	return (telling ~= nil and telling.Visible) or (making ~= nil and making.Visible) or (talking ~= nil and talking.Visible)
end

local function show(what: string?)
	if what and busy() then
		return
	end
	showing = what
	if what then
		fill()
		page.CanvasPosition = Vector2.zero
	end
	Ui.fade(panel, what ~= nil)
	Device.focus(if what then close else nil)
	gui.DisplayOrder = if what then 8 else 3 -- over the buttons at the side
end

local function toggle()
	show(if showing then nil else "journal")
end
opener.Activated:Connect(toggle)
close.Activated:Connect(toggle)
Device.on("journal", toggle)
Device.on("back", function()
	if showing then
		show(nil)
	end
end)
-- The right stick turns the pages.
RunService.Heartbeat:Connect(function(dt)
	if showing and Device.kind() == "pad" then
		local by = Device.stick(Enum.KeyCode.Thumbstick2).Y
		if Scrolls[showing] then -- nothing to choose on a scroll, so the D-pad turns it too
			by += (if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadUp) then 1 else 0) - (if UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.DPadDown) then 1 else 0)
		end
		page.CanvasPosition = Vector2.new(0, math.max(0, page.CanvasPosition.Y - by * 700 * dt))
	end
end)

gui.Parent = playerGui
local progress = remotes:WaitForChild("Progress") :: RemoteEvent
progress.OnClientEvent:Connect(function(view: any)
	met, own, names = view.verses, view.notes, view.names
	-- Never pull the page away from someone who is writing.
	if showing == "journal" and not UserInputService:GetFocusedTextBox() then
		fill()
	end
end)
progress:FireServer() -- ask, in case the first message went to another script
local scrolls = remotes:WaitForChild("Scroll") :: RemoteEvent
scrolls.OnClientEvent:Connect(function(id: string)
	if Scrolls[id] then
		show(id)
	end
end)
