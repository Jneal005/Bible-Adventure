--!strict
-- Dangers of the land itself. Each gives a warning first and has a plain way to
-- stay safe. Pure.

export type Kind = { harm: number, each: number, warn: number, slow: number, sign: string, safe: string }

local Hazard = {}

-- "harm" falls once in every "each" seconds spent in it; "slow" multiplies speed.
Hazard.KINDS = {
	thorns = { harm = 5, each = 1, warn = 0, slow = 0.5, sign = "Thorns", safe = "Go round, or clear them with the staff" },
	mud = { harm = 0, each = 1, warn = 0, slow = 0.4, sign = "Deep mud", safe = "Cross on the stones" },
	heat = { harm = 4, each = 3, warn = 6, slow = 0.85, sign = "Fierce sun", safe = "Rest in the shade or drink" },
	rocks = { harm = 25, each = 1.5, warn = 1.4, slow = 1, sign = "Falling rocks", safe = "Move when the dust falls" },
	flood = { harm = 12, each = 1, warn = 4, slow = 0.5, sign = "Rising water", safe = "Climb to high ground" },
} :: { [string]: Kind }

-- What being inside from time a to time b (since entering) does: the harm.
function Hazard.between(kind: string, a: number, b: number): number
	local it = Hazard.KINDS[kind]
	if it.harm == 0 then
		return 0
	end
	local function times(t: number): number
		return if t <= it.warn then 0 else math.ceil((t - it.warn) / it.each - 1e-9)
	end
	return it.harm * (times(b) - times(a))
end

-- Rocks fall in turn at each place, so there is always a way through.
function Hazard.rock(place: number, places: number, t: number): string
	local round = 1.1 * places
	local at = (t - (place - 1) * 1.1) % round
	return if at < Hazard.KINDS.rocks.warn then "dust" elseif at < Hazard.KINDS.rocks.warn + 0.35 then "fall" else "still"
end

return Hazard
