--!strict
-- The north shore of the Sea of Galilee, drawn close together: Capernaum's black
-- basalt houses and stone harbour, two fishing boats about eight metres long at
-- the quay (Simon's and Zebedee's, LUK 5:2-3, 5:7), a third far out on the water
-- for the storm (MRK 4:36), the synagogue ruler's house with its courtyard (MRK
-- 5:22, 5:38), a grassy hillside above the lake for the sermon (MAT 5:1), and a
-- second grassy slope that stands for the far shore (JHN 6:1, 6:10). The boats
-- follow the first-century boat found in the lake's mud; the layout is Creative
-- reconstruction. Pure, in metres; +X is east (out on the lake), +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Galilee"
Land.ORIGIN = { 600, 12500 }
Land.GROUND = 125
Land.BLOCKS = 12
Land.SHORE = 0 -- the water begins at x = 0
Land.QUAY = { -4, 0 }
Land.SIMON = { 8, -6 } -- Simon's boat at the quay
Land.ZEBEDEE = { 8, 6 } -- Zebedee's boat
Land.OUT = { 50, 0 } -- one of the "other little ships", out on the lake
Land.MASTER = { 48, 16 } -- the boat Jesus sleeps in, alongside
Land.DECK = 2.2
Land.WATER = 1.2
Land.JAIRUS = { -30, -12 } -- the ruler's house; its courtyard opens east
Land.LANE = { -16, -12 }
Land.MOUNT = { -30, 40 } -- the hillside above the lake
Land.FAR = { -44, -44 } -- the grassy slope across the water
Land.WALK = 30 -- the strip of water he walks on, at z = 30 (JHN 6:19)

Land.PLACES = {
	galquay = { at = { -8, 3 }, face = Land.ZEBEDEE },
	galdeck = { at = { Land.ZEBEDEE[1] - 3, Land.ZEBEDEE[2] }, face = Land.SIMON },
	galout = { at = { Land.OUT[1] - 3, Land.OUT[2] + 0.4 }, face = Land.MASTER },
	gallane = { at = { -8, -12 }, face = Land.LANE },
	galcourt = { at = { -24, -12 }, face = Land.JAIRUS },
	galmount = { at = { -12, 34 }, face = Land.MOUNT },
	galfar = { at = { -30, -36 }, face = Land.FAR },
	galshore = { at = { -2, 24 }, face = { 40, 30 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function onDeck(x: number, z: number): boolean -- the decks and the quay are raised ground
	if x > -8 and x < 0 and math.abs(z) < 2 then
		return true
	end
	for _, b in { Land.SIMON, Land.ZEBEDEE, Land.OUT, Land.MASTER } do
		if math.abs(z - b[2]) < 1.2 and math.abs(x - b[1]) < 4.2 then
			return true
		end
	end
	return false
end
local function walk(x: number, z: number): boolean
	return math.abs(z - Land.WALK) < 1.2 and x > 14 and x < 60
end
function Land.height(x: number, z: number): number
	if onDeck(x, z) then
		return Land.DECK
	elseif walk(x, z) then
		return Land.WATER + 0.3 -- the top of the water
	elseif x > Land.SHORE + 2 then
		return 0.6 -- the lake bed, under the water
	end
	local mount = 9 * (1 - smooth(math.sqrt((x - Land.MOUNT[1]) ^ 2 + (z - Land.MOUNT[2]) ^ 2) / 30))
	local far = 7 * (1 - smooth(math.sqrt((x - Land.FAR[1]) ^ 2 + (z - Land.FAR[2]) ^ 2) / 26))
	local rough = 0.3 * math.sin(z * 0.13) * math.cos(x * 0.11)
	return math.clamp(2 + mount + far + rough * smooth((-x - 4) / 6), 0.6, 12)
end
function Land.kind(x: number, z: number, height: number): string
	if onDeck(x, z) then
		return if x < 0 then "Basalt" else "WoodPlanks"
	elseif walk(x, z) then
		return "Water"
	elseif x > -4 then
		return if x > 2 then "Sand" else "Pebble"
	elseif height > 4 then
		return "Grass"
	end
	return if z > -24 and z < 4 then "Basalt" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local Q, Z, O, J, F = Land.QUAY, Land.ZEBEDEE, Land.OUT, Land.JAIRUS, Land.FAR
local function fragment(i: number): any
	local a = i * 2.4
	local r = 6 + (i % 4) * 3
	local made = { id = "galfrag" .. i, group = "fragments", at = { F[1] + 4 + math.cos(a) * r, F[2] + 4 + math.sin(a) * r }, object = "Pieces of bread left on the grass", action = "Gather them into the basket", hold = 0.5, reach = 3, sound = "rustle" }
	if i == 12 then
		made.says = line("Twelve baskets, full. More than you brought, more than anyone brought.")
	end
	return made
end
local function serve(i: number): any
	return { id = "galserve" .. i, group = "serve", takes = "bread", at = { F[1] + 2 + i * 4, F[2] + 8 + (i % 2) * 2 }, object = "A group sitting on the grass", action = "Hand out bread and fish", hold = 0.6, reach = 3, sound = "rustle" }
end
local function basket(i: number): any
	local made = { id = "galbasket" .. i, group = "serve", at = { F[1] + 6, F[2] + 2 }, object = "The basket", action = "Fill your arms again", hold = 0.5, reach = 3, sound = "rustle", gives = "bread" }
	if i > 1 then
		made.after = "galserve" .. (i - 1)
	end
	if i == 3 then
		made.says = line("You keep reaching in, and it is never empty.")
	end
	return made
end
Land.SPOTS = {
	-- episode 52
	{ id = "galwash", group = "nets", at = { Q[1] - 4, Q[2] + 4 }, object = "The nets, after a night with nothing", action = "Wash out the weed and mud", strokes = 3, reach = 3, sound = "rustle" },
	{ id = "galmend", group = "nets", after = "galwash", at = { Q[1] - 6, Q[2] + 5 }, object = "A tear in the net", action = "Tie new knots", strokes = 4, reach = 3, sound = "tap", says = line("Not one fish all night. Nobody says much.") },
	{ id = "galspread", group = "nets", after = "galmend", at = { Q[1] - 8, Q[2] + 3 }, object = "The washed net", action = "Spread it on the stones to dry", hold = 1, reach = 3, sound = "rustle" },
	{ id = "galrow", group = "partners", at = { Z[1] - 1, Z[2] + 0.4 }, object = "An oar", action = "Row hard for Simon's boat", strokes = 8, beat = 0.9, reach = 3, sound = "breath" },
	{ id = "galhaul", group = "partners", after = "galrow", at = { Z[1] + 1.4, Z[2] - 0.4 }, object = "The net, heavy with fish", action = "Haul it in together", strokes = 8, beat = 1.1, reach = 3, sound = "groan", says = line("Both boats so full of fish they ride low in the water.") },
	{ id = "galbirds", group = "look", at = { Land.MOUNT[1] + 8, Land.MOUNT[2] - 6 }, object = "Birds over the hillside", action = "Watch them", hold = 1.2, reach = 4, sound = "wings" },
	{ id = "gallilies", group = "look", at = { Land.MOUNT[1] + 4, Land.MOUNT[2] + 8 }, object = "Wild flowers in the grass", action = "Look closely", hold = 1.2, reach = 3, sound = "breath" },
	{ id = "galreef", group = "storm", at = { O[1], O[2] - 0.6 }, object = "The sail, cracking in the wind", action = "Reef it in", strokes = 4, reach = 3, sound = "rustle" },
	{ id = "galbail", group = "storm", after = "galreef", at = { O[1] - 1.6, O[2] + 0.4 }, object = "Water in the bottom of the boat", action = "Bail", strokes = 8, beat = 0.8, reach = 3, sound = "rustle" },
	{ id = "galhelm", group = "storm", after = "galbail", at = { O[1] - 3, O[2] }, object = "The steering oar", action = "Keep the bow into the waves", strokes = 6, beat = 1.2, reach = 3, sound = "groan" },
	-- episode 53
	{ id = "galoffer", group = "lad", at = { F[1] + 2, F[2] + 2 }, object = "Your mother's cloth, with the loaves and fishes", action = "Hold it out", hold = 1.2, reach = 3, sound = "rustle" },
	basket(1), serve(1), basket(2), serve(2), basket(3), serve(3),
	fragment(1), fragment(2), fragment(3), fragment(4), fragment(5), fragment(6),
	fragment(7), fragment(8), fragment(9), fragment(10), fragment(11), fragment(12),
	{ id = "galsheep", group = "lostsheep", at = { Land.MOUNT[1] - 8, Land.MOUNT[2] + 10 }, object = "Something white among the rocks", action = "Look", hold = 1.2, reach = 3, sound = "bleat", says = line("There it is, caught in the thorns. The shepherd lifts it onto his shoulders.") },
	{ id = "galsweep", group = "lostcoin", at = { J[1] + 5, J[2] + 1 }, object = "The dark floor, by lamplight", action = "Sweep carefully", strokes = 6, reach = 3, sound = "rustle", says = line("A glint in the dust. Found!") },
	-- episode 57: "an hundred and fifty and three" (JHN 21:11)
	{ id = "galcount", group = "count", at = { 1, 18 }, object = "The great fishes, drawn up on the shore", action = "Count them", strokes = 9, beat = 0.7, reach = 3, sound = "tap", says = line("You lose count twice and start again. However many there are, the net has not torn.") },
} :: { any }

local function boat(kit: any, mast: boolean)
	local y = Land.DECK
	kit.add("Block", { 8, 1.2, 2.4 }, { 0, y - 0.7, 0 }, "timberDark")
	for _, s in { -1, 1 } do
		kit.add("Block", { 8, 0.4, 0.16 }, { 0, y + 0.2, s * 1.25 }, "timberDark")
	end
	kit.ball({ 1.2, 1.2, 1.3 }, { 4.2, y - 0.3, 0 }, "timberDark")
	kit.ball({ 1.2, 1.2, 1.3 }, { -4.2, y - 0.3, 0 }, "timberDark")
	kit.rod({ -4.2, y + 0.8, 0.6 }, { -4.8, y - 1.2, 1 }, 0.08, "timber")
	if mast then
		kit.rod({ 0.6, y, 0 }, { 0.6, y + 5.4, 0 }, 0.1, "timberDark")
		kit.add("Block", { 0.08, 3, 3.4 }, { 0.7, y + 3.6, 0 }, "tent")
	end
end

Land.SETS = {
	coals = { at = { -2, 20 }, draw = function(kit: any) -- "a fire of coals there, and fish laid thereon, and bread" (JHN 21:9)
		Camp.hearth(kit, true)
		kit.ball({ 0.3, 0.06, 0.1 }, { 0.2, 0.42, 0 }, "silver")
		kit.add("Cylinder", { 0.06, 0.22, 0.22 }, { -0.5, 0.06, 0.6 }, "barley", { axis = { 0, 1, 0 } })
	end },
	catch = { at = Land.SIMON, draw = function(kit: any) -- "a great multitude of fishes" (LUK 5:6)
		for k = 0, 23 do
			kit.ball({ 0.5, 0.18, 0.2 }, { -3 + (k % 8) * 0.8, Land.DECK + 0.1 + (k // 8) * 0.15, -0.6 + (k % 3) * 0.5 }, if k % 2 == 0 then "silver" else "stoneDark")
		end
	end },
	lamp = { at = { J[1] + 3, J[2] + 2 }, draw = function(kit: any) -- "a candle ... on a candlestick" (MAT 5:15)
		kit.rod({ 0, 0, 0 }, { 0, 1.2, 0 }, 0.05, "brass")
		kit.ball({ 0.18, 0.22, 0.18 }, { 0, 1.32, 0 }, "flame")
	end },
	houses = { at = { Land.MOUNT[1] + 24, Land.MOUNT[2] + 14 }, draw = function(kit: any) -- the two houses (MAT 7:24-27), a short picture
		kit.add("Block", { 3, 2.2, 2.6 }, { -4, 1.1, 0 }, "stone", { collide = true })
		kit.add("Block", { 3.4, 0.3, 3 }, { -4, 2.3, 0 }, "timberDark")
		kit.add("Block", { 3, 1.4, 2.6 }, { 4, 0.3, 0 }, "clod")
		kit.add("Block", { 3.4, 0.3, 3 }, { 4.6, 1.2, 0.4 }, "timberDark")
	end },
	bread = { at = { F[1] + 2.6, F[2] + 1.4 }, draw = function(kit: any) -- "five barley loaves, and two small fishes" (JHN 6:9)
		kit.add("Block", { 0.8, 0.02, 0.8 }, { 0, 0.02, 0 }, "cloth")
		for k = 0, 4 do
			kit.add("Cylinder", { 0.06, 0.22, 0.22 }, { -0.3 + k * 0.15, 0.06, -0.15 + (k % 2) * 0.2 }, "barley", { axis = { 0, 1, 0 } })
		end
		kit.ball({ 0.3, 0.06, 0.1 }, { 0.1, 0.08, 0.25 }, "silver")
		kit.ball({ 0.28, 0.06, 0.1 }, { -0.15, 0.08, 0.28 }, "silver")
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	kit.start("Lake", ox + 44, oz, false, 0) -- the Sea of Galilee
	kit.add("Block", { 84, 0.6, 140 }, { 0, Land.WATER, 0 }, "water")
	kit.start("Quay", ox + Q[1], oz + Q[2], false, 0)
	kit.add("Block", { 8, Land.DECK - 0.1, 4 }, { 0, Land.DECK / 2 - 0.1, 0 }, "stoneDark")
	for i, b in { Land.SIMON, Land.ZEBEDEE, Land.OUT, Land.MASTER } do
		kit.start("Boat" .. i, ox + b[1], oz + b[2], false, 0)
		boat(kit, i ~= 2)
	end
	start("Jairus", J[1], J[2], 0.2) -- the ruler's house, with a courtyard on the east
	Houses.house(kit, 7, 6, 3, "stoneDark", 231)
	for _, s in { -1, 1 } do
		start("Courtyard", J[1] + 6, J[2] + s * 4, 0.2)
		kit.add("Block", { 5, 1.6, 0.6 }, { 0, 0.8, 0 }, "stoneDark", { collide = true })
	end
	for k = 0, 11 do -- Capernaum's basalt houses, close together along narrow lanes
		local x, z = -12 - (k % 4) * 7, -26 + (k // 4) * 9
		if math.abs(x - J[1]) > 5 or math.abs(z - J[2]) > 5 then
			start("Homes" .. k % 3, x, z, 0.2, k % 2 == 0)
			Houses.house(kit, 4.6, 4, 2.6, if k % 3 == 0 then "bark" else "stoneDark", 240 + k)
		end
	end
	for i = 0, 15 do -- flowers and bushes on the hillsides
		start(EdenPlants.SOFT, Land.MOUNT[1] - 16 + (i % 4) * 9, Land.MOUNT[2] - 14 + (i // 4) * 8)
		kit.ball({ 0.3, 0.2, 0.3 }, { 0, 0.15, 0 }, if i % 3 == 0 then "red" elseif i % 3 == 1 then "yellow" else "white")
	end
	for i = 0, 7 do
		start("Trees" .. i % 3, -50 + i * 4, 10 + (i % 2) * 6, 0.2)
		Camp.tamarisk(kit, 0.8, i + 140)
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-220, 0, 0, 150, 20, 5, { "grass", "rock" })
	kit.mountain(160, 0, 0, 150, 14, 6, { "rock", "grass" }) -- the hills across the lake

	start("Return", -10, 6)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -70, 0, 1, 140 }, { 84, 0, 1, 140 }, { 7, 66, 154, 1 }, { 7, -66, 154, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
