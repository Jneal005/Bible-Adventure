--!strict
-- Brings the style sample to life on each player's own screen: the villager
-- breathes, blinks, looks at you and waves; leaves and grass move in the breeze.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local StyleSample = require(Shared:WaitForChild("StyleSample"))
local Rules = require(Shared:WaitForChild("MotionRules"))

local S = Layout.STUDS_PER_METRE
local SEEN = 45 * S -- farther than this nothing needs to move
local GREET = 6 * S
local AGAIN = 12 * S -- walk this far away and you will be greeted again

type Moving = { part: BasePart, base: CFrame, kind: string }
local person: { Moving } = {}
-- Leaves and grass that share a point move together, so each point is worked
-- out once, and only a quarter of them each frame. The breeze is slow: it looks the same.
type Clump = { kind: string, pivot: Vector3, parts: { BasePart }, bases: { CFrame } }
local clumps: { [string]: Clump } = {}
local order: { Clump } = {}

local function track(part: Instance)
	local kind = part:GetAttribute("Move")
	if kind and part:IsA("BasePart") then
		local pivot = part:GetAttribute("Pivot")
		if pivot then
			local name = tostring(pivot)
			if not clumps[name] then
				clumps[name] = { kind = kind, pivot = pivot, parts = {}, bases = {} }
				table.insert(order, clumps[name])
			end
			table.insert(clumps[name].parts, part)
			table.insert(clumps[name].bases, part.CFrame)
		else
			table.insert(person, { part = part, base = part.CFrame, kind = kind })
		end
	end
end
local area = workspace:WaitForChild("TestArea")
for _, part in area:GetDescendants() do
	track(part)
end
area.DescendantAdded:Connect(track)

local function world(at: { number }): Vector3
	return Vector3.new(at[1], at[2], at[3]) * S
end
local neck, elbow = world(StyleSample.NECK), world(StyleSample.ELBOW)

-- Turns something around a point.
local function around(point: Vector3, turn: CFrame): CFrame
	return CFrame.new(point) * turn * CFrame.new(-point)
end

local yaw, nod = 0, 0
local greetedAt, away = -100, true
local TURNS = 4
local turn = 0

RunService.RenderStepped:Connect(function(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	if (eye - neck).Magnitude > SEEN then
		return
	end
	local t = os.clock()

	local character = Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head")
	local wantYaw, wantNod = 0, 0
	if head and head:IsA("BasePart") then
		local to = head.Position - neck
		local distance = to.Magnitude
		if distance < GREET then
			if away then
				away, greetedAt = false, t
			end
		elseif distance > AGAIN then
			away = true
		end
		if distance < AGAIN then
			local angle = math.atan2(to.X, to.Z)
			if math.abs(angle) < 1.9 then -- no looking behind him
				wantYaw = math.clamp(angle, -0.9, 0.9)
				wantNod = math.clamp(-to.Y / math.max(distance, 1), -0.25, 0.25)
			end
		end
	end
	yaw = Rules.follow(yaw, wantYaw, 4, dt)
	nod = Rules.follow(nod, wantNod, 4, dt)

	local rise = CFrame.new(0, Rules.breath(t) * S, 0)
	local look = rise * around(neck, CFrame.Angles(0, yaw, 0) * CFrame.Angles(nod, 0, 0))
	local down, side = Rules.wave(t - greetedAt)
	local arm = rise * around(elbow, CFrame.Angles(0, 0, side) * CFrame.Angles(down, 0, 0))
	local shut = look * CFrame.new(0, 0, if Rules.blinking(t) then -0.06 * S else 0)

	local parts, frames = {}, {}
	for i, m in person do
		local frame = if m.kind == "chest" then rise elseif m.kind == "head" then look elseif m.kind == "eye" then shut else arm
		parts[i], frames[i] = m.part, frame * m.base
	end
	turn = (turn + 1) % TURNS
	for i, clump in order do
		if i % TURNS == turn then
			local push = Rules.breeze(t, clump.pivot.X / S, clump.pivot.Z / S)
			local frame = if clump.kind == "grass"
				then around(clump.pivot, CFrame.Angles(0.06 * push, 0, 0.14 * push))
				else CFrame.new(0.035 * push * S, 0.014 * push * S, 0.02 * push * S)
			for k, part in clump.parts do
				table.insert(parts, part)
				table.insert(frames, frame * clump.bases[k])
			end
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end)
