--!strict
-- The road of 2 Samuel 6, drawn close together: the house of Abinadab "in the hill"
-- at Baale of Judah in the west (2SA 6:3), the road down past "Nachon's
-- threshingfloor" (6:6) and the house of Obed-edom the Gittite (6:10), and in the
-- east Jebus, "the strong hold of Zion" (5:7), on its narrow ridge above the spring,
-- with David's house of cedar (5:11) and the tent pitched for the ark (6:17). The
-- distances are shortened: Creative reconstruction. Pure, in metres; +X is east,
-- +Z south.

local Camp = require("./Camp")
local Houses = require("./Houses")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Zion"
Land.ORIGIN = { 2100, 10100 }
Land.GROUND = 104
Land.BLOCKS = 16
Land.ABINADAB = { -60, -6 } -- "the house of Abinadab that was in Gibeah" (6:3)
Land.NACHON = { -20, 4 } -- the threshing floor where the oxen shook it (6:6)
Land.OBED = { 4, 14 } -- the house of Obed-edom (6:10)
Land.GATE = { 34, 2 } -- the gate of the city of David
Land.TENT = { 50, -4 } -- "the tabernacle that David had pitched for it" (6:17)
Land.PALACE = { 58, 8 } -- David's house of cedar (5:11)
Land.SPRING = { 44, 26 } -- the spring under the east of the ridge
Land.ROAD = { { -54, -2 }, { -38, 2 }, { -20, 4 }, { -4, 8 }, { 8, 10 }, { 22, 6 }, { 34, 2 }, { 44, -2 } }

Land.PLACES = {
	zionfar = { at = { 20, 34 }, face = { 50, 0 } },
	zionabinadab = { at = { -54, 0 }, face = Land.ABINADAB },
	zionroad = { at = { -30, 8 }, face = Land.NACHON },
	zionobed = { at = { 8, 20 }, face = Land.OBED },
	ziongate = { at = { 28, 6 }, face = Land.GATE },
	ziontent = { at = { 46, 2 }, face = Land.TENT },
	zionpalace = { at = { 52, 14 }, face = Land.PALACE },
	zionspring = { at = { 40, 30 }, face = Land.SPRING },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function bump(x: number, z: number, at: { number }, r: number, h: number): number
	return h * (1 - smooth(math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / r))
end
function Land.height(x: number, z: number): number
	local ridge = 9 * (1 - smooth(math.abs(z - 2) / 22)) * smooth((x - 20) / 18) -- Zion's ridge
	local west = bump(x, z, Land.ABINADAB, 22, 7)
	local valley = -2 * (1 - smooth(math.abs(z - 34) / 10)) -- the valley under the spring
	local rough = 0.4 * math.sin(x * 0.1) * math.cos(z * 0.09)
	return math.clamp(2 + ridge + west + valley + rough, 0.6, 15)
end
function Land.kind(x: number, z: number, height: number): string
	if (x - Land.SPRING[1]) ^ 2 + (z - Land.SPRING[2]) ^ 2 < 30 then
		return "LeafyGrass"
	end
	return if height > 9 then "Limestone" elseif height > 6 then "Rock" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "zioncymbals", group = "cymbals", at = { Land.ROAD[2][1], Land.ROAD[2][2] + 2 }, object = "Your cymbals", action = "Keep time", strokes = 12, beat = 0.8, reach = 40, sound = "clap" },
	{ id = "zionfield", group = "obed", at = { Land.OBED[1] - 6, Land.OBED[2] + 6 }, object = "Obed-edom's field", action = "Look at the grain", hold = 1, reach = 3, sound = "rustle", says = line("The heaviest heads of barley in the valley. His neighbours keep coming to look.") },
	{ id = "zionflock", group = "obed", at = { Land.OBED[1] + 8, Land.OBED[2] + 4 }, object = "Obed-edom's flock", action = "Count the new lambs", hold = 1, reach = 3, sound = "bleat" },
	{ id = "zionhouse", group = "obed", at = { Land.OBED[1] + 2, Land.OBED[2] - 3 }, object = "Obed-edom's household", action = "Greet them", hold = 1, reach = 3.4, sound = "rustle", says = line("Three months, and his house is full of laughing. Nobody quite says why, but everyone knows.") },
	{ id = "zionstave", group = "stave", at = { Land.OBED[1] + 4, Land.OBED[2] - 6 }, object = "A stave of the ark", action = "Take your place at it", hold = 1, reach = 2.6, sound = "breath", says = line("The wood of the stave on your shoulder. You do not touch the ark itself.") },
	{ id = "zionbasket", group = "share", at = { Land.TENT[1] - 4, Land.TENT[2] + 6 }, object = "The baskets of the feast", action = "Take a basket", hold = 0.8, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "zionshare1", group = "share", at = { Land.TENT[1] - 10, Land.TENT[2] + 10 }, object = "A family from Judah", action = "Give bread, meat and wine", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "zionshare2", group = "share", at = { Land.TENT[1] - 14, Land.TENT[2] + 4 }, object = "An old woman with a stick", action = "Give bread, meat and wine", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "zionshare3", group = "share", takes = "bread", at = { Land.TENT[1] - 6, Land.TENT[2] + 14 }, object = "Some children", action = "Give the last of it", hold = 0.8, reach = 3, sound = "rustle" },
	-- episode 37, in David's house
	{ id = "zionwater", group = "chores", at = { Land.PALACE[1] - 7, Land.PALACE[2] - 6.4 }, object = "The cistern in the court", action = "Draw water for the palace", hold = 0.8, reach = 3, sound = "rustle", gives = "water" },
	{ id = "zionjar", group = "chores", takes = "water", at = { Land.PALACE[1] + 3, Land.PALACE[2] - 6.2 }, object = "The palace water jars", action = "Pour it in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "zionsweep", group = "chores", at = { Land.PALACE[1] - 3, Land.PALACE[2] - 5 }, object = "The court", action = "Sweep", strokes = 5, reach = 3, sound = "rustle", says = line("They say the army is still at Rabbah. The court is very quiet with them gone.") },
	{ id = "ziongatemsg", group = "chores", at = { Land.GATE[1] + 2, Land.GATE[2] }, object = "The gate", action = "Take the message to the gatekeeper", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "ziondoor", group = "nathan", at = { Land.PALACE[1] + 1, Land.PALACE[2] - 4.6 }, object = "The door of the hall", action = "Show the prophet in", hold = 1, reach = 3, sound = "shut" },
	{ id = "ziontray", group = "tray", at = { Land.PALACE[1] - 1, Land.PALACE[2] - 4.8 }, object = "The tray of bread", action = "Set it down beside him, again", strokes = 7, beat = 1.6, reach = 3, sound = "sigh", says = line("Every day the tray comes back untouched.") },
	{ id = "zionbread", group = "bread", at = { Land.PALACE[1] - 1.4, Land.PALACE[2] - 4.8 }, object = "The table", action = "Set bread before him", hold = 1, reach = 3, sound = "rustle" },
	{ id = "ziongifts", group = "gifts", at = { Land.PALACE[1] + 4, Land.PALACE[2] - 4.6 }, object = "The house of the new mother", action = "Bring the basket of gifts", hold = 1, reach = 3.4, sound = "rustle", says = line("Someone is laughing inside, and a baby is crying the good kind of crying.") },
	-- episode 43: Hezekiah's water works (2CH 32:3-4, 30)
	{ id = "zionstop1", group = "stop", at = { Land.SPRING[1] - 14, Land.SPRING[2] + 6 }, object = "A spring outside the walls", action = "Fill it with stones and earth", strokes = 5, reach = 3, sound = "dig" },
	{ id = "zionstop2", group = "stop", at = { Land.SPRING[1] + 16, Land.SPRING[2] + 8 }, object = "The brook", action = "Dam it and cover it", strokes = 5, reach = 3, sound = "dig", says = line("When the Assyrians come, let them find nothing to drink.") },
	{ id = "ziontunnel", group = "tunnel", at = { Land.SPRING[1], Land.SPRING[2] - 2 }, object = "The rock face, by lamplight", action = "Chip forward, and listen", strokes = 12, beat = 1.1, reach = 3, sound = "hammer", says = line("Tap. Tap. Then, faint through the rock ahead, another pick answering.") },
	{ id = "ziontune", group = "tune", at = { Land.TENT[1] + 4, Land.TENT[2] + 4 }, object = "Your cymbals", action = "Tune them in the dusk", hold = 2, reach = 3, sound = "clap" },
} :: { any }

Land.SETS = {
	smoke = { at = { 14, 8 }, draw = function(kit: any) -- the offerings by the road (6:13): smoke only
		for k = 0, 5 do
			kit.ball({ 1.4 - k * 0.15, 1.2, 1.4 - k * 0.15 }, { 0.4 * math.sin(k), 1 + k * 1.3, 0 }, "smoke")
		end
	end },
	parable = { at = { -40, 26 }, draw = function(kit: any) -- the poor man's hut, in Nathan's story (2SA 12:3)
		kit.add("Block", { 3, 2, 3 }, { 0, 1, 0 }, "clod", { collide = true })
		kit.add("Block", { 3.4, 0.3, 3.4 }, { 0, 2.1, 0 }, "straw")
	end },
	tent = { at = Land.TENT, draw = function(kit: any)
		Camp.tent(kit, 40)
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for i = 1, #Land.ROAD - 1 do -- the road
		local a, b = Land.ROAD[i], Land.ROAD[i + 1]
		local n = math.max(1, math.floor(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) / 3))
		for k = 0, n - 1 do
			local t = k / n
			start("Road", a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, 0.1)
			kit.add("Block", { 3.2, 0.1, 3.2 }, { 0, 0.05, 0 }, "clod")
		end
	end
	start("Abinadab", Land.ABINADAB[1], Land.ABINADAB[2], 0.2)
	Houses.house(kit, 4.6, 3.8, 2.6, "doorBlue", 7)
	start("Obededom", Land.OBED[1], Land.OBED[2], 0.2)
	Houses.house(kit, 4.4, 3.6, 2.6, "red", 12)
	start("Nachon", Land.NACHON[1], Land.NACHON[2], 0.1) -- a threshing floor
	kit.add("Cylinder", { 0.16, 7, 7 }, { 0, 0.08, 0 }, "clod", { axis = { 0, 1, 0 } })
	for k = 0, 47 do -- the walls of the city of David, around the top of the ridge
		local a = k / 48 * math.pi * 2
		local x, z = 54 + math.cos(a) * 20, 2 + math.sin(a) * 12
		if math.abs(x - Land.GATE[1]) > 1 or math.abs(z - Land.GATE[2]) > 2.4 then
			start("Wall", x, z, 0.4)
			kit.add("Block", { 2.4, 4, 2.4 }, { 0, 2, 0 }, if k % 3 == 0 then "stoneDark" else "stone", { collide = true })
		end
	end
	for _, s in { -1, 1 } do -- the gate towers
		start("Gate", Land.GATE[1], Land.GATE[2] + s * 3, 0.4)
		kit.add("Block", { 3, 5, 2 }, { 0, 2.5, 0 }, "stoneDark", { collide = true })
	end
	start("Palace", Land.PALACE[1], Land.PALACE[2], 0.3) -- "cedar trees, and carpenters, and masons" (5:11)
	kit.add("Block", { 10, 4, 7 }, { 0, 2, 0 }, "plaster", { collide = true })
	kit.add("Block", { 10.6, 0.4, 7.6 }, { 0, 4.2, 0 }, "timberDark")
	for k = 0, 4 do
		kit.add("Block", { 0.3, 0.3, 7.8 }, { -4 + k * 2, 4.5, 0 }, "timber")
	end
	kit.add("Block", { 1.6, 2.6, 0.2 }, { 0, 1.3, -3.55 }, "timberDark")
	start("Cistern", Land.PALACE[1] - 7, Land.PALACE[2] - 5.4, 0.2) -- a cistern in the court (Creative reconstruction), so water is near the house
	kit.add("Cylinder", { 0.6, 1.4, 1.4 }, { 0, 0.3, 0 }, "stone", { axis = { 0, 1, 0 }, collide = true })
	kit.add("Cylinder", { 0.62, 1, 1 }, { 0, 0.31, 0 }, "abyss", { axis = { 0, 1, 0 } })
	for k = 0, 8 do -- houses of the city
		local a = k * 0.8
		start("Homes" .. k % 3, 54 + math.cos(a) * 12, 2 + math.sin(a) * 6, 0.2)
		kit.add("Block", { 4, 2.6, 4 }, { 0, 1.3, 0 }, if k % 2 == 0 then "plaster" else "brickFired", { collide = true })
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2], 0.3)
	kit.add("Cylinder", { 0.14, 2.4, 2.4 }, { 0, 0.07, 0 }, "water", { axis = { 0, 1, 0 } })
	kit.ball({ 2, 1.4, 1 }, { 0, 0.7, -1.8 }, "abyss")
	for i = 0, 17 do -- olives and terraces
		local x, z = -70 + i * 6.5, (if i % 2 == 0 then 22 else -20) + (i % 3) * 4
		start("Olives" .. i % 3, x, z, 0.2)
		Camp.tamarisk(kit, 0.8, i + 60)
	end
	for i = 1, 50 do
		local x, z = -75 + i * 37 % 140, -40 + i * 23 % 80
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -230, 160, 20, 4, { "grass", "rock" })
	kit.mountain(240, 0, 0, 140, 24, 8, { "rock", "grass" }) -- the mount of Olives

	start("Return", -50, 2)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -82, 0, 1, 100 }, { 82, 0, 1, 100 }, { 0, 46, 164, 1 }, { 0, -46, 164, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
