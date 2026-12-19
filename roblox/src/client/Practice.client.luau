--!strict
-- The player's side of the practice ground: keys, bars, signs, and the animals
-- as they move. It asks the server for everything that counts and shows what
-- the server answers. While PracticeGround.ON is false it does nothing.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Folder = Shared:WaitForChild("Action")
local Ground = require(Folder:WaitForChild("PracticeGround"))
if not Ground.ON then
	return
end
local Action = require(Folder:WaitForChild("ActionRules"))
local Hazard = require(Folder:WaitForChild("HazardRules"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local Settings = require(Folder:WaitForChild("ActionSettings"))
local TravelRules = require(Folder:WaitForChild("TravelRules"))
local ActionPose = require(script.Parent:WaitForChild("ActionPose"))
local Creature = require(script.Parent:WaitForChild("Creature"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local WALK, RUN = 3.2, 6.5 -- metres a second, as in Controls
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local ask, tell = remotes:WaitForChild("PracticeAsk") :: RemoteEvent, remotes:WaitForChild("PracticeTell") :: RemoteEvent
local cast = ReplicatedStorage:WaitForChild("PracticeCast")

local choices = Settings.fresh()
local state: any = nil -- the last word from the server
local guarding, crouching = false, false
local crouch, shake = 0, 0
local joints: { [string]: any }, body: Model? = {}, nil

local function point(x: number, z: number, up: number?): Vector3
	return Vector3.new(Ground.ORIGIN[1] + x, Ground.height(x, z) + (up or 0), Ground.ORIGIN[2] + z) * S
end
local function root(): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function here(): (number, number)
	local r = root()
	if not r then
		return 0, 0
	end
	return r.Position.X / S - Ground.ORIGIN[1], r.Position.Z / S - Ground.ORIGIN[2]
end

-- Screens --------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled = "Practice", false, false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position = Vector2.new(0, 1), UDim2.new(0, 16, 1, -16)
panel.Size, panel.AutomaticSize = UDim2.fromOffset(250, 0), Enum.AutomaticSize.Y
Ui.style(panel, 8)
local list = Instance.new("UIListLayout")
list.Padding, list.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
list.Parent = panel
panel.Parent = gui
Ui.fit(panel)

-- A named bar, with its number, so it never depends on colour.
local function bar(order: number, name: string, key: string): (number) -> ()
	local label = Ui.text(panel, order, 14, true, "outline")
	local back = Instance.new("Frame")
	back.Size, back.LayoutOrder = UDim2.new(1, 0, 0, 12), order + 1
	back.BackgroundColor3, back.BorderSizePixel = Ui.color("stone"), 0
	back.Parent = panel
	local fill = Instance.new("Frame")
	fill.Size, fill.BorderSizePixel, fill.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Ui.color(key)
	fill.Parent = back
	return function(value: number)
		label.Text = string.format("%s  %d", name, math.ceil(value))
		fill.Size = UDim2.fromScale(math.clamp(value / 100, 0, 1), 1)
	end
end
local showHealth, showStrength = bar(1, "Health", "red"), bar(3, "Strength", "grass")
local status = Ui.text(panel, 5, 14, false, "outline")
local help = Ui.text(panel, 6, 13, false, "outline")
help.Text = "Click: strike   Q: sweep   F: guard\nX: roll   V: crouch   E: climb the rock\nG: companion waits or comes   O: choices"

local message = Ui.bottomPanel(gui)
local messageText = Ui.text(message, 1, 18, false, "outline")
local spoken = 0
local function say(text: string)
	spoken += 1
	local mine = spoken
	messageText.Text = text
	Ui.fade(message, true)
	task.delay(3.5, function()
		if spoken == mine then
			Ui.fade(message, false)
		end
	end)
end

-- Choices anyone can change at any time.
local menu = Instance.new("Frame")
menu.AnchorPoint, menu.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
menu.Size, menu.AutomaticSize, menu.Visible = UDim2.fromOffset(420, 0), Enum.AutomaticSize.Y, false
Ui.style(menu, 12)
local menuList = Instance.new("UIListLayout")
menuList.Padding, menuList.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder
menuList.Parent = menu
menu.Parent = gui
Ui.fit(menu)
Ui.text(menu, 0, 20, true, "red").Text = "How you want to play"
local NAMES = {
	{ "toggleGuard", "Guard with one press, not holding" },
	{ "toggleCrouch", "Crouch with one press, not holding" },
	{ "wideTiming", "More time to roll and to turn a blow" },
	{ "easyAim", "Turn toward the nearest animal when striking" },
	{ "calmCamera", "Keep the camera still" },
	{ "signs", "Show words over dangers and animals" },
}
local paint: { () -> () } = {}
local function row(order: number, words: () -> string, press: () -> ())
	local button = Instance.new("TextButton")
	button.Size, button.LayoutOrder = UDim2.new(1, 0, 0, 34), order
	button.Font, button.TextSize, button.TextColor3 = Enum.Font.GothamMedium, 15, Ui.color("outline")
	button.TextXAlignment, button.TextWrapped = Enum.TextXAlignment.Left, true
	Ui.style(button, 4)
	button.Parent = menu
	table.insert(paint, function()
		button.Text = words()
	end)
	button.Activated:Connect(function()
		press()
		for _, each in paint do
			each()
		end
		ask:FireServer("settings", choices)
	end)
end
row(1, function()
	return "Level: " .. Settings.LEVELS[choices.level].name
end, function()
	local i = table.find(Settings.ORDER, choices.level) or 1
	choices.level = Settings.ORDER[i % #Settings.ORDER + 1]
end)
for i, it in NAMES do
	local key = it[1]
	row(i + 1, function()
		return (if (choices :: any)[key] then "Yes:  " else "No:  ") .. it[2]
	end, function()
		(choices :: any)[key] = not (choices :: any)[key]
	end)
end
for _, each in paint do
	each()
end

-- A word that floats over a place in the world.
local function sign(words: string): BillboardGui
	local board = Instance.new("BillboardGui")
	board.Size, board.AlwaysOnTop, board.MaxDistance = UDim2.fromOffset(150, 30), true, 26 * S
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Font, label.TextSize, label.Text = Enum.Font.GothamBold, 16, words
	label.TextColor3, label.TextStrokeColor3, label.TextStrokeTransparency = Ui.color("cloth"), Ui.color("outline"), 0
	label.Parent = board
	board.Parent = gui
	return board
end
local zoneSigns: { BillboardGui } = {}
local anchors = Instance.new("Folder")
anchors.Name = "PracticeSigns"
anchors.Parent = workspace
local function anchor(at: Vector3): Part
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Transparency, part.Size, part.Position = 1, Vector3.one * 0.2, at
	part.Parent = anchors
	return part
end
for _, zone in Ground.ZONES do
	local board = sign(Hazard.KINDS[zone.kind].sign)
	board.Adornee = anchor(point((zone.box[1] + zone.box[3]) / 2, zone.box[4], 2.2))
	table.insert(zoneSigns, board)
end

-- Animals and companions -------------------------------------------------------

type Shown = { model: Model, creature: Creature.Creature, x: number, z: number, yaw: number, stride: number, kind: string, sign: BillboardGui?, spot: Part?, hit: number }
local beasts: { Shown }, friends: { [string]: Shown } = {}, {}
local MOODS = { alert = "Watching you", warn = "Warning: back away", charge = "Charging!", rest = "Catching its breath", flee = "Running off" } :: { [string]: string }

local function show(kind: string, signed: boolean): Shown
	local model = (cast:WaitForChild(kind) :: Model):Clone()
	local creature = Creature.new(CFrame.identity)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			if not part:GetAttribute("Move") or not part:GetAttribute("Pivot") then
				part:SetAttribute("Move", "body")
				part:SetAttribute("Pivot", Vector3.zero)
			end
			Creature.track(creature, part)
		end
	end
	model.Parent = workspace
	local it: Shown = { model = model, creature = creature, x = 0, z = 0, yaw = 0, stride = 0, kind = kind, hit = 0 }
	if signed then
		it.sign, it.spot = sign(""), anchor(Vector3.zero);
		(it.sign :: BillboardGui).Adornee = it.spot
	end
	return it
end
local function forget(it: Shown)
	it.model:Destroy()
	if it.sign then
		it.sign:Destroy()
	end
	if it.spot then
		it.spot:Destroy()
	end
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local function move(it: Shown, x: number, z: number, yaw: number, dt: number, t: number)
	if (Vector2.new(x - it.x, z - it.z)).Magnitude > 6 then
		it.x, it.z = x, z
	end
	local oldX, oldZ = it.x, it.z
	it.x, it.z = MotionRules.follow(it.x, x, 12, dt), MotionRules.follow(it.z, z, 12, dt)
	local turn = (yaw - it.yaw + math.pi) % (math.pi * 2) - math.pi
	it.yaw += turn * math.min(1, dt * 9)
	local pace = math.sqrt((it.x - oldX) ^ 2 + (it.z - oldZ) ^ 2) / math.max(dt, 1e-3)
	it.stride += pace * dt * 3.2
	it.hit = math.max(0, it.hit - dt * 4)
	local at = CFrame.new(point(it.x, it.z)) * CFrame.Angles(0, it.yaw, 0) * CFrame.Angles(-0.25 * it.hit, 0, 0.08 * it.hit)
	Creature.frames(it.creature, at, { stride = it.stride, swing = math.clamp(pace / 2, 0, 1.4), graze = 0, flap = 0, breathAt = t + it.x }, parts, frames)
end

-- Falling rocks: one stone for each place, shown by the same clock as the rules.
local rocks: { Part } = {}
local function showRocks(now: number)
	local zone
	for _, each in Ground.ZONES do
		if each.kind == "rocks" then
			zone = each
		end
	end
	local box = zone.box
	local wide = (box[3] - box[1]) / Ground.ROCK_PLACES
	for i = 1, Ground.ROCK_PLACES do
		local rock = rocks[i]
		if not rock then
			rock = Instance.new("Part")
			rock.Shape, rock.Size = Enum.PartType.Ball, Vector3.one * 0.9 * S
			rock.Anchored, rock.CanCollide, rock.CanQuery, rock.CanTouch = true, false, false, false
			rock.Color, rock.Material = Ui.color("stoneDark"), Enum.Material.Limestone
			local dust = Instance.new("ParticleEmitter")
			dust.Color = ColorSequence.new(Ui.color("stone"))
			dust.Size, dust.Lifetime, dust.Rate = NumberSequence.new(1.6), NumberRange.new(0.5, 0.9), 26
			dust.Speed, dust.SpreadAngle, dust.EmissionDirection = NumberRange.new(2, 4), Vector2.new(40, 40), Enum.NormalId.Bottom
			dust.Parent = rock
			rock.Parent = anchors
			rocks[i] = rock
		end
		local kind = Hazard.rock(i, Ground.ROCK_PLACES, now)
		local since = (now - (i - 1) * 1.1) % (1.1 * Ground.ROCK_PLACES)
		local down = math.clamp((since - Hazard.KINDS.rocks.warn) / 0.3, 0, 1)
		rock.Position = point(box[1] + (i - 0.5) * wide, (box[2] + box[4]) / 2, 5.5 - 5.1 * down * down);
		(rock:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled = kind == "dust"
		rock.Transparency = if kind == "still" then math.clamp((since - 1.75) / 0.4, 0, 1) else 0
	end
end

-- Asking -----------------------------------------------------------------------

local function nearest(): Shown?
	local x, z = here()
	local best, bestMetres = nil, 4
	for i, it in beasts do
		local metres = math.sqrt((it.x - x) ^ 2 + (it.z - z) ^ 2)
		if metres < bestMetres and state and state.beasts[i][4] ~= "gone" then
			best, bestMetres = it, metres
		end
	end
	return best
end

local function strong(what: string): boolean
	local cost = if what == "roll" then Action.ROLL.cost else Action.MOVES[what].cost
	return state ~= nil and state.me.doing == "" and state.me.climb < 0 and state.me.strength >= cost / 2
end

local rolling, rollWay = 0, Vector3.zero
local function roll()
	local r = root()
	local humanoid = r and (r.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	if r and humanoid and rolling <= 0 and strong("roll") then
		ask:FireServer("roll")
		rollWay = if humanoid.MoveDirection.Magnitude > 0.1 then humanoid.MoveDirection.Unit else r.CFrame.LookVector
		rolling = Action.ROLL.time
	end
end
local function blow(what: string)
	local r = root()
	if not r or not strong(what) then
		return
	end
	local near = if choices.easyAim then nearest() else nil
	if near then
		local at = point(near.x, near.z)
		r.CFrame = CFrame.lookAt(r.Position, Vector3.new(at.X, r.Position.Y, at.Z))
	end
	ask:FireServer(what)
end

-- Up onto a ledge in front, if the rules allow it.
local lifting = false
local function ledge(): boolean
	local r = root()
	if not r or lifting then
		return false
	end
	local x, z = here()
	local feet = (r.Position.Y - 3) / S - Ground.height(x, z)
	for _, it in Ground.LEDGES do
		local dx, dz = math.abs(x - it.at[1]), math.abs(z - it.at[2])
		local ahead = r.CFrame.LookVector:Dot((point(it.at[1], it.at[2]) - r.Position) * Vector3.new(1, 0, 1)) > 0
		local high = it.high - feet
		if math.max(dx, dz) < 2.1 and ahead and high > 0.3 and TravelRules.ledge(high, 2.6) then
			lifting = true
			task.spawn(function()
				local from = r.CFrame
				local flat = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z).Unit
				local up = from + Vector3.yAxis * (high * S + 0.4)
				local over = up + flat * 1.1 * S
				r.Anchored = true
				for _, leg in { { from, up, 0.16 + high * 0.1 }, { up, over, 0.16 } } do
					local t = 0
					while t < leg[3] do
						t += RunService.PreSimulation:Wait()
						r.CFrame = (leg[1] :: CFrame):Lerp(leg[2] :: CFrame, math.min(1, t / (leg[3] :: number)))
					end
				end
				r.Anchored = false
				lifting = false
			end)
			return true
		end
	end
	return false
end

local BEGAN, ENDED = Enum.UserInputState.Begin, Enum.UserInputState.End
local PASS, SINK = Enum.ContextActionResult.Pass, Enum.ContextActionResult.Sink
local function keep(name: string, label: string, act: (boolean) -> boolean?, ...: any)
	ContextActionService:BindAction("Practice" .. name, function(_, input)
		if menu.Visible and name ~= "Choices" then
			return PASS
		elseif input == BEGAN or input == ENDED then
			return if act(input == BEGAN) then PASS else SINK
		end
		return PASS
	end, label ~= "", ...)
	if label ~= "" then
		ContextActionService:SetTitle("Practice" .. name, label)
	end
end
local function held(on: boolean, now: boolean, toggle: boolean): boolean
	return if toggle then (if on then not now else now) else on
end

local function bind()
	keep("Strike", "Strike", function(on)
		if on then
			blow("strike")
		end
		return true
	end, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
	keep("Sweep", "Sweep", function(on)
		if on then
			blow("sweep")
		end
		return
	end, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
	keep("Roll", "Roll", function(on)
		if on then
			roll()
		end
		return
	end, Enum.KeyCode.X, Enum.KeyCode.ButtonB)
	keep("Guard", "Guard", function(on)
		guarding = held(on, guarding, choices.toggleGuard)
		ask:FireServer("guard", guarding)
		return
	end, Enum.KeyCode.F, Enum.KeyCode.ButtonL2)
	keep("Crouch", "Crouch", function(on)
		crouching = held(on, crouching, choices.toggleCrouch)
		ask:FireServer("crouch", crouching)
		return
	end, Enum.KeyCode.V, Enum.KeyCode.ButtonR3)
	keep("Climb", "Climb", function(on)
		local x, z = here()
		if on and Ground.atWall(x, z) then
			ask:FireServer("climb", true)
			return
		end
		return true -- E still works for prompts
	end, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
	keep("Jump", "", function(on)
		if on and state and state.me.climb >= 0 then
			ask:FireServer("let go")
			return
		end
		return not (on and ledge())
	end, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	keep("Friend", "Friend", function(on)
		if on and state then
			local order = if state.me.order == "come" then "wait" else "come"
			ask:FireServer("friend", order)
			say(if order == "wait" then "Your companion waits here." else "Your companion comes with you.")
		end
		return
	end, Enum.KeyCode.G, Enum.KeyCode.DPadDown)
	keep("Choices", "Choices", function(on)
		if on then
			Ui.fade(menu, not menu.Visible)
		end
		return
	end, Enum.KeyCode.O, Enum.KeyCode.DPadUp)
end
local NAMES_BOUND = { "Strike", "Sweep", "Roll", "Guard", "Crouch", "Climb", "Jump", "Friend", "Choices" }

-- Coming and going ---------------------------------------------------------------

local live = false
local function begin()
	live = true
	gui.Enabled = true
	guarding, crouching, crouch, rolling = false, false, 0, 0
	for i in Ground.POSTS do
		beasts[i] = show("target", false)
	end
	for _, it in Ground.BEASTS do
		table.insert(beasts, show(it.kind, true))
	end
	bind()
	ask:FireServer("settings", choices)
	say("Straw posts to practise on are straight ahead. Press O to choose how hard it is.")
end
local function finish()
	live, state = false, nil
	gui.Enabled, menu.Visible = false, false
	for _, name in NAMES_BOUND do
		ContextActionService:UnbindAction("Practice" .. name)
	end
	for _, it in beasts do
		forget(it)
	end
	for _, it in friends do
		forget(it)
	end
	table.clear(beasts)
	table.clear(friends)
	local r = root()
	local humanoid = r and (r.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = WALK * S
	end
end

local SAID = {
	rolled = "You rolled clear.",
	turned = "You turned it aside!",
	carried = "You are spent, and the water carries you to the bank.",
	slip = "Your strength gave out and you slid down. Rest on the ledges.",
	top = "You reached the top.",
	spent = "You wake beside the spring, whole again.",
	["driven off"] = "It has had enough and runs off.",
} :: { [string]: string }

tell.OnClientEvent:Connect(function(news)
	if not news then
		if live then
			finish()
		end
		return
	end
	state = news
	if not live then
		begin()
	end
	for _, event in news.events do
		local kind, beast, text, mine = event[1], event[2], event[3], event[4]
		if kind == "struck" and beasts[beast] then
			beasts[beast].hit = 1
		end
		if mine then
			if kind == "danger" then
				say(Hazard.KINDS[text].sign .. ". " .. Hazard.KINDS[text].safe .. ".")
			elseif SAID[kind] then
				say(SAID[kind])
			end
			if (kind == "hurt" or kind == "guarded") and not choices.calmCamera then
				shake = if kind == "hurt" then 0.35 else 0.15
			end
			if kind == "hurt" or kind == "spent" then
				guarding = false
			end
		end
	end
end)

-- Every frame ----------------------------------------------------------------------

local climbed, fast = 0, false
RunService.PreRender:Connect(function(dt)
	if not live or not state then
		return
	end
	local t = workspace:GetServerTimeNow()
	local me = state.me
	showHealth(me.health)
	showStrength(me.strength)
	local words = if me.climb >= 0 then "Climbing: W up, S down, Space to let go"
		elseif me.guard then "Guarding"
		elseif me.crouched then "Crouching: tall grass hides you"
		else "Level: " .. Settings.LEVELS[choices.level].name
	if status.Text ~= words then
		status.Text = words
	end
	for _, board in zoneSigns do
		board.Enabled = choices.signs
	end

	table.clear(parts)
	table.clear(frames)
	for i, it in beasts do
		local b = state.beasts[i]
		it.model.Parent = if b[4] == "gone" then nil else workspace
		if b[4] ~= "gone" then
			move(it, b[1], b[2], b[3], dt, t)
		end
		if it.sign and it.spot then
			it.sign.Enabled = choices.signs and MOODS[b[4]] ~= nil
			local label = it.sign:FindFirstChildOfClass("TextLabel") :: TextLabel
			label.Text = MOODS[b[4]] or ""
			it.spot.Position = point(it.x, it.z, 2.1)
		end
	end
	for id, f in state.friends do
		if not friends[id] then
			friends[id] = show("friend", false)
		end
		move(friends[id], f[1], f[2], f[3], dt, t)
	end
	for id, it in friends do
		if not state.friends[id] then
			forget(it)
			friends[id] = nil
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	showRocks(t)
	if shake > 0 then
		shake = math.max(0, shake - dt)
		local s = shake * 0.5
		workspace.CurrentCamera.CFrame *= CFrame.new(math.noise(t * 22, 0) * s, math.noise(0, t * 22) * s, 0)
	end

	-- What the climber asks for, told only when it changes.
	local want = 0
	if me.climb >= 0 then
		local x, z = here()
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local ahead = if humanoid then -humanoid.MoveDirection.Z else 0
		want = if UserInputService:IsKeyDown(Enum.KeyCode.W) or ahead > 0.4 then 1 elseif UserInputService:IsKeyDown(Enum.KeyCode.S) or ahead < -0.4 then -1 else 0
	end
	if want ~= climbed then
		climbed = want
		ask:FireServer("climb", want)
	end
	local running = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	if running ~= fast then
		fast = running
		ask:FireServer("fast", running)
	end
end)

RunService.PreSimulation:Connect(function(dt)
	if not live or not state then
		return
	end
	local character = player.Character
	local r = root()
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not r or not humanoid then
		return
	end
	if body ~= character then
		body, joints = character, ActionPose.joints(character)
	end
	local me = state.me
	humanoid.WalkSpeed = (if fast and not crouching and not guarding then RUN else WALK) * S * me.slow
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
	ActionPose.apply(joints, { doing = doing, t = since, guard = guarding and me.guard, crouch = crouch, climb = if me.climb >= 0 then me.climb else nil })
end)
