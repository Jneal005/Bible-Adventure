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
local Creature = require(script.Parent:WaitForChild("Creature"))

local S = Layout.STUDS_PER_METRE
local SEEN = 70 * S -- farther than this nothing needs to move
local NOTICE = 7 * S

local creatures: { Creature.Creature } = {}
for i in Animals.HERD do
	local x, y, z = Animals.root(i)
	creatures[i] = Creature.new(CFrame.new(Vector3.new(x, y, z) * S))
end

local function track(part: Instance)
	local creature = creatures[part:GetAttribute("Animal")]
	if creature and part:IsA("BasePart") then
		Creature.track(creature, part)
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
		Creature.drop(creature, part :: any)
	end
end)

local turn = 0
local parts: { BasePart }, frames: { CFrame } = {}, {}
local function move(i: number, creature: Creature.Creature, t: number, dt: number, you: Vector3?)
	local pose = Animals.pose(i, t)
	local kind = Animals.KINDS[Animals.HERD[i].kind]
	local root = CFrame.new(Vector3.new(Eden.ORIGIN[1] + pose.x, pose.y, Eden.ORIGIN[2] + pose.z) * S) * CFrame.Angles(0, pose.yaw, 0)
	local flying = Animals.HERD[i].middle ~= nil
	local far = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
	Creature.distance(creature, far)

	local want = 0
	local uneasy = Players.LocalPlayer:GetAttribute("Gust") ~= nil -- after GEN 3:7 they no longer turn to you
	if you and not uneasy and creature.neck and (you - root.Position).Magnitude < NOTICE and pose.graze < 0.3 then
		local to = root:PointToObjectSpace(you) - creature.neck
		local angle = math.atan2(to.X, to.Z)
		if math.abs(angle) < 2 then
			want = math.clamp(angle, -0.8, 0.8)
		end
	end
	creature.look = Rules.follow(creature.look, want, 3, dt)

	Creature.frames(creature, root, {
		stride = pose.stride,
		swing = pose.swing,
		graze = pose.graze * kind.graze,
		flap = if flying then 0.12 + 0.5 * math.sin(pose.stride * 2) * pose.swing else 0,
		breathAt = t + i * 1.3,
	}, parts, frames)
end

RunService.PreRender:Connect(function(dt)
	local camera = workspace.CurrentCamera.CFrame
	local eye, ahead = camera.Position, camera.LookVector
	turn += 1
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
		local to = Vector3.new(x, eye.Y, z) - eye
		local far = to.Magnitude
		-- Far off, and behind you, they need not move on every frame.
		local every = if Animals.HERD[i].middle then 1
			elseif far > 20 * S and to:Dot(ahead) < 0 then 12
			elseif far > 45 * S then 3
			elseif far > 25 * S then 2
			else 1
		if (Animals.HERD[i].middle or far < SEEN) and (turn + i) % every == 0 then
			move(i, creature, t, dt, if head then head.Position else nil)
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
