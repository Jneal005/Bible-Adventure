--!strict
-- Babylon in the days of Daniel, drawn close together: walls of baked brick, a
-- blue-glazed gate with beasts in relief on the processional way, the king's
-- palace with its throne room and banquet hall, a school for the captive youths
-- (DAN 1:4), Daniel's house with "his windows being open in his chamber toward
-- Jerusalem" (6:10), the den of lions (6:16), and outside the wall to the north "the
-- plain of Dura" (3:1) with the image and the furnace. The gate and walls follow
-- what has been dug up at Babylon; the layout is Creative reconstruction. Pure, in
-- metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Babylon"
Land.ORIGIN = { 1300, 11700 }
Land.GROUND = 116
Land.BLOCKS = 8
Land.WALL = -30 -- the north wall runs along z = -30
Land.GATE = { 0, -30 } -- the blue gate
Land.PALACE = { 30, 4 }
Land.THRONE = { 30, 12 } -- before the throne room, facing south into the court
Land.HALL = { 52, 14 } -- the banquet hall
Land.SCHOOL = { -22, 10 }
Land.DANIEL = { -34, 32 } -- Daniel's house; its window faces west, toward Jerusalem
Land.DEN = { 40, 44 }
Land.SCRIBES = { 14, 26 }
Land.IMAGE = { 14, -62 } -- the image on the plain of Dura
Land.FURNACE = { -18, -54 }
Land.EUPHRATES = -64

Land.PLACES = {
	babgate = { at = { 0, -20 }, face = Land.GATE },
	babway = { at = { 0, 0 }, face = Land.PALACE },
	babschool = { at = { -22, 18 }, face = Land.SCHOOL },
	babthrone = { at = { 30, 20 }, face = Land.THRONE },
	babhall = { at = { 52, 22 }, face = Land.HALL },
	babwall = { at = { 6, -26 }, face = Land.IMAGE },
	babplain = { at = { -6, -40 }, face = Land.FURNACE },
	babdaniel = { at = { -26, 34 }, face = Land.DANIEL },
	babscribes = { at = { 14, 32 }, face = Land.SCRIBES },
	babden = { at = { 40, 36 }, face = Land.DEN },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local bank = -1 * (1 - smooth(math.abs(x - Land.EUPHRATES) / 8))
	local rough = 0.2 * math.sin(x * 0.07) * math.cos(z * 0.08)
	return math.clamp(2 + bank + rough, 0.6, 4)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(x - Land.EUPHRATES) < 5 then
		return "Mud"
	elseif z < Land.WALL then
		return "Sand" -- the plain
	end
	return if math.abs(x) < 3 then "Brick" else "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local S, D = Land.SCHOOL, Land.DANIEL
Land.SPOTS = {
	-- episode 46
	{ id = "babclay", group = "school", at = { S[1] + 2, S[2] + 4 }, object = "A wet clay tablet", action = "Press the signs in with a reed", strokes = 4, reach = 3, sound = "tap", says = line("Little wedges, pressed in rows. The teacher says they spell 'king'.") },
	{ id = "babstars", group = "school", after = "babclay", at = { S[1] - 2, S[2] + 4 }, object = "The star chart on the wall", action = "Learn the Chaldean names", hold = 1.4, reach = 3, sound = "breath" },
	{ id = "babpulse", group = "pulse", at = { S[1], S[2] + 6 }, object = "Your bowl of pulse and cup of water", action = "Eat, as the days go by", strokes = 10, beat = 1.2, reach = 3, sound = "rustle", says = line("Ten days of beans and water, while the others eat from the king's table.") },
	{ id = "babtablets", group = "hide", at = { S[1] + 3, S[2] + 3.6 }, object = "The students' clay tablets", action = "Hide them under the bench", hold = 1, reach = 3, sound = "tap" },
	{ id = "babpray", group = "pray", at = { D[1] + 4, D[2] + 3 }, object = "Daniel's room, with his three friends", action = "Pray with them", hold = 3, reach = 3, sound = "breath" },
	-- episode 47
	{ id = "babwine", group = "feast", at = { Land.HALL[1] - 4, Land.HALL[2] + 6 }, object = "The wine jars", action = "Fill a jug", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "babpour", group = "feast", takes = "water", at = { Land.HALL[1] + 2, Land.HALL[2] + 5 }, object = "The lords' long table", action = "Pour for the guests", hold = 0.8, reach = 3, sound = "rustle", says = line("One lord laughs too loud. Another keeps looking toward the walls.") },
	{ id = "babseat", group = "feast", at = { Land.HALL[1] + 6, Land.HALL[2] + 6 }, object = "A late guest", action = "Show him to his place", hold = 0.8, reach = 3, sound = "breath" },
	{ id = "babvessels", group = "vessels", at = { Land.PALACE[1] + 10, Land.PALACE[2] + 4 }, object = "The treasury", action = "Bring out the golden vessels", hold = 1, reach = 3, sound = "shut", gives = "chest", says = line("Gold cups, very old. Someone says they came from a temple in Jerusalem.") },
	{ id = "babtable", group = "vessels", takes = "chest", at = { Land.HALL[1], Land.HALL[2] + 5 }, object = "The king's table", action = "Set them out", hold = 0.8, reach = 3, sound = "tap" },
	{ id = "babcopy", group = "decree", at = { Land.SCRIBES[1] + 2, Land.SCRIBES[2] + 4 }, object = "The decree, on clay", action = "Copy it out, word for word", strokes = 6, reach = 3, sound = "tap", says = line("You cannot change a word. Once it is sealed, it stands.") },
	{ id = "babsealing", group = "decree", after = "babcopy", at = { Land.SCRIBES[1] - 2, Land.SCRIBES[2] + 4 }, object = "The king's seal", action = "Press it into the clay", hold = 1, reach = 3, sound = "tap" },
	{ id = "bablamps", group = "night", at = { Land.THRONE[1] + 3, Land.THRONE[2] + 3 }, object = "The lamps, burning low", action = "Keep them lit till dawn", strokes = 6, beat = 1.8, reach = 3, sound = "breath", says = line("The king will not eat. He sent the musicians away. Nobody sleeps.") },
	{ id = "babrope", group = "rope", at = { Land.DEN[1] - 2, Land.DEN[2] - 5 }, object = "The ropes, down into the den", action = "Pull with the others", strokes = 6, beat = 1.2, reach = 3, sound = "groan" },
	{ id = "babnew", group = "newdecree", at = { Land.SCRIBES[1] + 2, Land.SCRIBES[2] + 4.4 }, object = "The new decree", action = "Write it out, gladly", strokes = 6, reach = 3, sound = "tap" },
	-- episode 49
	{ id = "babcount", group = "count", at = { 18, 14 }, object = "The temple vessels", action = "Help count them as they are handed over", strokes = 5, reach = 3, sound = "tap", says = line("Chargers of gold, chargers of silver, knives, basins. Some are the very cups from Belshazzar's feast.") },
} :: { any }

Land.SETS = {
	image = { at = Land.IMAGE, draw = function(kit: any) -- "an image of gold, whose height was threescore cubits" (3:1), drawn smaller
		kit.add("Block", { 4, 2, 4 }, { 0, 1, 0 }, "brickFired", { collide = true })
		kit.add("Block", { 1.6, 18, 1.2 }, { 0, 11, 0 }, "gold")
		kit.ball({ 1.8, 2, 1.6 }, { 0, 21, 0 }, "gold")
	end },
	vision = { at = { Land.THRONE[1], Land.THRONE[2] - 6 }, draw = function(kit: any) -- the image of the dream (2:31-33), standing in the air
		kit.ball({ 0.8, 0.9, 0.8 }, { 0, 7.2, 0 }, "gold") -- head of gold
		kit.add("Block", { 1.8, 1.4, 0.8 }, { 0, 5.9, 0 }, "silver") -- breast and arms of silver
		kit.add("Block", { 1.4, 1.2, 0.7 }, { 0, 4.6, 0 }, "brass") -- belly and thighs of brass
		kit.add("Block", { 0.4, 1.6, 0.4 }, { -0.4, 3.2, 0 }, "stoneDark") -- legs of iron
		kit.add("Block", { 0.4, 1.6, 0.4 }, { 0.4, 3.2, 0 }, "stoneDark")
		kit.add("Block", { 0.5, 0.4, 0.6 }, { -0.4, 2.2, 0 }, "clod") -- feet part of iron and part of clay
		kit.add("Block", { 0.5, 0.4, 0.6 }, { 0.4, 2.2, 0 }, "clod")
	end },
	stone = { at = { Land.THRONE[1], Land.THRONE[2] - 6 }, draw = function(kit: any) -- "a stone was cut out without hands" (2:34)
		kit.ball({ 0.9, 0.8, 0.9 }, { 0, 2.2, 0.6 }, "rock")
	end },
	fire = { at = Land.FURNACE, draw = function(kit: any) -- the furnace heated "seven times more" (3:19)
		for k = 0, 6 do
			kit.ball({ 2.6 - k * 0.2, 1.8, 2.6 - k * 0.2 }, { 0.3 * math.sin(k), 4.4 + k * 0.9, 0 }, if k % 2 == 0 then "flame" else "flameLight")
		end
		kit.ball({ 2.4, 2, 1.2 }, { 0, 1.4, 2.2 }, "flame")
	end },
	writing = { at = { Land.HALL[1], Land.HALL[2] - 2.6 }, draw = function(kit: any) -- writing on the plaster of the wall (5:5)
		for k = 0, 9 do
			kit.add("Block", { 0.3, 0.5, 0.04 }, { -2 + k * 0.45, 3.4 + (k % 2) * 0.1, 0 }, "pitch")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for k = 0, 23 do -- the north wall of baked brick
		local x = -72 + k * 6.4
		if math.abs(x - Land.GATE[1]) > 5 and math.abs(x - Land.EUPHRATES) > 6 then
			start("NorthWall", x, Land.WALL, 0.4)
			kit.add("Block", { 6.6, 10, 5 }, { 0, 5, 0 }, if k % 2 == 0 then "brickFired" else "clod", { collide = true })
		end
	end
	for _, s in { -1, 1 } do -- the blue gate, with beasts in relief
		start("Gate", Land.GATE[1] + s * 4.2, Land.WALL, 0.4)
		kit.add("Block", { 3.4, 13, 6 }, { 0, 6.5, 0 }, "doorBlue", { collide = true })
		for k = 0, 3 do
			kit.ball({ 0.12, 0.7, 1.2 }, { -s * 1.75, 2.4 + k * 2.4, 0 }, if k % 2 == 0 then "gold" else "yellow")
		end
	end
	start("Way", 0, 0, 0.1) -- the processional way
	kit.add("Block", { 5, 0.1, 58 }, { 0, 0.05, 0 }, "brickFired")
	start("Palace", Land.PALACE[1], Land.PALACE[2], 0.3) -- the throne room, facing south
	kit.add("Block", { 18, 7, 10 }, { 0, 3.5, 0 }, "plaster", { collide = true })
	for k = 0, 5 do
		kit.add("Block", { 2, 1.2, 0.1 }, { -6 + k * 2.4, 5.4, 5.05 }, if k % 2 == 0 then "doorBlue" else "yellow")
	end
	start("Hall", Land.HALL[1], Land.HALL[2] - 6, 0.3) -- the banquet hall's back wall, open to the court
	kit.add("Block", { 16, 6, 1 }, { 0, 3, 0 }, "plaster", { collide = true })
	for k = 0, 1 do -- the long tables
		start("Tables", Land.HALL[1], Land.HALL[2] + 4 + k * 3, 0.1)
		kit.add("Block", { 10, 0.9, 1 }, { 0, 0.45, 0 }, "timberDark", { collide = true })
	end
	for k = 0, 3 do -- lamps on stands
		start("Lamps", Land.HALL[1] - 6 + k * 4, Land.HALL[2] + 1, 0)
		kit.rod({ 0, 0, 0 }, { 0, 1.8, 0 }, 0.05, "brass")
		kit.ball({ 0.2, 0.25, 0.2 }, { 0, 1.95, 0 }, "flame")
	end
	start("School", S[1], S[2], 0.2)
	Houses.house(kit, 8, 5, 3, "doorBlue", 161)
	start("Daniel", D[1], D[2], 0.2)
	Houses.house(kit, 5, 4, 3, "bark", 162)
	kit.add("Block", { 0.2, 1, 1.2 }, { -2.6, 2.2, 0 }, "abyss") -- the open window, facing west
	start("Scribes", Land.SCRIBES[1], Land.SCRIBES[2], 0.2)
	Houses.house(kit, 6, 4, 2.8, "timber", 163)
	start("Den", Land.DEN[1], Land.DEN[2], 0.4) -- a walled pit
	kit.add("Cylinder", { 0.2, 6, 6 }, { 0, 0.1, 0 }, "abyss", { axis = { 0, 1, 0 } })
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		kit.add("Block", { 1.6, 1, 1.6 }, { math.cos(a) * 3.6, 0.5, math.sin(a) * 3.6 }, "brickFired", { collide = true })
	end
	start("Furnace", Land.FURNACE[1], Land.FURNACE[2], 0.3) -- a great brick kiln, mouth at the top, door at the side
	kit.add("Block", { 6, 5, 5 }, { 0, 2.5, 0 }, "brickFired", { collide = true })
	kit.add("Block", { 2, 1.6, 0.2 }, { 0, 1, 2.55 }, "abyss")
	for k = 0, 9 do -- homes of the city
		local x, z = -50 + (k % 5) * 9, 44 + (k // 5) * 8
		start("Homes" .. k % 3, x, z, 0.2)
		Houses.house(kit, 5, 4, 3, if k % 2 == 0 then "plaster" else "bark", 170 + k)
	end
	start("Euphrates", Land.EUPHRATES, 0, 0.6)
	kit.add("Block", { 9, 0.2, 160 }, { 0, 0.1, 0 }, "water")
	for i = 0, 15 do -- palms by the river
		start("Palms" .. i % 3, Land.EUPHRATES + (if i % 2 == 0 then 8 else -8), -70 + i * 9.5, 0.2)
		EdenPlants.draw.palm(kit, 1.1, i + 11)
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, 240, 160, 6, 3, { "sand", "rock" })

	start("Return", 4, -18)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -78, 0, 1, 160 }, { 76, 0, 1, 160 }, { 0, 62, 156, 1 }, { 0, -78, 156, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
