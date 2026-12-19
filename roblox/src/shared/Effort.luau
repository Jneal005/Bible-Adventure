--!strict
-- Strength for hard work (GEN 3:17-19): each stroke costs some, and it only
-- comes back while you rest. Slow on purpose. Pure, so it can be tested.

local Effort = {}

Effort.FULL = 100
Effort.STROKE = 24 -- what one stroke costs
Effort.DELAY = 1.1 -- seconds still before strength begins to return
Effort.RATE = 13 -- returned each second after that

export type State = { left: number, at: number } -- strength after the last stroke, and when

function Effort.new(now: number): State
	return { left = Effort.FULL, at = now }
end

function Effort.left(state: State, now: number): number
	return math.clamp(state.left + math.max(0, now - state.at - Effort.DELAY) * Effort.RATE, 0, Effort.FULL)
end

-- Makes a stroke if there is strength for it.
function Effort.spend(state: State, now: number): boolean
	local left = Effort.left(state, now)
	if left < Effort.STROKE then
		return false
	end
	state.left, state.at = left - Effort.STROKE, now
	return true
end

return Effort
