--!strict
-- Gibeon, "a great city, as one of the royal cities" (JOS 10:2), on its hill; the
-- climb to it from the Jordan valley (10:9); and the going down to Beth-horon,
-- over the valley of Ajalon (10:11-12). In this land +X is WEST, the way the
-- armies ran: the road climbs out of the east, crosses the open ground under the
-- city, and goes down. Drawn far closer together than they lie; the plan is
-- Creative reconstruction. Pure, in metres; +Z is north here.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Gibeon"
Land.ORIGIN = { 1300, 7700 }
Land.GROUND = 110
Land.BLOCKS = 20 -- the city hill rises to about 21 m
Land.CITY = { 4, -46 }
Land.SPRING = { -52, -9 }
local TOP, LOW = 13, 1.6

Land.PLACES = {
	gibclimb = { at = { -88, 2 }, face = { -60, -2 } },
	gibdawn = { at = { -14, 2 }, face = { 10, -4 } },
	gibfield = { at = { 4, 3 }, face = { 30, 0 } },
	gibchase = { at = { 36, 1 }, face = { 70, 0 } },
}
Land.RAID = {
	cover = {},
	walls = {},
	safe = { { 4, -3 }, { 3, 3 }, { 4, 8 } },
	creep = {},
	free = {},
	toward = { 24, 0 },
	line = { { at = { 25, -5 } }, { at = { 27, 0 } }, { at = { 25, 5 } }, { at = { 30, -2 } } },
	who = "AmoriteMan",
	rush = true, -- "the LORD discomfited them before Israel" (JOS 10:10): they only give way
} :: any
Land.FIELD = { { -22, -14 }, { 46, -14 }, { 46, 16 }, { -22, 16 } }

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
-- The road's middle.
local function road(x: number): number
	return 4 * math.sin(x * 0.06) * smooth((math.abs(x - 12) - 30) / 14)
end
Land.road = road
function Land.height(x: number, z: number): number
	local rough = 0.8 * math.sin(x * 0.13 + 1) * math.cos(z * 0.12) + 0.4 * math.sin(x * 0.3 + z * 0.22)
	local land = LOW + (TOP - LOW) * smooth((x + 92) / 62) -- the climb
	land -= 11 * smooth((x - 46) / 48) -- the going down
	local off = math.abs(z - road(x))
	local level = if x > -26 and x < 44 then smooth((math.max(-z - 15, z - 16)) / 10) else smooth((off - 4) / 9)
	land += rough * level
	land += 4.4 * smooth((off - 7) / 16) * smooth((-30 - x) / 8) -- the pass has sides
	local far = math.sqrt((x - Land.CITY[1]) ^ 2 * 0.5 + (z - Land.CITY[2]) ^ 2)
	land += (TOP + 8 - land) * smooth((34 - far) / 17)
	return land
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - road(x)) < 2.4 then
		return "Sand"
	elseif height > TOP + 2 then
		return "Slate"
	end
	return if x < -40 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "gibspring", group = "gibnight", at = { -51, -5.6 }, object = "Water, running over a stone in the dark", action = "Fill the skin", hold = 0.8, gives = "water", reach = 3.4 },
	{ id = "gibgive", group = "gibnight", at = { -45, 1.6 }, object = "An older man, sitting at the side of the road", action = "Give him the water", hold = 0.6, takes = "water", reach = 3.2, says = { text = "\"I walked round Jericho, right behind you. I can walk up one more hill.\" And he gets up, and does.", label = "Creative reconstruction" } },
	{ id = "gibjars", group = "gibcarry", at = { -15, 11 }, object = "The water carriers' jars", action = "Take up a full one", gives = "water", reach = 3.2 },
	{ id = "gibrelief", group = "gibcarry", at = { -8, 6 }, object = "Men coming back from the front, dry as dust", action = "Pour for them", strokes = 4, hold = 0.8, takes = "water", reach = 3.4 },
} :: { any }

Land.SETS = {
	-- "Great stones from heaven" (JOS 10:11), on the slope ahead and nowhere near.
	hail = { at = { 82, 0 }, draw = function(kit: any)
		local ground = Land.height(82, 0)
		for k = -1, 1 do
			kit.add("Block", { 26, 0.2, 24 }, { 2, 24, k * 24 }, "snow", { name = "Hailfall" })
		end
		for i = 1, 40 do
			local x, z = kit.uneven(i) * 13, kit.uneven(i + 200) * 34
			kit.ball({ 0.6, 0.5, 0.6 }, { x, Land.height(82 + x, z) - ground + 0.16, z }, if i % 2 == 0 then "snow" else "snowShade")
		end
		for i = 0, 11 do
			kit.add("Ball", { 24, 7, 22 }, { kit.uneven(i + 9) * 16, 27 + 2 * kit.uneven(i), -44 + i * 8 }, if i % 2 == 0 then "storm" else "smoke", { name = "HazeSmoke" })
		end
	end },
	fallen = { at = { 82, 0 }, draw = function(kit: any)
		local ground = Land.height(82, 0)
		for i = 1, 70 do
			local x, z = kit.uneven(i) * 15, kit.uneven(i + 200) * 34
			local s = 0.5 + 0.3 * kit.uneven(i + 400)
			kit.ball({ s, s * 0.9, s }, { x, Land.height(82 + x, z) - ground + 0.16, z }, if i % 2 == 0 then "snow" else "snowShade")
		end
	end },
	-- "And thou, Moon, in the valley of Ajalon" (JOS 10:12).
	moon = { at = { 100, 0 }, draw = function(kit: any)
		kit.add("Ball", { 12, 12, 12 }, { 150, 58, 26 }, "snow", { name = "Halo" })
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	-- The city: a wall round the head of its hill, and roofs above it.
	start("City", Land.CITY[1], Land.CITY[2])
	for i = 0, 21 do
		local a = i * math.pi * 2 / 22
		local x, z = math.cos(a) * 19, math.sin(a) * 11.6
		local y = Land.height(Land.CITY[1] + x, Land.CITY[2] + z) - Land.height(Land.CITY[1], Land.CITY[2])
		kit.add("Cylinder", { 5.6, 7, 5.6 }, { x, y + 1, z }, if i % 2 == 0 then "stone" else "rock", { collide = true })
		if i % 3 == 0 then
			kit.add("Block", { 4, 8.4, 4 }, { x * 1.04, y + 1.6, z * 1.04 }, "stoneDark", { collide = true })
			kit.add("Block", { 4.4, 0.4, 4.4 }, { x * 1.04, y + 5.9, z * 1.04 }, "roofTan")
		end
	end
	for i = 0, 15 do
		local x, z = -13 + i % 4 * 8.6, -6 + i // 4 * 3.8
		local tall = 4 + 1.6 * math.abs(kit.uneven(i))
		kit.add("Block", { 5, tall, 3.2 }, { x + i // 4, tall / 2, z }, ({ "plaster", "stone", "brick", "limeShade" })[i % 4 + 1])
		kit.add("Block", { 5.4, 0.3, 3.6 }, { x + i // 4, tall + 0.1, z }, "roofTan")
	end
	start("Gate", 4, -33.4)
	kit.add("Block", { 3, 3.6, 1 }, { 0, 1.6, 0.4 }, "timberDark", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { 3, 6.6, 3 }, { side * 3, 2.6, 0 }, "stoneDark", { collide = true })
	end

	start("Spring", Land.SPRING[1], Land.SPRING[2])
	kit.ball({ 5, 4, 4 }, { 0, 0.6, -2.4 }, "rock", { collide = true })
	kit.ball({ 3, 2.6, 3 }, { 2.4, 0.3, -1.6 }, "rockDark")
	kit.chain({ { 0.2, 1.5, -0.7 }, { 0.3, 1.3, -0.1 }, { 0.36, 0.2, 0.2 } }, 0.12, { "water" })
	kit.ball({ 3, 0.2, 2 }, { 0.6, 0.06, 1.2 }, "water")
	for k = 0, 5 do
		kit.rod({ -1.6 + k * 0.2, 0, 0.8 }, { -1.8 + k * 0.24, 1, 1 }, 0.03, "reed", true)
	end
	start("CarryJars", -15, 12)
	for k = 0, 4 do
		Camp.jar(kit, -1.6 + k * 0.8, 0.3 * (k % 2), 1.2)
	end

	for i = 0, 41 do -- the stony sides of the road
		local x = -94 + i * 4.6
		if x < -28 or x > 46 then
			for _, side in { -1, 1 } do
				start("Sides" .. i % 4, x, road(x) + side * (7 + 2 * kit.uneven(i * 2 + side)))
				local s = 1 + 0.5 * kit.uneven(i + side)
				kit.ball({ 2.6 * s, 1.7 * s, 2.2 * s }, { 0, 0.3, 0 }, if i % 2 == 0 then "rock" else "stoneDark")
				kit.ball({ 1.6 * s, 1.1 * s, 1.6 * s }, { 1.4 * s, 0.1, side * 0.8 }, "rockDark")
			end
		end
	end
	for i, at in { { -70, 18 }, { -64, -20 }, { -40, 20 }, { -34, -22 }, { -20, 28 }, { 8, 30 }, { 24, 26 }, { 34, -28 }, { 40, 30 }, { 60, 18 }, { 64, -18 }, { 76, 24 }, { 80, -24 }, { -82, -16 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[if i % 3 == 0 then "almond" else "olive"](kit, 1.15 + 0.15 * kit.uneven(i), i)
	end
	for i = 1, 150 do
		local x, z = -96 + i * 43 % 190, -60 + i * 29 % 110
		if math.abs(z - road(x)) > 3.4 and Land.height(x, z) < TOP + 4 then
			start(EdenPlants.SOFT, x, z)
			if i % 6 == 0 then
				kit.ball({ 0.9, 0.6, 0.8 }, { 0, 0.14, 0 }, "rock")
			else
				for k = 1, 3 do
					local b = k * 2 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 2 == 0 then "straw" else "grass", true)
				end
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local HILLS, LOWER = { "rock", "grass" }, { "grass", "rock" }
	kit.mountain(0, 0, -150, 130, 40, 3, HILLS)
	kit.mountain(-20, 0, 150, 130, 34, 6, HILLS)
	kit.mountain(-190, 0, 0, 110, 16, 9, HILLS)
	kit.mountain(130, 0, -110, 110, 18, 12, LOWER)
	kit.mountain(140, 0, 110, 110, 16, 15, LOWER)

	start("Return", -84, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -97, 0, 1, 180 }, { 97, 0, 1, 180 }, { 0, 46, 200, 1 }, { 0, -72, 200, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
