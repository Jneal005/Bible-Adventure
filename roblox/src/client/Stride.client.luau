--!strict
-- Shortens the step of anyone in a long tunic (the character's "Stride"
-- attribute, from Costume.stride). Runs after Roblox's own animation has posed
-- the legs and before they are drawn, for every player you can see.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local JOINTS = { LeftHip = true, RightHip = true, LeftKnee = true, RightKnee = true }
type Joint = { joint: any, last: CFrame? }
local walkers: { [Model]: { Joint } } = {}

local function watch(character: Model)
	local joints: { Joint } = {}
	walkers[character] = joints
	local function add(thing: Instance)
		if JOINTS[thing.Name] and (thing:IsA("AnimationConstraint") or thing:IsA("Motor6D")) then
			table.insert(joints, { joint = thing })
		end
	end
	for _, thing in character:GetDescendants() do
		add(thing)
	end
	character.DescendantAdded:Connect(add)
end

local function join(player: Player)
	player.CharacterAdded:Connect(watch)
	player.CharacterRemoving:Connect(function(character)
		walkers[character] = nil
	end)
	if player.Character then
		watch(player.Character)
	end
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

RunService.PreSimulation:Connect(function()
	for character, joints in walkers do
		local stride = character:GetAttribute("Stride")
		if type(stride) == "number" and stride < 1 then
			for _, each in joints do
				-- Far away, Roblox skips some poses: never shorten one twice.
				local pose = each.joint.Transform
				if pose ~= each.last then
					each.joint.Transform = CFrame.identity:Lerp(pose, stride)
					each.last = each.joint.Transform
				end
			end
		end
	end
end)
