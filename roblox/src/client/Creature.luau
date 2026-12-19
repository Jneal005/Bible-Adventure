--!strict
-- Moves the parts of one animal: legs swing, the head turns and goes down to
-- eat, wings beat. Used by the garden's herd and by animals in a story.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("TestAreaLayout"))
local Rules = require(Shared:WaitForChild("MotionRules"))

local S = Layout.STUDS_PER_METRE

type Moving = { base: CFrame, pivot: Vector3, kind: string }
export type Creature = { root: CFrame, parts: { [BasePart]: Moving }, neck: Vector3?, look: number }
export type Motion = { stride: number, swing: number, graze: number, flap: number, breathAt: number }

local Creature = {}

-- "root" is where its parts are drawn: between the feet, facing +Z.
function Creature.new(root: CFrame): Creature
	return { root = root, parts = {}, look = 0 }
end

function Creature.track(creature: Creature, part: BasePart)
	local pivot = creature.root:PointToObjectSpace(part:GetAttribute("Pivot"))
	local kind = part:GetAttribute("Move")
	creature.parts[part] = { base = creature.root:ToObjectSpace(part.CFrame), pivot = pivot, kind = kind }
	if kind == "head" then
		creature.neck = pivot
	end
end

local function around(at: Vector3, turn: CFrame): CFrame
	return CFrame.new(at) * turn * CFrame.new(-at)
end

-- Adds where every part goes to the two lists, for BulkMoveTo.
function Creature.frames(creature: Creature, root: CFrame, motion: Motion, parts: { BasePart }, frames: { CFrame })
	local step = 0.42 * math.sin(motion.stride) * motion.swing
	local breath = CFrame.new(0, Rules.breath(motion.breathAt) * S, 0)
	local head = CFrame.Angles(0, creature.look, 0) * CFrame.Angles(motion.graze + 0.05 * math.sin(motion.stride * 2) * motion.swing, 0, 0)
	for part, m in creature.parts do
		local frame = breath
		if m.kind == "legA" then
			frame = around(m.pivot, CFrame.Angles(step, 0, 0))
		elseif m.kind == "legB" then
			frame = around(m.pivot, CFrame.Angles(-step, 0, 0))
		elseif m.kind == "head" then
			frame = breath * around(m.pivot, head)
		elseif m.kind == "wingL" then
			frame = breath * around(m.pivot, CFrame.Angles(0, 0, -motion.flap))
		elseif m.kind == "wingR" then
			frame = breath * around(m.pivot, CFrame.Angles(0, 0, motion.flap))
		end
		table.insert(parts, part)
		table.insert(frames, root * frame * m.base)
	end
end

return Creature
