--!strict
-- A Roman-era city of the eastern provinces, drawn once and used for several
-- cities in Acts: Damascus with "the street which is called Straight" (ACT 9:11),
-- a long colonnaded street running east to west, the house of Judas on it and a
-- house "by the wall" (ACT 9:25; 2CO 11:33 "through a window"); and, by the sea
-- on its south side, a harbour town for Caesarea and Joppa, with the house of
-- Cornelius round its courtyard (ACT 10) and Simon the tanner's house "by the sea
-- side" (ACT 10:6) with its flat roof and outside stair. Colonnades, flat roofs
-- and city gates follow the period guide; using one city for several, and the
-- layout, are Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Colony"
Land.ORIGIN = { 2100, 12500 }
Land.GROUND = 125
Land.BLOCKS = 10
Land.WATER = 1.2
Land.STREET = 0 -- the street called Straight runs along z = 0
Land.JUDAS = { 12, -12 } -- the house of Judas; its door opens south onto the street
Land.ANANIAS = { -30, -12 }
Land.WALL = -58 -- the west wall of the city
Land.WINDOW = { -55, -24 } -- the house built on the wall
Land.GATE = { 56, 0 } -- the east gate
Land.CORNELIUS = { 34, -22 } -- a centurion's house, round its courtyard
Land.TANNER = { -24, 25 } -- by the sea side
Land.QUAY = { 4, 34 }

Land.PLACES = {
	colgate = { at = { 50, 2 }, face = { 0, 0 } },
	colroad = { at = { 62, 0 }, face = Land.GATE },
	coljudas = { at = { 12, -3 }, face = Land.JUDAS },
	colananias = { at = { -30, -3 }, face = Land.ANANIAS },
	colwall = { at = { -46, -20 }, face = Land.WINDOW },
	coloutside = { at = { -64, -16 }, face = { -58, -24 } },
	colprison = { at = { -6, -38 }, face = { -6, -44 } },
	colathens = { at = { -34, 1 }, face = { -34, 8 } },
	collydia = { at = { 16, 6 }, face = { 16, 13 } },
	coltanner = { at = { -14, 22 }, face = Land.TANNER },
	colroof = { at = { -24, 18 }, face = { -24, 25 } },
	colcornelius = { at = { 34, -6 }, face = Land.CORNELIUS },
	colquay = { at = { 4, 28 }, face = { 4, 44 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local shore = 1.4 * smooth((z - 31) / 4) -- the beach falling into the sea
	local rough = 0.12 * math.sin(x * 0.17) * math.cos(z * 0.19)
	return math.clamp(2 - shore + rough * (1 - smooth((z - 30) / 3)), 0.6, 3)
end
function Land.kind(x: number, z: number, height: number): string
	if z > 32 then
		return if math.abs(x - Land.QUAY[1]) < 3 and z < 40 then "Cobblestone" else "Sand"
	elseif math.abs(z - Land.STREET) < 2.6 and x > Land.WALL and x < Land.GATE[1] + 4 then
		return "Cobblestone"
	end
	return "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local J, C, T = Land.JUDAS, Land.CORNELIUS, Land.TANNER
Land.SPOTS = {
	-- episode 60
	{ id = "colwater", group = "fast", at = { J[1] + 5, J[2] + 5 }, object = "The jar by the door", action = "Draw a cup of water", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "colroom", group = "fast", takes = "water", at = { J[1] - 2, J[2] + 5.2 }, object = "Saul's door", action = "Set the water inside", hold = 0.8, reach = 3, sound = "tap", says = line("Yesterday's cup is still there, full. He has not moved from where he sits.") },
	{ id = "colbread", group = "fast", after = "colroom", at = { J[1] + 2, J[2] + 5.2 }, object = "A little bread", action = "Leave it by him", hold = 0.8, reach = 3, sound = "rustle", says = line("He thanks you. He does not eat. He is praying.") },
	{ id = "colknock", group = "knock", at = { J[1] + 0.6, J[2] + 5.4 }, object = "Someone knocking at the street door", action = "Open it", hold = 0.6, reach = 3, sound = "shut" },
	{ id = "colrope", group = "basket", at = { -36, -6 }, object = "A great rope basket in a doorway", action = "Take one side of it", hold = 1, reach = 3, sound = "rustle", gives = "bags" },
	{ id = "colup", group = "basket", takes = "bags", at = { Land.WINDOW[1] + 6, Land.WINDOW[2] + 4 }, object = "The house on the wall", action = "Carry it up to the window", hold = 1.2, reach = 3, sound = "groan" },
	{ id = "collower", group = "lower", at = { Land.WINDOW[1] + 6, Land.WINDOW[2] }, object = "The rope", action = "Let it out, hand over hand", strokes = 8, beat = 1.1, reach = 3, sound = "groan", says = line("The rope goes slack. He is down. Somewhere below, footsteps, going away into the dark.") },
	-- episode 61
	{ id = "colalms", group = "household", at = { C[1] - 4, C[2] + 6 }, object = "Bread for the poor at the gate", action = "Take a basket", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "colpoor", group = "household", takes = "bread", at = { C[1] + 10, C[2] + 12 }, object = "The poor at the gate", action = "Give out the bread", hold = 1, reach = 3, sound = "rustle", says = line("He gives much alms to the people, every day, and the household with him.") },
	{ id = "colmats", group = "household", after = "colpoor", at = { C[1], C[2] + 5 }, object = "The courtyard", action = "Set it ready for the hour of prayer", strokes = 4, reach = 3, sound = "rustle" },
	{ id = "colknock2", group = "gate", at = { T[1] + 7, T[2] - 4 }, object = "The gate of the tanner's house", action = "Knock and call out", strokes = 3, beat = 1, reach = 3, sound = "tap" },
	-- episode 62: Philippi
	{ id = "colforum", group = "errands", at = { -21, 5.6 }, object = "An oil seller in the forum", action = "Buy oil for the jail lamps", hold = 0.8, reach = 3, sound = "tap", gives = "oil" },
	{ id = "coljailoil", group = "errands", takes = "oil", at = { 0, -34 }, object = "The jail's lamp store", action = "Fill the lamps", hold = 1, reach = 3, sound = "rustle" },
	{ id = "collamp", group = "round", at = { 2, -36 }, object = "The jailer's lamp", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "torch" },
	{ id = "colround", group = "round", takes = "torch", at = { -12, -40 }, object = "The cell doors", action = "Hold up the lamp while he checks them", hold = 1.4, reach = 3, sound = "shut", says = line("From the inner prison, at midnight: singing.") },
	{ id = "collight", group = "light", at = { 8, -34 }, object = "A lamp in the house", action = "Run and fetch it", hold = 0.5, reach = 3, sound = "rustle", gives = "torch" },
	{ id = "colbring", group = "light", takes = "torch", at = { -3, -38 }, object = "The keeper of the prison", action = "Bring him the light", hold = 0.6, reach = 3, sound = "breath" },
	{ id = "colwater3", group = "care", at = { 6, -38 }, object = "The water jar", action = "Fill a basin", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "colwash3", group = "care", takes = "water", at = { -9, -36 }, object = "Paul and Silas", action = "Wash them", hold = 1.4, reach = 3, sound = "rustle" },
	{ id = "coltable", group = "care", after = "colwash3", at = { 10, -32 }, object = "The table in the house", action = "Set food on it", hold = 1, reach = 3, sound = "tap", says = line("At this hour of the night, the whole house is up, and glad.") },
	-- episode 64: Philemon's house at Colossae
	{ id = "colletter", group = "letter", at = { 36, -14.6 }, object = "Philemon, in his courtyard", action = "Hand him the small letter", hold = 1, reach = 3, sound = "rustle" },
	{ id = "colchurch1", group = "church", at = { 31, -15 }, object = "The lamps", action = "Light them", strokes = 3, beat = 1.2, reach = 3, sound = "breath" },
	{ id = "colchurch2", group = "church", after = "colchurch1", at = { 37, -15.4 }, object = "The benches", action = "Set them out", strokes = 4, reach = 3, sound = "tap" },
	{ id = "colchurch3", group = "church", after = "colchurch2", at = { 34, -14 }, object = "The bread and water", action = "Set them ready", hold = 1, reach = 3, sound = "rustle" },
	{ id = "colcopy", group = "copy", at = { 30, -8 }, object = "A scribe's table", action = "Copy the letter, line by line", strokes = 8, beat = 1.4, reach = 3, sound = "rustle", says = line("Line by line, checked against the first. A copy for Laodicea.") },
	-- episode 65: the seven churches
	{ id = "colknock3", group = "door", at = { J[1] - 2.6, J[2] + 5.2 }, object = "A closed door", action = "Knock", strokes = 3, beat = 1, reach = 3, sound = "tap", says = line("Footsteps inside. The bar lifts, and the door opens.") },
}

Land.SETS = {
	sheet = { at = { T[1], T[2] }, draw = function(kit: any) -- "a great sheet knit at the four corners" (ACT 10:11), above the roof
		kit.add("Block", { 4, 0.08, 4 }, { 0, 7, 0 }, "linen")
		for _, c in { { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } } do
			kit.rod({ c[1], 7, c[2] }, { c[1] * 0.2, 12, c[2] * 0.2 }, 0.03, "linen")
		end
		for k = 0, 8 do
			kit.ball({ 0.4, 0.3, 0.6 }, { -1.4 + (k % 3) * 1.4, 7.25, -1.4 + (k // 3) * 1.4 }, if k % 3 == 0 then "woolDark" elseif k % 3 == 1 then "woolTan" else "white")
		end
	end },
	watchers = { at = Land.GATE, draw = function(kit: any) -- "they watched the gates day and night" (ACT 9:24)
		for k = -1, 1, 2 do
			kit.rod({ -2, 0, k * 3 }, { -2, 2, k * 3 }, 0.05, "timberDark")
			kit.ball({ 0.24, 0.36, 0.24 }, { -2, 2.2, k * 3 }, "flame")
		end
	end },
	basket = { at = { Land.WALL - 2, Land.WINDOW[2] }, draw = function(kit: any) -- let down by the wall
		kit.add("Cylinder", { 1, 1.2, 1.2 }, { 0, 2.6, 0 }, "barley", { axis = { 0, 1, 0 } })
		kit.rod({ 0, 3.1, 0 }, { 1.6, 6.2, 0 }, 0.03, "barley")
	end },
	altars = { at = { -34, 7 }, draw = function(kit: any) -- "I found an altar with this inscription" (ACT 17:23): one among many
		for k = 0, 6 do
			kit.add("Block", { 0.8, 1, 0.8 }, { -6 + k * 2, 0.5, (k % 2) * 0.8 }, if k == 4 then "stone" else "plaster", { collide = true })
		end
		kit.add("Block", { 0.7, 0.3, 0.05 }, { 2, 0.6, -0.42 }, "stoneDark") -- the plaque
	end },
	prison = { at = { -6, -44 }, draw = function(kit: any) -- an inner prison, shown as a story picture (ACT 16:24)
		kit.add("Block", { 6, 0.2, 5 }, { 0, 0.1, 0 }, "stoneDark")
		kit.add("Block", { 6, 3, 0.4 }, { 0, 1.5, -2.6 }, "stoneDark")
		kit.ball({ 0.3, 0.3, 0.3 }, { -2.4, 2.4, -2.3 }, "flame")
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	kit.start("Sea", ox, oz + 62, false, 0) -- the Great Sea, to the south
	kit.add("Block", { 150, 0.6, 56 }, { 0, Land.WATER, 0 }, "water")
	start("Quay", Land.QUAY[1], Land.QUAY[2] + 6, 0)
	kit.add("Block", { 5, 1.6, 12 }, { 0, 0.3, 0 }, "stone", { collide = true })

	for k = 0, 16 do -- the colonnades along the street called Straight
		local x = -48 + k * 6
		for _, side in { -1, 1 } do
			start("Columns" .. k % 3, x, side * 3.8, 0.1)
			kit.add("Cylinder", { 3.2, 0.34, 0.34 }, { 0, 1.6, 0 }, "plaster", { axis = { 0, 1, 0 }, collide = true })
			kit.add("Block", { 0.6, 0.2, 0.6 }, { 0, 3.3, 0 }, "plaster")
		end
	end
	start("Judas", J[1], J[2], 0.2)
	Houses.house(kit, 8, 6, 3.2, "doorBlue", 401)
	start("Ananias", Land.ANANIAS[1], Land.ANANIAS[2], 0.2)
	Houses.house(kit, 6, 5, 3, "bark", 402)
	for k = 0, 11 do -- the rest of the city, north of the street and south of it
		local x = -44 + (k % 6) * 15
		local z = if k < 6 then -26 else 13
		if not (k < 6 and math.abs(x - C[1]) < 9) and not (k >= 6 and math.abs(x - T[1]) < 9) then
			start("Homes" .. k % 3, x, z, 0.2, k % 2 == 0)
			Houses.house(kit, 6, 5, 2.8 + (k % 2) * 0.8, if k % 2 == 0 then "plaster" else "bark", 410 + k)
		end
	end
	for k = 0, 5 do -- carts and stalls along the street
		start("Stalls" .. k % 2, -40 + k * 16, if k % 2 == 0 then -2 else 2, 0.1)
		kit.add("Block", { 1.6, 0.8, 1 }, { 0, 0.4, 0 }, "timberDark", { collide = true })
		kit.add("Block", { 1.8, 0.1, 1.2 }, { 0, 1.6, 0 }, if k % 2 == 0 then "red" else "doorBlue")
	end

	start("CityWall", Land.WALL, 0, 0) -- the west wall, with the house built on it
	kit.add("Block", { 1.6, 6, 96 }, { 0, 3, -10 }, "stone", { collide = true })
	start("WallHouse", Land.WINDOW[1], Land.WINDOW[2], 0.2)
	kit.add("Block", { 5, 7, 6 }, { 1, 3.5, 0 }, "brick", { collide = true })
	kit.add("Block", { 0.2, 1, 1 }, { -1.6, 5.6, 0 }, "abyss") -- the window, high in the wall
	for _, s in { -1, 1 } do -- the towers of the east gate
		start("Gate", Land.GATE[1], s * 5, 0)
		kit.add("Block", { 3, 7, 3 }, { 0, 3.5, 0 }, "stone", { collide = true })
	end

	start("Cornelius", C[1], C[2], 0.2)
	Houses.house(kit, 10, 6, 3.6, "red", 421)
	for _, s in { -1, 1 } do -- the courtyard walls, open south
		start("Court", C[1] + s * 6, C[2] + 6, 0.2)
		kit.add("Block", { 0.5, 1.8, 6 }, { 0, 0.9, 0 }, "plaster", { collide = true })
	end
	start("Tanner", T[1], T[2], 0.2)
	Houses.house(kit, 7, 5, 3, "bark", 422)
	for k = 0, 5 do -- the outside stair to the roof
		start("Stair", T[1] + 4, T[2] + 2 - k * 0.6, 0)
		kit.add("Block", { 1.2, 0.5 * (k + 1), 0.6 }, { 0, 0.25 * (k + 1), 0 }, "plaster", { collide = true })
	end
	for k = 0, 3 do -- the tanner's vats
		start("Vats", T[1] - 4 + k * 1.6, T[2] - 4, 0.1)
		kit.add("Cylinder", { 0.6, 1, 1 }, { 0, 0.3, 0 }, "stoneDark", { axis = { 0, 1, 0 } })
	end
	for i = 0, 9 do -- palms in the town
		start("Palms" .. i % 3, -50 + i * 11, if i % 2 == 0 then -36 else 26, 0.2)
		if i % 3 == 0 then
			Camp.tamarisk(kit, 0.6, i + 430)
		else
			EdenPlants.draw.palm(kit, 0.9, i + 430)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, -230, 0, 150, 14, 5, { "grass", "rock" })

	start("Return", 44, 6)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -70, 0, 1, 130 }, { 68, 0, 1, 130 }, { 0, 56, 140, 1 }, { 0, -56, 140, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
