--!strict
-- The Garden of Eden, first version: the shape of the land and the river, and
-- where everything stands. Pure data and maths, in metres, so it can be tested
-- outside Studio. +X is east and the water's surface is at height 0.
--
-- Scripture gives: a garden eastward in Eden (GEN 2:8), the trees, with two in
-- the midst (GEN 2:9), and one river that waters the garden and from there
-- parts into four heads (GEN 2:10-14). The size, the hills, which way each
-- river runs, and every place in between are Creative reconstruction. The map
-- matches no modern place. See EDEN.md.

export type At = { number } -- x, z

local WaterPuzzle = require("./WaterPuzzle")

local Eden = {}

Eden.ORIGIN = { 0, 600 } -- where the garden's middle is in the world; far off, so only one place loads
Eden.HALF = 76 -- from the middle to each edge
Eden.GROUND = 125 -- how far the ground goes on past the hills, so no edge shows
Eden.SPAWN = { -34, 24 }
Eden.GATE = { -31, 26.5 } -- a stone with the garden's verse
Eden.RETURN = { -37.5, 25.5 } -- the way back to the test area
Eden.PARTING = { 34, 6 } -- where the one river becomes four
Eden.BED = -1.5
Eden.MIDST = { 0, -8 }
Eden.PLOT = { -18.5, 17, -1.5, 31.5 } -- the beds to be watered: x and z, low to high
Eden.LIFE = { -5.5, -9 }
Eden.KNOWLEDGE = { 6, -9.5 }

-- Each river as a line of points, and half its width.
export type River = { name: string, half: number, points: { At } }
Eden.RIVERS = {
	{ name = "River", half = 3, points = { { -130, -20 }, { -84, -12 }, { -60, -6 }, { -42, 4 }, { -22, 12 }, { -4, 13 }, { 14, 8 }, { 34, 6 } } },
	{ name = "Pison", half = 2, points = { { 34, 6 }, { 42, -10 }, { 46, -30 }, { 40, -52 }, { 44, -84 }, { 50, -130 } } },
	{ name = "Gihon", half = 2, points = { { 34, 6 }, { 50, -2 }, { 64, -14 }, { 84, -20 }, { 130, -34 } } },
	{ name = "Hiddekel", half = 2, points = { { 34, 6 }, { 48, 14 }, { 64, 14 }, { 84, 22 }, { 130, 30 } } },
	{ name = "Euphrates", half = 2, points = { { 34, 6 }, { 38, 24 }, { 34, 44 }, { 42, 62 }, { 40, 84 }, { 44, 130 } } },
} :: { River }

-- A low hill over each of the four, with a stone that holds its verse.
export type Lookout = { name: string, at: At, scroll: string }
Eden.LOOKOUTS = {
	{ name = "Pison", at = { 30, -32 }, scroll = "pison" },
	{ name = "Gihon", at = { 58, -30 }, scroll = "gihon" },
	{ name = "Hiddekel", at = { 62, -1 }, scroll = "hiddekel" },
	{ name = "Euphrates", at = { 50, 40 }, scroll = "euphrates" },
} :: { Lookout }

-- Stepping stones, from bank to bank.
Eden.CROSSINGS = {
	{ from = { -22, 17.5 }, to = { -21, 6 } }, -- the way in, to the midst
	{ from = { 38.5, -12 }, to = { 48.5, -8 } }, -- over the Pison
	{ from = { 54.5, -11 }, to = { 60, -5 } }, -- over the Gihon
	{ from = { 57, 9 }, to = { 56, 20 } }, -- over the Hiddekel
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

-- Each river drawn as a soft curve through its points.
local curves: { { half: number, points: { At } } } = {}
for i, river in Eden.RIVERS do
	local p, made = river.points, {}
	for k = 1, #p - 1 do
		local a, b, c, d = p[math.max(1, k - 1)], p[k], p[k + 1], p[math.min(#p, k + 2)]
		for step = 0, 7 do
			local t = step / 8
			local at = {}
			for axis = 1, 2 do
				at[axis] = 0.5 * (2 * b[axis] + (c[axis] - a[axis]) * t + (2 * a[axis] - 5 * b[axis] + 4 * c[axis] - d[axis]) * t * t + (3 * b[axis] - a[axis] - 3 * c[axis] + d[axis]) * t * t * t)
			end
			table.insert(made, at)
		end
	end
	table.insert(made, p[#p])
	curves[i] = { half = river.half, points = made }
end

-- How far a place is from the nearest water's edge (below 0 in the water), and
-- which river that is.
function Eden.shore(x: number, z: number): (number, number)
	local best, which = math.huge, 0
	for i, curve in curves do
		local points = curve.points
		for k = 1, #points - 1 do
			local ax, az, bx, bz = points[k][1], points[k][2], points[k + 1][1], points[k + 1][2]
			local dx, dz = bx - ax, bz - az
			local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
			local ex, ez = x - ax - dx * t, z - az - dz * t
			local d = math.sqrt(ex * ex + ez * ez) - curve.half
			if d < best then
				best, which = d, i
			end
		end
	end
	-- The one river widens where it parts.
	local px, pz = x - Eden.PARTING[1], z - Eden.PARTING[2]
	return math.min(best, math.sqrt(px * px + pz * pz) - 5.5), which
end

-- True inside the beds' plot, or within "room" of it.
function Eden.inPlot(x: number, z: number, room: number): boolean
	local p = Eden.PLOT
	return x > p[1] - room and x < p[3] + room and z > p[2] - room and z < p[4] + room
end

local function from(at: At, x: number, z: number): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

-- The height of the land, or of the river bed.
function Eden.height(x: number, z: number): number
	local shore = Eden.shore(x, z)
	local land = 1.3 + 0.4 * math.sin(x * 0.09 + 1) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.05 - z * 0.11 + 2)
	-- Level lawn in the midst of the garden.
	land += (1.3 - land) * smooth((20 - from(Eden.MIDST, x, z)) / 8)
	for _, lookout in Eden.LOOKOUTS do
		land += 1.7 * smooth((8 - from(lookout.at, x, z)) / 6.5)
	end
	-- The beds lie low and level, so water can be led to them.
	local plot = Eden.PLOT
	local out = math.max(plot[1] - x, x - plot[3], plot[2] - z, z - plot[4], 0)
	land += (WaterPuzzle.GROUND - land) * smooth((3.5 - out) / 3.5)
	-- Hills all round, open where the rivers pass.
	local rim = smooth((math.max(math.abs(x), math.abs(z)) - 58) / 16)
	land += rim * (8 + 1.5 * math.sin(x * 0.13 + z * 0.07)) * (0.15 + 0.85 * smooth((shore - 4) / 12))
	return Eden.BED + (land - Eden.BED) * smooth((shore + 1.2) / 4.2)
end

-- Bare sand along the water; everywhere else is green, the low plot too.
function Eden.sandy(x: number, z: number): boolean
	return Eden.height(x, z) < 0.35 and not (Eden.inPlot(x, z, 3.5) and Eden.shore(x, z) > 2.6)
end

-- Plants -------------------------------------------------------------------
export type Plant = { kind: string, at: At, seed: number, size: number }

-- Kinds for the groves, all native to the lands of the Bible. The text names
-- none of them here, only "every tree that is pleasant to the sight, and good
-- for food" (GEN 2:9).
Eden.FRUIT = { "fig", "palm", "pomegranate", "olive", "almond", "carob", "vine" }

-- Repeatable chance, from 0 to 1.
local function chance(n: number): number
	local v = math.sin(n * 127.1 + 11.7) * 43758.5453
	return v - math.floor(v)
end

local function clear(x: number, z: number, room: number, plants: { Plant }): boolean
	if Eden.shore(x, z) < room or from(Eden.MIDST, x, z) < 14 or from(Eden.SPAWN, x, z) < 6 then
		return false
	end
	if Eden.inPlot(x, z, 3) then
		return false
	end
	for _, lookout in Eden.LOOKOUTS do
		if from(lookout.at, x, z) < 6 then
			return false
		end
	end
	for _, crossing in Eden.CROSSINGS do
		if from(crossing.from, x, z) < 4 or from(crossing.to, x, z) < 4 then
			return false
		end
	end
	for _, plant in plants do
		if from(plant.at, x, z) < 5.6 then
			return false
		end
	end
	return true
end

-- Every tree and vine, always in the same places.
function Eden.plants(): { Plant }
	local plants: { Plant } = {}
	-- Two of each kind near the midst, so a short walk meets them all.
	local n = 0
	for ring = 0, 1 do
		for i, kind in Eden.FRUIT do
			for try = 0, 40 do
				n += 1
				local angle = (i + ring * 0.5) / #Eden.FRUIT * math.pi * 2 + try * 0.21
				local out = 18 + ring * 9 + 5 * chance(n)
				local x, z = Eden.MIDST[1] + math.cos(angle) * out, Eden.MIDST[2] + math.sin(angle) * out
				if clear(x, z, 3, plants) then
					table.insert(plants, { kind = kind, at = { x, z }, seed = n, size = 1.1 + 0.3 * chance(n + 500) })
					break
				end
			end
		end
	end
	-- Willows and poplars along the banks.
	for i, curve in curves do
		for k = 5, #curve.points - 5, 4 do
			local p, q = curve.points[k], curve.points[k + 1]
			local dx, dz = q[1] - p[1], q[2] - p[2]
			local out = (curve.half + 3.8) * (if (k // 4 + i) % 2 == 0 then 1 else -1) / math.sqrt(dx * dx + dz * dz)
			local x, z = p[1] - dz * out, p[2] + dx * out
			if math.max(math.abs(x), math.abs(z)) < 60 and clear(x, z, 3, plants) then
				table.insert(plants, { kind = if (k // 4 + i) % 3 == 0 then "poplar" else "willow", at = { x, z }, seed = i * 40 + k, size = 1 + 0.25 * chance(i * 40 + k) })
			end
		end
	end
	-- Then groves, thick near the midst and thinner toward the hills.
	for i = 1, 600 do
		if #plants >= 80 then
			break
		end
		local angle, out = chance(i * 3) * math.pi * 2, 16 + 46 * chance(i * 3 + 1) ^ 1.3
		local x, z = Eden.MIDST[1] + math.cos(angle) * out, Eden.MIDST[2] + math.sin(angle) * out
		if clear(x, z, 3, plants) then
			-- Neighbours tend to be of a kind.
			local grove = math.floor((x + 80) / 26) + math.floor((z + 80) / 26) * 3
			table.insert(plants, { kind = Eden.FRUIT[grove % #Eden.FRUIT + 1], at = { x, z }, seed = i + 100, size = 1.05 + 0.4 * chance(i + 900) })
		end
	end
	return plants
end

-- Bushes and flowers on open ground.
export type Spot = { at: At, bush: boolean }
function Eden.undergrowth(): { Spot }
	local spots: { Spot } = {}
	for i = 1, 400 do
		if #spots >= 110 then
			break
		end
		local angle, out = chance(i * 7 + 1) * math.pi * 2, 5 + 52 * chance(i * 7 + 2)
		local x, z = Eden.MIDST[1] + math.cos(angle) * out, Eden.MIDST[2] + math.sin(angle) * out
		local bush = i % 4 == 0 and out > 15
		local open = Eden.shore(x, z) > 2.4 and from(Eden.SPAWN, x, z) > 3 and from(Eden.LIFE, x, z) > 2.5 and from(Eden.KNOWLEDGE, x, z) > 2.5
		open = open and not Eden.inPlot(x, z, 0.5)
		for _, lookout in Eden.LOOKOUTS do
			open = open and from(lookout.at, x, z) > 2.5
		end
		if open then
			table.insert(spots, { at = { x, z }, bush = bush })
		end
	end
	return spots
end

-- Reeds stand at the water's edge.
function Eden.reeds(): { At }
	local reeds: { At } = {}
	for i, curve in curves do
		for k = 3, #curve.points - 2, if i == 1 then 3 else 4 do
			local p, q = curve.points[k], curve.points[k + 1]
			local dx, dz = q[1] - p[1], q[2] - p[2]
			local length = math.sqrt(dx * dx + dz * dz)
			local side = if chance(i * 50 + k) > 0.5 then 1 else -1
			local out = curve.half + 0.5
			local x, z = p[1] - dz / length * out * side, p[2] + dx / length * out * side
			local open = math.max(math.abs(x), math.abs(z)) < 64
			for _, crossing in Eden.CROSSINGS do
				open = open and from(crossing.from, x, z) > 4 and from(crossing.to, x, z) > 4
			end
			local shore = Eden.shore(x, z)
			if open and shore > 0 and shore < 1.2 then
				table.insert(reeds, { x, z })
			end
		end
	end
	return reeds
end

-- The tree or vine close enough to hide behind, or nil.
local trees: { Plant }? = nil
function Eden.cover(x: number, z: number): number?
	local all = trees or Eden.plants()
	trees = all
	for i, plant in all do
		if from(plant.at, x, z) < 2.4 then
			return i
		end
	end
	return nil
end

-- Places along the rivers where the water is heard.
function Eden.sounds(): { At }
	local places: { At } = {}
	for _, curve in curves do
		for _, p in curve.points do
			local apart = math.max(math.abs(p[1]), math.abs(p[2])) < Eden.HALF
			for _, q in places do
				apart = apart and from(q, p[1], p[2]) > 22
			end
			if apart then
				table.insert(places, p)
			end
		end
	end
	return places
end

-- The middles of the stepping stones.
function Eden.stones(): { At }
	local stones: { At } = {}
	for _, crossing in Eden.CROSSINGS do
		local a, b = crossing.from, crossing.to
		local length = from(a, b[1], b[2])
		local count = math.ceil(length / 1.45)
		for i = 0, count do
			local t = i / count
			local x, z = a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t
			if Eden.height(x, z) < 0.35 then
				table.insert(stones, { x, z })
			end
		end
	end
	return stones
end

return Eden
