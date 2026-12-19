--!strict
-- The hill country Abram walked (GEN 12:6-13:18), drawn small: the great trees of
-- Moreh in the north, the mountain east of Beth-el, a well, a height that looks
-- down on "all the plain of Jordan", and Mamre in the south. The text gives no
-- distances, so these are not real ones. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Canaan"
Land.ORIGIN = { 3700, 1700 }
Land.GROUND = 92
Land.MOREH = { -48, -54 }
Land.RISE = { -40, -44 } -- where Abram stands, and then builds (GEN 12:7)
Land.CAMP = { -6, -14 } -- on the mountain between Beth-el and Hai (GEN 12:8)
Land.ALTAR = { 4, -22 }
Land.WELL = { 10, 34 }
Land.WAIT = { -2, 44 } -- a thorn tree to wait by
Land.LOOKOUT = { 58, -2 }
Land.MAMRE = { -44, 54 }
Land.ALTAR3 = { -33, 48 } -- GEN 13:18

Land.PLACES = {
	moreh = { at = { -30, -36 }, face = { -42, -46 } },
	bethel = { at = { -2, -8 }, face = { 4, -20 } },
	canaanwell = { at = { -8, 22 }, face = { 8, 34 } },
	lookout = { at = { 57, 3 }, face = { 66, -1 } },
	mamre = { at = { -34, 58 }, face = { -42, 54 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local land = 2.6 + 0.7 * math.sin(x * 0.075 + 1) * math.cos(z * 0.07) + 0.25 * math.sin(x * 0.21 + z * 0.17)
	land += (6.2 - land) * smooth((34 - apart(x, z, Land.CAMP)) / 20)
	land += (4.4 - land) * smooth((12 - apart(x, z, Land.RISE)) / 9)
	land += (1.8 - land) * smooth((24 - apart(x, z, Land.WELL)) / 12)
	land += (2.4 - land) * smooth((22 - apart(x, z, Land.MAMRE)) / 9)
	-- Hills round about, and the long height in the east.
	land += smooth((-x - 68) / 20) * 6 + smooth((math.abs(z) - 70) / 18) * 5
	local ridge = smooth((x - 30) / 26)
	land += (9.2 + 0.4 * math.sin(z * 0.13) - land) * ridge
	return math.min(land, 12) + (-0.4 - math.min(land, 12)) * smooth((x - 64) / 20) -- and down to the plain
end
function Land.kind(x: number, z: number, _: number): string
	if x > 74 + 2 * math.sin(z * 0.3) or apart(x, z, Land.MAMRE) < 24 + 2 * math.sin(x * 0.5) or apart(x, z, Land.MOREH) < 22 + 2 * math.sin(z * 0.5) then
		return "LeafyGrass"
	end
	-- Green and dry ground in broad patches over the hills.
	local patch = math.sin(x * 0.09 + 0.7) * math.sin(z * 0.08 + 1) + 0.35 * math.sin(x * 0.23 - z * 0.19)
	return if apart(x, z, Land.WELL) < 11 or patch > 0.1 then "Mud" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	-- "there builded he an altar": the player only brings stones.
	{ id = "field1", group = "stones", at = { -30, -50 }, object = "Fieldstones", action = "Lift one", hold = 0.5, gives = "stone", sound = "dig" },
	{ id = "field2", group = "stones", at = { -44, -34 }, object = "Fieldstones", action = "Lift one", hold = 0.5, gives = "stone", sound = "dig" },
	{ id = "field3", group = "stones", at = { -27, -42 }, object = "Fieldstones", action = "Lift one", hold = 0.5, gives = "stone", sound = "dig" },
	-- The crowded well (GEN 13:7). Pushing in only makes it worse.
	{ id = "pushin", group = "wait", at = { 7.4, 33 }, object = "The crowded well", action = "Push in ahead of them", hold = 0.4, reach = 3 },
	{ id = "soothe1", group = "wait", at = { -4, 46 }, object = "Restless ewe", action = "Calm her", hold = 0.8, reach = 3 },
	{ id = "soothe2", group = "wait", at = { 0.5, 47 }, object = "Restless goat", action = "Calm it", hold = 0.8, reach = 3 },
	{ id = "drawwater", group = "drink", at = { 11, 35.4 }, object = "Well", action = "Draw water", hold = 1, gives = "water", reach = 3 },
	{ id = "pour1", group = "drink", at = { 14.6, 33.6 }, object = "Trough", action = "Pour it in", takes = "water" },
	{ id = "pour2", group = "drink", at = { 15.6, 36.6 }, object = "Second trough", action = "Pour it in", takes = "water", after = "pour1", says = { text = "The sheep push their noses in, all along the stone.", label = ADDED } },
	-- Joseph among his brethren at Hebron (GEN 37:2-4), and looking for them at
	-- Shechem (GEN 37:14-15).
	{ id = "hebronbread", group = "hebronmeal", at = { -46, 53 }, object = "Bread", action = "Take the basket", gives = "bread", reach = 3 },
	{ id = "hebronbro1", group = "hebronmeal", at = { -37, 60 }, object = "Your brothers", action = "Offer them bread", takes = "bread", reach = 3.4, says = { text = "They take it. Nobody says your name, and nobody makes room.", label = ADDED }, sends = { cue = "go", id = "bro", group = true, path = { { -33, 66 } }, pace = 1.2, apart = 1 } },
	{ id = "hebronbro2", group = "hebronmeal", at = { -44, 62 }, object = "Two more brothers", action = "Offer them bread", takes = "bread", after = "hebronbro1", reach = 3.4, says = { text = "They look at the coat, and not at you. Then they turn their backs.", label = ADDED }, sends = { cue = "face", at = { -60, 80 } } },
	{ id = "hebronflock", group = "hebronsheep", at = { -26, 56 }, object = "The flock", action = "Call them", reach = 4.4, sound = "bleat", sends = { cue = "follow", id = "sheepj", group = true } },
	{ id = "shechemash", group = "shechem", at = { -44, -38 }, object = "A hearth", action = "Feel the ashes", hold = 0.6, reach = 3, says = { text = "Cold. Two days old, or three.", label = ADDED } },
	{ id = "shechemtrack", group = "shechem", at = { -24, -54 }, object = "Trampled grass", action = "Look at the tracks", hold = 0.6, reach = 3.2, after = "shechemash", says = { text = "Sheep went this way. And that way, and back again.", label = ADDED } },
	{ id = "shechemcall", group = "shechem", at = { -12, -38 }, object = "Open country", action = "Call out", hold = 0.6, reach = 3.4, after = "shechemtrack", says = { text = "Only the hills answer.", label = ADDED } },
} :: { any }
for n = 1, 3 do
	table.insert(Land.SPOTS, { id = "heap" .. n, group = "stones", at = { Land.RISE[1] + 3.2 + n * 0.5, Land.RISE[2] + 2.6 - n * 0.4 }, object = "Where Abram builds", action = "Set it down", takes = "stone", reach = 3.4, after = if n > 1 then "heap" .. n - 1 else nil, sound = "tap" })
end

local function moved(kit: any, x: number, z: number, high: number, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		local p = kit.specs[i].position
		p[1], p[2], p[3] = p[1] + x, p[2] + high, p[3] + z
	end
end
local function tents(list: { { number } }, middle: { number }): (any) -> ()
	return function(kit: any)
		local base = Land.height(middle[1], middle[2])
		for _, at in list do
			moved(kit, at[1] - middle[1], at[2] - middle[2], Land.height(at[1], at[2]) - base, function()
				Camp.tent(kit, at[3])
			end)
		end
	end
end

Land.SETS = {
	altar1a = { at = Land.RISE, draw = function(kit: any)
		Camp.altar(kit, 1, 1)
	end },
	altar1 = { at = Land.RISE, draw = function(kit: any)
		Camp.altar(kit, 3, 1)
	end },
	altar2 = { at = Land.ALTAR, draw = function(kit: any)
		Camp.altar(kit, 3, 2)
	end },
	altar3 = { at = Land.ALTAR3, draw = function(kit: any)
		Camp.altar(kit, 3, 3)
	end },
	camp1 = { at = { -22, -28 }, draw = tents({ { -22, -28, 3 }, { -13, -33, 4 } }, { -22, -28 }) },
	camp = { at = Land.CAMP, draw = tents({ { -10, -18, 3 }, { -17, -10, 4 }, { -2, -2, 5 } }, Land.CAMP) },
	lots = { at = { 24, -6 }, draw = tents({ { 22, -10, 2 }, { 27, 2, 8 } }, { 24, -6 }) },
	lotsplain = { at = { 80, 22 }, draw = tents({ { 79, 18, 2 }, { 82, 28, 8 } }, { 80, 22 }) }, -- pitched below (GEN 13:12)
	mamre = { at = Land.MAMRE, draw = tents({ { -50, 50, 3 }, { -42, 44, 4 }, { -52, 60, 5 } }, Land.MAMRE) },
	shechemhearth = { at = { -44, -38 }, draw = function(kit: any)
		Camp.hearth(kit, false)
	end },
	mamrefire = { at = { -40, 56 }, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end

	for i, at in { { -52, -58 }, { -60, -46 }, { -38, -62 } } do
		start("Moreh" .. i, at[1], at[2], 0.2)
		Camp.greatTree(kit, 1.1 + 0.1 * i, i)
	end
	for i, at in { { -56, 42 }, { -34, 40 }, { -60, 56 }, { -44, 66 }, { -28, 62 } } do
		start("Mamre" .. i, at[1], at[2], 0.2)
		Camp.greatTree(kit, 1.05 + 0.08 * i, i + 4)
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	Camp.trough(kit, 5, 0, 3)
	Camp.trough(kit, 6, 2.6, 3)
	start("WaitTree", Land.WAIT[1], Land.WAIT[2], 0.1)
	EdenPlants.draw.carob(kit, 1.25, 4)

	-- Beth-el on the west and Hai on the east (GEN 12:8), seen from far off.
	for i = 0, 8 do
		local x, z = -78 - i % 3 * 5, -34 + i * 4
		start("Bethel" .. i % 3, x, z, 0.2)
		Houses.house(kit, 4.4, 4, 2.8 + i % 3 * 0.4, "timber", i)
	end
	for i = 0, 6 do
		local x, z = 40 + i % 3 * 6, -72 + i * 2.6
		start("Hai" .. i % 3, x, z, 0.3)
		Houses.house(kit, 4.2, 4, 2.6 + i % 3 * 0.5, "redPale", i + 2)
	end

	-- Fieldstones to gather, and what the player sets down.
	for _, spot in Land.SPOTS do
		if string.find(spot.id, "^field") then
			start("Field", spot.at[1], spot.at[2], 0.05)
			for k = 0, 6 do
				kit.ball({ 0.5 + 0.12 * kit.uneven(k), 0.36, 0.44 }, { math.cos(k * 2.4) * 0.6, 0.12 + k % 3 * 0.1, math.sin(k * 2.4) * 0.5 }, if k % 2 == 0 then "rock" else "rockDark")
			end
		elseif string.find(spot.id, "^heap") then
			start("Pile", spot.at[1], spot.at[2])
			local first = #kit.specs + 1
			kit.ball({ 0.55, 0.4, 0.46 }, { 0, 0.16, 0 }, "rock")
			kit.ball({ 0.42, 0.34, 0.4 }, { 0.36, 0.13, 0.2 }, "rockDark")
			for k = first, #kit.specs do
				kit.specs[k].name = "After_" .. spot.id
			end
		end
	end

	-- Olives, almonds and stones over the hills; grass and flowers between.
	for i, at in { { -20, 6 }, { 20, 8 }, { 32, 24 }, { 26, -34 }, { -62, 8 }, { -30, 14 }, { 4, 60 }, { 34, 54 }, { -10, -56 }, { 14, -60 }, { 44, 22 }, { -58, -14 } } do
		start("HillTrees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "olive", "almond", "olive", "pomegranate" })[i % 4 + 1]](kit, 1.15 + 0.12 * kit.uneven(i), i)
	end
	for i = 1, 230 do
		local a, out = i * 2.4, 8 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x < 72 and apart(x, z, Land.WELL) > 8 and apart(x, z, Land.RISE) > 3 and apart(x, z, Land.ALTAR) > 3 and apart(x, z, Land.ALTAR3) > 3 then
			if i % 8 == 0 then
				start("Rocks" .. i % 5, x, z, 0.15)
				local w = 0.8 + 0.9 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.65, w * 0.8 }, { 0, 0.12, 0 }, if i % 16 == 0 then "stone" else "stoneDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.2 }, 0.021, if i % 3 == 0 then "grassLight" else "grass", true)
				end
				if i % 5 == 0 then
					kit.ball({ 0.14, 0.12, 0.14 }, { 0.1, 0.3, 0.1 }, if i % 2 == 0 then "red" else "yellow")
				end
			end
		end
	end

	-- The plain of Jordan, "well watered every where", reaching out of sight.
	kit.start("Plain", ox, oz, false, 0)
	kit.add("Block", { 360, 1, 720 }, { 92 + 170, -0.95, 0 }, "lawn")
	for k = 0, 9 do
		local z = -324 + k * 72
		kit.add("Block", { 11, 1, 80 }, { 196 + 16 * math.sin(k * 1.3), -0.85, z }, "river", { axis = { 0, 1, 0 } })
	end
	for i = 1, 46 do -- fields, groves and palms, smaller the farther they are
		local x, z = 104 + 150 * ((i * 0.618) % 1), -190 + 380 * ((i * 0.382 + 0.1) % 1)
		kit.start("Groves" .. i % 4, ox + x, oz + z, false, -0.45)
		if i % 3 == 0 then
			kit.add("Block", { 18, 0.2, 13 }, { 0, 0.05, 0 }, if i % 2 == 0 then "barleyGreen" else "barley")
		else
			kit.ball({ 7, 5, 7 }, { 0, 2, 0 }, if i % 2 == 0 then "palmLeaf" else "leaf")
			kit.ball({ 5, 4, 5 }, { 4, 1.6, 2 }, "leafDark")
		end
	end
	for i, at in { { 168, 74 }, { 238, 120 } } do -- the cities of the plain, before GEN 19
		kit.start("Cities" .. i, ox + at[1], oz + at[2], false, -0.45)
		for k = 0, 10 do
			local w = 5 + 2 * kit.uneven(k + i * 9)
			kit.add("Block", { w, 5 + k % 4 * 1.6, w }, { math.cos(k * 2.4) * (3 + k), 2.6 + k % 4 * 0.8, math.sin(k * 2.4) * (3 + k) }, if k % 2 == 0 then "plaster" else "brick")
		end
	end
	for i, z in { -240, -90, 70, 230 } do
		kit.start("FarHills" .. i, ox, oz, false, 0)
		kit.mountain(380, -2, z, 150, 34, i)
	end

	start("Return", 2, -4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -70, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 72, 160, 1 }, { 0, -74, 160, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
