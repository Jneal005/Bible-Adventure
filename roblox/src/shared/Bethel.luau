--!strict
-- The way north from Beer-sheba, and "a certain place" (GEN 28:11) that Jacob
-- called Beth-el (GEN 28:19): a path up through stony hills to an open hilltop.
-- The ladder, the light above it and the angels follow GEN 28:12-13 and go no
-- further: no figure is drawn. The rest is Creative reconstruction. Pure, in
-- metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Sinai = require("./Sinai")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Bethel"
Land.ORIGIN = { 2900, 3700 }
Land.GROUND = 92
Land.BLOCKS = 16
Land.PATH = { { -10, 78 }, { -22, 60 }, { -6, 44 }, { 14, 34 }, { 20, 16 }, { 6, 2 }, { -4, -14 }, { 0, -34 } }
Land.SPRING = { -38, 52 }
Land.HALF = { 20, 16 } -- half way up
Land.TOP = { 0, -34 }
Land.FOOT = { 0, -55 } -- where the ladder stands on the earth
Land.LONG = { 0, 56, -50 } -- from its foot to its top, "the top of it reached to heaven"

Land.PLACES = {
	bethelroad = { at = { -11, 75 }, face = { -22, 60 } },
	betheltop = { at = { 0, -29 }, face = { 0, -46 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function along(x: number, z: number, a: { number }, b: { number }): number
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - a[1] - dx * t) ^ 2 + (z - a[2] - dz * t) ^ 2)
end
function Land.off(x: number, z: number): number
	local far = along(x, z, Land.PATH[2], Land.SPRING)
	for i = 1, #Land.PATH - 1 do
		far = math.min(far, along(x, z, Land.PATH[i], Land.PATH[i + 1]))
	end
	return math.max(0, math.min(far, apart(x, z, Land.TOP) - 14))
end

function Land.height(x: number, z: number): number
	local way = 2 + 8 * smooth((62 - z) / 84) + 0.12 * math.sin(x * 0.3 + z * 0.2)
	local off = Land.off(x, z)
	local hill = (4.2 + 1.8 * math.sin(x * 0.1 + 1) * math.cos(z * 0.09) + 0.5 * math.sin(x * 0.31 - z * 0.23)) * smooth((off - 3.5) / 12)
	-- The last hill stands open to the sky, and the land falls away round it.
	local open = smooth((6 - z) / 22)
	return way + hill * (1 - open) - 5 * open * smooth((off - 2) / 22)
end
function Land.kind(x: number, z: number, _: number): string
	if apart(x, z, Land.SPRING) < 8 + 1.5 * math.sin(x) then
		return "LeafyGrass"
	elseif Land.off(x, z) < 2.2 + 0.5 * math.sin(x * 0.5 + z * 0.4) and apart(x, z, Land.TOP) > 15 then
		return "Mud"
	end
	return if math.sin(x * 0.13 + 2) * math.sin(z * 0.11) + 0.3 * math.sin(x * 0.4 + z * 0.3) > 0.05 then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
local PILLOWS = { { -5, -31 }, { 5.4, -33 }, { -3.6, -38.6 } }
local REST = { 1, -35.6 }
Land.SPOTS = {
	{ id = "bethelspring", group = "flight", at = { -37, 53 }, object = "Spring", action = "Drink, and fill the skin", hold = 1.2, reach = 3.2, says = { text = "Cold water, and nobody to share it with.", label = ADDED } },
	{ id = "liedown", group = "night", at = REST, object = "Level ground", action = "Set the stone for a pillow", takes = "stone", hold = 1, reach = 3.2 },
	-- "Jacob rose up early in the morning" (GEN 28:18).
	{ id = "pillar", group = "pillar", at = REST, object = "The stone", action = "Set it up", hold = 1, strokes = 2, reach = 3.2, sound = "dig" },
	{ id = "takeoil", group = "pillar", at = { 3.6, -33.4 }, object = "Small bag", action = "Take out the oil", gives = "oil", after = "pillar", says = { text = "Oil from olives, for bread, for lamps and for skin dried by the sun.", label = PERIOD } },
	{ id = "pouroil", group = "pillar", at = { REST[1], REST[2] + 0.1 }, object = "The pillar", action = "Pour oil on the top", takes = "oil", hold = 1.2, reach = 3.2, after = "pillar" },
} :: { any }
for n, at in PILLOWS do
	table.insert(Land.SPOTS, { id = "pillow" .. n, group = "night", at = at, object = "Stone", action = "Take it up", gives = "stone", hold = 0.5, reach = 3 })
end

local L = Land.LONG
local function up(t: number, side: number): { number }
	return { side * (3.4 - 1.6 * t), L[2] * t, L[3] * t }
end
Land.SETS = {
	-- Jeroboam's calf at Beth-el (1KI 12:29), seen from the road as the calf of EXO 32 was.
	calf = { at = { 9, -38 }, draw = function(kit: any)
		Sinai.SETS.calf.draw(kit)
	end },
	ladder = { at = Land.FOOT, draw = function(kit: any)
		for _, side in { -1, 1 } do
			for k = 0, 5 do
				kit.rod(up(k / 6, side), up((k + 1) / 6, side), 0.24, "glory", true)
			end
		end
		for k = 0, 36 do
			local a, b = up((k + 0.5) / 37, -1), up((k + 0.5) / 37, 1)
			kit.rod(a, b, 0.14, "flameLight", true)
		end
		for _, spec in kit.specs do
			spec.name = "Glory"
		end
	end },
	-- "The LORD stood above it" (GEN 28:13): only light too bright to see into.
	above = { at = Land.FOOT, draw = function(kit: any)
		for k = 0, 8 do
			local size = 9 + k * 4 + 0.35 * k * k
			kit.add("Ball", { size * 1.25, size, size }, { 0, L[2] + 5, L[3] - 4 }, "glory", { name = if k == 0 then "Glory" else "Halo" })
		end
	end },
} :: { [string]: any }

-- Angels "ascending and descending on it" (GEN 28:12): some going up on one
-- side, the others coming down on the other. Each starts part of the way.
function Land.angels(): { any }
	local base = Land.height(Land.FOOT[1], Land.FOOT[2])
	local function at(t: number, side: number): { number }
		local p = up(t, side * 0.5)
		return { Land.FOOT[1] + p[1], Land.FOOT[2] + p[3] + 0.5, base + p[2] }
	end
	local list = {}
	for i = 1, 14 do
		local side = if i % 2 == 0 then 1 else -1
		local from = ((i - 0.5) / 14 + 0.03 * (i % 3)) % 1
		local path = if side < 0 then { at(1, -1), at(1, 1), at(0, 1), at(0, -1) } else { at(0, 1), at(0, -1), at(1, -1), at(1, 1) }
		list[i] = { who = "angel", id = "angel" .. i, land = "bethel", at = at(from, side), path = path, loop = true, fly = true, pace = 1.9 + 0.1 * (i % 3) }
	end
	return list
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	for i = 2, #Land.PATH - 1 do -- piles of stones that mark the way
		local a, b = Land.PATH[i], Land.PATH[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local long = math.sqrt(dx * dx + dz * dz)
		local side = if i % 2 == 0 then 2.8 else -2.8
		start("Markers" .. i % 3, a[1] + dx * 0.4 - dz / long * side, a[2] + dz * 0.4 + dx / long * side, 0.1)
		for k = 0, 3 do
			kit.ball({ 0.9 - k * 0.17, 0.44, 0.8 - k * 0.15 }, { 0.04 * kit.uneven(k + i), 0.2 + k * 0.36, 0 }, if (i + k) % 2 == 0 then "stone" else "stoneDark")
		end
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2])
	kit.add("Cylinder", { 3.2, 0.06, 2.4 }, { 0, 0.05, 0 }, "river")
	for k = 0, 10 do
		local a = k * 0.571
		kit.ball({ 0.7 + 0.2 * kit.uneven(k), 0.5, 0.6 }, { math.cos(a) * 1.8, 0.1, math.sin(a) * 1.4 }, if k % 3 == 0 then "rockDark" else "rock")
	end
	for n, at in PILLOWS do
		start("Pillows", at[1], at[2], 0.05)
		kit.ball({ 0.62, 0.3, 0.4 }, { 0, 0.14, 0 }, if n == 2 then "stoneDark" else "stone")
	end
	start("Rest", REST[1], REST[2])
	kit.add("Ball", { 0.48, 0.28, 0.38 }, { 0, 0.14, 0 }, "stone", { name = "After_liedown" })
	start("Pillar", REST[1], REST[2])
	kit.add("Ball", { 0.58, 1.1, 0.46 }, { 0, 0.42, 0 }, "stone", { name = "After_pillar" })
	for k = 0, 4 do
		kit.add("Ball", { 0.26, 0.16, 0.22 }, { math.cos(k * 1.3) * 0.32, 0.06, math.sin(k * 1.3) * 0.28 }, "stoneDark", { name = "After_pillar" })
	end
	kit.add("Ball", { 0.34, 0.1, 0.3 }, { 0, 0.94, 0 }, "gold", { name = "After_pouroil" })
	kit.add("Ball", { 0.09, 0.5, 0.06 }, { 0.1, 0.66, 0.2 }, "gold", { name = "After_pouroil" })
	start("Bag", 3.6, -33.4)
	kit.ball({ 0.5, 0.36, 0.36 }, { 0, 0.17, 0 }, "leather")
	kit.rod({ -0.5, 0.06, 0.4 }, { 0.9, 0.06, 0.5 }, 0.026, "wood", true)

	for i, at in { { -30, 66 }, { 2, 56 }, { -18, 40 }, { 24, 42 }, { 8, 20 }, { 32, 18 }, { -8, 6 }, { 18, -4 }, { -44, 46 }, { -40, 20 }, { 44, 30 }, { 22, -48 }, { -24, -44 } } do
		start("HillTrees" .. i % 4, at[1], at[2], 0.2)
		EdenPlants.draw[({ "olive", "almond", "carob" })[i % 3 + 1]](kit, 0.95 + 0.12 * kit.uneven(i), i)
	end
	for i = 1, 250 do
		local a, out = i * 2.4, 4 + 80 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local top = apart(x, z, Land.TOP)
		if Land.off(x, z) > 2.4 or top < 14 and top > 6 and math.abs(x) > 3.6 then
			if i % 3 == 0 then -- "the stones of that place"
				start("Rocks" .. i % 5, x, z, 0.15)
				local w = if top < 14 then 0.6 else 0.8 + 1.3 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.6, w * 0.8 }, { 0, 0.14, 0 }, if i % 2 == 0 then "rock" else "rockDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.32 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.021, if i % 4 == 1 then "thornLight" else "grass", true)
				end
			end
		end
	end

	start("Return", -13, 80)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -70, 0, 1, 184 }, { 70, 0, 1, 184 }, { 0, 84, 170, 1 }, { 0, -62, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 80, wall[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
