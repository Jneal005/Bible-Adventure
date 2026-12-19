--!strict
-- Moves the parts of one animal: legs swing, the head turns and goes down to
-- eat, wings beat. Used by the garden's herd and by animals in a story.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))

local S = Layout.STUDS_PER_METRE

-- Parts that move together, such as one leg: worked out once for all of them.
type Joint = { kind: string, pivot: Vector3, back: CFrame, parts: { BasePart }, bases: { CFrame } }
export type Creature = { root: CFrame, joints: { Joint }, details: { BasePart }, plain: boolean, neck: Vector3?, look: number }
export type Motion = { stride: number, swing: number, graze: number, flap: number, breathAt: number }

local Creature = {}
local DETAIL, NEAR, FAR = 0.2 * S, 18 * S, 21 * S -- eyes, toes and the like; unseen from afar

-- "root" is where its parts are drawn: between the feet, facing +Z.
function Creature.new(root: CFrame): Creature
	return { root = root, joints = {}, details = {}, plain = false, look = 0 }
end

function Creature.track(creature: Creature, part: BasePart)
	local pivot = creature.root:PointToObjectSpace(part:GetAttribute("Pivot"))
	local kind = part:GetAttribute("Move")
	local joint: Joint? = nil
	for _, one in creature.joints do
		if one.kind == kind and one.pivot:FuzzyEq(pivot, 0.001) then
			joint = one
		end
	end
	if not joint then
		joint = { kind = kind, pivot = pivot, back = CFrame.new(-pivot), parts = {}, bases = {} }
		table.insert(creature.joints, joint :: Joint)
	end
	table.insert((joint :: Joint).parts, part)
	table.insert((joint :: Joint).bases, creature.root:ToObjectSpace(part.CFrame))
	if math.max(part.Size.X, part.Size.Y, part.Size.Z) < DETAIL then
		table.insert(creature.details, part)
	end
	if kind == "head" then
		creature.neck = pivot
	end
end

-- Leaves the smallest parts undrawn while the animal is far away.
function Creature.distance(creature: Creature, far: number)
	if far > FAR ~= creature.plain and (far > FAR or far < NEAR) then
		creature.plain = far > FAR
		for _, part in creature.details do
			part.LocalTransparencyModifier = if creature.plain then 1 else 0
		end
	end
end

function Creature.drop(creature: Creature, part: BasePart)
	local detail = table.find(creature.details, part)
	if detail then
		table.remove(creature.details, detail)
	end
	for _, joint in creature.joints do
		local i = table.find(joint.parts, part)
		if i then
			table.remove(joint.parts, i)
			table.remove(joint.bases, i)
		end
	end
end

-- Adds where every part goes to the two lists, for BulkMoveTo.
function Creature.frames(creature: Creature, root: CFrame, motion: Motion, parts: { BasePart }, frames: { CFrame })
	local step = 0.42 * math.sin(motion.stride) * motion.swing
	local body = root * CFrame.new(0, Rules.breath(motion.breathAt) * S, 0)
	local n = #parts
	for _, joint in creature.joints do
		local kind = joint.kind
		local frame = body
		if kind == "legA" or kind == "legB" then
			frame = root * CFrame.new(joint.pivot) * CFrame.Angles(if kind == "legA" then step else -step, 0, 0) * joint.back
		elseif kind == "head" then
			frame = body * CFrame.new(joint.pivot) * CFrame.Angles(0, creature.look, 0) * CFrame.Angles(motion.graze + 0.05 * math.sin(motion.stride * 2) * motion.swing, 0, 0) * joint.back
		elseif kind == "wingL" or kind == "wingR" then
			frame = body * CFrame.new(joint.pivot) * CFrame.Angles(0, 0, if kind == "wingL" then -motion.flap else motion.flap) * joint.back
		end
		local bases = joint.bases
		for i, part in joint.parts do
			n += 1
			parts[n] = part
			frames[n] = frame * bases[i]
		end
	end
end

return Creature
