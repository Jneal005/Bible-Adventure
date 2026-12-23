--!strict
-- The land of Gilead, for GEN 31:22-33:17: the mount where Laban overtook Jacob,
-- the camp Jacob called Mahanaim, the ford Jabbok, the plain where Esau came, and
-- Succoth. In the Bible these lie days apart; here they are one valley (Gameplay
-- addition). What it looked like is Creative reconstruction. Pure, in metres;
-- +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Jabbok"
Land.ORIGIN = { 3700, 3700 }
Land.GROUND = 92
Land.BLOCKS = 16
Land.WATER = true
Land.GALEED = { -8, -58 } -- the camp in the mount
Land.HEAP = { -5.6, -55 }
Land.MAHANAIM = { 10, -20 }
Land.RIDGE = { 50, -36 }
Land.FORD = { 4, 14 }
Land.FAR = { 8, 31 } -- the fire on the far side
Land.SUCCOTH = { -52, 42 }
Land.BANDS = { { 36, -6 }, { -30, -14 } }
Land.DROVES = { { -32, -7 }, { -17, -7 }, { -2, -7 }, { 14, -7 }, { 30, -7 } }
Land.HOST = { 5, 77 } -- the middle of the four hundred

Land.PLACES = {
	galeedcamp = { at = { -3, -45 }, face = { -6, -56 } },
	mahanaim = { at = { 10, -11 }, face = { 12, -22 } },
	droves = { at = { -24, 1 }, face = { -32, -7 } },
	jabboknight = { at = { 1, -3 }, face = { 4, 14 } },
	jabbokbank = { at = { 6, 25 }, face = { 4, 3 } },
	jabbokmeet = { at = { 12.5, 47.5 }, face = { 5, 64 } },
	succoth = { at = { -42, 36 }, face = { -54, 43 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function bank(x: number): number -- the middle of the brook
	return Land.FORD[2] + 3 * math.sin((x - Land.FORD[1]) * 0.07)
end
Land.bank = bank

function Land.height(x: number, z: number): number
	local land = 1.9 + 0.2 * math.sin(x * 0.13) * math.cos(z * 0.1) + 0.08 * math.sin(x * 0.37 + z * 0.29)
	land += 6 * smooth((-32 - z) / 17) -- up into the mount
	land += 5 * smooth((20 - apart(x, z, Land.RIDGE)) / 13) * (1 - 0.6 * smooth((-32 - z) / 17))
	land += 6 * smooth((math.abs(x) - (if z > 20 then 66 else 56)) / 16)
	land += 4.5 * smooth((z - 66) / 12) -- the rise Esau comes over
	local bed = -1.5 + 1.2 * smooth((8 - math.abs(x - Land.FORD[1])) / 4) -- shallow only at the ford
	return math.min(land + (bed - land) * smooth((7 - math.abs(z - bank(x))) / 4), 17)
end
function Land.kind(x: number, z: number, _: number): string
	local brook = math.abs(z - bank(x))
	if brook < 3.6 then
		return "Sand"
	elseif brook < 10 + 2 * math.sin(x * 0.3) or apart(x, z, Land.SUCCOTH) < 17 + 2 * math.sin(x * 0.5) then
		return "LeafyGrass"
	end
	return if math.sin(x * 0.12 + 1) * math.sin(z * 0.1) + 0.3 * math.sin(x * 0.4 + z * 0.3) > 0.1 then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
Land.SPOTS = {
	-- "Gather stones" (GEN 31:46).
	{ id = "heapstone1", group = "heap", at = { -15, -51 }, object = "Stones", action = "Take one up", gives = "stone", reach = 3 },
	{ id = "heapstone2", group = "heap", at = { 4, -50 }, object = "Stones", action = "Take one up", gives = "stone", reach = 3 },
	-- The two bands (GEN 32:7).
	{ id = "bandgoats", group = "bandone", at = { 2, -15 }, object = "Goats", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "goata", group = true } },
	{ id = "bandherd", group = "bandone", at = { -7, -20 }, object = "Cows", action = "Call them", reach = 4.4, sends = { cue = "follow", id = "cow", group = true } },
	{ id = "bandsheep", group = "bandtwo", at = { 18, -13 }, object = "Sheep", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "sheepa", group = true } },
	{ id = "bandcamels", group = "bandtwo", at = { 24, -22 }, object = "Camels", action = "Take the ropes", reach = 4.6, sends = { cue = "follow", id = "camel", group = true } },
	-- The night crossing, and the fire on the far side.
	{ id = "lastgoats", group = "crossing", at = { -8, -4 }, object = "Goats", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "goatn", group = true } },
	{ id = "farfire", group = "crossing", at = Land.FAR, object = "Hearth", action = "Light the fire", hold = 1, reach = 3.8, after = "lastgoats", sends = { cue = "show", set = "jabbok_farfire", fade = 1 } },
	-- Succoth (GEN 33:17).
	{ id = "cutbranch", group = "booths", at = { -43, 27 }, object = "Willow", action = "Cut green branches", gives = "branches", hold = 0.6, reach = 3.4, sound = "rustle" },
	{ id = "booth1", group = "booths", at = { -48, 38 }, object = "Booth", action = "Lay them on the roof", takes = "branches", hold = 0.6, reach = 3.4, sound = "rustle" },
	{ id = "booth2", group = "booths", at = { -54, 43 }, object = "Booth", action = "Lay them on the roof", takes = "branches", hold = 0.6, reach = 3.4, sound = "rustle", says = { text = "Poles and leaves: a little shade, quickly made. The word for such a booth is sukkah, and many of them are sukkoth.", label = PERIOD } },
	{ id = "booth3", group = "booths", at = { -59, 49 }, object = "Booth", action = "Lay them on the roof", takes = "branches", hold = 0.6, reach = 3.4, sound = "rustle" },
} :: { any }
for n = 1, 4 do
	table.insert(Land.SPOTS, { id = "witness" .. n, group = "heap", at = { Land.HEAP[1], Land.HEAP[2] + 0.01 * n }, object = "The heap", action = "Lay it on", takes = "stone", after = if n > 1 then "witness" .. n - 1 else nil, reach = 4.2 })
end
local COUNTS = {
	{ "Goats", "Two hundred she goats, and twenty he goats (GEN 32:14)." },
	{ "Sheep", "Two hundred ewes, and twenty rams (GEN 32:14)." },
	{ "Camels", "Thirty milch camels with their colts (GEN 32:15). You can see only the nearest." },
	{ "Cows", "Forty kine, and ten bulls (GEN 32:15)." },
	{ "Asses", "Twenty she asses, and ten foals (GEN 32:15). This drove is yours to lead." },
}
for n, at in Land.DROVES do
	table.insert(Land.SPOTS, {
		id = "count" .. n, group = "droves", at = { at[1], at[2] + 2.4 }, object = COUNTS[n][1], action = "Count the drove", hold = 0.8, reach = 4,
		after = if n > 1 then "count" .. n - 1 else nil, says = { text = COUNTS[n][2], label = ADDED },
		sends = if n < 5
			then { cue = "go", id = "drove" .. n, group = true, path = { { 4, 2 }, { 4, 25 }, { 5, 84 } }, pace = 1.8, apart = 0.8, gone = true }
			else { cue = "follow", id = "drove5", group = true },
	})
end

-- Draws something at a place of its own within a set.
local function moved(kit: any, x: number, z: number, high: number, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		local spec = kit.specs[i]
		spec.position[1] += x
		spec.position[2] += high
		spec.position[3] += z
	end
end
-- Tents of one camp, each on its own ground; the set's middle gives the height.
local function tents(middle: { number }, list: { { number } }): any
	return { at = middle, draw = function(kit: any)
		for _, at in list do
			moved(kit, at[1] - middle[1], at[2] - middle[2], Land.height(at[1], at[2]) - Land.height(middle[1], middle[2]), function()
				Camp.tent(kit, at[3])
			end)
		end
	end }
end
local function fire(at: { number }): any
	return { at = at, draw = function(kit: any)
		Camp.hearth(kit, true)
	end }
end

Land.SETS = {
	galeed = tents(Land.GALEED, { { -18, -61, 1 }, { 8, -60, 5 }, { -9, -66, 3 }, { 1, -67, 4 } }),
	laban = tents({ 28, -56 }, { { 24, -55, 2 }, { 32, -60, 6 } }), -- "pitched in the mount" (GEN 31:25)
	galeedfire = fire({ -2, -56 }),
	pillar = { at = { -9.4, -56 }, draw = function(kit: any) -- GEN 31:45
		kit.ball({ 0.7, 1.7, 0.55 }, { 0, 0.7, 0 }, "stone")
		for k = 0, 4 do
			kit.ball({ 0.34, 0.2, 0.3 }, { math.cos(k * 1.3) * 0.42, 0.07, math.sin(k * 1.3) * 0.36 }, "stoneDark")
		end
	end },
	heaped = { at = Land.HEAP, draw = function(kit: any) -- what the others bring
		for k = 0, 26 do
			local row = if k < 13 then 0 elseif k < 21 then 1 else 2
			local a, out = k * 2.4, (1.5 - row * 0.45) * math.sqrt(((k * 7) % 13 + 1) / 13)
			kit.ball({ 0.6, 0.36, 0.5 }, { math.cos(a) * out, 0.12 + row * 0.28, math.sin(a) * out }, if k % 3 == 0 then "rockDark" else "rock")
		end
	end },
	camp = tents(Land.MAHANAIM, { { 0, -29, 1 }, { 11, -31, 5 }, { 22, -30, 3 } }),
	campfire = fire({ 8, -21 }),
	far = tents(Land.FAR, { { 0, 39, 1 }, { 14, 40, 5 } }),
	farfire = fire(Land.FAR),
	-- "And with him four hundred men" (GEN 33:1): all four hundred, small and plain.
	host = { at = Land.HOST, draw = function(kit: any)
		local colors = { "woolDark", "red", "wool", "woolTan" }
		for row = 0, 15 do
			for k = 0, 24 do
				local x = (k - 12) * 1.25 + 0.3 * kit.uneven(row * 25 + k)
				local z = (row - 7.5) * 0.85
				local y = Land.height(Land.HOST[1] + x, Land.HOST[2] + z) - Land.height(Land.HOST[1], Land.HOST[2])
				kit.ball({ 0.55, 1.5, 0.45 }, { x, y + 0.7, z }, colors[(row * 3 + k * 7) % 4 + 1])
				kit.ball({ 0.3, 0.34, 0.3 }, { x, y + 1.56, z }, if (row + k) % 3 == 0 then "cloth" else "skin")
			end
		end
	end },
	house = { at = { -58, 34 }, draw = function(kit: any) -- "built him an house" (GEN 33:17)
		kit.add("Block", { 5, 2.5, 4 }, { 0, 1.25, 0 }, "brick", { collide = true })
		kit.add("Block", { 5.4, 0.25, 4.4 }, { 0, 2.6, 0 }, "plaster")
		kit.add("Block", { 1, 1.8, 0.1 }, { 0.6, 0.9, 2.02 }, "shade")
		for k = 0, 5 do
			kit.rod({ -2.3 + k * 0.9, 2.42, -2.4 }, { -2.3 + k * 0.9, 2.42, 2.5 }, 0.07, "wood")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	for n, at in { { -2, -56 }, { 8, -21 }, Land.FAR } do
		start("Cold" .. n, at[1], at[2])
		Camp.hearth(kit, false)
	end
	for _, at in { { -15, -51 }, { 4, -50 } } do
		start("Stones", at[1], at[2], 0.05)
		for k = 0, 5 do
			kit.ball({ 0.5, 0.34, 0.42 }, { math.cos(k * 1.1) * 0.6, 0.12 + k // 4 * 0.25, math.sin(k * 1.1) * 0.5 }, if k % 2 == 0 then "rock" else "rockDark")
		end
	end
	start("Heap", Land.HEAP[1], Land.HEAP[2])
	for n = 1, 4 do
		local a = n * 1.57
		for k = 0, 1 do
			kit.add("Ball", { 0.56, 0.4, 0.46 }, { math.cos(a + k * 0.6) * (1.2 - k * 0.5), 0.34 + k * 0.4, math.sin(a + k * 0.6) * (1.2 - k * 0.5) }, if k == 0 then "stone" else "stoneDark", { name = "After_witness" .. n })
		end
	end
	for n, at in { { -48, 38 }, { -54, 43 }, { -59, 49 } } do
		start("Booths", at[1], at[2])
		for _, x in { -1.6, 1.6 } do
			for _, z in { -1.3, 1.3 } do
				kit.rod({ x, 0, z }, { x, 2.1, z }, 0.07, "bark")
			end
			kit.rod({ x, 2.05, -1.5 }, { x, 2.05, 1.5 }, 0.05, "barkDark", true)
		end
		for k = 0, 3 do
			kit.rod({ -1.9, 2.14, -1.2 + k * 0.8 }, { 1.9, 2.14, -1.2 + k * 0.8 }, 0.04, "bark", true)
		end
		for k = 0, 11 do
			kit.add("Ball", { 1.1, 0.34, 0.9 }, { (k % 4 - 1.5) * 1.0, 2.3 + 0.06 * (k % 3), (k // 4 - 1) * 1.0 }, if k % 2 == 0 then "leaf" else "leafDark", { name = "After_booth" .. n })
		end
	end

	-- Stones mark the ford on both sides.
	for i, at in { { -2.5, 6 }, { 10.5, 6 }, { -2.5, 22 }, { 10.5, 22 } } do
		start("Markers", at[1], at[2], 0.15)
		for k = 0, 2 do
			kit.ball({ 0.9 - k * 0.2, 0.6, 0.8 - k * 0.2 }, { 0.05 * k, 0.3 + k * 0.5, 0 }, if (i + k) % 2 == 0 then "stone" else "stoneDark")
		end
	end
	for i = 0, 40 do
		local x = -72 + i * 3.6
		if math.abs(x - Land.FORD[1]) > 9 then
			start(EdenPlants.SOFT, x, bank(x) + (if i % 2 == 0 then -1 else 1) * (6 + 0.7 * kit.uneven(i)), 0.1)
			for k = 1, 5 do
				kit.rod({ k * 0.1 - 0.3, 0, 0.05 * k }, { k * 0.14 - 0.4, 1.1 + 0.15 * kit.uneven(i + k), 0.08 * k }, 0.02, "reed", true)
			end
		end
	end
	for i, at in { { -43, 25 }, { -24, 3 }, { 24, 25 }, { 46, 2 }, { -14, 26 }, { 60, 24 } } do
		start("RiverTrees" .. i % 2, at[1], at[2], 0.1)
		EdenPlants.draw[if i == 1 or i % 2 == 0 then "willow" else "poplar"](kit, 1.1 + 0.1 * kit.uneven(i), i)
	end
	for i, at in { { -30, -44 }, { 20, -46 }, { -40, -28 }, { -22, -30 }, { 34, -22 }, { -60, -50 }, { 56, -62 }, { -24, 58 }, { 34, 50 }, { -34, 66 }, { 48, 66 }, { -66, 20 }, { -2, -74 }, { -28, -72 } } do
		start("GileadTrees" .. i % 4, at[1], at[2], 0.2)
		EdenPlants.draw[({ "olive", "almond", "carob" })[i % 3 + 1]](kit, 1.05 + 0.12 * kit.uneven(i), i)
	end
	for i = 1, 230 do
		local a, out = i * 2.4, 6 + 78 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local clear = math.abs(z - bank(x)) > 8 and (math.abs(x - 4) > 9 or z < -30) and apart(x, z, Land.GALEED) > 18 and apart(x, z, Land.SUCCOTH) > 14 and z < 66
		if clear and not (z > -12 and z < 2) then
			if i % 5 == 0 then
				start("Rocks" .. i % 4, x, z, 0.15)
				local w = 0.8 + 1.0 * math.abs(kit.uneven(i))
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

	start("Return", -10, -42)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -73, 0, 1, 184 }, { 73, 0, 1, 184 }, { 0, 88, 170, 1 }, { 0, -82, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 80, wall[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
