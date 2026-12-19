--!strict
-- The land of bondage, for EXO 1-2 and later EXO 5-12: a village of the children
-- of Israel, the brick yard where they are made to serve, the treasure city going
-- up beside it (EXO 1:11), and the river's brink (EXO 2:3). Mud, chopped straw,
-- wooden moulds and rows of bricks in the sun are Historical context (period
-- guide, Exodus); the plan of it is Creative reconstruction. Pure, in metres;
-- +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Nile = require("./Nile")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Bondage"
Land.ORIGIN = { 600, 2900 }
Land.GROUND = 92
Land.WATER = true
local LEVEL = 1.6
Land.PIT = { -14, -34 }
Land.DRYING = { -14, -18 }
Land.STACKED = { 13, -26 } -- a long wall of finished bricks, and what is behind it
Land.FIRE = { -6, -8 }
Land.ARK = { 62.4, 7.4 }
Land.HIDE = { 53.4, 11.4 } -- deep in the reeds
Land.BORDER = -34 -- the stones between Goshen and the Egyptians' fields (EXO 8:22)
-- Doors open on the lane at z = 20, from both sides; one more row stands behind.
Land.HOUSES = {
	{ -22, 12, false }, { -12, 12, false }, { 10, 12, false }, { 20, 12, false }, { 30, 12, false },
	{ -22, 28, true }, { -12, 28, true }, { 10, 28, true }, { 20, 28, true }, { 30, 28, true },
	{ -16, 46, true }, { -5, 46, true }, { 8, 46, true }, { 19, 46, true },
} :: { { any } }
Land.HOME = { -12, 12 }

Land.PLACES = {
	brickyard = { at = { -8, -28 }, face = { -15, -32 } },
	brickpath = { at = { 2, -14 }, face = { -14, -26 } },
	lanenight = { at = { -10, 17.4 }, face = { 10, 20 } },
	lanedawn = { at = { 12, 18.6 }, face = { 30, 19 } },
	reedsdawn = { at = Land.HIDE, face = Land.ARK },
	eldersmeet = { at = { 7.6, 19.4 }, face = { 0.5, 18.4 } },
	yardnight = { at = { -4, -4.6 }, face = { -7, -10 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function shore(z: number): number
	return 56 + 2 * math.sin(z * 0.07)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function canal(x: number, z: number): number -- how far into the water channel, 0 to 1
	return smooth((2.6 - math.abs(z + 46)) / 1.4) * smooth((x + 30) / 3)
end
function Land.height(x: number, z: number): number
	local land = LEVEL + 0.12 * math.sin(x * 0.09 + 1) * math.cos(z * 0.08) * smooth((math.abs(z - 20) - 12) / 8)
	land += 5 * smooth((z - 66) / 18) + 4 * smooth((-z - 66) / 18)
	land -= 1.3 * canal(x, z)
	return land + (-1.6 - land) * smooth((x - shore(z)) / 6)
end
function Land.kind(x: number, z: number, _: number): string
	if x > shore(z) + 1.5 then
		return "Sand"
	elseif apart(x, z, Land.PIT) < 6 or canal(x, z) > 0.1 then
		return "Mud"
	elseif x < Land.BORDER - 2 and z > -22 then
		return if math.abs(z % 12 - 6) < 1 then "Mud" else "LeafyGrass"
	elseif z < -8 and x < 24 and z > -60 then -- the yard, trodden bare
		return "Sand"
	elseif math.abs(z - 20) < 3.4 and x > -28 and x < 46 or math.abs(x) < 2.6 and z > -12 and z < 44 then
		return "Sand"
	elseif math.abs(z - 37) < 2.6 and x > -24 and x < 28 then
		return "Sand"
	end
	return if math.sin(x * 0.12 + 2) * math.sin(z * 0.1) > 0.88 then "Mud" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
local function door(n: number, id: string, group: string, says: string): any
	local at = Land.HOUSES[n]
	return { id = id, group = group, at = { at[1], at[2] + (if at[3] then -3.1 else 3.1) }, object = "A neighbour's door", action = "Knock softly, and tell them", hold = 0.6, reach = 2.6, sound = "tap", says = { text = says, label = ADDED } }
end
Land.SPOTS = {
	-- "In morter, and in brick" (EXO 1:14): water, mud and straw, the mould, the sun.
	{ id = "brwater", group = "brickday", at = { -6, -43 }, object = "The channel", action = "Fill a jar", hold = 0.5, gives = "water", reach = 3.2 },
	{ id = "brpour", group = "brickday", at = { -11.6, -32.2 }, object = "The mud pit", action = "Pour in the water", takes = "water", reach = 3 },
	{ id = "brstraw", group = "brickday", at = { -24, -36 }, object = "Chopped straw", action = "Take an armful", gives = "straw", reach = 3 },
	{ id = "brtip", group = "brickday", at = { -16.6, -32.2 }, object = "The mud pit", action = "Scatter the straw", takes = "straw", after = "brpour", reach = 3 },
	{ id = "brtread", group = "brickday", at = { -14, -31.2 }, object = "Mud and straw", action = "Tread it in with your feet", hold = 0.5, strokes = 4, after = "brtip", reach = 3.2, sound = "dig", says = { text = "The straw holds the mud together while it dries. Without it, a brick crumbles.", label = PERIOD } },
	{ id = "brmould", group = "brickshape", at = { -14, -24 }, object = "Wooden mould", action = "Press the mud in, and lift the mould away", hold = 0.5, strokes = 4, reach = 3, sound = "dig" },
	{ id = "brdry", group = "brickshape", at = { -7.6, -18 }, object = "Dry bricks", action = "Take up a load", gives = "brick", reach = 3 },
	{ id = "brstack", group = "brickshape", at = { 4, -20 }, object = "Your stack", action = "Set them on it", takes = "brick", after = "brmould", reach = 3, sound = "tap" },
	{ id = "brrest", group = "brickrest", at = { -1.4, -30 }, object = "A strip of shade", action = "Rest your back", hold = 1.2, reach = 2.6, says = { text = "He is shouting at somebody else. You breathe, and nobody sees.", label = ADDED } },
	{ id = "brdry2", group = "brickmore", at = { -7.6, -18.02 }, object = "Dry bricks", action = "Take up a load", gives = "brick", reach = 3 },
	{ id = "brstack2", group = "brickmore", at = { 4, -20.02 }, object = "Your stack", action = "Set them on it", takes = "brick", reach = 3, sound = "tap" },
	{ id = "brstack3", group = "brickmore", at = { 5.6, -20 }, object = "Your stack", action = "Set them on it, higher", takes = "brick", after = "brstack2", reach = 3, sound = "tap", says = { text = "It is as high as you can reach. Tomorrow he will ask for more.", label = ADDED } },
	-- The night of EXO 1:22.
	door(3, "doorwarn1", "warnings", "A whisper through the wood: thank you. Inside, a lamp goes out."),
	door(9, "doorwarn2", "warnings", "Nobody answers, but you hear feet, and something soft being wrapped in a blanket."),
	door(5, "doorwarn3", "warnings", "An old man opens a little way. He lays his hand on your head, and shuts the door again."),
	-- Years afterwards.
	{ id = "brdry3", group = "brickgrown", at = { -7.6, -18.04 }, object = "Dry bricks", action = "Take up a load", gives = "brick", reach = 3 },
	{ id = "brwall", group = "brickgrown", at = { 11.6, -24 }, object = "The long wall of bricks", action = "Set them on the end", takes = "brick", reach = 3, sound = "tap" },
	{ id = "brscuff", group = "brickbehind", at = { 18, -27 }, object = "Behind the bricks", action = "Look", hold = 0.6, reach = 3.4, says = { text = "Nobody is here. The sand is scuffed and then smoothed over, as if someone had done it in a hurry.", label = ADDED } },
	{ id = "brpray", group = "brickpray", at = { -6, -6 }, object = "With the others", action = "Pray", hold = 2, strokes = 3, reach = 4.4, sound = "breath" },
} :: { any }

local function named(kit: any, name: string, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end
local function pile(kit: any, x: number, z: number, wide: number, rows: number, high: number, color: string?)
	for row = 0, rows - 1 do
		for k = 0, wide - 1 do
			kit.add("Block", { 0.44, 0.17, 0.9 }, { x + (k - (wide - 1) / 2) * 0.47, high + 0.1 + row * 0.18, z }, if color then color elseif (k + row) % 2 == 0 then "brick" else "brickDark")
		end
	end
end
-- "An ark of bulrushes", daubed "with slime and with pitch" (EXO 2:3).
local function ark(kit: any, open: boolean)
	kit.add("Block", { 0.96, 0.06, 0.5 }, { 0, 0.05, 0 }, "pitch")
	for k = 0, 3 do
		local wide = 1.0 + k * 0.05
		for _, side in { -1, 1 } do
			kit.rod({ -wide / 2, 0.08 + k * 0.1, side * 0.27 }, { wide / 2, 0.08 + k * 0.1, side * 0.27 }, 0.06, if k < 2 then "pitch" else "reed")
			kit.rod({ side * wide / 2, 0.08 + k * 0.1, -0.27 }, { side * wide / 2, 0.08 + k * 0.1, 0.27 }, 0.06, if k < 2 then "pitch" else "straw")
		end
	end
	if open then
		kit.ball({ 0.8, 0.12, 0.4 }, { 0, 0.22, 0 }, "cloth")
		for k = 0, 3 do
			kit.rod({ -0.5, 0.16 + k * 0.1, 0.44 + k * 0.05 }, { 0.5, 0.16 + k * 0.1, 0.44 + k * 0.05 }, 0.06, "reed")
		end
	else
		for k = -2, 2 do
			kit.rod({ -0.52, 0.5 + 0.03 * (2 - math.abs(k)), k * 0.11 }, { 0.52, 0.5 + 0.03 * (2 - math.abs(k)), k * 0.11 }, 0.065, if k % 2 == 0 then "reed" else "straw")
		end
	end
end
Land.SETS = {
	ark = { at = Land.ARK, draw = function(kit: any)
		local first = #kit.specs + 1
		ark(kit, false)
		for i = first, #kit.specs do -- it rides on the water, whatever the bed below does
			kit.specs[i].position[2] -= Land.height(Land.ARK[1], Land.ARK[2])
		end
	end },
	arkopen = { at = { 54.6, 5.4 }, draw = function(kit: any)
		ark(kit, true)
	end },
	-- What is left to see of EXO 2:12.
	scuffs = { at = { 18, -27 }, draw = function(kit: any)
		for k = 0, 11 do
			kit.ball({ 0.9 + 0.3 * kit.uneven(k), 0.09, 0.5 }, { 1.3 * kit.uneven(k + 3), 0.02, 0.9 * kit.uneven(k * 5) }, if k % 3 == 0 then "clodDark" else "clod")
		end
		kit.rod({ 1.4, 0.06, -1 }, { 2.3, 0.06, -0.5 }, 0.026, "bark") -- a taskmaster's stick
	end },
	lamps = { at = { 0, 0 }, draw = function(kit: any)
		for n, at in Land.HOUSES do
			if n % 2 == 1 then
				local side = if at[3] then -1 else 1
				kit.add("Ball", { 0.16, 0.24, 0.16 }, { at[1] + 1.2, 1.5, at[2] + side * 2.75 }, "flameLight", { name = "Lamp" })
				kit.ball({ 0.26, 0.1, 0.22 }, { at[1] + 1.2, 1.36, at[2] + side * 2.75 }, "brickDark")
			end
		end
	end },
	fire = { at = Land.FIRE, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned == true, y or Land.height(x, z))
	end

	-- The village: mud-brick houses with two side posts and a lintel to each door.
	for n, at in Land.HOUSES do
		start("House" .. n, at[1], at[2], LEVEL - 0.03, at[3])
		Houses.house(kit, 6, 5, 2.7 + 0.2 * (n % 3), if n % 2 == 0 then "timber" else "timberDark", n)
		Houses.pot(kit, 2, 2.95, 0, "water", 0.85)
		if n % 3 == 0 then
			Camp.quern(kit, -2, 3.1)
		elseif n % 3 == 1 then -- a bench of brick
			kit.add("Block", { 1.4, 0.4, 0.5 }, { -2, 0.2, 2.85 }, "brick", { collide = true })
		end
		if n % 4 == 1 then -- a reed awning on the roof
			for _, x in { -2, 2 } do
				kit.rod({ x, 2.8, 1.6 }, { x, 4.4, 1.6 }, 0.05, "wood", true)
				kit.rod({ x, 2.8, -1.6 }, { x, 4.4, -1.6 }, 0.05, "wood", true)
			end
			kit.add("Block", { 4.6, 0.1, 3.8 }, { 0, 4.42, 0 }, "reed")
		end
	end
	for i, at in { { 2, 30 }, { -4, 30.6 }, { 25.6, 15 }, { 14, 40 } } do -- bread ovens
		start("Oven" .. i, at[1], at[2])
		kit.ball({ 1.4, 1.2, 1.4 }, { 0, 0.35, 0 }, "brick")
		kit.ball({ 0.5, 0.4, 0.3 }, { 0, 0.34, 0.62 }, "lurk")
		kit.add("Ball", { 0.28, 0.26, 0.2 }, { 0, 0.3, 0.72 }, "flame", { name = "Fire" })
	end
	for _, at in { { 34, 44 }, { -26, 44 } } do -- folds for the flocks
		start("Fold", at[1], at[2])
		Camp.fold(kit, 4.4)
	end

	-- The brick yard.
	start("Pit", Land.PIT[1], Land.PIT[2])
	kit.add("Cylinder", { 6, 0.12, 4.8 }, { 0, 0.03, 0 }, "brickWet")
	for k = 0, 15 do
		local a = k * math.pi / 8
		kit.ball({ 1, 0.36, 0.8 }, { math.cos(a) * 3.1, 0.06, math.sin(a) * 2.5 }, if k % 2 == 0 then "clod" else "clodDark")
	end
	named(kit, "After_brpour", function()
		kit.add("Cylinder", { 2.6, 0.05, 1.9 }, { 0.9, 0.11, 0.6 }, "water")
	end)
	named(kit, "After_brtip", function()
		for k = 0, 13 do
			kit.rod({ -1.4 + k * 0.2, 0.13, math.sin(k) * 1.1 }, { -1.1 + k * 0.2, 0.15, math.cos(k * 2) * 1.3 }, 0.022, "straw", true)
		end
	end)
	for n, at in { { -24, -36.6, 1.5 }, { -26.6, -34.6, 1.1 }, { -23.4, -39.2, 1.2 } } do
		start("Straw" .. n, at[1], at[2])
		local s = at[3]
		kit.ball({ 2.4 * s, 1.3 * s, 2 * s }, { 0, 0.35, 0 }, "straw")
		kit.ball({ 1.4 * s, 1 * s, 1.3 * s }, { 0.9 * s, 0.25, 0.4 }, "barley")
		for k = 0, 8 do
			kit.rod({ math.cos(k * 2.4) * s, 0.05, math.sin(k * 2.4) * s * 1.1 }, { math.cos(k * 2.4 + 0.5) * s * 1.4, 0.08, math.sin(k * 2.4 + 0.5) * s * 1.4 }, 0.02, "straw", true)
		end
	end
	local function mould(x: number, z: number)
		for _, side in { -1, 1 } do
			kit.add("Block", { 1.3, 0.16, 0.07 }, { x, 0.1, z + side * 0.24 }, "timber")
			kit.add("Block", { 0.07, 0.16, 0.5 }, { x + side * 0.63, 0.1, z }, "timber")
		end
		kit.rod({ x + 0.63, 0.12, z }, { x + 1.05, 0.14, z }, 0.035, "wood")
	end
	start("Moulds", -14, -24)
	mould(0, 0)
	mould(-5, 0.6)
	mould(4.4, -0.8)
	named(kit, "After_brmould", function()
		for k = 0, 9 do
			kit.add("Block", { 0.44, 0.17, 0.9 }, { -1.8 + k % 5 * 0.75, 0.1, 1.6 + k // 5 * 1.15 }, "brickWet")
		end
	end)
	start("Drying", Land.DRYING[1], Land.DRYING[2]) -- in rows, in the sun
	for row = 0, 5 do
		for k = 0, 13 do
			if not (row < 2 and k > 4 and k < 10) then
				kit.add("Block", { 0.44, 0.17, 0.9 }, { -7 + k * 0.85, 0.1, -2.6 + row * 1.15 }, if row % 3 == 2 then "brickWet" elseif (k + row) % 2 == 0 then "brick" else "brickDark")
			end
		end
	end
	pile(kit, 7.4, 0, 4, 3, 0)
	start("Stacks", 4, -20)
	pile(kit, 0, -1, 4, 2, 0)
	named(kit, "After_brstack", function()
		pile(kit, 0, -1, 4, 2, 0.36)
	end)
	named(kit, "After_brstack2", function()
		pile(kit, 0, -1, 4, 2, 0.72)
	end)
	named(kit, "After_brstack3", function()
		pile(kit, 0, -1, 4, 2, 1.08)
	end)
	-- The long wall of bricks waiting to be carried to the city, and others.
	start("Waiting", Land.STACKED[1], Land.STACKED[2])
	kit.add("Block", { 1.5, 2.3, 12 }, { 0, 1.15, 0 }, "brickDark", { collide = true })
	for row = 0, 5 do
		for k = 0, 12 do
			kit.add("Block", { 1.6, 0.34, 0.86 }, { 0, 0.2 + row * 0.38, -5.6 + k * 0.93 + row % 2 * 0.2 }, if (k + row) % 2 == 0 then "brick" else "brickDark")
		end
	end
	named(kit, "After_brwall", function()
		pile(kit, -1.3, 2, 3, 3, 0)
	end)
	for n, at in { { 20, -38, 4 }, { 18, -42, 3 }, { -27, -20, 4 }, { -28, -26, 3 } } do
		start("Heap" .. n, at[1], at[2])
		kit.add("Block", { 2.6, at[3] * 0.36, 1.8 }, { 0, at[3] * 0.18, 0 }, "brickDark", { collide = true })
		for row = 0, at[3] - 1 do
			for k = 0, 2 do
				kit.add("Block", { 0.86, 0.32, 1.9 }, { -0.9 + k * 0.9, 0.18 + row * 0.36, 0 }, if (k + row) % 2 == 0 then "brick" else "brickDark")
			end
		end
	end
	start("Shade", -1.4, -31) -- an awning for the taskmasters
	for _, at in { { -1.8, -1.2 }, { 1.8, -1.2 }, { -1.8, 1.2 }, { 1.8, 1.2 } } do
		kit.rod({ at[1], 0, at[2] }, { at[1], 2.5, at[2] }, 0.06, "wood")
	end
	kit.add("Block", { 4.2, 0.08, 3 }, { 0, 2.52, 0 }, "linenShade")
	kit.add("Block", { 0.9, 0.45, 0.9 }, { 0.8, 0.22, -0.4 }, "timber")
	Houses.pot(kit, -1, -0.6, 0, "water", 1)
	for k = 0, 4 do -- logs to sit on round the fire
		local a = 0.5 + k * 1.25
		start("Seats", Land.FIRE[1] + math.cos(a) * 3, Land.FIRE[2] + math.sin(a) * 3)
		kit.rod({ -0.7 * math.sin(a), 0.2, 0.7 * math.cos(a) }, { 0.7 * math.sin(a), 0.2, -0.7 * math.cos(a) }, 0.2, "bark")
	end

	-- "Treasure cities, Pithom and Raamses" (EXO 1:11): one wall of one of them,
	-- still going up, with a ramp of earth against it.
	start("TreasureCity", -56, -44, LEVEL)
	for k = 0, 4 do
		local high = 9 - k * 1.5
		kit.add("Block", { 2.4, high, 8.2 }, { -2, high / 2, -16 + k * 8 }, if k % 2 == 0 then "brickDark" else "brick", { collide = true })
		for j = 1, math.floor(high / 1.5) do
			kit.add("Block", { 2.5, 0.07, 8.22 }, { -2, j * 1.5, -16 + k * 8 }, "clodDark")
		end
	end
	kit.add("Block", { 20, 9, 2.4 }, { 8, 4.5, -19 }, "brickDark", { collide = true })
	for k = 0, 3 do
		kit.add("Block", { 2.6, 0.4, 3 - k * 0.2 }, { 1.6 + k * 4.6, 9.2, -19 }, "limeShade")
	end
	local long = math.sqrt(15 * 15 + 6 * 6)
	kit.add("Block", { 3, 0.6, long }, { 1, 3, 1 }, "clod", { axis = { 0, 15 / long, 6 / long }, collide = true })
	for k = 0, 4 do
		kit.add("Block", { 2.8, 0.8 + k * 1.2, 3 }, { 1, 0.4 + k * 0.6, 7 - k * 3 }, "clodDark")
	end
	for _, z in { -12, -2 } do -- scaffold poles
		for _, x in { 0.2, 3.4 } do
			kit.rod({ x, 0, z }, { x, 9.6, z }, 0.08, "wood", true)
		end
		kit.rod({ 0.2, 8.2, z }, { 3.4, 8.2, z }, 0.07, "bark", true)
	end

	-- The border stones, and beyond them the Egyptians' fields and white houses.
	for k = 0, 9 do
		start("Border", Land.BORDER, -16 + k * 8.4)
		kit.ball({ 0.7, 1.5, 0.5 }, { 0, 0.5, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	for row = 0, 6 do
		for k = 0, 16 do
			local x, z = -40 - k * 2.3, -14 + row * 12
			start("Barley" .. row % 4, x, z)
			kit.add("Block", { 2.3, 0.9, 5 }, { 0, 0.45, 0 }, if row % 2 == 0 then "barleyGreen" else "straw")
			kit.ball({ 2.3, 0.4, 5 }, { 0.1 * kit.uneven(k + row), 0.95, 0 }, if row % 2 == 0 then "grassLight" else "barley")
		end
	end
	for k = 0, 3 do
		start("White" .. k, -82 + 5 * (k % 2), -8 + k * 18, Land.height(-80, -8 + k * 18) - 0.05)
		kit.add("Block", { 7, 3.4, 6 }, { 0, 1.7, 0 }, "lime", { collide = true })
		kit.add("Block", { 7.3, 0.22, 6.3 }, { 0, 3.45, 0 }, "limeShade")
		kit.add("Block", { 7.06, 0.16, 6.06 }, { 0, 2.8, 0 }, "turquoise")
		kit.add("Block", { 0.14, 2.1, 1.2 }, { 3.5, 1.05, 0 }, "bark")
	end
	Nile.wall(kit, -5, -30, 5, -30, 2.4, 0.5, "lime", true)

	-- The water channel, with a plank over it, and the river's brink.
	for k = 0, 8 do
		start("Channel", -25 + k * 9.4, -46, 0.75)
		kit.add("Block", { 9.5, 0.08, 3.6 }, { 0, 0, 0 }, "river")
	end
	for _, x in { -10, 12 } do
		start("Planks", x, -46, LEVEL)
		kit.add("Block", { 1.2, 0.14, 6 }, { 0, 0.05, 0 }, "timber", { collide = true })
	end
	local function papyrus(x: number, z: number, i: number, tall: number, y: number?)
		start(EdenPlants.SOFT, x, z, y)
		for k = 0, 4 do
			local lean = (k - 2) * 0.13
			local high = tall + 0.35 * kit.uneven(i * 3 + k)
			kit.rod({ lean, -0.3, 0.12 * (k % 3 - 1) }, { lean * 1.8, high, 0.2 * (k % 3 - 1) }, 0.032, if k % 2 == 0 then "reed" else "leafDark", true)
			kit.ball({ 0.46, 0.28, 0.46 }, { lean * 1.8, high + 0.08, 0.2 * (k % 3 - 1) }, if k % 2 == 0 then "grassLight" else "reed")
		end
	end
	for i = 0, 40 do -- along the brink
		local z = -66 + i * 3.3
		if math.abs(z - 4) > 8.4 then
			papyrus(shore(z) + 1.4 + 0.8 * kit.uneven(i), z, i, 2.3)
		end
	end
	for i = 0, 17 do -- "in the flags by the river's brink" (EXO 2:3)
		local a, out = i * 2.4, 1.3 + 2.6 * ((i * 0.618) % 1)
		local x, z = Land.ARK[1] + 1.4 + math.cos(a) * out, Land.ARK[2] + 1.6 + math.sin(a) * out
		if x > Land.ARK[1] + 0.9 or x > Land.ARK[1] - 0.4 and z > Land.ARK[2] + 1.2 then
			papyrus(x, z, i + 50, 2.1, -0.4)
		end
	end
	for i = 0, 23 do -- where somebody small can hide
		local a, out = i * 2.4, 1.1 + 2.5 * ((i * 0.618) % 1)
		local x, z = Land.HIDE[1] + math.cos(a) * out, Land.HIDE[2] + math.sin(a) * out
		if z > Land.HIDE[2] + 0.5 then -- open toward the water and the bank
			papyrus(x, z, i + 90, 2)
		end
	end
	papyrus(Land.HIDE[1] - 1.5, Land.HIDE[2] - 1.1, 131, 1.9)
	start("Bathing", shore(2), 2, LEVEL - 0.2) -- worn steps going down to the water
	for k = 0, 3 do
		kit.add("Block", { 1.1, 0.3, 4 }, { -1 + k * 1, -0.1 - k * 0.3, 0 }, if k % 2 == 0 then "stone" else "stoneDark", { collide = true })
	end
	for i = 0, 9 do -- lotus
		start("Lotus", shore(i * 4 - 20) + 6 + 2 * kit.uneven(i), i * 4 - 20 + kit.uneven(i + 3), 0)
		kit.add("Cylinder", { 0.9, 0.03, 0.9 }, { 0, 0.02, 0 }, "leafDark")
		kit.ball({ 0.3, 0.3, 0.3 }, { 0.1, 0.16, 0 }, if i % 2 == 0 then "white" else "bluePale")
	end

	for i, at in { { 38, 18.6 }, { 44.6, 10.4 }, { 40, 30 }, { 47, -4 }, { 45, -22 }, { 36, -6 }, { -28, 20 }, { -29, 34 }, { 30, -50 }, { 2.6, 52 }, { 28, 56 }, { -30, -56 }, { 46, 46 }, { -6, 60 } } do
		start("Palms" .. i % 4, at[1], at[2], Land.height(at[1], at[2]) - 0.06)
		EdenPlants.draw.palm(kit, 1.12 + 0.14 * kit.uneven(i), i)
	end
	for i, at in { { 38, 2 }, { -22, 56 }, { 14, 60 }, { 30, -18 } } do
		start("Shade" .. i, at[1], at[2], Land.height(at[1], at[2]) - 0.2)
		Camp.tamarisk(kit, 1.4, i)
	end
	for i = 1, 130 do
		local a, out = i * 2.4, 12 + 60 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if Land.kind(x, z, 0) == "LeafyGrass" and x > Land.BORDER + 1 and x < shore(z) - 1 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.38 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.024, if i % 3 == 0 then "grassLight" else "leafLight", true)
			end
		end
	end
	kit.start("FarBank", ox, oz, false, 0)
	kit.add("Block", { 130, 1, 420 }, { 172, 0, 0 }, "barleyGreen")
	kit.add("Block", { 130, 1, 420 }, { -157, 1.1, 0 }, "barleyGreen")
	for _, side in { -1, 1 } do
		for i = 0, 10 do
			kit.ball({ 8, 5, 10 }, { side * (114 + 6 * (i % 2)), 3, -140 + i * 28 }, if i % 2 == 0 then "leafDark" else "palmLeaf")
		end
	end

	start("Return", 4, 8)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -86, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 66, 184, 1 }, { 0, -70, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
