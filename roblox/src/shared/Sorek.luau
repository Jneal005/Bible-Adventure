--!strict
-- The valley of Sorek (JDG 16:4): Zorah on its hill to the east (13:2), with
-- Manoah's field and terraces, and down the valley to the west Timnath and its
-- vineyards (14:1, 5), the standing grain of the Philistines (15:5), and the house
-- of Delilah in the valley (16:4), seen only from outside. The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Sorek"
Land.ORIGIN = { 1300, 9300 }
Land.GROUND = 96
Land.BLOCKS = 14
Land.ZORAH = { 50, 0 }
Land.FIELD = { 34, 22 } -- Manoah's field
Land.TIMNATH = { -54, -10 }
Land.VINES = { -34, 18 } -- "the vineyards of Timnath" (JDG 14:5)
Land.GRAIN = { -20, -36 } -- the standing corn of the Philistines (JDG 15:5)
Land.DELILAH = { -6, 6 } -- a house in the valley, seen only from outside
Land.ROAD = -4 -- the valley road runs along z = -4

Land.PLACES = {
	sorzorah = { at = { 40, 6 }, face = { 0, 0 } },
	sorfield = { at = { 40, 28 }, face = { 34, 22 } },
	sorterraces = { at = { 24, 4 }, face = { 50, 0 } },
	sortimnath = { at = { -40, -6 }, face = { -54, -10 } },
	sorvines = { at = { -26, 12 }, face = { -34, 18 } },
	sorhills = { at = { 30, -30 }, face = { -20, -36 } },
	sorvalley = { at = { 18, -8 }, face = { -6, 6 } },
	sorevening = { at = { 44, -12 }, face = { 0, -40 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local east = 11 * smooth((x - 14) / 30) -- Zorah's hill
	local west = 4 * smooth((-x - 40) / 20) -- Timnath stands a little up
	local north = 5 * smooth((-z - 44) / 20)
	local terraces = if x > 14 then math.floor(east / 1.4) * 1.4 * 0.5 + east * 0.5 else east
	local rough = 0.4 * math.sin(x * 0.12) * math.cos(z * 0.1)
	return math.clamp(1.4 + terraces + west + north + rough, 0.6, 15)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - Land.ROAD) < 1.6 and x < 40 and x > -50 then
		return "Ground"
	elseif x > -34 and x < -6 and z < -26 and z > -48 then
		return "Ground"
	end
	return if height > 9 then "Slate" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "sorgoats", group = "goats", at = { Land.FIELD[1] + 6, Land.FIELD[2] + 4 }, object = "Your uncle's goats", action = "Turn them back from the edge of the field", hold = 1, reach = 4, sound = "bleat" },
	{ id = "sorrace", group = "race", at = { Land.ZORAH[1] - 2, Land.ZORAH[2] - 2 }, object = "The top terrace", action = "Touch the wall", hold = 0.4, reach = 3, sound = "tap", says = line("He is already sitting on it, not even out of breath.") },
	{ id = "sorriddle", group = "riddle", at = { Land.TIMNATH[1] + 6, Land.TIMNATH[2] + 2 }, object = "The riddle, in your journal", action = "Think about it", hold = 2, reach = 4, sound = "sigh", says = line("Something strong. Something sweet. You turn it over and over, and cannot make it fit.") },
} :: { any }

Land.SETS = {
	-- Manoah's kid and meat offering "upon a rock" (JDG 13:19), and the flame that
	-- went up from it (13:20).
	rock = { at = { Land.FIELD[1] - 4, Land.FIELD[2] - 3 }, draw = function(kit: any)
		kit.ball({ 2, 0.9, 1.6 }, { 0, 0.35, 0 }, "rock")
		kit.ball({ 0.8, 0.16, 0.5 }, { 0, 0.85, 0 }, "barley")
	end },
	flame = { at = { Land.FIELD[1] - 4, Land.FIELD[2] - 3 }, draw = function(kit: any)
		for k = 0, 6 do
			kit.ball({ 1.1 - k * 0.12, 1, 0.9 - k * 0.1 }, { 0.1 * kit.uneven(k), 1 + k * 0.7, 0 }, if k % 2 == 0 then "flame" else "flameLight")
		end
	end },
	-- Fire racing across the Philistines' grain at night (JDG 15:5); no animal is shown.
	fire = { at = Land.GRAIN, draw = function(kit: any)
		for k = 0, 17 do
			local x, z = (k % 6) * 4.6 - 11.5, (k // 6) * 7 - 7
			kit.ball({ 3.4, 1.4 + 0.5 * kit.uneven(k), 1.4 }, { x, 0.6, z }, if k % 3 == 0 then "flameLight" else "flame")
			kit.ball({ 2.6, 1.6, 1.2 }, { x + 0.4, 2.2, z }, "smoke")
		end
	end },
	burnt = { at = Land.GRAIN, draw = function(kit: any)
		for k = 0, 11 do
			kit.ball({ 4.6, 0.1, 6 }, { (k % 6) * 4.6 - 11.5, 0.05, (k // 6) * 7 - 3.5 }, "pitch")
		end
	end },
	-- The lords of the Philistines' silver (JDG 16:5), carried up the road.
	silver = { at = { 10, Land.ROAD }, draw = function(kit: any)
		for k = 0, 2 do
			kit.ball({ 0.5, 0.36, 0.4 }, { k * 0.6, 0.18, 0 }, "silver")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for i, at in { { 48, -6 }, { 54, 6 }, { 58, -2 }, { 46, 10 }, { 60, 12 } } do -- Zorah
		start("Zorah" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4 + (i % 3) * 0.6, 3.6, 2.6, if i == 1 then "doorBlue" else "bark", i * 3)
	end
	start("Timnath", Land.TIMNATH[1], Land.TIMNATH[2]) -- a Philistine town
	Camp.town(kit, 22, 4.4, 31)
	for i, at in { { -46, -18 }, { -48, -2 }, { -44, 4 } } do
		start("TimnathHouse" .. i, at[1], at[2], 0.2, i == 2)
		Houses.house(kit, 4.4, 3.8, 2.8, "doorBlue", i * 13)
	end
	start("Delilah", Land.DELILAH[1], Land.DELILAH[2], 0.2) -- seen only from outside
	Houses.house(kit, 6, 4.6, 3.2, "doorBlue", 77)
	start("Floor", Land.FIELD[1] - 8, Land.FIELD[2] - 10, 0.1)
	kit.add("Cylinder", { 0.2, 7, 7 }, { 0, 0.05, 0 }, "clod", { axis = { 0, 1, 0 } })
	for i = 0, 47 do -- the vineyards of Timnath
		local x, z = Land.VINES[1] + (i % 8) * 2.4 - 8, Land.VINES[2] + (i // 8) * 2.6 - 6
		start("Vines" .. i % 3, x, z, 0.1)
		kit.rod({ 0, 0, 0 }, { 0.1, 0.9, 0 }, 0.05, "barkDark")
		kit.ball({ 0.9, 0.6, 0.9 }, { 0.1, 1, 0 }, "vineLeaf")
	end
	for i = 1, 160 do -- the standing grain
		local x, z = Land.GRAIN[1] - 13 + (i * 13) % 27, Land.GRAIN[2] - 10 + (i * 7) % 21
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.15, 0.8, math.sin(b) * 0.15 }, 0.02, if k == 1 then "barley" else "straw", true)
		end
	end
	for i = 0, 29 do -- olives on Zorah's terraces
		local x, z = 18 + (i * 17) % 40, -30 + (i * 23) % 60
		if (x - Land.ZORAH[1]) ^ 2 + (z - Land.ZORAH[2]) ^ 2 > 260 and (x - Land.FIELD[1]) ^ 2 + (z - Land.FIELD[2]) ^ 2 > 80 then
			start("Olives" .. i % 3, x, z, 0.1)
			EdenPlants.draw.olive(kit, 0.9 + 0.2 * kit.uneven(i), i)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(240, 0, 0, 140, 30, 5, { "grass", "rock" })
	kit.mountain(0, 0, -230, 160, 22, 9, { "grass", "rock" })
	kit.mountain(0, 0, 230, 160, 20, 2, { "grass", "rock" })

	start("Return", 42, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -80, 0, 1, 170 }, { 80, 0, 1, 170 }, { 0, 70, 170, 1 }, { 0, -70, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
