--!strict
-- People and animals who walk in a story, on this player's own screen: along a
-- path, after the player like a flock, or standing and grazing. Where they are
-- is worked out in metres from the middle of their land.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Babel = require(Shared:WaitForChild("Babel"))
local Folk = require(Shared:WaitForChild("Folk"))
local Lands = require(Shared:WaitForChild("Lands"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local Creature = require(script.Parent:WaitForChild("Creature"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local SEEN = 150 * S
local NEAR_FLOCK, FAR_FLOCK = 0.7, 1.6 -- how close to its place a follower comes, and when it sets off again
local HEAR = 8 * S -- how near you must be to hear someone

local source = ReplicatedStorage:WaitForChild("Cast", 120) :: Instance
local player = Players.LocalPlayer

type At = { number }
type Mover = {
	id: string,
	kind: string,
	land: string,
	creature: Creature.Creature,
	model: Model,
	at: Vector3, -- metres from the land's middle; Y is the height
	yaw: number,
	want: number, -- the way to face when still
	path: { At }?,
	leg: number,
	began: number, -- when the path may start
	loop: boolean,
	gone: boolean, -- leaves the scene at the end of the path
	turn: At?, -- where to look at the end of the path
	pace: number,
	follow: number?, -- its place in the flock
	file: boolean, -- follows in single file, over the ground the player has walked
	graze: boolean,
	fly: boolean,
	phase: number,
	swing: number,
	head: number,
	seed: number,
	bowing: { from: number, times: number }?, -- GEN 33:3
	lie: number, -- 1 on the face, -1 on the back, 0 standing
	drawn: number,
	lies: number, -- how far down they are now
	bears: boolean?, -- carries the other end of what the player carries
	scale: number?,
	says: { any }?,
	tongue: number?,
}

local Troupe = {}
local movers: { [string]: Mover } = {}
local folder: Model? = nil
local drawing: RBXScriptConnection? = nil
Troupe.still = false
Troupe.STAFF = 2.5 -- metres between two who carry one staff
Troupe.confused = false -- GEN 11:7: after this, only your own family is understood

local function strideOf(kind: string): number
	local animal = Animals.KINDS[kind]
	return if animal then math.max(animal.stride, 0.2) else Folk.STRIDE
end

-- The height of the ground, or of a floor when the place gives one.
local function heightOf(land: string, x: number, z: number): number
	local it = Lands.ALL[land]
	local y = it.height(x, z)
	local floors = it.FLOORS
	if floors then
		local top = 0
		for _, floor in floors do -- { from x, to x, from z, to z, how high above the ground }
			if x >= floor[1] and x <= floor[2] and z >= floor[3] and z <= floor[4] then
				top = math.max(top, floor[5])
			end
		end
		y += top
	end
	return y
end
local function vector(land: string, at: At): Vector3
	return Vector3.new(at[1], at[3] or heightOf(land, at[1], at[2]), at[2])
end
local function world(mover: Mover): Vector3
	local origin = Lands.ALL[mover.land].ORIGIN
	return (mover.at + Vector3.new(origin[1], 0, origin[2])) * S
end

-- The player, in metres from the middle of a land.
local function you(land: string): Vector3?
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local origin = Lands.ALL[land].ORIGIN
	return if root then root.Position / S - Vector3.new(origin[1], 0, origin[2]) else nil
end

-- A follower's place: rows fanned out behind the player.
local function slot(n: number, behind: Vector3): Vector3
	local row = math.ceil((math.sqrt(8 * n + 1) - 1) / 2)
	local across = n - row * (row - 1) / 2 - (row + 1) / 2
	local side = Vector3.new(-behind.Z, 0, behind.X)
	return behind * (1.3 + row * 1.25) + side * across * 1.25
end

-- Where the player has walked, half a metre apart, newest last; a string of
-- camels comes after them over the same ground. In metres of the world.
local FILE, GAP = 90, 3.3
local trail: { Vector3 } = {}
local function tread(at: Vector3)
	local last = trail[#trail]
	if last and (at - last).Magnitude > 12 then -- brought somewhere else
		table.clear(trail)
		last = nil :: any
	end
	if not last or (at - last).Magnitude > 0.5 then
		table.insert(trail, at)
		if #trail > FILE * 2 then
			table.move(trail, FILE, #trail, 1)
			for i = #trail, FILE + 2, -1 do
				trail[i] = nil
			end
		end
	end
end
local function inFile(n: number): Vector3?
	return trail[#trail - math.floor(n * GAP / 0.5)]
end

local heading = Vector3.new(0, 0, 1)
local function step(mover: Mover, now: number, dt: number)
	local target: Vector3? = nil
	local pace, near = mover.pace, 0.05
	if mover.bears then -- the other end of the staff: a fixed way behind (NUM 13:23)
		local at = you(mover.land)
		if at then
			local apart = (mover.at - at) * Vector3.new(1, 0, 1)
			apart = if apart.Magnitude < 0.1 then -heading else apart.Unit
			local to = at * Vector3.new(1, 0, 1) + apart * Troupe.STAFF
			local went = ((to - mover.at) * Vector3.new(1, 0, 1)).Magnitude
			mover.at = Vector3.new(to.X, heightOf(mover.land, to.X, to.Z), to.Z)
			mover.want = math.atan2(-apart.X, -apart.Z)
			mover.phase += went / strideOf(mover.kind) * math.pi * 0.62
			mover.swing = MotionRules.follow(mover.swing, if went > 0.2 * dt then 1 else 0, 7, dt)
			mover.yaw = mover.want
		end
		return
	elseif mover.path and now >= mover.began then
		target = vector(mover.land, mover.path[mover.leg])
	elseif mover.follow then
		local at = you(mover.land)
		local behind: Vector3? = nil
		if at and mover.file then
			local origin = Lands.ALL[mover.land].ORIGIN
			local trod = inFile(mover.follow)
			behind = if trod then trod - Vector3.new(origin[1], 0, origin[2]) else mover.at
		end
		if at then
			local place = behind or at + slot(mover.follow, -heading)
			local far = ((place - mover.at) * Vector3.new(1, 0, 1)).Magnitude
			if far > (if mover.swing > 0.5 then NEAR_FLOCK else FAR_FLOCK) then
				target, near = Vector3.new(place.X, heightOf(mover.land, place.X, place.Z), place.Z), 0.3
				pace *= math.clamp(far / 3, 1, 3.4) -- those left behind trot to catch up
			end
		end
	end
	local moving = false
	if target then
		local flat = (target - mover.at) * (if mover.fly then Vector3.one else Vector3.new(1, 0, 1))
		local far = flat.Magnitude
		local go = math.min(far, pace * dt)
		if far > near then
			moving = true
			local to = mover.at + flat.Unit * go
			local y = to.Y
			if not mover.fly then
				local path = mover.path
				if path and path[mover.leg][3] then -- up a ramp or along a floor
					y = mover.at.Y + (target.Y - mover.at.Y) * (go / far)
				else
					y = heightOf(mover.land, to.X, to.Z)
				end
			end
			mover.at = Vector3.new(to.X, y, to.Z)
			mover.want = math.atan2(flat.X, flat.Z)
			mover.phase += go / strideOf(mover.kind) * math.pi * 0.62
		end
		if mover.path and far - go <= near then
			mover.leg += 1
			if mover.leg > #mover.path then
				if mover.loop then
					mover.leg = 1
				else
					mover.path = nil
					if mover.turn then
						mover.want = math.atan2(mover.turn[1] - mover.at.X, mover.turn[2] - mover.at.Z)
					end
					if mover.gone then
						mover.model:Destroy()
						movers[mover.id] = nil
					end
				end
			end
		end
	end
	mover.swing = MotionRules.follow(mover.swing, if moving then 1 else 0, 7, dt)
	local turn = (mover.want - mover.yaw + math.pi) % (math.pi * 2) - math.pi
	mover.yaw += turn * (1 - math.exp(-6 * dt))
	local down = if mover.graze and not moving then MotionRules.ease(math.sin(now * 0.35 + mover.seed * 2.1) * 2 + 0.6) else 0
	mover.head = MotionRules.follow(mover.head, down, 2.5, dt)
end

-- What is being said near you, drawn on the screen above the speaker.
local gui = Instance.new("ScreenGui")
gui.Name = "Voices"
gui.ResetOnSpawn = false
gui.DisplayOrder = 3
gui.Parent = player:WaitForChild("PlayerGui")
local bubbles: { TextLabel } = {}
for i = 1, 3 do
	local label = Instance.new("TextLabel")
	label.Name = "Voice" .. i
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Size = UDim2.fromOffset(0, 0)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 16
	label.TextWrapped = true
	label.TextColor3 = Ui.color("outline")
	label.Visible = false
	Ui.style(label, 6)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(250, 200)
	limit.Parent = label
	label.Parent = gui
	bubbles[i] = label
end
local function voices(now: number)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local near: { { mover: Mover, far: number } } = {}
	if root then
		for _, mover in movers do
			if mover.says then
				local far = (world(mover) - root.Position).Magnitude
				if far < HEAR and not Troupe.still then
					table.insert(near, { mover = mover, far = far })
				end
			end
		end
		table.sort(near, function(a, b)
			return a.far < b.far
		end)
	end
	local camera = workspace.CurrentCamera
	for i, label in bubbles do
		local one = near[i]
		local shown = false
		if one then
			local mover = one.mover
			local says = mover.says :: { any }
			-- Each speaks for a while, then is quiet, not all at once.
			local beat = (now + mover.seed * 2.3) % 7
			local line = says[math.floor((now + mover.seed * 2.3) / 7) % #says + 1]
			local tall = 1.95 * ((Folk.WHO[mover.kind] or {} :: any).scale or 1)
			local point, seen = camera:WorldToViewportPoint(world(mover) + Vector3.new(0, tall * S, 0))
			if seen and (beat < 5 or i == 1) then
				label.Text = if Troupe.confused and mover.tongue ~= 0 then Babel.say(line.text, mover.tongue or mover.seed) else line.text
				label.Position = UDim2.fromOffset(point.X, point.Y - 60)
				shown = true
			end
		end
		label.Visible = shown
	end
end

local BOW = 2.4 -- seconds for one bow to the ground
local parts: { BasePart }, frames: { CFrame } = {}, {}
local turn = 0
local function draw(mover: Mover, now: number)
	local kind = Animals.KINDS[mover.kind]
	local lean = CFrame.identity
	local bowing = mover.bowing
	if bowing then
		local t = (now - bowing.from) / BOW
		if t >= bowing.times then
			mover.bowing = nil
		elseif t > 0 then
			lean = CFrame.Angles(1.05 * math.sin(t % 1 * math.pi) ^ 2, 0, 0)
		end
	end
	local who = Folk.WHO[mover.kind]
	if who and who.limp then
		lean *= CFrame.Angles(0, 0, 0.13 * mover.swing * math.max(0, math.sin(mover.phase)))
	end
	if mover.lies ~= mover.lie then
		local part = math.min(1, (now - mover.drawn) * 2.2)
		mover.lies = if math.abs(mover.lie - mover.lies) < 0.01 then mover.lie else mover.lies + (mover.lie - mover.lies) * part
	end
	mover.drawn = now
	if mover.lies ~= 0 then -- turned about the feet, and lifted by half their thickness
		lean = CFrame.new(0, 0.17 * S * math.abs(mover.lies), 0) * CFrame.Angles(1.5 * mover.lies, 0, 0)
	end
	Creature.frames(mover.creature, CFrame.new(world(mover)) * CFrame.Angles(0, mover.yaw, 0) * lean, {
		stride = mover.phase,
		swing = mover.swing * (if kind then 1 else 0.85),
		graze = mover.head * (if kind then kind.graze else 0),
		flap = if mover.fly and mover.swing > 0.05 then 0.15 + 0.65 * math.sin(now * 13 + mover.seed) else 0,
		breathAt = now + mover.seed,
	}, parts, frames)
end
-- Whoever the player's eye is inside of is not drawn, so that nobody who stands
-- close can fill the screen.
local inside: { [Mover]: boolean } = {}
local function stepAside(mover: Mover, to: Vector3)
	local room = (if Animals.KINDS[mover.kind] then 0.4 * Animals.KINDS[mover.kind].long + 0.2 else 0.7) * S
	local hide = to.X * to.X + to.Z * to.Z < room * room and to.Y < 0.3 * S and to.Y > -2.2 * S
	if hide ~= (inside[mover] == true) then
		inside[mover] = if hide then true else nil
		for _, part in mover.model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if hide then 1 else 0
			end
		end
	end
end
local function frame(dt: number)
	local now = os.clock()
	turn += 1
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local v = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		if v.Magnitude > 2 then
			heading = heading:Lerp(v.Unit, 1 - math.exp(-2.5 * dt))
			heading = if heading.Magnitude > 0.1 then heading.Unit else v.Unit
		end
	end
	if root then
		tread(root.Position / S * Vector3.new(1, 0, 1))
	end
	table.clear(parts)
	table.clear(frames)
	local camera = workspace.CurrentCamera.CFrame
	local eye, ahead = camera.Position, camera.LookVector
	for _, mover in movers do
		if not Troupe.still then
			step(mover, now, dt)
		end
		if movers[mover.id] then
			local to = world(mover) - eye
			local far = to.Magnitude
			if far < 5 * S or inside[mover] then
				stepAside(mover, to)
			end
			-- Those standing still only breathe, so they take turns. So do those far
			-- off, where nobody can tell, and those behind you, who still cast shadows.
			local every = if far > 14 * S and to:Dot(ahead) < 0 then 12
				elseif mover.swing <= 0.02 and not mover.fly and not mover.bowing and mover.lies == mover.lie then 5
				elseif far > 45 * S then 3
				elseif far > 22 * S then 2
				else 1
			if far < SEEN and (turn + math.floor(mover.seed)) % every == 0 then
				Creature.distance(mover.creature, far)
				draw(mover, now)
			end
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	if turn % 2 == 0 then
		voices(now)
	end
end

local function onStage(): Model
	local now = folder
	if not now then
		now = Instance.new("Model")
		now.Name = "StoryTroupe"
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = Ui.color("outline")
		outline.OutlineTransparency = 0.25
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = now
		now.Parent = workspace
		folder = now
		drawing = RunService.PreRender:Connect(frame)
	end
	return now :: Model
end

function Troupe.walks(one: any): boolean
	return type(one) == "table" and (Folk.WHO[one.who] ~= nil or (one.land ~= nil and Animals.KINDS[one.who] ~= nil))
end
local count = 0
local function idOf(one: any): string
	return one.id or (one.who .. "@" .. one.at[1] .. "," .. one.at[2])
end

-- Someone new, or someone already here told what to do now.
function Troupe.bring(one: any)
	local id = idOf(one)
	local land = one.land or "eden"
	local mover = movers[id]
	if mover and (mover.land ~= land or mover.kind ~= one.who) then -- another place, or grown, or unloaded
		mover.model:Destroy()
		movers[id] = nil
		mover = nil :: any
	end
	if not mover then
		count += 1
		local model = source:WaitForChild(one.who):Clone() :: Model
		if one.scale then -- a lamb or a calf; every model is drawn at 0, 0
			model.WorldPivot = CFrame.new()
			model:ScaleTo(one.scale)
			for _, part in model:GetChildren() do
				local pivot = part:GetAttribute("Pivot")
				if pivot then
					part:SetAttribute("Pivot", pivot * one.scale)
				end
			end
		end
		local creature = Creature.new(CFrame.new())
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				Creature.track(creature, part)
			end
		end
		mover = {
			id = id, kind = one.who, scale = one.scale, land = land, creature = creature, model = model, at = vector(land, one.at), yaw = 0, want = 0,
			path = nil, file = false, leg = 1, began = 0, loop = false, gone = false, pace = 1, follow = nil, graze = false, fly = false,
			phase = count * 1.3, swing = 0, head = 0, seed = count * 1.7, says = nil, tongue = nil, lie = one.lies or 0, lies = one.lies or 0, drawn = os.clock(),
		} :: Mover
		movers[id] = mover
		if one.face then
			mover.yaw = math.atan2(one.face[1] - one.at[1], one.face[2] - one.at[2])
		else
			mover.yaw = count * 2.4
		end
		mover.want = mover.yaw
		table.clear(parts)
		table.clear(frames)
		draw(mover, os.clock()) -- in its place before anyone sees it
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		local stage = onStage()
		local kind = Animals.KINDS[one.who]
		model.Parent = if kind and kind.light then workspace else stage -- light has no dark outline
	end
	mover.lie = one.lies or 0
	mover.graze = one.graze == true
	mover.fly = one.fly == true
	mover.follow = one.follow
	mover.file = one.file == true
	mover.says, mover.tongue = one.says, one.tongue
	mover.pace = one.pace or (if Animals.KINDS[one.who] then 1.3 else Folk.PACE)
	mover.path = nil
	if one.path then
		Troupe.go({ id = id, path = one.path, loop = one.loop, gone = one.gone, wait = one.wait, pace = one.pace, face = one.face })
	end
end

-- Sends those whose id is given, or begins with it, along a path. A group goes
-- in single file, each a little after the one before.
function Troupe.go(view: any)
	local group = {}
	for id, mover in movers do
		if id == view.id or (view.group and string.sub(id, 1, #view.id) == view.id) then
			table.insert(group, mover)
		end
	end
	table.sort(group, function(a, b)
		return a.id < b.id
	end)
	for i, mover in group do
		mover.path, mover.leg = view.path, 1
		mover.began = os.clock() + (view.wait or 0) + (i - 1) * (view.apart or 0.9)
		mover.loop, mover.gone = view.loop == true, view.gone == true
		mover.follow, mover.turn = nil, view.face
		mover.pace = view.pace or mover.pace
		if view.fly ~= nil then
			mover.fly = view.fly
		end
	end
end

-- Draws someone anew where they stand.
function Troupe.change(id: string, who: string)
	local mover = movers[id]
	if not mover then
		return
	end
	local one = { id = id, who = who, scale = mover.scale, land = mover.land, at = { mover.at.X, mover.at.Z, mover.at.Y }, follow = mover.follow, file = mover.file, graze = mover.graze, says = mover.says, pace = mover.pace, lies = if mover.lie ~= 0 then mover.lie else nil }
	local yaw = mover.yaw
	mover.model:Destroy()
	movers[id] = nil
	Troupe.bring(one)
	local now = movers[id]
	now.yaw, now.want = yaw, yaw
	now.path, now.leg, now.began, now.loop, now.gone, now.turn = mover.path, mover.leg, mover.began, mover.loop, mover.gone, mover.turn -- still on the way
end

-- Joins the flock behind the player; with "group", all whose id begins so.
function Troupe.follow(id: string, group: boolean?)
	if group then
		local ids = {}
		for other, mover in movers do
			if string.sub(other, 1, #id) == id and not mover.follow then
				table.insert(ids, other)
			end
		end
		table.sort(ids)
		for _, other in ids do
			Troupe.follow(other)
		end
		return
	end
	local last = 0
	for _, mover in movers do
		last = math.max(last, mover.follow or 0)
	end
	local mover = movers[id]
	if mover then
		mover.path, mover.follow, mover.pace = nil, last + 1, 1.6
	end
end

-- Everyone following stops, each in a place round a point.
function Troupe.settle(at: At, room: number)
	local list = {}
	for _, mover in movers do
		if mover.follow then
			table.insert(list, mover)
		end
	end
	for i, mover in list do
		local a, out = i * 2.4, room * math.sqrt(i / #list)
		mover.path, mover.leg, mover.began = { { at[1], at[2] }, { at[1] + math.cos(a) * out, at[2] + math.sin(a) * out } }, 1, os.clock() + i * 0.15
		mover.follow, mover.loop, mover.gone = nil, false, false
		mover.graze = true
	end
end

-- One, or all whose id begins so, bows to the ground, so many times.
function Troupe.bow(id: string, times: number)
	for other, mover in movers do
		if string.sub(other, 1, #id) == id then
			mover.bowing = { from = os.clock(), times = times }
		end
	end
end

-- One, or all whose id begins so, falls on the face (1), on the back (-1), or
-- gets up again (0).
function Troupe.fall(id: string, way: number)
	for other, mover in movers do
		if string.sub(other, 1, #id) == id then
			mover.lie = way
		end
	end
end

-- Someone takes the other end of what the player carries, or lets it go. Gives
-- back where their hands are, in studs, while they hold it.
function Troupe.bear(on: boolean)
	local mover = movers.bearer
	if mover and on and Folk.WHO[mover.kind .. "Bear"] then
		Troupe.change("bearer", mover.kind .. "Bear")
		mover = movers.bearer
	end
	if mover then
		mover.bears = on
		mover.path, mover.follow = nil, nil
	end
end
function Troupe.hands(): Vector3?
	local mover = movers.bearer
	return if mover and mover.bears then world(mover) + Vector3.yAxis * 1.36 * S else nil
end

-- Everyone turns to look at a point, as when something is heard.
function Troupe.face(at: At)
	for _, mover in movers do
		if Folk.WHO[mover.kind] and not mover.path then
			mover.want = math.atan2(at[1] - mover.at.X, at[2] - mover.at.Z)
		end
	end
end

-- Who is here for a scene: those named stay or come, and the rest go. After a
-- dark screen time has passed, so all begin at their own places.
function Troupe.set(list: { any }, afresh: boolean?)
	local wanted = {}
	for _, one in list do
		if Troupe.walks(one) then
			wanted[idOf(one)] = true
		end
	end
	for id, mover in movers do
		if afresh or not wanted[id] then
			mover.model:Destroy()
			movers[id] = nil
		end
	end
	for _, one in list do
		if Troupe.walks(one) then
			Troupe.bring(one)
		end
	end
end

-- Where someone is, for the eyes to follow.
function Troupe.where(id: string): Vector3?
	local mover = movers[id]
	return if mover then world(mover) + Vector3.new(0, 1.2 * S, 0) else nil
end

function Troupe.clear()
	for _, mover in movers do
		mover.model:Destroy()
	end
	table.clear(movers)
	Troupe.confused, Troupe.still = false, false
	if drawing then
		drawing:Disconnect()
		drawing = nil
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, label in bubbles do
		label.Visible = false
	end
end

return Troupe
