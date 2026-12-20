--!strict
-- The pillar of EXO 13:21-22, a cloud by day and fire by night. Only cloud and
-- fire are ever drawn, and no figure or face. This says where each puff of it is
-- at a moment; client/Pillar draws it.

local Pillar = {}
Pillar.HIGH = 46 -- metres
Pillar.PUFFS = 64
Pillar.KINDS = { cloud = true, fire = true, both = true, glory = true } -- "both" is EXO 14:20

-- Puff "i" at a time, in metres from the pillar's foot: x, y, z and how wide.
-- They rise slowly, turning, and are smallest at the foot and at the top.
function Pillar.puff(i: number, now: number): (number, number, number, number)
	local t = (i / Pillar.PUFFS + now * 0.012) % 1
	local wide = (3.4 + 3.4 * t) * (0.85 + 0.3 * math.sin(i * 1.7) ^ 2)
	local a = i * 2.4 + now * 0.09
	local out = wide * (0.2 + 0.16 * math.sin(i * 5.1) ^ 2)
	local fade = math.min(1, t * 9, (1 - t) * 6)
	return math.cos(a) * out, t * Pillar.HIGH, math.sin(a) * out, math.max(0.05, wide * fade)
end

return Pillar
