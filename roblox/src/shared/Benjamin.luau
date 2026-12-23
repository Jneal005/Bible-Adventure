--!strict
-- The hill country of Benjamin and mount Ephraim in Saul's time, drawn close
-- together so one walk can cover 1SA 8-15: Kish's farm at Gibeah with its stone
-- pens (9:1-3), the trail through the hills (9:4), a city on a hill with a well
-- below its gate and a high place above it (9:11-14, 9:19), Rachel's sepulchre by
-- the road (10:2), the hill where the prophets come down (10:5, 10), Mizpeh with
-- its baggage (10:17, 22), and the camp at Gilgal (13:4, 15:12). The distances
-- are shortened: Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Benjamin"
Land.ORIGIN = { 3700, 9300 }
Land.GROUND = 100
Land.BLOCKS = 14
Land.FARM = { -52, 42 }
Land.CITY = { -34, -40 }
Land.WELL = { -22, -26 }
Land.HIGH = { -50, -58 } -- the high place, above the city
Land.TOMB = { -4, -8 } -- "Rachel's sepulchre in the border of Benjamin" (10:2)
Land.HILL = { 22, 8 } -- "the hill of God" (10:5)
Land.MIZPEH = { 26, 44 }
Land.BAGGAGE = { 40, 52 } -- "among the stuff" (10:22)
Land.GILGAL = { 58, -34 }
Land.FIELD = { -62, 8 } -- the field by the stone Ezel, west of the farm (1SA 20:19, 35)
-- Kish's asses went this way (9:4): prints, then nothing.
Land.TRAIL = { { -44, 30 }, { -30, 18 }, { -36, 2 }, { -20, -8 } }

Land.PLACES = {
	benfarm = { at = { -44, 36 }, face = Land.FARM },
	bencity = { at = { -26, -30 }, face = Land.CITY },
	benwell = { at = { -16, -20 }, face = Land.WELL },
	benhigh = { at = { -42, -50 }, face = Land.HIGH },
	benroad = { at = { 6, -4 }, face = Land.TOMB },
	benhill = { at = { 12, 2 }, face = Land.HILL },
	benmizpeh = { at = { 18, 34 }, face = Land.MIZPEH },
	bengilgal = { at = { 46, -24 }, face = Land.GILGAL },
	benramah = { at = { -24, -36 }, face = { -32, -44 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function bump(x: number, z: number, at: { number }, r: number, h: number): number
	return h * (1 - smooth(math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / r))
end
function Land.height(x: number, z: number): number
	local city = bump(x, z, { -40, -48 }, 34, 9)
	local hill = bump(x, z, Land.HILL, 22, 5)
	local mizpeh = bump(x, z, Land.MIZPEH, 26, 4)
	local farm = bump(x, z, Land.FARM, 30, 3)
	local valley = -1.2 * smooth((x - 40) / 20) -- down toward Gilgal and the Jordan
	local rough = 0.5 * math.sin(x * 0.11) * math.cos(z * 0.09)
	return math.clamp(2 + city + hill + mizpeh + farm + valley + rough, 0.6, 15)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - (-6 + x * 0.1)) < 1.4 and x > -20 and x < 50 then
		return "Ground" -- the road
	end
	return if height > 9 then "Slate" elseif x > 44 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "benprint1", group = "track", at = Land.TRAIL[1], object = "Hoof prints in the dust", action = "Look closely", hold = 0.8, reach = 3, sound = "rustle", says = line("Asses, three or four, going north-west. Not long ago.") },
	{ id = "benprint2", group = "track", at = Land.TRAIL[2], after = "benprint1", object = "Droppings by the path", action = "Look closely", hold = 0.8, reach = 3, sound = "rustle", says = line("Old. Dry. Maybe yesterday.") },
	{ id = "benprint3", group = "track", at = Land.TRAIL[3], after = "benprint2", object = "A broken branch", action = "Look closely", hold = 0.8, reach = 3, sound = "rustle", says = line("Something pushed through here. Or something else did.") },
	{ id = "benprint4", group = "track", at = Land.TRAIL[4], after = "benprint3", object = "Hard rock", action = "Look for prints", hold = 1, reach = 3, sound = "rustle", says = line("Nothing. The trail is gone.") },
	{ id = "benanswer", group = "answer", at = { -18, -14 }, object = "Saul, ready to turn back", action = "Answer him", hold = 0.6, reach = 4, sound = "breath" },
	{ id = "bensilver", group = "silver", at = { -17, -15 }, object = "Your pouch", action = "Feel inside it", hold = 0.6, reach = 4, sound = "tap", says = line("A small weighed lump of silver, not a coin. You had forgotten it.") },
	{ id = "benseat", group = "feast", at = { Land.HIGH[1] + 3, Land.HIGH[2] + 1 }, object = "The place at the head of the room", action = "Sit down beside Saul", hold = 1, reach = 3, sound = "rustle", says = line("Thirty guests, and you are given the chief place. Nobody explains why.") },
	{ id = "benheap1", group = "search", at = { Land.BAGGAGE[1] - 4, Land.BAGGAGE[2] }, object = "A heap of baggage", action = "Search it", hold = 0.8, reach = 3, sound = "rustle", says = line("Saddles and water skins. Nobody.") },
	{ id = "benheap2", group = "search", at = { Land.BAGGAGE[1] + 3, Land.BAGGAGE[2] - 3 }, object = "Sacks and bundles", action = "Search them", hold = 0.8, reach = 3, sound = "rustle", says = line("Grain. Blankets. Nobody.") },
	{ id = "benheap3", group = "search", at = { Land.BAGGAGE[1] + 2, Land.BAGGAGE[2] + 4 }, object = "The biggest heap", action = "Search it", hold = 1, reach = 3, sound = "rustle", says = line("A foot, under the blankets. A very large foot.") },
	{ id = "benharp", group = "harp", at = { Land.FARM[1] + 3, Land.FARM[2] - 6 }, object = "The harp", action = "Play", strokes = 10, beat = 1.2, reach = 30, sound = "tap" },
	{ id = "benarrow1", group = "arrows", at = { Land.FIELD[1] + 6, Land.FIELD[2] }, object = "An arrow in the grass", action = "Pick it up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "benarrow2", group = "arrows", at = { Land.FIELD[1] + 14, Land.FIELD[2] + 3 }, object = "Another, further off", action = "Pick it up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "benarrow3", group = "arrows", at = { Land.FIELD[1] + 22, Land.FIELD[2] - 1 }, object = "The last arrow, far out", action = "Pick it up", hold = 0.5, reach = 2.6, sound = "rustle", says = line("Far beyond you. Why so far? You run back with it anyway.") },
	{ id = "bencount", group = "count", at = { Land.GILGAL[1] - 6, Land.GILGAL[2] + 6 }, object = "The tents", action = "Count the empty ones", hold = 1.2, reach = 4, sound = "breath", says = line("Fewer every morning. You stop counting the empty ones and count the full ones instead.") },
	-- episode 59: "they that were scattered abroad went every where preaching the word" (ACT 8:4)
	{ id = "benword1", group = "word", at = { -15, -22 }, object = "Women at the well", action = "Tell them the news", hold = 1.2, reach = 3, sound = "breath", says = line("They had heard there was trouble in Jerusalem. Not this.") },
	{ id = "benword2", group = "word", after = "benword1", at = { 20, 40 }, object = "An old man at the gate", action = "Tell him the news", hold = 1.2, reach = 3, sound = "breath", says = line("He asks you to say it again, slowly, so he can tell his sons.") },
	{ id = "benword3", group = "word", after = "benword2", at = { 50, -30 }, object = "Shepherds by their fire", action = "Tell them the news", hold = 1.2, reach = 3, sound = "breath", says = line("They make room for you at the fire and ask for the whole story.") },
	-- episode 64: the roads of Asia, and the scrolls on the way home
	{ id = "bencase", group = "road", at = { 9, -1 }, object = "The leather case of letters", action = "Wrap it against the weather", hold = 1, reach = 3, sound = "rustle" },
	{ id = "benfill", group = "road", at = { -18, -29 }, object = "A well by the road", action = "Draw water for the three of you", hold = 1, reach = 3, sound = "rustle" },
	{ id = "beninn", group = "road", after = "benfill", at = { 22, 38 }, object = "An inn by the road", action = "Lodge here for the night", hold = 2, reach = 3, sound = "shut", says = line("Bread, a lamp, a corner by the wall. The letter case under your head.") },
	{ id = "benscroll1", group = "scrolls", at = { Land.HIGH[1] + 6, Land.HIGH[2] + 6 }, object = "A hilltop under the stars", action = "Stop and look up", hold = 1.4, reach = 3, sound = "breath" },
	{ id = "benscroll2", group = "scrolls", after = "benscroll1", at = { Land.FARM[1] + 6, Land.FARM[2] - 4 }, object = "A family at their meal", action = "Sit down with them", hold = 1.4, reach = 3, sound = "rustle" },
	{ id = "benscroll3", group = "scrolls", after = "benscroll2", at = { 24, 40 }, object = "A quiet inn", action = "Rest a while", hold = 1.4, reach = 3, sound = "breath" },
	{ id = "benscroll4", group = "scrolls", after = "benscroll3", at = { Land.CITY[1] + 8, Land.CITY[2] + 8 }, object = "A crowded market", action = "Push through it", hold = 1.4, reach = 3, sound = "rustle" },
} :: { any }

local function tents(kit: any, count: number, seed: number)
	for k = 0, count - 1 do
		local x, z = (k % 5) * 6 - 12, (k // 5) * 6 - 6
		local y = Land.height(Land.GILGAL[1] + x, Land.GILGAL[2] + z) - Land.height(Land.GILGAL[1], Land.GILGAL[2])
		kit.add("Block", { 4, 0.2, 3 }, { x, y + 1.5, z }, if (k + seed) % 3 == 0 then "pitch" else "tent")
		for _, c in { { -1.8, -1.3 }, { 1.8, -1.3 }, { -1.8, 1.3 }, { 1.8, 1.3 } } do
			kit.rod({ x + c[1], y, z + c[2] }, { x + c[1], y + 1.5, z + c[2] }, 0.05, "timberDark")
		end
	end
end
Land.SETS = {
	full = { at = Land.GILGAL, draw = function(kit: any) -- the people at Gilgal (13:4)
		tents(kit, 15, 0)
	end },
	few = { at = Land.GILGAL, draw = function(kit: any) -- "the people were scattered" (13:8, 11)
		tents(kit, 4, 1)
	end },
	smoke = { at = { Land.GILGAL[1] - 8, Land.GILGAL[2] }, draw = function(kit: any) -- 13:9, from far off
		for k = 0, 4 do
			kit.ball({ 1.4 + k * 0.5, 1.2, 1.4 + k * 0.5 }, { 0.3 * k, 1.6 + k * 1.5, 0.2 * k }, "smoke")
		end
	end },
	ezel = { at = { -64, 4 }, draw = function(kit: any) -- "the stone Ezel" (20:19)
		kit.ball({ 3, 2.2, 2.4 }, { 0, 0.9, 0 }, "rock")
		kit.ball({ 1.6, 1.2, 1.4 }, { 1.6, 0.5, 0.8 }, "stoneDark")
	end },
	signs = { at = Land.TOMB, draw = function(kit: any) -- what the three men carry (10:3)
		kit.ball({ 0.6, 0.3, 0.6 }, { 12, 0.15, 3 }, "barkDark")
		kit.ball({ 0.4, 0.5, 0.4 }, { 13, 0.25, 3.4 }, "redPale")
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Farmhouse", Land.FARM[1], Land.FARM[2], 0.2)
	Houses.house(kit, 5, 4, 2.8, "bark", 4)
	for k = 0, 1 do -- the stone pens
		start("Pen" .. k, Land.FARM[1] + 8 + k * 7, Land.FARM[2] - 2)
		Camp.fold(kit, 2.8)
	end
	start("City", Land.CITY[1], Land.CITY[2])
	Camp.town(kit, 26, 4.6, 51)
	for i, at in { { -40, -36 }, { -38, -46 }, { -44, -40 } } do
		start("CityHouse" .. i, at[1], at[2], 0.2, i == 2)
		Houses.house(kit, 4.4, 3.8, 2.8, "doorBlue", i * 23)
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	start("HighPlace", Land.HIGH[1], Land.HIGH[2]) -- an open place with an altar, and a hall for the feast (9:22)
	Camp.altar(kit, 3, 7)
	start("Parlour", Land.HIGH[1] + 4, Land.HIGH[2] - 5.5, 0.2) -- the feast is laid out in front of it
	Houses.house(kit, 7, 5, 3, "timber", 61)
	start("Tomb", Land.TOMB[1], Land.TOMB[2]) -- a heap of stones over a pillar
	kit.add("Block", { 0.7, 2.2, 0.7 }, { 0, 1.1, 0 }, "stone")
	for k = 0, 9 do
		local a = k * 0.63
		kit.ball({ 0.9, 0.6, 0.8 }, { math.cos(a) * 1.3, 0.25, math.sin(a) * 1.3 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	start("Oak", Land.TOMB[1] + 14, Land.TOMB[2] + 4) -- "the plain of Tabor" (10:3)
	Camp.greatTree(kit, 1.1, 15)
	start("Mizpeh", Land.MIZPEH[1], Land.MIZPEH[2])
	Camp.altar(kit, 3, 33)
	for k = 0, 5 do -- the baggage
		start("Baggage" .. k % 3, Land.BAGGAGE[1] + (k % 3) * 3 - 3, Land.BAGGAGE[2] + (k // 3) * 4 - 2)
		Camp.sack(kit, 0, 0, if k % 2 == 0 then "woolTan" else "woolDark")
		Camp.sack(kit, 0.7, 0.3, "cloth")
		Camp.roll(kit, -0.6, 0.4)
	end
	for i = 0, 40 do -- olives and terebinths
		local x, z = -70 + (i * 41) % 140, -70 + (i * 29) % 140
		local clear = (x - Land.GILGAL[1]) ^ 2 + (z - Land.GILGAL[2]) ^ 2 > 400 and (x - Land.BAGGAGE[1]) ^ 2 + (z - Land.BAGGAGE[2]) ^ 2 > 120
		if clear and (x - Land.CITY[1]) ^ 2 + (z - Land.CITY[2]) ^ 2 > 500 then
			start("Trees" .. i % 3, x, z, 0.1)
			EdenPlants.draw[({ "olive", "fig", "almond", "olive" })[i % 4 + 1]](kit, 0.9 + 0.2 * kit.uneven(i), i)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-230, 0, 0, 140, 28, 4, { "grass", "rock" })
	kit.mountain(230, 0, -40, 140, 22, 9, { "rock", "grass" })
	kit.mountain(0, 0, 230, 160, 20, 14, { "grass", "rock" })

	start("Return", -40, 34)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -80, 0, 1, 170 }, { 80, 0, 1, 170 }, { 0, 76, 170, 1 }, { 0, -80, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
