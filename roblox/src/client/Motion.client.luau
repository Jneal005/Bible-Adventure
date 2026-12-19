--!strict
-- Brings the world to life on each player's own screen: villagers breathe,
-- blink, look at you and wave; leaves and grass move in the breeze.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local StyleSample = require(Shared:WaitForChild("StyleSample"))
local Person = require(Shared:WaitForChild("Person"))
local Rules = require(Shared:WaitForChild("MotionRules"))

local S = Layout.STUDS_PER_METRE
local SEEN = 30 * S -- farther than this nothing needs to move
local CLOSE = 14 * S
local GREET = 6 * S
local AGAIN = 12 * S -- walk this far away and you will be greeted again

local function point(at: { number }): Vector3
	return Vector3.new(at[1], at[2], at[3]) * S
end
local NECK, ELBOW = point(Person.NECK), point(Person.ELBOW)

-- Turns something around a point.
local function around(at: Vector3, turn: CFrame): CFrame
	return CFrame.new(at) * turn * CFrame.new(-at)
end

-- Each villager, with their parts placed from their feet ("root").
type Moving = { part: BasePart, base: CFrame, kind: string }
type Villager = { root: CFrame, parts: { Moving }, yaw: number, nod: number, greetedAt: number, away: boolean }
local villagers: { Villager } = {}
for i, who in StyleSample.PEOPLE do
	local root = CFrame.new(who.at[1] * S, 0, who.at[2] * S) * CFrame.Angles(0, if who.turned then math.pi else 0, 0)
	villagers[i] = { root = root, parts = {}, yaw = 0, nod = 0, greetedAt = -100, away = true }
end

-- Leaves and grass that share a point move together, so each point is worked
-- out once. Leaves and bodies take turns between frames; a waving arm, which
-- moves fastest, gets every frame. The breeze is slow: it looks the same.
type Clump = { kind: string, pivot: Vector3, parts: { BasePart }, bases: { CFrame } }
local clumps: { [string]: Clump } = {}
local order: { Clump } = {}

local function track(part: Instance)
	local kind = part:GetAttribute("Move")
	if not kind or not part:IsA("BasePart") or part:GetAttribute("Animal") then
		return
	end
	local villager = villagers[part:GetAttribute("Person")]
	if villager then
		table.insert(villager.parts, { part = part, base = villager.root:ToObjectSpace(part.CFrame), kind = kind })
		return
	end
	local pivot = part:GetAttribute("Pivot") or part.Position
	local name = tostring(pivot)
	if not clumps[name] then
		clumps[name] = { kind = kind, pivot = pivot, parts = {}, bases = {} }
		table.insert(order, clumps[name])
	end
	table.insert(clumps[name].parts, part)
	table.insert(clumps[name].bases, part.CFrame)
end
for _, place in { "TestArea", "Eden" } do
	task.spawn(function()
		local area = workspace:WaitForChild(place, 120) :: Instance -- the garden takes a few seconds to build
		for _, part in area:GetDescendants() do
			track(part)
		end
		area.DescendantAdded:Connect(track)
	end)
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local function place(part: BasePart, frame: CFrame)
	table.insert(parts, part)
	table.insert(frames, frame)
end

local function animate(v: Villager, t: number, dt: number, head: BasePart?, bodyTurn: boolean)
	local wantYaw, wantNod = 0, 0
	if head then
		local to = v.root:PointToObjectSpace(head.Position) - NECK
		local distance = to.Magnitude
		if distance < GREET then
			if v.away then
				v.away, v.greetedAt = false, t
			end
		elseif distance > AGAIN then
			v.away = true
		end
		if distance < AGAIN then
			local angle = math.atan2(to.X, to.Z)
			if math.abs(angle) < 1.9 then -- no looking behind him
				wantYaw = math.clamp(angle, -0.9, 0.9)
				wantNod = math.clamp(-to.Y / math.max(distance, 1), -0.25, 0.25)
			end
		end
	end
	v.yaw = Rules.follow(v.yaw, wantYaw, 4, dt)
	v.nod = Rules.follow(v.nod, wantNod, 4, dt)

	local rise = v.root * CFrame.new(0, Rules.breath(t) * S, 0)
	local look = rise * around(NECK, CFrame.Angles(0, v.yaw, 0) * CFrame.Angles(v.nod, 0, 0))
	local down, side = Rules.wave(t - v.greetedAt)
	local arm = rise * around(ELBOW, CFrame.Angles(0, 0, side) * CFrame.Angles(down, 0, 0))
	local shut = look * CFrame.new(0, 0, if Rules.blinking(t) then -0.06 * S else 0)
	for _, m in v.parts do
		if bodyTurn or m.kind == "forearm" then
			local frame = if m.kind == "chest" then rise elseif m.kind == "head" then look elseif m.kind == "eye" then shut else arm
			place(m.part, frame * m.base)
		end
	end
end

local turn = 0
RunService.RenderStepped:Connect(function(dt)
	local camera = workspace.CurrentCamera.CFrame
	local eye, ahead = camera.Position, camera.LookVector
	local t = os.clock()
	local character = Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	turn = (turn + 1) % 12
	local bodyTurn = turn % 2 == 0
	local gust = Players.LocalPlayer:GetAttribute("Gust") or 1 -- a stronger wind in some scenes (Mood)
	table.clear(parts)
	table.clear(frames)

	for i, v in villagers do
		if (v.root.Position - eye).Magnitude < SEEN then
			animate(v, t + i * 2.7, dt, head, bodyTurn) -- never in step with each other
		end
	end
	if not bodyTurn then
		for i, clump in order do
			-- Near ones move often, those farther off more seldom, and those behind
			-- you stand still: this is the most work of any scene in the garden.
			local to = clump.pivot - eye
			local far = to.Magnitude
			if far < SEEN and (i + turn // 2) % (if far < CLOSE then 2 else 6) == 0 and (far < 4 * S or to:Dot(ahead) > 0) then
				local push = gust * Rules.breeze(t, clump.pivot.X / S, clump.pivot.Z / S)
				local frame = if clump.kind == "grass"
					then around(clump.pivot, CFrame.Angles(0.06 * push, 0, 0.14 * push))
					else CFrame.new(0.035 * push * S, 0.014 * push * S, 0.02 * push * S)
				for k, part in clump.parts do
					place(part, frame * clump.bases[k])
				end
			end
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
