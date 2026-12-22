--!strict
-- What a story shows on this player's screen: the verse and who speaks it, the
-- dark and the light, the animals to be named, and the closing reflection. The
-- server decides what comes next. God is never drawn: when he speaks there is
-- warm light at the edge of the sight, and his words.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Naming = require(Shared:WaitForChild("Naming"))
local Rules = require(Shared:WaitForChild("StoryRules"))
local Notes = require(Shared:WaitForChild("VerseNotes"))
local Verses = require(Shared:WaitForChild("Verses"))
local Act = require(script.Parent:WaitForChild("Act"))
local Cast = require(script.Parent:WaitForChild("Cast"))
local Mood = require(script.Parent:WaitForChild("Mood"))
local Narrate = require(script.Parent:WaitForChild("Narrate"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local Device = require(script.Parent:WaitForChild("Device"))
local hear = require(script.Parent:WaitForChild("Hear"))
local Witness = require(script.Parent:WaitForChild("Witness"))
local World = require(script.Parent:WaitForChild("World"))

local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Story") :: RemoteEvent
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local MOMENT = 0.8 -- seconds before a window can be moved on, so no verse is skipped by accident

-- Behind the words: darkness, eyelids, and light.
local veil = Instance.new("ScreenGui")
veil.Name = "StoryVeil"
veil.ResetOnSpawn = false
veil.IgnoreGuiInset = true
veil.DisplayOrder = 11 -- above the travelling cover
local function sheet(name: string, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = veil
	return frame
end
local black = Color3.new()
local dark = sheet("Dark", black)
local upper, lower = sheet("UpperLid", black), sheet("LowerLid", black)
upper.Size, lower.Size = UDim2.fromScale(1, 0), UDim2.fromScale(1, 0)
lower.AnchorPoint, lower.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
upper.BackgroundTransparency, lower.BackgroundTransparency = 0, 0
local glows: { Frame } = {}
for i, side in { { 0.22, 1, 0, 0, 0 }, { 0.22, 1, 0.78, 0, 180 }, { 1, 0.3, 0, 0, 90 } } do
	local glow = sheet("Glow" .. i, Color3.fromRGB(255, 222, 150))
	glow.Size, glow.Position = UDim2.fromScale(side[1], side[2]), UDim2.fromScale(side[3], side[4])
	local fade = Instance.new("UIGradient")
	fade.Rotation = side[5]
	fade.Transparency = NumberSequence.new(0, 1)
	fade.Parent = glow
	glows[i] = glow
end
veil.Parent = playerGui

local function tween(thing: Instance, seconds: number, goal: any): Tween
	local made = TweenService:Create(thing, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal)
	made:Play()
	return made
end
local function darken(on: boolean, seconds: number)
	tween(dark, seconds, { BackgroundTransparency = if on then 0 else 1 })
end
local lit = false
local function shine(on: boolean)
	if on ~= lit then
		lit = on
		for _, glow in glows do
			tween(glow, if on then 1.6 else 2.2, { BackgroundTransparency = if on then 0.35 else 1 })
		end
	end
end

-- The words.
local gui = Instance.new("ScreenGui")
gui.Name = "Story"
gui.ResetOnSpawn = false
gui.DisplayOrder = 12
gui.Parent = playerGui
local window = Ui.bottomPanel(gui)
Ui.safe(gui)
window.Name = "Window";
(window:FindFirstChildOfClass("UISizeConstraint") :: UISizeConstraint).MaxSize = Vector2.new(680, math.huge)
local heading = Ui.text(window, 1, 16, true, "red")
local words = Ui.text(window, 2, 21, false, "outline")
local source = Ui.text(window, 3, 14, true, "indigo")

local cloth, stone = window.BackgroundColor3, Ui.color("stoneDark"):Lerp(Color3.new(1, 1, 1), 0.12)
local size = words.TextSize
local made: { GuiObject } = {} -- buttons and boxes of the window showing now
local answer: ((number) -> ())? = nil -- what choosing button n does
local openedAt = 0
local turn = 0 -- goes up with every new window
local offering = false -- the window is an offer, and the key for using things does not answer it

local function addButton(n: number, text: string, alone: boolean)
	local button = Instance.new("TextButton")
	button.Name = "Choice" .. n
	button.LayoutOrder = 10 + n
	button.Size = UDim2.new(1, 0, 0, 0)
	button.AutomaticSize = Enum.AutomaticSize.Y
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 17
	button.TextWrapped = true
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.TextColor3 = Ui.color("outline")
	Ui.style(button, 8)
	if alone then
		Device.name(button, "use", text)
	else
		button.Text = text
	end
	button.Activated:Connect(function()
		if answer and os.clock() - openedAt >= MOMENT then
			answer(n)
		end
	end)
	button.Parent = window
	Ui.whole(button)
	table.insert(made, button)
end

local function shut()
	turn += 1
	answer = nil
	ProximityPromptService.Enabled = true
	Ui.fade(window, false)
	Device.focus(nil)
	Narrate.stop()
end

-- Someone reading their journal or a scroll, choosing how they look or talking to
-- somebody is not interrupted.
local function reading(): boolean
	for _, name in { "Journal", "Maker", "Dialogue" } do
		local its = playerGui:FindFirstChild(name)
		local page = its and (its:FindFirstChild("Panel") or its:FindFirstChildOfClass("Frame")) :: Frame?
		if page ~= nil and page.Visible then
			return true
		end
	end
	return false
end

local PLAIN = { ["Go on"] = true, ["Finish"] = true, ["Begin"] = true, ["Continue"] = true, ["OK"] = true }
local readingRefs: { string }? = nil -- the verse a window about to open is
local function open(title: string, text: string, citation: string?, buttons: { string }, chosen: (number) -> (), extra: GuiObject?)
	turn += 1
	local mine = turn
	while reading() do
		task.wait(0.1)
	end
	if turn ~= mine then
		return
	end
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
	window.BackgroundColor3 = cloth
	words.TextSize = size
	heading.Text, heading.Visible = title, title ~= ""
	words.Text, words.Visible = text, text ~= ""
	source.Text, source.Visible = citation or "", citation ~= nil
	for n, label in buttons do
		addButton(n, label, #buttons == 1)
	end
	if extra then
		extra.Parent = window
		table.insert(made, extra)
	end
	openedAt = os.clock()
	offering = false
	answer = chosen
	ProximityPromptService.Enabled = false -- E moves the story on
	words:SetAttribute("FullTextTransparency", 0)
	words.TextTransparency = 1
	Ui.fade(window, true, 0.45)
	Device.focus(made[1])
	-- Read aloud, for those who asked: the words, the player's own words on a
	-- single button, and the place in the Bible.
	local own = if #buttons == 1 and not PLAIN[buttons[1]] then buttons[1] else nil
	local refs = readingRefs
	readingRefs = nil
	Narrate.say(if own then (if text == "" then own else text .. " " .. own) else text, citation, if own then nil else refs)
end

local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not answer or os.clock() - openedAt < MOMENT then
		return
	end
	local n = KEYS[input.KeyCode]
	if input.KeyCode == Enum.KeyCode.Return or not offering and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX) then
		n = 1
	end
	if n and window:FindFirstChild("Choice" .. n) then
		answer(n)
	end
end)

-- The name of EXO 3:14, large and alone: words "first" to "last" of a verse, as they
-- are printed. With no verse it goes.
local great = Instance.new("TextLabel")
great.Name = "Great"
great.BackgroundTransparency = 1
great.AnchorPoint, great.Position, great.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.3), UDim2.fromScale(0.84, 0.22)
great.Font = Enum.Font.GothamBlack
great.TextScaled = true
great.TextColor3 = Color3.fromRGB(255, 244, 214)
great.TextTransparency = 1
great.Visible = false
great.ZIndex = 5
local rim = Instance.new("UIStroke")
rim.Thickness, rim.Color, rim.Transparency = 4, Ui.color("outline"), 1
rim.Parent = great
great.Parent = gui
local show: { [string]: (any) -> () } = {}
local plain = false -- in this scene God's words are not heard by the player
local verses = 0 -- how many have been read out
local scenes = 0 -- goes up with every new scene, and when the story is left

-- A verse in two parts: what comes before the player's own words, and those.
local function parted(text: string, from: number): (string, string)
	if from <= 1 then
		return "", text -- all of it is theirs
	end
	local at, count = 1, 1
	while count < from do
		at = (string.find(text, " ", at, true) :: number) + 1
		count += 1
	end
	return string.sub(text, 1, at - 2), string.sub(text, at)
end

-- What a verse shows bit by bit. If the player goes on before it is finished, the
-- rest of it happens at once, except for turning the eyes and sounds.
local HOLDS = { go = true, people = true, hear = true }
local EYES = { look = true, hear = true, shake = true }
local pending: { { view: any, done: boolean } } = {}
local function catchUp()
	local list = pending
	pending = {}
	for _, entry in list do
		if not entry.done then
			entry.done = true
			if not EYES[entry.view.cue] then
				show.cue(entry.view)
			end
		end
	end
end

function show.verse(view)
	local speaker = view.speaker
	shine(speaker ~= nil and not plain and not World.dark() and (string.find(speaker, "God") ~= nil or string.find(speaker, "LORD") ~= nil))
	local text = Verses.find(view.ref) :: string
	if view.after and view.after[1] then -- a list of things to see, each in its time
		local here = scenes
		local offset = 0 -- a pause, or a step that takes some seconds, holds back what follows it
		for _, one in view.after do
			if one.kind == "pause" then
				offset += one.seconds
				continue
			end
			local entry = { view = one, done = false }
			if offset > 0 then
				table.insert(pending, entry)
			end
			task.delay((one.wait or 1.2) + offset, function()
				if scenes == here and not entry.done then -- the story has not gone on to another scene
					entry.done = true
					show.cue(one)
				end
			end)
			if HOLDS[one.cue] then
				offset += one.seconds or 0
			end
		end
	elseif view.after then -- what the verse tells follows once it is on the screen
		task.delay(1.2, function()
			if not World.running() then
				return -- the player has left the story
			end
			if view.after.state then
				World.set(view.after.state, view.after.seconds)
			else
				Witness.turn(Vector3.new(view.after.look[1], 2, view.after.look[2]), 3)
			end
		end)
	end
	local citation = Verses.cite(view.ref) .. ", " .. Verses.translation
	verses += 1
	local this = verses
	local function go()
		shut()
		remote:FireServer("next", view.n)
		task.delay(1.5, function()
			if verses == this then -- something other than a verse comes next
				shine(false)
			end
		end)
	end
	if view.own then -- the player's own words, as the one thing to say
		local before, said = parted(text, view.own.from)
		open(if before == "" then "You, as " .. (view.as or "Adam") else speaker or view.title, before, citation, { said }, go)
	else
		readingRefs = { view.ref } -- a person who recorded it may read it
		open(speaker or view.title, text, citation, { "Go on" }, go)
		if Notes.stone(view.ref) then -- EXO 20:2-17, large, as if cut in stone
			window.BackgroundColor3 = stone
			words.TextSize = math.floor(size * 1.3)
		end
	end
end

function show.reflection(view)
	shine(false)
	local closing = Rules.episode(view.episode).reflection
	local refs = {}
	for i, ref in closing.refs do
		refs[i] = Verses.cite(ref)
	end
	darken(false, 1)
	open("Reflection", closing.text, "Read again: " .. table.concat(refs, ", "), { "Finish" }, function()
		shut()
		remote:FireServer("next", view.n)
	end)
end

-- Turns the eyes gently toward something; "aside" looks so many degrees past it,
-- so the player's own back does not hide it.
local function look(at: Vector3, seconds: number, aside: number?)
	local camera = workspace.CurrentCamera
	local from = camera.CFrame.LookVector
	local began = os.clock()
	local turning: RBXScriptConnection
	turning = RunService.PreRender:Connect(function()
		local t = math.min(1, (os.clock() - began) / seconds)
		local eye = camera.CFrame.Position
		local to = CFrame.Angles(0, math.rad(aside or 0), 0) * (at - eye).Unit
		camera.CFrame = CFrame.lookAlong(eye, from:Lerp(to, t * t * (3 - 2 * t)))
		if t >= 1 then
			turning:Disconnect()
		end
	end)
end

function show.scene(view)
	scenes += 1
	plain = view.plain == true
	great.TextTransparency, rim.Transparency, great.Visible = 1, 1, false
	shine(false)
	darken(view.dark, if view.dark then 0.5 else 0.8)
	if view.witness then
		if World.past(view.world) then
			World.stop()
		end
		World.midday()
		World.set(view.world, 0)
		Witness.free = view.witness == "free"
	else
		World.stop()
		Mood.set(view.light, if view.dark then 0.5 else 4)
	end
	if view.dark then
		task.wait(0.6) -- change the scene once it is dark
	end
	Cast.set(view.cast)
	Act.scene(view)
end

function show.bound(view)
	Act.bound(view.bound)
end

-- One thing to say or do.
function show.choice(view)
	local words = { view.text }
	for n, option in view.options or {} do
		words[n] = option.text
	end
	open(view.title or "", if view.options then view.text else "", nil, words, function(n)
		shut()
		remote:FireServer("next", view.n, n)
	end)
end

-- The phrases of a verse, to be put in order. There is no failing: after two
-- misses the verse is shown, and after four only the next phrase is offered.
function show.order(view)
	local parts = Verses.phrases(view.refs)
	local cites, whole = {}, {}
	for i, ref in view.refs do
		cites[i], whole[i] = Verses.cite(ref), Verses.find(ref) :: string
	end
	local put, missed = 0, 0
	local function ask()
		local labels, which = {}, {}
		for _, k in Verses.mixed(#parts) do
			if k > put and (missed < 4 or k == put + 1) then
				table.insert(labels, parts[k])
				table.insert(which, k)
			end
		end
		local so = if put == 0 then "..." else table.concat(parts, " ", 1, put) .. " ..."
		local help = if missed >= 2 then "\n\nListen again: " .. table.concat(whole, " ") elseif missed == 1 then "\n\nNot that one yet." else ""
		open(view.title, (if put == 0 and missed == 0 then view.text .. "\n\n" else "") .. so .. help, table.concat(cites, ", "), labels, function(n)
			if which[n] == put + 1 then
				put, missed = put + 1, 0
			else
				missed += 1
			end
			if put == #parts then
				shut()
				remote:FireServer("next", view.n)
			else
				answer = nil
				task.spawn(ask)
			end
		end)
	end
	ask()
end

local cue: { [string]: (number, any) -> () } = {}
-- Eyes that open for the first time: a blur, a blink, and then the world.
function cue.wake(seconds)
	upper.Size, lower.Size = UDim2.fromScale(1, 0.5), UDim2.fromScale(1, 0.5)
	dark.BackgroundTransparency = 1
	-- Look up from the ground, if that is where the last scene left the eyes.
	local camera = workspace.CurrentCamera
	local ahead = camera.CFrame.LookVector
	if ahead.Y < -0.5 then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, Vector3.new(ahead.X, -0.15 * Vector3.new(ahead.X, 0, ahead.Z).Magnitude, ahead.Z))
	end
	local blur = Instance.new("BlurEffect")
	blur.Size = 40
	blur.Parent = Lighting
	tween(blur, seconds, { Size = 0 }).Completed:Connect(function()
		blur:Destroy()
	end)
	for _, step in { { 0.36, 0.3 }, { 0.5, 0.16 }, { 0, 0.54 } } do
		local goal = { Size = UDim2.fromScale(1, step[1]) }
		tween(upper, seconds * step[2], goal)
		tween(lower, seconds * step[2], goal).Completed:Wait()
	end
end
-- The deep sleep (GEN 2:21): only darkness. Nothing is shown of what is done.
function cue.sleep(seconds)
	shine(false)
	darken(true, seconds * 0.75)
end
function cue.bring(_, view)
	Cast.bring(view)
end
function cue.look(seconds, view)
	look(Cast.point(view.at, view.high, view.land), math.min(seconds, 2.5), view.aside)
end
-- The fruit is held out; then Adam's eyes go down, and it is dark. Nothing is
-- shown of the eating, and the player presses nothing (GEN 3:6).
function cue.offer(seconds, view)
	look(Cast.point(view.at, 1.15), 1)
	Cast.offer(view.at, view.face, seconds * 0.35)
	task.wait(seconds * 0.15)
	local camera = workspace.CurrentCamera
	look(camera.CFrame.Position + camera.CFrame.LookVector * 3 - Vector3.new(0, 4.5, 0), seconds * 0.3)
	darken(true, seconds * 0.35)
end
function cue.world(seconds, view)
	shine(false)
	darken(false, 2)
	World.set(view.state, seconds)
end
function cue.day(seconds)
	shine(false)
	World.day(seconds)
end
function cue.days()
	World.day(nil)
end
function cue.great(_, view)
	if view.ref then
		great.Text = Verses.words(view.ref, view.first, view.last)
		great.Visible = true
	end
	tween(great, 1.6, { TextTransparency = if view.ref then 0 else 1 })
	tween(rim, 1.6, { Transparency = if view.ref then 0 else 1 })
end
function cue.near()
	shine(true)
end
function cue.belly(seconds, view)
	shine(false)
	look(Cast.point(view.at, 0.4), 1)
	Cast.belly(view.at, view.to, seconds)
end
function cue.sunset(seconds, view)
	Mood.set("sunset", seconds * 0.8)
	look(Cast.point(view.at, view.high, view.land), 2)
end
function cue.alone()
	shine(false)
end
function show.cue(view)
	if view.dark then -- it changes behind a moment of darkness
		darken(true, 0.6)
		task.wait(0.8)
	end
	if cue[view.cue] then
		if view.sound then
			hear(view.sound)
		end
		cue[view.cue](view.seconds, view)
	else
		Act.cue(view)
	end
	if view.dark then
		darken(false, 0.9)
	end
end

-- Naming: each animal comes, waits for its name, and goes to its mate.
local waiting: thread? = nil
local TYPED = 20 -- the button under the line to type on
local function askName(i: number, refused: boolean)
	local creature = Naming.CREATURES[i]
	local buttons = {}
	for n, name in creature.names do
		buttons[n] = if Device.kind() == "keys" then n .. "   " .. name else name
	end
	local function give(name: string)
		shut()
		remote:FireServer("name", i, name)
	end
	local box = Instance.new("TextBox")
	box.Name = "OwnName"
	box.LayoutOrder = 20
	box.Size = UDim2.new(1, 0, 0, 34)
	box.BackgroundColor3 = Ui.color("white")
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 16
	box.TextColor3 = Ui.color("indigo")
	box.PlaceholderColor3 = Ui.color("leather")
	box.PlaceholderText = if Device.kind() == "keys" then "Or click here, type a name of your own, and press Enter" else "Or choose this and type a name of your own"
	box.Text = ""
	box.FocusLost:Connect(function(entered)
		local name = Naming.clean(box.Text)
		if entered and name and answer then
			give(name)
		elseif entered then
			box.Text = ""
			box.PlaceholderText = "A name can have up to " .. Naming.MAX .. " letters"
		end
	end)
	open("What will you call it?", if refused then "That name cannot be used. Please choose another." else "", nil, buttons, function(n)
		local name = if n == TYPED then Naming.clean(box.Text) else creature.names[n]
		if name then
			give(name)
		else
			box.PlaceholderText = "First type a name here"
		end
	end, box)
	if box.Parent and Device.kind() ~= "keys" then -- a screen keyboard may have no Enter
		addButton(TYPED, "Use the name I typed", false)
	end
end

local function nextAnimal(i: number)
	if not Naming.CREATURES[i] then
		return
	end
	local seconds = Cast.come(i)
	waiting = task.delay(math.max(0.1, seconds - 0.9), function()
		look(Cast.lookAt(i), 0.9)
		task.wait(1)
		waiting = nil
		askName(i, false)
	end)
end
function show.naming()
	shine(false)
	Cast.clear()
	nextAnimal(1)
end
function show.named(view)
	Cast.settle(view.animal)
	task.wait(1)
	nextAnimal(view.animal + 1)
end
function show.unnamed(view)
	askName(view.animal, true)
end

-- Outside the story: what can be done next.
function show.offer(view)
	local function chosen(n: number)
		shut()
		remote:FireServer("offer", n)
	end
	open(view.title, view.text, nil, view.options, chosen)
	offering = answer == chosen -- not when another window came first
end

function show.over()
	scenes += 1
	if waiting then
		task.cancel(waiting)
		waiting = nil
	end
	shut()
	shine(false)
	World.stop()
	darken(false, 1)
	Mood.set(nil, 1)
	upper.Size, lower.Size = UDim2.fromScale(1, 0), UDim2.fromScale(1, 0)
	task.delay(0.5, Cast.clear)
	Act.over()
end

remote.OnClientEvent:Connect(function(view: any)
	if view.kind == "scene" or view.kind == "over" then
		pending = {}
	else
		catchUp()
	end
	show[view.kind](view)
end)
task.delay(3, function() -- once the world is there to look at
	remote:FireServer("ready")
end)
