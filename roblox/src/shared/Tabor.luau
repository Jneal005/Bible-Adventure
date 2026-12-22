--!strict
-- Mount Tabor over the plain (JDG 4:6, 12, 14): a round, steep, wooded hill
-- standing alone, the flat valley below with "the river Kishon" (4:7), and
-- Sisera's chariots in rows. Kedesh in Naphtali (4:6, 10) is the small walled
-- village to the north-west, and the tent of Heber the Kenite "unto the plain of
-- Zaanaim, which is by Kedesh" (4:11) stands far off to the north-east. The
-- floodwater is a set, so it can rise after 4:15 as JDG 5:21 tells it. The plan
-- is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Tabor"
Land.ORIGIN = { 2900, 8500 }
Land.GROUND = 96
Land.BLOCKS = 22 -- the hill rises about 22 m over the plain
Land.TOP = { -40, -8 } -- the round top of Tabor
Land.CAMP = { -32, -2 } -- Barak's men on its east shoulder
Land.LOOK = { -22, 2 } -- where the plain is seen best
Land.KEDESH = { -58, -64 }
Land.TENT = { 62, -58 }
Land.RIVER = 30 -- the Kishon winds along about x = 30
Land.ROWS = { 54, 12 } -- the middle of the chariots' rows

Land.PLACES = {
	tabcamp = { at = { -24, 4 }, face = { -32, -2 } },
	tablook = { at = Land.LOOK, face = { 40, 10 } },
	tabkedesh = { at = { -46, -60 }, face = { -58, -64 } },
	tabtent = { at = { 34, -40 }, face = { 62, -58 } },
	tabwell = { at = { -18, 22 }, face = { -12, 24 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.river(z: number): number
	return Land.RIVER + 5 * math.sin(z * 0.05) + 2 * math.sin(z * 0.13 + 1)
end
function Land.height(x: number, z: number): number
	local d = math.sqrt((x - Land.TOP[1]) ^ 2 + (z - Land.TOP[2]) ^ 2)
	local hill = 21 * (1 - smooth((d - 6) / 34)) -- round and steep
	local bed = math.abs(x - Land.river(z))
	local channel = -1.2 * (1 - smooth((bed - 2) / 5))
	local rough = 0.4 * math.sin(x * 0.07 + 2) * math.cos(z * 0.06)
	return math.max(0.6, 1.6 + hill + channel + rough * smooth(d / 40))
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(x - Land.river(z)) < 3 then
		return "Mud"
	elseif height > 6 then
		return if (x + z) % 7 < 2 then "Rock" else "LeafyGrass"
	end
	return if x > 4 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "tabfill", group = "water", at = { -12, 24 }, object = "The spring at the foot of the hill", action = "Fill the water skins", hold = 0.8, reach = 3.2, sound = "rustle", gives = "skin" },
	{ id = "tabgive", group = "water", takes = "skin", at = { -30.6, -0.6 }, object = "Men of Naphtali and Zebulun, waiting", action = "Hand the skins round", hold = 0.8, tires = true, reach = 3.4, sound = "tap", says = line("They drink without taking their eyes off the plain.") },
	{ id = "tabcount", group = "watch", at = { Land.LOOK[1] + 1.4, Land.LOOK[2] - 1 }, object = "The edge, over the plain", action = "Look down at the rows of chariots", hold = 1.2, reach = 3.4, sound = "breath", says = line("You try to count them, and stop at a hundred. There are many more than a hundred.") },
} :: { any }

Land.SETS = {
	-- "The river of Kishon swept them away" (JDG 5:21): brown water over its banks.
	flood = { at = { 0, 0 }, draw = function(kit: any)
		local base = Land.height(0, 0)
		for k = 0, 23 do
			local z = -92 + k * 8
			local x = Land.river(z)
			kit.add("Block", { 18, 0.4, 8.4 }, { x, 1.8 - base, z }, "riverMud")
			for j = 0, 1 do
				kit.ball({ 3 + kit.uneven(k + j), 0.16, 1.2 }, { x + (j - 0.5) * 7, 2.02 - base, z + 2 * kit.uneven(k + j * 3) }, if j == 0 then "riverFoam" else "riverMudLight")
			end
		end
	end },
	-- Chariots left stuck and overturned in the mud; there is nobody in them.
	stuck = { at = Land.ROWS, draw = function(kit: any)
		for k = 0, 7 do
			local x, z = (k % 4 - 1.5) * 7 - 12, (k // 4 - 0.5) * 10
			kit.add("Block", { 2.2, 0.18, 1.4 }, { x, 0.5, z }, "wood", { axis = { 0.3, 0.9, 0.2 } })
			for _, s in { -1, 1 } do
				kit.add("Cylinder", { 1.3, 0.12, 1.3 }, { x + s * 1.1, 0.45 + s * 0.3, z }, "barkDark", { axis = { 1, 0, 0 } })
			end
			kit.ball({ 3, 0.3, 2.2 }, { x, 0.2, z }, "riverMud")
		end
	end },
	-- Heber's tent, seen only from far off (JDG 4:17-22): nothing inside is drawn.
	tent = { at = Land.TENT, draw = function(kit: any)
		Camp.tent(kit, 6)
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	-- The Kishon as it is before the storm: a slow stream in its bed.
	for k = 0, 23 do
		local z = -92 + k * 8
		local x = Land.river(z)
		start("Kishon", x, z)
		kit.add("Block", { 3.4, 0.2, 8.4 }, { 0, 0.1, 0 }, "riverMudLight")
	end
	for i = 0, 63 do -- oaks and terebinths on Tabor's slopes
		local a = i * 2.39
		local r = 8 + (i * 7) % 30
		local x, z = Land.TOP[1] + math.cos(a) * r, Land.TOP[2] + math.sin(a) * r
		if (x - Land.CAMP[1]) ^ 2 + (z - Land.CAMP[2]) ^ 2 > 60 and (x - Land.LOOK[1]) ^ 2 + (z - Land.LOOK[2]) ^ 2 > 40 then
			start("Oaks" .. i % 4, x, z, 0.2)
			Camp.tamarisk(kit, 0.9 + 0.3 * math.abs(kit.uneven(i)), i)
		end
	end
	for i = 1, 6 do -- the men's small fires and gear on the shoulder
		start("Camp" .. i, Land.CAMP[1] + (i % 3) * 3 - 3, Land.CAMP[2] + (i // 3) * 3 - 2)
		Camp.hearth(kit, i % 2 == 0)
	end
	start("Spring", -12, 24)
	Camp.well(kit)
	start("Kedesh", Land.KEDESH[1], Land.KEDESH[2]) -- a small walled village
	Camp.town(kit, 18, 4, 17)
	for i, at in { { -46, -68 }, { -48, -56 } } do
		start("KedeshHouse" .. i, at[1], at[2], 0.2, i == 2)
		Houses.house(kit, 4, 3.4, 2.6, "bark", i * 9)
	end
	for i = 1, 80 do -- the plain: grass and thistles
		local x, z = 6 + i * 41 % 86, -86 + i * 67 % 176
		if math.abs(x - Land.river(z)) > 5 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.35, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
			end
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(220, 0, -60, 140, 24, 6, { "grass", "rock" }) -- the hills beyond the plain
	kit.mountain(40, 0, 230, 140, 30, 3, { "rock", "grass" }) -- toward Carmel
	kit.mountain(-220, 0, -40, 140, 26, 12, { "grass", "rock" })

	start("Return", -14, 18)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 180 }, { 88, 0, 1, 180 }, { 0, 90, 180, 1 }, { 0, -90, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
