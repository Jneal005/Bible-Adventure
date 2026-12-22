--!strict
-- Ophrah of the Abi-ezrites (JDG 6:11): a hill village with terraces, and caves
-- in the rock where families hid their grain (6:2). Below the village, the oak
-- (6:11), the winepress where Gideon threshed wheat (6:11), the altar of Baal and
-- the grove by it (6:25), and a threshing floor (6:37). The far side of the valley
-- is where the camels and tents of the raiders come (6:5). The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Ophrah"
Land.ORIGIN = { 3700, 8500 }
Land.GROUND = 92
Land.BLOCKS = 16
Land.CAVE = { -40, -6 } -- in the cliff west of the village
Land.OAK = { 14, 16 }
Land.PRESS = { 18, 22 } -- the winepress, cut in the rock
Land.BAAL = { -6, 26 } -- the altar of Baal, and the grove by it
Land.FLOOR = { 22, -8 }
Land.FIELD = { 34, 30 }

Land.PLACES = {
	ophvillage = { at = { -14, 4 }, face = { 10, 10 } },
	ophridge = { at = { -30, -14 }, face = { 60, 30 } },
	ophcave = { at = { -32, -4 }, face = { -40, -6 } },
	ophoak = { at = { 6, 10 }, face = { 14, 16 } },
	ophpress = { at = { 30, 14 }, face = { 18, 22 } },
	ophaltar = { at = { -2, 16 }, face = { -6, 26 } },
	ophfloor = { at = { 14, -4 }, face = { 22, -8 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local cliff = 12 * smooth((-x - 30) / 12) -- the rock wall with the caves
	local village = 2.6 * (1 - smooth((math.abs(x + 14) - 14) / 10)) * (1 - smooth((math.abs(z) - 16) / 10))
	local valley = -1.6 * smooth((x - 30) / 30)
	local rise = 6 * smooth((x - 70) / 20) -- the far side, where the raiders' tents are
	local rough = 0.4 * math.sin(x * 0.11) * math.cos(z * 0.09)
	return math.max(0.6, 2.4 + cliff + village + valley + rise + rough)
end
function Land.kind(x: number, z: number, height: number): string
	if x < -32 then
		return "Rock"
	elseif (x - Land.FLOOR[1]) ^ 2 + (z - Land.FLOOR[2]) ^ 2 < 22 then
		return "Ground"
	elseif x > 24 and x < 60 and z > 20 then
		return "Ground" -- ploughed fields
	end
	return if height > 6 then "Slate" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "ophgrain1", group = "cave", at = { 30, 28 }, object = "A sack of grain at the field's edge", action = "Carry it up to the cave", hold = 1, reach = 3, sound = "rustle" },
	{ id = "ophgrain2", group = "cave", at = { 36, 32 }, object = "Another sack, half full", action = "Carry it up to the cave", hold = 1, reach = 3, sound = "rustle" },
	{ id = "ophgrain3", group = "cave", at = { 42, 28 }, object = "The last sack", action = "Carry it up to the cave", hold = 1, reach = 3, sound = "rustle" },
	{ id = "ophhide", group = "cave", at = { Land.CAVE[1] + 4, Land.CAVE[2] }, object = "The cave mouth", action = "Pull the brush across it", hold = 1.2, reach = 3.4, sound = "rustle", says = line("From outside it looks like any other hollow in the rock.") },
	{ id = "ophbaal", group = "altar", at = { Land.BAAL[1] + 2.4, Land.BAAL[2] }, object = "The altar of Baal", action = "Pull its stones down", strokes = 6, tires = true, reach = 3, sound = "dig" },
	{ id = "ophgrove", group = "altar", at = { Land.BAAL[1] - 3, Land.BAAL[2] + 2.4 }, after = "ophbaal", object = "The grove by it", action = "Cut it down", strokes = 6, tires = true, reach = 3, sound = "hammer", says = line("Quietly. Every stroke sounds louder in the dark.") },
	{ id = "ophwring", group = "fleece", at = { Land.FLOOR[1] + 1, Land.FLOOR[2] }, object = "The wet fleece", action = "Help wring it into the bowl", hold = 1.4, reach = 3, sound = "rustle", says = line("The floor around it is dry as dust. The bowl is full.") },
} :: { any }

Land.SETS = {
	-- "The altar of Baal that thy father hath" and "the grove that is by it" (JDG 6:25).
	baal = { at = Land.BAAL, draw = function(kit: any)
		Camp.altar(kit, 4, 13)
		for k = 0, 5 do
			local a = k * 1.05
			kit.rod({ math.cos(a) * 3.6 - 2, 0, math.sin(a) * 2.4 + 2 }, { math.cos(a) * 3.6 - 2, 3, math.sin(a) * 2.4 + 2 }, 0.14, "barkDark")
		end
	end },
	-- After that night: stones scattered and the grove cut down (JDG 6:28).
	thrown = { at = Land.BAAL, draw = function(kit: any)
		for k = 0, 9 do
			kit.ball({ 0.8, 0.5, 0.7 }, { (k % 4) * 0.9 - 1.4 + 0.4 * kit.uneven(k), 0.2, (k // 4) * 0.9 - 0.6 }, if k % 2 == 0 then "stone" else "stoneDark")
		end
		for k = 0, 5 do
			local a = k * 1.05
			kit.rod({ math.cos(a) * 3.6 - 2, 0.15, math.sin(a) * 2.4 + 2 }, { math.cos(a) * 3.6 + 0.8, 0.15, math.sin(a) * 2.4 + 2.6 }, 0.14, "barkDark")
		end
	end },
	-- The new altar "upon the top of this rock" (6:26); its smoke is seen from far.
	newaltar = { at = { -14, 18 }, draw = function(kit: any)
		Camp.altar(kit, 3, 21)
		for k = 0, 4 do
			kit.ball({ 1.4 + k * 0.5, 1.1, 1.4 + k * 0.5 }, { 0.3 * k, 2 + k * 1.6, 0.2 * k }, "smoke")
		end
	end },
	-- "Lay them upon this rock" (6:20), and the fire that "rose up out of the rock" (6:21).
	rock = { at = { Land.OAK[1] - 3, Land.OAK[2] - 2 }, draw = function(kit: any)
		kit.ball({ 2.2, 1, 1.8 }, { 0, 0.4, 0 }, "rock")
		kit.ball({ 0.9, 0.16, 0.6 }, { 0, 0.95, 0 }, "barley")
	end },
	rockfire = { at = { Land.OAK[1] - 3, Land.OAK[2] - 2 }, draw = function(kit: any)
		for k = 0, 4 do
			kit.ball({ 1.2 - k * 0.18, 0.9, 1 - k * 0.15 }, { 0.1 * kit.uneven(k), 1 + k * 0.55, 0 }, if k % 2 == 0 then "flame" else "flameLight")
		end
	end },
	-- The fleece on the floor (6:37), and the bowl it filled (6:38).
	fleece = { at = Land.FLOOR, draw = function(kit: any)
		kit.ball({ 1.4, 0.18, 1.1 }, { 0, 0.08, 0 }, "woolLight")
		kit.add("Cylinder", { 0.7, 0.24, 0.7 }, { 1.4, 0.12, 0.6 }, "brickFired")
	end },
	-- The tents of the raiders across the valley (6:5).
	tents = { at = { 84, 20 }, draw = function(kit: any)
		for k = 0, 11 do
			local x, z = (k % 4) * 8 - 12, (k // 4) * 12 - 12
			local y = Land.height(84 + x, 20 + z) - Land.height(84, 20)
			kit.add("Block", { 5, 0.2, 3.6 }, { x, y + 1.7, z }, if k % 2 == 0 then "tent" else "pitch")
			for _, c in { { -2.2, -1.6 }, { 2.2, -1.6 }, { -2.2, 1.6 }, { 2.2, 1.6 } } do
				kit.rod({ x + c[1], y, z + c[2] }, { x + c[1], y + 1.7, z + c[2] }, 0.05, "timberDark")
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for i, at in { { -20, -6 }, { -12, -10 }, { -22, 6 }, { -8, 2 }, { -16, 12 }, { -4, -8 }, { -26, -2 } } do
		start("House" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4 + (i % 3) * 0.5, 3.6, 2.6, if i % 3 == 0 then "doorBlue" else "bark", i * 7)
	end
	for k = 0, 2 do -- the caves in the cliff (JDG 6:2)
		start("Cave", -34, Land.CAVE[2] + (k - 1) * 12, 0.4)
		kit.ball({ 3.6, 3.2, 1.2 }, { -0.4, 1.2, 0 }, "abyss")
		kit.ball({ 4.6, 0.6, 1.8 }, { 0.2, 0, 0 }, "rock")
	end
	start("Oak", Land.OAK[1], Land.OAK[2])
	Camp.greatTree(kit, 1.2, 6)
	start("Press", Land.PRESS[1], Land.PRESS[2], 0.6) -- a square basin cut in the rock
	kit.add("Block", { 3.6, 0.5, 3.6 }, { 0, 0.25, 0 }, "stone")
	kit.add("Block", { 3, 0.4, 3 }, { 0, 0.4, 0 }, "stoneDark")
	kit.add("Block", { 1, 0.3, 1 }, { 2.6, 0.1, 0 }, "stoneDark")
	start("Floor", Land.FLOOR[1], Land.FLOOR[2], 0.1)
	kit.add("Cylinder", { 0.2, 8, 8 }, { 0, 0.05, 0 }, "clod", { axis = { 0, 1, 0 } })
	for i = 0, 35 do -- terraces and olive trees around the village
		local x, z = -28 + (i * 37) % 60, -30 + (i * 23) % 70
		if (x + 14) ^ 2 + z ^ 2 > 260 then
			start("Olives" .. i % 3, x, z, 0.1)
			EdenPlants.draw[({ "olive", "fig", "olive" })[i % 3 + 1]](kit, 0.9 + 0.2 * kit.uneven(i), i)
		end
	end
	for i = 1, 90 do -- wheat in the fields below
		local x, z = 26 + (i * 13) % 34, 22 + (i * 7) % 20
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.15, 0.7, math.sin(b) * 0.15 }, 0.02, "straw", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-220, 0, 0, 140, 30, 4, { "rock", "grass" })
	kit.mountain(240, 0, 40, 140, 22, 8, { "grass", "rock" })
	kit.mountain(0, 0, -220, 140, 24, 11, { "grass", "rock" })

	start("Return", -10, 8)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -60, 0, 1, 170 }, { 110, 0, 1, 170 }, { 25, 70, 170, 1 }, { 25, -60, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
