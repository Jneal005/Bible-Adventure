--!strict
-- "A plain in the land of Shinar" (GEN 11:2): a flat river plain with clay, reeds,
-- date palms and tar pits, and no building stone. Historical context: period
-- guide. The text does not describe the tower's shape; a stepped brick tower
-- with ramps is a period-style choice. Pure, in metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Shinar"
Land.ORIGIN = { 2600, 600 }
Land.GROUND = 92
Land.WATER = true
Land.FLAT = 1.5
Land.HOME = { -12, 42 } -- a blue doorway, looking north
Land.TOWER = { 14, -36 }
Land.TERRACES = { 6.5, 11.5, 15.5 } -- heights of its three steps
Land.TAR = { 46, 24 }
Land.RIDGE = { 62, 62 }
local FLAT, TOWER = Land.FLAT, Land.TOWER
local FIRST, SECOND, TOP = Land.TERRACES[1], Land.TERRACES[2], Land.TERRACES[3]

Land.PLACES = {
	shinar = { at = { -8, 36 }, face = { 4, 0 } },
	yard = { at = { -30, 14 }, face = { -38, 4 } },
	towerfoot = { at = { -14, -6 }, face = { 10, -30 } },
	terrace = { at = { 12, -20.5, FIRST }, face = { 14, -30 } },
	towerledge = { at = { 18, -24.2, SECOND }, face = { 10, 10 } },
	city = { at = { -14, 34 }, face = { 30, 50 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local out = math.sqrt(x * x + z * z)
	local land = FLAT + 0.2 * math.sin(x * 0.11) * math.sin(z * 0.13) * smooth((out - 62) / 10)
	land += (4.6 - land) * smooth((20 - apart(x, z, Land.RIDGE)) / 14) -- a low ridge to look back from
	land += (-1 - land) * smooth((-x - 56) / 7) -- the river, in the west
	land += (-0.1 - land) * smooth((3.4 - apart(x, z, { -47, 10 })) / 2) -- the clay pit
	return land
end
function Land.kind(x: number, z: number, _: number): string
	if x < -50 + 2 * math.sin(z * 0.4) then
		return "LeafyGrass"
	end
	return if apart(x, z, Land.TOWER) < 30 or apart(x, z, { -36, 6 }) < 14 then "Mud" else "Sand"
end

-- The brick yard and the rising courses (GEN 11:3-4).
Land.SPOTS = {
	{ id = "claypit", group = "yard", at = { -47, 10 }, object = "Clay pit", action = "Dig a load of clay", hold = 0.8, gives = "clay", sound = "dig", reach = 3.4 },
	{ id = "bank", group = "yard", at = { -53, 1 }, object = "River bank", action = "Fill a jar", hold = 0.5, gives = "water" },
	{ id = "chaff", group = "yard", at = { -29, 13 }, object = "Chopped straw", action = "Take an armful", gives = "straw" },
	{ id = "mixclay", group = "yard", at = { -38, 8 }, object = "Mixing pit", action = "Tip in the clay", takes = "clay" },
	{ id = "mixwater", group = "yard", at = { -39.6, 6 }, object = "Mixing pit", action = "Pour in the water", takes = "water" },
	{ id = "mixstraw", group = "yard", at = { -36.4, 6 }, object = "Mixing pit", action = "Scatter the straw", takes = "straw" },
	{ id = "mould", group = "kiln", at = { -32, 1 }, object = "Wooden mould", action = "Press the clay in", hold = 0.5, strokes = 4, sound = "dig", says = { text = "A row of wet bricks lies in the sun. In the summer heat they dry hard.", label = "Creative reconstruction" } },
	{ id = "stack", group = "kiln", at = { -23.4, -3 }, object = "Kiln", action = "Stack the dry bricks inside", hold = 0.5, strokes = 3, after = "mould" },
	{ id = "fire", group = "kiln", at = { -21, -5 }, object = "Fire hole", action = "Feed the fire", hold = 0.5, strokes = 4, after = "stack", says = { text = "The fire roars through the openings. Keep it high, or the bricks come out soft.", label = "Creative reconstruction" } },
	{ id = "knock", group = "kiln", at = { -18.5, -1.5 }, object = "Finished bricks", action = "Knock two together", after = "fire", sound = "tap", says = { text = "One rings clear and hard. One from the cold edge of the kiln cracks in your hand, and you throw it aside.", label = "Creative reconstruction" } },
	{ id = "tarpit", group = "tar", at = { Land.TAR[1], Land.TAR[2] }, object = "Slime pit", action = "Fill a jar", hold = 0.8, gives = "slime", reach = 4 },
	{ id = "tarvat", group = "tar", at = { -9, -11 }, object = "Great jar", action = "Pour in the slime", takes = "slime", says = { text = "It is black and thick. Warmed, it holds brick to brick and keeps water out.", label = "Creative reconstruction" } },

	{ id = "pile1", group = "course1", at = { -9, -14 }, object = "Burned bricks", action = "Take a stack", gives = "brick" },
	{ id = "jar1", group = "course1", at = { -11.5, -13 }, object = "Jar of slime", action = "Take it up", gives = "slime" },
	{ id = "c1a", group = "course1", at = { 6, -20, FIRST }, object = "Marked course", action = "Spread the slime", takes = "slime" },
	{ id = "c1b", group = "course1", at = { 8.6, -20, FIRST }, object = "Marked course", action = "Set the bricks", takes = "brick", after = "c1a", sound = "tap" },
	{ id = "pile2", group = "course2", at = { 22, -20, FIRST }, object = "Burned bricks", action = "Take a stack", gives = "brick" },
	{ id = "jar2", group = "course2", at = { 25, -20, FIRST }, object = "Jar of slime", action = "Take it up", gives = "slime" },
	{ id = "c2a", group = "course2", at = { 6, -25, SECOND }, object = "Marked course", action = "Spread the slime", takes = "slime" },
	{ id = "c2b", group = "course2", at = { 8.6, -25, SECOND }, object = "Marked course", action = "Set the bricks", takes = "brick", after = "c2a", sound = "tap" },
	{ id = "pile3", group = "course3", at = { 22, -25.4, SECOND }, object = "Burned bricks", action = "Take a stack", gives = "brick" },
	{ id = "jar3", group = "course3", at = { 24.6, -25.4, SECOND }, object = "Jar of slime", action = "Take it up", gives = "slime" },
	{ id = "c3a", group = "course3", at = { 11, -34, TOP }, object = "Top course", action = "Spread the slime", takes = "slime" },
	{ id = "c3b", group = "course3", at = { 13.6, -34, TOP }, object = "Top course", action = "Set the bricks", takes = "brick", after = "c3a", sound = "tap" },
} :: { any }

local function from(kit: any, first: number, name: string)
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end

-- A flat-roofed mud-brick house, drawn round its own middle; the door is to +Z.
local function house(kit: any, wide: number, deep: number, tall: number, door: string, seed: number)
	local wall = if seed % 3 == 0 then "plaster" elseif seed % 3 == 1 then "brick" else "brickDark"
	kit.add("Block", { wide, tall, deep }, { 0, tall / 2, 0 }, wall, { collide = true })
	kit.add("Block", { wide + 0.3, 0.22, deep + 0.3 }, { 0, tall + 0.05, 0 }, "roofTan")
	for _, side in { -1, 1 } do -- a low wall round the roof
		kit.add("Block", { wide + 0.3, 0.4, 0.2 }, { 0, tall + 0.3, side * (deep / 2 + 0.05) }, wall)
		kit.add("Block", { 0.2, 0.4, deep + 0.3 }, { side * (wide / 2 + 0.05), tall + 0.3, 0 }, wall)
	end
	kit.add("Block", { 1.15, 2.0, 0.12 }, { 0, 1.0, deep / 2 + 0.03 }, "bark")
	kit.add("Block", { 1.5, 0.22, 0.18 }, { 0, 2.08, deep / 2 + 0.05 }, door)
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.2, 2.0, 0.18 }, { side * 0.66, 1.0, deep / 2 + 0.05 }, door)
	end
	for k = 1, 3 do -- beam ends
		kit.rod({ (k - 2) * wide * 0.3, tall - 0.25, deep / 2 }, { (k - 2) * wide * 0.3, tall - 0.25, deep / 2 + 0.35 }, 0.07, "wood", true)
	end
	if seed % 2 == 0 then
		kit.add("Block", { 0.5, 0.4, 0.1 }, { wide * 0.32, tall * 0.68, deep / 2 + 0.02 }, "lurk")
	end
end

-- A house of bundled reeds, bent into arches.
local function reedHut(kit: any)
	for k = 0, 4 do
		local z = -2 + k
		kit.chain({ { -1.5, 0, z }, { -1.4, 1.3, z }, { -0.8, 2.1, z }, { 0, 2.35, z }, { 0.8, 2.1, z }, { 1.4, 1.3, z }, { 1.5, 0, z } }, 0.11, { "straw", "reed" })
	end
	for _, p in { { -1.46, 0.7, 1.4, 0.06 }, { -1.1, 1.72, 1.0, 0.62 }, { -0.4, 2.24, 0.9, 1.25 }, { 0.4, 2.24, 0.9, -1.25 }, { 1.1, 1.72, 1.0, -0.62 }, { 1.46, 0.7, 1.4, -0.06 } } do
		kit.add("Block", { 0.1, p[3], 4.1 }, { p[1], p[2], 0 }, "straw", { axis = { math.sin(p[4]), math.cos(p[4]), 0 }, collide = math.abs(p[1]) > 1.2 })
	end
	kit.add("Block", { 2.6, 1.9, 0.1 }, { 0, 0.95, -1.95 }, "reed", { collide = true })
end

local function step(kit: any, wide: number, low: number, high: number, seed: number)
	local tall, half = high - low, wide / 2
	kit.add("Block", { wide, tall, wide }, { 0, low + tall / 2 - FLAT, 0 }, "brickFired", { collide = true })
	for k = 1, 2 do -- a black line of slime between the courses
		kit.add("Block", { wide + 0.06, 0.09, wide + 0.06 }, { 0, low + tall * k / 3 - FLAT, 0 }, "pitch")
	end
	local count = math.floor(wide / 3)
	for k = 0, count do
		local at = -half + 0.6 + (wide - 1.2) * k / count
		for _, side in { -1, 1 } do -- shallow buttresses on every face
			kit.add("Block", { 0.9, tall - 0.1, 0.3 }, { at, low + tall / 2 - FLAT, side * (half + 0.1) }, if (k + seed) % 2 == 0 then "brick" else "brickFired")
			kit.add("Block", { 0.3, tall - 0.1, 0.9 }, { side * (half + 0.1), low + tall / 2 - FLAT, at }, if (k + seed) % 2 == 0 then "brick" else "brickFired")
		end
	end
end
-- A course laid by the player, and the marks that ask for it. "x" and "z" are
-- from the tower's middle, "high" above the ground.
local function course(kit: any, id: string, x: number, z: number, high: number, color: string, thick: number)
	local first = #kit.specs + 1
	for k = -1, 1, 2 do
		kit.add("Block", { 0.08, 0.5, 0.08 }, { x + k * 1.15, high + 0.25, z - 0.5 }, "wood")
	end
	kit.rod({ x - 1.15, high + 0.42, z - 0.5 }, { x + 1.15, high + 0.42, z - 0.5 }, 0.015, "cloth", true)
	from(kit, first, "Before_" .. id)
	first = #kit.specs + 1
	if thick < 0.1 then
		kit.add("Block", { 2.3, thick, 0.9 }, { x, high + thick / 2, z - 0.9 }, color)
	else
		for k = 0, 5 do
			kit.add("Block", { 0.72, 0.3, 0.42 }, { x - 0.76 + k % 3 * 0.76, high + 0.16, z - 1.12 + k // 3 * 0.46 }, if k % 2 == 0 then color else "brick")
		end
	end
	from(kit, first, "After_" .. id)
end
local function heap(kit: any, x: number, z: number, high: number)
	for k = 0, 11 do
		kit.add("Block", { 0.42, 0.14, 0.3 }, { x - 0.45 + k % 3 * 0.45, high + 0.08 + k // 6 * 0.15, z - 0.16 + k // 3 % 2 * 0.32 }, if k % 2 == 0 then "brickFired" else "brick")
	end
end
local function pot(kit: any, x: number, z: number, high: number, inside: string, size: number)
	kit.ball({ 0.6 * size, 0.7 * size, 0.6 * size }, { x, high + 0.33 * size, z }, "brickDark")
	kit.add("Cylinder", { 0.36 * size, 0.24 * size, 0.36 * size }, { x, high + 0.68 * size, z }, "brickDark")
	kit.add("Cylinder", { 0.3 * size, 0.03, 0.3 * size }, { x, high + 0.8 * size, z }, inside)
end

Land.SETS = {
	-- The first great step, with its ramp.
	tower1 = { at = TOWER, draw = function(kit: any)
		step(kit, 36, FLAT, FIRST, 0)
		local rise, run = FIRST - FLAT, 22
		local long = math.sqrt(rise * rise + run * run)
		kit.add("Block", { long + 0.3, 0.3, 2.6 }, { -9, rise / 2 - 0.15, 19.4 }, "timber", { axis = { -rise / long, run / long, 0 }, collide = true })
		for k = 0, 5 do -- what carries the ramp
			local x = -18 + k * 4
			local high = math.max(0.3, (x + 20) / run * rise - 0.2)
			kit.add("Block", { 0.5, high, 2.4 }, { x, high / 2, 19.4 }, "brick")
		end
		kit.add("Block", { 4.2, rise, 2.6 }, { 4, rise / 2, 19.4 }, "brick", { collide = true })
		course(kit, "c1a", 6 - TOWER[1], -20 - TOWER[2], rise, "pitch", 0.06)
		course(kit, "c1b", 8.6 - TOWER[1], -20 - TOWER[2], rise, "brickFired", 0.3)
		heap(kit, -9 - TOWER[1], -14 - TOWER[2], 0)
		pot(kit, -11.5 - TOWER[1], -13 - TOWER[2], 0, "pitch", 1)
	end },
	-- The second, with a stair of scaffold on its west side.
	tower2 = { at = TOWER, draw = function(kit: any)
		step(kit, 25, FIRST, SECOND, 1)
		local low = FIRST - FLAT
		for k = 1, 8 do
			kit.add("Block", { 1.7, k * 0.6, 2.2 }, { -13.5, low + k * 0.3, -9.5 + k * 2.2 }, if k % 2 == 0 then "timber" else "wood", { collide = true })
		end
		kit.add("Block", { 1.7, 4.95, 2.6 }, { -13.5, low + 2.475, 10.4 }, "timber", { collide = true })
		course(kit, "c2a", 6 - TOWER[1], -25 - TOWER[2], SECOND - FLAT, "pitch", 0.06)
		course(kit, "c2b", 8.6 - TOWER[1], -25 - TOWER[2], SECOND - FLAT, "brickFired", 0.3)
		heap(kit, 22 - TOWER[1], -20 - TOWER[2], low)
		pot(kit, 25 - TOWER[1], -20 - TOWER[2], low, "pitch", 1)
	end },
	-- The third, not finished: blocks to jump up on the east.
	tower3 = { at = TOWER, draw = function(kit: any)
		step(kit, 15, SECOND, TOP, 0)
		local low = SECOND - FLAT
		for k = 1, 4 do -- solid, so nobody slips in underneath
			local high = k * 0.8
			kit.add("Block", { 1.7, high, 2.3 }, { 8.4, low + high / 2, 6.5 - k * 2.5 }, if k % 2 == 0 then "brick" else "timber", { collide = true })
		end
		for k = 0, 6 do -- the top course is only begun
			kit.add("Block", { 1.6, 0.5 + 0.2 * (k % 3), 1.2 }, { -6.2 + k * 2, TOP - FLAT + 0.2, -6.4 }, "brick", { collide = true })
		end
		course(kit, "c3a", 11 - TOWER[1], -34 - TOWER[2], TOP - FLAT, "pitch", 0.06)
		course(kit, "c3b", 13.6 - TOWER[1], -34 - TOWER[2], TOP - FLAT, "brickFired", 0.3)
		heap(kit, 22 - TOWER[1], -25.4 - TOWER[2], low)
		pot(kit, 24.6 - TOWER[1], -25.4 - TOWER[2], low, "pitch", 1)
	end },
	-- Pulled away in the confusion.
	ladder = { at = { 14, -23.1 }, draw = function(kit: any)
		local low, high = FIRST - FLAT, SECOND - FLAT + 0.9
		for _, side in { -1, 1 } do
			kit.rod({ side * 0.32, low, 0.2 }, { side * 0.32, high, 0.05 }, 0.06, "wood", true)
		end
		for k = 1, 13 do
			kit.rod({ -0.32, low + k * 0.42, 0.14 }, { 0.32, low + k * 0.42, 0.14 }, 0.04, "timber", true)
		end
		kit.add("Block", { 0.56, high - low, 0.56 }, { 0, (low + high) / 2, 0 }, "wood", { name = "Ladder", hidden = true })
	end },
	-- The city that grows round it (GEN 11:4).
	city = { at = { 0, 0 }, draw = function(kit: any)
		for i, at in { { 22, 12 }, { 33, 10 }, { 20, 26 }, { 32, 28 }, { 8, 22 }, { 10, 38 }, { 24, 42 }, { 36, 44 }, { 48, 8 }, { 52, -8 }, { 46, -22 }, { -26, 30 }, { -28, 46 }, { 4, 54 }, { -16, -30 }, { -18, -46 } } do
			local first = #kit.specs + 1
			house(kit, 5 + i % 3 * 0.8, 4.6 + i % 2, 2.9 + i % 4 * 0.5, ({ "red", "yellow", "timber", "redPale" })[i % 4 + 1], i)
			for k = first, #kit.specs do
				local p = kit.specs[k].position
				p[1], p[3] = p[1] + at[1], p[3] + at[2]
			end
		end
		for k = 0, 9 do -- bricks and jars left about the streets
			heap(kit, 14 + k % 5 * 7, 18 + k // 5 * 16, 0)
		end
	end },
	-- Work gone wrong after GEN 11:7: bricks where nobody asked for them.
	muddle = { at = { 14, 2 }, draw = function(kit: any)
		for k = 0, 8 do
			local a = k * 2.4
			heap(kit, math.cos(a) * (3 + k), math.sin(a) * (2 + k * 0.6), k % 3 * 0.1)
		end
		for k = 0, 2 do
			kit.rod({ -4 + k * 3, 0.08, 3 + k }, { -1 + k * 3, 0.1, 5 - k }, 0.06, "wood", true)
		end
	end },
	-- What the player sees of home: a cloth, and the blue doorway.
	cloth = { at = { 2, 30 }, draw = function(kit: any)
		for _, side in { -1, 1 } do
			kit.rod({ side * 1.4, 0, 0 }, { side * 1.4, 2.1, 0 }, 0.06, "wood")
		end
		kit.rod({ -1.4, 2.05, 0 }, { 1.4, 2.05, 0 }, 0.03, "wool", true)
		for k = 0, 4 do
			kit.add("Block", { 0.5, 1.2, 0.06 }, { -1 + k * 0.5, 1.42, 0 }, if k % 2 == 0 then "doorBlue" else "yellow")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end

	start("Home", Land.HOME[1], Land.HOME[2], 0, true)
	house(kit, 6, 5, 3, "doorBlue", 3)
	for k = 0, 2 do
		pot(kit, 2 + k * 0.55, 3.1 + k % 2 * 0.3, 0, "water", 0.8 - k * 0.12)
	end
	for i, at in { { -26, 38 }, { 4, 46 }, { 14, 34 } } do
		start("Hut" .. i, at[1], at[2], 0, i % 2 == 0)
		reedHut(kit)
	end
	for i, at in { { 6, 26 }, { -20, 24 } } do -- bread ovens
		start("Ovens", at[1], at[2])
		kit.ball({ 1.5, 1.3, 1.5 }, { 0, 0.35, 0 }, "brick")
		kit.ball({ 0.55, 0.45, 0.3 }, { 0, 0.35, 0.66 }, "lurk")
		kit.add("Ball", { 0.3, 0.3, 0.2 }, { 0, 0.32, 0.78 }, "flame", { name = "Fire" })
		assert(i)
	end

	-- The brick yard.
	start("Pit", -38, 6)
	kit.add("Cylinder", { 4.2, 0.12, 3.4 }, { 0, 0.02, 0 }, "brickWet")
	for k = 0, 11 do
		local a = k * math.pi / 6
		kit.ball({ 0.9, 0.36, 0.7 }, { math.cos(a) * 2.1, 0.06, math.sin(a) * 1.75 }, "clod")
	end
	local function after(id: string, group: string, x: number, z: number, draw: () -> ())
		start(group, x, z)
		local first = #kit.specs + 1
		draw()
		from(kit, first, "After_" .. id)
	end
	after("mixclay", "Mix", -38, 7.2, function()
		kit.ball({ 1.4, 0.35, 0.9 }, { 0, 0.1, 0 }, "clodDark")
	end)
	after("mixwater", "Mix", -38.6, 5.6, function()
		kit.add("Cylinder", { 1.5, 0.05, 1.2 }, { 0, 0.1, 0 }, "water")
	end)
	after("mixstraw", "Mix", -37.2, 5.6, function()
		for k = 0, 8 do
			kit.rod({ -0.5 + k * 0.12, 0.12, math.sin(k) * 0.4 }, { -0.2 + k * 0.1, 0.14, math.cos(k * 2) * 0.5 }, 0.02, "straw", true)
		end
	end)
	start("Mould", -32, 1)
	for _, side in { -1, 1 } do
		kit.add("Block", { 1.3, 0.14, 0.07 }, { 0, 0.09, side * 0.24 }, "timber")
		kit.add("Block", { 0.07, 0.14, 0.5 }, { side * 0.63, 0.09, 0 }, "timber")
	end
	for k = 0, 23 do -- yesterday's bricks, drying
		kit.add("Block", { 0.42, 0.14, 0.42 }, { -3.4 + k % 8 * 0.55, 0.08, -1.4 - k // 8 * 0.55 }, if k % 2 == 0 then "brick" else "brickWet")
	end
	after("mould", "Drying", -32, 1.2, function()
		for k = 0, 9 do
			kit.add("Block", { 0.42, 0.14, 0.42 }, { 1.2 + k % 5 * 0.55, 0.08, -0.4 - k // 5 * 0.55 }, "brickWet")
		end
	end)
	start("Chaff", -28.6, 14)
	kit.ball({ 2, 1.1, 1.7 }, { 0, 0.3, 0 }, "straw")
	kit.ball({ 1.2, 0.8, 1.1 }, { 0.8, 0.25, 0.4 }, "barley")
	start("Kiln", -22, -6)
	kit.turned({ { 0, 1.9 }, { 1.2, 1.85 }, { 2.2, 1.35 }, { 2.9, 0.7 } }, "brick", 0.35)
	kit.add("Cylinder", { 3.4, 2, 3.4 }, { 0, 1, 0 }, "brickDark", { collide = true })
	kit.ball({ 0.9, 0.8, 0.4 }, { 1, 0.4, 1.65 }, "lurk")
	kit.add("Ball", { 0.55, 0.5, 0.3 }, { 1, 0.35, 1.78 }, "flame", { name = "Kiln" })
	for k = 0, 3 do
		kit.add("Ball", { 0.8 + k * 0.5, 0.7 + k * 0.4, 0.8 + k * 0.5 }, { k * 0.5, 3.3 + k * 1.1, -k * 0.3 }, "smoke", { name = "HazeSmoke" })
	end
	start("Baked", -18.5, -2)
	heap(kit, 0, 0, 0)
	heap(kit, 0.2, 0.9, 0)

	start("Tar", Land.TAR[1], Land.TAR[2])
	kit.add("Cylinder", { 6, 0.1, 4.6 }, { 0, 0.02, 0 }, "pitch")
	for k = 0, 3 do
		kit.ball({ 0.7, 0.3, 0.7 }, { math.cos(k * 1.9) * 1.6, 0.05, math.sin(k * 1.9) * 1.2 }, "pitch")
	end
	for k = 0, 12 do
		local a = k * math.pi * 2 / 13
		kit.ball({ 1, 0.4, 0.8 }, { math.cos(a) * 3.1, 0.04, math.sin(a) * 2.4 }, if k % 2 == 0 then "clod" else "clodDark")
	end
	start("Vat", -9, -11)
	pot(kit, 0, 0, 0, "lurk", 1.7)

	-- River reeds, palms and dry tufts.
	for i = 1, 46 do
		local z = -80 + i * 3.4
		start(EdenPlants.SOFT, -55 - 2.5 * ((i * 0.618) % 1), z)
		for k = 1, 5 do
			kit.rod({ k * 0.14 - 0.4, 0, 0.07 * k }, { k * 0.18 - 0.5, 1.7 + 0.35 * kit.uneven(i + k), 0.1 * k }, 0.026, if k % 2 == 0 then "reed" else "grass", true)
		end
	end
	for i, at in { { -50, -14 }, { -51, 24 }, { -49, 36 }, { -50, -30 }, { -46, 52 }, { -32, 24 }, { 2, 16 }, { 40, 34 }, { 56, 30 }, { -30, 60 }, { 28, 58 }, { -44, -44 } } do
		start("Palms" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw.palm(kit, 1.15 + 0.15 * kit.uneven(i), i)
	end
	for i = 1, 60 do
		local a, out = i * 2.4, 20 + 60 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x > -48 and apart(x, z, TOWER) > 30 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				kit.rod({ 0, 0, 0 }, { math.cos(k * 1.6 + i) * 0.2, 0.32, math.sin(k * 1.6 + i) * 0.2 }, 0.02, if i % 3 == 0 then "reed" else "straw", true)
			end
		end
	end
	start("Return", -17, 37)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "brickDark", { name = "LandReturn", collide = true })
	for i, wall in { { -62, 0, 1, 170 }, { 80, 0, 1, 170 }, { 9, 80, 150, 1 }, { 9, -76, 150, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 70, wall[4] }, { 0, 25, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
