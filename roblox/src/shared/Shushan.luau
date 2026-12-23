--!strict
-- "Shushan the palace" (EST 1:2, NEH 1:1), drawn close together: a hall of tall
-- columns topped with double bull heads, walls of glazed brick, the king's gate
-- where the officials sit (EST 2:19), the house of the women (2:8), the inner
-- court with the throne (5:1), a garden (7:7), the scribes' room (3:12, 8:9) and a
-- street of the city. The columns and glazed brick follow what has been dug up
-- at Susa; the layout is Creative reconstruction. Pure, in metres; +X is east,
-- +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Shushan"
Land.ORIGIN = { 2100, 11700 }
Land.GROUND = 117
Land.BLOCKS = 8
Land.THRONE = { 30, -20 } -- the king on his throne, facing south across the inner court
Land.COURT = { 30, -8 } -- the inner court
Land.DOOR = { 30, 2 } -- the doorway of the inner court
Land.GATE = { 0, 20 } -- the king's gate
Land.WOMEN = { -30, -10 } -- the house of the women
Land.QUEEN = { -10, -24 } -- the queen's house, where her banquet is laid
Land.GARDEN = { 54, -24 }
Land.SCRIBES = { 50, 10 }
Land.STREET = { -20, 40 }

Land.PLACES = {
	shugate = { at = { 4, 26 }, face = Land.GATE },
	shuwomen = { at = { -30, -2 }, face = Land.WOMEN },
	shuqueen = { at = { -10, -16 }, face = Land.QUEEN },
	shudoor = { at = { 30, 6 }, face = Land.THRONE },
	shucourt = { at = { 30, -2 }, face = Land.THRONE },
	shustreet = { at = { -14, 44 }, face = Land.STREET },
	shuscribes = { at = { 50, 16 }, face = Land.SCRIBES },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local mound = 2 * (1 - smooth((z + 4) / 30)) -- the palace stands on its mound to the north
	local rough = 0.15 * math.sin(x * 0.08) * math.cos(z * 0.07)
	return math.clamp(2 + mound + rough, 0.6, 5)
end
function Land.kind(x: number, z: number, height: number): string
	if z < 6 and x > -44 and x < 66 then
		return "Limestone" -- the paved courts
	end
	return if z > 30 then "Ground" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local W, Q, G, SC = Land.WOMEN, Land.QUEEN, Land.GATE, Land.SCRIBES
Land.SPOTS = {
	-- episode 48
	{ id = "shuwell", group = "women", at = { W[1] - 6, W[2] + 8 }, object = "The water jar in the court", action = "Fill a jug", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "shubath", group = "women", takes = "water", at = { W[1] + 2, W[2] + 5 }, object = "The basins where the maidens wash", action = "Pour the water in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "shubread", group = "women", at = { W[1] + 6, W[2] + 8 }, object = "A basket of bread from the kitchens", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "shumaids", group = "women", takes = "bread", at = { W[1] - 2, W[2] + 5 }, object = "The maidens' table", action = "Set it down", hold = 0.6, reach = 3, sound = "tap", says = line("Every day an older man walks past the court and asks after one young woman.") },
	{ id = "shuread", group = "decree", at = { Land.STREET[1] + 4, Land.STREET[2] + 2 }, object = "The decree, posted in the street", action = "Read it", hold = 1.6, reach = 3, sound = "sigh", says = line("People stand reading it, white-faced. Nobody understands why.") },
	{ id = "shuclothes", group = "clothes", at = { Q[1] + 4, Q[2] + 6 }, object = "Clean raiment from the queen", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "cloth" },
	{ id = "shumordecai", group = "clothes", takes = "cloth", at = { G[1] + 1.5, G[2] + 4 }, object = "Mordecai, in sackcloth at the gate", action = "Offer him the clothes", hold = 1, reach = 3, sound = "sigh", gives = "cloth", says = line("He will not take them.") },
	{ id = "shureturn", group = "clothes", takes = "cloth", at = { Q[1] + 2, Q[2] + 6 }, object = "The queen's door", action = "Bring them back", hold = 0.6, reach = 3, sound = "shut" },
	{ id = "shucopy", group = "copy", at = { G[1] - 1.5, G[2] + 4 }, object = "The copy of the decree, from Mordecai", action = "Take it to the queen", hold = 0.8, reach = 3, sound = "rustle", gives = "roll" },
	{ id = "shugive", group = "copy", takes = "roll", at = { Q[1] - 2, Q[2] + 6 }, object = "Hatach, at the queen's door", action = "Hand it over", hold = 0.6, reach = 3, sound = "tap" },
	{ id = "shufast", group = "fast", at = { Q[1], Q[2] + 7 }, object = "Three days without food or drink", action = "Wait and pray with the maidens", strokes = 3, beat = 3, reach = 3, sound = "breath", says = line("No bread. No water. The days go very slowly.") },
	{ id = "shucouch", group = "banquet", at = { Q[1] - 3, Q[2] + 4 }, object = "The low couches", action = "Set them out", hold = 1, reach = 3, sound = "tap" },
	{ id = "shucups", group = "banquet", at = { Q[1], Q[2] + 4 }, object = "The cups of wine", action = "Set them out", hold = 0.8, reach = 3, sound = "tap" },
	{ id = "shudishes", group = "banquet", at = { Q[1] + 3, Q[2] + 4 }, object = "The dishes", action = "Lay them ready", hold = 0.8, reach = 3, sound = "tap" },
	{ id = "shuletters", group = "letters", at = { SC[1] + 2, SC[2] + 4 }, object = "The new letter", action = "Copy it in another tongue", strokes = 6, reach = 3, sound = "tap", says = line("The same words, in script after script, for every people in its own language.") },
	{ id = "shupack", group = "letters", after = "shuletters", at = { SC[1] - 2, SC[2] + 4 }, object = "The sealed letters", action = "Pack them in the saddle bags", hold = 1, reach = 3, sound = "rustle", gives = "bags" },
	{ id = "shurider", group = "letters", takes = "bags", at = { G[1] + 8, G[2] + 9 }, object = "A rider at the gate", action = "Hand them up", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "shugift1", group = "purim", at = { Land.STREET[1] - 2, Land.STREET[2] - 4 }, object = "A basket of food for the feast", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "shugift2", group = "purim", takes = "bread", at = { Land.STREET[1] + 10, Land.STREET[2] + 3 }, object = "A neighbour's door", action = "Leave the gift", hold = 0.6, reach = 3, sound = "shut" },
	{ id = "shugift3", group = "purim", after = "shugift2", at = { Land.STREET[1] - 8, Land.STREET[2] + 4 }, object = "A poor widow in the street", action = "Give her a share", hold = 0.8, reach = 3, sound = "breath", says = line("She laughs out loud. Everyone in the street is laughing today.") },
} :: { any }

Land.SETS = {
	sackcloth = { at = { G[1] + 2, G[2] + 1 }, draw = function(kit: any) -- ashes on the ground by the gate (4:1)
		kit.add("Cylinder", { 0.04, 1.6, 1.6 }, { 0, 0.02, 0 }, "stoneDark", { axis = { 0, 1, 0 } })
	end },
	feast = { at = Land.STREET, draw = function(kit: any) -- "a day of feasting and gladness" (9:19): booths and lamps along the street
		for k = 0, 5 do
			kit.rod({ -12 + k * 5, 0, -3 }, { -12 + k * 5, 2.4, -3 }, 0.06, "timber")
			kit.add("Block", { 4.6, 0.06, 0.6 }, { -10 + k * 5, 2.4, -3 }, if k % 2 == 0 then "red" else "yellow")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for row = 0, 2 do -- the hall of columns behind the throne, double bull heads on top
		for k = 0, 4 do
			start("Columns", Land.THRONE[1] - 12 + k * 6, Land.THRONE[2] - 6 - row * 6, 0.2)
			kit.add("Cylinder", { 9, 0.8, 0.8 }, { 0, 4.5, 0 }, "plaster", { axis = { 0, 1, 0 }, collide = true })
			kit.add("Block", { 2.2, 0.8, 0.8 }, { 0, 9.4, 0 }, "timberDark")
			kit.ball({ 0.6, 0.6, 0.7 }, { -1, 9.6, 0 }, "timberDark")
			kit.ball({ 0.6, 0.6, 0.7 }, { 1, 9.6, 0 }, "timberDark")
		end
	end
	start("Throne", Land.THRONE[1], Land.THRONE[2] - 1.4, 0.2)
	kit.add("Block", { 3, 0.4, 2.4 }, { 0, 0.2, 0 }, "gold", { collide = true })
	kit.add("Block", { 1.4, 2.4, 0.3 }, { 0, 1.6, -0.8 }, "gold")
	for _, s in { -1, 1 } do -- the walls of the inner court, glazed brick
		start("CourtWall", Land.COURT[1] + s * 9, Land.COURT[2] - 4, 0.3)
		kit.add("Block", { 1, 4, 24 }, { 0, 2, 0 }, "doorBlue", { collide = true })
		for k = 0, 4 do
			kit.add("Block", { 0.06, 0.8, 1.6 }, { -s * 0.53, 2.6, -8 + k * 4 }, if k % 2 == 0 then "yellow" else "white")
		end
	end
	for _, s in { -1, 1 } do -- the court's south wall, with the doorway
		start("CourtWall", Land.DOOR[1] + s * 5.5, Land.DOOR[2] + 0.4, 0.3)
		kit.add("Block", { 7, 4, 1 }, { 0, 2, 0 }, "doorBlue", { collide = true })
	end
	for _, s in { -1, 1 } do -- the king's gate
		start("Gate", G[1] + s * 3.4, G[2], 0.3)
		kit.add("Block", { 2.4, 7, 4 }, { 0, 3.5, 0 }, "brickFired", { collide = true })
		kit.add("Block", { 2.42, 0.8, 4.02 }, { 0, 5.6, 0 }, "doorBlue")
	end
	start("Bench", G[1] - 5, G[2] + 3, 0.1) -- where the officials sit in the gate
	kit.add("Block", { 4, 0.5, 0.8 }, { 0, 0.25, 0 }, "stone", { collide = true })
	start("Women", W[1], W[2], 0.2)
	Houses.house(kit, 12, 6, 3.4, "doorBlue", 181)
	start("Queen", Q[1], Q[2], 0.2)
	Houses.house(kit, 8, 5, 3.4, "doorBlue", 182)
	start("Scribes", SC[1], SC[2], 0.2)
	Houses.house(kit, 7, 4, 3, "timber", 183)
	for i = 0, 11 do -- the garden of the palace
		start("Garden" .. i % 3, Land.GARDEN[1] - 8 + (i % 4) * 5, Land.GARDEN[2] - 6 + (i // 4) * 5, 0.2)
		if i % 2 == 0 then
			EdenPlants.draw.palm(kit, 0.9, i + 31)
		else
			Camp.tamarisk(kit, 0.6, i + 31)
		end
	end
	for k = 0, 11 do -- houses of the city
		local x, z = -50 + (k % 6) * 9, 34 + (k // 6) * 14
		start("Homes" .. k % 3, x, z, 0.2)
		Houses.house(kit, 5, 4, 3, if k % 2 == 0 then "plaster" else "bark", 190 + k)
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -220, 150, 22, 6, { "rock", "sand" })

	start("Return", 10, 26)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -70, 0, 1, 140 }, { 76, 0, 1, 140 }, { 0, 66, 146, 1 }, { 0, -60, 146, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
