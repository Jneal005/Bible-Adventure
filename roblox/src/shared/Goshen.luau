--!strict
-- The land of Goshen, "the best of the land" (GEN 47:6, 11), where Joseph meets
-- his father (GEN 46:29) and Israel settles with his flocks and herds. The text
-- calls it good land for cattle and near to Joseph (GEN 45:10, 46:34); green flats
-- with ditches, palms and a branch of the river are Historical context, and the
-- plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Goshen"
Land.ORIGIN = { 3700, 4500 }
Land.GROUND = 92
Land.WATER = true
Land.MEET = { -12, 2 } -- where the chariot and the wagons come together
Land.FAMILIES = { { -4, -22 }, { 18, -20 }, { 32, -2 }, { 22, 20 }, { -6, 24 } } -- the tents, household by household

Land.PLACES = {
	goshenroad = { at = { -56, 5 }, face = { -20, 2 } },
	goshenmeet = { at = { -14.6, 6.4 }, face = { -12, 2 } },
	goshencamp = { at = { 0, 4 }, face = { 18, -8 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function shore(z: number): number
	return 56 + 3 * math.sin(z * 0.06)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local land = 1.8 + 0.25 * math.sin(x * 0.07 + 1) * math.cos(z * 0.06)
	for _, at in Land.FAMILIES do
		land += (1.8 - land) * smooth((11 - apart(x, z, at)) / 5)
	end
	land += (1.8 - land) * smooth((7 - math.abs(z - 2)) / 4) -- the road
	land += 5 * smooth((math.abs(z) - 66) / 20)
	return land + (-1.6 - land) * smooth((x - shore(z)) / 6)
end
function Land.kind(x: number, z: number, _: number): string
	if x > shore(z) + 2 or (math.abs(z - 2 - math.sin(x * 0.1)) < 2.6 and x < 4) then
		return "Sand"
	end
	return if math.sin(x * 0.12 + 1) * math.sin(z * 0.1 + 2) > 0.86 then "Mud" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
local F = Land.FAMILIES
local function by(n: number, dx: number, dz: number): { number }
	return { F[n][1] + dx, F[n][2] + dz }
end
Land.SPOTS = {
	-- "And Joseph nourished his father, and his brethren, and all his father's
	-- household, with bread, according to their families" (GEN 47:12).
	{ id = "gobread", group = "families", at = { 3.4, 7.4 }, object = "Bread from Joseph's storehouses", action = "Take a basket", gives = "bread", reach = 3 },
	{ id = "gofam1", group = "families", at = by(1, 3, 4.6), object = "Jacob's tent", action = "Bring them bread", takes = "bread", reach = 3.2, says = { text = "An old man, and his hand shakes. He holds the basket a while before he puts it down.", label = ADDED } },
	{ id = "gofam2", group = "families", at = by(2, 0, 5), object = "Reuben's household", action = "Bring them bread", takes = "bread", reach = 3.2, says = { text = "Four sons, and all of them hungry.", label = ADDED } },
	{ id = "gofam3", group = "families", at = by(3, -5, 1), object = "Judah's household", action = "Bring them bread", takes = "bread", reach = 3.2 },
	{ id = "gofam4", group = "families", at = by(4, -4, -4), object = "Benjamin's household", action = "Bring them bread", takes = "bread", reach = 3.2, says = { text = "Ten names to write down for this one tent. You ask them to say the last three again.", label = ADDED } },
	{ id = "gowrite", group = "ledger", at = { 3.4, 10 }, object = "Your writing board", action = "Write where each household lives", strokes = 3, hold = 0.8, reach = 3, says = { text = "Sixty-six souls came with him, and you have a place written beside every family.", label = ADDED } },
} :: { any }

local function moved(kit: any, x: number, z: number, high: number, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		local p = kit.specs[i].position
		p[1], p[2], p[3] = p[1] + x, p[2] + high, p[3] + z
	end
end
Land.SETS = {
	tents = { at = { 0, 0 }, draw = function(kit: any)
		local base = Land.height(0, 0)
		for n, at in F do
			for k = 0, 1 do
				local x, z = at[1] + k * 8.6, at[2] - (if at[2] < 0 then 1 else -1) * k * 3
				moved(kit, x, z, Land.height(x, z) - base, function()
					Camp.tent(kit, n * 2 + k)
				end)
			end
		end
	end },
	fires = { at = { 8, -6 }, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
	bread = { at = { 3.4, 8 }, draw = function(kit: any)
		for k = 0, 5 do
			local x, z = (k % 3 - 1) * 0.9, k // 3 * 0.9
			kit.add("Cylinder", { 0.76, 0.34, 0.76 }, { x, 0.17, z }, "straw")
			for j = 0, 4 do
				kit.ball({ 0.28, 0.15, 0.28 }, { x + 0.17 * math.cos(j * 1.26), 0.38, z + 0.17 * math.sin(j * 1.26) }, if j % 2 == 0 then "barley" else "brick")
			end
		end
		kit.add("Block", { 1.1, 0.1, 0.7 }, { 0, 0.5, 2.2 }, "timber")
		for _, x in { -0.45, 0.45 } do
			kit.add("Block", { 0.1, 0.46, 0.6 }, { x, 0.23, 2.2 }, "timberDark")
		end
		kit.add("Block", { 0.7, 0.03, 0.46 }, { 0, 0.57, 2.2 }, "linen")
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z) - 0.05)
	end
	for i, at in { { -40, -10 }, { -44, 16 }, { -30, -24 }, { -32, 26 }, { -62, -20 }, { 6, -40 }, { 44, -30 }, { 46, 34 }, { 10, 42 }, { -54, 42 }, { -20, -50 }, { 40, 8 } } do
		start("Palms" .. i % 4, at[1], at[2])
		if i % 3 == 0 then
			EdenPlants.draw.fig(kit, 1.3 + 0.1 * kit.uneven(i), i)
		else
			EdenPlants.draw.palm(kit, 1.1 + 0.16 * kit.uneven(i), i)
		end
	end
	for i, at in { { -18, 44 }, { 34, -46 }, { -46, -44 }, { 30, 48 } } do
		start("Shade" .. i, at[1], at[2], Land.height(at[1], at[2]) - 0.2)
		Camp.tamarisk(kit, 1.5, i)
	end
	-- Ditches that bring the river to the grass, with a plank over each.
	for _, z in { -34, 36 } do
		for k = 0, 10 do
			start("Ditch" .. k % 3, -52 + k * 10, z, Land.height(-52 + k * 10, z))
			kit.add("Block", { 10.2, 0.08, 2 }, { 0, 0.02, 0 }, "river")
			for _, side in { -1, 1 } do
				kit.add("Block", { 10.2, 0.2, 0.7 }, { 0, 0.04, side * 1.2 }, "clod")
			end
		end
	end
	-- A small town of Egyptian farmers to the west, by the road.
	for k = 0, 4 do
		start("Village" .. k % 2, -60 + 3 * (k % 2), -48 + k * 7)
		Houses.house(kit, 4.6, 4.2, 2.8 + 0.4 * (k % 3), "timber", k)
	end
	-- Grass and flowers.
	for i = 1, 250 do
		local a, out = i * 2.4, 8 + 62 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local clear = x < shore(z) - 2 and (math.abs(z - 2) > 4 or x > 6)
		for _, at in F do
			clear = clear and apart(x, z, at) > 6
		end
		if clear then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.42 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.025, if i % 3 == 0 then "grassLight" else "leafLight", true)
			end
			if i % 4 == 0 then
				kit.ball({ 0.16, 0.14, 0.16 }, { 0.1, 0.42, 0.1 }, ({ "yellow", "white", "redPale" })[i % 3 + 1])
			end
		end
	end
	for i = 0, 24 do -- reeds by the water
		local z = -64 + i * 5.3
		start(EdenPlants.SOFT, shore(z) + 1.6, z, 0)
		for k = 0, 4 do
			local x = k * 0.26 - 0.5
			kit.rod({ x, -0.6, 0 }, { x * 1.4, 1.9 + 0.3 * kit.uneven(i + k), 0 }, 0.03, "reed", true)
			kit.ball({ 0.42, 0.26, 0.42 }, { x * 1.4, 2 + 0.3 * kit.uneven(i + k), 0 }, "grassLight")
		end
	end
	kit.start("FarBank", ox, oz, false, 0)
	kit.add("Block", { 130, 1, 420 }, { 170, 0, 0 }, "barleyGreen")
	kit.add("Block", { 130, 1, 420 }, { -157, 1.3, 0 }, "barleyGreen")
	for _, side in { -1, 1 } do
		for i = 0, 10 do
			kit.ball({ 8, 5, 10 }, { side * (112 + 6 * (i % 2)), 3, -140 + i * 28 }, if i % 2 == 0 then "leafDark" else "palmLeaf")
		end
	end

	start("Return", -20, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -68, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 66, 184, 1 }, { 0, -66, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
