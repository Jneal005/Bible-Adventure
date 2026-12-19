--!strict
-- Poses a character while they roll, strike, guard, crouch or climb, by turning
-- the joints after Roblox's own animation. Our own movements; no recordings.

local ActionPose = {}

export type Pose = { doing: string?, t: number, guard: boolean, crouch: number, climb: number? }
type Turns = { [string]: CFrame }

local rad = math.rad
local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function between(a: number, b: number, x: number): number
	return a + (b - a) * ease(x)
end

-- Where each joint turns to. Pure, apart from CFrame.
function ActionPose.turns(p: Pose): Turns
	local out: Turns = {}
	local t = p.t
	if p.climb then
		local s = math.sin(p.climb * 5)
		out.RightShoulder = CFrame.Angles(rad(150 + 22 * s), 0, 0)
		out.LeftShoulder = CFrame.Angles(rad(150 - 22 * s), 0, 0)
		out.RightHip = CFrame.Angles(rad(38 - 24 * s), 0, 0)
		out.LeftHip = CFrame.Angles(rad(38 + 24 * s), 0, 0)
		out.RightKnee = CFrame.Angles(rad(-52 + 22 * s), 0, 0)
		out.LeftKnee = CFrame.Angles(rad(-52 - 22 * s), 0, 0)
	elseif p.doing == "roll" then
		local tuck = math.sin(math.clamp(t / 0.6, 0, 1) * math.pi)
		out.Root = CFrame.new(0, -1.5 * tuck, 0) * CFrame.Angles(-rad(360) * ease(t / 0.6), 0, 0)
		out.Waist = CFrame.Angles(-rad(50) * tuck, 0, 0)
		out.Neck = CFrame.Angles(-rad(35) * tuck, 0, 0)
		for _, side in { "Right", "Left" } do
			out[side .. "Hip"] = CFrame.Angles(rad(105) * tuck, 0, 0)
			out[side .. "Knee"] = CFrame.Angles(-rad(115) * tuck, 0, 0)
			out[side .. "Shoulder"] = CFrame.Angles(rad(60) * tuck, 0, 0)
		end
	elseif p.doing == "strike" then -- up, then down across
		local lift = if t < 0.16 then between(20, 160, t / 0.16) elseif t < 0.3 then between(160, 45, (t - 0.16) / 0.14) else between(45, 10, (t - 0.3) / 0.28)
		local twist = if t < 0.16 then between(0, -25, t / 0.16) elseif t < 0.3 then between(-25, 30, (t - 0.16) / 0.14) else between(30, 0, (t - 0.3) / 0.28)
		out.RightShoulder = CFrame.Angles(rad(lift), 0, 0)
		out.LeftShoulder = CFrame.Angles(rad(lift * 0.7), 0, rad(-20))
		out.Waist = CFrame.Angles(0, rad(twist), 0)
	elseif p.doing == "sweep" then -- wound back, then round
		local twist = if t < 0.45 then between(0, -70, t / 0.45) elseif t < 0.65 then between(-70, 75, (t - 0.45) / 0.2) else between(75, 0, (t - 0.65) / 0.45)
		out.Waist = CFrame.Angles(0, rad(twist), 0)
		out.RightShoulder = CFrame.Angles(rad(85), 0, rad(15))
		out.LeftShoulder = CFrame.Angles(rad(75), 0, rad(-25))
	elseif p.doing == "stagger" then
		local lean = math.sin(math.clamp(t / 0.7, 0, 1) * math.pi)
		out.Waist = CFrame.Angles(rad(22) * lean, 0, rad(8) * lean)
		out.RightShoulder = CFrame.Angles(rad(40) * lean, 0, rad(30) * lean)
		out.LeftShoulder = CFrame.Angles(rad(40) * lean, 0, rad(-30) * lean)
	elseif p.guard then
		out.RightShoulder = CFrame.Angles(rad(80), 0, rad(-25))
		out.LeftShoulder = CFrame.Angles(rad(80), 0, rad(25))
		out.RightElbow = CFrame.Angles(rad(35), 0, 0)
		out.LeftElbow = CFrame.Angles(rad(35), 0, 0)
	end
	if p.crouch > 0.01 and not p.climb and p.doing ~= "roll" then
		local c = p.crouch
		out.Root = CFrame.new(0, -0.85 * c, 0) * CFrame.Angles(rad(-12) * c, 0, 0)
		out.Waist = (out.Waist or CFrame.identity) * CFrame.Angles(rad(-18) * c, 0, 0)
		for _, side in { "Right", "Left" } do
			out[side .. "Hip"] = CFrame.Angles(rad(62) * c, 0, 0)
			out[side .. "Knee"] = CFrame.Angles(rad(-92) * c, 0, 0)
			out[side .. "Ankle"] = CFrame.Angles(rad(34) * c, 0, 0)
		end
	end
	return out
end

-- The legs keep walking while crouched: their own step is added on.
local STEPS = { RightHip = true, LeftHip = true, RightKnee = true, LeftKnee = true, RightAnkle = true, LeftAnkle = true }

function ActionPose.joints(character: Model): { [string]: any }
	local joints: { [string]: any } = {}
	for _, thing in character:GetDescendants() do
		if thing:IsA("Motor6D") or thing:IsA("AnimationConstraint") then
			joints[thing.Name] = thing
		end
	end
	return joints
end

-- Call after Roblox has posed the character (PreSimulation).
function ActionPose.apply(joints: { [string]: any }, p: Pose)
	for name, turn in ActionPose.turns(p) do
		local joint = joints[name]
		if joint and joint.Parent then
			if STEPS[name] and p.crouch > 0.01 and not p.climb and p.doing ~= "roll" then
				joint.Transform = turn * CFrame.identity:Lerp(joint.Transform, 0.5)
			else
				joint.Transform = turn
			end
		end
	end
end

return ActionPose
