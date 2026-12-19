--!strict
-- Strength, rolling, guarding and striking with a staff. Pure: the server keeps
-- each fighter and passes the time in, so a player's computer can only ask.
-- No blood, and no one is killed: spent health brings you back to a safe place.

local Settings = require("./ActionSettings")

export type Level = Settings.Level
export type Move = { wind: number, live: number, rest: number, cost: number, reach: number, arc: number, force: number }
export type Fighter = {
	health: number,
	strength: number,
	seenAt: number, -- when strength was last worked out
	spentAt: number,
	doing: string?, -- "strike", "sweep", "roll" or "stagger"
	began: number,
	guard: boolean,
	guardAt: number,
	reached: { [any]: boolean }, -- who this blow has already met
}

local Rules = {}

Rules.HEALTH, Rules.STRENGTH = 100, 100
Rules.MOVES = {
	strike = { wind = 0.16, live = 0.16, rest = 0.26, cost = 14, reach = 2.1, arc = 110, force = 1 },
	sweep = { wind = 0.45, live = 0.2, rest = 0.45, cost = 30, reach = 2.5, arc = 200, force = 2.4 },
} :: { [string]: Move }
Rules.ROLL = { time = 0.6, safeFrom = 0.04, safeTo = 0.4, cost = 22, metres = 3.6 }
Rules.GUARD = { arc = 140, turn = 0.2, keep = 0.12, cost = 16 } -- "turn": a guard raised this late turns the blow
Rules.STAGGER = 0.7
local DELAY, RATE, GUARDING = 0.8, 28, 0.4 -- strength comes back after a pause, slower on guard

function Rules.new(now: number): Fighter
	return { health = Rules.HEALTH, strength = Rules.STRENGTH, seenAt = now, spentAt = -math.huge, doing = nil, began = now, guard = false, guardAt = now, reached = {} }
end

local function length(doing: string): number
	if doing == "roll" then
		return Rules.ROLL.time
	elseif doing == "stagger" then
		return Rules.STAGGER
	end
	local move = Rules.MOVES[doing]
	return move.wind + move.live + move.rest
end

-- Brings a fighter up to date. Every other rule does this first.
function Rules.settle(f: Fighter, now: number, level: Level)
	local from = math.max(f.seenAt, f.spentAt + DELAY)
	if now > from then
		f.strength = math.min(Rules.STRENGTH, f.strength + (now - from) * RATE * level.regen * (if f.guard then GUARDING else 1))
	end
	f.seenAt = math.max(f.seenAt, now)
	if f.doing and now - f.began >= length(f.doing) then
		f.doing = nil
	end
end

local function spend(f: Fighter, cost: number, now: number)
	f.strength = math.max(0, f.strength - cost)
	f.spentAt = now
end

-- Asks to do something. Half the strength it needs allows one last effort; with
-- less than that you must rest.
function Rules.act(f: Fighter, what: string, now: number, level: Level): boolean
	Rules.settle(f, now, level)
	local move = Rules.MOVES[what]
	local cost = if what == "roll" then Rules.ROLL.cost elseif move then move.cost else nil
	if not cost or f.doing or f.health <= 0 or f.strength < cost / 2 then
		return false
	end
	spend(f, cost, now)
	f.doing, f.began, f.guard = what, now, false
	table.clear(f.reached)
	return true
end

function Rules.setGuard(f: Fighter, on: boolean, now: number, level: Level): boolean
	Rules.settle(f, now, level)
	if on and (f.doing or f.health <= 0 or f.strength <= 0) then
		return false
	end
	if on and not f.guard then
		f.guardAt = now
	end
	f.guard = on
	return true
end

-- The angle between where someone faces and something else, 0 to 180. Facing is
-- the way they look along x and z.
function Rules.angle(faceX: number, faceZ: number, toX: number, toZ: number): number
	local long = math.sqrt(faceX * faceX + faceZ * faceZ) * math.sqrt(toX * toX + toZ * toZ)
	if long < 1e-6 then
		return 0
	end
	return math.deg(math.acos(math.clamp((faceX * toX + faceZ * toZ) / long, -1, 1)))
end

-- Whether the blow now in the air meets something, and how hard. Each blow can
-- meet each thing once.
function Rules.meets(f: Fighter, who: any, metres: number, degrees: number, now: number): number?
	local move = if f.doing then Rules.MOVES[f.doing] else nil
	local t = now - f.began
	if not move or t < move.wind or t > move.wind + move.live or metres > move.reach or degrees > move.arc / 2 or f.reached[who] then
		return nil
	end
	f.reached[who] = true
	return move.force
end

-- A blow comes at a fighter. "degrees" is how far from straight ahead it comes.
-- Returns "rolled", "turned", "guarded" or "hurt".
function Rules.take(f: Fighter, harm: number, degrees: number, now: number, level: Level): string
	Rules.settle(f, now, level)
	local since = now - f.began
	if f.doing == "roll" and since >= Rules.ROLL.safeFrom and since <= math.min(Rules.ROLL.safeTo * level.window, Rules.ROLL.time) then
		return "rolled"
	end
	if f.guard and degrees <= Rules.GUARD.arc / 2 then
		if now - f.guardAt <= Rules.GUARD.turn * level.window then
			return "turned"
		end
		local held = f.strength > 0
		spend(f, Rules.GUARD.cost, now)
		if held then
			f.health = math.max(0, f.health - harm * Rules.GUARD.keep * level.hurt)
			if f.strength <= 0 then -- the guard is beaten down
				f.guard, f.doing, f.began = false, "stagger", now
			end
			return "guarded"
		end
	end
	f.health = math.max(0, f.health - harm * level.hurt)
	f.guard, f.doing, f.began = false, "stagger", now
	return "hurt"
end

function Rules.spent(f: Fighter): boolean
	return f.health <= 0
end

return Rules
