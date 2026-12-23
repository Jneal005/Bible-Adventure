--!strict
-- The northern kingdom in the days of Elijah and Elisha, drawn close together: the
-- city of Samaria on its hill with Ahab's house and Obadiah's house (1KI 18:3), two
-- caves in the hills where the prophets were hidden "by fifty in a cave" (18:4),
-- springs and brooks gone dry (18:5), and, down the valley, a village of the sons of
-- the prophets (2KI 4:1, 38) and a house with a little chamber on the wall (4:10).
-- Distances are shortened, and the brook Cherith and Zarephath (1KI 17) are drawn
-- in the same valley for their short cutaways: Creative reconstruction. Pure, in
-- metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Samaria"
Land.ORIGIN = { 1300, 10900 }
Land.GROUND = 112
Land.BLOCKS = 14
Land.CITY = { 40, -10 } -- the hill of Samaria
Land.GATE = { 22, -4 }
Land.PALACE = { 50, -18 } -- Ahab's house
Land.OBADIAH = { 34, -14 } -- Obadiah's house, by the gate
Land.CAVE1 = { -40, -50 }
Land.CAVE2 = { -62, -30 }
Land.CHERITH = { -50, 30 } -- the brook, east of the Jordan in the text (1KI 17:3)
Land.WIDOW = { -10, 46 } -- the widow's house at Zarephath, with its loft (17:19)
Land.VILLAGE = { 20, 40 } -- the sons of the prophets
Land.ELISHA = { 4, 18 } -- the house of the man of God
Land.WELL = { 16, 26 }
Land.SPRINGS = { { -20, -20 }, { -4, -40 }, { 10, 4 } }

Land.PLACES = {
	samhouse = { at = { 30, -10 }, face = Land.OBADIAH },
	samgate = { at = { 16, -2 }, face = Land.GATE },
	samhills = { at = { -30, -36 }, face = Land.CAVE1 },
	samcherith = { at = { -44, 24 }, face = Land.CHERITH },
	samwidow = { at = { -6, 40 }, face = Land.WIDOW },
	samvillage = { at = { 24, 34 }, face = Land.VILLAGE },
	samelisha = { at = { 10, 14 }, face = Land.ELISHA },
	samfields = { at = { 0, 0 }, face = Land.CITY },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function bump(x: number, z: number, at: { number }, r: number, h: number): number
	return h * (1 - smooth(math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / r))
end
function Land.height(x: number, z: number): number
	local city = bump(x, z, Land.CITY, 26, 6)
	local hills = 9 * smooth((-z - 30) / 26) + bump(x, z, { -70, -20 }, 20, 6)
	local rough = 0.5 * math.sin(x * 0.11) * math.cos(z * 0.09)
	return math.clamp(2 + city + hills + rough, 0.6, 13)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - Land.CHERITH[2] - 2 * math.sin(x * 0.1)) < 1.6 and x < -20 then
		return "Pebble" -- the dry brook
	end
	return if height > 8 then "Rock" elseif height > 5 then "Ground" else "Mud" -- the fields cracked with drought
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local O = Land.OBADIAH
local function spring(i: number, wet: boolean): any
	local at = Land.SPRINGS[i]
	return { id = "samspring" .. i, group = "springs", at = at, object = if wet then "A spring with a little grass" else "A spring", action = "Look for grass", hold = 1, reach = 3, sound = "rustle", says = line(if wet then "A little green, round a trickle. Enough for a few horses." else "Dry stones. Not a blade of grass.") }
end
Land.SPOTS = {
	{ id = "sambread", group = "caves", at = { O[1] - 2, O[2] + 3 }, object = "Obadiah's storeroom", action = "Take the bread", hold = 0.8, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "samcave1", group = "caves", takes = "bread", at = { Land.CAVE1[1] + 2, Land.CAVE1[2] + 3 }, object = "The mouth of the first cave", action = "Leave the bread", hold = 1, reach = 3, sound = "rustle", says = line("Hands come out of the dark and take it. Somebody whispers a blessing.") },
	{ id = "samskin", group = "caves", after = "samcave1", at = { O[1] - 3.4, O[2] + 3.6 }, object = "Obadiah's water jars", action = "Fill a skin", hold = 0.8, reach = 3, sound = "rustle", gives = "skin" },
	{ id = "samcave2", group = "caves", takes = "skin", at = { Land.CAVE2[1] + 3, Land.CAVE2[2] + 2 }, object = "The mouth of the second cave", action = "Leave the water", hold = 1, reach = 3, sound = "rustle" },
	spring(1, false),
	spring(2, false),
	spring(3, true),
	-- episode 41
	{ id = "samjar1", group = "jars", at = { Land.VILLAGE[1] - 3, Land.VILLAGE[2] + 2 }, object = "Your mother's big jar", action = "Carry it out", hold = 0.8, reach = 3, sound = "rustle", gives = "water", says = line("Empty. Everyone's jars are empty in this year.") },
	{ id = "samlend1", group = "jars", takes = "water", at = { Land.VILLAGE[1] + 6, Land.VILLAGE[2] - 2 }, object = "The widow's door", action = "Set it down with the others", hold = 0.6, reach = 3, sound = "tap" },
	{ id = "samjar2", group = "jars", after = "samlend1", at = { Land.VILLAGE[1] - 1.5, Land.VILLAGE[2] - 0.6 }, object = "The bowls on the shelf", action = "Bring them too", hold = 0.8, reach = 3, sound = "tap", gives = "milk" },
	{ id = "samlend2", group = "jars", after = "samlend1", takes = "milk", at = { Land.VILLAGE[1] + 6.6, Land.VILLAGE[2] - 1.4 }, object = "The widow's door", action = "Add them to the line of jars", hold = 0.6, reach = 3, sound = "tap", says = line("Jars all along the wall now, borrowed from every house in the street.") },
	{ id = "samask1", group = "ask", at = { Land.WELL[1] + 1.6, Land.WELL[2] }, object = "A woman at the well", action = "Ask for the man of God", hold = 1, reach = 3, sound = "breath", says = line("Elisha? Past the gate, down the lane, the house with the bench outside.") },
	{ id = "samask2", group = "ask", after = "samask1", at = { Land.GATE[1] - 2, Land.GATE[2] + 3 }, object = "The men at the gate", action = "Ask again", hold = 1, reach = 3, sound = "breath", says = line("The prophet's house is that one. He will not come out, mind.") },
	{ id = "samearth1", group = "earth", at = { Land.ELISHA[1] - 6, Land.ELISHA[2] + 4 }, object = "A patch of bare earth", action = "Dig a load for the first mule", strokes = 4, reach = 3, sound = "dig" },
	{ id = "samearth2", group = "earth", after = "samearth1", at = { Land.ELISHA[1] - 8, Land.ELISHA[2] + 6 }, object = "More earth", action = "Fill the second mule's baskets", strokes = 4, reach = 3, sound = "dig", says = line("Two mules' load of the earth of Israel, to carry all the way to Damascus.") },
} :: { any }

Land.SETS = {
	raid = { at = { -40, 56 }, draw = function(kit: any) -- a field burning, seen from far off (2KI 5:2)
		for k = 0, 7 do
			kit.ball({ 2.4, 1.6, 2 }, { -6 + k * 1.8, 0.8, math.sin(k) * 1.4 }, if k % 2 == 0 then "flame" else "flameLight")
			kit.ball({ 2, 3, 2 }, { -6 + k * 1.8, 3.4, math.sin(k) * 1.4 }, "smoke")
		end
	end },
	cherith = { at = Land.CHERITH, draw = function(kit: any) -- the brook, then dry (17:7)
		for k = -3, 3 do
			kit.add("Block", { 4.4, 0.08, 1.4 }, { k * 4.2, 0.04, 2 * math.sin((Land.CHERITH[1] + k * 4.2) * 0.1) }, "water")
		end
	end },
	jars = { at = { Land.VILLAGE[1] + 8, Land.VILLAGE[2] - 2 }, draw = function(kit: any)
		for k = 0, 7 do
			Camp.jar(kit, -2 + k * 0.7, (k % 2) * 0.6, 0.8 + 0.1 * (k % 3))
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for k = 0, 35 do -- the city wall on its hill
		local a = k / 36 * math.pi * 2
		local x, z = Land.CITY[1] + math.cos(a) * 20, Land.CITY[2] + math.sin(a) * 14
		if math.abs(x - Land.GATE[1]) > 2 or math.abs(z - Land.GATE[2]) > 3 then
			start("CityWall", x, z, 0.4)
			kit.add("Block", { 3.6, 3.4, 3.6 }, { 0, 1.7, 0 }, if k % 3 == 0 then "stoneDark" else "stone", { collide = true })
		end
	end
	start("Palace", Land.PALACE[1], Land.PALACE[2], 0.3) -- "the ivory house which he made" (1KI 22:39)
	kit.add("Block", { 10, 4, 7 }, { 0, 2, 0 }, "plaster", { collide = true })
	kit.add("Block", { 10.6, 0.4, 7.6 }, { 0, 4.2, 0 }, "white")
	start("Obadiah", O[1], O[2], 0.2)
	Houses.house(kit, 5, 4, 2.8, "doorBlue", 21)
	for k = 0, 5 do
		start("Homes" .. k % 3, Land.CITY[1] + (k % 3) * 6 - 2, Land.CITY[2] + 6 + (k // 3) * 5, 0.2)
		kit.add("Block", { 4, 2.6, 4 }, { 0, 1.3, 0 }, if k % 2 == 0 then "plaster" else "brickFired", { collide = true })
	end
	for _, c in { Land.CAVE1, Land.CAVE2 } do -- the caves in the hills
		start("Cave", c[1], c[2], 0.4)
		kit.ball({ 3.4, 2.6, 1.4 }, { 0, 1, 0 }, "abyss")
	end
	for i, s in Land.SPRINGS do
		start("Spring", s[1], s[2], 0.2)
		for k = 0, 5 do
			kit.ball({ 0.7, 0.4, 0.6 }, { math.cos(k) * 1.4, 0.15, math.sin(k) * 1.4 }, if k % 2 == 0 then "stone" else "stoneDark")
		end
		if i == 3 then
			for k = 0, 8 do
				kit.rod({ math.cos(k) * 0.8, 0, math.sin(k) * 0.8 }, { math.cos(k) * 0.9, 0.35, math.sin(k) * 0.9 }, 0.03, "grass", true)
			end
		end
	end
	start("Widow", Land.WIDOW[1], Land.WIDOW[2], 0.2) -- a house with a loft and a stair (17:19)
	Houses.house(kit, 4.4, 4, 2.6, "red", 31)
	kit.add("Block", { 2.4, 2, 2.4 }, { 1, 3.6, 0 }, "clod")
	for k = 0, 4 do
		kit.add("Block", { 0.8, 0.3, 0.6 }, { -2.6, 0.3 + k * 0.6, -1.4 + k * 0.6 }, "stone", { collide = true })
	end
	for k = 0, 5 do -- the village of the sons of the prophets
		start("Village" .. k % 3, Land.VILLAGE[1] - 6 + (k % 3) * 7, Land.VILLAGE[2] - 4 + (k // 3) * 7, 0.2)
		Houses.house(kit, 4, 3.6, 2.5, if k % 2 == 0 then "doorBlue" else "bark", 40 + k)
	end
	start("Elisha", Land.ELISHA[1], Land.ELISHA[2], 0.2) -- "a little chamber ... on the wall" (2KI 4:10)
	Houses.house(kit, 4.6, 4, 2.6, "timber", 51)
	kit.add("Block", { 2.4, 1.8, 2.4 }, { -0.8, 3.5, 0 }, "plaster")
	kit.add("Block", { 2, 0.4, 0.5 }, { 0, 0.2, 2.6 }, "timber", { collide = true }) -- the bench outside
	start("Well", Land.WELL[1], Land.WELL[2], 0.2)
	Camp.well(kit)
	for i = 0, 15 do -- dry trees
		local x, z = -70 + i * 9.5, if i % 2 == 0 then 6 else 58
		start("Trees" .. i % 3, x, z, 0.2)
		Camp.tamarisk(kit, 0.7, i + 90)
	end
	for i = 1, 40 do
		local x, z = -75 + i * 37 % 150, -20 + i * 23 % 80
		start(EdenPlants.SOFT, x, z)
		for k = 1, 2 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.25, math.sin(b) * 0.2 }, 0.02, "straw", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -240, 160, 20, 4, { "rock", "grass" })
	kit.mountain(-250, 0, 0, 150, 18, 9, { "grass", "rock" })

	start("Return", 14, 0)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 150 }, { 82, 0, 1, 150 }, { 0, 66, 166, 1 }, { 0, -70, 166, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
