--!strict
-- Pharaoh's hall and the great street before it, for GEN 41 and 47. The text
-- names no city and says nothing of how the hall looked: painted columns, scribes
-- and white linen are Historical context (period guide, Part 2), and the plan is
-- Creative reconstruction. Pure, in metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Nile = require("./Nile")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Palace"
Land.ORIGIN = { 2100, 4500 }
Land.GROUND = 92
Land.BLOCKS = 14
local LEVEL = 1.6
Land.THRONE = { 26, 0 }
Land.BEFORE = { 17, 0 } -- where somebody stands who is spoken to
Land.STREET = -34 -- the middle of the great street, which runs north and south

Land.PLACES = {
	court = { at = { 0.4, 3 }, face = { 26, 0 } },
	courtnear = { at = { 11.2, 1.7 }, face = { 26, 0 } },
	street = { at = { -27, 3 }, face = { -36, -6 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
-- Where feet stand higher than the ground: the hall, its carpet, the throne's steps.
Land.FLOORS = { { -10, 32, -17, 17, 0.14 }, { -7, 23, -1.5, 1.5, 0.2 }, { 23.5, 30.5, -5, 5, 0.39 }, { 24.1, 29.9, -4.1, 4.1, 0.65 }, { 24.7, 29.3, -3.2, 3.2, 0.91 } }
function Land.height(x: number, z: number): number
	return LEVEL + 8 * smooth((math.max(math.abs(x), math.abs(z)) - 72) / 18)
end
function Land.kind(x: number, z: number, _: number): string
	if math.abs(x - Land.STREET) < 7 then
		return "Sand"
	elseif x > -24 and x < -12 and math.abs(z) > 8 and math.abs(z) < 30 then
		return "LeafyGrass"
	end
	return "Sand"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "paroll", group = "wisemen", at = { 4, -13.4 }, object = "Rolls about dreams", action = "Take one down", gives = "roll", hold = 0.4, reach = 3, sound = "rustle" },
	{ id = "pawise1", group = "wisemen", at = { 17.4, -7 }, object = "An old magician", action = "Give him the roll", takes = "roll", reach = 3.2, says = { text = "He reads it from one end to the other, and rolls it up again, and says nothing.", label = ADDED } },
	{ id = "pawise2", group = "wisemen", at = { 19.4, 8.6 }, object = "A wise man", action = "Give him the roll", takes = "roll", after = "pawise1", reach = 3.2, says = { text = "There are many cattle in it, he says, and much corn. But nothing about these.", label = ADDED } },
	{ id = "pabow", group = "bowing", at = { -31.6, 0 }, object = "The chariot is coming", action = "Go down on one knee", hold = 0.8, reach = 9 },
} :: { any }

Land.SETS = {} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	-- The hall: a door to the west, two rows of great columns, and the throne.
	start("Hall", 0, 0)
	local H = 7
	kit.add("Block", { 42, 0.16, 34 }, { 11, 0.06, 0 }, "stone", { collide = true })
	Nile.wall(kit, -9, -16, 31, -16, H, 0.8, "lime", true)
	Nile.wall(kit, -9, 16, 31, 16, H, 0.8, "lime", true)
	Nile.wall(kit, 31, -16, 31, 16, H, 0.8, "plaster", true)
	Nile.wall(kit, -9, -16, -9, -2.6, H, 0.8, "lime", true)
	Nile.wall(kit, -9, 2.6, -9, 16, H, 0.8, "lime", true)
	Nile.door(kit, -9, 0, 5.2, 4.4, H, "z")
	for k = 0, 4 do
		for _, z in { -5.6, 5.6 } do
			Nile.column(kit, -4.6 + k * 6.4, z, H, 2, if k % 2 == 0 then "red" else "doorBlue")
		end
		for _, z in { -11.4, 11.4 } do
			Nile.column(kit, -4.6 + k * 6.4, z, H - 1, 1.5, "yellow")
		end
	end
	for _, z in { -10.8, 10.8 } do -- roofed on both sides, and open along the middle
		kit.add("Block", { 41, 0.3, 11 }, { 11, H + 0.15, z }, "limeShade", { collide = true })
	end
	for k = 0, 5 do
		kit.add("Block", { 0.7, 0.5, 12 }, { -7.6 + k * 6.4, H - 0.1, 0 }, "timber")
	end
	Nile.painted(kit, -6, -15.5, 10, 3.6)
	Nile.painted(kit, -6, 15.5, 10, 3.6)
	-- A painted river across the end wall, with a sun over it.
	kit.add("Block", { 0.06, 0.8, 24 }, { 30.55, 1.6, 0 }, "sea")
	for k = -5, 5 do
		kit.add("Block", { 0.05, 1.5, 0.08 }, { 30.54, 2.6, k * 2.2 }, "leafDark")
		kit.ball({ 0.08, 0.5, 0.34 }, { 30.52, 3.5, k * 2.2 }, if k % 2 == 0 then "red" else "turquoise")
	end
	kit.add("Cylinder", { 2.2, 0.08, 2.2 }, { 30.5, 5, 0 }, "yellow", { axis = { 1, 0, 0 } })
	for k = 0, 2 do -- the steps of the throne
		kit.add("Block", { 7 - k * 1.2, 0.26, 10 - k * 1.8 }, { 27, 0.26 + k * 0.26, 0 }, if k % 2 == 0 then "doorBlue" else "stone", { collide = true })
	end
	start("Throne", Land.THRONE[1], Land.THRONE[2], LEVEL + 0.9)
	Nile.seat(kit, 1.4, 0, true)
	for _, z in { -2.6, 2.6 } do
		kit.rod({ 2, 0, z }, { 2, 2.6, z }, 0.05, "gold", true)
		kit.ball({ 0.14, 1.1, 1.2 }, { 2, 3, z }, "red") -- tall fans
		kit.ball({ 0.16, 0.7, 0.8 }, { 2, 2.9, z }, "yellow")
	end
	start("Carpet", 8, 0)
	kit.add("Block", { 30, 0.05, 3 }, { 0, 0.16, 0 }, "red")
	kit.add("Block", { 29.6, 0.05, 2.2 }, { 0, 0.18, 0 }, "indigo")
	for k = 0, 9 do
		kit.add("Block", { 0.5, 0.05, 1.4 }, { -13.5 + k * 3, 0.2, 0 }, "yellow")
	end
	start("Shelves", 4, -15)
	Nile.shelf(kit, -1.4, 0)
	Nile.shelf(kit, 1.4, 0)
	for _, at in { { 5, 3.6 }, { 11.4, 3.6 }, { 11.4, -3 } } do
		start("Scribes", at[1], at[2], LEVEL + 0.14)
		Nile.desk(kit, 0, 0)
	end
	for _, at in { { -6.5, -13 }, { -6.5, 13 }, { 28.6, -13 }, { 28.6, 13 } } do
		start("Vase", at[1], at[2], LEVEL + 0.14)
		kit.turned({ { 0, 0.26 }, { 0.5, 0.46 }, { 0.9, 0.4 }, { 1.2, 0.22 }, { 1.35, 0.3 } }, "turquoise", 0.15)
		for k = 0, 4 do
			local a = k * 1.26
			kit.rod({ 0, 1.2, 0 }, { 0.4 * math.cos(a), 2, 0.4 * math.sin(a) }, 0.03, "leafDark", true)
			kit.ball({ 0.26, 0.34, 0.26 }, { 0.4 * math.cos(a), 2.1, 0.4 * math.sin(a) }, if k % 2 == 0 then "white" else "bluePale")
		end
	end

	-- The great front, and a forecourt with trees down to the street.
	start("Front", -14, 0)
	for _, side in { -1, 1 } do
		for k = 0, 3 do
			kit.add("Block", { 3.6 - k * 0.3, 2.4, 10 - k * 0.5 }, { 0, 1.2 + k * 2.4, side * 8.6 }, "lime", { collide = true })
		end
		kit.add("Block", { 3.2, 0.5, 9.2 }, { 0, 9.8, side * 8.6 }, "turquoise")
		kit.add("Block", { 3.4, 0.2, 9.4 }, { 0, 10.1, side * 8.6 }, "red")
		kit.rod({ -2.4, 0, side * 5 }, { -2.4, 12, side * 5 }, 0.12, "timber", true) -- poles with long flags
		kit.add("Block", { 0.06, 3, 0.9 }, { -2.4, 10.2, side * 5.6 }, if side > 0 then "red" else "doorBlue")
	end
	for k = 0, 5 do
		kit.add("Block", { 2.6, 0.06, 5 }, { -3.4 - k * 2.8, 0.03, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	for i = 0, 7 do
		start("Palms" .. i % 4, if i % 2 == 0 then -17 else -22, (if i < 4 then -1 else 1) * (12 + i % 4 * 5))
		EdenPlants.draw.palm(kit, 1.1 + 0.14 * kit.uneven(i), i)
	end
	-- The street: paving, and the town on its far side and at both ends.
	start("Street", Land.STREET, 0)
	for k = -22, 22 do
		kit.add("Block", { 8 + 0.3 * kit.uneven(k), 0.05, 2.7 }, { 0, 0.03, k * 2.9 }, if k % 2 == 0 then "stone" else "limeShade")
	end
	for k = 0, 10 do
		start("Town" .. k % 4, -46 - 1.4 * (k % 3), -60 + k * 12)
		Nile.house(kit, 0, 0, 8.4, 8, 3.4 + 1.2 * (k * 7 % 3), k)
		start("TownBehind" .. k % 4, -58, -56 + k * 12)
		Nile.house(kit, 0, 0, 9, 8, 5 + 1.4 * (k * 5 % 3), k + 1)
	end
	for k = 0, 3 do
		for _, side in { -1, 1 } do
			start("TownNear" .. k % 2, -16 + k * 13, side * (34 + 3 * (k % 2)))
			Nile.house(kit, 0, 0, 9, 8, 4 + 1.2 * (k % 3), k + (if side > 0 then 1 else 2))
			start("TownFar" .. k % 2, -18 + k * 13, side * 50)
			Nile.house(kit, 0, 0, 9, 9, 5 + 1.3 * ((k + 1) % 3), k)
		end
	end
	for i, z in { -52, -30, 26, 48 } do -- awnings of the street sellers
		start("Awning" .. i % 2, -41, z)
		for _, x in { -1.4, 1.4 } do
			for _, dz in { -1.8, 1.8 } do
				kit.rod({ x, 0, dz }, { x, 2.3, dz }, 0.05, "wood", true)
			end
		end
		kit.add("Block", { 3.2, 0.08, 4 }, { 0, 2.36, 0 }, ({ "red", "yellow", "turquoise", "bluePale" })[i])
		kit.add("Block", { 1, 0.1, 3 }, { 0.7, 0.8, 0 }, "timber", { collide = true })
		for k = 0, 8 do
			kit.ball({ 0.26, 0.22, 0.26 }, { 0.5 + k % 2 * 0.4, 0.95, -1.2 + k * 0.3 }, ({ "pomegranateFruit", "barley", "figFruit" })[k % 3 + 1])
		end
	end
	for i = 0, 5 do
		start("FarPalms" .. i % 2, -70 + i * 28, if i % 2 == 0 then -66 else 66)
		EdenPlants.draw.palm(kit, 1.5, i)
	end

	start("Return", -22, 0)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 6 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -66, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 66, 184, 1 }, { 0, -66, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
