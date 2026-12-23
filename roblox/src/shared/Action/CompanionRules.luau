--!strict
-- Someone who travels with you: keeps near without crowding, waits when asked,
-- stays back from danger and is never harmed or lost. Pure, in metres.

export type Mind = { order: string, mood: string, since: number }

local Companion = {}

Companion.NEAR, Companion.FAR, Companion.LOST = 2.2, 4.5, 26
Companion.ORDERS = { "come", "wait" }

function Companion.new(now: number): Mind
	return { order = "come", mood = "stand", since = now }
end

function Companion.order(mind: Mind, order: string, now: number): boolean
	if not table.find(Companion.ORDERS, order) then
		return false
	end
	mind.order, mind.since = order, now
	return true
end

-- "danger": metres to the nearest animal that is warning or charging.
function Companion.step(mind: Mind, metres: number, danger: number?, seen: boolean, now: number): string
	local mood = mind.mood
	if danger and danger < 9 then
		mood = "shelter"
	elseif mind.order == "wait" then
		mood = "wait"
	elseif metres > Companion.LOST and not seen then
		mood = "rejoin" -- put near you again, only while out of your sight
	elseif metres > Companion.FAR * 2 then
		mood = "hurry"
	elseif metres > Companion.FAR then
		mood = "walk"
	elseif metres < Companion.NEAR or mood == "wait" or mood == "shelter" or mood == "rejoin" then
		mood = "stand"
	end
	if mood ~= mind.mood then
		mind.mood, mind.since = mood, now
	end
	return mood
end

-- Where to walk to: behind your shoulder, on the side already nearer.
function Companion.place(x: number, z: number, faceX: number, faceZ: number, hisX: number, hisZ: number): (number, number)
	local long = math.max(1e-6, math.sqrt(faceX * faceX + faceZ * faceZ))
	local fx, fz = faceX / long, faceZ / long
	local side = if (hisX - x) * -fz + (hisZ - z) * fx >= 0 then 1 else -1
	return x - fx * 1.4 - fz * side * 1.5, z - fz * 1.4 + fx * side * 1.5
end

return Companion
