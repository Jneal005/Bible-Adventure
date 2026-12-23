--!strict
-- The bitter water of Marah, and Elim, "where were twelve wells of water, and
-- threescore and ten palm trees" (EXO 15:23-27). The wells and the palms are the
-- number the verse gives; where they stand is Creative reconstruction. Pure, in
-- metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Marah"
Land.ORIGIN = { 2100, 5300 }
Land.GROUND = 92
Land.BLOCKS = 16
local LEVEL = 1.7
Land.POOL = { -30, -8 }
Land.ELIM = { 42, 2 }
Land.ROAD = { { -78, 8 }, { -58, 2 }, { -38, 0 }, { -18, 4 }, { 4, 8 }, { 22, 4 }, { 42, 2 } }
Land.WELLS = { { 26, -8 }, { 31, 9 }, { 34, -17 }, { 37, 22 }, { 42, -5 }, { 44, 13 }, { 48, -20 }, { 52, 4 }, { 54, 22 }, { 58, -11 }, { 63, 11 }, { 67, -3 } } -- twelve
Land.GROVES = { { 25, 1 }, { 32, -26 }, { 30, 18 }, { 48, 29 }, { 57, -22 }, { 59, 14 }, { 45, 4 } } -- seven, of ten each

Land.PLACES = {
	marahroad = { at = { -70, 6 }, face = { -50, 0 } },
	marahpool = { at = { -35, -2 }, face = { -30, -8 } },
	elimgate = { at = { 18, 5 }, face = { 42, 2 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function road(x: number, z: number): number
	local best = math.huge
	for k = 2, #Land.ROAD do
		local a, b = Land.ROAD[k - 1], Land.ROAD[k]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, apart(x, z, { a[1] + dx * t, a[2] + dz * t }))
	end
	return best
end

function Land.height(x: number, z: number): number
	local dunes = 1.2 * math.sin(x * 0.08 + 2) * math.cos(z * 0.07) + 0.4 * math.sin(x * 0.19 + z * 0.13)
	local land = LEVEL + (dunes + 0.8) * smooth((road(x, z) - 6) / 16) * smooth((apart(x, z, Land.ELIM) - 34) / 10)
	land += 4.5 * smooth((math.abs(z) - 50) / 22)
	return land - 0.9 * smooth((6.4 - apart(x, z, Land.POOL)) / 3)
end
function Land.kind(x: number, z: number, _: number): string
	local elim = apart(x, z, Land.ELIM) + 4 * math.sin(x * 0.3) * math.cos(z * 0.27)
	if elim < 31 and road(x, z) > 2.4 then
		return "LeafyGrass"
	end
	return if apart(x, z, Land.POOL) < 6 then "Mud" else "Sand"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "marahtaste", group = "marahbitter", at = { -33.4, -4.6 }, object = "Water! The first in three days", action = "Drink", hold = 0.6, reach = 3.4, sound = "rustle", says = { text = "You spit it out. It is bitter, so bitter that your tongue curls. All round the pool people are doing the same.", label = ADDED } },
	{ id = "marahdrink", group = "marahsweet", at = { -33.4, -4.6 }, object = "The same water", action = "Taste it again", hold = 0.6, reach = 3.4, sound = "rustle", says = { text = "It is sweet. You drink until you have to stop to breathe.", label = ADDED } },
	{ id = "marahfill", group = "marahsweet", at = { -28, -2.8 }, object = "Your family's water skins", action = "Fill them", hold = 0.5, strokes = 3, reach = 3.2, sound = "rustle" },
} :: { any }
for i, at in Land.WELLS do
	table.insert(Land.SPOTS, { id = "elimwell" .. i, group = "elimwells", at = { at[1], at[2] + 1.2 }, object = "A well", action = "Look in, and drink", reach = 3, sound = "rustle" })
end
for i, at in Land.GROVES do
	table.insert(Land.SPOTS, { id = "elimpalms" .. i, group = "elimwells", at = at, object = "A stand of palm trees", action = "Count them", reach = 4.6, sound = "tap" })
end

Land.SETS = {
	tree = { at = { -37.5, -12.5 }, draw = function(kit: any) -- "the LORD shewed him a tree" (EXO 15:25); which kind is not told
		Midian.acacia(kit, 0.9, 3)
	end },
	bitter = { at = Land.POOL, draw = function(kit: any)
		kit.add("Cylinder", { 11.5, 0.06, 10.3 }, { 0, 0.62, 0 }, "wool")
		for k = 0, 11 do
			local a = k * 2.4
			kit.ball({ 1.3, 0.08, 0.9 }, { math.cos(a) * 1.35 * math.sqrt(k), 0.65, math.sin(a) * 1.2 * math.sqrt(k) }, if k % 2 == 0 then "woolTan" else "reed")
		end
	end },
	cast = { at = Land.POOL, draw = function(kit: any)
		kit.rod({ -2.6, 0.1, -1 }, { 1.8, 0.35, 0.6 }, 0.16, "bark", true)
		for k = 0, 6 do
			local a = k * 0.9
			kit.rod({ 0.6 + k * 0.2, 0.3, 0.1 }, { 1.4 + k * 0.25 + math.cos(a) * 0.8, 0.5 + 0.2 * (k % 2), math.sin(a) * 1.3 }, 0.05, "bark", true)
			kit.ball({ 0.9, 0.35, 0.8 }, { 1.5 + k * 0.25 + math.cos(a) * 0.8, 0.55, math.sin(a) * 1.3 }, if k % 2 == 0 then "leafDark" else "leaf")
		end
	end },
	elimcamp = { at = { 40, -13 }, draw = function(kit: any) -- "and they encamped there by the waters"
		for i, color in { "straw", "redPale", "woolTan", "bluePale", "indigoLight" } do
			kit.add("Block", { 1, 0.05, 1.9 }, { (i - 3) * 1.7, 0.04, (i % 2) * 1.2 }, color)
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	-- Marah: a brown pool with salt round its edge.
	start("MarahPool", Land.POOL[1], Land.POOL[2], LEVEL - 0.34)
	kit.add("Cylinder", { 11.4, 0.06, 10.2 }, { 0, 0, 0 }, "water")
	for k = 0, 15 do
		local a = k * math.pi / 8
		kit.ball({ 1.2 + 0.6 * kit.uneven(k), 0.14, 0.8 }, { math.cos(a) * 5.5, 0.1, math.sin(a) * 5 }, if k % 3 == 0 then "woolTan" else "snow")
	end
	for k = 0, 8 do
		local a = k * 0.75 + 0.4
		for j = 0, 3 do
			kit.rod({ math.cos(a) * 5.7, 0, math.sin(a) * 5.3 }, { math.cos(a) * 5.7 + 0.3 * math.cos(j * 1.6), 0.9 + 0.3 * kit.uneven(j + k), math.sin(a) * 5.3 + 0.3 * math.sin(j * 1.6) }, 0.025, "straw", true)
		end
	end
	-- Elim: twelve wells, each a ring of stones round still water.
	for i, at in Land.WELLS do
		start("Well" .. i, at[1], at[2])
		for k = 0, 8 do
			local a = k * math.pi * 2 / 9
			kit.ball({ 0.52, 0.42, 0.44 }, { math.cos(a) * 0.82, 0.16, math.sin(a) * 0.82 }, if (k + i) % 2 == 0 then "stone" else "stoneDark", { collide = true })
		end
		kit.add("Cylinder", { 1.35, 0.05, 1.35 }, { 0, 0.17, 0 }, "turquoise")
	end
	local n = 0
	for g, at in Land.GROVES do -- "threescore and ten palm trees"
		for k = 1, 10 do
			n += 1
			local a, out = k * 2.4 + g, 1.7 * math.sqrt(k + 0.6)
			local x, z = at[1] + math.cos(a) * out, at[2] + math.sin(a) * out
			for _, well in Land.WELLS do
				local d = apart(x, z, well)
				if d < 2 then -- no tree stands in a well
					x, z = well[1] + (x - well[1]) / d * 2.2, well[2] + (z - well[2]) / d * 2.2
				end
			end
			start("ElimPalm" .. n, x, z)
			EdenPlants.draw.palm(kit, 0.95 + 0.4 * kit.uneven(n), n)
		end
	end
	for i, at in { { -62, -14 }, { -48, 16 }, { -22, 18 }, { -10, -14 }, { 6, 24 }, { -66, 30 }, { 2, -30 } } do
		start("Acacia" .. i % 3, at[1], at[2])
		Midian.acacia(kit, 0.9 + 0.3 * kit.uneven(i), i)
	end
	for i = 1, 70 do
		local a, out = i * 2.4, 8 + 68 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if road(x, z) > 4 and apart(x, z, Land.ELIM) > 33 and apart(x, z, Land.POOL) > 9 then
			start("Rocks" .. i % 4, x, z)
			local s = 0.5 + 0.6 * kit.uneven(i) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rock")
		end
	end
	for i = 1, 150 do
		local a, out = i * 2.4 + 1, 4 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if road(x, z) > 3 and apart(x, z, Land.POOL) > 7 then
			start(EdenPlants.SOFT, x, z)
			local green = apart(x, z, Land.ELIM) < 33
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if green then "leaf" elseif i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(140, 0, -70, 110, 42, 4, BARE)
	kit.mountain(150, 0, 60, 100, 34, 9, BARE)
	kit.mountain(20, 0, 160, 130, 28, 12, BARE)
	kit.mountain(0, 0, -150, 120, 32, 15, BARE)
	kit.mountain(-150, 0, -40, 90, 20, 18, BARE)

	start("Return", -74, 14)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -82, 0, 1, 170 }, { 80, 0, 1, 170 }, { 0, 64, 170, 1 }, { 0, -64, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
