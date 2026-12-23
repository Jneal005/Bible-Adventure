--!strict
-- Damascus in the days of Naaman: a green city where "Abana and Pharpar, rivers of
-- Damascus" (2KI 5:12) run through gardens, and the great house of the captain of
-- the host, where the little maid "waited on Naaman's wife" (5:2). The plan and the
-- gardens are Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Damascus"
Land.ORIGIN = { 2100, 10900 }
Land.GROUND = 112
Land.BLOCKS = 8
Land.HOUSE = { 0, -6 } -- Naaman's house, round a court
Land.COURT = { 0, 4 }
Land.GATE = { 50, 10 } -- the road to Israel
Land.CART = { 40, 14 }
Land.ABANA = -30 -- the rivers run north to south, at these x
Land.PHARPAR = 26

Land.PLACES = {
	damcourt = { at = { 2, 10 }, face = Land.HOUSE },
	damgarden = { at = { -18, 10 }, face = { -30, 0 } },
	damgate = { at = { 44, 8 }, face = Land.GATE },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function river(x: number, z: number): number
	return math.min(math.abs(x - Land.ABANA - 2 * math.sin(z * 0.06)), math.abs(x - Land.PHARPAR - 2 * math.sin(z * 0.05 + 1)))
end
function Land.height(x: number, z: number): number
	local bed = -0.9 * (1 - smooth((river(x, z) - 1.4) / 3))
	local rough = 0.3 * math.sin(x * 0.09) * math.cos(z * 0.1)
	return math.clamp(2 + bed + rough + 2 * smooth((-z - 40) / 20), 0.6, 7)
end
function Land.kind(x: number, z: number, height: number): string
	if river(x, z) < 2.6 then
		return "Pebble"
	end
	return if math.abs(x) < 14 and math.abs(z) < 14 then "Limestone" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local H, C = Land.HOUSE, Land.COURT
Land.SPOTS = {
	{ id = "damfill", group = "maid", at = { Land.ABANA + 3, 6 }, object = "The river Abana", action = "Fill a jar", hold = 0.8, reach = 3, sound = "rustle", gives = "water" },
	{ id = "damwife", group = "maid", takes = "water", at = { C[1] - 3, C[2] }, object = "My mistress's basin", action = "Pour it in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "damgrind", group = "maid", at = { C[1] + 4, C[2] + 2 }, object = "The hand mill", action = "Grind the grain", strokes = 6, reach = 3, sound = "dig" },
	{ id = "damnotice", group = "notice", at = { C[1], C[2] - 4 }, object = "The master, by the door", action = "Look, then look away", hold = 1.4, reach = 4, sound = "breath", says = line("He keeps his sleeve pulled down over his arm, even in this heat.") },
	{ id = "damsilver", group = "gifts", at = { H[1] + 3, H[2] + 4 }, object = "The treasure room door", action = "Carry out the silver", hold = 0.8, reach = 3, sound = "shut", gives = "money" },
	{ id = "damload1", group = "gifts", takes = "money", at = { Land.CART[1] - 2, Land.CART[2] }, object = "The cart for the road", action = "Load the silver and gold", hold = 0.8, reach = 3, sound = "tap" },
	{ id = "damcloth", group = "gifts", after = "damload1", at = { H[1] - 3, H[2] + 4 }, object = "The chests of raiment", action = "Bring the changes of raiment", hold = 0.8, reach = 3, sound = "rustle", gives = "cloth" },
	{ id = "damload2", group = "gifts", takes = "cloth", at = { Land.CART[1] - 2, Land.CART[2] + 1.6 }, object = "The cart for the road", action = "Load the raiment", hold = 0.8, reach = 3, sound = "rustle" },
} :: { any }

Land.SETS = {}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for k = 0, 23 do -- the two rivers
		local z = -48 + k * 4.2
		for _, x in { Land.ABANA + 2 * math.sin(z * 0.06), Land.PHARPAR + 2 * math.sin(z * 0.05 + 1) } do
			start("River", x, z, 0.7)
			kit.add("Block", { 3.2, 0.12, 4.4 }, { 0, 0.06, 0 }, "water")
		end
	end
	start("House", H[1], H[2], 0.2) -- the great house: rooms round three sides of a court
	kit.add("Block", { 18, 4, 4 }, { 0, 2, -4 }, "plaster", { collide = true })
	kit.add("Block", { 4, 4, 10 }, { -8, 2, 3 }, "plaster", { collide = true })
	kit.add("Block", { 4, 4, 10 }, { 8, 2, 3 }, "plaster", { collide = true })
	kit.add("Block", { 18.6, 0.3, 4.6 }, { 0, 4.15, -4 }, "timberDark")
	for _, x in { -3, 3 } do
		kit.add("Block", { 1.4, 2.4, 0.2 }, { x, 1.2, -1.9 }, "doorBlue")
	end
	start("Quern", C[1] + 4, C[2] + 2)
	Camp.quern(kit, 0, 0)
	start("Basin", C[1] - 3, C[2])
	kit.add("Cylinder", { 0.6, 1.4, 1.4 }, { 0, 0.3, 0 }, "brickFired", { axis = { 0, 1, 0 } })
	for k = 0, 7 do -- houses of the city
		local x, z = 16 + (k % 4) * 7, -24 + (k // 4) * 8
		start("Homes" .. k % 3, x, z, 0.2)
		Houses.house(kit, 4.4, 4, 2.6, if k % 2 == 0 then "red" else "doorBlue", 70 + k)
	end
	start("Cart", Land.CART[1], Land.CART[2], 0.1)
	kit.add("Block", { 2, 0.2, 3.4 }, { 0, 0.9, 0 }, "timber")
	for _, c in { { -1.1, -1.2 }, { 1.1, -1.2 }, { -1.1, 1.2 }, { 1.1, 1.2 } } do
		kit.add("Cylinder", { 0.16, 1, 1 }, { c[1], 0.5, c[2] }, "timberDark", { axis = { 1, 0, 0 } })
	end
	for _, s in { -1, 1 } do
		start("Gate", Land.GATE[1], Land.GATE[2] + s * 3, 0.3)
		kit.add("Block", { 2.6, 4.4, 2 }, { 0, 2.2, 0 }, "stoneDark", { collide = true })
	end
	for i = 0, 29 do -- orchards and palms along the rivers
		local x = if i % 2 == 0 then Land.ABANA + (if i % 4 == 0 then -5 else 5) else Land.PHARPAR + (if i % 4 == 1 then -5 else 5)
		local z = -44 + (i // 2) * 6
		start("Garden" .. i % 3, x, z, 0.1)
		if i % 3 == 0 then
			EdenPlants.draw.palm(kit, 0.9, i)
		else
			Camp.tamarisk(kit, 0.9, i + 120)
		end
	end
	for i = 1, 50 do
		local x, z = -55 + i * 37 % 110, -45 + i * 23 % 90
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.35, math.sin(b) * 0.2 }, 0.022, "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -230, 160, 26, 6, { "rock", "grass" }) -- Hermon's ridge, to the north
	kit.mountain(-240, 0, 0, 140, 16, 9, { "grass", "rock" })

	start("Return", 4, 14)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -58, 0, 1, 100 }, { 58, 0, 1, 100 }, { 0, 48, 116, 1 }, { 0, -50, 116, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
