--!strict
-- Climbing, ledges and swimming. Pure, in metres. Only things marked as
-- climbable are ever offered, so nobody can climb out of a scene.

local Travel = {}

Travel.CLIMB = { speed = 1.5, cost = 9, jump = 12, least = 1 } -- strength each second on the wall
Travel.SWIM = { speed = 2.6, fast = 4, cost = 2, fastCost = 12, deep = 1.15 }

-- What a wall of this height allows, from where the feet are. "room" is the
-- flat space on top.
function Travel.ledge(height: number, room: number): string?
	if height <= 0.5 then
		return nil -- a step: walk
	elseif room < 0.5 then
		return nil
	elseif height <= 1.2 then
		return "vault"
	elseif height <= 2.5 then
		return "grab"
	end
	return nil
end

-- One step on a wall. Returns the strength left and whether you still hold on.
-- Standing still on the wall costs a little; a resting place costs nothing.
function Travel.climb(strength: number, moving: boolean, resting: boolean, dt: number): (number, boolean)
	if resting then
		return math.min(100, strength + 24 * dt), true
	end
	local left = strength - Travel.CLIMB.cost * (if moving then 1 else 0.35) * dt
	return math.max(0, left), left > 0
end

-- Whether water is deep enough to swim in: up to the chest.
function Travel.swims(depth: number): boolean
	return depth >= Travel.SWIM.deep
end

-- One step in the water. With no strength left you are carried back to the
-- shore; nobody drowns.
function Travel.swim(strength: number, moving: boolean, fast: boolean, dt: number): (number, number, boolean)
	local quick = fast and strength > 0
	local cost = if not moving then 0 elseif quick then Travel.SWIM.fastCost else Travel.SWIM.cost
	local left = math.max(0, strength - cost * dt)
	return left, if not moving then 0 elseif quick then Travel.SWIM.fast else Travel.SWIM.speed, left <= 0
end

return Travel
