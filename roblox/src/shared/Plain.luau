--!strict
-- The plain of Jordan, for GEN 19: the gate and one street of Sodom in the west,
-- the road over the plain, and Zoar, "a little one" (GEN 19:20), under the hills
-- in the east. The text gives no plan and no distances. The gate with its
-- benches, the court house and the flat bread oven are Historical context; the
-- rest is Creative reconstruction. The plain is green, "well watered every
-- where" (GEN 13:10). Pure, in metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Plain"
Land.ORIGIN = { 600, 4500 }
Land.GROUND = 92
Land.BLOCKS = 14
Land.GATE = { -40, 0 }
Land.COURT = { -62, 11 } -- the middle of Lot's court
Land.ZOAR = { 64, 2 }
Land.PILLAR = { 46, 1.6 } -- GEN 19:26
local TALL = 5.4

Land.PLACES = {
	sodomgate = { at = { -38, 2.2 }, face = { -18, 0 } },
	lotcourt = { at = { -62, 8 }, face = { -62, 14 } },
	sodomstreet = { at = { -60.6, 1.6 }, face = { -50, 0 } },
	withoutcity = { at = { -30, 0 }, face = { -10, 0 } },
	zoar = { at = { 61, 2 }, face = { 76, 2 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function road(x: number): number
	return 2.4 * math.sin((x + 30) * 0.06) * smooth((x + 34) / 14) * smooth((62 - x) / 20) + 2 * smooth((x - 40) / 22)
end
Land.road = road

function Land.height(x: number, z: number): number
	local open = smooth((x + 36) / 8)
	local land = 1.6 + open * (0.25 * math.sin(x * 0.08) * math.cos(z * 0.09) + 0.08 * math.sin(x * 0.3 + z * 0.2))
	local up = smooth((x - 40) / 30)
	land += 2.6 * up + 8 * smooth((x - 76) / 16) + 3 * smooth((math.abs(z) - 50) / 20) * open
	return math.min(land, 15)
end
function Land.kind(x: number, z: number, _: number): string
	if x < -38 or math.abs(z - road(x)) < 2 + 0.4 * math.sin(x * 0.7) then
		return "Sand"
	end
	return if x > 70 then "Slate" elseif x > 46 and math.sin(x * 0.3) * math.sin(z * 0.2) > 0 then "Mud" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
local C = Land.COURT
Land.SPOTS = {
	{ id = "lotbread", group = "lotfeast", at = { C[1] - 3.6, C[2] - 1 }, object = "The oven", action = "Take out the flat bread", hold = 1, gives = "bread", reach = 2.8 },
	{ id = "lotserve", group = "lotfeast", at = { C[1] + 0.6, C[2] + 1 }, object = "The table mat", action = "Set the bread before them", takes = "bread", reach = 3, says = { text = "Flat bread, with no leaven in it, hot from the oven.", label = ADDED } },
	{ id = "lotwater", group = "lotfeast", at = { C[1] + 3.4, C[2] - 2 }, object = "Water jar", action = "Pour water for their feet", hold = 1, reach = 2.8, sound = "rustle" },
} :: { any }

Land.SETS = {
	lamp = { at = C, draw = function(kit: any)
		for _, at in { { 2.4, 2.6 }, { -3.2, 2.8 } } do
			kit.add("Cylinder", { 0.3, 0.7, 0.3 }, { at[1], 0.35, at[2] }, "brickDark")
			kit.add("Ball", { 0.16, 0.24, 0.16 }, { at[1], 0.84, at[2] }, "flameLight", { name = "Lamp" })
		end
	end },
	pillar = { at = Land.PILLAR, draw = function(kit: any) -- no face and no likeness: only salt
		kit.add("Cylinder", { 0.62, 0.5, 0.62 }, { 0, 0.2, 0 }, "snowShade")
		kit.add("Ball", { 0.56, 1.5, 0.5 }, { 0.02, 0.9, 0 }, "snow")
		kit.add("Ball", { 0.4, 0.8, 0.4 }, { -0.04, 1.45, 0.02 }, "white")
		for k = 0, 8 do
			local a = k * 2.4
			kit.ball({ 0.22, 0.2, 0.22 }, { math.cos(a) * 0.36, 0.1 + k % 3 * 0.18, math.sin(a) * 0.36 }, if k % 2 == 0 then "white" else "snowShade")
		end
	end },
	-- Seen from far off, behind: a red sky over the walls and smoke going up.
	-- Nobody is shown.
	fire = { at = { -52, 0 }, draw = function(kit: any)
		for k = 0, 13 do
			local z = -44 + k * 7
			kit.add("Ball", { 13, 10 + 4 * kit.uneven(k), 11 }, { 5 * kit.uneven(k * 3), 5, z }, if k % 2 == 0 then "flame" else "flameLight", { name = "Halo" })
		end
		for k = 0, 8 do
			for j = 0, 6 do
				local w = 9 + j * 3.4
				kit.add("Ball", { w, 9, w }, { -6 - j * 4 + 4 * kit.uneven(k + j), 8 + j * 7.4, -40 + k * 10 + 3 * kit.uneven(k * 5 + j) }, if (j + k) % 3 == 0 then "smoke" else "doveDark", { name = "Haze" .. k .. j })
			end
		end
		for k = 1, 40 do -- "brimstone and fire ... out of heaven"
			local x, z, y = 18 * kit.uneven(k), 52 * kit.uneven(k + 40), 16 + 26 * math.abs(kit.uneven(k + 80))
			kit.add("Cylinder", { 0.34, 5, 0.34 }, { x, y, z }, if k % 2 == 0 then "flameLight" else "flame", { axis = { 0.1, 0.99, 0.1 }, name = "Glory" })
		end
	end },
} :: { [string]: any }

local function wall(kit: any, x: number, z: number, w: number, d: number, high: number, color: string)
	kit.add("Block", { w, high, d }, { x, high / 2, z }, color, { collide = true })
	kit.add("Block", { w + 0.16, 0.2, d + 0.16 }, { x, high + 0.06, z }, "roofTan")
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end

	-- The wall of Sodom and its gate, with benches along the passage.
	start("CityWall", -42, 0)
	for _, side in { -1, 1 } do
		wall(kit, 0, side * 24, 2.2, 42, TALL, "brick")
		kit.add("Block", { 2.5, 0.35, 42 }, { 0, 1.5, side * 24 }, "brickDark")
		for k = 0, 25 do
			kit.add("Block", { 0.5, 0.6, 0.9 }, { 0.85, TALL + 0.4, side * (4.4 + k * 1.6) }, "brick")
		end
		for k = 0, 3 do
			wall(kit, 0.5, side * (4.2 + k * 12), 4, 3.4, TALL + 1.4, "brickDark")
		end
		kit.add("Block", { 3.4, 0.5, 0.7 }, { 1, 0.25, side * 2.2 }, "stone", { collide = true }) -- "Lot sat in the gate"
		kit.add("Block", { 0.2, 3.2, 1.6 }, { -1.2, 1.6, side * 2 }, "timberDark")
	end
	kit.add("Block", { 2.4, 1.8, 5.2 }, { 0, 4.5, 0 }, "brick")
	kit.add("Block", { 2.7, 0.3, 5.4 }, { 0, 3.6, 0 }, "timber")

	-- The street inside.
	for i, at in { { -50, -7.4, 8, 7 }, { -60, -8, 9, 8 }, { -70, -7.6, 8, 7 }, { -79, -8, 8, 8 } } do
		start("StreetNorth" .. i, at[1], at[2])
		Houses.house(kit, at[3], at[4], 3.2 + 0.7 * (i % 3), ({ "doorBlue", "redPale", "timber" })[i % 3 + 1], i)
	end
	for i, at in { { -49, 8, 8, 7 }, { -75, 9, 9, 8 }, { -83, 3, 5, 8 } } do
		start("StreetSouth" .. i, at[1], at[2], 0, true)
		Houses.house(kit, at[3], at[4], 3.4 + 0.6 * (i % 2), ({ "timber", "doorBlue", "redPale" })[i % 3 + 1], i + 1)
	end
	for i = 0, 10 do
		start("Roofs" .. i % 3, -48 - (i * 7) % 34, if i % 2 == 0 then -20 - i * 1.6 else 22 + i * 1.6)
		Houses.house(kit, 8, 7, 3.6 + 1.6 * math.abs(kit.uneven(i + 4)), "timber", i)
	end

	-- Lot's house: a court behind a wall, open to the sky, with rooms beyond it.
	start("LotsHouse", C[1], C[2])
	wall(kit, -3.4, -5.2, 4.2, 0.5, 2.6, "plaster")
	wall(kit, 3.4, -5.2, 4.2, 0.5, 2.6, "plaster")
	kit.add("Block", { 2.9, 0.3, 0.7 }, { 0, 2.5, -5.2 }, "doorBlue")
	wall(kit, -5.3, 0, 0.5, 10.4, 2.6, "plaster")
	wall(kit, 5.3, 0, 0.5, 10.4, 2.6, "plaster")
	wall(kit, 0, 8, 11.1, 6, 3.6, "plaster")
	for _, x in { -2.6, 2.6 } do
		kit.add("Block", { 1.2, 2, 0.14 }, { x, 1, 4.96 }, "lurk")
		kit.add("Block", { 1.6, 0.24, 0.24 }, { x, 2.1, 4.94 }, "doorBlue")
	end
	kit.add("Cylinder", { 1.2, 0.7, 1.2 }, { -3.8, 0.35, -1 }, "brickDark", { collide = true }) -- the oven
	kit.add("Ball", { 0.6, 0.34, 0.6 }, { -3.8, 0.74, -1 }, "flame", { name = "Fire" })
	kit.add("Block", { 2.8, 0.05, 2 }, { 0.6, 0.04, 1.2 }, "red")
	kit.add("Block", { 2.3, 0.06, 1.5 }, { 0.6, 0.05, 1.2 }, "yellow")
	for k = 0, 3 do
		kit.ball({ 0.34, 0.16, 0.34 }, { -0.3 + k * 0.6, 0.14, 1.5 }, if k % 2 == 0 then "brick" else "cloth")
	end
	local first = #kit.specs + 1
	for k = 0, 4 do
		kit.add("Cylinder", { 0.42, 0.05, 0.42 }, { 0.1 + k * 0.28, 0.14 + k % 2 * 0.05, 0.8 + k % 2 * 0.1 }, "barley")
	end
	for i = first, #kit.specs do
		kit.specs[i].name = "After_lotserve"
	end
	Houses.pot(kit, 3.8, -2.4, 0, "water", 1.2)
	Houses.pot(kit, 4.4, -1.4, 0, "water", 1)

	-- The road and the gardens on both sides of it.
	for i = 0, 15 do
		local x = -33 + i * 6
		for _, side in { -1, 1 } do
			local z = road(x) + side * (4.4 + 1.2 * kit.uneven(i * 3 + side))
			if i % 3 == 0 then
				start("RoadPalms" .. i % 2, x, z + side * 1.4)
				EdenPlants.draw.palm(kit, 1.1 + 0.15 * kit.uneven(i + side), i)
			elseif x < 44 then
				start("Plots" .. i % 4, x, z + side * 2.2)
				kit.add("Block", { 4.6, 0.6, 2.4 }, { 0, 0.26, 0 }, if i % 2 == 0 then "barleyGreen" else "barley")
				kit.add("Block", { 4.8, 0.12, 0.3 }, { 0, 0.05, -side * 1.5 }, "river")
			end
		end
	end
	for i, at in { { -20, -20 }, { -8, 22 }, { 6, -24 }, { 18, 20 }, { 28, -18 }, { -26, 26 }, { 34, 26 }, { -14, -34 }, { 12, 38 }, { 24, -38 }, { 40, -28 }, { -30, -32 } } do
		start("Orchard" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "fig", "pomegranate", "almond", "olive" })[i % 4 + 1]](kit, 1.25 + 0.1 * kit.uneven(i), i)
	end
	for i, at in { { 2, -13 }, { 10, 13 }, { 30, 10 }, { 22, -10 }, { -18, 12 } } do -- "full of slimepits" (GEN 14:10)
		start("SlimePits", at[1], at[2])
		kit.add("Cylinder", { 3 + i % 2, 0.06, 2.6 }, { 0, 0.03, 0 }, "pitch")
		for k = 0, 6 do
			kit.ball({ 0.5, 0.3, 0.5 }, { math.cos(k * 0.9) * 1.8, 0.06, math.sin(k * 0.9) * 1.6 }, "stoneDark")
		end
	end
	for i = 1, 130 do
		local x, z = -32 + 78 * ((i * 0.618) % 1), -44 + 88 * ((i * 0.382 + 0.1) % 1)
		if math.abs(z - road(x)) > 3 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.2 }, 0.021, if i % 3 == 0 then "grassLight" else "grass", true)
			end
			if i % 4 == 0 then
				kit.ball({ 0.14, 0.12, 0.14 }, { 0.1, 0.3, 0.1 }, if i % 8 == 0 then "red" else "yellow")
			end
		end
	end

	-- Zoar: a few roofs inside a low wall.
	start("ZoarWall", 58, 2)
	for _, side in { -1, 1 } do
		wall(kit, 0, side * 8, 0.9, 12.4, 2.2, "brickDark")
		wall(kit, 0.2, side * 2.2, 1.5, 1.2, 3, "brick")
		wall(kit, 8, side * 14, 16, 0.9, 2.2, "brickDark")
	end
	kit.add("Block", { 1.5, 0.3, 5 }, { 0.2, 3, 0 }, "timber")
	for i, at in { { 64, -7.6 }, { 71, -6.6 }, { 74, 1 } } do
		start("Zoar" .. i, at[1], at[2])
		Houses.house(kit, 5, 4.6, 2.5 + 0.3 * (i % 2), "redPale", i)
	end
	for i, at in { { 65, 11 }, { 72, 10 } } do
		start("ZoarSouth" .. i, at[1], at[2], 0, true)
		Houses.house(kit, 5, 4.6, 2.6, "timber", i + 1)
	end
	for i, z in { -150, -70, 0, 80, 160 } do
		kit.start("FarHills" .. i, ox, oz, false, 0)
		kit.mountain(190, -2, z, 120, 44, i + 2)
	end
	for i, z in { -190, 190 } do
		kit.start("FarSides" .. i, ox, oz, false, 0)
		kit.mountain(40, -2, z, 130, 30, i + 8)
	end
	kit.start("FarPlain", ox, oz, false, 0)
	kit.add("Block", { 200, 1, 300 }, { -190, 0.6, 0 }, "lawn")

	start("Return", -28, 7)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -87, 0, 1, 184 }, { 78, 0, 1, 184 }, { 0, 48, 184, 1 }, { 0, -46, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 60, side[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
