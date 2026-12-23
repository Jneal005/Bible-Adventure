--!strict
-- Rain and a trembling floor, on this player's screen only. The rain falls
-- round the eyes, wherever they are.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local S = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TestAreaLayout")).STUDS_PER_METRE

local Lands = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Lands"))

local Weather = {}

local RATES = { rain = 260, heavy = 620, window = 420 } :: { [string]: number }
local FIXED = { window = { land = "hold", at = { 0, 26, 17 } } } :: { [string]: any } -- it falls only there

local cloud = Instance.new("Part")
cloud.Name = "Rain"
cloud.Anchored, cloud.CanCollide, cloud.CanQuery, cloud.CanTouch = true, false, false, false
cloud.Transparency = 1
cloud.Size = Vector3.new(26, 0.2, 26) * S
local drops = Instance.new("ParticleEmitter")
drops.EmissionDirection = Enum.NormalId.Bottom
drops.Speed = NumberRange.new(60, 75)
drops.Lifetime = NumberRange.new(0.75, 0.95)
drops.Orientation = Enum.ParticleOrientation.VelocityParallel
drops.Size = NumberSequence.new(0.5)
drops.Squash = NumberSequence.new(2.6) -- long and thin
drops.Transparency = NumberSequence.new(0.45)
drops.Color = ColorSequence.new(Color3.fromRGB(196, 214, 226))
drops.Rate = 0
drops.Parent = cloud

local following: RBXScriptConnection? = nil
local fixed: Vector3? = nil
function Weather.set(name: string?)
	local rate = if name then RATES[name] else 0
	drops.Rate = rate
	fixed = if name and FIXED[name] then Vector3.new(Lands.point(FIXED[name].land, FIXED[name].at)) * S else nil
	if rate > 0 and not following then
		cloud.Parent = workspace
		following = RunService.PreRender:Connect(function()
			cloud.Position = fixed or workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 8 * S, 0)
		end)
	elseif rate == 0 and following then
		following:Disconnect()
		following = nil
		cloud.Parent = nil
	end
end

-- The ground or floor trembles a little. Kept small so it makes nobody ill.
function Weather.shake(seconds: number, size: number)
	local began = os.clock()
	local turning: RBXScriptConnection
	turning = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - began) / seconds
		if t >= 1 then
			turning:Disconnect()
			return
		end
		local now, left = os.clock() * 17, size * (1 - t) ^ 2
		local camera = workspace.CurrentCamera
		camera.CFrame *= CFrame.Angles(left * 0.012 * math.sin(now), 0, left * 0.016 * math.sin(now * 0.73))
	end)
end

return Weather
