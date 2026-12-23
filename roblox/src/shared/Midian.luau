--!strict
-- "The land of Midian", with the well where Moses sat down (EXO 2:15-17), the
-- tents of Reuel, also called Jethro, "the priest of Midian" (EXO 2:16, 2:18,
-- 3:1), and across the desert a shelf of "the mountain of God, even Horeb" (EXO
-- 3:1). Where these places were is not known; the land is drawn as dry gravel and
-- granite with acacias (Historical context), and its plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Midian"
Land.ORIGIN = { 600, 3700 }
Land.GROUND = 92
Land.BLOCKS = 16
local LEVEL = 1.6
Land.WELL = { -30, 30 }
Land.CAMP = { -54, 52 }
Land.SHELF = { 42, -38 } -- a level place on Horeb's side
local HIGH = 8
Land.BUSH = { 46, -42 }
Land.HOLY = { 42.4, -38.4 } -- "the place whereon thou standest" (EXO 3:5)
Land.ROD = { 43.6, -37 }
local POOL = { 5, -11 }

Land.PLACES = {
	midianwell = { at = { -25.4, 38.4 }, face = { -32, 33 } },
	midiancamp = { at = { -46, 46 }, face = { -54, 54 } },
	desertedge = { at = { -24, 10 }, face = { 10, -14 } },
	holyground = { at = Land.HOLY, face = Land.BUSH },
	horebmeet = { at = { 17.6, -26.4 }, face = { 22, -23.6 } },
	horebfoot = { at = { 33, -30 }, face = Land.BUSH },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local land = LEVEL + 0.5 * math.sin(x * 0.06) * math.cos(z * 0.05 + 1) * smooth((apart(x, z, Land.WELL) - 12) / 14) * smooth((apart(x, z, Land.CAMP) - 16) / 10)
	-- Horeb: an easy slope up from the south-west to the shelf, then steep.
	local up = (x - z) * 0.7071
	land += (HIGH - land) * smooth((up - 28) / 26) * smooth((46 - math.abs(x + z - 4)) / 20)
	land += (14.5 - land) * smooth((up - 66) / 12)
	land += (HIGH - land) * smooth((11 - apart(x, z, Land.SHELF)) / 4)
	return land
end
function Land.kind(x: number, z: number, _: number): string
	local up = (x - z) * 0.7071
	if up > 40 + 2 * math.sin(x * 0.3) and apart(x, z, Land.SHELF) > 8 then
		return "Slate"
	end
	return if apart(x, z, Land.WELL) < 9 and math.sin(x) * math.cos(z) > 0.2 then "LeafyGrass" else "Sand"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "poolclear", group = "rockpool", at = POOL, object = "A rock pool", action = "Lift the stones out", hold = 0.6, strokes = 3, reach = 4, sound = "dig" },
	{ id = "strayeast", group = "strays", at = { 30, -8 }, object = "A goat on a ledge", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat" },
	{ id = "straynorth", group = "strays", at = { 9, -33 }, object = "A goat among the rocks", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat" },
	-- EXO 3:5 and the signs of EXO 4: only what is commanded, when it is commanded.
	{ id = "shoesoff", group = "shoes", at = Land.HOLY, object = "Holy ground", action = "Put off thy shoes", hold = 1, reach = 4 },
	{ id = "rodcast", group = "rodcast", at = Land.HOLY, object = "The rod in your hand", action = "Cast it on the ground", hold = 0.5, reach = 4, sound = "tap" },
	{ id = "rodtake", group = "rodtake", at = Land.ROD, object = "The serpent", action = "Take it by the tail", hold = 0.8, reach = 3 },
	{ id = "handin", group = "handin", at = Land.HOLY, object = "Your cloak", action = "Put your hand in, and take it out", hold = 1, reach = 5, sound = "rustle" },
	{ id = "handout", group = "handout", at = { Land.HOLY[1], Land.HOLY[2] + 0.02 }, object = "Your cloak", action = "Put your hand in again, and take it out", hold = 1, reach = 5, sound = "rustle" },
	-- EXO 4:20: getting the ass ready.
	{ id = "ridewater", group = "riding", at = { -48.6, 51.4 }, object = "Water skin", action = "Take it up", gives = "skin", reach = 2.8 },
	{ id = "rideskin", group = "riding", at = { -42.4, 42.4 }, object = "The donkey", action = "Tie the water skin on", takes = "skin", reach = 3 },
	{ id = "ridecloth", group = "riding", at = { -53, 46.8 }, object = "Rolled tent cloth", action = "Take it up", gives = "tent", reach = 2.8 },
	{ id = "rideroll", group = "riding", at = { -42.2, 42.6 }, object = "The donkey", action = "Tie the cloth on", takes = "tent", reach = 3 },
} :: { any }
Land.SETS = {
	trough = { at = { -30, 33.4 }, draw = function(kit: any) -- "filled the troughs" (EXO 2:16)
		for _, x in { -3, 1.6 } do
			kit.add("Block", { 3.6, 0.05, 0.62 }, { x, 0.4, 0 }, "water")
		end
	end },
	-- "The bush burned with fire, and the bush was not consumed" (EXO 3:2). Only
	-- flame; nothing and nobody is drawn in it.
	bushfire = { at = Land.BUSH, draw = function(kit: any)
		for k = 0, 29 do -- tongues, tall in the middle; each one leaps by itself (client/Flames)
			local a, out = k * 2.4, 1.2 * math.sqrt((k + 0.5) / 30)
			local tall = 1.9 - out * 0.8 + 0.3 * kit.uneven(k)
			kit.add("Ball", { 0.36 + 0.1 * kit.uneven(k + 7), tall, 0.36 }, { math.cos(a) * out, 0.5 + tall * 0.5 + 0.5 * (1.2 - out), math.sin(a) * out }, if k % 3 == 1 then "flameGlow" else "flameDeep", { name = "Flame" })
		end
		kit.add("Ball", { 0.7, 1.5, 0.7 }, { 0, 1.5, 0 }, "flame", { name = "Fire" })
	end },
	holy = { at = Land.HOLY, draw = function(kit: any) -- a faint brightness on the ground
		for k = 0, 1 do
			kit.add("Cylinder", { 10 - k * 3.4, 0.03, 10 - k * 3.4 }, { 1.4, 0.03 + k * 0.02, -1.4 }, "flameLight", { name = "Halo" })
		end
	end },
} :: { [string]: any }

-- An acacia: a leaning trunk and a flat top (period guide, Exodus).
function Land.acacia(kit: any, s: number, seed: number)
	local lean = 0.5 * kit.uneven(seed)
	kit.chain({ { 0, -0.2, 0 }, { lean * 0.5 * s, 1.1 * s, 0.1 }, { lean * 1.3 * s, 2.2 * s, 0.2 } }, 0.15 * s, { "barkDark", "bark" })
	kit.add("Cylinder", { 0.5 * s, 2.2 * s, 0.5 * s }, { lean * 0.5 * s, 1 * s, 0 }, "bark", { hidden = true, collide = true })
	for k = 0, 4 do
		local a = k * 1.26 + seed
		local x, z = lean * 1.3 * s + math.cos(a) * 1.5 * s, math.sin(a) * 1.5 * s
		kit.rod({ lean * 1.3 * s, 2.2 * s, 0.2 }, { x, 3 * s, z }, 0.07 * s, "bark", true)
		kit.ball({ 2.3 * s, 0.55 * s, 2 * s }, { x, (3.1 + 0.12 * kit.uneven(seed + k)) * s, z }, if k % 2 == 0 then "leafDark" else "leaf")
	end
	kit.ball({ 2.6 * s, 0.6 * s, 2.4 * s }, { lean * 1.3 * s, 3.4 * s, 0 }, "leaf")
end

local function named(kit: any, name: string, draw: () -> ()) -- scenery that a piece of work takes away or leaves
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	start("Troughs", -30, 33.4)
	Camp.trough(kit, -3, 0, 4)
	Camp.trough(kit, 1.6, 0, 4)

	-- The priest of Midian's tents.
	for i, at in { { -56, 46 }, { -62, 58 }, { -48, 60 } } do
		start("Tent" .. i, at[1], at[2])
		Camp.tent(kit, i)
	end
	start("Hearth", -53, 53)
	Camp.hearth(kit, true)
	Camp.quern(kit, 3, 1.4)
	for k = 0, 2 do
		Camp.jar(kit, 4 + k * 0.7, -1.6, 0.9)
	end
	start("Fold", -40, 62)
	Camp.fold(kit, 5)

	for i, at in { { -18, 24 }, { -42, 20 }, { -14, 46 }, { -64, 34 }, { 2, 16 }, { 18, 34 }, { 34, 16 }, { -34, -8 }, { -58, -18 }, { 8, 58 }, { 46, 46 }, { 58, 8 }, { -12, -38 }, { -44, -50 }, { 26, -22 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Land.acacia(kit, 1.1 + 0.3 * kit.uneven(i), i)
	end
	for i, at in { { -27, 26 }, { -34, 27 } } do
		start("Palms" .. i, at[1], at[2])
		EdenPlants.draw.palm(kit, 1.2, i)
	end
	for i = 1, 90 do -- rocks, more of them toward the mountain
		local a, out = i * 2.4, 14 + 66 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local up = (x - z) * 0.7071
		if apart(x, z, Land.WELL) > 8 and apart(x, z, Land.CAMP) > 14 and apart(x, z, Land.SHELF) > 8 and (i % 3 == 0 or up > 20) then
			start("Rocks" .. i % 4, x, z)
			local s = if up > 34 then 1.6 + 0.8 * kit.uneven(i) else 0.6 + 0.3 * kit.uneven(i)
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rock")
		end
	end
	for i = 1, 120 do -- dry tufts, thorny and grey
		local a, out = i * 2.4 + 1, 8 + 70 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if apart(x, z, Land.WELL) > 4 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 3 == 0 then "thorn" elseif i % 3 == 1 then "straw" else "reed", true)
			end
		end
	end
	-- Where the mountain sheds its rain (Creative reconstruction).
	start("Pool", POOL[1], POOL[2])
	kit.add("Cylinder", { 3.6, 0.06, 3.6 }, { 0, 0.03, 0 }, "water")
	for k = 0, 10 do
		local a = k * math.pi * 2 / 11
		local s = 0.9 + 0.25 * kit.uneven(k)
		kit.ball({ 1.2 * s, 0.6 * s, 0.9 * s }, { math.cos(a) * 2.1, 0.12, math.sin(a) * 2.1 }, if k % 2 == 0 then "rock" else "rockDark")
	end
	named(kit, "Before_poolclear", function()
		for k = 0, 4 do
			kit.ball({ 0.8, 0.5, 0.7 }, { math.cos(k * 1.3) * 0.8, 0.14, math.sin(k * 1.3) * 0.7 }, if k % 2 == 0 then "rockRed" else "rock")
		end
	end)
	-- The bush, a low desert thorn (EXO 3:2); its kind is not told.
	start("Bush", Land.BUSH[1], Land.BUSH[2])
	for k = 0, 7 do
		local a = k * math.pi / 4
		kit.rod({ 0, -0.1, 0 }, { math.cos(a) * 0.9, 1.3 + 0.3 * kit.uneven(k), math.sin(a) * 0.9 }, 0.05, "bark", true)
	end
	for k = 0, 20 do
		local a, up = k * 2.4, (k + 0.5) / 21
		local out = 1.15 * math.sqrt(1 - (up - 0.35) ^ 2 * 1.6)
		kit.ball({ 0.62, 0.42, 0.62 }, { math.cos(a) * out, 0.45 + up * 1.35, math.sin(a) * out }, ({ "leaf", "leafDark", "thorn" })[k % 3 + 1])
	end
	kit.add("Cylinder", { 5.4, 5, 5.4 }, { 0, 2, 0 }, "stone", { hidden = true, collide = true }) -- "Draw not nigh hither" (EXO 3:5)
	start("Shoes", Land.HOLY[1] - 0.6, Land.HOLY[2] + 0.5)
	named(kit, "After_shoesoff", function()
		for _, side in { -0.09, 0.11 } do
			kit.add("Block", { 0.12, 0.04, 0.28 }, { side, 0.05, side * 0.4 }, "leather")
			kit.add("Block", { 0.13, 0.05, 0.04 }, { side, 0.09, side * 0.4 + 0.04 }, "leather")
		end
	end)
	local BARE = { "rockRed", "rockRedDark" } -- red desert rock, dry to the top
	-- The mountain itself, and others round about.
	kit.start("Horeb", ox, oz, false, 0)
	kit.mountain(96, 0, -96, 96, 74, 3, BARE)
	kit.mountain(-30, 0, -150, 110, 46, 5, BARE)
	kit.mountain(150, 0, 30, 110, 44, 8, BARE)
	kit.mountain(-150, 0, -50, 100, 34, 11, BARE)
	kit.mountain(-120, 0, 140, 110, 30, 14, BARE)
	kit.mountain(60, 0, 160, 120, 32, 17, BARE)

	start("Return", -18, 34)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -78, 0, 1, 170 }, { 72, 0, 1, 170 }, { 0, 76, 170, 1 }, { 0, -72, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
