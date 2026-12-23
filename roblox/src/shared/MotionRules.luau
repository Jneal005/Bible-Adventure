--!strict
-- Gentle movement as plain maths: seconds in, angles (radians) and distances
-- (metres) out. Pure, so it can be tested outside Studio.

local Rules = {}

local TAU = math.pi * 2
Rules.WAVE_SECONDS = 3.2
Rules.ARM_REST = 2.35 -- how far the raised forearm turns to hang down

-- Slow at both ends, so nothing starts or stops with a jerk.
function Rules.ease(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

-- Moves a value toward a goal by the same feel at any frame rate.
function Rules.follow(now: number, goal: number, speed: number, dt: number): number
	return goal + (now - goal) * math.exp(-speed * dt)
end

-- Chest rise while breathing, from 0 to 8 mm.
function Rules.breath(t: number): number
	return 0.004 * (1 - math.cos(t * TAU / 3.6))
end

-- True for a short moment every few seconds, not quite evenly.
function Rules.blinking(t: number): boolean
	local beat = t % 7.3
	return beat < 0.13 or (beat > 3.1 and beat < 3.23) or (beat > 3.4 and beat < 3.5)
end

-- The greeting, "since" seconds after it starts. Returns how far the forearm
-- is turned down, and how far it leans to the side.
function Rules.wave(since: number): (number, number)
	if since < 0 or since >= Rules.WAVE_SECONDS then
		return Rules.ARM_REST, 0
	end
	local up = Rules.ease(since / 0.6) * Rules.ease((Rules.WAVE_SECONDS - since) / 0.7)
	local side = 0.32 * math.sin((since - 0.5) * TAU / 0.75) * Rules.ease((since - 0.4) / 0.3) * Rules.ease((2.6 - since) / 0.4)
	return Rules.ARM_REST * (1 - up), side
end

-- Two slow waves together, so the breeze never looks like a clock. -1 to 1.
function Rules.breeze(t: number, x: number, z: number): number
	return 0.65 * math.sin(t * 1.1 + x * 0.35 + z * 0.2) + 0.35 * math.sin(t * 2.3 + x * 0.9 - z * 0.6)
end

-- Outlines grow fainter with distance (metres), so far things look soft.
function Rules.outlineFade(distance: number): number
	return 0.1 + 0.7 * Rules.ease((distance - 10) / 45)
end

-- Dust under the feet. How many puffs a footfall raises on sand at this speed
-- (metres a second): none at a walk, a few at a run.
function Rules.stepDust(speed: number): number
	return if speed < 4.5 then 0 else math.clamp(math.floor((speed - 4.5) * 2) + 2, 2, 4)
end

-- And a landing, from how fast the fall ended.
function Rules.landDust(fall: number): number
	return if fall < 3 then 0 else math.clamp(math.floor(fall * 1.5), 5, 14)
end

return Rules
