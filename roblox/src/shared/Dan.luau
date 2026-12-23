--!strict
-- The country by Dan, where Abram came up with the four kings by night (GEN
-- 14:14-16). The verse gives no more than the place, the night and the dividing
-- of his men: the hollow, the camp in it and the tall grass round it are Creative
-- reconstruction. Springs rise there (Historical context). Pure, in metres; +X
-- is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Dan"
Land.ORIGIN = { 1300, 4500 }
Land.GROUND = 92
Land.WATER = true
Land.CAMP = { 8, -4 }
Land.ROCK = { -35, -7 } -- where the player's band waits
local CARTS = { { -19, -27 }, { -6, -34 }, { 9, -37 } }
local TENTS = { { 10, 9, 1 }, { 20, 0, 2 }, { -2, 4, 3 }, { 4, -17, 4 }, { 18, -15, 5 }, { 26, 10, 6 } }
local GRASS = {
	{ -20, 50, 3 }, { -28, 43, 3 }, { -34, 35, 2.8 }, { -29, 26, 2.8 }, { -37, 18, 3 }, { -31, 9, 2.8 }, { -37, 1, 3 },
	{ -39, -16, 2.8 }, { -36, -25, 3 }, { -31, -34, 3 }, { -24, -39, 2.6 }, { -15, -45, 3 }, { -5, -46, 2.8 }, { 5, -48, 3 },
}

-- For the raid (Action/RaidSim).
Land.RAID = {
	cover = GRASS,
	walls = { { -33.4, -9.4, 2 }, { -24, 33, 1.6 }, { -33, 13.6, 1.2 } },
	safe = { { -20, 56 }, { -28, 43 }, { -29, 26 }, { -31, 9 }, { -36, -5 }, { -36, -25 }, { -15, -45 } },
	creep = {
		{ at = { -22, 37 }, path = { { -22, 37 }, { -41, 28 } } },
		{ at = { -40, 12 }, path = { { -40, 12 }, { -25, 17 } } },
		{ at = { -22, 4 }, path = { { -22, 4 }, { -40, 5.6 } } },
	},
	free = {
		{ at = { -25, -23 }, face = { 4, -8 } },
		{ at = { -13, -30 }, face = { 4, -8 } },
		{ at = { 1, -33 }, face = { 6, -8 } },
		{ at = { -20, -35 }, path = { { -20, -35 }, { -2, -41 } } },
	},
	toward = { 8, -4 },
} :: any
for _, at in CARTS do
	table.insert(Land.RAID.walls, { at[1], at[2], 1.3 })
end
for _, at in TENTS do
	table.insert(Land.RAID.walls, { at[1], at[2], 2.8 })
end
-- Where each thrown stone lands.
Land.STONES = { ["do:pebble1"] = { -12, 40 }, ["do:pebble2"] = { -16, 14 }, ["do:pebble3"] = { -22, -14 } } :: { [string]: { number } }

Land.PLACES = {
	danhalt = { at = { -18, 60 }, face = { -20, 40 } },
	danrock = { at = { -36, -5.4 }, face = { -20, -22 } },
	danmorning = { at = { -12, 56 }, face = { -12, 40 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function stream(z: number): number
	return -50 + 3 * math.sin(z * 0.07)
end

function Land.height(x: number, z: number): number
	local land = 2.2 + 0.3 * math.sin(x * 0.08 + 1) * math.cos(z * 0.07) + 0.12 * math.sin(x * 0.27 + z * 0.19)
	land += (1.8 - land) * smooth((34 - apart(x, z, Land.CAMP)) / 14)
	land += 7 * smooth((math.abs(x - 2) - 60) / 18) + 5 * smooth((-z - 58) / 20) + 2.4 * smooth((z - 58) / 20)
	land += (-0.7 - land) * smooth((3.4 - math.abs(x - stream(z))) / 2.6)
	return math.min(land, 12)
end
function Land.kind(x: number, z: number, _: number): string
	local bank = math.abs(x - stream(z))
	if bank < 3.4 then
		return "Sand"
	end
	return if apart(x, z, Land.CAMP) < 20 + 3 * math.sin(x * 0.4 + z * 0.3) then "Mud" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "pebble1", group = "pebblea", at = { -29.6, 44 }, object = "A loose stone", action = "Throw it, to draw them away", hold = 0.4, reach = 3, sound = "dig" },
	{ id = "pebble2", group = "pebblea", at = { -30, 27.4 }, object = "A loose stone", action = "Throw it, to draw them away", hold = 0.4, reach = 3, sound = "dig" },
	{ id = "pebble3", group = "captives", at = { -38, -16 }, object = "A loose stone", action = "Throw it, to draw them away", hold = 0.4, reach = 3, sound = "dig" },
	{ id = "freeone", group = "captives", at = { -17, -29.4 }, object = "Two women", action = "Untie the ropes", hold = 1.4, reach = 3, sound = "rustle", says = { text = "They do not make a sound. They know the way out better than you do.", label = ADDED }, sends = { cue = "go", id = "bounda", group = true, path = { { -32, -33 }, { -39, -18 }, { -37, -3 } }, pace = 3.4, apart = 0.3 } },
	{ id = "freetwo", group = "captives", at = { -4, -36.6 }, object = "Four people", action = "Untie the ropes", hold = 1.4, reach = 3, sound = "rustle", says = { text = "An old man takes your arm and does not let go until he is in the grass.", label = ADDED }, sends = { cue = "go", id = "boundb", group = true, path = { { -16, -46 }, { -34, -33 }, { -39, -16 }, { -35, -2 } }, pace = 3.2, apart = 0.4 } },
	{ id = "freethree", group = "captives", at = { 11, -39.6 }, object = "Lot", action = "Untie the ropes", hold = 1.4, reach = 3, sound = "rustle", says = { text = "It is Abram's brother's son. He looks at you as if you were a dream.", label = ADDED }, sends = { cue = "go", id = "lot", path = { { 4, -48 }, { -20, -46 }, { -38, -22 }, { -35, -4 } }, pace = 3.2 } },
} :: { any }

-- A heavy two-wheeled cart with solid wheels, as in models from Mesopotamia.
local function cart(kit: any, seed: number)
	kit.add("Block", { 2.2, 0.14, 1.5 }, { 0, 0.78, 0 }, "timber", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { 2.2, 0.5, 0.08 }, { 0, 1.06, side * 0.72 }, "timberDark")
		kit.add("Cylinder", { 1.3, 0.14, 1.3 }, { 0.1, 0.65, side * 0.9 }, "timberDark", { axis = { 0, 0, 1 } })
		kit.add("Cylinder", { 0.3, 0.2, 0.3 }, { 0.1, 0.65, side * 0.92 }, "wood", { axis = { 0, 0, 1 } })
	end
	kit.rod({ -1.1, 0.75, 0 }, { -3, 0.2, 0 }, 0.06, "wood", true)
	for k = 0, 4 do -- "all the goods" (GEN 14:16)
		kit.ball({ 0.7, 0.56, 0.6 }, { -0.7 + k % 3 * 0.65, 1.1 + k // 3 * 0.4, (k % 2 - 0.5) * 0.6 }, ({ "yellow", "woolTan", "redPale", "indigo", "cloth" })[(k + seed) % 5 + 1])
	end
	Camp.jar(kit, 1.8, 0.5, 1)
	Camp.jar(kit, 1.6, -0.4, 0.8)
	Camp.sack(kit, -1.6, 1.1, "woolTan")
end

Land.SETS = {
	ropes = { at = { -4, -34 }, draw = function(kit: any)
		for _, at in { { -17, -29.4, "freeone" }, { -4, -36.6, "freetwo" }, { 11, -39.6, "freethree" } } :: { { any } } do
			local dy = Land.height(at[1], at[2]) - Land.height(-4, -34)
			local first = #kit.specs + 1
			for k = 0, 2 do
				kit.rod({ at[1] + 4 - 1.4, dy + 0.6 + k * 0.05, at[2] + 34 + 0.5 }, { at[1] + 4 + 1.4, dy + 0.55 + k * 0.05, at[2] + 34 + 0.5 + k * 0.06 }, 0.03, "straw", true)
			end
			for i = first, #kit.specs do
				kit.specs[i].name = "Before_" .. at[3]
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end

	for i, at in TENTS do
		start("Tents" .. i, at[1], at[2])
		Camp.tent(kit, at[3])
	end
	for i, at in { { 5, -4 }, { 14, 3 }, { 12, -9 }, { -4, -10 }, { -22, -20 }, { 3, -30 } } do
		start("Fires" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	for i, at in CARTS do
		start("Carts" .. i, at[1], at[2])
		cart(kit, i)
	end
	for i, at in { { -17, -29.9 }, { -4, -37.1 }, { 11, -40.1 } } do -- what the ropes are tied to
		start("Posts" .. i, at[1], at[2])
		for _, side in { -1.4, 1.4 } do
			kit.rod({ side, 0, 1 }, { side, 1, 1 }, 0.06, "wood", true)
		end
	end
	for i, at in { { -33.4, -9.4, 3.6 }, { -24, 33, 2.9 }, { -33, 13.6, 2.2 }, { -43, -30, 3 }, { 30, -34, 4 }, { 36, 30, 3.4 }, { -8, 30, 2.6 } } do
		start("Boulders" .. i, at[1], at[2], 0.3)
		kit.add("Ball", { at[3], at[3] * 0.75, at[3] * 0.9 }, { 0, at[3] * 0.26, 0 }, "rockDark")
		kit.ball({ at[3] * 0.7, at[3] * 0.5, at[3] * 0.6 }, { at[3] * 0.3, at[3] * 0.2, at[3] * 0.3 }, "rock")
		kit.add("Cylinder", { at[3] * 0.8, at[3] * 0.6, at[3] * 0.8 }, { 0, at[3] * 0.3, 0 }, "rock", { hidden = true, collide = true })
	end

	-- Tall grass, thick enough to hide in, paler than the rest so it can be seen.
	for i, patch in GRASS do
		local count = math.floor(patch[3] * 8)
		for k = 1, count do
			local a, out = k * 2.4, patch[3] * math.sqrt(k / count) * 0.96
			local x, z = patch[1] + math.cos(a) * out, patch[2] + math.sin(a) * out
			start(EdenPlants.SOFT, x, z)
			for j = 1, 4 do
				local b = j * 1.6 + k + i
				local lean, tall = 0.16, 1.25 + 0.2 * kit.uneven(k * 7 + j + i * 31)
				local long = math.sqrt(lean * lean + tall * tall)
				kit.add("Ball", { 0.15, tall, 0.15 }, { math.cos(b) * 0.24, tall * 0.46, math.sin(b) * 0.24 }, if j % 3 == 0 then "grass" elseif j % 3 == 1 then "barleyGreen" else "grassLight", { axis = { math.cos(b) * lean / long, tall / long, math.sin(b) * lean / long } })
			end
		end
	end

	for i, at in { { -46, 52 }, { -44, 22 }, { -45, -4 }, { -46, -40 }, { 30, 44 }, { 44, 20 }, { 46, -18 }, { 24, -52 }, { -14, 18 }, { -52, -20 }, { 6, 44 }, { 40, -44 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "olive", "almond", "carob" })[i % 3 + 1]](kit, 1.3 + 0.15 * kit.uneven(i), i)
	end
	for i = 1, 150 do
		local a, out = i * 2.4, 10 + 58 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if math.abs(x - stream(z)) > 4 and apart(x, z, Land.CAMP) > 20 then
			start(EdenPlants.SOFT, x, z)
			if i % 9 == 0 then
				kit.ball({ 0.7, 0.4, 0.6 }, { 0, 0.1, 0 }, "stoneDark")
			else
				for k = 1, 3 do
					local b = k * 2 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.16, 0.26, math.sin(b) * 0.16 }, 0.021, if i % 3 == 0 then "grassLight" else "grass", true)
				end
			end
		end
	end
	for i = 0, 22 do
		local z = -66 + i * 6
		start(EdenPlants.SOFT, stream(z) + (if i % 2 == 0 then 3 else -3), z)
		for k = 0, 3 do
			kit.rod({ k * 0.2, -0.3, 0 }, { k * 0.26, 1.7 + 0.3 * kit.uneven(i + k), 0 }, 0.03, "reed", true)
		end
	end
	for i, at in { { -230, -60 }, { 220, -120 }, { -40, -260 }, { 120, -250 }, { 230, 110 }, { -220, 130 } } do
		kit.start("FarHills" .. i, ox, oz, false, 0)
		kit.mountain(at[1], -2, at[2], 150, if i == 3 then 90 else 36, i) -- Hermon stands to the north
	end

	start("Return", -12, 62)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -62, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 70, 184, 1 }, { 0, -72, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 60, side[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
