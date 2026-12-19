--!strict
-- The animals and people a story brings on, on this player's own screen only.
-- They are copied from ReplicatedStorage.Cast (see BuildCast).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Eden = require(Shared:WaitForChild("Eden"))
local Field = require(Shared:WaitForChild("Field"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local MotionRules = require(Shared:WaitForChild("MotionRules"))
local Naming = require(Shared:WaitForChild("Naming"))
local Serpent = require(Shared:WaitForChild("Serpent"))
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
-- People and others who stay in one place; their heads move a little.
type Standing = { model: Model, root: CFrame, neck: Vector3, heads: { { part: BasePart, base: CFrame } } }
local standing: { [string]: Standing } = {}
-- The serpent on its belly, going from one place to another.
local crawl: { links: { { part: BasePart, base: CFrame, n: number } }, from: At, to: At, began: number, seconds: number }? = nil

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

local function ground(at: At, land: string?): Vector3
	if land == "field" then
		return Vector3.new(Field.ORIGIN[1] + at[1], Field.height(at[1], at[2]), Field.ORIGIN[2] + at[2]) * S
	end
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

local function drawCrawl(it: any, now: number)
	local t = ease((now - it.began) / it.seconds)
	local dx, dz = it.to[1] - it.from[1], it.to[2] - it.from[2]
	local long = math.sqrt(dx * dx + dz * dz)
	local ux, uz = dx / long, dz / long
	-- Each link follows the same winding path, a little behind the one before.
	local function on(way: number): Vector3
		local side = 0.2 * math.sin(way * 5)
		return ground({ it.from[1] + ux * way - uz * side, it.from[2] + uz * way + ux * side })
	end
	for _, link in it.links do
		local way = long * t - (link.n - 1) * Serpent.SPACING
		local at, ahead = on(way), on(way + 0.06)
		table.insert(parts, link.part)
		table.insert(frames, CFrame.lookAt(at, ahead) * CFrame.Angles(0, math.pi, 0) * link.base)
	end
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
		for _, one in standing do
			local sway = CFrame.Angles(0.02 * math.sin(now * 0.9), 0.07 * math.sin(now * 0.5), 0)
			local frame = one.root * CFrame.new(one.neck + Vector3.new(0, MotionRules.breath(now) * S, 0)) * sway
			for _, head in one.heads do
				table.insert(parts, head.part)
				table.insert(frames, frame * head.base)
			end
		end
		if crawl then
			drawCrawl(crawl, now)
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

-- Someone in one place, looking toward "face".
local function nameOf(one: any): string
	return one.who .. "@" .. one.at[1] .. "," .. one.at[2]
end
function Cast.bring(one: any)
	local name = nameOf(one)
	if standing[name] then
		return
	end
	local model = source:WaitForChild(one.who):Clone() :: Model
	local root = CFrame.new(ground(one.at, one.land)) * CFrame.Angles(0, yawTo(one.at, one.face), 0)
	local made: Standing = { model = model, root = root, neck = Vector3.zero, heads = {} }
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			if part:GetAttribute("Move") == "head" then
				made.neck = part:GetAttribute("Pivot")
				table.insert(made.heads, { part = part, base = CFrame.new(made.neck):ToObjectSpace(part.CFrame) })
			end
			part.CFrame = root * part.CFrame
		end
	end
	standing[name] = made
	model.Parent = onStage()
	begin()
end

-- Who is here for a scene: those named stay or come, and the rest go.
function Cast.set(list: { any })
	local wanted = {}
	for _, one in list do
		if type(one) == "table" then
			wanted[nameOf(one)] = true
		end
	end
	for name, one in standing do
		if not wanted[name] then
			one.model:Destroy()
			standing[name] = nil
		end
	end
	if not table.find(list, "pairs") then
		for _, actor in actors do
			actor.model:Destroy()
		end
		table.clear(actors)
		current = nil
	end
	if crawl then
		for _, link in crawl.links do
			link.part:Destroy()
		end
		crawl = nil
	end
	for _, one in list do
		if one == "pairs" then
			Cast.pairs()
		else
			Cast.bring(one)
		end
	end
end

-- A hand comes out of the leaves, holding the fruit out (GEN 3:6).
function Cast.offer(at: At, face: At, seconds: number)
	Cast.bring({ who = "WomanHand", at = at, face = face })
	local hand = standing[nameOf({ who = "WomanHand", at = at })]
	local home = {}
	for _, part in hand.model:GetChildren() do
		if part:IsA("BasePart") then
			home[part] = part.CFrame
		end
	end
	local out = hand.root.LookVector -- the data faces +Z, so this points back into the leaves
	local began = os.clock()
	while os.clock() - began < seconds and hand.model.Parent do
		local back = out * 0.75 * S * (1 - ease((os.clock() - began) / seconds))
		for part, frame in home do
			part.CFrame = frame + back
		end
		RunService.PreRender:Wait()
	end
end

-- The serpent leaves the bush and goes on its belly (GEN 3:14).
function Cast.belly(from: At, to: At, seconds: number)
	local bush = standing[nameOf({ who = "SerpentBush", at = from })]
	if bush then -- its head goes down into the leaves
		for _, head in bush.heads do
			head.part:Destroy()
		end
		table.clear(bush.heads)
	end
	local model = source:WaitForChild("SerpentBelly"):Clone() :: Model
	local links = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local n = tonumber(string.match(part:GetAttribute("Move") or "", "%d+")) or 1
			table.insert(links, { part = part, base = CFrame.new(0, 0, (n - 1) * Serpent.SPACING * S) * part.CFrame, n = n })
		end
	end
	crawl = { links = links, from = from, to = to, began = os.clock(), seconds = seconds }
	model.Parent = onStage()
	begin()
end

function Cast.clear()
	if drawing then
		drawing:Disconnect()
		drawing = nil
	end
	table.clear(actors)
	table.clear(standing)
	crawl, current = nil, nil
	if stage then
		stage:Destroy()
		stage = nil
	end
end

-- Where to look to see animal i in front of you.
function Cast.lookAt(i: number): Vector3
	local tall = math.clamp(Animals.KINDS[Naming.CREATURES[i].kind].long * 0.55, 0.75, 1.2)
	return ground(Naming.front(i)) + Vector3.new(0, tall * S, 0)
end

function Cast.point(at: At, high: number, land: string?): Vector3
	return ground(at, land) + Vector3.new(0, high * S, 0)
end

return Cast
