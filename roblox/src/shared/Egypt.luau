--!strict
-- The house of Potiphar, for GEN 39-40: a walled estate beside the river, with a
-- garden and pool, a columned house, storehouses, a kitchen yard, and the prison,
-- which GEN 40:3 puts "in the house of the captain of the guard". Whitewashed mud
-- brick, painted columns, beehive granaries and lattice doors are Historical
-- context (period guide, Part 2); the plan of it is Creative reconstruction.
-- Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Egypt"
Land.ORIGIN = { 1300, 2900 }
Land.GROUND = 92
Land.BLOCKS = 14
Land.WATER = true
local LEVEL = 1.6
local X0, X1, Z0, Z1 = -28, 46, -40, 38 -- the outer wall
Land.GATE = { X0, 8 }
Land.POOL = { -12, 13 }
Land.DOOR = { 4, -3 } -- of the house, to the west
Land.INNER = { 25.2, -3 } -- the far doorway, where the wife is seen
Land.FIELD = { -44, 8 }
Land.YARD = { 25, -24 } -- the prison yard

Land.PLACES = {
	egyptgate = { at = { -37, 8 }, face = { -20, 8 } },
	egyptcourt = { at = { -3, 4 }, face = { 4, -3 } },
	househall = { at = { 13, -2.4 }, face = { 25, -3 } },
	egyptgarden = { at = { -6, -5 }, face = { 4, -3 } },
	prison = { at = { 16, -21.5 }, face = { 26, -28 } },
	prisonnight = { at = { 30, -24.5 }, face = { 37, -30 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function shore(z: number): number -- the river's eastern edge
	return -66 + 2.5 * math.sin(z * 0.05)
end
-- Where feet stand higher than the ground: the master's house, and its carpet.
Land.FLOORS = { { 4, 31, -14, 8, 0.16 }, { 11.5, 18.5, -4.3, -1.7, 0.22 } }
function Land.height(x: number, z: number): number
	local land = LEVEL
	local beyond = smooth((-x - 33) / 4) -- the fields lie a little lower
	land -= 0.5 * beyond
	land += 10 * smooth((x - 56) / 18) + 4 * smooth((math.abs(z) - 58) / 22) * smooth((x + 20) / 20)
	return math.min(land, 14) + (-1.6 - land) * smooth((shore(z) - x) / 5)
end
function Land.kind(x: number, z: number, _: number): string
	if x < shore(z) - 1 then
		return "Sand"
	elseif x < -36 + 1.5 * math.sin(z * 0.3) then
		return if math.abs(z % 12 - 6) < 1.1 then "Mud" else "LeafyGrass"
	elseif x > X0 and x < 2 and z > -14 and z < 32 then
		return "LeafyGrass"
	end
	return "Sand"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
Land.SPOTS = {
	-- The first day: the smallest work in the house.
	{ id = "egwell", group = "chores", at = { -7, 31 }, object = "The well", action = "Draw water", hold = 0.8, gives = "water", reach = 3 },
	{ id = "egjar1", group = "chores", at = { 12, 19 }, object = "Kitchen jar", action = "Fill it", takes = "water", reach = 3 },
	{ id = "egjar2", group = "chores", at = { 18, 19 }, object = "Kitchen jar", action = "Fill it", takes = "water", after = "egjar1", reach = 3 },
	{ id = "egsweep", group = "chores", at = { 1.4, -3 }, object = "The porch", action = "Sweep away the sand", strokes = 2, hold = 0.6, reach = 3, sound = "rustle", says = { text = "Sand comes in with every wind here, off the desert. Somebody sweeps it out again every day.", label = ADDED } },
	-- Then the storehouses.
	{ id = "eggrain", group = "stores", at = { 27, 27 }, object = "Granary", action = "Fill a sack", hold = 0.6, gives = "grain", reach = 3.4, says = { text = "Grain is poured in through a door at the top, and let out through a small one at the foot.", label = PERIOD } },
	{ id = "egstore1", group = "stores", at = { 36, 10 }, object = "First storeroom", action = "Set the sack down", takes = "grain", reach = 3 },
	{ id = "egstore2", group = "stores", at = { 36, 4 }, object = "Second storeroom", action = "Set the sack down", takes = "grain", reach = 3 },
	{ id = "egcount", group = "stores", at = { 36, -2 }, object = "Sealed jars", action = "Count them", hold = 1, reach = 3, says = { text = "Forty went in, and forty are here. Nobody has had to ask you twice.", label = ADDED } },
	-- And then all of it.
	{ id = "egbakers", group = "oversee", at = { 20, 26 }, object = "The kitchen", action = "Ask what they need", hold = 0.5, reach = 3.4, says = { text = "They need wood for the ovens by evening. You send two men for it, and it is done.", label = ADDED } },
	{ id = "eggarden", group = "oversee", at = { -12, 7.6 }, object = "The garden", action = "Look over the beds", hold = 0.5, reach = 3.4, says = { text = "The pool is full and the vines are tied. The gardener looks pleased that somebody noticed.", label = ADDED } },
	{ id = "egreapers", group = "oversee", at = { -41, 8 }, object = "The reapers", action = "Send them to the next strip", hold = 0.5, reach = 4.4, sends = { cue = "go", id = "reaper", group = true, path = { { -47, 19 } }, pace = 1.3, apart = 1.6 }, says = { text = "The barley is heavy this year, on every strip.", label = ADDED } },
	-- The prison.
	{ id = "pwater", group = "ward", at = { 13, -20.6 }, object = "Water jars", action = "Take one up", gives = "water", reach = 3 },
	{ id = "pbread", group = "ward", at = { 18.4, -19.6 }, object = "Bread", action = "Take the basket", gives = "bread", reach = 2.6 },
	{ id = "pcell1", group = "ward", at = { 14, -30.4 }, object = "First cell", action = "Pour out the water", takes = "water", reach = 3 },
	{ id = "pcell2", group = "ward", at = { 21, -30.4 }, object = "Second cell", action = "Pass in the bread", takes = "bread", reach = 3 },
	{ id = "psweep", group = "ward", at = { 25, -24 }, object = "The yard", action = "Sweep it", strokes = 2, hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "pdoor", group = "keys", at = { 28.8, -30.4 }, object = "Third cell", action = "Open it with the key", hold = 0.8, reach = 3, sound = "shut", sends = { cue = "move", set = "egypt_celldoor", fade = 1.2, by = { -1.5, 0, 0 } }, says = { text = "He has slept in the dark for a week because nobody could find the key. You have found it.", label = ADDED } },
	{ id = "plamp1", group = "keys", at = { 17.6, -31 }, object = "Lamp", action = "Trim it and light it", hold = 0.6, reach = 2.8, sends = { cue = "show", set = "egypt_lamp1", fade = 0.6 } },
	{ id = "plamp2", group = "keys", at = { 31.6, -31 }, object = "Lamp", action = "Trim it and light it", hold = 0.6, reach = 2.8, sends = { cue = "show", set = "egypt_lamp2", fade = 0.6 } },
	{ id = "pquarrel", group = "keys", at = { 24, -21.6 }, object = "Two angry men", action = "Stand between them", hold = 1, reach = 3.2, sends = { cue = "go", id = "quarrel2", path = { { 31, -20.6 } }, pace = 1.2 }, says = { text = "It was over half a loaf. You break your own, and there is nothing left to shout about.", label = ADDED } },
	-- And again, and again.
	{ id = "dwater", group = "lastdays", at = { 13, -20.62 }, object = "Water jars", action = "Take one up", gives = "water", reach = 3 },
	{ id = "dcell1", group = "lastdays", at = { 14, -30.42 }, object = "First cell", action = "Pour out the water", takes = "water", reach = 3 },
	{ id = "dcell2", group = "lastdays", at = { 28.8, -30.42 }, object = "Third cell", action = "Pour out the water", takes = "water", reach = 3 },
	{ id = "dsweep", group = "lastdays", at = { 25, -24.02 }, object = "The yard", action = "Sweep it", strokes = 2, hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "dlamp", group = "lastlamp", at = { 31.6, -31.02 }, object = "Lamp", action = "Light it", hold = 0.6, reach = 2.8, sends = { cue = "show", set = "egypt_lamp2", fade = 0.6 } },
} :: { any }

-- A soft warm light over Joseph's work: how GEN 39:2-3, 39:21 and 39:23 are shown.
local function favour(x: number, z: number): any
	return { at = { x, z }, draw = function(kit: any)
		for k = 0, 3 do -- pools of light, one within another, so that it has no edge
			kit.add("Cylinder", { 7.4 - k * 1.7, 0.03, 7.4 - k * 1.7 }, { 0, 0.14 + k * 0.03, 0 }, "flameLight", { name = "Halo" })
		end
		for k = 0, 16 do -- and specks of it in the air
			local a, out = k * 2.4, 0.6 + 2.8 * math.abs(kit.uneven(k + 3))
			local size = 0.07 + 0.05 * math.abs(kit.uneven(k))
			kit.add("Ball", { size, size, size }, { math.cos(a) * out, 0.5 + 2.6 * math.abs(kit.uneven(k * 7)), math.sin(a) * out }, "glory", { name = "Glory" })
		end
	end }
end
local function lamp(x: number): any
	return { at = { x, -31.6 }, draw = function(kit: any)
		kit.add("Ball", { 0.16, 0.26, 0.16 }, { 0, 1.5, 0 }, "flameLight", { name = "Lamp" })
	end }
end
local function lattice(kit: any, x: number, z: number, wide: number)
	for k = 0, math.floor(wide / 0.3) do
		kit.rod({ x - wide / 2 + k * 0.3, 0, z }, { x - wide / 2 + k * 0.3, 2.3, z }, 0.045, "bark", true)
	end
	for k = 0, 2 do
		kit.rod({ x - wide / 2, 0.3 + k * 0.85, z + 0.06 }, { x + wide / 2, 0.3 + k * 0.85, z + 0.06 }, 0.045, "barkDark", true)
	end
	kit.add("Block", { wide, 2.3, 0.14 }, { x, 1.15, z }, "bark", { hidden = true, collide = true })
end
Land.SETS = {
	favourwork = favour(15, 19),
	favourcourt = favour(1, 13),
	favourstores = favour(33.6, 2),
	favourfield = favour(-43, 10),
	favouryard = favour(25, -25),
	lamp1 = lamp(17.6),
	lamp2 = lamp(31.6),
	celldoor = { at = { 28.6, -31.6 }, draw = function(kit: any)
		lattice(kit, 0, 0, 1.5)
	end },
	garment = { at = { 16.6, -3 }, draw = function(kit: any) -- "he left his garment" (GEN 39:12); no hand is shown on it
		for k = 0, 8 do
			kit.rod({ 0.42 * math.cos(k * 1.4), 0.27, 0.36 * math.sin(k * 1.4) }, { 0.2 * math.cos(k * 1.4 + 2), 0.3 + 0.03 * (k % 3), 0.3 * math.sin(k * 1.4 + 2) }, 0.075, if k % 3 == 0 then "indigoLight" else "bluePale")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	-- Whitewashed walls between two corners, with a painted band near the top.
	local function wall(x0: number, z0: number, x1: number, z1: number, high: number, thick: number, color: string?, band: boolean?)
		local w, d = math.abs(x1 - x0) + thick, math.abs(z1 - z0) + thick
		local at = { (x0 + x1) / 2, high / 2, (z0 + z1) / 2 }
		kit.add("Block", { w, high, d }, at, color or "lime", { collide = true })
		kit.add("Block", { w + 0.12, 0.18, d + 0.12 }, { at[1], high + 0.05, at[3] }, "limeShade")
		if band then
			kit.add("Block", { w + 0.03, 0.16, d + 0.03 }, { at[1], high - 0.55, at[3] }, "turquoise")
			kit.add("Block", { w + 0.03, 0.08, d + 0.03 }, { at[1], high - 0.76, at[3] }, "red")
		end
	end
	local function column(x: number, z: number, high: number)
		kit.add("Cylinder", { 0.8, 0.22, 0.8 }, { x, 0.11, z }, "stone", { collide = true })
		kit.add("Cylinder", { 0.46, high - 0.9, 0.46 }, { x, (high - 0.9) / 2 + 0.2, z }, "red", { collide = true })
		for k = 0, 2 do
			kit.add("Cylinder", { 0.5, 0.08, 0.5 }, { x, high - 1.0 + k * 0.12, z }, if k % 2 == 0 then "yellow" else "turquoise")
		end
		kit.ball({ 0.72, 0.9, 0.72 }, { x, high - 0.4, z }, "turquoise") -- a closed lotus bud
		kit.add("Block", { 0.62, 0.16, 0.62 }, { x, high - 0.03, z }, "limeShade")
	end

	-- The outer wall and its gate.
	start("Walls", 0, 0)
	wall(X0, Z0, X1, Z0, 3, 0.8)
	wall(X0, Z1, X1, Z1, 3, 0.8)
	wall(X1, Z0, X1, Z1, 3, 0.8)
	wall(X0, Z0, X0, 5.2, 3, 0.8)
	wall(X0, 10.8, X0, Z1, 3, 0.8)
	for _, z in { 4.6, 11.4 } do
		kit.add("Block", { 2.2, 4.4, 2.2 }, { X0, 2.2, z }, "lime", { collide = true })
		kit.add("Block", { 2.6, 0.3, 2.6 }, { X0, 4.5, z }, "turquoise")
		kit.add("Block", { 2.4, 0.3, 2.4 }, { X0, 4.75, z }, "lime")
	end
	kit.add("Block", { 1, 0.5, 5 }, { X0, 4.0, 8 }, "timberDark")
	for k = 0, 8 do -- the paved way from the gate to the door
		kit.add("Block", { 3, 0.06, 2.4 }, { X0 + 1.6 + k * 3.2, 0.02, 8 - math.max(0, k - 4) * 2.4 }, if k % 2 == 0 then "stone" else "stoneDark")
	end

	-- The garden: a pool with lotus, date palms, fig trees and a vine arbour.
	start("Garden", Land.POOL[1], Land.POOL[2])
	kit.add("Block", { 11.4, 0.22, 8.4 }, { 0, 0.04, 0 }, "stone", { collide = true })
	kit.add("Block", { 10, 0.06, 7 }, { 0, 0.15, 0 }, "sea")
	kit.add("Block", { 10.2, 1.1, 7.2 }, { 0, 0.5, 0 }, "sea", { hidden = true, collide = true })
	for k = 0, 11 do
		local x, z = 4.2 * kit.uneven(k), 2.8 * kit.uneven(k * 5 + 2)
		kit.add("Cylinder", { 0.8, 0.03, 0.8 }, { x, 0.2, z }, "leafDark")
		if k % 2 == 0 then
			for j = 0, 4 do
				kit.ball({ 0.12, 0.26, 0.12 }, { x + math.cos(j * 1.26) * 0.12, 0.34, z + math.sin(j * 1.26) * 0.12 }, if k % 4 == 0 then "white" else "bluePale")
			end
		end
	end
	for i, at in { { -20, 6 }, { -20, 20 }, { -4, 20 }, { -22, 28 }, { -14, -2 }, { -24, -4 }, { -4, 12 } } do
		start("Palms" .. i % 3, at[1], at[2], LEVEL - 0.05)
		EdenPlants.draw.palm(kit, 1.1 + 0.12 * kit.uneven(i), i)
	end
	for i, at in { { -24, 12 }, { -24, 34 }, { -14, 33 }, { 0, 34 }, { -24, -16 }, { -8, -16 }, { -16, -28 }, { 0, -32 } } do
		start("GardenTrees" .. i % 3, at[1], at[2], LEVEL - 0.05)
		EdenPlants.draw[if i % 2 == 0 then "fig" else "pomegranate"](kit, 1.15 + 0.1 * kit.uneven(i), i)
	end
	start("Arbour", -13, 24)
	for x = -2, 2 do
		for _, z in { -1.3, 1.3 } do
			kit.rod({ x * 2, 0, z }, { x * 2, 2.4, z }, 0.07, "wood")
		end
		kit.rod({ x * 2, 2.4, -1.5 }, { x * 2, 2.4, 1.5 }, 0.05, "bark", true)
	end
	for k = 0, 17 do
		kit.ball({ 1.3, 0.4, 1.1 }, { (k % 6 - 2.5) * 1.5, 2.5 + 0.08 * kit.uneven(k), (k // 6 - 1) * 1 }, if k % 2 == 0 then "vineLeaf" else "leafDark")
		if k % 2 == 1 then
			kit.ball({ 0.22, 0.36, 0.22 }, { (k % 6 - 2.5) * 1.5, 2.2, (k // 6 - 1) * 1 }, "grapeFruit")
		end
	end

	-- The house: a columned porch, a hall open to the sky in the middle, and rooms
	-- behind it that nobody goes into.
	start("House", 0, 0)
	local H = 4.2
	wall(4, -14, 4, -4.4, H, 0.5, "lime", true)
	wall(4, -1.6, 4, 8, H, 0.5, "lime", true)
	wall(4, -14, 31, -14, H, 0.5, "lime", true)
	wall(4, 8, 31, 8, H, 0.5, "lime", true)
	wall(31, -14, 31, 8, H, 0.5, "lime", true)
	wall(25.6, -14, 25.6, -4.1, H, 0.4, "plaster", true)
	wall(25.6, -1.9, 25.6, 8, H, 0.4, "plaster", true)
	for _, at in { { 4, -3, 3.2 }, { 25.6, -3, 2.6 } } do -- the two doorways
		kit.add("Block", { 0.7, H - 2.7, at[3] }, { at[1], 2.7 + (H - 2.7) / 2, at[2] }, "lime")
		kit.add("Block", { 0.8, 0.26, at[3] + 0.5 }, { at[1], 2.72, at[2] }, "red")
		for _, side in { -1, 1 } do
			kit.add("Block", { 0.8, 2.7, 0.22 }, { at[1], 1.35, at[2] + side * (at[3] / 2 - 0.1) }, "red")
		end
	end
	kit.add("Block", { 27, 0.12, 22 }, { 17.5, 0.1, -3 }, "stone", { collide = true })
	kit.add("Block", { 5, 0.25, 22 }, { 28.4, H + 0.1, -3 }, "limeShade", { collide = true }) -- over the rooms behind
	kit.add("Block", { 4.8, 2.6, 0.2 }, { 28.4, 1.3, -6 }, "shade")
	kit.add("Block", { 4.8, 2.6, 0.2 }, { 28.4, 1.3, 0 }, "shade")
	for _, z in { -11.8, 5.8 } do -- the roofed sides of the hall
		kit.add("Block", { 21.4, 0.25, 4.2 }, { 14.9, H + 0.1, z }, "limeShade", { collide = true })
	end
	for k = 0, 3 do
		for _, z in { -9.2, 3.2 } do
			column(8.2 + k * 4.9, z, H)
		end
	end
	for k = 0, 5 do -- painted reeds along the long walls
		for _, z in { -13.7, 7.7 } do
			local x = 6.6 + k * 3.4
			for j = -1, 1 do
				kit.add("Block", { 0.07, 1.5, 0.04 }, { x + j * 0.28, 1.1, z }, "leafDark")
				kit.ball({ 0.22, 0.4, 0.06 }, { x + j * 0.28, 1.95, z }, if j == 0 then "red" else "turquoise")
			end
		end
	end
	kit.add("Block", { 7, 0.05, 2.6 }, { 15, 0.18, -3 }, "red")
	kit.add("Block", { 6.4, 0.05, 2 }, { 15, 0.2, -3 }, "yellow")
	for _, z in { -11.4, 5.4 } do
		kit.add("Block", { 1, 0.5, 1 }, { 22, 0.4, z }, "timber")
		kit.add("Block", { 1, 1.1, 0.12 }, { 22, 0.9, z - 0.45 }, "timberDark")
		Houses.pot(kit, 6.4, z, 0.16, "shade", 1.1)
	end
	kit.add("Block", { 4, 0.25, 13 }, { 1.8, H - 0.6, -3 }, "limeShade") -- the porch
	for k = 0, 3 do
		column(0.4, -8.4 + k * 3.6 + (if k > 1 then 1.2 else -1.2), H - 0.7)
	end

	-- Storehouses on the east side: bays open to the west, full of jars and sacks.
	start("Stores", 40, 0)
	for k = 0, 4 do
		kit.add("Block", { 8, 3.2, 0.5 }, { 0.5, 1.6, -5 + k * 6 - 0 }, "lime", { collide = true })
	end
	wall(4.4, -5, 4.4, 19, 3.2, 0.5)
	for k = 0, 3 do
		local z = -2 + k * 6
		for j = 0, 2 do -- a brick vault over each, in three steps
			kit.add("Block", { 8 - j * 0.1, 0.4, 6 - j * 1.6 }, { 0.5, 3.4 + j * 0.4, z }, if j % 2 == 0 then "brick" else "brickDark", { collide = true })
		end
		for j = 0, 7 do
			local x, dz = 3.2 - j // 4 * 1.5, (j % 4 - 1.5) * 1.25
			if (k + j) % 3 == 0 then
				Camp.sack(kit, x, z + dz, if j % 2 == 0 then "woolTan" else "cloth")
			else
				Houses.pot(kit, x, z + dz, 0, if k == 0 then "red" else "shade", 1.2)
			end
		end
	end
	for n, id in { "egstore1", "egstore2" } do
		start("Sacks", 37.4, 16 - n * 6)
		local first = #kit.specs + 1
		Camp.sack(kit, 0, 0, "woolTan")
		Camp.sack(kit, 0.1, 0.8, "cloth")
		for i = first, #kit.specs do
			kit.specs[i].name = "After_" .. id
		end
	end

	-- The kitchen yard, with beehive granaries.
	for i, at in { { 29, 24 }, { 24, 31 }, { 31, 31 } } do
		start("Granary" .. i, at[1], at[2])
		kit.add("Cylinder", { 4.4, 2.2, 4.4 }, { 0, 1.1, 0 }, "lime", { collide = true })
		kit.ball({ 4.4, 4.6, 4.4 }, { 0, 2.2, 0 }, "lime")
		kit.ball({ 1, 0.6, 1 }, { 0, 4.5, 0 }, "limeShade")
		kit.add("Block", { 0.8, 0.8, 0.12 }, { -1.5, 0.5, 1.64 }, "timberDark", { axis = { 0, 1, 0 } })
		kit.add("Block", { 0.14, 0.9, 0.9 }, { -2.2, 0.55, 0 }, "timberDark")
	end
	start("Kitchen", 16, 24)
	for k = 0, 2 do
		kit.add("Cylinder", { 1.3, 1.2, 1.3 }, { -5 + k * 2.6, 0.6, 9 }, "brick", { collide = true })
		kit.add("Cylinder", { 0.8, 0.04, 0.8 }, { -5 + k * 2.6, 1.21, 9 }, "lurk")
		kit.add("Ball", { 0.5, 0.4, 0.5 }, { -5 + k * 2.6, 1.2, 9 }, "flame", { name = "Fire" })
	end
	for k = 0, 1 do
		Camp.quern(kit, -5 + k * 1.6, 2)
	end
	kit.add("Block", { 4, 0.1, 1.2 }, { 4, 0.85, 4 }, "timber", { collide = true })
	for _, x in { 2.4, 5.6 } do
		kit.add("Block", { 0.16, 0.8, 1 }, { x, 0.4, 4 }, "timberDark")
	end
	for k = 0, 7 do
		kit.ball({ 0.36, 0.16, 0.36 }, { 2.6 + k % 4 * 0.85, 0.96, 3.7 + k // 4 * 0.5 }, if k % 2 == 0 then "barley" else "brick")
	end
	for _, at in { { -7, -5 }, { -4, -5 }, { -1, -5 }, { 2, -5 }, { 5, -5 } } do
		Houses.pot(kit, at[1] + 3, at[2], 0, "water", 1.3)
	end
	start("Well", -7, 31)
	Camp.well(kit)

	-- The prison: one gate to the south, a yard, and cells along the north wall.
	start("Prison", 0, 0)
	wall(10, -37, 41, -37, 3.6, 0.6, "brickDark")
	wall(10, -37, 10, -18, 3.6, 0.6, "brickDark")
	wall(41, -37, 41, -18, 3.6, 0.6, "brickDark")
	wall(10, -18, 19.4, -18, 3.6, 0.6, "brickDark")
	wall(22.6, -18, 41, -18, 3.6, 0.6, "brickDark")
	kit.add("Block", { 3.4, 1, 0.8 }, { 21, 3.1, -18 }, "brickDark")
	lattice(kit, 24.2, -18.5, 3) -- the gate stands open by day, with a guard in it
	kit.add("Block", { 3.2, 3, 0.2 }, { 21, 1.5, -18 }, "bark", { hidden = true, collide = true })
	kit.add("Block", { 31, 0.3, 6 }, { 25.5, 3.1, -34.4 }, "brick", { collide = true }) -- over the cells
	kit.add("Block", { 30.6, 0.06, 18.6 }, { 25.5, 0.02, -27.6 }, "clod")
	for k = 0, 4 do
		kit.add("Block", { 0.4, 3, 5.4 }, { 10.5 + k * 7.4, 1.5, -34.3 }, "brickDark", { collide = true })
	end
	for k = 0, 3 do
		local x = 14.2 + k * 7.4
		if k ~= 2 then
			lattice(kit, x, -31.6, 6.8)
		else -- the third cell has a door of its own
			lattice(kit, x - 2.25, -31.6, 2.3)
			lattice(kit, x + 2.0, -31.6, 2.8)
		end
		kit.add("Block", { 2.2, 0.16, 1.1 }, { x - 1.6, 0.1, -35.6 }, "straw")
		Camp.jar(kit, x + 2.6, -35.8, 0.8)
	end
	for _, x in { 17.6, 31.6 } do
		kit.rod({ x, 0, -31.6 }, { x, 1.34, -31.6 }, 0.07, "timberDark")
		kit.add("Cylinder", { 0.36, 0.12, 0.36 }, { x, 1.38, -31.6 }, "brick")
	end
	for k = 0, 3 do
		Houses.pot(kit, 11.6 + k * 0.9, -19.4, 0, "water", 1.1)
	end
	kit.add("Block", { 1.8, 0.1, 0.9 }, { 18.2, 0.7, -19.1 }, "timber", { collide = true })
	kit.add("Block", { 1.5, 0.7, 0.6 }, { 18.2, 0.35, -19.1 }, "timberDark")
	for k = 0, 4 do
		kit.ball({ 0.34, 0.15, 0.34 }, { 17.6 + k * 0.3, 0.82, -19.1 + 0.16 * (k % 2) }, "barley")
	end
	for k = 0, 1 do
		kit.rod({ 34 + k * 2.6, 0.22, -20 }, { 36 + k * 2.6, 0.22, -20 }, 0.22, "bark")
	end

	-- The fields in strips, with ditches between, down to the river.
	for row = 0, 11 do
		local z = -66 + row * 12
		for k = 0, 26 do
			local x = -38 - k * 0.95
			for side = 0, 2 do
				local dz = z + (side - 1) * 2.6
				if (math.abs(dz - 8) > 5.5 or x < -50) and x > shore(dz) + 4 then
					start("Barley" .. row % 4, x, dz)
					local lean = 0.12 * kit.uneven(k * 3 + side + row)
					kit.add("Block", { 0.95, 0.9, 0.36 }, { 0, 0.45, 0 }, if row % 2 == 0 then "straw" else "barleyGreen")
					kit.ball({ 0.95, 0.34, 0.5 }, { lean, 0.98, 0 }, if row % 2 == 0 then "barley" else "barleyGreen")
				end
			end
		end
	end
	for i = 0, 34 do
		local z = -70 + i * 4.1
		start(EdenPlants.SOFT, shore(z) + 1 + 0.6 * kit.uneven(i), z, 0)
		for k = 0, 5 do -- papyrus
			local x = k * 0.22 - 0.5
			kit.rod({ x, -0.4, 0.1 * (k % 3) }, { x * 1.4, 2 + 0.3 * kit.uneven(i + k), 0.1 * (k % 3) }, 0.03, "reed", true)
			kit.ball({ 0.4, 0.26, 0.4 }, { x * 1.4, 2.1 + 0.3 * kit.uneven(i + k), 0.1 * (k % 3) }, "grassLight")
		end
	end
	for i, at in { { -36, -20 }, { -36, 26 }, { -37, 44 }, { -36, -46 }, { -58, -8 }, { -58, 30 }, { 50, 46 }, { 50, -48 } } do
		start("FarPalms" .. i % 2, at[1], at[2])
		EdenPlants.draw.palm(kit, 1.2 + 0.15 * kit.uneven(i), i)
	end
	-- Beyond: the far bank, and desert cliffs to the east.
	kit.start("FarBank", ox, oz, false, 0)
	kit.add("Block", { 130, 1, 420 }, { -165, 0, 0 }, "barleyGreen")
	for i = 0, 12 do
		kit.ball({ 8, 5, 10 }, { -104 - 6 * (i % 2), 2, -150 + i * 25 }, if i % 2 == 0 then "leafDark" else "palmLeaf")
	end
	for i = 0, 5 do
		kit.add("Block", { 46, 26 + 4 * kit.uneven(i), 62 }, { 118 + 6 * kit.uneven(i * 2), 8, -150 + i * 58 }, if i % 2 == 0 then "clod" else "ground")
		kit.add("Block", { 50, 2, 66 }, { 118 + 6 * kit.uneven(i * 2), 16, -150 + i * 58 }, "clodDark")
	end

	start("Return", -38, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -67, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 66, 170, 1 }, { 0, -66, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
