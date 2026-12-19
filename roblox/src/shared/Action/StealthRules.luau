--!strict
-- Being seen and heard. Notice fills from 0 to 1 and drains when you are hidden.
-- Pure, in metres and degrees.

export type Seen = { metres: number, degrees: number, sight: number, blocked: boolean, crouched: boolean, inCover: boolean, speed: number }

local Stealth = {}

Stealth.VIEW = 130 -- degrees, the whole width
Stealth.UNSURE, Stealth.CERTAIN = 0.35, 1
local FADE = 0.22 -- each second

-- How loud a step is: how far away it can be heard.
function Stealth.heard(speed: number, crouched: boolean): number
	if speed < 0.3 then
		return 0
	end
	return if crouched then 1.2 else math.clamp(speed * 1.3, 2, 9)
end

-- How quickly notice grows, each second.
function Stealth.rate(it: Seen): number
	local rate = 0
	if not it.blocked and it.degrees < Stealth.VIEW / 2 and it.metres < it.sight then
		rate = 0.35 + 1.9 * (1 - it.metres / it.sight)
		rate *= if it.crouched then 0.55 else 1
		rate *= if it.inCover then (if it.crouched then 0 else 0.4) else 1 -- low in tall grass you cannot be seen
		rate *= if it.speed < 0.3 then 0.7 else 1
	end
	if it.metres < Stealth.heard(it.speed, it.crouched) then
		rate += 0.6
	end
	if it.metres < 1 then
		rate += 1.5 -- nobody hides at arm's length
	end
	return rate
end

function Stealth.step(notice: number, it: Seen, dt: number, keen: number): number
	local rate = Stealth.rate(it) * keen
	return math.clamp(notice + (if rate > 0 then rate else -FADE) * dt, 0, 1)
end

function Stealth.mood(notice: number): string
	return if notice >= Stealth.CERTAIN then "seen" elseif notice >= Stealth.UNSURE then "unsure" else "hidden"
end

return Stealth
