--!strict
-- "The top of the rock Etam" (JDG 15:8, 11), the valley of Lehi where the
-- Philistines "spread themselves" (15:9), and the spring "in the jaw" that God
-- opened (15:19). Far to the west, Gaza: the prison house with its mill (16:21)
-- and the house of Dagon with people on its roof (16:27), seen only from far off.
-- The plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Lehi"
Land.ORIGIN = { 2100, 9300 }
Land.GROUND = 96
Land.BLOCKS = 16
Land.ETAM = { 50, -20 } -- the rock, with a cleft near its top
Land.LEHI = { 14, 4 } -- where he was brought bound
Land.SPRING = { 20, 14 }
Land.GAZA = { -60, -10 }
Land.DAGON = { -66, -24 }
Land.MILL = { -54, 6 }
-- Through the valley unseen (JDG 15:9): from the hills to Zorah's path, east.
Land.WAY = { { -10, 40 }, { 6, 30 }, { 24, 34 }, { 40, 24 }, { 62, 30 } }

Land.PLACES = {
	lehridge = { at = { 30, -6 }, face = { 14, 4 } },
	lehwest = { at = { -10, 40 }, face = { 24, 34 } },
	lehrock = { at = { 40, -14 }, face = { 50, -20 } },
	lehspring = { at = { 26, 18 }, face = { 20, 14 } },
	lehgaza = { at = { -30, -6 }, face = { -66, -24 } },
	lehmill = { at = { -48, 10 }, face = { -54, 6 } },
	lehhome = { at = { 64, 30 }, face = { 80, 40 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local d = math.sqrt((x - Land.ETAM[1]) ^ 2 + (z - Land.ETAM[2]) ^ 2)
	local rock = 15 * (1 - smooth((d - 6) / 12))
	local ridges = 5 * smooth((math.abs(z - 8) - 26) / 14) * smooth((x + 20) / 20)
	local coast = -0.6 * smooth((-x - 30) / 20)
	local rough = 0.5 * math.sin(x * 0.1) * math.cos(z * 0.12)
	return math.clamp(1.6 + rock + ridges + coast + rough, 0.6, 17)
end
function Land.kind(x: number, z: number, height: number): string
	if height > 8 then
		return "Rock"
	elseif x < -30 then
		return "Sand"
	end
	return if height > 4 then "Slate" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "lehskin", group = "spring", at = { 28, 22 }, object = "A water skin, left on a rock", action = "Fill it from your own and take it", hold = 0.8, reach = 3, sound = "rustle", gives = "skin" },
	{ id = "lehgive", group = "spring", takes = "skin", at = { Land.SPRING[1] + 1.6, Land.SPRING[2] + 1 }, object = "The hollow place", action = "Bring the water", hold = 1, reach = 3.4, sound = "rustle", says = line("He has already drunk. The water is running out of the rock, cold, over your feet.") },
} :: { any }

Land.SETS = {
	-- "God clave an hollow place that was in the jaw, and there came water" (15:19).
	spring = { at = Land.SPRING, draw = function(kit: any)
		kit.ball({ 3.4, 1.6, 2.6 }, { -1, 0.7, 0 }, "rock")
		for k = 0, 6 do
			kit.add("Block", { 1.2, 0.12, 1.6 }, { 0.6 + k * 1.1, 0.08, 0.2 * kit.uneven(k) }, "water")
		end
	end },
	-- The roof of the house of Dagon falls in a cloud of dust (16:30); no one is shown.
	dust = { at = Land.DAGON, draw = function(kit: any)
		for k = 0, 9 do
			kit.ball({ 6 + k * 0.6, 4, 6 + k * 0.4 }, { 3 * kit.uneven(k), 3 + k * 1.1, 3 * kit.uneven(k + 4) }, "smoke")
		end
	end },
	temple = { at = Land.DAGON, draw = function(kit: any) -- the house of Dagon, from far off
		kit.add("Block", { 14, 4.6, 10 }, { 0, 2.3, 0 }, "plaster")
		kit.add("Block", { 15, 0.5, 11 }, { 0, 4.8, 0 }, "timberDark")
		for k = 0, 1 do -- "the two middle pillars upon which the house stood" (16:29)
			kit.add("Cylinder", { 1, 4.6, 1 }, { (k - 0.5) * 2.4, 2.3, 5.2 }, "stone")
		end
	end },
	fallen = { at = Land.DAGON, draw = function(kit: any)
		for k = 0, 13 do
			kit.ball({ 2.4, 1, 2 }, { (k % 5) * 2.8 - 5.6, 0.4, (k // 5) * 3 - 3 }, if k % 2 == 0 then "plaster" else "stoneDark")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Cleft", Land.ETAM[1] - 3, Land.ETAM[2] + 2, 0.4) -- the cleft in the rock (15:8)
	kit.ball({ 1.6, 2.4, 1 }, { 0, 1.2, 0 }, "abyss")
	start("Gaza", Land.GAZA[1], Land.GAZA[2])
	Camp.town(kit, 30, 5, 43)
	for i, at in { { -50, -16 }, { -56, -2 }, { -62, 8 } } do
		start("GazaHouse" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4.6, 4, 3, "doorBlue", i * 19)
	end
	start("Mill", Land.MILL[1], Land.MILL[2]) -- the prison house mill (16:21)
	kit.add("Cylinder", { 0.6, 2.2, 2.2 }, { 0, 0.3, 0 }, "stone", { axis = { 0, 1, 0 } })
	kit.add("Cylinder", { 0.5, 1.6, 1.6 }, { 0, 0.85, 0 }, "stoneDark", { axis = { 0, 1, 0 } })
	kit.rod({ 0, 1, 0 }, { 2.6, 1.05, 0 }, 0.07, "timberDark")
	for i = 0, 31 do -- scrub on the hills
		local a = i * 2.39
		local x, z = math.cos(a) * (30 + i % 40), 8 + math.sin(a) * (34 + i % 12)
		if x > -26 and math.abs(x) < 72 then
			start("Scrub" .. i % 3, x, z, 0.2)
			Camp.tamarisk(kit, 0.7 + 0.2 * math.abs(kit.uneven(i)), i)
		end
	end
	for i = 1, 60 do
		local x, z = -20 + i * 37 % 90, -60 + i * 29 % 120
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(240, 0, 0, 140, 30, 6, { "rock", "grass" })
	kit.mountain(40, 0, -230, 140, 24, 1, { "grass", "rock" })
	kit.mountain(40, 0, 230, 140, 22, 13, { "grass", "rock" })

	start("Return", 60, 28)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -85, 0, 1, 170 }, { 85, 0, 1, 170 }, { 0, 70, 170, 1 }, { 0, -70, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
