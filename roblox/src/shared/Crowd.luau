--!strict
-- A great company of people, flocks and herds (EXO 12:37-38). Each one is only a
-- few plain shapes, so that a hundred can walk on a phone or an Xbox at once.
-- This says who is in it and where each belongs; client/Crowds draws it.

export type Shape = { shape: string, size: { number }, at: { number }, color: string, joint: string?, small: boolean? }
export type Member = { kind: string, tall: number, shapes: { Shape }, row: number, side: number, spot: { number }, phase: number }

local Crowd = {}
Crowd.ROW = 1.5 -- metres from one row to the next on the march
Crowd.ARM = 1.24 -- the height the arms swing from
Crowd.LEG = 0.34
Crowd.MOST = 140 -- in one company

local ROBES = { "cloth", "redPale", "bluePale", "woolTan", "indigo", "linenShade", "yellow", "woolLight", "red" }
local SCARVES = { "cloth", "woolLight", "indigoLight", "redPale", "linen", "wool", "doorBlue" }
local SKINS = { "skin3", "skin4", "skin5", "skin4", "skin5", "skin6" }

local function uneven(n: number): number -- the same for the same number, between 0 and 1
	local x = math.sin(n * 12.9898 + 4.137) * 43758.5453
	return x - math.floor(x)
end
local function pick(list: { string }, n: number): string
	return list[1 + math.floor(uneven(n) * #list) % #list]
end

local DARK = { "woolDark", "coat", "oxDark", "leather", "wool" } -- Amalek, so that nobody mistakes the lines
local function person(i: number, torch: boolean, child: boolean, who: string?): { Shape }
	local robes = if who == "amalek" then DARK else ROBES
	local robe, scarf, skin = pick(robes, i * 3.1), pick(if who == "amalek" then DARK else SCARVES, i * 5.7), pick(SKINS, i * 7.3)
	local woman = not who and uneven(i * 9.1) > 0.5
	local list: { Shape } = {
		{ shape = "Cylinder", size = { 0.5, 0.95, 0.5 }, at = { 0, 0.72, 0 }, color = robe },
		{ shape = "Ball", size = { 0.52, 0.52, 0.52 }, at = { 0, 1.16, 0 }, color = robe },
		{ shape = "Ball", size = { 0.31, 0.31, 0.31 }, at = { 0, 1.5, 0.03 }, color = skin },
		{ shape = "Ball", size = { 0.36, 0.36, 0.36 }, at = { 0, 1.55, -0.04 }, color = if child and not woman then "hair" else scarf },
		{ shape = "Block", size = { 0.12, 0.34, 0.2 }, at = { -0.11, 0.17, 0.03 }, color = skin, joint = "legA", small = true },
		{ shape = "Block", size = { 0.12, 0.34, 0.2 }, at = { 0.11, 0.17, 0.03 }, color = skin, joint = "legB", small = true },
		{ shape = "Cylinder", size = { 0.13, 0.58, 0.13 }, at = { -0.31, 0.95, 0 }, color = robe, joint = "armA" },
		{ shape = "Cylinder", size = { 0.13, 0.58, 0.13 }, at = { 0.31, 0.95, 0 }, color = robe, joint = if torch then "armUp" else "armB" },
	}
	for _, side in { -0.06, 0.06 } do
		table.insert(list, { shape = "Ball", size = { 0.05, 0.05, 0.05 }, at = { side, 1.51, 0.175 }, color = "hoof", small = true })
	end
	if torch then
		table.insert(list, { shape = "Cylinder", size = { 0.07, 0.6, 0.07 }, at = { 0.31, 0.5, 0 }, color = "wood", joint = "armUp" })
		table.insert(list, { shape = "Ball", size = { 0.26, 0.26, 0.26 }, at = { 0.31, 0.16, 0 }, color = "flameLight", joint = "armUp" })
	end
	if who then -- a spear or a staff
		table.insert(list, { shape = "Cylinder", size = { 0.05, 1.7, 0.05 }, at = { 0.31, 0.95, 0.12 }, color = "wood", joint = "armB" })
	end
	if not child then
		if woman then
			table.insert(list, { shape = "Ball", size = { 0.4, 0.4, 0.4 }, at = { 0, 1.28, -0.12 }, color = scarf })
		else
			table.insert(list, { shape = "Ball", size = { 0.2, 0.2, 0.2 }, at = { 0, 1.38, 0.11 }, color = if uneven(i * 2.3) > 0.75 then "dove" else "hair", small = true })
		end
		local load = if who then 1 else uneven(i * 11.9)
		if load < 0.22 then -- a bundle on the back
			table.insert(list, { shape = "Ball", size = { 0.55, 0.55, 0.55 }, at = { 0, 1.05, -0.36 }, color = pick(ROBES, i * 13) })
		elseif load < 0.42 and woman then -- or on the head
			table.insert(list, { shape = "Cylinder", size = { 0.46, 0.24, 0.46 }, at = { 0, 1.84, 0 }, color = "straw" })
		end
	end
	return list
end

local SIZES = { ox = 1.5, donkey = 1.25, sheep = 0.85, goat = 0.85 }
local COATS = { ox = { "ox", "oxDark", "coatLight" }, donkey = { "donkey" }, sheep = { "cloth", "cloth", "woolTan" }, goat = { "woolDark", "coat", "hair" } }
local function beast(kind: string, i: number): { Shape }
	local s = SIZES[kind]
	local coat = pick(COATS[kind], i * 3)
	local face = if kind == "sheep" then "woolDark" else coat
	local up = if kind == "donkey" then 0.28 else 0.1
	local list: { Shape } = {
		{ shape = "Ball", size = { 0.58 * s, 0.58 * s, 0.58 * s }, at = { 0, 0.62 * s, 0.2 * s }, color = coat },
		{ shape = "Ball", size = { 0.6 * s, 0.6 * s, 0.6 * s }, at = { 0, 0.63 * s, -0.16 * s }, color = coat },
		{ shape = "Ball", size = { 0.32 * s, 0.32 * s, 0.32 * s }, at = { 0, (0.76 + up) * s, 0.6 * s }, color = face },
		{ shape = "Block", size = { 0.17 * s, 0.15 * s, 0.26 * s }, at = { 0, (0.7 + up) * s, 0.76 * s }, color = face },
		{ shape = "Block", size = { (if kind == "sheep" then 0.5 else 0.34) * s, 0.07 * s, 0.07 * s }, at = { 0, (0.92 + up) * s, 0.54 * s }, color = if kind == "ox" or kind == "goat" then "horn" else face, small = true },
	}
	for k, at in { { -0.17, 0.28 }, { 0.17, -0.28 }, { 0.17, 0.28 }, { -0.17, -0.28 } } do
		table.insert(list, { shape = "Block", size = { 0.11 * s, 0.4 * s, 0.11 * s }, at = { at[1] * s, 0.2 * s, at[2] * s }, color = "hoof", joint = if k < 3 then "legA" else "legB" })
	end
	return list
end

-- "All the horses and chariots of Pharaoh" (EXO 14:9): a pair, a light car and a driver.
local function chariot(i: number): { Shape }
	local coat = pick({ "coat", "coatLight", "woolDark", "oxDark" }, i * 3)
	local list: { Shape } = {
		{ shape = "Block", size = { 1, 0.1, 0.8 }, at = { 0, 0.5, -1 }, color = "timber" },
		{ shape = "Block", size = { 1, 0.62, 0.08 }, at = { 0, 0.85, -0.6 }, color = if i % 2 == 0 then "red" else "gold" },
		{ shape = "Block", size = { 0.07, 0.07, 2.2 }, at = { 0, 0.72, 0.4 }, color = "timberDark" },
		{ shape = "Cylinder", size = { 0.42, 0.85, 0.42 }, at = { 0, 1, -1 }, color = "linen" },
		{ shape = "Ball", size = { 0.32, 0.32, 0.32 }, at = { 0, 1.6, -0.98 }, color = "skin5" },
		{ shape = "Ball", size = { 0.37, 0.37, 0.37 }, at = { 0, 1.66, -1.04 }, color = "hair" },
	}
	for _, side in { -1, 1 } do
		table.insert(list, { shape = "Wheel", size = { 0.1, 1, 1 }, at = { side * 0.6, 0.5, -1.1 }, color = "timberDark" })
		local x = side * 0.36
		table.insert(list, { shape = "Ball", size = { 0.6, 0.6, 0.6 }, at = { x, 1, 1.5 }, color = coat })
		table.insert(list, { shape = "Block", size = { 0.46, 0.5, 1 }, at = { x, 1, 1.1 }, color = coat })
		table.insert(list, { shape = "Block", size = { 0.2, 0.7, 0.26 }, at = { x, 1.4, 1.72 }, color = coat })
		table.insert(list, { shape = "Block", size = { 0.2, 0.22, 0.5 }, at = { x, 1.72, 1.92 }, color = coat })
		table.insert(list, { shape = "Block", size = { 0.3, 0.8, 0.12 }, at = { x, 0.4, 1.5 }, color = coat, joint = "legA" })
		table.insert(list, { shape = "Block", size = { 0.3, 0.8, 0.12 }, at = { x, 0.4, 0.7 }, color = coat, joint = "legB" })
	end
	return list
end

-- How far along the line someone stands; "gap" metres are left open in its middle
-- for the player to fight in.
local function parted(place: number, gap: number?): number
	return place * 1.7 + (if place < 0 then -0.5 else 0.5) * (gap or 0)
end

-- Who is in a company. "herds" is the share of it that is animals, who come last;
-- "wide" is how many metres across it walks; "torches" is for a night march.
function Crowd.members(spec: any): { Member }
	local count = math.min(spec.count, Crowd.MOST)
	local herds = math.floor(count * (spec.herds or 0))
	local across = math.max(1, math.floor((spec.wide or 6) / 1.3))
	local seed = spec.seed or 1
	local list: { Member } = {}
	for i = 1, count do
		local n = seed * 1000 + i
		if spec.who == "chariot" then -- they need far more room
			local a, reach = i * 2.399963, 3 * math.sqrt(i - 0.5)
			list[i] = {
				kind = "chariot", tall = 1, shapes = chariot(n),
				row = math.floor((i - 1) / across) * 3.6 + uneven(n * 4.3),
				side = ((i - 1) % across - (across - 1) / 2) * 3 + (uneven(n * 6.1) - 0.5),
				spot = { math.cos(a) * reach, math.sin(a) * reach * (spec.long or 1) }, phase = uneven(n * 8.8) * math.pi * 2,
			}
			continue
		end
		local beastly = i > count - herds
		local child = not beastly and not spec.who and uneven(n * 1.7) > 0.78
		local kind = if beastly then pick({ "sheep", "sheep", "goat", "sheep", "ox", "donkey" }, n) elseif child then "child" else "person"
		local reach = 0.95 * math.sqrt(i - 0.5) * (spec.loose or 1)
		local a = i * 2.399963
		list[i] = {
			kind = kind,
			tall = if child then 0.6 + 0.18 * uneven(n * 2.9) elseif beastly then 1 else 0.94 + 0.14 * uneven(n * 2.9),
			shapes = if beastly then beast(kind, n) else person(n, spec.torches == true and not child and i % 3 == 0, child, spec.who),
			row = math.floor((i - 1) / across) + 0.5 * uneven(n * 4.3),
			side = ((i - 1) % across - (across - 1) / 2) * 1.3 + 0.5 * (uneven(n * 6.1) - 0.5),
			spot = if spec.ranks -- in a line across the valley, "ranks" deep
				then { ((i - 1) % spec.ranks - (spec.ranks - 1) / 2) * 1.7 + uneven(n * 4.3) - 0.5, parted((i - 1) // spec.ranks - (count / spec.ranks - 1) / 2, spec.gap) + uneven(n * 6.1) - 0.5 }
				else { math.cos(a) * reach * (spec.long or 1), math.sin(a) * reach },
			phase = uneven(n * 8.8) * math.pi * 2,
		}
	end
	return list
end

-- A place so many metres along a path. Before its start the line goes straight on
-- backwards, and nobody goes past its end.
function Crowd.along(path: { { number } }, way: number): (number, number)
	for k = 2, #path do
		local a, b = path[k - 1], path[k]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local length = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
		if way <= length or k == #path then
			local t = math.min(1, way / length)
			return a[1] + dx * t, a[2] + dz * t
		end
		way -= length
	end
	return path[1][1], path[1][2]
end

function Crowd.length(path: { { number } }): number
	local total = 0
	for k = 2, #path do
		total += math.sqrt((path[k][1] - path[k - 1][1]) ^ 2 + (path[k][2] - path[k - 1][2]) ^ 2)
	end
	return total
end

-- How far along a path the nearest point to somewhere is.
function Crowd.nearest(path: { { number } }, x: number, z: number): number
	local best, found, before = math.huge, 0, 0
	for k = 2, #path do
		local a, b = path[k - 1], path[k]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local length = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
		local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (length * length), 0, 1)
		local gap = (a[1] + dx * t - x) ^ 2 + (a[2] + dz * t - z) ^ 2
		if gap < best then
			best, found = gap, before + t * length
		end
		before += length
	end
	return found
end

-- Where a member is when the front of the march has come "front" metres: x, z and
-- the way they face. With "loop" the company never ends: whoever leaves at the far
-- end comes again. Nothing is returned for x while they are out of the land.
function Crowd.place(member: Member, path: { { number } }, front: number, loop: boolean?, rows: number): (number?, number, number, number)
	local length = Crowd.length(path)
	local way = front - member.row * Crowd.ROW
	if loop then
		way %= math.max(length, rows * Crowd.ROW)
		if way > length then
			return nil, 0, 0, 0
		end
	else
		way = math.min(way, length - member.row * Crowd.ROW)
	end
	local ax, az = Crowd.along(path, way - 1.2)
	local bx, bz = Crowd.along(path, math.min(way + 1.2, length))
	local x, z = Crowd.along(path, way)
	local dx, dz = bx - ax, bz - az
	local d = math.max(0.001, math.sqrt(dx * dx + dz * dz))
	dx, dz = dx / d, dz / d
	return x - dz * member.side, z + dx * member.side, dx, dz
end

return Crowd
