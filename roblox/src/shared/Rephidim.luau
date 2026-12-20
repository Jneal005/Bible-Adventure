--!strict
-- The camp in the wilderness of Sin where the manna fell (EXO 16), the rock in
-- Horeb (EXO 17:6), and the valley and hill of the battle with Amalek (EXO
-- 17:8-16). They are drawn as one land so that the player can walk between them;
-- the text tells of more than one camping place. The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Rephidim"
Land.ORIGIN = { 2900, 5300 }
Land.GROUND = 100
Land.BLOCKS = 16
local LEVEL = 1.8
Land.CAMP = { -62, 18 }
Land.FIELD = { -38, 18 } -- where the manna lies
Land.ROCK = { -16, -44 }
Land.HILL = { 38, -27 }
Land.TOP = 10.5 -- metres above the valley
Land.VALLEY = { 40, 8 }

Land.PLACES = {
	sincamp = { at = { -55, 15 }, face = { -48, 8 } },
	sinmorning = { at = { -53, 20 }, face = { -38, 18 } },
	rockcrowd = { at = { -13, -24 }, face = { -16, -40 } },
	valleywest = { at = { 25, 8 }, face = { 40, 8 } },
	hilltop = { at = { 38, -23.6 }, face = { 38, -27 } },
	altarplace = { at = { 34, 3 }, face = { 40, -7 } },
}

-- Those who come at the player (shared/Action/RaidSim), and where their own
-- people draw them back to.
Land.RAID = {
	cover = {},
	walls = {},
	safe = { { 26, 2 }, { 25, 8 }, { 26, 14 } },
	creep = {},
	free = {},
	toward = { 45, 8 },
	line = { { at = { 46, 3 } }, { at = { 48, 8 } }, { at = { 46, 13 } }, { at = { 51, 6 } } },
} :: any

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local dunes = 0.9 * math.sin(x * 0.07 + 1) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.2 + z * 0.14)
	local flat = math.min(smooth((apart(x, z, Land.CAMP) - 18) / 12), smooth((apart(x, z, Land.FIELD) - 17) / 8), smooth((math.max(math.abs(x - 40) - 26, math.abs(z - 8) - 13)) / 10), smooth((apart(x, z, { -14, -28 }) - 12) / 8))
	local land = LEVEL + (dunes + 0.5) * flat
	land += 7 * smooth((-z - 46) / 22) + 5 * smooth((z - 50) / 20) -- higher ground north and south
	local hill = apart(x, z, Land.HILL)
	return math.max(land, LEVEL + Land.TOP * smooth((17.5 - hill) / 13.5))
end
function Land.kind(x: number, z: number, height: number): string
	return if apart(x, z, Land.HILL) < 17 and height > 3.6 then "Slate" elseif height > 6 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
Land.QUAILS = { { -47, 12 }, { -43, 19 }, { -48, 25 }, { -39, 13 }, { -41, 26 } }
Land.FIRST = { { -44, 15 }, { -40, 20 }, { -35, 16 }, { -42, 25 }, { -33, 22 }, { -38, 11 } } -- patches of the first morning
Land.SIXTH = { { -45, 13 }, { -41, 17 }, { -37, 13 }, { -44, 22 }, { -39, 24 }, { -34, 19 }, { -32, 14 }, { -36, 28 }, { -30, 23 }, { -40, 9 } }
Land.SPOTS = {
	{ id = "sinmeasure", group = "mannaday", at = { -56, 21 }, object = "Your family's pot, and the omer to measure with", action = "Measure what you gathered", hold = 0.6, reach = 3.2, sound = "rustle", says = { text = "Your heap is bigger than your sister's. You measure both. There is an omer for each of you, and nothing over.", label = ADDED } },
	{ id = "sintaste", group = "mannaday", at = { -53.4, 22.4 }, object = "A cake your mother baked of it", action = "Taste it", hold = 0.4, reach = 3, sound = "rustle", says = { text = "Sweet, like wafers and honey. You ask for another before you have swallowed.", label = ADDED } },
	{ id = "sinpot", group = "mannasecond", at = { -60, 10.6 }, object = "The neighbours' pot, with a lid on", action = "Look inside", hold = 0.4, reach = 3.2, says = { text = "You drop the lid. It is full of worms, and it stinks. They kept some, just in case.", label = ADDED } },
	{ id = "sindouble", group = "mannadouble", at = { -56, 21 }, object = "Your family's pot, and the omer to measure with", action = "Measure it", hold = 0.6, reach = 3.2, sound = "rustle", says = { text = "Two omers for each of you. Your mother bakes, and seethes, and lays the rest by for tomorrow.", label = ADDED } },
	{ id = "sinrest", group = "mannarest", at = { -50.6, 16.6 }, object = "Your family, by the tent", action = "Sit down with them", hold = 0.5, reach = 3.2, says = { text = "Nobody has anywhere to be. In Egypt you never had a day like this.", label = ADDED } },
	{ id = "rockdrink", group = "rockwater", at = { -14.4, -33 }, object = "Water, out of a rock", action = "Drink", hold = 0.5, reach = 3.4, sound = "rustle" },
	{ id = "rockskinone", group = "rockwater", at = { -11, -29.6 }, object = "An empty water skin", action = "Fill it", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "rockskintwo", group = "rockwater", at = { -17.6, -30 }, object = "An empty water skin", action = "Fill it", hold = 0.6, reach = 3, sound = "rustle" },
} :: { any }
for i, at in Land.QUAILS do
	table.insert(Land.SPOTS, { id = "sinquail" .. i, group = "quails", at = at, object = "A quail, too tired to fly", action = "Take it up", reach = 3, sound = "wings" })
end
for i, at in Land.FIRST do
	table.insert(Land.SPOTS, { id = "mannaone" .. i, group = "mannaday", at = at, object = "Something small and white, all over the ground", action = "Gather it", hold = 0.5, reach = 3, sound = "rustle" })
end
for i, at in Land.SIXTH do
	table.insert(Land.SPOTS, { id = "mannasix" .. i, group = "mannadouble", at = at, object = "Manna", action = "Gather it", hold = 0.4, reach = 3, sound = "rustle" })
end

local function quail(kit: any, x: number, z: number, n: number)
	kit.ball({ 0.2, 0.2, 0.3 }, { x, 0.14, z }, if n % 2 == 0 then "coatLight" else "leather")
	kit.ball({ 0.12, 0.12, 0.13 }, { x, 0.25, z + 0.14 }, "leather")
	kit.ball({ 0.05, 0.04, 0.08 }, { x, 0.24, z + 0.22 }, "hoof")
	kit.ball({ 0.14, 0.08, 0.16 }, { x, 0.17, z - 0.14 }, "woolDark")
end
-- "A small round thing, as small as the hoar frost on the ground" (EXO 16:14),
-- "like coriander seed, white" (16:31).
local function manna(kit: any, x: number, z: number, n: number, seeds: number)
	for k = 1, seeds do
		local a, out = k * 2.4 + n, 0.16 * math.sqrt(k)
		kit.ball({ 0.13, 0.09, 0.13 }, { x + math.cos(a) * out, 0.03, z + math.sin(a) * out }, if k % 3 == 0 then "white" else "snow")
	end
end
local function field(kit: any, patches: { { number } }, spot: string)
	for i, at in patches do
		local first = #kit.specs + 1
		manna(kit, at[1] - Land.FIELD[1], at[2] - Land.FIELD[2], i, 22)
		for k = first, #kit.specs do
			kit.specs[k].name = "Before_" .. spot .. i
		end
	end
	for i = 1, 130 do -- and as far as you can see
		local a, out = i * 2.4, 15.5 * math.sqrt(i / 130)
		manna(kit, math.cos(a) * out, math.sin(a) * out, i, 6)
	end
end

Land.SETS = {
	quails = { at = { 0, 0 }, draw = function(kit: any) -- EXO 16:13, "covered the camp"
		for i, at in Land.QUAILS do
			local first = #kit.specs + 1
			quail(kit, at[1], at[2], i)
			for k = first, #kit.specs do
				kit.specs[k].name = "Before_sinquail" .. i
			end
		end
		for i = 1, 70 do
			local a, out = i * 2.4, 3 + 26 * math.sqrt(i / 70)
			local x, z = Land.CAMP[1] + 10 + math.cos(a) * out, Land.CAMP[2] + math.sin(a) * out
			if apart(x, z, { -55, 15 }) > 2 then
				quail(kit, x, z, i)
			end
		end
	end },
	mannafirst = { at = Land.FIELD, draw = function(kit: any)
		field(kit, Land.FIRST, "mannaone")
	end },
	mannasixth = { at = Land.FIELD, draw = function(kit: any)
		field(kit, Land.SIXTH, "mannasix")
	end },
	dew = { at = Land.FIELD, draw = function(kit: any) -- EXO 16:13-14, "the dew lay round about the host"
		for i = 1, 340 do -- drops, each catching the light
			local a, out = i * 2.4, 16 * math.sqrt(i / 340)
			local size = 0.07 + 0.05 * kit.uneven(i)
			kit.ball({ size, size * 0.7, size }, { math.cos(a) * out, 0.04, math.sin(a) * out }, if i % 3 == 0 then "turquoise" else "white")
		end
	end },
	jars = { at = { -56, 22.6 }, draw = function(kit: any)
		kit.ball({ 0.6, 0.6, 0.6 }, { -0.5, 0.28, 0 }, "brick")
		kit.add("Cylinder", { 0.34, 0.12, 0.34 }, { -0.5, 0.6, 0 }, "brickDark")
		kit.add("Cylinder", { 0.24, 0.26, 0.24 }, { 0.3, 0.14, 0.2 }, "timber") -- the omer
		for k = 0, 2 do
			kit.add("Cylinder", { 0.4, 0.06, 0.4 }, { 2.2 + k * 0.36, 0.06, 0.6 + 0.2 * (k % 2) }, "straw")
		end
		kit.ball({ 0.6, 0.56, 0.6 }, { -4, 0.26, -12.6 }, "brickDark") -- the neighbours'
		kit.add("Cylinder", { 0.42, 0.07, 0.42 }, { -4, 0.58, -12.6 }, "timber")
	end },
	spring = { at = { -16, -38 }, draw = function(kit: any) -- EXO 17:6, "there shall come water out of it"
		for k = -2, 2 do -- out of the cleft, and down
			local at = { 0.2 + k * 0.14, 3.7 - 0.1 * math.abs(k), -3.1 }
			for j = 1, 6 do
				local t = j / 6
				local to = { 0.2 + k * (0.14 + 0.34 * t), at[2] - 0.1 - 0.13 * j, -3.1 + 1.9 * math.sqrt(t) }
				kit.rod(at, to, 0.2 + 0.1 * t, if k % 2 == 0 then "water" else "white", true)
				at = to
			end
		end
		for k = 0, 11 do
			kit.ball({ 0.7 + 0.3 * kit.uneven(k), 0.45, 0.6 }, { -1.3 + k % 6 * 0.55, 0.16, -1.3 + k // 6 * 0.5 }, "white")
		end
		for k = 0, 16 do -- and runs down among the people
			kit.add("Cylinder", { 2.8 + 0.5 * (k % 3), 0.06, 2.4 }, { 0.9 * math.sin(k * 0.4), 0.05 + 0.002 * k, -0.6 + k * 0.7 }, "water")
		end
	end },
	stone = { at = { 38, -27 }, draw = function(kit: any) -- EXO 17:12, "they took a stone, and put it under him"
		kit.ball({ 1, 0.8, 0.8 }, { 0, 0.3, -0.2 }, "rockDark")
	end },
	altar = { at = { 40, -8 }, draw = function(kit: any) -- EXO 17:15
		for row = 0, 3 do
			for k = 0, 4 - row % 2 do
				for d = 0, 1 do
					kit.ball({ 0.66, 0.46, 0.62 }, { (k - 2 + row % 2 * 0.5) * 0.52, 0.2 + row * 0.34, (d - 0.5) * 0.56 }, ({ "stone", "rock", "stoneDark" })[(k + row + d) % 3 + 1], { collide = true })
				end
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	for i, at in { { -62, 24 }, { -71, 19 }, { -70, 8 }, { -60, 7 }, { -66, 32 }, { -78, 27 } } do
		start("Tent" .. i, at[1], at[2])
		Camp.tent(kit, i)
	end
	start("Hearth", -51, 23)
	Camp.hearth(kit, true)

	-- The rock in Horeb: a split crag at the foot of the high ground.
	start("HorebRock", Land.ROCK[1], Land.ROCK[2], LEVEL)
	for i, it in { { 0, 3.4, 0, 8, 8.4, 6 }, { -4.4, 2.2, 0.6, 5.4, 5.6, 5 }, { 4.2, 2.4, 0.4, 5.6, 6.2, 5 }, { -1.6, 6.6, -0.8, 5, 4.6, 4.4 }, { 2, 7, -1.2, 4, 3.6, 4 } } do
		kit.ball({ it[4], it[5], it[6] }, { it[1], it[2], it[3] }, if i % 2 == 0 then "rockRedDark" else "rockRed", { collide = true })
	end
	kit.ball({ 0.6, 4.4, 0.7 }, { 0.2, 3.4, 2.9 }, "rockRedDark") -- the cleft
	for k = 0, 8 do
		kit.ball({ 1.2 + kit.uneven(k), 0.9, 1 }, { -6 + k * 1.5, 0.2, 3.4 + kit.uneven(k + 3) }, if k % 2 == 0 then "rockRed" else "rock")
	end

	for i, at in { { -30, -8 }, { -44, -14 }, { -22, 12 }, { -6, 26 }, { -50, 42 }, { 4, -14 }, { 10, 34 }, { 66, 26 }, { 70, -18 }, { -74, -14 }, { 20, 36 } } do
		start("Acacia" .. i % 3, at[1], at[2])
		Midian.acacia(kit, 0.9 + 0.35 * kit.uneven(i), i)
	end
	local function clear(x: number, z: number): boolean -- where people walk, gather and fight
		return apart(x, z, Land.CAMP) > 20 and apart(x, z, Land.FIELD) > 17 and not (math.abs(x - 40) < 28 and math.abs(z - 8) < 14) and not (math.abs(x + 14) < 9 and z < -14 and z > -44) and apart(x, z, Land.HILL) > 6
	end
	for i = 1, 100 do
		local a, out = i * 2.4, 6 + 76 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if clear(x, z) then
			start("Rocks" .. i % 4, x, z)
			local s = 0.5 + 0.7 * kit.uneven(i) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rockRed" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rock")
		end
	end
	for i = 1, 130 do
		local a, out = i * 2.4 + 1, 4 + 78 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if clear(x, z) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(-60, 0, -120, 100, 50, 4, BARE)
	kit.mountain(40, 0, -130, 110, 62, 9, BARE)
	kit.mountain(150, 0, -40, 90, 40, 12, BARE)
	kit.mountain(150, 0, 70, 90, 30, 15, BARE)
	kit.mountain(-20, 0, 150, 130, 30, 18, BARE)
	kit.mountain(-150, 0, 0, 90, 26, 21, BARE)

	start("Return", -80, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 88, 0, 1, 190 }, { 0, 66, 190, 1 }, { 0, -62, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
