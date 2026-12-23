--!strict
-- The ground outside the garden, to the east of it (GEN 3:23-24): dry and stony,
-- with thorns and thistles (GEN 3:18). To the west the garden's green hills
-- close, and its one way in is kept. Pure, in metres from the field's middle;
-- +X is east. The layout is Creative reconstruction.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Field = {}

Field.ORIGIN = { 600, 600 } -- far from the garden and the test area, so only one place loads
Field.GROUND = 74
Field.HALF = 46
Field.GATE = { -30, 0 } -- the way back, and what keeps it
Field.KEPT = -21 -- nobody can go farther west than this
Field.SPAWN = { -17, 0 }
Field.ROW = { 8, 0 } -- the middle of the ground to be tilled
Field.BACK = { 12.5, -9 } -- a stone that leaves the story

export type Spot = { kind: string, at: { number }, strokes: number }
Field.SPOTS = {
	{ kind = "thorn", at = { 4.2, -3.4 }, strokes = 1 },
	{ kind = "thorn", at = { 11.4, -2.4 }, strokes = 1 },
	{ kind = "thorn", at = { 4.6, 2.6 }, strokes = 1 },
	{ kind = "thorn", at = { 11.2, 3.8 }, strokes = 1 },
	{ kind = "soil", at = { 8, -4.4 }, strokes = 2 },
	{ kind = "soil", at = { 8, -2.2 }, strokes = 2 },
	{ kind = "soil", at = { 8, 0 }, strokes = 2 },
	{ kind = "soil", at = { 8, 2.2 }, strokes = 2 },
	{ kind = "soil", at = { 8, 4.4 }, strokes = 2 },
} :: { Spot }

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

function Field.height(x: number, z: number): number
	local land = 1.2 + 0.22 * math.sin(x * 0.21 + 1) * math.cos(z * 0.17) + 0.12 * math.sin(x * 0.4 - z * 0.33)
	local row = math.sqrt((x - Field.ROW[1]) ^ 2 + (z - Field.ROW[2]) ^ 2)
	land += (1.2 - land) * smooth((11 - row) / 4) -- level where the work is
	-- The garden's hills, with the way between them.
	land += smooth((-26 - x) / 12) * 7 * smooth((math.abs(z) - 3.5) / 7)
	-- Low bare hills on the other sides.
	land += smooth((math.max(x, math.abs(z)) - 36) / 14) * (4 + math.sin(x * 0.15 + z * 0.11)) * smooth((x + 30) / 12)
	return land
end

-- Green only where the garden begins.
function Field.green(x: number, z: number): boolean
	return x < -27 + 1.2 * math.sin(z * 0.7)
end

-- Names every shape drawn since "first", so it can be found again.
local function call(kit: any, first: number, name: string)
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end

local function thorns(kit: any, seed: number)
	for k = 0, 6 do -- a tangle of spiny stems
		local a = k * 2.4 + seed
		local x, z, tall = math.cos(a) * 0.42, math.sin(a) * 0.42, 0.55 + 0.16 * kit.uneven(seed + k)
		kit.rod({ x * 0.25, 0, z * 0.25 }, { x, tall, z }, 0.022, "thorn", true)
		for j = 1, 3 do
			local t = j / 3.4
			local b = a + j * 2
			local px, py, pz = x * (0.25 + 0.75 * t), tall * t, z * (0.25 + 0.75 * t)
			kit.rod({ px, py, pz }, { px + math.cos(b) * 0.15, py + 0.09, pz + math.sin(b) * 0.15 }, 0.01, "thornLight", true)
		end
	end
	for k = 0, 2 do -- thistles
		local a = k * 2.1 + seed * 1.3
		local x, z, tall = math.cos(a) * 0.3, math.sin(a) * 0.3, 0.8 + 0.12 * kit.uneven(seed * 3 + k)
		kit.rod({ x, 0, z }, { x, tall, z }, 0.02, "thornLight", true)
		kit.ball({ 0.13, 0.13, 0.13 }, { x, tall, z }, "thorn")
		kit.ball({ 0.12, 0.1, 0.12 }, { x, tall + 0.07, z }, "thistle")
		kit.ball({ 0.36, 0.05, 0.1 }, { x, tall * 0.3, z }, "thorn")
		kit.ball({ 0.1, 0.05, 0.36 }, { x, tall * 0.45, z }, "thorn")
	end
end

-- Tall shapes mostly hidden in light. How cherubims look is not told here, so
-- nothing is drawn plainly. They are not enemies.
local function cherub(kit: any)
	for k = 0, 2 do -- light within light
		kit.ball({ 1.2 + k * 0.7, 5.2 + k * 0.9, 1.1 + k * 0.6 }, { 0, 2.7 + k * 0.25, 0 }, if k == 0 then "white" else "glory")
	end
	for _, side in { -1, 1 } do
		for k = 0, 2 do -- broad wings, folded up and down
			local a = 0.5 + k * 0.75
			kit.add("Ball", { 0.5, 4.4 - k * 0.6, 1.2 }, { 0, 3.5 + math.cos(a) * 1.7, side * math.sin(a) * 1.7 }, "glory", { axis = { 0, math.cos(a), side * math.sin(a) } })
		end
	end
end

function Field.build(): { any }
	local kit = Shapes()
	local ox, oz = Field.ORIGIN[1], Field.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Field.height(x, z) - (sink or 0))
	end

	for i, spot in Field.SPOTS do
		local x, z = spot.at[1], spot.at[2]
		start(EdenPlants.SOFT, x, z)
		local first = #kit.specs + 1
		if spot.kind == "thorn" then
			thorns(kit, i)
			call(kit, first, "Before" .. i)
		else
			for k = 0, 11 do -- baked hard and cracked into plates
				local column, row = k % 3, k // 3
				kit.add("Block", { 0.38 + 0.11 * kit.uneven(i + k), 0.1 + 0.03 * kit.uneven(i * 3 + k), 0.44 + 0.13 * kit.uneven(i * 5 + k) }, { (column - 1) * 0.43 + 0.07 * kit.uneven(i * 7 + k), 0.01, (row - 1.5) * 0.5 + 0.08 * kit.uneven(i * 11 + k) }, if kit.uneven(i + k * 5) > 0 then "clod" else "clodDark", { axis = { 0.09 * kit.uneven(k + i * 2), 1, 0.09 * kit.uneven(k * 3 + i) } })
			end
			call(kit, first, "Before" .. i)
			first = #kit.specs + 1
			for k = 0, 2 do -- broken and turned, in low ridges along the row
				kit.ball({ 0.42, 0.32, 2.3 }, { (k - 1) * 0.42, 0.04, 0 }, if k == 1 then "soilWet" else "soil")
			end
			call(kit, first, "After" .. i)
		end
		kit.add("Cylinder", { 0.6, 0.5, 0.6 }, { 0, 0.25, 0 }, "wood", { name = "Work" .. i, hidden = true })
	end

	-- The garden's edge: its trees on the hills, and more inside the way.
	local kinds = { "fig", "pomegranate", "almond", "olive", "carob", "poplar" }
	for i = 1, 16 do
		local side = if i % 2 == 0 then 1 else -1
		local row = (i - 1) // 2
		local x, z = -35 - (row % 2) * 5, side * (5.5 + row * 4.6)
		start("FieldTrees", x, z, 0.1)
		EdenPlants.draw[kinds[i % #kinds + 1]](kit, 1.35 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 3 do
		start("FieldTrees", -46 - i * 2, (i - 2) * 5, 0.1)
		EdenPlants.draw[kinds[i]](kit, 1.5, i + 30)
	end

	-- What keeps the way (GEN 3:24).
	for _, side in { -1, 1 } do
		start(EdenPlants.SOFT, Field.GATE[1], side * 3.1)
		local first = #kit.specs + 1
		cherub(kit)
		call(kit, first, "Cherub")
	end
	start(EdenPlants.SOFT, Field.GATE[1], Field.GATE[2])
	local first = #kit.specs + 1
	for k = -3, 3 do -- a blade with a narrow end each way
		local w = 0.34 - math.abs(k) * 0.07
		kit.ball({ w, 0.75, w * 0.7 }, { 0, 2.9 + k * 0.46, 0 }, if k % 2 == 0 then "flameLight" else "flame")
	end
	call(kit, first, "Sword")

	-- Stones, and half-dry grass.
	for i = 1, 46 do
		local a = i * 2.4
		local out = 9 + 33 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out + 4, math.sin(a) * out
		if x > Field.KEPT + 3 and (math.abs(z) > 2.5 or x > 14) and math.max(x, math.abs(z)) < Field.HALF - 3 then
			if i % 3 == 0 then
				start(EdenPlants.SOFT, x, z)
				local w = 0.5 + 0.3 * math.abs(kit.uneven(i))
				kit.ball({ w, w * 0.6, w * 0.8 }, { 0, 0.05, 0 }, if i % 2 == 0 then "stone" else "stoneDark")
				kit.ball({ w * 0.5, w * 0.35, w * 0.5 }, { w * 0.6, 0.02, 0.1 }, "stoneDark")
			elseif i % 7 == 0 then
				start(EdenPlants.SOFT, x, z)
				thorns(kit, i)
			else
				start("Grass", x, z)
				for k = 1, 5 do
					local b = k * 2.4 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.16, 0.3 + 0.07 * kit.uneven(i + k), math.sin(b) * 0.16 }, 0.018, if k % 2 == 0 then "straw" else "grassLight", true)
				end
			end
		end
	end
	start("FieldStones", Field.BACK[1], Field.BACK[2])
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "FieldReturn", collide = true })

	-- Unseen walls: before the gate, and on the hills.
	local H = Field.HALF
	for i, wall in { { Field.KEPT, 0, 1, H * 2 }, { H, 0, 1, H * 2 }, { 12, H, H * 2, 1 }, { 12, -H, H * 2, 1 } } do
		kit.start("FieldWall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 40, wall[4] }, { 0, 15, 0 }, "stone", { name = "FieldWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Field
