--!strict
-- How the garden's trees, reeds and stones look: simple rounded shapes in our
-- own style. Pure data, in metres. Kinds and fruit follow the real plants
-- (EDEN.md). The two trees in the midst are our own designs: the text gives no
-- species and names no fruit, so they match no real tree.

local Shapes = require("./Shapes")
local Eden = require("./Eden")
local Animals = require("./Animals")
local WaterPuzzle = require("./WaterPuzzle")

local Plants = {}

Plants.GROUPS = { "EdenTrees", "EdenLife", "EdenKnowledge", "EdenStones", "EdenAnimals" }
Plants.SOFT = "Grass" -- reeds and grass have no outline

type Kit = any

-- The outer clumps of the tree being drawn, for fruit to hang on.
local hung: { { at: { number }, size: { number } } } = {}

-- Clumps of leaves that move in the breeze: a dark one below, a bright one over.
local function leaves(kit: Kit, at: { number }, size: { number }, dark: string, light: string)
	kit.ball({ size[1], size[2], size[3] }, { at[1], at[2] - size[2] * 0.16, at[3] }, dark)
	kit.ball({ size[1] * 0.96, size[2] * 0.9, size[3] * 0.96 }, { at[1], at[2], at[3] }, light)
	if math.abs(at[1]) + math.abs(at[3]) > 0.4 then
		table.insert(hung, { at = at, size = size })
	end
end

-- Fruit on the outside of the clumps, where it can be seen.
local function fruit(kit: Kit, count: number, size: number, color: string, seed: number, long: number?)
	for k = 1, count do
		local clump = hung[(k - 1) % #hung + 1]
		local x, y, z = clump.at[1], clump.at[2], clump.at[3]
		local angle = math.atan2(z, x) + 0.75 * kit.uneven(seed + k * 3)
		local low = 0.12 + 0.16 * math.abs(kit.uneven(seed * 2 + k)) -- how far below the middle
		local out = math.sqrt(math.max(0, 0.25 - low * low)) + 0.01
		kit.ball({ size, size * (long or 1), size }, { x + math.cos(angle) * out * clump.size[1], y - (low + 0.05) * clump.size[2], z + math.sin(angle) * out * clump.size[3] }, color)
	end
	table.clear(hung)
end

local draw: { [string]: (Kit, number, number) -> () } = {}

-- Fig: low and broad, with many branches from the foot and big leaves.
function draw.fig(kit, s, seed)
	for k = 0, 3 do
		local a = k * 1.6 + seed
		local x, z = math.cos(a) * 1.05 * s, math.sin(a) * 1.05 * s
		kit.rod({ 0, 0.05, 0 }, { x * 0.75, 1.15 * s, z * 0.75 }, 0.11 * s, "bark")
		leaves(kit, { x, (1.65 + 0.12 * kit.uneven(seed + k)) * s, z }, { 1.75 * s, 1.15 * s, 1.75 * s }, "leafDark", "figLeaf")
	end
	leaves(kit, { 0, 2.25 * s, 0 }, { 1.9 * s, 1.1 * s, 1.9 * s }, "leafDark", "figLeaf")
	fruit(kit, 9, 0.2, "figFruit", seed, 1.2)
end

-- Date palm: one tall ringed trunk and a crown of long leaves.
function draw.palm(kit, s, seed)
	local lean = 0.35 * kit.uneven(seed)
	local top = { lean, 5 * s, 0.2 }
	for k = 0, 5 do
		local t0, t1 = k / 6, (k + 1) / 6
		kit.rod({ lean * t0 * t0, 5 * s * t0, 0.2 * t0 }, { lean * t1 * t1, 5 * s * t1, 0.2 * t1 }, (0.2 - 0.05 * t0) * s, if k % 2 == 0 then "bark" else "barkDark", true)
	end
	kit.ball({ 0.55 * s, 0.6 * s, 0.55 * s }, top, "barkDark")
	for k = 0, 8 do
		local a = k * math.pi * 2 / 9 + seed
		local cx, cz = math.cos(a), math.sin(a)
		for part = 0, 1 do -- each leaf goes out, then droops
			local r0, r1 = if part == 0 then 0.1 else 1.05, if part == 0 then 1.15 else 1.9
			local y0, y1 = if part == 0 then 0.15 else 0.48, if part == 0 then 0.5 else -0.25
			local dx, dy = (r1 - r0) * s, (y1 - y0) * s
			local length = math.sqrt(dx * dx + dy * dy)
			kit.add("Ball", { 0.34 * s, length * 1.3, 0.1 * s }, { top[1] + cx * (r0 + r1) / 2 * s, top[2] + (y0 + y1) / 2 * s, top[3] + cz * (r0 + r1) / 2 * s }, if k % 2 == 0 then "palmLeaf" else "leafDark", { axis = { cx * dx / length, dy / length, cz * dx / length } })
		end
	end
	for k = 0, 2 do
		local a = k * 2.1 + seed
		kit.ball({ 0.3 * s, 0.55 * s, 0.3 * s }, { top[1] + math.cos(a) * 0.42 * s, top[2] - 0.35 * s, top[3] + math.sin(a) * 0.42 * s }, "dateFruit")
	end
end

-- Pomegranate: a small bushy tree with large red fruit.
function draw.pomegranate(kit, s, seed)
	for k = 0, 2 do
		local a = k * 2.1 + seed
		kit.rod({ math.cos(a) * 0.12, 0, math.sin(a) * 0.12 }, { math.cos(a) * 0.5 * s, 1.2 * s, math.sin(a) * 0.5 * s }, 0.075 * s, "barkDark")
		leaves(kit, { math.cos(a) * 0.6 * s, 1.75 * s, math.sin(a) * 0.6 * s }, { 1.45 * s, 1.5 * s, 1.45 * s }, "leafDark", "leaf")
	end
	leaves(kit, { 0, 2.45 * s, 0 }, { 1.3 * s, 1.15 * s, 1.3 * s }, "leafDark", "leaf")
	fruit(kit, 9, 0.28, "pomegranateFruit", seed)
end

-- Olive: a thick twisted trunk and silver-green clumps.
function draw.olive(kit, s, seed)
	kit.rod({ 0, 0, 0 }, { 0.15 * s, 0.75 * s, 0.05 }, 0.25 * s, "bark")
	kit.rod({ 0.15 * s, 0.75 * s, 0.05 }, { -0.05, 1.4 * s, 0 }, 0.19 * s, "barkDark")
	for k = 0, 3 do
		local a = k * math.pi / 2 + seed
		local x, z = math.cos(a) * 0.9 * s, math.sin(a) * 0.9 * s
		kit.rod({ 0, 1.3 * s, 0 }, { x * 0.8, 2 * s, z * 0.8 }, 0.09 * s, "bark", true)
		leaves(kit, { x, (2.35 + 0.15 * kit.uneven(seed + k)) * s, z }, { 1.6 * s, 1.0 * s, 1.6 * s }, "leafDark", "leafLight")
	end
	leaves(kit, { 0, 2.95 * s, 0 }, { 1.7 * s, 1.0 * s, 1.7 * s }, "leafDark", "leafLight")
	fruit(kit, 8, 0.12, "fruit", seed, 1.3)
end

-- Almond: an open, upright tree with pale leaves.
function draw.almond(kit, s, seed)
	kit.rod({ 0, 0, 0 }, { 0, 1.3 * s, 0 }, 0.15 * s, "barkDark")
	for k = 0, 2 do
		local a = k * 2.1 + seed
		local x, z = math.cos(a) * 0.8 * s, math.sin(a) * 0.8 * s
		kit.rod({ 0, 1.2 * s, 0 }, { x, 2.3 * s, z }, 0.08 * s, "barkDark", true)
		leaves(kit, { x * 1.1, 2.7 * s, z * 1.1 }, { 1.45 * s, 1.35 * s, 1.45 * s }, "leaf", "almondLeaf")
	end
	leaves(kit, { 0, 3.4 * s, 0 }, { 1.5 * s, 1.25 * s, 1.5 * s }, "leaf", "almondLeaf")
	fruit(kit, 9, 0.16, "almondFruit", seed, 1.4)
end

-- Carob: wide, round and deep green, with long brown pods.
function draw.carob(kit, s, seed)
	kit.rod({ 0, 0, 0 }, { 0, 1.5 * s, 0 }, 0.26 * s, "barkDark")
	for k = 0, 4 do
		local a = k * 1.257 + seed
		leaves(kit, { math.cos(a) * 1.15 * s, 2.3 * s, math.sin(a) * 1.15 * s }, { 1.9 * s, 1.5 * s, 1.9 * s }, "carobLeaf", if k % 2 == 0 then "carobLeaf" else "leafDark")
	end
	leaves(kit, { 0, 3.15 * s, 0 }, { 2.3 * s, 1.5 * s, 2.3 * s }, "carobLeaf", "leafDark")
	fruit(kit, 8, 0.1, "carobFruit", seed, 4)
end

-- Grapevine: trailing over a mound of stones, with bunches of grapes.
function draw.vine(kit, s, seed)
	kit.ball({ 1.5 * s, 1.1 * s, 1.1 * s }, { 0, 0.25, 0 }, "stone")
	kit.ball({ 0.9 * s, 0.8 * s, 0.9 * s }, { 0.7 * s, 0.2, 0.2 }, "stoneDark")
	kit.chain({ { -1 * s, 0, 0.3 }, { -0.7 * s, 0.6 * s, 0.2 }, { 0, 0.95 * s, 0 }, { 0.8 * s, 0.8 * s, 0.1 }, { 1.2 * s, 0.3 * s, 0.3 } }, 0.06 * s, { "bark" })
	for k = 0, 5 do
		local t = k / 5 * 2 - 1
		leaves(kit, { t * 1.15 * s, (1.05 - t * t * 0.55) * s, 0.25 * kit.uneven(seed + k) }, { 0.85 * s, 0.5 * s, 0.85 * s }, "leafDark", "vineLeaf")
	end
	table.clear(hung)
	for k = 0, 4 do -- a bunch is wide at the top and narrow at the foot
		local t = k / 4 * 2 - 1
		local x, y, z = t * 1.0 * s, (0.72 - t * t * 0.35) * s, 0.5 * s
		kit.ball({ 0.25, 0.24, 0.25 }, { x, y, z }, "grapeFruit")
		kit.ball({ 0.17, 0.22, 0.17 }, { x, y - 0.15, z + 0.02 }, "grapeFruit")
	end
end

-- Willow: long hanging branches by the water.
function draw.willow(kit, s, seed)
	kit.rod({ 0, 0, 0 }, { 0.12, 1.9 * s, 0 }, 0.2 * s, "barkDark")
	leaves(kit, { 0, 3 * s, 0 }, { 2.4 * s, 1.5 * s, 2.4 * s }, "leaf", "willowLeaf")
	for k = 0, 8 do
		local a = k * math.pi * 2 / 9 + seed
		local out, long = (1.05 + 0.12 * kit.uneven(seed + k)) * s, (1.9 + 0.3 * kit.uneven(seed * 2 + k)) * s
		kit.add("Ball", { 0.62 * s, long, 0.62 * s }, { math.cos(a) * out, 2.95 * s - long * 0.42, math.sin(a) * out }, if k % 2 == 0 then "willowLeaf" else "leaf")
	end
	table.clear(hung)
end

-- Poplar: tall and narrow, with pale leaves.
function draw.poplar(kit, s, seed)
	kit.rod({ 0, 0, 0 }, { 0, 2.2 * s, 0 }, 0.14 * s, "bark")
	for k = 0, 3 do
		local w = (1.35 - k * 0.22) * s
		leaves(kit, { 0.12 * kit.uneven(seed + k), (2 + k * 1.05) * s, 0.12 * kit.uneven(seed + k + 9) }, { w, 1.7 * s, w }, "leafDark", "poplarLeaf")
	end
	table.clear(hung)
end

-- The beds to be watered: channels with low earth banks, the stones that shut
-- them, and young plants. WaterPuzzle.server moves the parts it finds by name.
local function waterPlot(kit: Kit, ox: number, oz: number)
	local ground, w = WaterPuzzle.GROUND, WaterPuzzle.WIDTH
	kit.start(Plants.SOFT, ox, oz, false, ground)
	for _, channel in WaterPuzzle.CHANNELS do
		for i = 1, #channel.path - 1 do
			local a, b = channel.path[i], channel.path[i + 1]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local length = math.abs(dx) + math.abs(dz) -- every piece runs along x or z
			local ux, uz = dx / length, dz / length
			local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
			local function strip(wide: number, tall: number): { number }
				return if dx ~= 0 then { length + wide, tall, wide } else { wide, tall, length + wide }
			end
			kit.add("Block", strip(w, 1), { mx, -0.47, mz }, "soilWet")
			kit.add("Block", strip(w * 0.86, 0.06), { mx, 0.045, mz }, "river", { name = "ChannelWater_" .. channel.id .. i })
			for _, side in { -1, 1 } do
				local px, pz = -uz * side * w * 0.62, ux * side * w * 0.62
				local cut = w * 0.75
				kit.rod({ a[1] + ux * cut + px, 0.03, a[2] + uz * cut + pz }, { b[1] - ux * cut + px, 0.03, b[2] - uz * cut + pz }, 0.13, "soil")
			end
		end
	end
	local petals = { "yellow", "white", "redPale" }
	for n, bed in WaterPuzzle.BEDS do
		local x, z = bed.at[1], bed.at[2]
		kit.add("Block", { WaterPuzzle.BED[1], 0.3, WaterPuzzle.BED[2] }, { x, -0.05, z }, "soil", { name = "BedSoil_" .. bed.id })
		for i = 0, 11 do
			local px, pz = x + (i % 4 - 1.5) * 0.8 + 0.08 * kit.uneven(i + n), z + (i // 4 - 1) * 0.8 + 0.08 * kit.uneven(i + n * 5)
			local tall = 0.6 + 0.1 * kit.uneven(i * 3 + n)
			local name = "BedPlant_" .. bed.id
			kit.add("Ball", { 0.5, tall, 0.5 }, { px, 0.1 + tall * 0.42, pz }, if i % 2 == 0 then "leaf" else "figLeaf", { name = name })
			kit.add("Ball", { 0.2, 0.16, 0.2 }, { px + 0.08, 0.1 + tall * 0.9, pz + 0.05 }, petals[n], { name = name })
		end
	end
	kit.start("EdenStones", ox, oz, false, ground)
	for _, stone in WaterPuzzle.STONES do
		local at = stone.shut or stone.on
		kit.add("Ball", { 0.95, 0.7, 0.85 }, { at[1], 0.22, at[2] }, "stone", { name = "WaterStone_" .. stone.id, collide = true })
	end
	kit.add("Ball", { 1.1, 0.5, 1.0 }, { WaterPuzzle.PLUG[1], 0.1, WaterPuzzle.PLUG[2] }, "soil", { name = "EarthPlug", collide = true })
	kit.add("Block", { 0.9, 1.0, 0.5 }, { WaterPuzzle.SIGN[1], 0.45, WaterPuzzle.SIGN[2] }, "stone", { name = "EdenKeep", collide = true })
end

-- The tree of life: tall and open, three stems grown into one, with spreading
-- layers of light green and golden fruit.
local function treeOfLife(kit: Kit)
	for k = 0, 2 do
		local a = k * 2.094
		local x, z = math.cos(a), math.sin(a)
		kit.chain({ { x * 0.75, 0, z * 0.75 }, { x * 0.32, 0.9, z * 0.32 }, { math.cos(a + 1) * 0.2, 2.2, math.sin(a + 1) * 0.2 }, { math.cos(a + 1.8) * 0.9, 3.7, math.sin(a + 1.8) * 0.9 } }, 0.24, { "bark", "woolTan" })
	end
	for layer = 0, 2 do
		local count, out, y, w = 7 - layer * 2, 2.5 - layer * 0.85, 4 + layer * 0.95, 2.2 - layer * 0.15
		for k = 0, count - 1 do
			local a = k * math.pi * 2 / count + layer * 0.5
			leaves(kit, { math.cos(a) * out, y, math.sin(a) * out }, { w, 1.0, w }, "lifeLeaf", if k % 2 == 0 then "lifeLeaf" else "lifeLeafLight")
		end
	end
	leaves(kit, { 0, 6.7, 0 }, { 2.1, 1.1, 2.1 }, "lifeLeaf", "lifeLeafLight")
	fruit(kit, 24, 0.32, "lifeFruit", 3)
end

-- The tree of knowledge of good and evil: as fair as the first ("pleasant to
-- the eyes", GEN 3:6) and clearly another tree. One curving trunk, a round
-- blue-green crown, and rose fruit like drops.
local function treeOfKnowledge(kit: Kit)
	kit.chain({ { 0, 0, 0 }, { 0.35, 0.8, 0.1 }, { 0.15, 1.7, -0.1 }, { -0.25, 2.5, 0 }, { 0, 3.4, 0.1 } }, 0.3, { "barkDark" })
	for k = 0, 4 do -- roots
		local a = k * 1.257
		kit.rod({ math.cos(a) * 0.8, 0.02, math.sin(a) * 0.8 }, { math.cos(a) * 0.15, 0.6, math.sin(a) * 0.15 }, 0.13, "barkDark")
	end
	for k = 0, 5 do
		local a = k * math.pi / 3
		kit.rod({ 0, 2.8, 0 }, { math.cos(a) * 1.4, 3.6, math.sin(a) * 1.4 }, 0.12, "barkDark", true)
		leaves(kit, { math.cos(a) * 1.75, 3.9, math.sin(a) * 1.75 }, { 2.1, 1.9, 2.1 }, "knowLeaf", if k % 2 == 0 then "knowLeaf" else "knowLeafLight")
	end
	for k = 0, 3 do
		local a = k * math.pi / 2 + 0.4
		leaves(kit, { math.cos(a) * 1.0, 5.0, math.sin(a) * 1.0 }, { 2.0, 1.7, 2.0 }, "knowLeaf", if k % 2 == 1 then "knowLeaf" else "knowLeafLight")
	end
	leaves(kit, { 0, 5.8, 0 }, { 1.9, 1.3, 1.9 }, "knowLeaf", "knowLeafLight")
	for k = 1, 16 do -- a drop: round below, narrow above
		local clump = hung[(k - 1) % 6 + 1]
		local a = math.atan2(clump.at[3], clump.at[1]) + 0.8 * kit.uneven(k * 5)
		local x, y, z = clump.at[1] + math.cos(a) * 0.93, clump.at[2] - 0.6 + 0.2 * kit.uneven(k), clump.at[3] + math.sin(a) * 0.93
		kit.ball({ 0.3, 0.32, 0.3 }, { x, y, z }, "knowFruit")
		kit.ball({ 0.16, 0.32, 0.16 }, { x, y + 0.17, z }, "knowFruit")
	end
	table.clear(hung)
end

-- A solid trunk that is never drawn: it stops the player, and holds the sign.
local function trunk(kit: Kit, name: string, width: number, height: number)
	kit.add("Cylinder", { width, height, width }, { 0, height / 2, 0 }, "wood", { name = name, collide = true, ghost = true })
end

-- The name an interaction looks for, such as "EdenFig12".
function Plants.trunkName(kind: string, i: number): string
	return "Eden" .. string.upper(string.sub(kind, 1, 1)) .. string.sub(kind, 2) .. i
end

local TRUNK = { fig = 0.8, palm = 0.5, pomegranate = 0.7, olive = 0.6, almond = 0.45, carob = 0.6, vine = 1.5, willow = 0.5, poplar = 0.4 }

-- One of each thing in a row, only for looking at them.
Plants.draw = draw
Plants.treeOfLife = treeOfLife
Plants.treeOfKnowledge = treeOfKnowledge

function Plants.build(): { any }
	local kit = Shapes()
	local ox, oz = Eden.ORIGIN[1], Eden.ORIGIN[2]
	local function start(group: string, at: { number }, sink: number?)
		kit.start(group, ox + at[1], oz + at[2], false, Eden.height(at[1], at[2]) - (sink or 0))
	end

	for i, plant in Eden.plants() do
		start("EdenTrees", plant.at, 0.08)
		draw[plant.kind](kit, plant.size, plant.seed)
		trunk(kit, Plants.trunkName(plant.kind, i), TRUNK[plant.kind] * plant.size, if plant.kind == "vine" then 0.9 else 2)
	end
	start("EdenLife", Eden.LIFE, 0.08)
	treeOfLife(kit)
	trunk(kit, "EdenTreeOfLife", 1.3, 2.6)
	start("EdenKnowledge", Eden.KNOWLEDGE, 0.08)
	treeOfKnowledge(kit)
	trunk(kit, "EdenTreeOfKnowledge", 1.1, 2.6)

	for name, at in { EdenGate = Eden.GATE, EdenReturn = Eden.RETURN } do
		start("EdenStones", at)
		kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, if name == "EdenGate" then "stone" else "stoneDark", { name = name, collide = true })
	end
	-- Unseen walls on the hilltops, and across the rivers where they leave.
	for side = 0, 3 do
		local x, z = ({ 1, -1, 0, 0 })[side + 1] * Eden.HALF, ({ 0, 0, 1, -1 })[side + 1] * Eden.HALF
		kit.start("EdenWall", ox + x, oz + z, false, 0)
		kit.add("Block", if x ~= 0 then { 1, 40, Eden.HALF * 2 } else { Eden.HALF * 2, 40, 1 }, { 0, 15, 0 }, "stone", { name = "EdenWall" .. side, collide = true, hidden = true })
	end

	waterPlot(kit, ox, oz)

	for i, at in Eden.stones() do
		local bed = Eden.height(at[1], at[2])
		kit.start("EdenStones", ox + at[1], oz + at[2], false, 0)
		local top, deep = 0.22, math.max(0.5, 0.3 - bed)
		local w = 1.15 + 0.12 * kit.uneven(i)
		kit.add("Cylinder", { w, deep, w * 0.92 }, { 0, top - deep / 2, 0 }, if i % 3 == 0 then "stoneDark" else "stone", { collide = true })
	end
	for _, lookout in Eden.LOOKOUTS do
		start("EdenStones", lookout.at)
		kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stone", { name = "EdenLookout" .. lookout.name, collide = true })
		kit.ball({ 1.2, 0.35, 0.85 }, { 0, 0.02, 0 }, "stoneDark")
	end
	local bank = { Eden.PARTING[1] - 9, Eden.PARTING[2] - 4.5 }
	start("EdenStones", bank)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stone", { name = "EdenParting", collide = true })

	-- Bushes and flowers. Their kinds are not named; the colours are ours.
	for i, spot in Eden.undergrowth() do
		start(Plants.SOFT, spot.at, 0.06)
		if spot.bush then
			kit.ball({ 1.3, 0.85, 1.2 }, { 0, 0.35, 0 }, "leafDark")
			kit.ball({ 0.95, 0.75, 0.95 }, { 0.5, 0.35, 0.25 }, if i % 2 == 0 then "figLeaf" else "leaf")
			kit.ball({ 0.85, 0.7, 0.8 }, { -0.45, 0.4, 0.2 }, "leaf")
		else
			local petal = ({ "white", "yellow", "redPale", "bluePale", "lifeFruit" })[i % 5 + 1]
			kit.ball({ 0.75, 0.16, 0.7 }, { 0, 0.06, 0 }, "lawnDeep")
			for k = 0, 4 do -- nodding heads on thin stems
				local a = k * 2.4 + i
				local out = 0.1 + 0.05 * k
				local x, z, tall = math.cos(a) * out, math.sin(a) * out, 0.34 + 0.08 * kit.uneven(i + k)
				kit.rod({ x * 0.6, 0.05, z * 0.6 }, { x, tall, z }, 0.011, "lawnDeep", true)
				kit.ball({ 0.13, 0.09, 0.13 }, { x, tall, z }, petal)
			end
		end
	end

	for i, at in Eden.reeds() do
		local foot = math.max(Eden.height(at[1], at[2]), -0.4) -- tall enough to stand clear of the water
		kit.start(Plants.SOFT, ox + at[1], oz + at[2], false, foot - 0.1)
		kit.move, kit.pivot = "grass", { ox + at[1], foot, oz + at[2] }
		for k = 1, 5 do
			local a = k * 2.4 + i
			local x, z = math.cos(a) * 0.22, math.sin(a) * 0.22
			local tall = 1.25 + 0.35 * kit.uneven(i * 7 + k)
			kit.add("Ball", { 0.07, tall, 0.07 }, { x, tall / 2, z }, if k % 2 == 0 then "reed" else "grassLight")
			if k <= 2 then
				kit.ball({ 0.11, 0.3, 0.11 }, { x, tall * 0.97, z }, "barkDark")
			end
		end
		kit.move, kit.pivot = nil, nil
	end
	Animals.draw(kit)
	return kit.specs
end

return Plants
