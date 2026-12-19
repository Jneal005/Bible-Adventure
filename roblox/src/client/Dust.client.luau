--!strict
-- Soft dust from running feet and landings, on sand only. Each player's screen
-- makes it for everyone close enough to see.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))
local Ui = require(script.Parent:WaitForChild("Ui"))

local S = Layout.STUDS_PER_METRE
local SEEN = 30 * S
local STEP = 1.5 * S -- ground covered between footfalls at a run

local function emitter(foot: BasePart): ParticleEmitter
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "Dust"
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds" -- built into Roblox
	dust.Color = ColorSequence.new(Ui.color("ground"))
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.4, 0.75),
		NumberSequenceKeypoint.new(1, 1),
	})
	dust.Size = NumberSequence.new(0.8, 2.4)
	dust.Lifetime = NumberRange.new(0.45, 0.8)
	dust.Speed = NumberRange.new(1, 3)
	dust.SpreadAngle = Vector2.new(70, 70)
	dust.RotSpeed = NumberRange.new(-40, 40)
	dust.Rotation = NumberRange.new(0, 360)
	dust.Drag = 3
	dust.Enabled = false
	dust.Parent = foot
	return dust
end

type Runner = { covered: number, left: boolean, flying: boolean, fall: number, feet: { [string]: ParticleEmitter } }
local runners: { [Model]: Runner } = setmetatable({}, { __mode = "k" }) :: any

local function puff(character: Model, runner: Runner, name: string, count: number)
	local foot = character:FindFirstChild(name)
	if count == 0 or not foot or not foot:IsA("BasePart") then
		return
	end
	local dust = runner.feet[name] or emitter(foot)
	runner.feet[name] = dust
	dust:Emit(count)
end

RunService.Heartbeat:Connect(function(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character and humanoid and root and root:IsA("BasePart") and (root.Position - eye).Magnitude < SEEN then
			local runner = runners[character]
			if not runner then
				runner = { covered = 0, left = true, flying = false, fall = 0, feet = {} }
				runners[character] = runner
			end
			local velocity = root.AssemblyLinearVelocity
			local floor = humanoid.FloorMaterial
			if floor == Enum.Material.Air then
				runner.flying = true
				runner.fall = math.max(0, -velocity.Y)
			else
				local sand = floor == Enum.Material.Sand
				if runner.flying then
					if sand then
						local each = math.ceil(Rules.landDust(runner.fall / S) / 2)
						puff(character, runner, "LeftFoot", each)
						puff(character, runner, "RightFoot", each)
					end
					runner.flying, runner.fall, runner.covered = false, 0, 0
				end
				local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
				runner.covered += speed * dt
				if runner.covered > STEP then
					runner.covered = 0
					runner.left = not runner.left
					if sand then
						puff(character, runner, if runner.left then "LeftFoot" else "RightFoot", Rules.stepDust(speed / S))
					end
				end
			end
		end
	end
end)
