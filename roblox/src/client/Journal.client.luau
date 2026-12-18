--!strict
-- The journal: every verse you have met, in Bible order, with its reference.
-- The same panel opens a scroll to read. The words come from the verse data.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Verses = require(Shared:WaitForChild("Verses"))
local Scrolls = require(Shared:WaitForChild("Scrolls"))
local Notes = require(Shared:WaitForChild("VerseNotes"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "Journal"
gui.ResetOnSpawn = false
gui.DisplayOrder = 3 -- above talk and short messages

local function button(parent: Instance, name: string, text: string): TextButton
	local made = Instance.new("TextButton")
	made.Name = name
	made.Size = UDim2.fromOffset(0, 32)
	made.AutomaticSize = Enum.AutomaticSize.X
	made.Font = Enum.Font.GothamBold
	made.TextSize = 15
	made.TextColor3 = Ui.color("outline")
	made.Text = text
	Ui.style(made, 6)
	made.Parent = parent
	return made
end

local opener = button(gui, "Open", "J   Journal")
opener.AnchorPoint = Vector2.new(0, 1)
opener.Position = UDim2.new(0, 16, 1, -58) -- above "Change your look"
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
local showing: string? = nil -- "journal", a scroll's id, or nil when shut

local lineCount = 0
local function write(text: string, size: number, bold: boolean, color: string, name: string)
	lineCount += 1
	local label = Ui.text(page, lineCount, size, bold, color)
	label.Name = name
	label.Size = UDim2.new(1, -14, 0, 0) -- clear of the scroll bar
	label.Text = text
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
		write(at.verse .. "   " .. (Verses.find(ref) :: string), 18, false, "outline", "Verse")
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
		end
	end
end

local function fill()
	for _, old in page:GetChildren() do
		if old:IsA("TextLabel") then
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
	end
	if scroll or #met > 0 then
		write(Verses.translation, 14, true, "leather", "Translation")
	end
	page.CanvasPosition = Vector2.zero
end

-- The character maker and talks come first.
local function busy(): boolean
	local maker, talk = playerGui:FindFirstChild("Maker"), playerGui:FindFirstChild("Dialogue")
	local making = maker and maker:FindFirstChild("Panel") :: Frame?
	local talking = talk and talk:FindFirstChildOfClass("Frame")
	return (making ~= nil and making.Visible) or (talking ~= nil and talking.Visible)
end

local function show(what: string?)
	if what and busy() then
		return
	end
	showing = what
	if what then
		fill()
	end
	Ui.fade(panel, what ~= nil)
end

local function toggle()
	show(if showing then nil else "journal")
end
opener.Activated:Connect(toggle)
close.Activated:Connect(toggle)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.J then
		toggle()
	end
end)

gui.Parent = playerGui
local progress = remotes:WaitForChild("Progress") :: RemoteEvent
progress.OnClientEvent:Connect(function(view: any)
	met = view.verses
	if showing == "journal" then
		fill()
	end
end)
local scrolls = remotes:WaitForChild("Scroll") :: RemoteEvent
scrolls.OnClientEvent:Connect(function(id: string)
	if Scrolls[id] then
		show(id)
	end
end)
