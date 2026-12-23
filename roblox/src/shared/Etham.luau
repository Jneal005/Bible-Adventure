--!strict
-- The way out of Egypt: "from Succoth" to "Etham, in the edge of the wilderness"
-- (EXO 13:20). Where either was is not known. The last green fields give way to
-- desert (Historical context); the plan of it is Creative reconstruction. Pure,
-- in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Etham"
Land.ORIGIN = { 600, 5300 }
Land.GROUND = 92
Land.BLOCKS = 16
local LEVEL = 1.6
-- The way the pillar leads, by day and then by night.
Land.ROAD = { { -64, 14 }, { -46, 4 }, { -26, 2 }, { -8, 14 }, { 12, 14 }, { 28, 2 }, { 42, -6 } }
Land.NIGHT = { { 42, -6 }, { 54, -12 }, { 68, -30 } }
Land.CAMP = { 38, 4 }

Land.PLACES = {
	succothout = { at = { -68, 17 }, face = { -50, 6 } },
	ethamdusk = { at = { 33, 2 }, face = { 42, -6 } },
	ethamnight = { at = { 41, 1 }, face = { 56, -14 } },
	chariotroad = { at = { -8, 25 }, face = { -20, 6 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function road(x: number, z: number): number -- metres from the way
	local best = math.huge
	for _, path in { Land.ROAD, Land.NIGHT } do
		for k = 2, #path do
			local a, b = path[k - 1], path[k]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
			best = math.min(best, apart(x, z, { a[1] + dx * t, a[2] + dz * t }))
		end
	end
	return best
end
Land.road = road

function Land.height(x: number, z: number): number
	local dunes = 1.3 * math.sin(x * 0.07 + 1) * math.cos(z * 0.06) + 0.5 * math.sin(x * 0.17 + z * 0.11)
	local open = smooth((x + 62) / 30) -- flat while it is still farmland
	return LEVEL + (dunes + 0.9) * open * smooth((road(x, z) - 6) / 16) * smooth((apart(x, z, Land.CAMP) - 10) / 10) + 4.5 * smooth((math.abs(z) - 52) / 24) * open
end
function Land.kind(x: number, z: number, _: number): string
	local edge = -44 + 7 * math.sin(z * 0.11) + 3 * math.sin(z * 0.31)
	if x < edge and road(x, z) > 3 then
		return "LeafyGrass"
	end
	return "Sand"
end

Land.SPOTS = {
	{ id = "ethstrap", group = "leaving", at = { -70.4, 9.6 }, object = "Your family's donkey", action = "Tighten the straps", hold = 0.6, strokes = 2, reach = 3, sound = "rustle" },
	{ id = "ethchest", group = "leaving", at = { -57, 19.8 }, object = "A painted chest on a wagon", action = "Ask what it is", hold = 0.4, reach = 3.6, says = { text = "\"Joseph,\" says the man, and lays his hand on the lid. \"He made our fathers promise. We have kept him ready a long time.\"", label = "Gameplay addition" } },
	-- "And a mixed multitude went up also with them; and flocks" (EXO 12:38).
	{ id = "ethstray1", sends = { kind = "cue", cue = "follow", id = "stray1" }, group = "stragglers", at = { -38, -9 }, object = "A lamb, eating the last green grass", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat" },
	{ id = "ethstray2", sends = { kind = "cue", cue = "follow", id = "stray2" }, group = "stragglers", at = { -14, 24 }, object = "A lamb behind a thorn bush", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat" },
	{ id = "ethstray3", sends = { kind = "cue", cue = "follow", id = "stray3" }, group = "stragglers", at = { 14, 3 }, object = "A lamb, going the wrong way", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat" },
	{ id = "ethroll", group = "ethamcamp", at = { 31, 9.4 }, object = "Rolled mats on the cart", action = "Take one down", gives = "roll", reach = 3 },
	{ id = "ethmat", group = "ethamcamp", at = { 39, 9 }, object = "A flat place", action = "Spread the mat", takes = "roll", reach = 3, sound = "rustle" },
	{ id = "ethskin", group = "ethamcamp", at = { 29, 6.4 }, object = "Water skin", action = "Take it up", gives = "skin", reach = 2.8 },
	{ id = "ethdrink", group = "ethamcamp", at = { 42.6, 6.6 }, object = "An old man who walked all day", action = "Give him water", takes = "skin", reach = 3, says = { text = "He drinks, and gives it back, and goes on looking up at the cloud.", label = "Gameplay addition" } },
} :: { any }

Land.SETS = {
	booths = { at = { -66, 16 }, draw = function(kit: any) -- where they stopped first (EXO 12:37); the name means booths
		for i, at in { { -4, 12 }, { 3, 14 }, { -8, -9 }, { 1, -10 } } do
			local x, z = at[1], at[2]
			for _, dx in { -1.1, 1.1 } do
				for _, dz in { -0.9, 0.9 } do
					kit.rod({ x + dx, 0, z + dz }, { x + dx, 1.7, z + dz }, 0.05, "bark", true)
				end
			end
			for k = 0, 5 do
				kit.ball({ 0.6, 0.22, 2.5 }, { x - 1.2 + k * 0.48, 1.78 + 0.06 * (k % 2), z }, if (k + i) % 2 == 0 then "leafDark" else "reed")
			end
		end
	end },
	chest = { at = { 47, 9 }, draw = function(kit: any) -- EXO 13:19 and GEN 50:26, "he was put in a coffin in Egypt"
		for _, x in { -0.7, 0.7 } do
			kit.add("Block", { 0.16, 0.3, 0.9 }, { x, 0.15, 0 }, "wood")
		end
		kit.add("Block", { 2.1, 0.55, 0.72 }, { 0, 0.58, 0 }, "timber", { collide = true })
		kit.add("Block", { 2.2, 0.12, 0.8 }, { 0, 0.9, 0 }, "timberDark")
		for k = 0, 3 do
			kit.add("Block", { 0.1, 0.57, 0.75 }, { -0.8 + k * 0.53, 0.58, 0 }, if k % 2 == 0 then "turquoise" else "red")
		end
	end },
	mats = { at = Land.CAMP, draw = function(kit: any)
		for i, at in { { -3, 4 }, { -1, 6 }, { 3.6, 5 }, { 6, 3.6 } } do
			kit.add("Block", { 1, 0.05, 1.9 }, { at[1], 0.04, at[2] }, ({ "straw", "redPale", "woolTan", "bluePale" })[i])
		end
		local first = #kit.specs + 1
		kit.add("Block", { 1, 0.05, 1.9 }, { 1, 0.04, 5 }, "indigoLight")
		kit.specs[first].name = "After_ethmat"
	end },
	dust = { at = { -44, -5 }, draw = function(kit: any) -- behind the chariots
		for k = 0, 5 do
			kit.add("Block", { 10, 1, 5 }, { k * 11, 0.6, 2 * math.sin(k) }, "sand", { name = "Dust" })
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	for i, at in { { -76, 2 }, { -70, 30 }, { -54, 26 }, { -50, -14 }, { -78, -20 }, { -60, -30 } } do
		start("Palms" .. i % 3, at[1], at[2])
		EdenPlants.draw.palm(kit, 1.1 + 0.2 * kit.uneven(i), i)
	end
	for i, at in { { -30, 18 }, { -22, -14 }, { 2, 28 }, { 4, -10 }, { 22, 24 }, { 34, -24 }, { 54, 16 }, { 48, 34 }, { 70, -8 }, { -8, -34 }, { 20, -42 }, { -34, 42 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Midian.acacia(kit, 1 + 0.3 * kit.uneven(i), i)
	end
	for i = 1, 70 do
		local a, out = i * 2.4, 8 + 68 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if road(x, z) > 5 and apart(x, z, Land.CAMP) > 11 and x > -44 then
			start("Rocks" .. i % 4, x, z)
			local s = 0.5 + 0.5 * kit.uneven(i) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rock")
		end
	end
	for i = 1, 170 do -- green tufts in the west, dry ones in the east
		local a, out = i * 2.4 + 1, 5 + 74 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if road(x, z) > 3 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if x < -44 then "leaf" elseif i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	start("Hearth", 36, 6)
	Camp.hearth(kit, true)
	kit.start("Hills", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(130, 0, -110, 100, 34, 4, BARE)
	kit.mountain(150, 0, 30, 100, 28, 9, BARE)
	kit.mountain(70, 0, 160, 120, 26, 12, BARE)
	kit.mountain(0, 0, -160, 110, 22, 15, BARE)

	start("Return", -74, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -82, 0, 1, 170 }, { 78, 0, 1, 170 }, { 0, 66, 170, 1 }, { 0, -66, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
