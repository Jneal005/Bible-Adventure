--!strict
-- What the tent dwellers of GEN 12 onward have about them, shared by every land
-- they camp in: black goat-hair tents, hearths, wells, altars of fieldstones,
-- loads for the road and great trees. Historical context: period guide, Part 2.
-- Pure, in metres, drawn round the point a Shapes kit has begun at.

local Camp = {}

local FRONT, RIDGE, BACK, DEEP = 1.95, 2.45, 1.6, 2.1 -- heights of the roof, and half its depth

local function slope(kit: any, wide: number, from: { number }, to: { number }, color: string, more: any?)
	local dy, dz = to[1] - from[1], to[2] - from[2]
	local long = math.sqrt(dy * dy + dz * dz)
	kit.add("Block", { wide, long + 0.03, 0.06 }, { 0, (from[1] + to[1]) / 2, (from[2] + to[2]) / 2 }, color, { axis = { 0, dy / long, dz / long }, collide = more })
end

-- The tent's ropes run to pegs at these places; "left" and "right" ends too.
Camp.PEGS = { { -2.7, 3.7 }, { 2.7, 3.7 }, { -2.7, -3.7 }, { 2.7, -3.7 } }
function Camp.rope(kit: any, n: number)
	local at = Camp.PEGS[n]
	local side = if at[2] > 0 then 1 else -1
	kit.rod({ at[1], if side > 0 then FRONT else BACK, side * DEEP }, { at[1], 0.12, at[2] }, 0.018, "straw", true)
	kit.rod({ at[1], -0.1, at[2] + side * 0.06 }, { at[1], 0.28, at[2] - side * 0.04 }, 0.035, "wood", true)
end

-- A standing tent, open to +Z: strips of woven goat hair over three rows of
-- poles, hanging walls, and a woven curtain between its two rooms.
function Camp.tent(kit: any, seed: number, bare: boolean?)
	local wide = 6.2
	for k = 0, 2 do -- woven strips sewn side by side, sagging a little between the poles
		local a, b = k / 3, (k + 1) / 3
		local sag = function(t: number): number
			return 0.16 * math.sin(t * math.pi)
		end
		local shade = if (k + seed) % 2 == 0 then "tent" else "tentLight"
		slope(kit, wide, { RIDGE + (FRONT - RIDGE) * a - sag(a), DEEP * a }, { RIDGE + (FRONT - RIDGE) * b - sag(b), DEEP * b }, shade, true)
		slope(kit, wide, { RIDGE + (BACK - RIDGE) * a - sag(a), -DEEP * a }, { RIDGE + (BACK - RIDGE) * b - sag(b), -DEEP * b }, shade, true)
	end
	for _, x in { -2.75, 0, 2.75 } do
		kit.rod({ x, 0, DEEP }, { x, FRONT, DEEP }, 0.045, "wood")
		kit.rod({ x, 0, 0 }, { x, RIDGE + 0.06, 0 }, 0.055, "wood")
		kit.rod({ x, 0, -DEEP }, { x, BACK, -DEEP }, 0.045, "wood")
	end
	kit.add("Block", { wide - 0.1, BACK - 0.05, 0.07 }, { 0, BACK / 2 - 0.02, -DEEP }, "tentLight", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.07, 1.65, DEEP * 2 - 0.1 }, { side * (wide / 2 - 0.08), 0.8, 0 }, "tentLight", { collide = true })
		kit.add("Block", { 0.08, 0.14, DEEP * 2 - 0.08 }, { side * (wide / 2 - 0.08), 1.32, 0 }, ({ "red", "yellow", "indigo" })[seed % 3 + 1])
	end
	for k = 0, 2 do -- the curtain between the rooms, in bands of colour
		kit.add("Block", { 0.06, 0.62, DEEP * 1.9 }, { 0.3, 0.32 + k * 0.6, 0 }, ({ "red", "yellow", "indigo", "redPale", "cloth" })[(seed + k) % 5 + 1])
	end
	if seed % 2 == 0 then -- one side shut, for the family
		kit.add("Block", { 2.65, FRONT - 0.1, 0.06 }, { 1.65, FRONT / 2 - 0.03, DEEP - 0.04 }, "tent", { collide = true })
	else -- or rolled up under the eaves
		kit.rod({ 0.4, FRONT - 0.1, DEEP }, { 2.9, FRONT - 0.1, DEEP }, 0.09, "tent")
	end
	if not bare then
		kit.add("Block", { 2.5, 0.05, 2.6 }, { -1.5, 0.04, 0.1 }, if seed % 3 == 0 then "red" else "indigo")
		kit.add("Block", { 1.9, 0.06, 2.0 }, { -1.5, 0.05, 0.1 }, if seed % 3 == 1 then "yellow" else "redPale")
		kit.ball({ 0.75, 0.34, 0.45 }, { -2.3, 0.2, -1.2 }, "yellow")
		kit.ball({ 0.7, 0.32, 0.45 }, { -1.4, 0.2, -1.35 }, "redPale")
		Camp.jar(kit, -0.4, -1.5, 0.9)
		Camp.jar(kit, -0.2, -0.9, 0.65)
	end
	for n in Camp.PEGS do
		if not bare then
			Camp.rope(kit, n)
		end
	end
end

-- The same tent with its ropes off and poles out: cloth on the ground.
function Camp.flat(kit: any)
	for k = 0, 2 do
		kit.add("Block", { 6, 0.09, 1.25 }, { 0.1 * kit.uneven(k), 0.06 + k % 2 * 0.03, -1.2 + k * 1.2 }, if k % 2 == 0 then "tent" else "tentLight")
	end
	for k = 0, 5 do
		kit.ball({ 1.3, 0.3, 0.8 }, { -2.2 + k * 0.9, 0.1, 0.9 * kit.uneven(k + 3) }, if k % 2 == 0 then "tentLight" else "tent")
	end
	Camp.poles(kit, 0, 2.8)
end
function Camp.poles(kit: any, x: number, z: number)
	for k = -2, 2 do
		kit.rod({ x - 1.2, 0.07 + k % 2 * 0.06, z + k * 0.09 }, { x + 1.2, 0.07 + k % 2 * 0.06, z + k * 0.1 }, 0.05, "wood")
	end
end
-- Rolled up and tied, ready to be loaded.
function Camp.roll(kit: any, x: number, z: number)
	kit.rod({ x - 0.9, 0.26, z }, { x + 0.9, 0.26, z }, 0.26, "tent")
	for _, side in { -1, 1 } do
		kit.add("Cylinder", { 0.56, 0.07, 0.56 }, { x + side * 0.5, 0.26, z }, "straw", { axis = { 1, 0, 0 } })
	end
end

function Camp.jar(kit: any, x: number, z: number, size: number)
	kit.ball({ 0.55 * size, 0.7 * size, 0.55 * size }, { x, 0.33 * size, z }, "brickDark")
	kit.add("Cylinder", { 0.28 * size, 0.2 * size, 0.28 * size }, { x, 0.7 * size, z }, "brick")
end
function Camp.sack(kit: any, x: number, z: number, color: string)
	kit.ball({ 0.6, 0.62, 0.5 }, { x, 0.27, z }, color)
	kit.ball({ 0.26, 0.2, 0.24 }, { x, 0.6, z }, color)
end

function Camp.hearth(kit: any, lit: boolean)
	for k = 0, 7 do
		local a = k * math.pi / 4
		kit.ball({ 0.34, 0.24, 0.3 }, { math.cos(a) * 0.62, 0.06, math.sin(a) * 0.62 }, if k % 2 == 0 then "rock" else "rockDark")
	end
	for k = 0, 2 do
		kit.rod({ math.cos(k * 2.1) * 0.45, 0.05, math.sin(k * 2.1) * 0.45 }, { -math.cos(k * 2.1) * 0.1, 0.35, 0 }, 0.05, "barkDark", true)
	end
	if lit then
		for k = 0, 2 do
			kit.add("Ball", { 0.34 - k * 0.09, 0.5 - k * 0.08, 0.34 - k * 0.09 }, { 0, 0.32 + k * 0.17, 0 }, if k == 0 then "flame" else "flameLight", { name = "Fire" })
		end
	end
end

-- A grinding stone: the flat lower stone and the hand stone.
function Camp.quern(kit: any, x: number, z: number)
	kit.ball({ 0.5, 0.22, 0.8 }, { x, 0.09, z }, "rock")
	kit.ball({ 0.42, 0.14, 0.2 }, { x, 0.23, z + 0.05 }, "rockDark")
	kit.ball({ 0.3, 0.05, 0.3 }, { x, 0.04, z + 0.5 }, "cloth")
end

-- A well with a stone rim and a stone trough beside it.
function Camp.well(kit: any)
	for row = 0, 1 do
		for i = 1, 14 do
			local a = (i + row * 0.5) * math.pi * 2 / 14
			kit.ball({ 0.52, 0.4, 0.46 }, { math.cos(a) * 1.05, 0.16 + row * 0.32, math.sin(a) * 1.05 }, if (i + row) % 3 == 0 then "stoneDark" else "stone")
		end
	end
	kit.add("Cylinder", { 1.7, 0.02, 1.7 }, { 0, 0.5, 0 }, "lurk")
	kit.add("Cylinder", { 2.4, 0.9, 2.4 }, { 0, 0.4, 0 }, "stone", { hidden = true, collide = true })
	kit.chain({ { 0.9, 0.62, 0.2 }, { 1.2, 0.5, 0.5 }, { 1.35, 0.1, 0.8 } }, 0.03, { "straw" })
	kit.ball({ 0.34, 0.36, 0.34 }, { 1.42, 0.18, 1.0 }, "leather")
end
function Camp.trough(kit: any, x: number, z: number, long: number)
	kit.add("Block", { long, 0.16, 0.9 }, { x, 0.1, z }, "stoneDark", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { long, 0.46, 0.16 }, { x, 0.25, z + side * 0.4 }, "stone", { collide = true })
		kit.add("Block", { 0.16, 0.46, 0.7 }, { x + side * (long / 2 - 0.08), 0.25, z }, "stone")
	end
end

-- An altar of fieldstones as they were found, none cut. "courses" from 1 to 3:
-- how far it has been built.
function Camp.altar(kit: any, courses: number, seed: number)
	for row = 0, courses - 1 do
		local rx, rz = 0.95 - row * 0.08, 0.7 - row * 0.06
		for i = 0, 10 do
			local a = (i + row * 0.5) * math.pi * 2 / 11
			local w = 0.5 + 0.1 * kit.uneven(seed + i + row * 11)
			kit.ball({ w, 0.36, w * 0.9 }, { math.cos(a) * rx, 0.15 + row * 0.3, math.sin(a) * rz }, if (i + row) % 3 == 0 then "rockDark" elseif (i + row) % 3 == 1 then "rock" else "stoneDark")
		end
		kit.ball({ 1.6, 0.34, 1.1 }, { 0, 0.14 + row * 0.3, 0 }, "rock")
	end
	kit.add("Block", { 1.9, courses * 0.3, 1.4 }, { 0, courses * 0.15, 0 }, "rock", { hidden = true, collide = true })
end

-- A great old oak or terebinth: "the plain of Moreh" and "the plain of Mamre"
-- are drawn with such trees (Creative reconstruction).
function Camp.greatTree(kit: any, s: number, seed: number)
	for k = 0, 5 do
		local a = k * 1.05 + seed
		kit.rod({ math.cos(a) * 1.0 * s, 0, math.sin(a) * 1.0 * s }, { math.cos(a) * 0.3 * s, 0.9 * s, math.sin(a) * 0.3 * s }, 0.17 * s, if k % 2 == 0 then "bark" else "barkDark", true)
	end
	kit.add("Cylinder", { 1.1 * s, 2.9 * s, 1.1 * s }, { 0, 1.45 * s, 0 }, "barkDark", { collide = true })
	for k = 0, 5 do
		local a = k * 1.05 + seed * 2
		local x, z = math.cos(a) * 2.3 * s, math.sin(a) * 2.3 * s
		local high = (4.2 + 0.4 * kit.uneven(seed + k)) * s
		kit.rod({ 0, 2.6 * s, 0 }, { x * 0.8, high - 0.5 * s, z * 0.8 }, 0.2 * s, "bark", true)
		kit.ball({ 3.1 * s, 2.0 * s, 3.1 * s }, { x, high, z }, "leafDark")
		kit.ball({ 2.5 * s, 1.5 * s, 2.5 * s }, { x * 1.05, high + 0.5 * s, z * 1.05 }, if k % 2 == 0 then "leaf" else "carobLeaf")
	end
	kit.ball({ 4 * s, 2.4 * s, 4 * s }, { 0, 5.1 * s, 0 }, "leaf")
	kit.ball({ 2.6 * s, 1.5 * s, 2.6 * s }, { 0.4 * s, 5.8 * s, 0.2 * s }, "leafLight")
end

-- A tamarisk: several stems and feathery, grey-green branches (GEN 21:33 says only
-- "a grove"; the Hebrew word names this tree).
function Camp.tamarisk(kit: any, s: number, seed: number)
	for k = 0, 3 do
		local a = k * 1.57 + seed
		local x, z = math.cos(a) * 0.9 * s, math.sin(a) * 0.9 * s
		kit.rod({ x * 0.15, 0, z * 0.15 }, { x, 2.3 * s, z }, 0.1 * s, if k % 2 == 0 then "barkDark" else "bark", true)
		kit.ball({ 1.7 * s, 1.9 * s, 1.7 * s }, { x * 1.2, 2.8 * s, z * 1.2 }, if k % 2 == 0 then "leafDark" else "grass")
		kit.ball({ 0.9 * s, 1.5 * s, 0.9 * s }, { x * 2, 2.2 * s, z * 2 }, "grass")
	end
	kit.ball({ 1.9 * s, 1.8 * s, 1.9 * s }, { 0, 3.5 * s, 0 }, "leaf")
	kit.add("Cylinder", { 0.6 * s, 2 * s, 0.6 * s }, { 0, s, 0 }, "bark", { hidden = true, collide = true })
end

-- A ring of heaped thorn branches, open to the north, "r" metres across half.
function Camp.fold(kit: any, r: number)
	local count = math.ceil(r * 3.3)
	for k = 0, count do
		local a = -math.pi / 2 + math.rad(24) + k / count * math.rad(312)
		local x, z = math.cos(a) * r, math.sin(a) * r
		for j = 0, 2 do
			kit.ball({ 1.1, 0.62 + 0.12 * kit.uneven(k + j), 1.0 }, { x + (j % 2 - 0.5) * 0.8, 0.24 + j // 2 * 0.36, z + (j // 2 - 0.5) * 0.4 }, if (j + k) % 3 == 0 then "thornLight" elseif (j + k) % 3 == 1 then "thorn" else "straw")
		end
		for j = 0, 2 do
			local b = j * 2.1 + k
			kit.rod({ x, 0.2, z }, { x + math.cos(b) * 0.85, 0.85 + 0.2 * kit.uneven(k + j), z + math.sin(b) * 0.8 }, 0.028, "barkDark", true)
		end
		kit.add("Cylinder", { 1.4, 1.6, 1.4 }, { x, 0.8, z }, "wood", { hidden = true, collide = true })
	end
end

-- A walled town seen from outside, its gate to +X. "long" is how far it runs
-- along Z. Nobody goes in, so only the wall and the roofs behind it are drawn.
function Camp.town(kit: any, long: number, high: number, seed: number)
	local half = long / 2
	for _, side in { -1, 1 } do
		local span = half - 2
		kit.add("Block", { 2, high, span }, { 0, high / 2, side * (2 + span / 2) }, "brickDark", { collide = true })
		kit.add("Block", { 2.3, 0.3, span }, { 0, high * 0.3, side * (2 + span / 2) }, "brick")
		for k = 0, math.floor(span / 1.6) - 1 do -- the parapet
			kit.add("Block", { 0.5, 0.6, 0.9 }, { 0.75, high + 0.3, side * (2.8 + k * 1.6) }, "brickDark")
		end
		for k = 0, math.floor(span / 11) do
			kit.add("Block", { 3.2, high + 1.2, 3.2 }, { 0.4, (high + 1.2) / 2, side * math.min(3.4 + k * 11, half - 1.6) }, "brick", { collide = true })
			kit.add("Block", { 3.5, 0.35, 3.5 }, { 0.4, high + 1.3, side * math.min(3.4 + k * 11, half - 1.6) }, "roofTan")
		end
	end
	kit.add("Block", { 2, high - 3, 4 }, { 0, 3 + (high - 3) / 2, 0 }, "brickDark")
	kit.add("Block", { 0.4, 3, 3.6 }, { -0.4, 1.5, 0 }, "timberDark", { collide = true })
	for k = -1, 1 do
		kit.add("Block", { 0.5, 2.9, 0.12 }, { -0.3, 1.45, k * 1.15 }, "bark")
	end
	for k = 0, math.floor(long / 5) do -- roofs inside
		local w = 4 + 1.5 * kit.uneven(seed + k)
		local tall = high + 0.8 + 1.6 * math.abs(kit.uneven(seed * 3 + k))
		kit.add("Block", { w, tall, 4.2 }, { -5 - 5 * math.abs(kit.uneven(k + seed * 5)), tall / 2, -half + 2 + k * 5 }, if k % 3 == 0 then "plaster" elseif k % 3 == 1 then "brick" else "brickDark")
		kit.add("Block", { w + 0.3, 0.25, 4.5 }, { -5 - 5 * math.abs(kit.uneven(k + seed * 5)), tall, -half + 2 + k * 5 }, "roofTan")
	end
end

return Camp
