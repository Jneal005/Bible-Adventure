--!strict
-- The player's side of the night raid (GEN 14:15) and of the battle with Amalek
-- (EXO 17:8-13): keys, bars, and the watchmen
-- as they move. It asks the server for everything that counts and shows what the
-- server answers (Raid.server, shared/Action/RaidSim).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Folder = Shared:WaitForChild("Action")
local Action = require(Folder:WaitForChild("ActionRules"))
local Keys = require(Shared:WaitForChild("Keys"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local RaidSim = require(Folder:WaitForChild("RaidSim"))
local Stealth = require(Folder:WaitForChild("StealthRules"))
local Act = require(script.Parent:WaitForChild("Act"))
local ActionPose = require(script.Parent:WaitForChild("ActionPose"))
local Crowds = require(script.Parent:WaitForChild("Crowds"))
local Creature = require(script.Parent:WaitForChild("Creature"))
local Device = require(script.Parent:WaitForChild("Device"))
local Ui = require(script.Parent:WaitForChild("Ui"))
local hear = require(script.Parent:WaitForChild("Hear"))

local S = Layout.STUDS_PER_METRE
local WALK, RUN = 3.2, 6.5 -- metres a second, as in Controls
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local ask, tell = remotes:WaitForChild("RaidAsk") :: RemoteEvent, remotes:WaitForChild("RaidTell") :: RemoteEvent
local cast = ReplicatedStorage:WaitForChild("Cast", 120) :: Instance

local state: any = nil -- the last word from the server
local live = false
local guarding, crouching = false, false
local crouch = 0
local front = 0 -- how far the line has been pushed, as it is shown
local resting = false -- told the server to wait, while the player reads
local joints: { [string]: any }, body: Model? = {}, nil

local function point(x: number, z: number, up: number?): Vector3
	local wx, wy, wz = Lands.point(if state then state.land else "dan", { x, z })
	return Vector3.new(wx, wy + (up or 0), wz) * S
end
local function root(): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Screen ---------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled, gui.DisplayOrder = "Raid", false, false, 2
gui.Parent = playerGui
Ui.safe(gui)

local panel = Instance.new("Frame")
panel.Name = "Strength"
panel.AnchorPoint, panel.Position = Vector2.new(0, 0.5), UDim2.new(0, 16, 0.5, 0)
panel.Size, panel.AutomaticSize = UDim2.fromOffset(216, 0), Enum.AutomaticSize.Y
Ui.style(panel, 8)
local list = Instance.new("UIListLayout")
list.Padding, list.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
list.Parent = panel
panel.Parent = gui
Ui.fit(panel)
local status = Ui.text(panel, 0, 16, true, "indigo")

-- A named bar, so it never depends on colour.
local function bar(order: number, name: string, key: string): ((number) -> (), (boolean) -> ())
	local label = Ui.text(panel, order, 13, true, "outline")
	label.Text = name
	local back = Instance.new("Frame")
	back.Size, back.LayoutOrder = UDim2.new(1, 0, 0, 10), order + 1
	back.BackgroundColor3, back.BorderSizePixel = Ui.color("stone"), 0
	back.Parent = panel
	local fill = Instance.new("Frame")
	fill.Size, fill.BorderSizePixel, fill.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Ui.color(key)
	fill.Parent = back
	return function(value: number)
		fill.Size = UDim2.fromScale(math.clamp(value / 100, 0, 1), 1)
	end, function(on: boolean)
		label.Visible, back.Visible = on, on
	end
end
local showSeen, seenOn = bar(1, "How much they notice", "indigo")
local showHealth, healthOn = bar(3, "Courage", "red")
local showStrength, strengthOn = bar(5, "Strength", "grass")
local help = Ui.text(panel, 7, 13, false, "outline")
local function helpWords()
	if not state then
		return
	end
	local kind = Device.kind()
	local lines = {}
	for _, it in Keys.RAID do
		if (if state.part == "line" then it.act ~= "crouch" else state.part == "free" or it.creep) and kind ~= "touch" then
			table.insert(lines, it.words .. ": " .. (if kind == "pad" then it.padName else it.name))
		end
	end
	help.Text = table.concat(lines, "\n")
	help.Visible = #lines > 0
end

-- A moment of darkness, while your own people pull you back.
local veil = Instance.new("ScreenGui")
veil.Name, veil.ResetOnSpawn, veil.IgnoreGuiInset, veil.DisplayOrder = "RaidVeil", false, true, 10
veil.Parent = playerGui
local dark = Instance.new("Frame")
dark.Size, dark.BorderSizePixel = UDim2.fromScale(1, 1), 0
dark.BackgroundColor3, dark.BackgroundTransparency = Color3.new(), 1
dark.Parent = veil
local message = Ui.bottomPanel(gui)
local messageText = Ui.text(message, 1, 18, false, "outline")
local spoken = 0
local function say(text: string)
	spoken += 1
	local mine = spoken
	messageText.Text = text
	Ui.fade(message, true)
	task.delay(4, function()
		if spoken == mine then
			Ui.fade(message, false)
		end
	end)
end
local function blink(text: string)
	local tweens = game:GetService("TweenService")
	tweens:Create(dark, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
	task.delay(0.95, function()
		tweens:Create(dark, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		say(text)
	end)
end

-- Buttons for thumbs, above the ones that are always there.
local touch = Instance.new("Frame")
touch.Name, touch.BackgroundTransparency, touch.Size = "Buttons", 1, UDim2.fromScale(1, 1)
touch.Parent = gui

-- The watchmen ---------------------------------------------------------------

type Shown = { model: Model, creature: Creature.Creature, x: number, z: number, yaw: number, stride: number, swing: number, hit: number, fellAt: number, sign: BillboardGui, spot: Part }
local men: { Shown } = {}
local anchors: Folder? = nil
local WORDS = { alert = "He has seen you", warn = "Back away!", charge = "Look out!", rest = "Out of breath" } :: { [string]: string }

local function show(i: number): Shown
	local model = (cast:WaitForChild(((Lands.ALL[state.land] :: any).RAID.who or (if state.part == "line" then "AmalekMan" else "KingMan")) .. (if i % 2 == 1 then "1" else "2")) :: Model):Clone()
	local creature = Creature.new(CFrame.identity)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			Creature.track(creature, part)
		end
	end
	local outline = Instance.new("Highlight")
	outline.FillTransparency, outline.OutlineColor, outline.OutlineTransparency = 1, Ui.color("outline"), 0.25
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Parent = model
	model.Parent = workspace
	local spot = Instance.new("Part")
	spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch = true, false, false, false
	spot.Transparency, spot.Size = 1, Vector3.one * 0.2
	spot.Parent = anchors
	local board = Instance.new("BillboardGui")
	board.Size, board.AlwaysOnTop, board.MaxDistance = UDim2.fromOffset(170 * Ui.grow(), 28 * Ui.grow()), true, 30 * S
	board.Adornee, board.Enabled = spot, false
	local label = Instance.new("TextLabel")
	label.Name = "Words"
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextScaled, label.Text = Enum.Font.GothamBold, true, ""
	label.TextColor3, label.TextStrokeColor3, label.TextStrokeTransparency = Ui.color("cloth"), Ui.color("outline"), 0
	label.Parent = board
	board.Parent = gui
	return { model = model, creature = creature, x = 0, z = 0, yaw = 0, stride = 0, swing = 0, hit = 0, fellAt = -10, sign = board, spot = spot }
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local function move(it: Shown, man: any, dt: number, t: number)
	local x, z, yaw, mood = man[1], man[2], man[3], man[4]
	if math.abs(x - it.x) + math.abs(z - it.z) > 8 then
		it.x, it.z, it.yaw = x, z, yaw
	end
	local oldX, oldZ = it.x, it.z
	it.x, it.z = MotionRules.follow(it.x, x, 12, dt), MotionRules.follow(it.z, z, 12, dt)
	it.yaw += ((yaw - it.yaw + math.pi) % (math.pi * 2) - math.pi) * math.min(1, dt * 9)
	local pace = math.sqrt((it.x - oldX) ^ 2 + (it.z - oldZ) ^ 2) / math.max(dt, 1e-3)
	it.stride += pace * dt * 2.6
	it.swing = MotionRules.follow(it.swing, math.clamp(pace / 1.6, 0, 1.3), 8, dt)
	it.hit = math.max(0, it.hit - dt * 3)
	-- He draws back before he comes, leans into it, and reels from a blow.
	local lean = -0.45 * it.hit
	local since = t - man[5]
	if mood == "warn" then
		lean -= 0.14
	elseif mood == "charge" then
		lean += if since < 0.4 then -0.25 else 0.35
	end
	local down = 0
	if it.fellAt > 0 and t - it.fellAt < RaidSim.FALL then -- knocked off his feet, then up again
		local k = (t - it.fellAt) / RaidSim.FALL
		down = if k < 0.25 then k / 0.25 elseif k < 0.6 then 1 else (1 - k) / 0.4
	end
	local at = CFrame.new(point(it.x, it.z)) * CFrame.Angles(0, it.yaw, 0) * CFrame.Angles(lean - 1.4 * MotionRules.ease(down), 0, 0.1 * it.hit)
	Creature.frames(it.creature, at, { stride = it.stride, swing = it.swing, graze = 0, flap = 0, breathAt = t + it.x }, parts, frames)
	local words = WORDS[mood]
	if mood == "calm" and man[7] then
		words = "What was that?"
	elseif mood == "calm" and man[6] >= Stealth.UNSURE then
		words = "Who is there?"
	end
	it.sign.Enabled = words ~= nil
	if words then
		(it.sign:FindFirstChild("Words") :: TextLabel).Text = words
	end
	it.spot.Position = point(it.x, it.z, 2.15)
end

-- Asking ----------------------------------------------------------------------

local function nearest(): Shown?
	local r = root()
	local best, far = nil, 4 * S
	if r and state then
		for i, it in men do
			local mood = state.men[i][4]
			local d = (point(it.x, it.z) - r.Position).Magnitude
			if d < far and mood ~= "gone" and mood ~= "flee" then
				best, far = it, d
			end
		end
	end
	return best
end
local function strong(what: string): boolean
	local cost = if what == "roll" then Action.ROLL.cost else Action.MOVES[what].cost
	return state ~= nil and state.part ~= "creep" and state.me.doing == "" and state.me.strength >= cost / 2
end
local rolling, rollWay = 0, Vector3.zero
local acts: { [string]: (boolean) -> () } = {}
local function blow(what: string)
	local r = root()
	if not r or not strong(what) then
		return
	end
	local near = nearest() -- turns to face the nearest man
	if near then
		local at = point(near.x, near.z)
		r.CFrame = CFrame.lookAt(r.Position, Vector3.new(at.X, r.Position.Y, at.Z))
	end
	ask:FireServer(what)
	hear("rustle")
end
function acts.strike(on)
	if on then
		blow("strike")
	end
end
function acts.sweep(on)
	if on then
		blow("sweep")
	end
end
function acts.roll(on)
	local r = root()
	if on and r and rolling <= 0 and strong("roll") then
		ask:FireServer("roll")
		local way = Device.way()
		rollWay = if way.Magnitude > 0.1 then way.Unit else r.CFrame.LookVector
		rolling = Action.ROLL.time
	end
end
function acts.guard(on)
	guarding = on
	ask:FireServer("guard", on)
end
function acts.crouch(on)
	if on then
		crouching = not crouching
		ask:FireServer("crouch", crouching)
	end
end

local function busy(): boolean -- reading, or choosing
	for _, name in { "Journal", "Story", "Maker" } do
		local screen = playerGui:FindFirstChild(name)
		local page = screen and (screen:FindFirstChild("Panel") or screen:FindFirstChild("Window")) :: Frame?
		if page and page.Visible then
			return true
		end
	end
	return false
end

local BEGAN, ENDED = Enum.UserInputState.Begin, Enum.UserInputState.End
local function bind()
	for _, it in Keys.RAID do
		local codes: { any } = { (Enum.KeyCode :: any)[it.pad] }
		for _, key in it.keys do
			table.insert(codes, (Enum.KeyCode :: any)[key])
		end
		if it.mouse then
			table.insert(codes, Enum.UserInputType.MouseButton1)
		end
		ContextActionService:BindActionAtPriority("Raid" .. it.act, function(_, input, object)
			if busy() then
				return Enum.ContextActionResult.Pass
			elseif input == BEGAN or input == ENDED then
				acts[it.act](input == BEGAN)
			end
			-- The mouse still turns the view and presses buttons.
			return if object.UserInputType == Enum.UserInputType.MouseButton1 then Enum.ContextActionResult.Pass else Enum.ContextActionResult.Sink
		end, false, 2500, table.unpack(codes))
	end
end

for i, it in Keys.RAID do
	local made = Instance.new("TextButton")
	made.Name = it.act
	made.AnchorPoint = Vector2.new(1, 1)
	made.Position = UDim2.new(1, -14 - (i - 1) % 3 * 74, 1, -134 - (i - 1) // 3 * 60)
	made.Size = UDim2.fromOffset(68, 52)
	made.Font, made.TextSize, made.Text, made.TextColor3 = Enum.Font.GothamBold, 14, it.words, Ui.color("outline")
	Ui.style(made, 4)
	made.BackgroundTransparency = 0.25
	made.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			acts[it.act](true)
		end
	end)
	made.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			acts[it.act](false)
		end
	end)
	made:SetAttribute("Creep", it.creep)
	made.Parent = touch
end
local function arrange()
	for _, made in touch:GetChildren() do
		if made:IsA("TextButton") then
			made.Visible = Device.kind() == "touch" and state ~= nil and (if state.part == "line" then made.Name ~= "crouch" else state.part == "free" or made:GetAttribute("Creep") == true)
		end
	end
	helpWords()
end
Device.watch(arrange)

-- Coming and going --------------------------------------------------------------

local function clear()
	for _, it in men do
		it.model:Destroy()
		it.sign:Destroy()
	end
	table.clear(men)
	if anchors then
		anchors:Destroy()
		anchors = nil
	end
end
local function begin()
	clear()
	anchors = Instance.new("Folder");
	(anchors :: Folder).Name = "RaidSigns";
	(anchors :: Folder).Parent = workspace
	for i in state.men do
		men[i] = show(i)
	end
	local fight = state.part ~= "creep"
	healthOn(fight)
	strengthOn(fight)
	seenOn(state.part ~= "line")
	gui.Enabled, resting = true, false
	if not live then
		bind()
	end
	live = true
	if crouching then
		ask:FireServer("crouch", true)
	end
	arrange()
end
local function finish()
	front = 0
	live, state, guarding, crouching, crouch, rolling = false, nil, false, false, 0, 0
	gui.Enabled = false
	dark.BackgroundTransparency = 1
	for _, it in Keys.RAID do
		ContextActionService:UnbindAction("Raid" .. it.act)
	end
	clear()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = WALK * S
	end
	arrange()
end

local SAID = {
	rolled = "You rolled clear.",
	turned = "You turned his spear aside!",
	driven = "He has had enough. He scrambles up and runs.",
	up = "Far up on the hill, his hands go up. All along the line, your people push forward.",
	down = "His hands have come down. They are pressing you back. Hold on!",
	held = "Two men are standing beside him now, one on each side. His hands do not come down.",
} :: { [string]: string }
-- What is seen on the hill (EXO 17:11-12). The player has no part in it.
local function hill(kind: string)
	Act.cue({ kind = "cue", cue = "change", id = "moses", who = if kind == "down" then "MosesOld" else "MosesUp" })
	if kind == "held" then
		Act.cue({ kind = "cue", cue = "change", id = "aaron", who = "AaronHold" })
		Act.cue({ kind = "cue", cue = "change", id = "hur", who = "HurHold" })
	end
	hear(if kind == "down" then "sigh" else "shout")
end
tell.OnClientEvent:Connect(function(news: any)
	if not news then
		if live then
			finish()
		end
		return
	end
	local fresh = state == nil or state.part ~= news.part or #men ~= #news.men
	state = news
	if fresh then
		begin()
	end
	for _, event in news.events do
		local kind, man = event[1], men[event[2]]
		if kind == "struck" and man then
			man.hit = 1
			hear("tap")
			Device.buzz()
		elseif kind == "driven" and man then
			man.fellAt = workspace:GetServerTimeNow()
			hear("dig")
		elseif kind == "hurt" or kind == "guarded" then
			hear(if kind == "hurt" then "breath" else "tap")
			Device.buzz()
		elseif kind == "caught" then
			blink("A hand pulls you back down into the grass. He looks, and sees nothing. Crouch, and wait until he turns.")
		elseif kind == "spent" then
			blink("Two of your own people pull you out of it. Get your breath, and try again.")
		end
		if kind == "hurt" or kind == "spent" then
			guarding = false
		end
		if kind == "up" or kind == "down" or kind == "held" then
			hill(kind)
		end
		if SAID[kind] then
			say(SAID[kind])
		end
	end
end)

-- Every frame ----------------------------------------------------------------------

RunService.PreRender:Connect(function(dt)
	if not live or not state then
		return
	end
	local me = state.me
	showHealth(me.health)
	showStrength(me.strength)
	showSeen(me.notice * 100)
	if state.part == "line" then
		front += (state.front - front) * math.min(1, dt * 3)
		Crowds.push("linewest", front)
		Crowds.push("lineeast", front)
	end
	local words = if state.part == "line" then (if (Lands.ALL[state.land] :: any).RAID.rush then "They are giving way: go forward" elseif state.up then "His hands are up: go forward" else "His hands are down: hold on")
		elseif me.notice >= Stealth.CERTAIN then "Seen"
		elseif me.notice >= Stealth.UNSURE then "They hear something"
		elseif me.hidden then "Hidden in the grass"
		elseif crouching then "Crouching"
		else "In the open"
	if status.Text ~= words then
		status.Text = words
	end
	table.clear(parts)
	table.clear(frames)
	local t = workspace:GetServerTimeNow()
	for i, it in men do
		local man = state.men[i]
		local gone = man[4] == "gone"
		it.model.Parent = if gone then nil else workspace
		if gone then
			it.sign.Enabled = false
		else
			move(it, man, dt, t)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local now = busy()
	if now ~= resting then
		resting = now
		ask:FireServer("rest", now)
	end
end)

RunService.PreSimulation:Connect(function(dt)
	if not live or not state then
		return
	end
	local character, r = player.Character, root()
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not r or not humanoid then
		return
	end
	if body ~= character then
		body, joints = character, ActionPose.joints(character)
	end
	local me = state.me
	humanoid.WalkSpeed = (if Device.down("run") and not crouching and not guarding then RUN else WALK) * S * me.slow
	if rolling > 0 then
		rolling -= dt
		local speed = Action.ROLL.metres / Action.ROLL.time * S
		r.AssemblyLinearVelocity = Vector3.new(rollWay.X * speed, math.min(r.AssemblyLinearVelocity.Y, 0), rollWay.Z * speed)
		r.CFrame = CFrame.lookAt(r.Position, r.Position + rollWay)
	end
	crouch = MotionRules.follow(crouch, if crouching then 1 else 0, 12, dt)
	local doing: string? = if me.doing ~= "" then me.doing else nil
	local since = workspace:GetServerTimeNow() - me.began
	if rolling > 0 then
		doing, since = "roll", Action.ROLL.time - rolling
	elseif doing == "roll" then
		doing = nil -- already shown
	end
	ActionPose.apply(joints, { doing = doing, t = since, guard = guarding and me.guard, crouch = crouch, climb = nil })
end)
