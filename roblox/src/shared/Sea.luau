--!strict
-- The sea of EXO 14:21-28: how wide the way through it stands open, and how high
-- the waters are on either hand ("the waters were a wall unto them", 14:22). The
-- way opens from the west, where Moses stands, all that night. Pure, in metres
-- from the middle of the land "redsea"; client/Sea draws it. How it looked is not
-- told beyond the two walls, the dry ground and the strong east wind.

local Sea = {}
Sea.FROM, Sea.TO = -31, 67 -- its shores
Sea.STEPS = 18
Sea.LEVEL = 0.9
Sea.BED = -2.5
Sea.HIGH = 7 -- the top of the walls
Sea.HALF = 7.5 -- from the middle of the way to either wall

function Sea.smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

-- The way bends a little, so that nobody sees the end of it from the beginning.
function Sea.mid(x: number): number
	local u = math.clamp((x - Sea.FROM) / (Sea.TO - Sea.FROM), 0, 1)
	return 6 * math.sin(u * math.pi * 2)
end

-- How far open it is at x (0 shut, 1 open), when the whole is "open".
function Sea.share(x: number, open: number): number
	local u = math.clamp((x - Sea.FROM) / (Sea.TO - Sea.FROM), 0, 1)
	return Sea.smooth(open * 1.8 - u * 0.8)
end

-- Half the way's width at x, and the height of the water beside it.
function Sea.section(x: number, open: number): (number, number)
	local s = Sea.share(x, open)
	return Sea.HALF * s - 0.3 * (1 - s), Sea.LEVEL + (Sea.HIGH - Sea.LEVEL) * s
end

-- Points along the middle of the way, for a march.
function Sea.path(from: number, to: number): { { number } }
	local list = {}
	for k = 0, 10 do
		local x = from + (to - from) * k / 10
		list[k + 1] = { x, Sea.mid(x) }
	end
	return list
end

return Sea
