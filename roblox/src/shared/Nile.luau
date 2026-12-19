--!strict
-- Shapes of Egyptian building, shared by the lands of GEN 39-50: whitewashed
-- walls with a painted band, lotus columns, doorways, stairs and shelves.
-- Historical context (period guide, Part 2); original drawing. Pure, in metres.

local Nile = {}

-- A wall between two corners that share an x or a z.
function Nile.wall(kit: any, x0: number, z0: number, x1: number, z1: number, high: number, thick: number, color: string?, band: boolean?)
	local w, d = math.abs(x1 - x0) + thick, math.abs(z1 - z0) + thick
	local x, z = (x0 + x1) / 2, (z0 + z1) / 2
	kit.add("Block", { w, high, d }, { x, high / 2, z }, color or "lime", { collide = true })
	kit.add("Block", { w + 0.12, 0.18, d + 0.12 }, { x, high + 0.05, z }, "limeShade")
	if band then
		kit.add("Block", { w + 0.03, 0.16, d + 0.03 }, { x, high - 0.55, z }, "turquoise")
		kit.add("Block", { w + 0.03, 0.08, d + 0.03 }, { x, high - 0.76, z }, "red")
	end
end

function Nile.column(kit: any, x: number, z: number, high: number, size: number?, color: string?)
	local s = size or 1
	kit.add("Cylinder", { 0.8 * s, 0.22, 0.8 * s }, { x, 0.11, z }, "stone", { collide = true })
	kit.add("Cylinder", { 0.46 * s, high - 0.9 * s, 0.46 * s }, { x, (high - 0.9 * s) / 2 + 0.2, z }, color or "red", { collide = true })
	for k = 0, 2 do
		kit.add("Cylinder", { 0.5 * s, 0.08 * s, 0.5 * s }, { x, high - (1.0 - k * 0.12) * s, z }, if k % 2 == 0 then "yellow" else "turquoise")
	end
	kit.ball({ 0.72 * s, 0.9 * s, 0.72 * s }, { x, high - 0.4 * s, z }, "turquoise") -- a closed lotus bud
	kit.add("Block", { 0.62 * s, 0.16, 0.62 * s }, { x, high - 0.03, z }, "limeShade")
end

-- A painted doorway in a wall of the given height. "along" is the axis of the wall.
function Nile.door(kit: any, x: number, z: number, wide: number, high: number, wall: number, along: string)
	local function block(size: { number }, at: { number }, color: string)
		if along == "x" then
			kit.add("Block", { size[3], size[2], size[1] }, { x + at[3], at[2], z + at[1] }, color)
		else
			kit.add("Block", size, { x + at[1], at[2], z + at[3] }, color)
		end
	end
	block({ 0.7, wall - high, wide }, { 0, high + (wall - high) / 2, 0 }, "lime")
	block({ 0.84, 0.28, wide + 0.5 }, { 0, high + 0.02, 0 }, "red")
	for _, side in { -1, 1 } do
		block({ 0.84, high, 0.24 }, { 0, high / 2, side * (wide / 2 - 0.1) }, "red")
	end
end

-- A stair going toward -Z, from the ground to "high".
function Nile.stair(kit: any, x: number, z: number, wide: number, high: number)
	local n = math.ceil(high / 0.28)
	for k = 1, n do
		kit.add("Block", { wide, high * k / n, 0.5 }, { x, high * k / n / 2, z - (k - 1) * 0.5 }, if k % 2 == 0 then "limeShade" else "lime", { collide = true })
	end
	return n * 0.5
end

-- Painted reeds and lotus on a wall that runs along x.
function Nile.painted(kit: any, x: number, z: number, count: number, apart: number)
	for k = 0, count - 1 do
		for j = -1, 1 do
			local px = x + k * apart + j * 0.28
			kit.add("Block", { 0.07, 1.5, 0.04 }, { px, 1.1, z }, "leafDark")
			kit.ball({ 0.22, 0.4, 0.06 }, { px, 1.95, z }, if j == 0 then "red" else "turquoise")
		end
	end
end

-- Shelves of papyrus rolls against a wall, open toward +Z.
function Nile.shelf(kit: any, x: number, z: number)
	kit.add("Block", { 2.4, 1.9, 0.12 }, { x, 0.95, z - 0.2 }, "timberDark")
	for row = 0, 2 do
		kit.add("Block", { 2.4, 0.08, 0.5 }, { x, 0.4 + row * 0.6, z }, "timber")
		for k = 0, 6 do
			kit.add("Cylinder", { 0.15, 0.42, 0.15 }, { x - 0.96 + k * 0.32, 0.53 + row * 0.6, z + 0.02 }, if (k + row) % 3 == 0 then "straw" else "cloth", { axis = { 0, 0, 1 } })
		end
	end
end

-- A scribe's place: a mat, a palette with red and black, and a roll begun.
function Nile.desk(kit: any, x: number, z: number)
	kit.add("Block", { 1.5, 0.04, 1.2 }, { x, 0.03, z }, "straw")
	kit.add("Block", { 1.3, 0.1, 0.6 }, { x, 0.42, z - 0.8 }, "timber")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.1, 0.38, 0.5 }, { x + side * 0.55, 0.2, z - 0.8 }, "timberDark")
	end
	kit.add("Block", { 0.7, 0.02, 0.4 }, { x - 0.1, 0.48, z - 0.8 }, "cloth")
	kit.add("Block", { 0.12, 0.04, 0.42 }, { x + 0.45, 0.49, z - 0.8 }, "bark")
	kit.add("Cylinder", { 0.07, 0.03, 0.07 }, { x + 0.45, 0.52, z - 0.92 }, "red")
	kit.add("Cylinder", { 0.07, 0.03, 0.07 }, { x + 0.45, 0.52, z - 0.82 }, "pitch")
end

-- A chair for a great man, facing -X, on a step of its own.
function Nile.seat(kit: any, x: number, z: number, grand: boolean?)
	local trim = if grand then "gold" else "timber"
	kit.add("Block", { 1, 0.14, 1 }, { x, 0.5, z }, trim, { collide = true })
	kit.add("Block", { 0.14, 1.3, 1 }, { x + 0.5, 0.95, z }, trim, { collide = true })
	kit.add("Block", { 0.06, 0.9, 0.8 }, { x + 0.41, 1.05, z }, if grand then "indigo" else "red")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.9, 0.12, 0.12 }, { x, 0.86, z + side * 0.46 }, trim)
		for _, fore in { -1, 1 } do
			kit.add("Block", { 0.12, 0.46, 0.12 }, { x + fore * 0.4, 0.23, z + side * 0.4 }, trim)
		end
	end
end

-- A plain town house, whitewashed, drawn round its middle, with its door to +Z.
function Nile.house(kit: any, x: number, z: number, wide: number, deep: number, high: number, seed: number)
	local wall = ({ "lime", "plaster", "limeShade" })[seed % 3 + 1]
	kit.add("Block", { wide, high, deep }, { x, high / 2, z }, wall, { collide = true })
	kit.add("Block", { wide + 0.24, 0.2, deep + 0.24 }, { x, high + 0.04, z }, "limeShade")
	kit.add("Block", { wide * 0.45, 1.5, deep * 0.5 }, { x + wide * 0.2 * (if seed % 2 == 0 then 1 else -1), high + 0.8, z - deep * 0.15 }, wall)
	kit.add("Block", { 1.1, 2, 0.1 }, { x, 1, z + deep / 2 + 0.02 }, "bark")
	kit.add("Block", { 1.5, 0.22, 0.16 }, { x, 2.1, z + deep / 2 + 0.04 }, if seed % 2 == 0 then "red" else "turquoise")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.5, 0.4, 0.08 }, { x + side * wide * 0.32, high * 0.72, z + deep / 2 + 0.02 }, "lurk")
	end
end

return Nile
