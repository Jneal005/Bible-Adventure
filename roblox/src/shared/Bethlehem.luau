--!strict
-- Beth-lehem-judah in the days of Ruth: a small hill town with a gate where the
-- elders sit (RUT 4:1-2), barley fields below it "in the beginning of barley
-- harvest" (RUT 1:22), and a threshing floor (RUT 3:2). The plan, the well and
-- Naomi's house are Creative reconstruction; terraces, gate, sickles and the
-- floor open to the evening wind are Historical context (period guide, Judges
-- and Ruth). Pure, in metres; +X is east (toward Moab), +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Bethlehem"
Land.ORIGIN = { 1300, 8500 }
Land.GROUND = 92
Land.BLOCKS = 14 -- the town's hill rises to about 14 m
Land.GATE = { -34, 0 } -- just outside the gate, where the elders sit
Land.WELL = { -24, 9 }
Land.HOME = { -27, -15 } -- Naomi's house, under the wall
Land.FIELD = { 22, 30 } -- the middle of Boaz's part of the field (RUT 2:3)
Land.FLOOR = { 34, -24 } -- the threshing floor, on a rise in the wind
Land.ROAD = 3 -- the road east, from Moab, runs along z = 3

Land.PLACES = {
	bethwell = { at = { -21, 12 }, face = { -24, 9 } },
	bethroad = { at = { -12, 4 }, face = { 30, 3 } },
	bethfield = { at = { 6, 22 }, face = { 22, 30 } },
	bethmeal = { at = { 9, 41 }, face = { 14, 40 } },
	bethfloor = { at = { 28, -18 }, face = { 34, -24 } },
	bethhome = { at = { -22, -11 }, face = { -27, -15 } },
	bethgate = { at = { -24, 4 }, face = { -34, 0 } },
	bethfar = { at = { 18, -6 }, face = { 34, -24 } },
	bethhill = { at = { 22, -10 }, face = { 32, -12 } }, -- the shepherds' hill
	bethstable = { at = { -10, -4 }, face = { -12, -10 } },
	bethhouse = { at = { -20, 15 }, face = { -20, 22 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local town = 9 * smooth((-x - 30) / 20) -- the town stands on its hill to the west
	local rough = 0.5 * math.sin(x * 0.09 + 0.6) * math.cos(z * 0.11)
	local floor = 2.2 * math.exp(-((x - Land.FLOOR[1]) ^ 2 + (z - Land.FLOOR[2]) ^ 2) / 160)
	local terraces = math.floor(math.max(0, 40 - z) / 9) * 0.5 * smooth((x + 6) / 8) -- steps down toward the field
	local edge = 4 * smooth((math.max(math.abs(x), math.abs(z)) - 66) / 22)
	return 1.5 + town + rough + floor + terraces * smooth((z + 30) / 20) + edge
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - Land.ROAD) < 1.8 and x > -32 then
		return "Ground"
	elseif (x - Land.FLOOR[1]) ^ 2 + (z - Land.FLOOR[2]) ^ 2 < 30 then
		return "Rock"
	elseif x > -4 and x < 52 and z > 14 and z < 50 then
		return "Ground" -- the field, between the rows
	end
	return if height > 9 then "Slate" elseif x < -30 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
-- Stalks dropped behind the reapers, along the rows.
Land.DROPS = { { 12, 24 }, { 17, 27.5 }, { 23, 25 }, { 28, 29 }, { 33, 26 } }
Land.SPOTS = {
	{ id = "bethdraw", group = "well", at = { -24, 10.6 }, object = "The well", action = "Draw water", hold = 1, reach = 3.2, sound = "rustle", says = line("The rope is wet and cold. The jar is heavier full than you remember.") },
	{ id = "bethshow", group = "glean", at = { 3.2, 18.4 }, object = "The corner of the field, left standing", action = "Show the stranger where to begin", hold = 0.8, reach = 3.4, sound = "rustle", says = line("Nobody reaps the corners. They are left for whoever has nothing. She nods, and kneels there, and begins.") },
	{ id = "bethglean1", group = "glean", at = Land.DROPS[1], object = "Stalks dropped behind the reapers", action = "Pick them up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "bethglean2", group = "glean", at = Land.DROPS[2], object = "Stalks dropped behind the reapers", action = "Pick them up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "bethglean3", group = "glean", at = Land.DROPS[3], object = "Stalks dropped behind the reapers", action = "Pick them up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "bethglean4", group = "glean", at = Land.DROPS[4], object = "Stalks dropped behind the reapers", action = "Pick them up", hold = 0.5, reach = 2.6, sound = "rustle" },
	{ id = "bethbowl", group = "meal", at = { 12.4, 40.6 }, object = "The bowl of vinegar, and the bread", action = "Dip a morsel, and pass the bowl along", hold = 0.8, reach = 3.4, sound = "tap", says = line("Sour and cold, and better than anything has tasted all day.") },
	{ id = "bethdrop", group = "handful", at = { 25.4, 31.4 }, object = "Your own armful of barley", action = "Let a handful fall where she will find it", hold = 0.7, reach = 3.4, sound = "rustle", says = line("You do not look at her when you do it. Nobody does.") },
	{ id = "bethbeat", group = "thresh", at = { 15.4, 36.4 }, object = "The heap of gleaned barley, and a stick", action = "Beat out the grain", hold = 0.4, strokes = 6, tires = true, reach = 3.2, sound = "tap" },
	{ id = "bethwinnow", group = "thresh", after = "bethbeat", at = { 16.6, 38 }, object = "The beaten barley", action = "Toss it up, so the wind takes the chaff", hold = 0.5, strokes = 4, reach = 3.2, sound = "rustle", says = line("The light stuff blows away. What falls back is grain, more than you would have guessed.") },
	{ id = "bethfloorwork", group = "floor", at = { 32.6, -22.4 }, object = "The barley on the threshing floor", action = "Toss it into the evening wind", hold = 0.5, strokes = 5, tires = true, reach = 3.6, sound = "rustle" },
	{ id = "bethwitness", group = "witness", at = { -30, 1 }, object = "All the people in the gate, answering", action = "Say it with them", hold = 1, reach = 40, sound = "shout" },
	{ id = "bethfill", group = "cup", at = { -24, 10.6 }, object = "The well", action = "Fill a cup", hold = 0.8, reach = 3.2, sound = "rustle", gives = "water" },
	{ id = "bethnaomi", group = "cup", takes = "water", at = { -25.6, -12.4 }, object = "Naomi, in the sun, with the baby", action = "Give her the water", hold = 0.8, reach = 3.2, sound = "tap", says = line("She drinks, and then she turns the baby so that you can see his face. He is asleep, and frowning.") },
	-- episode 50: shepherds of Bethlehem
	{ id = "bethwater", group = "flock", at = { -22, 7.4 }, object = "The well", action = "Fill the skin for the flock", hold = 0.8, reach = 3.2, sound = "rustle", gives = "water" },
	{ id = "bethtrough", group = "flock", takes = "water", at = { -16, 12 }, object = "The trough", action = "Pour it in for the sheep", hold = 0.8, reach = 3, sound = "rustle", says = line("Families with bundles keep coming up the road. Every house in town will be full tonight.") },
	{ id = "bethcount", group = "watch", at = { 28, -9 }, object = "The sheep going into the fold", action = "Count them in, one by one", strokes = 6, beat = 0.8, reach = 3, sound = "bleat" },
	{ id = "bethjackal", group = "watch", after = "bethcount", at = { 40, -6 }, object = "A jackal at the edge of the firelight", action = "Shout and whirl the sling to chase it off", hold = 1.2, reach = 4, sound = "shout", says = line("It slinks away into the dark. Nothing is hurt.") },
	{ id = "bethfire", group = "watch", after = "bethjackal", at = { 26, -15 }, object = "The fire", action = "Feed it and keep it going", strokes = 4, beat = 1.4, reach = 3, sound = "rustle" },
	{ id = "bethlane1", group = "search", at = { -24, -22.4 }, object = "A courtyard full of sleepers", action = "Look in quietly", hold = 0.8, reach = 3, sound = "breath", says = line("Travellers asleep on every mat. No baby here.") },
	{ id = "bethlane2", group = "search", after = "bethlane1", at = { -20, 18.6 }, object = "A lamp in a window", action = "Look in", hold = 0.8, reach = 3, sound = "breath", says = line("An old man mending a sandal. He shakes his head.") },
	{ id = "bethlane3", group = "search", after = "bethlane2", at = { -10, -7 }, object = "Light in the room under a house, where the animals are kept", action = "Look in", hold = 1, reach = 3, sound = "breath" },
	{ id = "bethtell1", group = "tell", at = { -24, 12.4 }, object = "A woman at the well, up early", action = "Tell her what you saw", hold = 1, reach = 3, sound = "breath", says = line("She stares at you, and puts her hand to her mouth.") },
	{ id = "bethtell2", group = "tell", at = { -30, 4 }, object = "The old men by the gate", action = "Tell them", hold = 1, reach = 3, sound = "breath", says = line("They look at one another. One of them starts to laugh, then stops.") },
	{ id = "bethtell3", group = "tell", at = { -16, -27 }, object = "A family waking in a courtyard", action = "Tell them", hold = 1, reach = 3, sound = "breath", says = line("Even the children sit up and listen.") },
} :: { any }

-- Barley rows: standing, cut short, and the same field later at wheat harvest
-- (RUT 2:23).
local function rows(kit: any, color: string, tall: number, every: number)
	for row = 0, 6 do
		for k = 0, 9 do
			if (row * 10 + k) % every == 0 then
				local x, z = -12 + k * 3, -6 + row * 2.2
				kit.rod({ x, 0, z }, { x + 0.05, tall, z + 0.04 }, 0.03, "straw", true)
				kit.ball({ 0.16, 0.34, 0.16 }, { x + 0.05, tall + 0.12, z + 0.04 }, color)
				kit.rod({ x + 0.4, 0, z + 0.3 }, { x + 0.44, tall * 0.9, z + 0.32 }, 0.03, "straw", true)
				kit.ball({ 0.15, 0.3, 0.15 }, { x + 0.44, tall * 0.9 + 0.1, z + 0.32 }, color)
			end
		end
	end
end
Land.SETS = {
	fold = { at = { 32, -12 }, draw = function(kit: any) -- a stone sheepfold on the hill east of the town
		Camp.fold(kit, 4)
	end },
	fire = { at = { 26, -17 }, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
	stable = { at = { -12, -10 }, draw = function(kit: any) -- "laid him in a manger" (LUK 2:7): a stone trough in the room where the animals are kept
		kit.add("Block", { 6, 2.6, 0.4 }, { 0, 1.3, -2.6 }, "stone", { collide = true })
		kit.add("Block", { 0.4, 2.6, 5 }, { -3, 1.3, 0 }, "stone", { collide = true })
		kit.add("Block", { 6.4, 0.3, 5.6 }, { 0, 2.75, -0.4 }, "timberDark")
		kit.add("Block", { 1.4, 0.6, 0.7 }, { 0.4, 0.3, -1.4 }, "stone")
		kit.add("Block", { 1.1, 0.12, 0.5 }, { 0.4, 0.62, -1.4 }, "straw")
		kit.ball({ 0.42, 0.22, 0.24 }, { 0.4, 0.74, -1.4 }, "woolLight") -- "wrapped in swaddling clothes"
		kit.ball({ 0.12, 0.16, 0.12 }, { -2.2, 2.2, -2.3 }, "flame") -- a lamp on a ledge
	end },
	host = { at = { 30, -12 }, draw = function(kit: any) -- the heavenly host (LUK 2:13): lights filling the sky, no faces
		for k = 0, 39 do
			local a = k * 2.399
			local r = 4 + (k % 10) * 3
			kit.ball({ 1, 1.6, 1 }, { math.cos(a) * r, 18 + (k % 7) * 2.4, math.sin(a) * r }, "glory")
		end
	end },
	star = { at = { -20, 22 }, draw = function(kit: any) -- "the star, which they saw in the east, went before them" (MAT 2:9)
		kit.ball({ 1.4, 1.4, 1.4 }, { 0, 40, 0 }, "glory")
	end },
	gifts = { at = { -20, 19 }, draw = function(kit: any) -- "gold, and frankincense, and myrrh" (MAT 2:11)
		kit.add("Block", { 0.5, 0.36, 0.36 }, { -0.8, 0.18, 0 }, "gold")
		kit.add("Cylinder", { 0.5, 0.3, 0.3 }, { 0, 0.25, 0 }, "plaster", { axis = { 0, 1, 0 } })
		kit.add("Cylinder", { 0.44, 0.26, 0.26 }, { 0.7, 0.22, 0 }, "brass", { axis = { 0, 1, 0 } })
	end },
	barley = { at = Land.FIELD, draw = function(kit: any)
		rows(kit, "barley", 0.95, 1)
	end },
	wheat = { at = Land.FIELD, draw = function(kit: any)
		rows(kit, "straw", 1.1, 1)
	end },
	heap = { at = Land.FLOOR, draw = function(kit: any) -- "the heap of corn" (RUT 3:7)
		kit.ball({ 2.4, 1.1, 2 }, { 1.6, 0.3, 1.4 }, "barley")
		kit.ball({ 1.6, 0.8, 1.4 }, { 2.2, 0.6, 1.8 }, "straw")
	end },
	shoe = { at = { -32.4, 0.6 }, draw = function(kit: any) -- RUT 4:8
		kit.ball({ 0.16, 0.08, 0.34 }, { 0, 0.9, 0.2 }, "bark")
		kit.ball({ 0.14, 0.05, 0.3 }, { 0, 0.94, 0.18 }, "barkDark")
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Town", -38, 0) -- the wall runs north and south; the gate faces east
	Camp.town(kit, 46, 6, 31)
	for k = 0, 4 do -- the elders' seats outside the gate
		start("Seats", -33.4 + (k % 2) * 0.4, -5 + k * 2.5)
		kit.ball({ 1.4, 0.5, 0.8 }, { 0, 0.2, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	start("Home", Land.HOME[1] - 2.4, Land.HOME[2] - 2.6)
	Houses.house(kit, 4.6, 3.8, 2.6, "doorBlue", 7)
	start("Bench", Land.HOME[1] + 0.6, Land.HOME[2] + 1.6)
	kit.ball({ 1.6, 0.45, 0.6 }, { 0, 0.2, 0 }, "stone")
	for i, at in { { -24, -26 }, { -20, 22 }, { -16, -30 } } do
		start("House" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4 + i * 0.4, 3.6, 2.6, if i == 2 then "red" else "bark", i * 3)
	end
	start("Floor", Land.FLOOR[1], Land.FLOOR[2]) -- flat rock, swept
	kit.ball({ 9, 0.3, 8 }, { 0, 0.05, 0 }, "stone")
	for k = 0, 2 do
		kit.rod({ -2 + k, 0.1, 3.2 }, { -1.4 + k, 1.6, 3.6 }, 0.03, "wood", true) -- winnowing forks laid by
	end
	-- Terraces of barley below the town, with walls of field stones.
	for row = 0, 5 do
		local z = 14 + row * 6.5
		for k = 0, 19 do
			local x = -2 + k * 2.8
			start("Terrace" .. row % 3, x, z, 0.3)
			kit.ball({ 3, 0.6, 0.9 }, { 0, 0.15, 0 }, if (k + row) % 3 == 0 then "stoneDark" else "stone")
		end
	end
	for i = 0, 59 do -- standing grain beyond Boaz's part
		local x, z = -4 + (i * 37) % 56, 16 + (i * 23) % 34
		if math.abs(x - Land.FIELD[1]) > 14 or math.abs(z - Land.FIELD[2]) > 9 then
			start(EdenPlants.SOFT, x, z)
			for j = 0, 3 do
				kit.rod({ j * 0.4 - 0.6, 0, 0 }, { j * 0.42 - 0.56, 0.9, 0.05 }, 0.022, "straw", true)
				kit.ball({ 0.12, 0.3, 0.12 }, { j * 0.42 - 0.56, 1.02, 0.06 }, if i % 4 == 0 then "barleyGreen" else "barley")
			end
		end
	end
	for k = 0, 5 do -- sheaves already bound
		start("Sheaves", 8 + k * 2.6, 34 + (k % 2) * 1.6)
		for j = 0, 4 do
			local a = j * 1.26
			kit.rod({ math.cos(a) * 0.3, 0, math.sin(a) * 0.3 }, { math.cos(a) * 0.08, 0.9, math.sin(a) * 0.08 }, 0.09, "straw")
		end
		kit.ball({ 0.5, 0.36, 0.5 }, { 0, 1, 0 }, "barley")
	end
	start("Shade", 12, 42) -- where they eat at midday
	Camp.greatTree(kit, 1.4, 12)
	for i = 0, 27 do
		local x = -60 + (i * 41) % 124
		local z = (if i % 2 == 0 then -1 else 1) * (40 + 12 * math.abs(kit.uneven(i)))
		if x > -28 and not (z > 10 and x < 54) then
			start("Trees" .. i % 4, x, z, 0.1)
			EdenPlants.draw[({ "olive", "olive", "fig", "almond" })[i % 4 + 1]](kit, 1 + 0.2 * kit.uneven(i), i)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(220, 0, -40, 120, 30, 3, { "rock", "grass" }) -- toward Moab
	kit.mountain(-30, 0, -200, 130, 26, 8, { "grass", "rock" })
	kit.mountain(-40, 0, 200, 130, 22, 11, { "grass", "rock" })

	start("Return", 44, 6)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 170 }, { 84, 0, 1, 170 }, { 0, 70, 170, 1 }, { 0, -70, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
