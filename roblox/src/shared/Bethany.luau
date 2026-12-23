--!strict
-- Bethany, "nigh unto Jerusalem, about fifteen furlongs off" (JHN 11:18), on the
-- far side of the Mount of Olives, drawn close together: the house of Martha and
-- Mary with its courtyard, the player's family's house next door, the tomb, "a
-- cave, and a stone lay upon it" (11:38), and over the ridge to the west the road
-- down from Bethphage (MAT 21:1) and Gethsemane's olive grove with its oil press
-- (MAT 26:36). Rolling-stone and bench tombs, houses and the press follow the
-- period guide; the layout is Creative reconstruction. Pure, in metres; +X is
-- east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Bethany"
Land.ORIGIN = { 1300, 12500 }
Land.GROUND = 125
Land.BLOCKS = 14
Land.MARTHA = { 20, 0 } -- the house of Martha and Mary; its courtyard opens west
Land.HOME = { 12, 12 } -- the player's family
Land.TOMB = { 46, -14 } -- the cave's mouth, facing west
Land.ROAD = 4 -- the road over the Mount of Olives runs along z = 4
Land.RIDGE = { -16, 0 } -- the top of the Mount of Olives
Land.GARDEN = { -46, -18 } -- Gethsemane
Land.PRESS = { -40, -24 }

Land.PLACES = {
	betcourt = { at = { 12, 0 }, face = Land.MARTHA },
	bethome = { at = { 10, 16 }, face = Land.HOME },
	bettomb = { at = { 38, -12 }, face = Land.TOMB },
	betroad = { at = { -30, 6 }, face = { 0, 4 } },
	betridge = { at = { -20, 6 }, face = { -60, 0 } },
	betgarden = { at = { -36, -12 }, face = Land.GARDEN },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local ridge = 10 * (1 - smooth(math.abs(x - Land.RIDGE[1]) / 34)) -- the Mount of Olives
	local hill = 6 * smooth((x - 34) / 14) * (1 - smooth((z + 14) / 20)) -- the rise the tomb is cut into
	local rough = 0.3 * math.sin(x * 0.11) * math.cos(z * 0.13)
	return math.clamp(2 + ridge + hill + rough, 0.6, 14)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - Land.ROAD) < 1.6 then
		return "Ground"
	elseif x > 40 and z < -6 then
		return "Limestone"
	end
	return if height > 9 then "Rock" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local M, H, T = Land.MARTHA, Land.HOME, Land.TOMB
Land.SPOTS = {
	-- episode 54
	{ id = "betwater", group = "help", at = { H[1] - 4, H[2] - 5 }, object = "Your family's water jar", action = "Fill a jug", hold = 0.6, reach = 3, sound = "rustle", gives = "water" },
	{ id = "betpour", group = "help", takes = "water", at = { M[1] - 6, M[2] + 3 }, object = "The jar in Martha's courtyard", action = "Pour it in", hold = 0.6, reach = 3, sound = "rustle", says = line("From inside, a cough, and someone speaking softly. Lazarus is no better.") },
	{ id = "betsweep", group = "help", after = "betpour", at = { M[1] - 7, M[2] - 2 }, object = "The courtyard", action = "Sweep it", strokes = 4, reach = 3, sound = "rustle" },
	{ id = "betbread", group = "mourners", at = { H[1] - 1, H[2] - 5 }, object = "Bread your mother baked", action = "Take it up", hold = 0.6, reach = 3, sound = "rustle", gives = "bread" },
	{ id = "betgive", group = "mourners", takes = "bread", at = { M[1] - 6, M[2] - 2.6 }, object = "The house full of visitors", action = "Bring the bread in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "betsit", group = "mourners", after = "betgive", at = { M[1] - 8, M[2] + 1 }, object = "The family", action = "Sit with them a while", hold = 2.4, reach = 3, sound = "sigh", says = line("Nobody says much. Four days now.") },
	{ id = "betlamps", group = "mourners", after = "betsit", at = { M[1] - 7, M[2] + 2.4 }, object = "The lamps", action = "Keep them lit", strokes = 3, beat = 1.4, reach = 3, sound = "breath" },
	{ id = "betlever", group = "stone", at = { T[1] - 3, T[2] - 2 }, object = "A pole under the edge of the stone", action = "Lever it with the other men", strokes = 5, beat = 1.1, reach = 3, sound = "groan" },
	{ id = "betshift", group = "stone", after = "betlever", at = { T[1] - 3, T[2] + 2 }, object = "The heavy stone", action = "Push it aside together", strokes = 5, beat = 1.1, reach = 3, sound = "groan" },
	{ id = "bethands", group = "loose", at = { T[1] - 4.4, T[2] - 0.8 }, object = "The grave clothes on his hands", action = "Loose them", hold = 1.2, reach = 3, sound = "rustle" },
	{ id = "betfeet", group = "loose", after = "bethands", at = { T[1] - 4.4, T[2] + 0.8 }, object = "The grave clothes on his feet", action = "Loose them", hold = 1.2, reach = 3, sound = "rustle", says = line("He stands there in the sunlight, alive.") },
	-- episode 55
	{ id = "betcloak", group = "road", at = { -26, 2.6 }, object = "The road", action = "Spread your cloak on it", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "betcut", group = "road", at = { -24, -2 }, object = "A palm by the road", action = "Cut branches", strokes = 3, reach = 3, sound = "rustle", gives = "branches" },
	{ id = "betstrew", group = "road", takes = "branches", at = { -22, 3.4 }, object = "The road", action = "Strew them in the way", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "betwatch", group = "watch", at = { Land.GARDEN[1] + 6, Land.GARDEN[2] + 4 }, object = "Among the olive trees, out of sight", action = "Stay awake and keep watch", strokes = 8, beat = 2.2, reach = 3, sound = "breath", says = line("The disciples are asleep. You keep your eyes open.") },
} :: { any }

Land.SETS = {
	stone = { at = T, draw = function(kit: any) -- "a stone lay upon it" (11:38)
		kit.add("Cylinder", { 0.6, 2.6, 2.6 }, { -0.6, 1.3, 0 }, "stoneDark", { axis = { 1, 0, 0 }, collide = true })
	end },
	moved = { at = T, draw = function(kit: any)
		kit.add("Cylinder", { 0.6, 2.6, 2.6 }, { -0.6, 1.3, 2.6 }, "stoneDark", { axis = { 1, 0, 0 }, collide = true })
	end },
	cloud = { at = Land.RIDGE, draw = function(kit: any) -- "a cloud received him out of their sight" (ACT 1:9)
		for k = 0, 6 do
			kit.ball({ 3 + k % 3, 1.4, 2.6 }, { -4 + k * 1.4, 7 + (k % 2) * 0.8, (k % 3) - 1 }, "white")
		end
	end },
	moon = { at = Land.GARDEN, draw = function(kit: any) -- the Passover moon is full
		kit.ball({ 6, 6, 6 }, { -60, 50, -30 }, "glory")
	end },
	torches = { at = { Land.GARDEN[1] + 14, Land.GARDEN[2] + 4 }, draw = function(kit: any) -- "with lanterns and torches" (JHN 18:3)
		for k = 0, 7 do
			kit.rod({ k * 1.4, 0, (k % 2) * 1.2 }, { k * 1.4, 1.8, (k % 2) * 1.2 }, 0.05, "timberDark")
			kit.ball({ 0.24, 0.36, 0.24 }, { k * 1.4, 2, (k % 2) * 1.2 }, "flame")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Martha", M[1], M[2], 0.2)
	Houses.house(kit, 7, 6, 3, "bark", 251)
	for _, s in { -1, 1 } do -- the courtyard walls, open to the west
		start("Courtyard", M[1] - 6, M[2] + s * 5, 0.2)
		kit.add("Block", { 5, 1.6, 0.5 }, { 0, 0.8, 0 }, "stone", { collide = true })
	end
	start("Home", H[1], H[2], 0.2)
	Houses.house(kit, 5, 4.4, 2.8, "doorBlue", 252)
	start("Tomb", T[1] + 2, T[2], 0.4) -- the rock face, with the cave's mouth facing west
	kit.add("Block", { 4, 6, 10 }, { 1, 3, 0 }, "rock", { collide = true })
	kit.add("Block", { 0.2, 1.8, 1.6 }, { -1.05, 0.9, 0 }, "abyss")
	for k = 0, 9 do -- the village
		local x, z = 4 + (k % 5) * 8, 22 + (k // 5) * 9
		start("Homes" .. k % 3, x, z, 0.2, k % 2 == 0)
		Houses.house(kit, 4.4, 4, 2.6, if k % 2 == 0 then "plaster" else "bark", 260 + k)
	end
	for i = 0, 23 do -- olive trees on the Mount, thickest in the garden
		local x, z = Land.GARDEN[1] - 10 + (i % 6) * 5, Land.GARDEN[2] - 12 + (i // 6) * 6
		start("Olives" .. i % 3, x, z, 0.2)
		Camp.tamarisk(kit, 0.7, i + 300)
	end
	start("Press", Land.PRESS[1], Land.PRESS[2], 0.2) -- the oil press: a crushing basin and a stone
	kit.add("Cylinder", { 0.6, 2.4, 2.4 }, { 0, 0.3, 0 }, "stone", { axis = { 0, 1, 0 }, collide = true })
	kit.add("Cylinder", { 0.5, 1.2, 1.2 }, { 0, 0.85, 0 }, "stoneDark", { axis = { 1, 0, 0 } })
	for i = 0, 9 do -- palms and figs along the road
		start("Palms" .. i % 3, -40 + i * 6, if i % 2 == 0 then 0 else 8, 0.2)
		if i % 3 == 0 then
			Camp.tamarisk(kit, 0.6, i + 320)
		else
			EdenPlants.draw.palm(kit, 0.9, i + 320)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-230, 0, 0, 150, 18, 5, { "grass", "rock" })
	kit.mountain(230, 0, 0, 150, 10, 6, { "sand", "rock" }) -- the wilderness falling away east

	start("Return", 8, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -70, 0, 1, 130 }, { 66, 0, 1, 130 }, { 0, 56, 136, 1 }, { 0, -56, 136, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
