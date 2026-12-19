--!strict
-- The animals and people a story brings on, on this player's own screen only.
-- They are copied from ReplicatedStorage.Cast (see BuildCast).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Eden = require(Shared:WaitForChild("Eden"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local Naming = require(Shared:WaitForChild("Naming"))
local Woman = require(Shared:WaitForChild("Woman"))
local Creature = require(script.Parent:WaitForChild("Creature"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local PACE = 2.4 -- metres a second, unhurried
local source = ReplicatedStorage:WaitForChild("Cast", 120) :: Instance

type At = { number }
type Actor = {
	creature: Creature.Creature,
	model: Model,
	kind: string,
	seed: number,
	at: At,
	yaw: number,
	walk: { from: At, to: At, yaw: number, after: number, began: number, seconds: number }?,
}

local Cast = {}

local stage: Model? = nil -- everything on show, under one outline
local actors: { Actor } = {}
local woman: { part: BasePart, base: CFrame }? = nil
local heads: { { part: BasePart, base: CFrame } } = {}

local function onStage(): Model
	local now = stage
	if not now then
		now = Instance.new("Model")
		now.Name = "StoryCast"
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 1
		outline.OutlineColor = Ui.color("outline")
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = now
		now.Parent = workspace
		stage = now
	end
	return now :: Model
end

local function ground(at: At): Vector3
	return Vector3.new(Eden.ORIGIN[1] + at[1], Eden.height(at[1], at[2]), Eden.ORIGIN[2] + at[2]) * S
end
local function yawTo(from: At, to: At): number
	return math.atan2(to[1] - from[1], to[2] - from[2])
end
local function ease(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local function draw(actor: Actor, now: number)
	local kind = Animals.KINDS[actor.kind]
	local stride, swing = 0, 0
	local walk = actor.walk
	if walk then
		local past = now - walk.began
		local t = math.clamp(past / walk.seconds, 0, 1)
		local away = yawTo(walk.from, walk.to)
		actor.at = { walk.from[1] + (walk.to[1] - walk.from[1]) * t, walk.from[2] + (walk.to[2] - walk.from[2]) * t }
		-- Turn into the walk, and at the end toward where it should look.
		local function turn(a: number, b: number, x: number): number
			return a + ((b - a + math.pi) % (math.pi * 2) - math.pi) * ease(x)
		end
		actor.yaw = if past < walk.seconds then turn(walk.yaw, away, past / 0.6) else turn(away, walk.after, (past - walk.seconds) / 0.7)
		stride = past * PACE / math.max(kind.stride, 0.2) * math.pi * 0.6
		swing = if past < walk.seconds then 1 else 0.3 * (1 - ease((past - walk.seconds) / 0.7))
		if past > walk.seconds + 0.7 then
			actor.walk = nil
			actor.yaw = walk.after
			swing = 0
		end
	end
	Creature.frames(actor.creature, CFrame.new(ground(actor.at)) * CFrame.Angles(0, actor.yaw, 0), { stride = stride, swing = swing, graze = 0.1, flap = 0, breathAt = now + actor.seed }, parts, frames)
end

local drawing: RBXScriptConnection? = nil
local function begin()
	if drawing then
		return
	end
	drawing = RunService.PreRender:Connect(function()
		local now = os.clock()
		table.clear(parts)
		table.clear(frames)
		for i, actor in actors do
			-- Those standing still only breathe, so they can take turns.
			if actor.walk or i % 8 == math.floor(now * 30) % 8 then
				draw(actor, now)
			end
		end
		if woman then
			local sway = CFrame.Angles(0.02 * math.sin(now * 0.9), 0.06 * math.sin(now * 0.5), 0)
			local neck = CFrame.new(ground(Woman.AT) + Vector3.new(0, Woman.NECK[2] * S + MotionRules.breath(now) * S, 0)) * sway
			for _, head in heads do
				table.insert(parts, head.part)
				table.insert(frames, neck * head.base)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

local function bring(i: number, at: At, yaw: number): Actor
	local kind = Naming.CREATURES[i].kind
	local model = source:WaitForChild(kind):Clone() :: Model
	local creature = Creature.new(CFrame.new())
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			Creature.track(creature, part)
		end
	end
	local actor: Actor = { creature = creature, model = model, kind = kind, seed = #actors * 1.7, at = at, yaw = yaw }
	table.insert(actors, actor)
	table.clear(parts)
	table.clear(frames)
	draw(actor, os.clock()) -- in its place before anyone sees it
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	model.Parent = onStage()
	begin()
	return actor
end

-- Sends an animal somewhere; "face" is what it looks at when it is there.
local function send(actor: Actor, to: At, face: At)
	local dx, dz = to[1] - actor.at[1], to[2] - actor.at[2]
	local seconds = math.max(0.1, math.sqrt(dx * dx + dz * dz) / PACE)
	actor.walk = { from = actor.at, to = to, yaw = actor.yaw, after = yawTo(to, face), began = os.clock(), seconds = seconds }
end

local function places(i: number): (At, At)
	local home = Naming.home(i)
	local apart = 0.35 + Animals.KINDS[Naming.CREATURES[i].kind].long * 0.3
	return { home[1] - apart, home[2] }, { home[1] + apart, home[2] }
end

-- Animal i walks up to be looked at. Returns how long that takes.
local current: Actor? = nil
function Cast.come(i: number): number
	local from, front = Naming.from(i), Naming.front(i)
	local actor = bring(i, from, yawTo(from, front))
	send(actor, front, Naming.STAND)
	current = actor
	return (actor.walk :: any).seconds + 0.5
end

-- Named: it goes to its place, and its mate comes to it there.
function Cast.settle(i: number)
	local one, two = places(i)
	local from = Naming.from(i)
	if current then
		send(current, one, Naming.STAND)
		current = nil
	end
	local mate = bring(i, from, yawTo(from, two))
	send(mate, two, Naming.STAND)
end

-- Every kind in its place with its mate, at once.
function Cast.pairs()
	if #actors >= #Naming.CREATURES * 2 then
		return
	end
	for i in Naming.CREATURES do
		local one, two = places(i)
		bring(i, one, yawTo(one, Naming.STAND))
		bring(i, two, yawTo(two, Naming.STAND))
	end
end

function Cast.woman()
	if woman then
		return
	end
	local model = source:WaitForChild("Woman"):Clone() :: Model
	local at = CFrame.new(ground(Woman.AT))
	local neck = CFrame.new(0, Woman.NECK[2] * S, 0)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			if part:GetAttribute("Move") == "head" then
				table.insert(heads, { part = part, base = neck:ToObjectSpace(part.CFrame) })
			end
			part.CFrame = at * part.CFrame
		end
	end
	woman = heads[1]
	model.Parent = onStage()
	begin()
end

function Cast.clear()
	if drawing then
		drawing:Disconnect()
		drawing = nil
	end
	table.clear(actors)
	table.clear(heads)
	woman, current = nil, nil
	if stage then
		stage:Destroy()
		stage = nil
	end
end

-- Where to look to see animal i in front of you.
function Cast.lookAt(i: number): Vector3
	local tall = math.clamp(Animals.KINDS[Naming.CREATURES[i].kind].long * 0.55, 0.15, 1.2)
	return ground(Naming.front(i)) + Vector3.new(0, tall * S, 0)
end

return Cast
