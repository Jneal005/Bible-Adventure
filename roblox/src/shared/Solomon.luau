--!strict
-- Solomon's Jerusalem, drawn close together: the king's seat of judgment
-- (1KI 3:16), the house of the LORD on the hill to the north with its porch, its
-- court and the brasen altar (1KI 6-8), a quarry in the hills to the west where the
-- stone was made ready "before it was brought thither" (6:7), and the city gate
-- in the east for the queen of Sheba's camels (10:2). The layout is Creative
-- reconstruction; the house follows 1KI 6:2-3 at a smaller scale. The player never
-- goes inside the house. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Solomon"
Land.ORIGIN = { 2900, 10100 }
Land.GROUND = 108
Land.BLOCKS = 14
Land.HOUSE = { 10, -30 } -- the house of the LORD, its porch facing east
Land.PORCH = { 20, -30 }
Land.ALTAR = { 30, -30 } -- the brasen altar in the court (8:64)
Land.COURT = { 34, -22 }
Land.SEAT = { 30, 20 } -- the king's seat of judgment
Land.QUARRY = { -60, 10 }
Land.GATE = { 66, 10 } -- the east gate of the city
Land.STORE = { 50, 22 } -- the king's storehouse
Land.GIBEON = { -30, 40 } -- "the great high place" at Gibeon (3:4), drawn near

Land.PLACES = {
	solcourt = { at = { 44, -20 }, face = Land.PORCH },
	solseat = { at = { 36, 28 }, face = Land.SEAT },
	solquarry = { at = { -50, 14 }, face = Land.QUARRY },
	solsite = { at = { 24, -18 }, face = Land.HOUSE },
	solgate = { at = { 58, 14 }, face = Land.GATE },
	solfar = { at = { 70, -40 }, face = Land.HOUSE },
	solgibeon = { at = { -22, 42 }, face = Land.GIBEON },
	solwall = { at = { 52, -14 }, face = { 62, -14 } },
	solmaster = { at = { 22, 27 }, face = { 23, 36 } }, -- before the householder's house
	solupper = { at = { 0, 47 }, face = { 0, 40 } },
	solpalace = { at = { -30, 4 }, face = { -28, -6 } },
	solhill = { at = { -38, 6 }, face = { -68, 0 } }, -- far back from the hill
	soltomb = { at = { -50, -10 }, face = { -56, -14 } },
	solpraetorium = { at = { 30, 30 }, face = Land.SEAT },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function bump(x: number, z: number, at: { number }, r: number, h: number): number
	return h * (1 - smooth(math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / r))
end
local FLAT = { { Land.HOUSE, 30 }, { Land.SEAT, 16 } }
function Land.height(x: number, z: number): number
	local hills = bump(x, z, { -66, 6 }, 30, 10) + bump(x, z, Land.GIBEON, 18, 4)
	local mount = 4 * (1 - smooth(math.abs(z + 26) / 30)) * smooth((x + 20) / 20)
	local rough = 0.4 * math.sin(x * 0.1) * math.cos(z * 0.09)
	for _, f in FLAT do
		local d = math.sqrt((x - f[1][1]) ^ 2 + (z - f[1][2]) ^ 2)
		rough *= smooth((d - f[2] * 0.6) / (f[2] * 0.4))
	end
	return math.clamp(2 + hills + mount + rough, 0.6, 13)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(x - Land.HOUSE[1] - 12) < 26 and math.abs(z - Land.HOUSE[2]) < 14 then
		return "Limestone" -- the paved court
	end
	return if height > 7 then "Limestone" elseif height > 4 then "Rock" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local Q = Land.QUARRY
Land.SPOTS = {
	{ id = "solmark", group = "quarry", at = { Q[1] + 4, Q[2] + 2 }, object = "The rock face", action = "Mark out a block", hold = 1.2, reach = 3, sound = "tap", says = line("A red line on the rock where the master hewer measured.") },
	{ id = "solchannel", group = "quarry", after = "solmark", at = { Q[1] + 4.4, Q[2] + 2.4 }, object = "The marked line", action = "Cut a channel with the pick", strokes = 6, reach = 3, sound = "hammer" },
	{ id = "solwedge", group = "quarry", after = "solchannel", at = { Q[1] + 5, Q[2] + 2 }, object = "The channel", action = "Drive in the wedges", strokes = 4, reach = 3, sound = "tap" },
	{ id = "solsquare", group = "quarry", after = "solwedge", at = { Q[1] + 7, Q[2] + 4 }, object = "The split block", action = "Square its faces", strokes = 5, reach = 3, sound = "dig" },
	{ id = "solcheck", group = "fit", at = { Q[1] + 8, Q[2] + 6 }, object = "The finished block", action = "Check it against the measure", hold = 2, reach = 3, sound = "breath", says = line("Every face true. It will go into its place up there without one blow.") },
	{ id = "solplace", group = "place", at = { Land.HOUSE[1] + 2, Land.HOUSE[2] + 8 }, object = "The block on its rollers", action = "Ease it into place, in silence", hold = 3, reach = 3.4, sound = "breath", says = line("No hammer. No iron. Only ropes creaking and men breathing.") },
	{ id = "solunload1", group = "sheba", at = { Land.GATE[1] - 4, Land.GATE[2] + 3 }, object = "A kneeling camel", action = "Lift down a chest", hold = 0.8, reach = 3, sound = "rustle", gives = "chest" },
	{ id = "solstore1", group = "sheba", takes = "chest", at = { Land.STORE[1] - 1, Land.STORE[2] - 5 }, object = "The king's storehouse", action = "Set it down", hold = 0.6, reach = 3, sound = "shut" },
	{ id = "solunload2", group = "sheba", after = "solstore1", at = { Land.GATE[1] - 6, Land.GATE[2] + 6 }, object = "Another camel", action = "Lift down the spice bags", hold = 0.8, reach = 3, sound = "rustle", gives = "bags", says = line("The smell of the spices fills the whole street.") },
	{ id = "solstore2", group = "sheba", takes = "bags", at = { Land.STORE[1] + 2, Land.STORE[2] - 5 }, object = "The king's storehouse", action = "Set them down", hold = 0.6, reach = 3, sound = "shut" },
	-- episode 39: the repairs of "the breaches of the city of David" (11:27)
	{ id = "solstone", group = "walls", at = { 44, 48 }, object = "The pile of cut stone", action = "Lift a stone", hold = 0.8, reach = 3, sound = "tap", gives = "stone" },
	{ id = "sollay", group = "walls", takes = "stone", at = { 62, 46 }, object = "The breach in the wall", action = "Set the stone in", hold = 1, reach = 3, sound = "tap", says = line("The overseer, Jeroboam, is everywhere at once. He notices who works.") },
	{ id = "solstone2", group = "walls", after = "sollay", at = { 46, 49 }, object = "The pile of cut stone", action = "Lift another", hold = 0.8, reach = 3, sound = "tap", gives = "stone" },
	{ id = "sollay2", group = "walls", takes = "stone", at = { 64, 47 }, object = "The breach in the wall", action = "Set it in", hold = 1, reach = 3, sound = "tap" },
	-- episode 44: repairing the house (2KI 22:5-6) and the storeroom
	{ id = "solhewn", group = "repair", at = { Q[1] + 8, Q[2] - 4 }, object = "Hewn stone, bought for the repairs", action = "Lift a block", hold = 0.8, reach = 3, sound = "tap", gives = "stone" },
	{ id = "solbreach", group = "repair", takes = "stone", at = { Land.HOUSE[1] - 4, Land.HOUSE[2] + 8 }, object = "A breach in the chamber wall", action = "Set the stone in it", hold = 1, reach = 3, sound = "tap" },
	{ id = "soltimber", group = "repair", after = "solbreach", at = { Q[1] + 10, Q[2] - 6 }, object = "The stack of timber", action = "Shoulder a beam", hold = 0.8, reach = 3, sound = "rustle", gives = "wood" },
	{ id = "solbeam", group = "repair", takes = "wood", at = { Land.HOUSE[1] + 4, Land.HOUSE[2] + 8 }, object = "The rotten beam", action = "Fit the new beam", hold = 1, reach = 3, sound = "hammer" },
	{ id = "solsweep", group = "repair", at = { Land.HOUSE[1] - 8, Land.HOUSE[2] + 8 }, object = "Years of dust and broken pots", action = "Clear them out", strokes = 5, reach = 3, sound = "rustle", says = line("Dust thick as a blanket, and pots nobody has touched since your grandfather's day.") },
	{ id = "solchest1", group = "storeroom", at = { Land.HOUSE[1] - 2, Land.HOUSE[2] + 7.4 }, object = "A heavy chest", action = "Drag it aside", strokes = 3, reach = 2.6, sound = "groan" },
	{ id = "solchest2", group = "storeroom", after = "solchest1", at = { Land.HOUSE[1], Land.HOUSE[2] + 7.4 }, object = "A pile of rubble", action = "Clear it", strokes = 4, reach = 2.6, sound = "dig" },
	{ id = "solchest3", group = "storeroom", after = "solchest2", at = { Land.HOUSE[1] + 2, Land.HOUSE[2] + 7.4 }, object = "Another chest", action = "Drag it clear of the way", strokes = 3, reach = 2.6, sound = "groan", says = line("The way is open. The high priest steps past you with a lamp.") },
	{ id = "soltorch", group = "huldah", at = { Land.SEAT[1] - 4, Land.SEAT[2] - 2 }, object = "A lamp", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "torch" },
	{ id = "solcollege", group = "huldah", takes = "torch", at = { 45, 40 }, object = "A doorway in the new quarter", action = "Light the way in", hold = 1, reach = 3, sound = "shut" },
	{ id = "solstand", group = "covenant", at = { Land.COURT[1] + 12, Land.COURT[2] + 4 }, object = "All the people", action = "Stand to the covenant", hold = 1, reach = 60, sound = "breath" },
	{ id = "solunleaven", group = "passover", at = { 18, 40 }, object = "The dough, with no leaven", action = "Knead it", strokes = 5, reach = 3, sound = "rustle" },
	{ id = "solherbs", group = "passover", at = { 20.4, 40.2 }, object = "The bitter herbs", action = "Gather them", hold = 1, reach = 3, sound = "rustle" },
	{ id = "solroast", group = "passover", at = { 22.6, 39.8 }, object = "The fire", action = "Turn the roast", strokes = 4, reach = 3, sound = "breath", says = line("Your father says this is how it was done the night they left Egypt.") },
	-- episode 45
	{ id = "solfire", group = "hearth", at = { Land.SEAT[1] + 3, Land.SEAT[2] - 3 }, object = "The hearth in the winterhouse", action = "Keep the fire going", strokes = 6, beat = 1.4, reach = 3, sound = "breath", says = line("Cold. The ninth month. The king holds his hands to the coals.") },
	{ id = "solrags", group = "rags", at = { Land.STORE[1] - 4, Land.STORE[2] - 5.4 }, object = "The storeroom under the treasury", action = "Gather old rags and worn clothes", hold = 1, reach = 3, sound = "rustle", gives = "cloth" },
	{ id = "solcistern", group = "rags", takes = "cloth", at = { -14, 22 }, object = "The mouth of the cistern", action = "Let the rags down on the cords", hold = 1, reach = 3, sound = "rustle" },
	{ id = "solpull", group = "pull", at = { -13, 20.6 }, object = "The cords, with the others", action = "Pull, steadily", strokes = 8, beat = 1.3, reach = 3, sound = "groan", says = line("Slow. Steady. Out of the mire, an inch at a time.") },
	-- episode 49: Nehemiah's wall, along the east side of the city
	{ id = "solrubble", group = "section", at = { 59, -16 }, object = "The heaps of rubbish", action = "Sort out the good stones", strokes = 4, reach = 3, sound = "dig", says = line("Burnt stone crumbles in your hands. You keep the sound ones.") },
	{ id = "solsetstone", group = "section", after = "solrubble", at = { 60.4, -12 }, object = "Your family's section of wall", action = "Set the stones", strokes = 4, reach = 3, sound = "hammer" },
	{ id = "solcore", group = "section", after = "solsetstone", at = { 60.4, -18 }, object = "The middle of the wall", action = "Fill the core with rubble", strokes = 4, reach = 3, sound = "dig", says = line("Higher every day. The whole wall is joined together, halfway up.") },
	{ id = "solheap", group = "guard", at = { 54, -24 }, object = "A stone for the wall, your spear in the other hand", action = "Take up the stone", hold = 0.6, reach = 3, sound = "dig", gives = "stone" },
	{ id = "solwallset", group = "guard", takes = "stone", at = { 60.4, -22 }, object = "The top of your section", action = "Set it, still holding the spear", hold = 1, reach = 3, sound = "hammer" },
	{ id = "solstandup", group = "reading", at = { 44, 4 }, object = "The book, opened", action = "Stand up with all the people", hold = 1, reach = 3, sound = "breath" },
	{ id = "solportion", group = "portions", at = { 40, 8 }, object = "A share of the feast", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "solfamily", group = "portions", takes = "bread", at = { 20, 32 }, object = "A family with nothing prepared", action = "Give them the portion", hold = 0.8, reach = 3, sound = "breath", says = line("They had nothing ready. Now there is enough for all of them.") },
	-- episode 51: the Passover pilgrims camp outside the city, and the three days' search
	{ id = "solskin", group = "camp", at = { -26, 32 }, object = "The water skins on the donkey", action = "Lift one down", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "solpot", group = "camp", takes = "water", at = { -20, 34 }, object = "The cooking pot", action = "Pour the water in", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "soltentup", group = "camp", at = { -24, 28 }, object = "The rolled tent", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "tent" },
	{ id = "solpitch", group = "camp", takes = "tent", at = { -16, 28 }, object = "A flat place for the tent", action = "Pitch it", strokes = 3, reach = 3, sound = "hammer" },
	{ id = "solask1", group = "search", at = { 46, 26 }, object = "A seller in the market", action = "Ask about the boy", hold = 1, reach = 3, sound = "breath", says = line("He shrugs. So many boys in town for the feast.") },
	{ id = "solask2", group = "search", after = "solask1", at = { 33, 32 }, object = "A lodging place", action = "Ask at the door", hold = 1, reach = 3, sound = "breath", says = line("No one of that name here. Try the temple: they say a boy is asking the teachers questions.") },
	{ id = "solask3", group = "search", after = "solask2", at = { 40, -20 }, object = "The colonnades of the temple courts", action = "Look among the teachers", hold = 1, reach = 3, sound = "breath" },
	-- episode 55: the upper room in a householder's house (MAT 26:18), and the high priest's courtyard
	{ id = "solfillj", group = "room", at = { 18, 30 }, object = "The water skin by the door", action = "Fill the jar", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "solbasin", group = "room", takes = "water", at = { 24, 31.2 }, object = "The basin, with a towel beside it", action = "Pour water in", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "solcushion", group = "room", at = { 20.6, 31.2 }, object = "The low tables and cushions", action = "Lay them out", strokes = 3, reach = 3, sound = "tap" },
	{ id = "sollamp", group = "room", at = { 27, 31.2 }, object = "The lamps", action = "Fill and set them out", hold = 1, reach = 3, sound = "tap" },
	{ id = "solloaves", group = "room", after = "solcushion", at = { 22.4, 29.6 }, object = "Bread without leaven", action = "Set it ready", hold = 0.8, reach = 3, sound = "rustle" },
	-- episode 57
	{ id = "solspice", group = "spices", at = { 20.4, 30.6 }, object = "The spices the women prepared", action = "Take them up, and a lamp", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "solbar", group = "door", at = { 3.4, 45 }, object = "The door", action = "Bar it", hold = 1, reach = 3, sound = "shut", says = line("Shut tight, for fear. Nobody goes out after dark.") },
	{ id = "sollamps2", group = "door", at = { -3, 45 }, object = "The lamps", action = "Light them", strokes = 3, beat = 1.2, reach = 3, sound = "breath" },
	-- episode 58
	{ id = "solinn", group = "lodging", at = { 34, 30 }, object = "A householder's door", action = "Ask for lodging", hold = 0.8, reach = 3, sound = "tap", says = line("He answers in Aramaic. You catch one word in three, but the hand on your shoulder means yes.") },
	{ id = "solbread2", group = "lodging", after = "solinn", at = { 48, 16 }, object = "A bread seller's basket", action = "Buy a loaf", hold = 0.8, reach = 3, sound = "tap", says = line("New wheat, from the harvest just in. You point and hold up a coin, and that is enough.") },
	{ id = "solbreak", group = "common", at = { 18, 40 }, object = "Bread on the table", action = "Break bread with them", hold = 1, reach = 3, sound = "rustle" },
	{ id = "solfood", group = "common", at = { 22.6, 39.8 }, object = "A basket of food", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "solwidow", group = "common", takes = "bread", at = { -24, 28 }, object = "A widow's door", action = "Leave the food with her", hold = 0.8, reach = 3, sound = "tap", says = line("She has no one to bring her anything. Now there is a whole house that will.") },
	{ id = "solsell", group = "common", at = { 46, 26 }, object = "A cloth merchant", action = "Sell your good cloak", hold = 1, reach = 3, sound = "tap" },
	{ id = "solshare", group = "common", after = "solsell", at = { 2, 46 }, object = "The money that is shared", action = "Lay yours with the rest", hold = 0.8, reach = 3, sound = "tap" },
	{ id = "solhour", group = "common", at = { 38, -26 }, object = "The court, at the hour of prayer", action = "Pray", hold = 2, reach = 4, sound = "breath" },
	-- episode 60
	{ id = "solletters", group = "letters", at = { 34, 24 }, object = "A leather case of sealed letters", action = "Take it", hold = 0.8, reach = 3, sound = "rustle", gives = "roll" },
	{ id = "solmules", group = "letters", takes = "roll", at = { 58, 6 }, object = "The mules for the road", action = "Pack the case and load up", hold = 1.4, reach = 3, sound = "rustle", says = line("A week's journey north, through Galilee and over the hills. Saul is already at the gate.") },
	-- episode 61
	{ id = "solvigil", group = "vigil", at = { 27, 31.2 }, object = "The lamps", action = "Keep them filled", strokes = 4, beat = 1.6, reach = 3, sound = "breath" },
	{ id = "solprayer", group = "vigil", at = { 20.6, 31.2 }, object = "Among those praying", action = "Pray with them", hold = 2.4, reach = 3, sound = "breath", says = line("All night. Nobody goes home.") },
	{ id = "solgatebar", group = "bar", at = { 22, 25.4 }, object = "The bar of the gate", action = "Lift it", hold = 1.2, reach = 3, sound = "shut" },
	-- episode 43: the watch on the wall
	{ id = "solwatch1", group = "rampart", at = { 63, 4 }, object = "The rampart by the gate", action = "Watch the camp", hold = 1.4, reach = 3, sound = "breath" },
	{ id = "solwatch2", group = "rampart", after = "solwatch1", at = { 63, 24 }, object = "The south corner of the wall", action = "Watch the camp", hold = 1.4, reach = 3, sound = "breath", says = line("Campfires from one end of the valley to the other.") },
	{ id = "solwatch3", group = "rampart", after = "solwatch2", at = { 63, -14 }, object = "The north corner", action = "Watch, and wait", hold = 2, reach = 3, sound = "breath" },
	{ id = "solduty", group = "duty", at = { Land.COURT[1] + 8, Land.COURT[2] + 4 }, object = "The gate of the court", action = "Stand your watch", hold = 2, reach = 3, sound = "breath" },
} :: { any }

Land.SETS = {
	crosses = { at = { -68, 0 }, draw = function(kit: any) -- three crosses on the hill (LUK 23:33), seen only from far off
		for k = -1, 1 do
			kit.add("Block", { 0.3, 4.4, 0.3 }, { k * 4, 2.2, 0 }, "timberDark")
			kit.add("Block", { 2.2, 0.26, 0.26 }, { k * 4, 3.6, 0 }, "timberDark")
		end
	end },
	tomb = { at = { -56, -14 }, draw = function(kit: any) -- "his own new tomb, which he had hewn out in the rock" (MAT 27:60)
		kit.add("Block", { 6, 5, 0.8 }, { 0, 2.5, -4 }, "rock", { collide = true }) -- hollow, so the linen inside can be seen
		kit.add("Block", { 2, 5, 4 }, { -2, 2.5, -2.4 }, "rock", { collide = true })
		kit.add("Block", { 2, 5, 4 }, { 2, 2.5, -2.4 }, "rock", { collide = true })
		kit.add("Block", { 2, 1.2, 3.4 }, { 0, 4.4, -2.1 }, "rock")
		kit.add("Block", { 2, 3.2, 0.6 }, { 0, 3.4, -0.7 }, "rock", { collide = true })
	end },
	stone = { at = { -56, -14 }, draw = function(kit: any) -- "a great stone to the door of the sepulchre"
		kit.add("Cylinder", { 0.6, 2.6, 2.6 }, { 0, 1.3, 0 }, "stoneDark", { axis = { 0, 0, 1 }, collide = true })
	end },
	rolled = { at = { -56, -14 }, draw = function(kit: any) -- "rolled back the stone from the door" (MAT 28:2)
		kit.add("Cylinder", { 0.6, 2.6, 2.6 }, { 2.6, 1.3, 0 }, "stoneDark", { axis = { 0, 0, 1 }, collide = true })
	end },
	linen = { at = { -56, -16.6 }, draw = function(kit: any) -- "the linen clothes lie, and the napkin ... wrapped together in a place by itself" (JHN 20:6-7)
		kit.add("Block", { 1.6, 0.12, 0.5 }, { -0.3, 0.06, 0 }, "white")
		kit.ball({ 0.3, 0.14, 0.24 }, { 0.9, 0.08, 0.2 }, "white")
	end },
	veil = { at = { Land.PORCH[1] - 1, Land.PORCH[2] }, draw = function(kit: any) -- "the veil of the temple" (MAT 27:51)
		kit.add("Block", { 0.1, 6, 6 }, { 0, 3, 0 }, "red")
	end },
	torn = { at = { Land.PORCH[1] - 1, Land.PORCH[2] }, draw = function(kit: any) -- "rent in twain from the top to the bottom"
		kit.add("Block", { 0.1, 6, 2.6 }, { 0, 3, -1.7 }, "red")
		kit.add("Block", { 0.1, 6, 2.6 }, { 0, 3, 1.7 }, "red")
	end },
	tables = { at = { 36, -26 }, draw = function(kit: any) -- "the tables of the moneychangers, and the seats of them that sold doves" (MAT 21:12)
		for k = 0, 3 do
			kit.add("Block", { 2, 0.8, 0.9 }, { -6 + k * 3.4, 0.4, 0 }, "timber", { collide = true })
			kit.ball({ 0.14, 0.05, 0.14 }, { -6.4 + k * 3.4, 0.84, 0.1 }, "gold")
			kit.ball({ 0.14, 0.05, 0.14 }, { -5.6 + k * 3.4, 0.84, -0.1 }, "silver")
		end
		for k = 0, 2 do
			kit.add("Block", { 0.9, 0.7, 0.7 }, { -5 + k * 4, 0.35, 2.6 }, "straw")
		end
	end },
	overturned = { at = { 36, -26 }, draw = function(kit: any) -- the tables over, the coins scattered; no one is hurt
		for k = 0, 3 do
			kit.add("Block", { 2, 0.9, 0.8 }, { -6 + k * 3.4, 0.45, 0.4 }, "timber")
		end
		for k = 0, 17 do
			kit.ball({ 0.14, 0.04, 0.14 }, { -7 + k * 0.8, 0.03, -0.8 + (k % 4) * 0.6 }, if k % 2 == 0 then "gold" else "silver")
		end
	end },
	tongues = { at = { 0, 40 }, draw = function(kit: any) -- "cloven tongues like as of fire, and it sat upon each of them" (ACT 2:3)
		for k = 0, 11 do
			local x, z = -3 + (k % 6) * 1.2, -1.6 + (k // 6) * 2.4
			kit.ball({ 0.18, 0.34, 0.18 }, { x, 2.5, z }, if k % 2 == 0 then "flame" else "flameLight")
		end
	end },
	upper = { at = { 0, 40 }, draw = function(kit: any) -- the room, shown as a story picture: low tables, cushions, lamps
		kit.add("Block", { 9, 0.2, 7 }, { 0, 0.1, 0 }, "plaster")
		kit.add("Block", { 9, 3, 0.3 }, { 0, 1.5, -3.5 }, "plaster", { collide = true })
		kit.add("Block", { 0.3, 3, 7 }, { -4.5, 1.5, 0 }, "plaster", { collide = true })
		kit.add("Block", { 0.3, 3, 7 }, { 4.5, 1.5, 0 }, "plaster", { collide = true })
		kit.add("Block", { 5, 0.4, 1.2 }, { 0, 0.4, -1 }, "timberDark")
		for k = 0, 3 do
			kit.ball({ 0.14, 0.2, 0.14 }, { -3 + k * 2, 2.2, -3.3 }, "flame")
		end
		kit.add("Cylinder", { 0.3, 0.7, 0.7 }, { 3.2, 0.25, 2 }, "brass", { axis = { 0, 1, 0 } }) -- the basin
	end },
	palace = { at = { -30, -6 }, draw = function(kit: any) -- the high priest's courtyard (MAT 26:58, 69): walls, a porch, a gate and a fire of coals
		kit.add("Block", { 14, 3, 0.6 }, { 0, 1.5, -7 }, "plaster", { collide = true })
		kit.add("Block", { 0.6, 3, 14 }, { -7, 1.5, 0 }, "plaster", { collide = true })
		kit.add("Block", { 5, 3, 0.6 }, { -4.5, 1.5, 7 }, "plaster", { collide = true })
		kit.add("Block", { 5, 3, 0.6 }, { 4.5, 1.5, 7 }, "plaster", { collide = true })
		kit.add("Block", { 6, 0.3, 3 }, { 0, 3.1, -5.4 }, "timberDark") -- the porch roof
		kit.add("Cylinder", { 0.3, 1.4, 1.4 }, { 2, 0.15, 0 }, "stoneDark", { axis = { 0, 1, 0 } })
		kit.ball({ 0.8, 0.4, 0.8 }, { 2, 0.4, 0 }, "flame")
	end },
	ruins = { at = { 62, 0 }, draw = function(kit: any) -- "the wall of Jerusalem also is broken down, and the gates thereof are burned" (NEH 1:3)
		for k = 0, 22 do
			local z = -44 + k * 4.2
			if math.abs(z - 10) > 5 then
				kit.add("Block", { 2.2, 0.5 + (k * 7 % 5) * 0.3, 3.6 }, { (k % 3) * 0.6 - 0.6, 0.4, z }, if k % 2 == 0 then "stone" else "stoneDark")
			end
		end
	end },
	rebuilt = { at = { 62, 0 }, draw = function(kit: any) -- "so the wall was finished" (NEH 6:15)
		for k = 0, 22 do
			local z = -44 + k * 4.2
			if math.abs(z - 10) > 5 then
				kit.add("Block", { 2.2, 5, 4.3 }, { 0, 2.5, z }, if k % 2 == 0 then "stone" else "plaster", { collide = true })
			end
		end
	end },
	pulpit = { at = { 48, -2 }, draw = function(kit: any) -- "a pulpit of wood, which they had made for the purpose" (NEH 8:4)
		kit.add("Block", { 3, 1.4, 2 }, { 0, 0.7, 0 }, "timber", { collide = true })
		kit.add("Block", { 0.8, 0.9, 0.5 }, { 0, 1.85, -0.4 }, "timberDark")
	end },
	cistern = { at = { -14, 22 }, draw = function(kit: any) -- the dungeon "wherein there was no water, but mire" (JER 38:6)
		kit.add("Cylinder", { 0.4, 3.4, 3.4 }, { 0, 0.2, 0 }, "stone", { axis = { 0, 1, 0 } })
		kit.add("Cylinder", { 0.42, 2.6, 2.6 }, { 0, 0.22, 0 }, "abyss", { axis = { 0, 1, 0 } })
	end },
	hearth = { at = { Land.SEAT[1] + 3, Land.SEAT[2] - 4 }, draw = function(kit: any) -- "a fire on the hearth burning before him" (JER 36:22)
		kit.add("Cylinder", { 0.5, 1.4, 1.4 }, { 0, 0.25, 0 }, "brickFired", { axis = { 0, 1, 0 } })
		kit.ball({ 0.7, 0.5, 0.7 }, { 0, 0.6, 0 }, "flame")
	end },
	burning = { at = { 30, 30 }, draw = function(kit: any) -- the city burning (JER 39:8): fire and smoke, no one shown hurt
		for k = 0, 13 do
			local x, z = -20 + (k % 7) * 7, -6 + (k // 7) * 14
			kit.ball({ 2.6, 2, 2.6 }, { x, 3.4, z }, if k % 2 == 0 then "flame" else "flameLight")
			kit.ball({ 3, 5, 3 }, { x + 0.6, 7, z }, "smoke")
		end
	end },
	assyria = { at = { 76, 20 }, draw = function(kit: any) -- the camp before the walls (2KI 18:17), seen from the wall
		for k = 0, 11 do
			kit.add("Block", { 2.4, 1.4, 2 }, { (k % 2) * 2.6 - 1.3, 0.7, -60 + k * 9 }, if k % 3 == 0 then "pitch" else "tent")
		end
	end },
	fires = { at = { 76, 20 }, draw = function(kit: any)
		for k = 0, 11 do
			kit.ball({ 0.5, 0.7, 0.5 }, { 1.6, 0.35, -56 + k * 9 }, "flame")
		end
	end },
	shrines = { at = { -56, -40 }, draw = function(kit: any) -- "an high place ... in the hill that is before Jerusalem" (11:7): small altars smoking, no figures
		for k = 0, 0 do
			Camp.altar(kit, 2, k + 20)
			kit.ball({ 1, 1.6, 1 }, { k * 0.1, 2.4, 0 }, "smoke")
			kit.ball({ 0.8, 1.4, 0.8 }, { k * 0.1 + 0.3, 3.8, 0 }, "smoke")
		end
	end },
	pieces = { at = { -52, 40 }, draw = function(kit: any) -- "rent it in twelve pieces" (11:30): only the pieces, on the grass
		for k = 0, 11 do
			local a = k * 0.52
			kit.add("Block", { 0.7, 0.03, 0.5 }, { math.cos(a) * (0.6 + k * 0.08), 0.02, math.sin(a) * (0.6 + k * 0.08) }, if k % 2 == 0 then "woolLight" else "cloth")
		end
	end },
	breach = { at = { 63, 47 }, draw = function(kit: any)
		for k = -3, 3 do
			if math.abs(k) > 1 then
				kit.add("Block", { 2.4, 3, 2 }, { k * 2.4, 1.5, 0 }, "stone", { collide = true })
			end
		end
	end },
	-- "the cloud filled the house of the LORD" (8:10): a cloud, nothing more.
	cloud = { at = Land.HOUSE, draw = function(kit: any)
		for k = 0, 13 do
			local a = k * 1.7
			kit.ball({ 6 - k * 0.2, 4, 6 - k * 0.2 }, { math.cos(a) * 4, 4 + k * 0.6, math.sin(a) * 3 }, "smoke")
		end
	end },
	smoke = { at = Land.ALTAR, draw = function(kit: any) -- the offerings (8:5): smoke above the court
		for k = 0, 6 do
			kit.ball({ 2 - k * 0.18, 1.6, 2 - k * 0.18 }, { 0.5 * math.sin(k), 2 + k * 1.6, 0 }, "smoke")
		end
	end },
	sword = { at = Land.SEAT, draw = function(kit: any) -- "they brought a sword before the king" (3:24), lying on a stand
		kit.add("Block", { 0.1, 0.04, 1 }, { 2, 0.82, -2 }, "silver")
		kit.add("Block", { 0.6, 0.8, 0.6 }, { 2, 0.4, -2 }, "timberDark")
	end },
	walls = { at = Land.HOUSE, draw = function(kit: any) -- the house while it is building (6:1-6)
		kit.add("Block", { 20, 3, 0.8 }, { 0, 1.5, -5.4 }, "plaster")
		kit.add("Block", { 20, 3, 0.8 }, { 0, 1.5, 5.4 }, "plaster")
		kit.add("Block", { 0.8, 3, 10 }, { -10.4, 1.5, 0 }, "plaster")
	end },
	house = { at = Land.HOUSE, draw = function(kit: any) -- the finished house (6:2-3, 7:21)
		kit.add("Block", { 20, 8, 10 }, { 0, 4, 0 }, "plaster", { collide = true })
		kit.add("Block", { 20.6, 0.5, 10.6 }, { 0, 8.25, 0 }, "timber")
		kit.add("Block", { 21, 0.3, 11 }, { 0, 8.6, 0 }, "gold")
		for k = 0, 5 do -- the side chambers (6:5)
			kit.add("Block", { 3, 4, 2 }, { -7.5 + k * 3, 2, 6 }, "stone", { collide = true })
			kit.add("Block", { 3, 4, 2 }, { -7.5 + k * 3, 2, -6 }, "stone", { collide = true })
		end
		kit.add("Block", { 4, 9, 10 }, { 10, 4.5, 0 }, "stone", { collide = true }) -- the porch
		kit.add("Block", { 0.4, 6, 3 }, { 12.1, 3, 0 }, "gold")
		for _, s in { -1, 1 } do -- the two pillars
			kit.add("Cylinder", { 7, 1, 1 }, { 13.2, 3.5, s * 3.4 }, "brass", { axis = { 0, 1, 0 } })
			kit.ball({ 1.5, 1.2, 1.5 }, { 13.2, 7.4, s * 3.4 }, "brass")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Altar", Land.ALTAR[1], Land.ALTAR[2], 0.2) -- "the brasen altar" (8:64)
	kit.add("Block", { 4, 2.2, 4 }, { 0, 1.1, 0 }, "brass", { collide = true })
	start("Sea", Land.ALTAR[1] - 4, Land.ALTAR[2] + 7, 0.2) -- "a molten sea" (7:23)
	kit.add("Cylinder", { 1.4, 4, 4 }, { 0, 1.6, 0 }, "brass", { axis = { 0, 1, 0 } })
	kit.add("Cylinder", { 0.1, 3.6, 3.6 }, { 0, 2.32, 0 }, "water", { axis = { 0, 1, 0 } })
	for k = 0, 39 do -- the court wall, with a way in on the east
		local t = k / 40
		local x = if t < 0.5 then -4 + t * 2 * 52 else 48 - (t - 0.5) * 2 * 52
		local z = if t < 0.5 then -44 else -14
		if math.abs(x - 40) > 2.4 then
			start("CourtWall", x, z, 0.4)
			kit.add("Block", { 2.7, 2.2, 1 }, { 0, 1.1, 0 }, "stone", { collide = true })
		end
	end
	start("Seat", Land.SEAT[1], Land.SEAT[2], 0.2) -- the king's seat, under a canopy
	kit.add("Block", { 6, 0.6, 4 }, { 0, 0.3, 0 }, "stone", { collide = true })
	kit.add("Block", { 1.4, 1.6, 1.2 }, { 0, 1.4, -1 }, "gold")
	kit.add("Block", { 6, 0.2, 4 }, { 0, 4.2, 0 }, "redPale")
	for _, c in { { -2.8, -1.8 }, { 2.8, -1.8 }, { -2.8, 1.8 }, { 2.8, 1.8 } } do
		kit.rod({ c[1], 0, c[2] }, { c[1], 4.2, c[2] }, 0.12, "timberDark")
	end
	start("Gibeon", Land.GIBEON[1], Land.GIBEON[2], 0.2) -- the altar on the high place (3:4)
	Camp.altar(kit, 4, 3)
	start("Store", Land.STORE[1], Land.STORE[2])
	kit.add("Block", { 8, 3.4, 5 }, { 0, 1.7, 0 }, "brickFired", { collide = true })
	kit.add("Block", { 1.6, 2.4, 0.2 }, { 0, 1.2, -2.55 }, "timberDark")
	for _, s in { -1, 1 } do -- the east gate
		start("Gate", Land.GATE[1], Land.GATE[2] + s * 3.2, 0.4)
		kit.add("Block", { 3, 5, 2.4 }, { 0, 2.5, 0 }, "stoneDark", { collide = true })
	end
	for k = 0, 9 do -- houses of the city
		local x, z = 14 + (k % 5) * 9, 36 + (k // 5) * 8
		start("Homes" .. k % 3, x, z, 0.2)
		kit.add("Block", { 5, 3, 4.6 }, { 0, 1.5, 0 }, if k % 2 == 0 then "plaster" else "brickFired", { collide = true })
	end
	for k = 0, 7 do -- the quarry: blocks lying ready
		start("Quarry", Q[1] - 4 + (k % 4) * 3, Q[2] - 6 + (k // 4) * 3, 0.2)
		kit.add("Block", { 2.4, 1.2, 1.6 }, { 0, 0.6, 0 }, if k % 2 == 0 then "stone" else "plaster", { collide = true })
	end
	for i = 0, 13 do
		local x, z = -70 + i * 11, if i % 2 == 0 then 52 else -50
		start("Olives" .. i % 3, x, z, 0.2)
		Camp.tamarisk(kit, 0.8, i + 80)
	end
	for i = 1, 40 do
		local x, z = -75 + i * 37 % 140, 30 + i * 23 % 20
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -240, 160, 18, 4, { "grass", "rock" })
	kit.mountain(250, 0, 0, 150, 24, 8, { "rock", "grass" })

	start("Return", 40, 30)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 120 }, { 80, 0, 1, 120 }, { 0, 58, 164, 1 }, { 0, -58, 164, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
