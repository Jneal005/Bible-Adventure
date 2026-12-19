--!strict
-- A line that the player cannot cross, as round the mount (EXO 19:12) or at the
-- edge of the darkness (EXO 10:23). It is a ring of points in metres from the
-- middle of a land, and the player is kept in it, or out of it.

export type Bound = { id: string, land: string, ring: { { number } }, keep: string, title: string, text: string, label: string, dark: boolean? }

local Bounds = {}

function Bounds.inside(ring: { { number } }, x: number, z: number): boolean
	local within = false
	local before = ring[#ring]
	for _, at in ring do
		if (at[2] > z) ~= (before[2] > z) and x < (before[1] - at[1]) * (z - at[2]) / (before[2] - at[2]) + at[1] then
			within = not within
		end
		before = at
	end
	return within
end

-- Metres to the line itself, whichever side.
function Bounds.gap(ring: { { number } }, x: number, z: number): number
	local best = math.huge
	local a = ring[#ring]
	for _, b in ring do
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / math.max(dx * dx + dz * dz, 1e-6), 0, 1)
		best = math.min(best, (a[1] + dx * t - x) ^ 2 + (a[2] + dz * t - z) ^ 2)
		a = b
	end
	return math.sqrt(best)
end

function Bounds.allowed(bound: Bound, x: number, z: number): boolean
	return Bounds.inside(bound.ring, x, z) == (bound.keep == "in")
end

-- How black it is for someone by a dark boundary: 0 is clear and 1 is all black.
local FROM, TO = 6, 1.1
function Bounds.black(bound: Bound, x: number, z: number): number
	if not bound.dark then
		return 0
	elseif not Bounds.allowed(bound, x, z) then
		return 1
	end
	return math.clamp((FROM - Bounds.gap(bound.ring, x, z)) / (FROM - TO), 0, 1)
end

-- What is wrong with a boundary, if anything.
function Bounds.validate(bound: any): string?
	if type(bound.id) ~= "string" or type(bound.land) ~= "string" then
		return "it needs an id and a land"
	elseif type(bound.ring) ~= "table" or #bound.ring < 3 then
		return "its ring needs three points"
	elseif bound.keep ~= "in" and bound.keep ~= "out" then
		return "keep is in or out"
	elseif not bound.title or not bound.text or not bound.label then
		return "it needs a title, a text and a label"
	end
	return nil
end

return Bounds
