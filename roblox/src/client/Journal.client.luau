--!strict
-- The journal: a library of every verse you have met. Books, then a book's
-- chapters, then a chapter's verses with notes and your own writing. It opens at
-- the chapter the story has reached. The same panel opens a scroll to read. The
-- words come from the verse data.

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
local JournalBook = require(Shared:WaitForChild("JournalBook"))
local Rules = require(Shared:WaitForChild("StoryRules"))
local TweenService = game:GetService("TweenService")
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
title.Size = UDim2.new(1, -190, 0, 0)
local close = button(panel, "Close", "Close")
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.fromScale(1, 0)
local back = button(panel, "Back", "Back") -- up one shelf: chapter, book, library
back.AnchorPoint = Vector2.new(1, 0)
back.Position = UDim2.new(1, -86, 0, 0)

-- Big jumps, so nobody waits for a long page to scroll.
local jumps = Instance.new("Frame")
jumps.Name = "Jumps"
jumps.BackgroundTransparency = 1
jumps.AnchorPoint = Vector2.new(1, 0)
jumps.Position = UDim2.new(1, 0, 0, 42)
jumps.Size = UDim2.new(0, 64, 1, -42)
local jumpList = Instance.new("UIListLayout")
jumpList.Padding = UDim.new(0, 8)
jumpList.SortOrder = Enum.SortOrder.LayoutOrder
jumpList.HorizontalAlignment = Enum.HorizontalAlignment.Center
jumpList.Parent = jumps
jumps.Parent = panel
local function jumpButton(name: string, text: string, order: number): TextButton
	local made = button(jumps, name, text)
	made.AutomaticSize = Enum.AutomaticSize.None
	made.Size = UDim2.fromOffset(60, if name == "Latest" then 40 else 56)
	made.TextSize = Ui.size(if name == "Latest" then 13 else 26)
	made.LayoutOrder = order
	return made
end
local upButton = jumpButton("Up", "▲", 1)
local latestButton = jumpButton("Latest", "Latest", 2)
local downButton = jumpButton("Down", "▼", 3)

local page = Instance.new("ScrollingFrame")
page.Name = "Page"
page.BackgroundTransparency = 1
page.BorderSizePixel = 0
page.Position = UDim2.fromOffset(0, 42)
page.Size = UDim2.new(1, -72, 1, -42)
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
local latest: string? = nil -- the verse the story reached most recently
-- Where the journal is: the library of books, one book, or one chapter.
local shelf: { book: string?, chapter: number?, animals: boolean? } = {}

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
		line:SetAttribute("Ref", ref)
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

local function clear()
	for _, old in page:GetChildren() do
		if old:IsA("GuiObject") then
			old:Destroy()
		end
	end
	lineCount = 0
end

local fill: () -> ()
local show: (string?) -> ()
local function go(book: string?, chapter: number?, animals: boolean?)
	shelf = { book = book, chapter = chapter, animals = animals }
	fill()
	page.CanvasPosition = Vector2.zero
end

-- A row on a shelf: a book or a chapter to open.
local function choice(parent: Instance, text: string, order: number, wide: boolean, act: () -> ()): TextButton
	local made = button(parent, "Choice", text)
	made.LayoutOrder = order
	if wide then
		made.AutomaticSize = Enum.AutomaticSize.None
		made.Size = UDim2.new(1, -14, 0, 40)
		made.TextXAlignment = Enum.TextXAlignment.Left
	end
	made.Activated:Connect(act)
	return made
end

local function bookOf(code: string): JournalBook.Book?
	for _, book in JournalBook.books(met) do
		if book.code == code then
			return book
		end
	end
	return nil
end

local first: GuiObject? = nil -- what a controller starts on
local storyRemote = remotes:WaitForChild("Story") :: RemoteEvent

-- The chapters the story plays, by book, so that those not reached yet can be
-- shown locked.
local playedCache: { [string]: { number } }? = nil
local function played(): { [string]: { number } } -- worked out the first time it is needed
	if playedCache then
		return playedCache
	end
	local found: { [string]: { number } } = {}
	for _, episode in Rules.playable() do
		for _, step in Rules.steps(episode) do
			if step.kind == "verse" then
				local at = Verses.parse(step.ref)
				if at then
					local list = found[at.book] or {}
					found[at.book] = list
					if not table.find(list, at.chapter) then
						table.insert(list, at.chapter)
					end
				end
			end
		end
	end
	for _, list in found do
		table.sort(list)
	end
	playedCache = found
	return found
end
function fill()
	clear()
	first = nil
	local scroll = if showing then Scrolls[showing] else nil
	back.Visible = false
	if scroll then
		title.Text = scroll.title
		writeVerses(Verses.passage(scroll.from, scroll.to), false)
		write(Verses.translation, 14, true, "leather", "Translation")
		return
	end
	local book = shelf.book and bookOf(shelf.book)
	if shelf.animals then
		back.Visible = true
		title.Text = "The animals"
		for _, creature in Naming.CREATURES do
			if names[creature.kind] then
				write(creature.names[1] .. ": " .. names[creature.kind], 16, false, "outline", "AnimalName")
			end
		end
		write(Naming.LABEL .. ": " .. Naming.ABOUT, 14, false, "leather", "Note")
	elseif book and shelf.chapter and table.find(book.chapters, shelf.chapter) then
		back.Visible = true
		title.Text = book.name .. " " .. shelf.chapter
		if Rules.chapterStart(book.code, shelf.chapter) then
			lineCount += 1
			local code, chapter = book.code, shelf.chapter
			local playButton = choice(page, "▶  Play from here", lineCount, true, function()
				show(nil)
				storyRemote:FireServer("from", code, chapter)
			end)
			playButton.BackgroundColor3 = Ui.color("leafLight")
			first = playButton
		end
		writeVerses(JournalBook.chapter(met, book.code, shelf.chapter), true)
		write(Verses.translation, 14, true, "leather", "Translation")
		-- On to the next chapter without going back to the shelf.
		local at = table.find(book.chapters, shelf.chapter) :: number
		local nextChapter = book.chapters[at + 1]
		if nextChapter then
			lineCount += 1
			choice(page, "Next: " .. book.name .. " " .. nextChapter, lineCount, true, function()
				go(book.code, nextChapter)
			end)
		end
	elseif book then
		back.Visible = true
		title.Text = book.name
		write("Choose a chapter", 15, true, "leather", "Hint")
		lineCount += 1
		local grid = Instance.new("Frame")
		grid.Name = "Chapters"
		grid.BackgroundTransparency = 1
		grid.LayoutOrder = lineCount
		grid.Size = UDim2.new(1, -14, 0, 0)
		grid.AutomaticSize = Enum.AutomaticSize.Y
		local cells = Instance.new("UIGridLayout")
		cells.CellSize = UDim2.fromOffset(60 * Ui.grow(), 44 * Ui.grow())
		cells.CellPadding = UDim2.fromOffset(8, 8)
		cells.SortOrder = Enum.SortOrder.LayoutOrder
		cells.Parent = grid
		grid.Parent = page
		-- Every chapter the story plays; those not reached yet are locked.
		local all = table.clone(played()[book.code] or {})
		for _, chapter in book.chapters do
			if not table.find(all, chapter) then
				table.insert(all, chapter)
			end
		end
		table.sort(all)
		for k, chapter in all do
			if table.find(book.chapters, chapter) then
				local made = choice(grid, tostring(chapter), k, false, function()
					go(book.code, chapter)
				end)
				first = first or made
			else
				local locked = choice(grid, "🔒 " .. chapter, k, false, function() end)
				locked.Name = "Locked"
				locked.AutoButtonColor = false
				locked.BackgroundTransparency = 0.6
				locked.TextTransparency = 0.45
				locked.Selectable = false
			end
		end
	else
		title.Text = "Journal"
		if #met == 0 then
			write("Nothing is written here yet. Verses you read or hear will be kept on these pages.", 17, false, "outline", "Empty")
		end
		for k, each in JournalBook.books(met) do
			local count = #each.chapters
			local made = choice(page, each.name .. "   (" .. count .. (if count == 1 then " chapter)" else " chapters)"), k, true, function()
				go(each.code, nil)
			end)
			lineCount = k
			first = first or made
		end
		if next(names) then
			lineCount += 1
			choice(page, "The animals you named", lineCount, true, function()
				go(nil, nil, true)
			end)
		end
	end
end

-- Up one shelf.
local function up()
	if shelf.chapter then
		go(shelf.book, nil)
	elseif shelf.book or shelf.animals then
		go(nil, nil)
	end
	Device.focus(first or close)
end
back.Activated:Connect(up)

-- Most of a page at a time, up or down.
local function jump(by: number)
	local room = page.AbsoluteWindowSize.Y
	local most = math.max(0, page.AbsoluteCanvasSize.Y - room)
	local to = math.clamp(page.CanvasPosition.Y + by * room * 0.85, 0, most)
	TweenService:Create(page, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { CanvasPosition = Vector2.new(0, to) }):Play()
end
-- The newest verse reached, near the top of the window, once the page is laid out.
local function scrollTo(ref: string?)
	if not ref then
		return
	end
	task.defer(function()
		for _, line in page:GetChildren() do
			if line:IsA("GuiObject") and line:GetAttribute("Ref") == ref then
				local room = page.AbsoluteWindowSize.Y
				local most = math.max(0, page.AbsoluteCanvasSize.Y - room)
				local y = line.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 40
				page.CanvasPosition = Vector2.new(0, math.clamp(y, 0, most))
				return
			end
		end
	end)
end
local function toLatest()
	showing = "journal"
	local book, chapter = JournalBook.opening(met, latest)
	go(book, chapter)
	scrollTo(latest)
	Device.focus(close)
end
upButton.Activated:Connect(function()
	jump(-1)
end)
downButton.Activated:Connect(function()
	jump(1)
end)
latestButton.Activated:Connect(toLatest)

-- The character maker, talks and the story come first.
local function busy(): boolean
	local maker, talk = playerGui:FindFirstChild("Maker"), playerGui:FindFirstChild("Dialogue")
	local making = maker and maker:FindFirstChild("Panel") :: Frame?
	local talking = talk and talk:FindFirstChildOfClass("Frame")
	local story = playerGui:FindFirstChild("Story")
	local telling = story and story:FindFirstChild("Window") :: Frame?
	return (telling ~= nil and telling.Visible) or (making ~= nil and making.Visible) or (talking ~= nil and talking.Visible)
end

function show(what: string?)
	if what and busy() then
		return
	end
	showing = what
	if what == "journal" then
		local book, chapter = JournalBook.opening(met, latest) -- where the story is now
		shelf = { book = book, chapter = chapter }
	end
	if what then
		fill()
		page.CanvasPosition = Vector2.zero
	end
	latestButton.Visible = what == "journal"
	Ui.fade(panel, what ~= nil)
	Device.focus(if what then first or close else nil)
	if what == "journal" then
		scrollTo(latest)
	end
	gui.DisplayOrder = if what then 8 else 3 -- over the buttons at the side
end

local function toggle()
	show(if showing then nil else "journal")
end
opener.Activated:Connect(toggle)
close.Activated:Connect(toggle)
Device.on("journal", toggle)
Device.on("back", function() -- B goes up a shelf, and shuts the journal from the top
	if showing == "journal" and (shelf.book or shelf.animals) then
		up()
	elseif showing then
		show(nil)
	end
end)
-- Shoulder buttons and Page Up / Page Down jump most of a page.
UserInputService.InputBegan:Connect(function(input, processed)
	if not showing or (processed and input.UserInputType == Enum.UserInputType.Keyboard) then
		return
	end
	local code = input.KeyCode
	if code == Enum.KeyCode.ButtonR1 or code == Enum.KeyCode.PageDown or code == Enum.KeyCode.ButtonR2 then
		jump(1)
	elseif code == Enum.KeyCode.ButtonL1 or code == Enum.KeyCode.PageUp then
		jump(-1)
	elseif code == Enum.KeyCode.End then
		jump(1000)
	elseif code == Enum.KeyCode.Home then
		jump(-1000)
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
	latest = JournalBook.newest(met, view.verses) or latest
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
