--!strict
-- The valley where the ark is built (GEN 6-7). The text names no place. Noah's
-- family live on a hillside, apart; the walled towns of GEN 6:11 are only far
-- shapes and smoke. Creative reconstruction. Pure, in metres; +X east, +Z south.

local Ark = require("./Ark")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Valley"
Land.ORIGIN = { 3400, 600 }
Land.GROUND = 108
Land.WATER = true
Land.HIGH = 5 -- the hillside terrace everything stands on
Land.ARK = { 6, -34 }
local HIGH = Land.HIGH
local DOOR_X = Land.ARK[1] + Ark.DOOR.x
local SIDE = Land.ARK[2] + Ark.WIDE / 2 -- its south side
Land.SILL = HIGH + Ark.BED + Ark.DOOR.low
local SILL = Land.SILL
-- The way in: the ramp's foot, the sill, and the dark within.
Land.WAY = { { DOOR_X, SIDE + Ark.FOOT + 1.5, HIGH }, { DOOR_X, SIDE, SILL }, { DOOR_X, SIDE - 3, SILL } }
Land.STAKES = { { Land.ARK[1] - Ark.LONG / 2, SIDE + 1.6 }, { Land.ARK[1] + Ark.LONG / 2, SIDE + 1.6 }, { Land.ARK[1] + Ark.LONG / 2 + 1.6, Land.ARK[2] - Ark.WIDE / 2 } }

Land.PLACES = {
	hillwatch = { at = { -26, 24 }, face = { 10, 90 }, own = true },
	arkyard = { at = { -14, -4 }, face = { 10, -24 } },
	arkfoot = { at = { 12, -2 }, face = { 16, -22 } },
	arkview = { at = { 34, 16 }, face = { 2, -30 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

function Land.height(x: number, z: number): number
	local land = HIGH + 0.25 * math.sin(x * 0.09 + 1) * math.sin(z * 0.21) * smooth((z - 2) / 12)
	land += (1.5 - land) * smooth((z - 28) / 34) -- down to the valley floor
	land += (-0.8 - land) * smooth((3.5 - math.abs(z - 74 - 4 * math.sin(x * 0.05))) / 3) -- a stream
	land += smooth((-z - 56) / 34) * 6 -- hills behind
	land += smooth((math.abs(x) - 82) / 22) * 5 * smooth((50 - z) / 30)
	return math.min(land, 12)
end
function Land.kind(x: number, z: number, _: number): string
	local yard = math.max(math.abs(x - 6) / 80, math.abs(z + 24) / 32)
	if yard < 0.9 + 0.05 * math.sin(x * 0.7) then
		return "Mud"
	elseif z > -4 and z < 14 and x < -50 and x > -72 then
		return "Mud" -- the tilled field
	end
	return "LeafyGrass"
end

-- The family's work on the ark (GEN 6:14-16, 21), and calling in the animals.
local MADE = "Creative reconstruction"
Land.SPOTS = {
	{ id = "logs", group = "frame", at = { -24, -8 }, object = "Squared timber", action = "Take a beam", gives = "beam" },
	{ id = "pegs", group = "frame", at = { -17, -9 }, object = "Wooden pegs", action = "Take a handful", gives = "peg" },
	{ id = "pitchpot", group = "pitch", at = { -8, -10 }, object = "Pitch over the fire", action = "Fill a pot", hold = 0.5, gives = "pitch" },
	{ id = "within", group = "pitch", at = { DOOR_X, SIDE - 0.8, SILL }, object = "Inside wall", action = "Spread pitch within", hold = 0.8, strokes = 2, takes = "pitch", sound = "rustle" },
	{ id = "leaf", group = "door", at = { DOOR_X - 1.2, SIDE + 1, SILL - 0.2 }, object = "The door", action = "Fit it in the side", hold = 0.8, strokes = 3, sound = "hammer", says = { text = "It is so heavy that it takes all of you to swing it.", label = MADE } },
	{ id = "grainpile", group = "stores", at = { 27, -9 }, object = "Sacks of grain", action = "Lift one", gives = "grain" },
	{ id = "fruitpile", group = "stores", at = { 31, -7.5 }, object = "Jars of dried fruit", action = "Lift one", gives = "fruit" },
	{ id = "fodderpile", group = "stores", at = { 35, -9 }, object = "Hay and fodder", action = "Lift a bundle", gives = "fodder" },
	{ id = "storegrain", group = "stores", at = { DOOR_X - 1.2, SIDE - 1.2, SILL }, object = "Store room", action = "Set the grain inside", takes = "grain", sound = "tap" },
	{ id = "storefruit", group = "stores", at = { DOOR_X, SIDE - 2, SILL }, object = "Store room", action = "Set the jars inside", takes = "fruit", sound = "tap" },
	{ id = "storefodder", group = "stores", at = { DOOR_X + 1.2, SIDE - 1.2, SILL }, object = "Store room", action = "Stack the fodder inside", takes = "fodder", sound = "rustle" },
} :: { any }
Land.FRAME = { -18, -4, 34 }
for i, x in Land.FRAME do
	table.insert(Land.SPOTS, { id = "beam" .. i, group = "frame", at = { x, SIDE + 1.2 }, object = "Frame", action = "Set the beam", takes = "beam", sound = "tap" })
	table.insert(Land.SPOTS, { id = "peg" .. i, group = "frame", at = { x + 1.6, SIDE + 1.2 }, object = "Joint", action = "Drive in the pegs", hold = 0.4, strokes = 3, takes = "peg", after = "beam" .. i, sound = "hammer" })
	table.insert(Land.SPOTS, { id = "without" .. i, group = "pitch", at = { x, SIDE + 1.2 }, object = "Outside wall", action = "Spread pitch without", hold = 0.8, strokes = 2, takes = "pitch", sound = "rustle" })
end
-- Where each kind gathers. Sheep, goats, oxen and the birds come by sevens, the
-- rest by two (GEN 7:2-3).
Land.KINDS = {
	{ kind = "sheep", count = 7, at = { 2, 0 }, name = "Sheep" },
	{ kind = "goat", count = 7, at = { -9, 2 }, name = "Goats" },
	{ kind = "ox", count = 7, at = { 34, 4 }, name = "Oxen" },
	{ kind = "dove", count = 7, at = { 9, -4 }, name = "Doves" },
	{ kind = "stork", count = 7, at = { 24, 0 }, name = "Storks" },
	{ kind = "lion", count = 2, at = { 42, -6 }, name = "Lions" },
	{ kind = "leopard", count = 2, at = { 48, -2 }, name = "Leopards" },
	{ kind = "fox", count = 2, at = { -18, -4 }, name = "Foxes" },
	{ kind = "hare", count = 2, at = { 5, 8 }, name = "Hares" },
	{ kind = "tortoise", count = 2, at = { 14, 3 }, name = "Tortoises" },
}
for _, it in Land.KINDS do
	table.insert(Land.SPOTS, {
		id = "in" .. it.kind,
		group = "kinds",
		at = it.at,
		object = it.name,
		action = "Lead them to the ramp",
		reach = if it.kind == "ox" then 5 else 3.6,
		sends = { cue = "go", id = it.kind .. "_", group = true, apart = if it.kind == "ox" then 1.3 else 0.8, path = Land.WAY, pace = if it.kind == "tortoise" then 1 else 1.9, gone = true },
	})
end

local function from(kit: any, first: number, name: string)
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end
local function stage(name: string): any
	return { at = { Land.ARK[1], Land.ARK[2], HIGH }, draw = function(kit: any)
		Ark.draw(kit, name)
	end }
end

Land.SETS = {
	keel = stage("keel"),
	ribs = stage("ribs"),
	hull = stage("hull"),
	pitched = stage("pitched"),
	ramp = { at = { Land.ARK[1], Land.ARK[2], HIGH }, draw = Ark.ramp },
	door = { at = { Land.ARK[1], Land.ARK[2], HIGH }, draw = Ark.door },
	stakes = { at = { 0, 0, HIGH }, draw = function(kit: any) -- the measuring cord
		for i, at in Land.STAKES do
			kit.rod({ at[1], 0, at[2] }, { at[1], 1.4, at[2] }, 0.07, "barkDark")
			kit.add("Block", { 0.5, 0.3, 0.04 }, { at[1] + 0.25, 1.25, at[2] }, "red")
			local to = Land.STAKES[i + 1]
			if to then
				kit.rod({ at[1], 0.6, at[2] }, { to[1], 0.6, to[2] }, 0.02, "wool", true)
				local n = if i == 1 then 30 else 5
				for k = 1, n do -- a knot every ten cubits
					kit.ball({ 0.12, 0.12, 0.12 }, { at[1] + (to[1] - at[1]) * k / n, 0.6, at[2] + (to[2] - at[2]) * k / n }, "red")
				end
			end
		end
	end },
	cloud = { at = { 0, 40, 30 }, draw = function(kit: any)
		for k = 0, 15 do
			kit.add("Ball", { 60 + 14 * kit.uneven(k), 12, 44 }, { -110 + k % 5 * 55, 4 * kit.uneven(k + 9), -70 + k // 5 * 50 }, if k % 2 == 0 then "doveDark" else "rockDark", { name = "HazeCloud" })
		end
	end },
} :: { [string]: any }

-- A walled town, small and far off, with broken places in its wall.
local function town(kit: any, seed: number)
	for k = 0, 8 do
		if (k + seed) % 4 ~= 0 then
			kit.add("Block", { 2.3, 2.2 + 0.4 * kit.uneven(k + seed), 0.7 }, { -10 + k * 2.4, 1, -4 }, if k % 2 == 0 then "brickDark" else "brick")
		else
			kit.ball({ 1.8, 0.9, 1 }, { -10 + k * 2.4, 0.2, -3.6 }, "clodDark")
		end
		kit.add("Block", { 2.2, 2.4 + 1.8 * math.abs(kit.uneven(k * 3 + seed)), 2.4 }, { -9.5 + k * 2.3, 1.6, 0.6 * kit.uneven(k) }, if k % 3 == 0 then "brickDark" else "brick")
	end
	kit.add("Block", { 2.4, 7, 2.4 }, { 3 * kit.uneven(seed), 3.5, 1 }, "brickDark")
	for c = 0, 1 do
		for k = 0, 5 do
			kit.add("Ball", { 2 + k * 1.1, 2 + k * 0.9, 2 + k }, { -5 + c * 9 + k * 1.1, 4.5 + k * 2.3, 0 }, "rockDark", { name = "HazeSmoke" })
		end
	end
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end

	-- The farm, in the west.
	for i, at in { { -46, 10 }, { -38, 18 }, { -54, 22 } } do
		start("Farm" .. i, at[1], at[2], 0.05)
		Houses.house(kit, 5.5 + i % 2, 4.8, 2.9, ({ "yellow", "timber", "redPale" })[i], i + 1)
		for k = 0, 2 do
			Houses.pot(kit, 2 + k * 0.5, 3 + k % 2 * 0.3, 0, "lurk", 0.8 - k * 0.12)
		end
	end
	for row = 0, 5 do
		start("Barley" .. row % 2, -61, -2 + row * 2.8)
		for k = 0, 15 do
			local x = -9 + k * 1.2
			kit.rod({ x, 0, 0 }, { x + 0.12, 0.7, 0.06 * kit.uneven(k + row) }, 0.02, "barley", true)
			kit.ball({ 0.1, 0.26, 0.1 }, { x + 0.14, 0.78, 0 }, "barley")
		end
	end
	start("Fold", -34, 38)
	for k = 0, 20 do
		local a = 0.5 + k * 0.28
		kit.ball({ 1.5, 1, 1.1 }, { math.cos(a) * 5.5, 0.35, math.sin(a) * 5.5 }, if k % 2 == 0 then "stone" else "stoneDark")
	end

	-- The building yard.
	start("Logs", -24, -9.5)
	for k = 0, 9 do
		kit.rod({ -4, 0.35 + k // 4 * 0.6, -1.2 + k % 4 * 0.7 }, { 4, 0.35 + k // 4 * 0.6, -1.2 + k % 4 * 0.7 }, 0.32, if k % 2 == 0 then "timber" else "bark", true)
	end
	start("PegBox", -17, -10)
	kit.add("Block", { 1, 0.5, 0.7 }, { 0, 0.3, 0 }, "timberDark", { collide = true })
	for k = 0, 8 do
		kit.rod({ -0.4 + k * 0.1, 0.5, -0.1 }, { -0.38 + k * 0.1, 0.75, 0.1 }, 0.03, "timber", true)
	end
	start("PitchFire", -8, -11)
	for k = 0, 6 do
		local a = k * 0.9
		kit.ball({ 0.5, 0.4, 0.5 }, { math.cos(a) * 0.9, 0.15, math.sin(a) * 0.9 }, "stoneDark")
	end
	kit.add("Ball", { 0.9, 0.7, 0.9 }, { 0, 0.3, 0 }, "flame", { name = "Fire" })
	kit.ball({ 1.2, 0.9, 1.2 }, { 0, 0.95, 0 }, "brickDark")
	kit.add("Cylinder", { 0.9, 0.06, 0.9 }, { 0, 1.36, 0 }, "pitch")
	start("Grain", 27, -10)
	for k = 0, 7 do
		kit.ball({ 0.9, 0.55, 0.65 }, { -0.9 + k % 4 * 0.65, 0.25 + k // 4 * 0.45, 0.2 * kit.uneven(k) }, "woolTan")
	end
	start("Jars", 31, -8.5)
	for k = 0, 5 do
		Houses.pot(kit, -0.9 + k % 3 * 0.8, k // 3 * -0.8, 0, "figFruit", 0.9)
	end
	start("Hay", 35, -10.4)
	kit.ball({ 3, 2.2, 2.2 }, { 0, 0.6, 0 }, "barley")
	kit.ball({ 2, 1.5, 1.8 }, { 1.4, 0.4, 0.5 }, "straw")
	-- What each task leaves behind: props that hold the side, and fresh pitch.
	for i, x in Land.FRAME do
		start("Props", x, SIDE + 0.8)
		local first = #kit.specs + 1
		kit.rod({ 0, 0, 1.2 }, { 0, 3.2, -0.7 }, 0.14, "timber", true)
		from(kit, first, "After_beam" .. i)
		first = #kit.specs + 1
		for k = 0, 2 do
			kit.rod({ -0.2, 2.3 + k * 0.3, -0.15 - k * 0.18 }, { 0.25, 2.3 + k * 0.3, -0.15 - k * 0.18 }, 0.05, "timberDark", true)
		end
		from(kit, first, "After_peg" .. i)
		first = #kit.specs + 1
		for k = 0, 3 do
			kit.add("Block", { 1.6, 0.8, 0.06 }, { -1.4 + k * 0.9, 1.5 + 0.5 * kit.uneven(k + i), -0.78 }, "pitch")
		end
		from(kit, first, "After_without" .. i)
	end
	kit.start("Within", ox + DOOR_X, oz + SIDE - 1.6, false, SILL)
	local first = #kit.specs + 1
	for k = 0, 2 do
		kit.add("Block", { 0.06, 0.9, 0.8 }, { 2.3, 0.9 + k * 0.6, -0.5 + k * 0.4 }, "pitch")
	end
	from(kit, first, "After_within")
	for id, color in { storegrain = "woolTan", storefruit = "brick", storefodder = "barley" } do
		first = #kit.specs + 1
		for k = 0, 2 do
			kit.ball({ 0.6, 0.5, 0.5 }, { (if id == "storegrain" then -1.5 elseif id == "storefruit" then -0.3 else 1) + k * 0.28, 0.25 + k % 2 * 0.3, -1 }, color)
		end
		from(kit, first, "After_" .. id)
	end
	first = #kit.specs + 1
	kit.add("Block", { 0.3, 0.3, 0.5 }, { -2.2, 2.4, 1.5 }, "timberDark")
	from(kit, first, "After_leaf")

	-- Trees on the slopes; stumps where the timber came from.
	for i, at in { { -70, -38 }, { -78, -20 }, { -66, 30 }, { -20, 40 }, { 8, 34 }, { 30, 38 }, { 56, 30 }, { 80, 12 }, { 84, -20 }, { -84, 8 }, { 66, 52 }, { -56, 52 }, { -6, 56 }, { 94, 40 }, { -94, 36 } } do
		start("Trees" .. i % 5, at[1], at[2], 0.1, i % 2 == 0)
		EdenPlants.draw[({ "olive", "carob", "poplar", "almond", "fig" })[i % 5 + 1]](kit, 1.1 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 22 do
		local x, z = -78 + i * 7.2, -56 - 7 * ((i * 0.618) % 1) * 3
		start("Wood" .. i % 4, x, z, 0.1)
		if i % 3 == 0 then
			EdenPlants.draw.poplar(kit, 1.5, i)
		else
			kit.add("Cylinder", { 0.8, 0.7, 0.8 }, { 0, 0.3, 0 }, "bark")
			kit.add("Cylinder", { 0.7, 0.04, 0.7 }, { 0, 0.67, 0 }, "timber")
		end
	end
	for i, at in { { -30, 92 }, { 34, 96 }, { 84, 88 } } do
		start("Town" .. i, at[1], at[2], 0.2)
		town(kit, i)
	end
	for i = 1, 70 do
		local a, out = i * 2.4, 26 + 70 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if z > 12 or math.abs(x - 6) > 78 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 5 do
				kit.rod({ 0, 0, 0 }, { math.cos(k * 1.3 + i) * 0.22, 0.36, math.sin(k * 1.3 + i) * 0.22 }, 0.022, if i % 2 == 0 then "grass" else "grassLight", true)
			end
		end
	end
	start("Return", -24, 16)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -100, 0, 1, 210 }, { 100, 0, 1, 210 }, { 0, 70, 210, 1 }, { 0, -98, 210, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 70, wall[4] }, { 0, 25, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
