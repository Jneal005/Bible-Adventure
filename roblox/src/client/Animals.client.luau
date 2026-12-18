--!strict
-- Moves the garden's animals on each player's own screen. Where they are comes
-- from the server's clock, so everyone sees the same; only the turn of a head
-- toward you is your own.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Animals"))
local Eden = require(Shared:WaitForChild("Eden"))
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))

local S = Layout.STUDS_PER_METRE
local SEEN = 70 * S -- farther than this nothing needs to move
local NOTICE = 7 * S

type Moving = { base: CFrame, pivot: Vector3, kind: string }
type Creature = { root: CFrame, parts: { [BasePart]: Moving }, neck: Vector3?, look: number }
local creatures: { Creature } = {}
for i in Animals.HERD do
	local x, y, z = Animals.root(i)
	creatures[i] = { root = CFrame.new(Vector3.new(x, y, z) * S), parts = {}, look = 0 }
end

local function track(part: Instance)
	local creature = creatures[part:GetAttribute("Animal")]
	if creature and part:IsA("BasePart") then
		local pivot = creature.root:PointToObjectSpace(part:GetAttribute("Pivot"))
		local kind = part:GetAttribute("Move")
		creature.parts[part] = { base = creature.root:ToObjectSpace(part.CFrame), pivot = pivot, kind = kind }
		if kind == "head" then
			creature.neck = pivot
		end
	end
end
local area = workspace:WaitForChild("Eden", 120) :: Instance
for _, part in area:GetDescendants() do
	track(part)
end
area.DescendantAdded:Connect(track)
area.DescendantRemoving:Connect(function(part)
	local creature = creatures[part:GetAttribute("Animal")]
	if creature then
		creature.parts[part :: any] = nil
	end
end)

local function around(at: Vector3, turn: CFrame): CFrame
	return CFrame.new(at) * turn * CFrame.new(-at)
end

local parts: { BasePart }, frames: { CFrame } = {}, {}
local function move(i: number, creature: Creature, t: number, dt: number, you: Vector3?)
	local pose = Animals.pose(i, t)
	local kind = Animals.KINDS[Animals.HERD[i].kind]
	local root = CFrame.new(Vector3.new(Eden.ORIGIN[1] + pose.x, pose.y, Eden.ORIGIN[2] + pose.z) * S) * CFrame.Angles(0, pose.yaw, 0)
	local flying = Animals.HERD[i].middle ~= nil

	local want = 0
	if you and creature.neck and (you - root.Position).Magnitude < NOTICE and pose.graze < 0.3 then
		local to = root:PointToObjectSpace(you) - creature.neck
		local angle = math.atan2(to.X, to.Z)
		if math.abs(angle) < 2 then
			want = math.clamp(angle, -0.8, 0.8)
		end
	end
	creature.look = Rules.follow(creature.look, want, 3, dt)

	local step = 0.42 * math.sin(pose.stride) * pose.swing
	local breath = CFrame.new(0, Rules.breath(t + i * 1.3) * S, 0)
	local head = CFrame.Angles(0, creature.look, 0) * CFrame.Angles(pose.graze * kind.graze + 0.05 * math.sin(pose.stride * 2) * pose.swing, 0, 0)
	local flap = if flying then 0.12 + 0.5 * math.sin(pose.stride * 2) * pose.swing else 0
	for part, m in creature.parts do
		local frame = breath
		if m.kind == "legA" then
			frame = around(m.pivot, CFrame.Angles(step, 0, 0))
		elseif m.kind == "legB" then
			frame = around(m.pivot, CFrame.Angles(-step, 0, 0))
		elseif m.kind == "head" then
			frame = breath * around(m.pivot, head)
		elseif m.kind == "wingL" then
			frame = breath * around(m.pivot, CFrame.Angles(0, 0, -flap))
		elseif m.kind == "wingR" then
			frame = breath * around(m.pivot, CFrame.Angles(0, 0, flap))
		end
		table.insert(parts, part)
		table.insert(frames, root * frame * m.base)
	end
end

RunService.PreRender:Connect(function(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	if (eye - Vector3.new(Eden.ORIGIN[1], 0, Eden.ORIGIN[2]) * S).Magnitude > 180 * S then
		return -- not in the garden
	end
	local character = Players.LocalPlayer.Character
	local head = character and character:FindFirstChild("Head") :: BasePart?
	local t = workspace:GetServerTimeNow() % 86400
	table.clear(parts)
	table.clear(frames)
	for i, creature in creatures do
		local x, z = (Eden.ORIGIN[1] + Animals.HERD[i].home[1]) * S, (Eden.ORIGIN[2] + Animals.HERD[i].home[2]) * S
		if Animals.HERD[i].middle or (Vector3.new(x, eye.Y, z) - eye).Magnitude < SEEN then
			move(i, creature, t, dt, if head then head.Position else nil)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
