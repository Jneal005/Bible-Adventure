--!strict
-- "The land of Uz" (JOB 1:1). Nobody knows where it was, so this is an upland
-- farm of the east in general: fields, herds, a house and tents, the eldest
-- son's house, and a small walled town with an ash heap outside it. The plan is
-- Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Uz"
Land.ORIGIN = { 3700, 7700 }
Land.GROUND = 100
Land.BLOCKS = 12
Land.HOUSE = { -16, -14 } -- Job's
Land.FEAST = { -32, 26 } -- "their eldest brother's house" (JOB 1:13)
Land.ASHES = { -46, -24 } -- "among the ashes" (JOB 2:8)
Land.WHIRL = { -30, -66 }

Land.PLACES = {
	uzgate = { at = { 4, 10 }, face = { -16, -14 } },
	uzfield = { at = { 28, 6 }, face = { 36, 0 } },
	uzplough = { at = { 44, 3 }, face = { 78, -4 } },
	uzsky = { at = { 22, -30 }, face = { 30, -80 } },
	uzhouse = { at = { -12, -2 }, face = { -14, -6 } },
	uzashes = { at = { -34, -12 }, face = { -46, -24 } },
	uznear = { at = { -41, -19 }, face = { -46, -24 } },
	uzfeast = { at = { -22, 18 }, face = { -32, 26 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function off(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local roll = 0.9 * math.sin(x * 0.06 + 1) * math.cos(z * 0.07) + 0.3 * math.sin(x * 0.17 + z * 0.13)
	local flat = math.min(smooth((off(x, z, Land.HOUSE) - 14) / 10), smooth((off(x, z, Land.FEAST) - 8) / 8), smooth((off(x, z, { -66, -38 }) - 16) / 8), smooth((math.max(math.abs(x - 37) - 11, math.abs(z - 2) - 9)) / 8))
	local land = 3 + roll * flat
	land += 9 * smooth((x - 58) / 18) -- the ridge the riders come over
	land -= 0.9 * math.exp(-((x - 14 - 2 * math.sin(z * 0.1)) / 1.6) ^ 2) -- a ditch
	land -= 0.8 * math.exp(-((x - 0 - 2 * math.sin(z * 0.08 + 2)) / 1.4) ^ 2) * smooth((math.abs(z - 4) - 1) / 2) -- and another, with a crossing
	land += 1.3 * smooth((5.5 - off(x, z, Land.ASHES)) / 4.5)
	return land
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(x - 37) < 11 and math.abs(z - 2) < 9 or off(x, z, Land.ASHES) < 5 or off(x, z, Land.HOUSE) < 12 then
		return "Ground"
	elseif x > 64 then
		return "Sandstone"
	end
	return if math.abs(z - 4 + (x + 10) * 0.1) < 1.6 and x < 24 then "Sand" elseif height > 5 then "Sandstone" else "Grass"
end

local ADDED = "Gameplay addition"
local PERIOD = "Creative reconstruction"
local function bowl(id: string, what: string): any
	return { id = id, group = "sevendays", at = { -42.6, -20.4 }, object = what, action = "Set it down, and say nothing", hold = 1, strokes = 1, takes = "bread", reach = 4, sound = "tap" }
end
Land.SPOTS = {
	-- "The oxen were plowing" (JOB 1:14).
	{ id = "uzyoke", group = "plough", at = { 28.6, 0.4 }, object = "A pair of oxen, and their yoke", action = "Lift the yoke on to their necks", strokes = 3, hold = 0.5, reach = 3.4, sound = "groan" },
	{ id = "uzwater", group = "drink", at = { 17.4, 8.4 }, object = "The water trough", action = "Let them drink", hold = 1.2, reach = 4, says = { text = "They put their noses in up to the eyes. They will work for you all day for that.", label = ADDED } },
	{ id = "uztell", group = "tell", at = { -14, -5 }, object = "Job, standing at his door", action = "Tell him", hold = 1, reach = 60 },
	-- Seven days and seven nights (JOB 2:13).
	{ id = "uzbread", group = "sevendays", at = { -15.4, -5.6 }, object = "Bread, under a cloth, by the door", action = "Take some", gives = "bread", reach = 3 },
	bowl("uzmorning", "The men on the ground. Nobody looks up"),
	{ id = "uzjar", group = "sevennights", at = { -12.6, -6.4 }, object = "The water jar", action = "Fill a skin", gives = "water", reach = 3 },
	{ id = "uzevening", group = "sevennights", at = { -42.6, -20.4 }, object = "The men on the ground. Yesterday's bread is still there", action = "Pour water for them, and say nothing", hold = 1, strokes = 4, takes = "water", reach = 4 },
	{ id = "uzsit", group = "sevennights", after = "uzevening", at = { -40.4, -21 }, object = "The ground, a little way off", action = "Sit down too", hold = 1.6, reach = 3, says = { text = "You do not know what you would say. You stay. Perhaps that is all there is to bring.", label = ADDED } },
	-- "Oh that my words were now written!" (JOB 19:23).
	{ id = "uzpage", group = "written", at = { -39.2, -22.4 }, object = "A piece of skin with writing on it, under a stone", action = "Pick it up", hold = 1, reach = 3, sound = "rustle", says = { text = "Somebody sat near him, and wrote it down. You roll it up small and keep it in your belt.", label = PERIOD } },
	-- Long after (JOB 42:12).
	{ id = "uzagain", group = "again", at = { 28.6, 0.4 }, object = "Two young oxen, and the old yoke", action = "Lift it on to their necks", strokes = 3, hold = 0.5, reach = 3.4, sound = "groan" },
	{ id = "uzfeasting", group = "feast", at = { -29.6, 20.6 }, object = "A long cloth on the grass, and everybody", action = "Sit down with them", hold = 1.2, reach = 4 },
} :: { any }

local function house(kit: any, wide: number, deep: number, high: number)
	kit.add("Block", { wide, high, deep }, { 0, high / 2, 0 }, "plaster", { collide = true })
	kit.add("Block", { wide + 0.5, 0.35, deep + 0.5 }, { 0, high + 0.1, 0 }, "roofTan")
	kit.add("Block", { wide * 0.5, high * 0.7, deep * 0.7 }, { -wide * 0.2, high * 1.3, -deep * 0.1 }, "stone")
	kit.add("Block", { wide * 0.5 + 0.4, 0.3, deep * 0.7 + 0.4 }, { -wide * 0.2, high * 1.66, -deep * 0.1 }, "roofTan")
	kit.add("Block", { 1.5, 2.2, 0.16 }, { 1, 1.1, deep / 2 + 0.06 }, "timberDark")
	for _, x in { -wide * 0.32, wide * 0.36 } do
		kit.add("Block", { 0.8, 0.8, 0.12 }, { x, high * 0.62, deep / 2 + 0.04 }, "hoof")
	end
end

Land.SETS = {
	rows = { at = { 37, 2 }, draw = function(kit: any) -- what has been ploughed already
		for k = 0, 9 do
			kit.ball({ 21, 0.5, 0.7 }, { 0, 0.02, -8 + k * 0.9 }, if k % 2 == 0 then "soil" else "barkDark")
		end
	end },
	newrow = { at = { 37, 2 }, draw = function(kit: any)
		kit.ball({ 21, 0.6, 0.8 }, { 0, 0.04, 1.2 }, "soil")
	end },
	feasthouse = { at = Land.FEAST, draw = function(kit: any)
		house(kit, 9, 6, 3.2)
		for k = 0, 5 do
			kit.ball({ 0.5, 0.5, 0.5 }, { -4 + k * 1.6, 2.9, 3.2 }, ({ "red", "yellow", "indigoLight" })[k % 3 + 1])
		end
	end },
	-- "Behold, there came a great wind from the wilderness" (JOB 1:19): only the
	-- wind, far off, and the dust over the fields.
	wind = { at = { -32, 46 }, draw = function(kit: any)
		for k = 0, 3 do
			kit.add("Block", { 18, 5, 8 }, { -27 + k * 18, 4, 0 }, "sand", { name = "Dust" })
		end
	end },
	herds = { at = { -2, 44 }, draw = function(kit: any) -- the folds and tents of a great household
		for k = 0, 2 do
			kit.start("uz", Land.ORIGIN[1] - 14 + k * 14, Land.ORIGIN[2] + 46, false, Land.height(-14 + k * 14, 46))
			Camp.fold(kit, 4)
		end
	end },
	more = { at = { 0, 0 }, draw = function(kit: any) -- "the latter end of Job" (JOB 42:12)
		for i, at in { { 4, -24 }, { 12, -30 }, { 20, -22 }, { -2, -34 }, { 30, -28 } } do
			kit.start("uz", Land.ORIGIN[1] + at[1], Land.ORIGIN[2] + at[2], i % 2 == 0, Land.height(at[1], at[2]))
			Camp.tent(kit, i)
		end
	end },
	cloth = { at = { -30, 19 }, draw = function(kit: any)
		kit.add("Block", { 9, 0.06, 1.8 }, { 0, 0.06, 0 }, "red")
		kit.add("Block", { 9.1, 0.04, 0.4 }, { 0, 0.09, 0 }, "yellow")
		for k = 0, 8 do
			kit.add("Cylinder", { 0.5, 0.1, 0.5 }, { -4 + k, 0.16, if k % 2 == 0 then 0.4 else -0.4 }, "brick")
			kit.ball({ 0.36, 0.2, 0.36 }, { -4 + k, 0.24, if k % 2 == 0 then 0.4 else -0.4 }, ({ "straw", "red", "barley" })[k % 3 + 1])
		end
	end },
	-- "Out of the whirlwind" (JOB 38:1). It turns (Sets). Nobody is in it.
	whirl = { at = Land.WHIRL, draw = function(kit: any)
		for k = 0, 95 do
			local up = k / 95
			local a = k * 0.62
			local r = 3 + 20 * up ^ 1.5
			local s = 4 + 9 * up
			kit.ball({ s * 1.6, s * 0.5, s }, { math.cos(a) * r, 1 + up * 52, math.sin(a) * r }, ({ "storm", "smoke", "nightCloud", "sand" })[k % 4 + 1], { name = if k % 3 == 0 then "Cloud" else "HazeSmoke" })
		end
		kit.add("Block", { 20, 4, 20 }, { 0, 2, 0 }, "sand", { name = "Dust" })
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("JobsHouse", Land.HOUSE[1], Land.HOUSE[2])
	house(kit, 13, 8, 3.4)
	Camp.jar(kit, 3.6, 7.2, 1.3)
	Camp.jar(kit, 4.6, 7, 1.1)
	kit.add("Block", { 1.6, 0.5, 1 }, { 0, 0.25, 8 }, "timber")
	kit.ball({ 1, 0.4, 0.8 }, { 0, 0.6, 8 }, "cloth")
	for i, at in { { -30, -8 }, { -32, -16 }, { -6, -26 }, { -16, -28 }, { -26, -27 } } do
		start("HouseTents" .. i, at[1], at[2], nil, i % 2 == 0)
		Camp.tent(kit, i)
	end
	start("Altar", -4, -12) -- "offered burnt offerings" (JOB 1:5)
	Camp.altar(kit, 3, 4)
	start("Trough", 17, 10)
	Camp.trough(kit, 0, 0, 3)
	start("Plough", 26.6, 2)
	kit.rod({ -0.9, 0.3, 0 }, { 0.9, 0.5, 0.1 }, 0.07, "timber")
	start("Ashes", Land.ASHES[1], Land.ASHES[2], 0.2)
	for k = 0, 29 do
		local a, r = k * 2.4, 0.74 * math.sqrt(k)
		kit.ball({ 1.7, 0.4, 1.5 }, { math.cos(a) * r, 0.1 - 0.02 * k, math.sin(a) * r }, ({ "dove", "smoke", "doveDark" })[k % 3 + 1])
		if k % 4 == 0 then
			kit.ball({ 0.3, 0.12, 0.22 }, { math.cos(a) * r, 0.34 - 0.02 * k, math.sin(a) * r }, "brickDark")
		end
	end
	start("Town", -68, -38)
	Camp.town(kit, 26, 6, 7)
	start("TownWall", -56, -38)
	for k = 0, 8 do
		if k ~= 5 then
			kit.add("Block", { 2, 5, 3.4 }, { 0, 2, -14 + k * 3.2 }, if k % 2 == 0 then "stone" else "rock", { collide = true })
			kit.add("Block", { 2.4, 0.3, 3.6 }, { 0, 4.6, -14 + k * 3.2 }, "roofTan")
		end
	end
	kit.rod({ 0, 3.4, 0.2 }, { 0, 3.4, 3.8 }, 0.3, "timberDark", true)
	for i = 1, 20 do
		local x, z = 48 + kit.uneven(i) * 5, -32 + i * 3.4
		start("RidgeRocks" .. i % 3, 60 + x * 0.12, z)
		kit.ball({ 2.4, 1.6, 2 }, { 0, 0.3, 0 }, if i % 2 == 0 then "rock" else "sand")
	end
	for i, at in { { -44, 4 }, { -50, 14 }, { -46, 32 }, { -18, 34 }, { -8, 20 }, { 6, 26 }, { 8, -16 }, { 18, -14 }, { 20, 24 }, { 34, 24 }, { 44, 22 }, { -60, -4 }, { -70, 8 }, { 50, -20 }, { -34, -44 }, { 6, -44 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "olive", "almond", "fig", "carob" })[i % 4 + 1]](kit, 1.1 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 190 do
		local x, z = -84 + i * 47 % 168, -70 + i * 31 % 130
		if Land.kind(x, z, Land.height(x, z)) == "Grass" then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.32, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
			end
			if i % 6 == 0 then
				kit.ball({ 0.14, 0.1, 0.14 }, { 0.1, 0.34, 0.08 }, if i % 4 == 0 then "red" else "yellow")
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	kit.mountain(0, 0, -170, 140, 22, 4, { "grass", "rock" })
	kit.mountain(-50, 0, 170, 140, 20, 7, { "rock", "grass" })
	kit.mountain(-190, 0, 0, 120, 30, 10, { "rock", "rockDark" })
	kit.mountain(200, 0, 20, 110, 20, 13, { "sand", "rock" })

	start("Return", 2, 16)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -82, 0, 1, 170 }, { 84, 0, 1, 170 }, { 0, 72, 180, 1 }, { 0, -74, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
