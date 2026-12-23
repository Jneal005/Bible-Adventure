--!strict
-- Where Joseph lays up corn and sells it (GEN 41:46-57), and the house he is
-- master of (GEN 43:16-34, 44:14, 45:1, 50:15-21), with the road out of the city
-- between them. The granary follows the painted wooden model from Meketre's tomb:
-- a walled yard, rooms filled from the roof, sack carriers, and scribes writing
-- (Historical context, period guide Part 2). The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Nile = require("./Nile")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "City"
Land.ORIGIN = { 2900, 4500 }
Land.GROUND = 92
Land.BLOCKS = 14
Land.WATER = true
local LEVEL = 1.6
Land.SEAT = { -10, -17 } -- where Joseph sits in the yard
Land.BINS = { -35, -28, -21, -14 }
local ROOF = 3.5
Land.HOUSE = { 34, 14 } -- the middle of the hall
Land.DOOR = { 18, 14 }
Land.ROAD = { 2, -54 } -- where they are overtaken (GEN 44:6)
Land.TABLES = { own = { 42, 14 }, brothers = { 32, 7 }, egyptians = { 32, 22 } }

Land.PLACES = {
	granarygate = { at = { -20, 7 }, face = { -22, -18 } },
	granary = { at = { -14, -11 }, face = { -20, -8 } },
	househall2 = { at = { 32, 15.6 }, face = { 40, 14 } },
	forecourt = { at = { 12, 19 }, face = { 18, 14 } },
	cityroad = { at = { 2, -14 }, face = { 2, -50 } },
	housewatch = { at = { 38.4, 19.4 }, face = { 36.6, 13.6 } },
}

-- The eleven places at the long table, from the eldest to the youngest.
function Land.place(n: number): { number }
	return { 23.6 + n * 1.5, 5.4 }
end
-- And where they wait, in no order at all.
local MIXED = { 5, 9, 2, 11, 7, 1, 10, 4, 8, 3, 6 }
Land.AGES = { "Reuben", "Simeon", "Levi", "Judah", "Dan", "Naphtali", "Gad", "Asher", "Issachar", "Zebulun", "Benjamin" }
function Land.waits(n: number): { number }
	local k = table.find(MIXED, n) :: number
	return { 24 + k * 1.35, 12.6 + (if k % 2 == 0 then 1.3 else 0) }
end
-- Their sacks on the road, each with its own ass behind it.
function Land.sack(n: number): { number }
	local k = table.find(MIXED, n) :: number
	return { 6.2, -62 + k * 2 }
end

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function shore(z: number): number
	return -64 + 2 * math.sin(z * 0.06)
end
-- Where feet stand higher than the ground: Joseph's house, and its carpet.
Land.FLOORS = { { 18, 48, 0, 28, 0.13 }, { 23, 35, 12.9, 15.9, 0.19 } }
function Land.height(x: number, z: number): number
	local land = LEVEL + 7 * smooth((x - 62) / 20) + 5 * smooth((z - 56) / 24) * smooth((x + 40) / 20)
	return math.min(land, 14) + (-1.6 - land) * smooth((shore(z) - x) / 5)
end
function Land.kind(x: number, z: number, _: number): string
	if x < shore(z) - 1 or math.abs(x - 2) < 3 then
		return "Sand"
	elseif x < -42 + 1.4 * math.sin(z * 0.3) or z < -34 then
		return if math.abs(z % 14 - 7) < 1.2 then "Mud" else "LeafyGrass"
	elseif x > 8 and x < 16 and z > 22 then
		return "LeafyGrass"
	end
	return "Sand"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
local function bin(n: number): { number }
	return { Land.BINS[n], -27, LEVEL + ROOF + 0.2 }
end
local TALLY = { text = "Black for the count, and red for the part laid up. Your hand is getting quicker.", label = ADDED }
Land.SPOTS = {
	-- The first good year. "Take up the fifth part of the land" (GEN 41:34).
	{ id = "cifarm1", group = "firstyear", at = { -27, 4 }, object = "Five sacks", action = "Take one of them", gives = "grain", hold = 0.4, reach = 3.2 },
	{ id = "cibin1", group = "firstyear", at = bin(1), object = "The first storeroom", action = "Pour it in through the roof", takes = "grain", hold = 0.5, reach = 3.4, sound = "rustle", says = { text = "The corn goes in from above, and comes out by a small door at the foot.", label = PERIOD } },
	{ id = "citally1", group = "firsttally", at = { -8, -9 }, object = "Your writing board", action = "Write the count", hold = 1, reach = 3, says = TALLY },
	-- The fourth.
	{ id = "cifarm2", group = "fourthyear", at = { -20, 4.4 }, object = "Ten sacks", action = "Take a sack of the fifth part", gives = "grain", hold = 0.4, reach = 3.2 },
	{ id = "cibin2", group = "fourthyear", at = bin(2), object = "The second storeroom", action = "Pour in one sack", takes = "grain", hold = 0.5, reach = 3.4, sound = "rustle" },
	{ id = "cibin2b", group = "fourthyear", at = { Land.BINS[2] + 0.2, -27, LEVEL + ROOF + 0.2 }, object = "The second storeroom", action = "Pour in the other", takes = "grain", after = "cibin2", hold = 0.5, reach = 3.4, sound = "rustle", says = { text = "Two sacks out of ten is the fifth part. You check it twice all the same.", label = ADDED } },
	{ id = "citally2", group = "fourthtally", at = { -8, -9.02 }, object = "Your writing board", action = "Write the count", hold = 1, reach = 3 },
	-- The seventh: past counting (GEN 41:49).
	{ id = "citally3", group = "lasttally", at = { -8, -9.04 }, object = "Your writing board", action = "Go on counting", strokes = 4, hold = 0.7, reach = 3, says = { text = "You have filled the roll, and the back of the roll, and the men are still coming in at the gate.", label = ADDED } },
	{ id = "cistop", group = "laydown", at = { -8, -9.06 }, object = "Your writing board", action = "Lay down the pen", hold = 0.6, reach = 3 },
	-- The famine: the storehouses opened (GEN 41:56).
	{ id = "ciopen1", group = "opening", at = { -35, -21.4 }, object = "Sealed door", action = "Break the seal", hold = 0.8, reach = 3, sound = "shut" },
	{ id = "ciopen2", group = "opening", at = { -28, -21.4 }, object = "Sealed door", action = "Break the seal", hold = 0.8, reach = 3, sound = "shut", after = "ciopen1" },
	{ id = "cigrain", group = "selling", at = { -35, -21.2 }, object = "Corn", action = "Fill a sack", hold = 0.5, gives = "grain", reach = 3, sound = "rustle" },
	{ id = "cigrain2", group = "selling", at = { -28, -21.2 }, object = "Corn", action = "Fill a sack", hold = 0.5, gives = "grain", reach = 3, sound = "rustle" },
	{ id = "cibuy1", group = "selling", at = { -30.6, -12 }, object = "An old man, alone", action = "Give him a sack", takes = "grain", reach = 3, says = { text = "Three measures would last him a month. You make it a full sack, and write it down as it is.", label = ADDED } },
	{ id = "cibuy2", group = "selling", at = { -26.4, -12 }, object = "A mother of eight", action = "Give her a sack", takes = "grain", reach = 3 },
	{ id = "cibuy2b", group = "selling", at = { -26.3, -12 }, object = "A mother of eight", action = "Give her a second", takes = "grain", after = "cibuy2", reach = 3, says = { text = "One sack for a man alone, and two for a house of ten. That is how it is made to last.", label = ADDED } },
	{ id = "ciforeign1", group = "selling2", at = { -30.6, -11.9 }, object = "A man from the south", action = "Give him a sack", takes = "grain", reach = 3 },
	{ id = "ciforeign2", group = "selling2", at = { -26.4, -11.9 }, object = "A trader from over the sand", action = "Give him a sack", takes = "grain", reach = 3 },
	{ id = "cigrain3", group = "selling2", at = { -28, -21.1 }, object = "Corn", action = "Fill a sack", hold = 0.5, gives = "grain", reach = 3, sound = "rustle" },
	-- "Then Joseph commanded to fill their sacks with corn, and to restore every
	-- man's money into his sack, and to give them provision for the way" (GEN 42:25).
	{ id = "cibrocorn", group = "brosacks", at = { -28, -21.3 }, object = "Corn", action = "Take up a load", gives = "grain", hold = 0.5, reach = 3, sound = "rustle" },
	{ id = "cibrofill1", group = "brosacks", at = { -32, -15 }, object = "Their sacks", action = "Fill the first of them", takes = "grain", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "cibrofill2", group = "brosacks", at = { -27, -15 }, object = "Their sacks", action = "Fill the rest", takes = "grain", after = "cibrofill1", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "cibromoney", group = "bromoney", at = { -12.6, -13 }, object = "The money they paid", action = "Take a few of the bundles", gives = "money", hold = 0.4, reach = 3 },
	{ id = "cibroback1", group = "bromoney", at = { -32, -15.02 }, object = "The first sacks", action = "Put each man's money in the mouth", takes = "money", hold = 0.7, reach = 3 },
	{ id = "cibroback2", group = "bromoney", at = { -27, -15.02 }, object = "The other sacks", action = "Put each man's money in the mouth", takes = "money", after = "cibroback1", hold = 0.7, reach = 3, says = { text = "You were told to do it, and not told why. Nobody has said a word to them.", label = ADDED } },
	{ id = "cibrobread", group = "bromoney", at = { -9, -20.4 }, object = "Bread for a journey", action = "Take the baskets", gives = "bread", reach = 3 },
	{ id = "cibroway", group = "bromoney", at = { -22, -12.4 }, object = "Their asses' bags", action = "Pack the provision", takes = "bread", hold = 0.6, reach = 3 },
	-- The noon meal (GEN 43:16-25, 32).
	{ id = "cimealwater", group = "meal", at = { 11.4, 8 }, object = "Water jars", action = "Take one up", gives = "water", reach = 3 },
	{ id = "cimealfeet", group = "meal", at = { 15, 17.6 }, object = "The guests", action = "Pour water for their feet", takes = "water", hold = 0.6, reach = 3.4 },
	{ id = "cimealfodder", group = "meal", at = { 8, 31.6 }, object = "Provender", action = "Take an armful", gives = "fodder", reach = 3, sound = "rustle" },
	{ id = "cimealasses", group = "meal", at = { 4.6, 27.4 }, object = "Their asses", action = "Feed them", takes = "fodder", reach = 4, sound = "rustle" },
	{ id = "citabbread", group = "tables", at = { 23, 24 }, object = "Bread from the ovens", action = "Take a basket", gives = "bread", reach = 3 },
	{ id = "citab1", group = "tables", at = { 40.6, 14 }, object = "Joseph's table", action = "Set it, for him by himself", takes = "bread", reach = 3 },
	{ id = "citab2", group = "tables", at = { 32, 8 }, object = "The long table", action = "Set it, for the brothers", takes = "bread", reach = 3.4 },
	{ id = "citab3", group = "tables", at = { 32, 21 }, object = "The Egyptians' table", action = "Set it, for the Egyptians", takes = "bread", reach = 3.4, says = { text = "Three tables in one room. No Egyptian here would sit down at the second one.", label = ADDED } },
	-- Outside the door (GEN 45:1-2).
	{ id = "cilisten", group = "outside", at = { 16.8, 14 }, object = "The closed door", action = "Stand close to it", hold = 1, reach = 3 },
	-- The wagons (GEN 45:19-23).
	{ id = "ciwagcorn", group = "wagons", at = { 11.4, 30 }, object = "Sacks of corn", action = "Take one up", gives = "grain", reach = 3 },
	{ id = "ciwagbread", group = "wagons", at = { 13.4, 26 }, object = "Bread", action = "Take a basket", gives = "bread", reach = 2.6 },
	{ id = "ciwagmeat", group = "wagons", at = { 13.4, 23 }, object = "Dried meat", action = "Take a basket", gives = "meat", reach = 2.6 },
	{ id = "ciwag1", group = "wagons", at = { 5.4, 22 }, object = "The first wagon", action = "Load the corn", takes = "grain", hold = 0.6, reach = 3.4 },
	{ id = "ciwag2", group = "wagons", at = { 5.4, 29 }, object = "The second wagon", action = "Load the bread", takes = "bread", hold = 0.6, reach = 3.4 },
	{ id = "ciwag3", group = "wagons", at = { 5.4, 29.1 }, object = "The second wagon", action = "Load the meat", takes = "meat", after = "ciwag2", hold = 0.6, reach = 3.4 },
	{ id = "cirobes", group = "raiment", at = { 15, 10.4 }, object = "Changes of raiment", action = "Take an armful", gives = "cloth", reach = 2.8, sound = "rustle" },
	{ id = "cirobe1", group = "raiment", at = { 10, 14 }, object = "Ten of the brothers", action = "Give each man one change", takes = "cloth", hold = 0.8, reach = 4, sound = "rustle" },
	{ id = "cirobe2", group = "raiment", at = { 10.6, 17.6 }, object = "Benjamin", action = "Give him five", takes = "cloth", after = "cirobe1", hold = 0.8, reach = 3, sound = "rustle", sends = { cue = "change", id = "eb11", who = "BenjaminRaiment" }, says = { text = "Five changes, and three hundred pieces of silver. Nobody else looks angry about it.", label = ADDED } },
} :: { any }
-- Seating them by age (GEN 43:33), and the search, "at the eldest, and left at
-- the youngest" (GEN 44:12). The ages follow GEN 29:32-30:20 and 35:18.
for n, name in Land.AGES do
	table.insert(Land.SPOTS, {
		id = "ciseat" .. n, group = "seating", at = Land.waits(n), object = name, action = "Show him to his place", hold = 0.2, reach = 2.2,
		needs = if n > 1 then "ciseat" .. n - 1 else nil,
		early = if n > 1 then { text = "Not yet. Look at your list: somebody older than " .. name .. " is still standing.", label = ADDED } else nil,
		sends = { cue = "go", id = "eb" .. n, path = { { Land.place(n)[1], 10.4 }, { Land.place(n)[1], 8.6 } }, pace = 2 },
	})
	local at = Land.sack(n)
	table.insert(Land.SPOTS, {
		id = "cisack" .. n, group = "search", at = { at[1] - 0.3, at[2] }, object = name .. "'s sack", action = "Open it", hold = 0.4, reach = 2.4, sound = "rustle",
		needs = if n > 1 then "cisack" .. n - 1 else nil,
		early = if n > 1 then { text = "The steward shakes his head. The eldest first, and then by age.", label = ADDED } else nil,
		says = if n == 1 then { text = "Corn, down to the bottom, and nothing else.", label = ADDED } elseif n == 10 then { text = "Corn. That is ten. They have begun to breathe again.", label = ADDED } else nil,
	})
end

local function heap(kit: any, x: number, z: number, size: number)
	kit.ball({ size * 2, size * 1.1, size * 2 }, { x, 0, z }, "barley")
	kit.ball({ size * 1.4, size * 1.3, size * 1.4 }, { x, 0.1 * size, z }, "barley")
	kit.ball({ size * 0.9, size * 0.7, size * 0.9 }, { x + size * 0.6, 0, z + size * 0.4 }, "straw")
end
local function sacks(kit: any, x: number, z: number, count: number, wide: number)
	for k = 0, count - 1 do
		Camp.sack(kit, x + k % wide * 0.72, z + k // wide * 0.6, if k % 2 == 0 then "woolTan" else "cloth")
	end
end
Land.SETS = {
	-- The farmers' sacks outside the gate: five, then ten, then past counting.
	sacks5 = { at = { -27, 5 }, draw = function(kit: any)
		sacks(kit, -1.4, 0, 5, 5)
	end },
	sacks10 = { at = { -20, 5.4 }, draw = function(kit: any)
		sacks(kit, -1.4, 0, 10, 5)
	end },
	plenty = { at = { -24, 2 }, draw = function(kit: any) -- "as the sand of the sea, very much" (GEN 41:49)
		for k = 0, 8 do
			heap(kit, -10 + k * 2.9 + (if k > 3 then 3 else 0), 8 + 3 * kit.uneven(k), 1.8 + 0.7 * math.abs(kit.uneven(k * 3)))
		end
		sacks(kit, -13, 5, 16, 8)
		sacks(kit, 6, 4, 16, 8)
	end },
	yardplenty = { at = { -20, -12 }, draw = function(kit: any)
		for k = 0, 8 do -- against the wall, on both sides of the gate
			heap(kit, -16.4 + k * 2.2 + (if k > 5 then 9.6 else 0), 8.6 + 0.8 * kit.uneven(k), 1.5 + 0.6 * math.abs(kit.uneven(k * 5)))
		end
		sacks(kit, -15, 3, 12, 6)
	end },
	brothersacks = { at = { -30, -15 }, draw = function(kit: any)
		for k = 0, 9 do
			local x = -4 + k * 0.95
			kit.ball({ 0.62, 0.3, 0.6 }, { x, 0.15, 0.1 * (k % 2) }, if k % 2 == 0 then "woolTan" else "wool") -- empty yet
		end
	end },
	brotherfull = { at = { -30, -15 }, draw = function(kit: any)
		for k = 0, 9 do
			Camp.sack(kit, -4 + k * 0.95, 0.1 * (k % 2), if k % 2 == 0 then "woolTan" else "wool")
		end
	end },
	money = { at = { -12.6, -13.4 }, draw = function(kit: any)
		kit.add("Block", { 1.2, 0.7, 0.7 }, { 0, 0.35, 0 }, "timber", { collide = true })
		for k = 0, 9 do
			kit.ball({ 0.18, 0.16, 0.16 }, { -0.45 + k % 5 * 0.22, 0.78, -0.14 + k // 5 * 0.26 }, "leather")
		end
	end },
	queue = { at = { -20, 0 }, draw = function(kit: any) -- empty baskets and jars set down by those who wait
		for k = 0, 11 do
			Houses.pot(kit, -3 + 0.6 * kit.uneven(k), 0 + k * 1.2, 0, "lurk", 0.7)
		end
	end },
	tableown = { at = Land.TABLES.own, draw = function(kit: any)
		kit.add("Block", { 1.1, 0.1, 2.2 }, { 0, 0.82, 0 }, "timber", { collide = true })
		kit.add("Block", { 0.5, 0.8, 0.5 }, { 0, 0.4, 0 }, "gold")
	end },
	food = { at = { 32, 14 }, draw = function(kit: any)
		for _, at in { { 10, 0, 2 }, { -5, -7, 11 }, { -5, 8, 8 } } do
			for k = 0, at[3] - 1 do
				local x = if at[3] == 2 then at[1] else at[1] + k * (if at[3] == 11 then 1.4 else 1.3)
				local z = if at[3] == 2 then k * 1.2 - 0.6 else at[2]
				kit.ball({ 0.34, 0.15, 0.3 }, { x, 0.96, z }, "barley")
				kit.ball({ 0.2, 0.16, 0.2 }, { x + 0.3, 0.96, z + 0.18 }, if k % 2 == 0 then "pomegranateFruit" else "figFruit")
				kit.add("Cylinder", { 0.12, 0.2, 0.12 }, { x - 0.25, 1, z + 0.2 }, "turquoise")
			end
		end
	end },
	five = { at = { 41, 7 }, draw = function(kit: any) -- "five times so much" (GEN 43:34)
		for k = 0, 14 do
			kit.ball({ 0.3, 0.16, 0.28 }, { -0.7 + k % 5 * 0.36, 0.98 + k // 5 * 0.13, -0.1 + 0.1 * (k % 2) }, ({ "barley", "brick", "pomegranateFruit" })[k % 3 + 1])
		end
	end },
	doorshut = { at = Land.DOOR, draw = function(kit: any)
		for _, side in { -1, 1 } do
			kit.add("Block", { 0.16, 2.9, 1.6 }, { 0, 1.45, side * 0.8 }, "timber", { collide = true })
			for k = 0, 2 do
				kit.add("Block", { 0.2, 0.12, 1.5 }, { -0.03, 0.5 + k * 0.95, side * 0.8 }, "timberDark")
			end
		end
		kit.ball({ 0.14, 0.14, 0.14 }, { -0.14, 1.4, 0.2 }, "gold")
	end },
	-- The sacks let down on the road, "every man his sack" (GEN 44:11).
	roadsacks = { at = { 6.2, -50 }, draw = function(kit: any)
		for n = 1, 11 do
			Camp.sack(kit, 0, Land.sack(n)[2] + 50, if n % 2 == 0 then "woolTan" else "cloth")
		end
	end },
	cup = { at = { Land.sack(11)[1] - 0.5, Land.sack(11)[2] }, draw = function(kit: any) -- "the silver cup" (GEN 44:2, 12)
		kit.turned({ { 0.62, 0.11 }, { 0.66, 0.04 }, { 0.76, 0.04 }, { 0.82, 0.1 }, { 1, 0.15 } }, "silver", 0.03)
		for k = 0, 4 do
			kit.ball({ 0.1, 0.06, 0.1 }, { 0.16 * math.cos(k * 1.26), 0.6, 0.16 * math.sin(k * 1.26) }, "barley")
		end
	end },
	cupgoing = { at = { 12, 21 }, draw = function(kit: any) -- by lamplight, the sacks before dawn (GEN 44:1-2)
		for k = 0, 10 do
			Camp.sack(kit, -5 + k * 0.8, 0.2 * (k % 2), if k % 2 == 0 then "woolTan" else "cloth")
		end
		kit.turned({ { 0.62, 0.11 }, { 0.66, 0.04 }, { 0.76, 0.04 }, { 0.82, 0.1 }, { 1, 0.15 } }, "silver", 0.03)
		kit.add("Cylinder", { 0.3, 0.14, 0.3 }, { 4, 0.7, 1 }, "brick")
		kit.ball({ 0.12, 0.2, 0.12 }, { 4, 0.86, 1 }, "flameLight")
	end },
	travelfood = { at = { 13.4, 26 }, draw = function(kit: any)
		for k = 0, 2 do
			kit.add("Cylinder", { 0.7, 0.3, 0.7 }, { 0.2, 0.15, -0.8 + k * 0.8 }, "straw")
			kit.add("Cylinder", { 0.7, 0.3, 0.7 }, { 0.2, 0.15, -3.8 + k * 0.8 }, "straw")
			for j = 0, 3 do
				kit.ball({ 0.24, 0.14, 0.24 }, { 0.2 + 0.16 * math.cos(j * 1.57), 0.34, -0.8 + k * 0.8 + 0.16 * math.sin(j * 1.57) }, "barley")
				kit.ball({ 0.2, 0.12, 0.16 }, { 0.2 + 0.16 * math.cos(j * 1.57), 0.34, -3.8 + k * 0.8 + 0.16 * math.sin(j * 1.57) }, "fox")
			end
		end
		sacks(kit, -3, 4.4, 10, 5)
	end },
	robes = { at = { 15.4, 10 }, draw = function(kit: any)
		kit.add("Block", { 1.4, 0.6, 1 }, { 0, 0.3, 0 }, "timber", { collide = true })
		for k = 0, 9 do
			kit.add("Block", { 0.6, 0.09, 0.8 }, { -0.34 + k // 5 * 0.68, 0.66 + k % 5 * 0.09, 0 }, ({ "linen", "turquoise", "red", "yellow", "indigo" })[k % 5 + 1])
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	local function marked(name: string, draw: () -> ())
		local first = #kit.specs + 1
		draw()
		for i = first, #kit.specs do
			kit.specs[i].name = name
		end
	end

	-- The granary yard: one gate to the south, four storerooms along the north.
	start("Granary", 0, 0)
	Nile.wall(kit, -39, -32, -5, -32, 4.6, 0.7, "lime", true)
	Nile.wall(kit, -39, -32, -39, 0, 4.2, 0.7, "lime", true)
	Nile.wall(kit, -5, -32, -5, 0, 4.2, 0.7, "lime", true)
	Nile.wall(kit, -39, 0, -24, 0, 3.4, 0.7, "lime", true)
	Nile.wall(kit, -18, 0, -5, 0, 3.4, 0.7, "lime", true)
	for _, x in { -24, -18 } do
		kit.add("Block", { 1.6, 4.6, 1.6 }, { x, 2.3, 0 }, "lime", { collide = true })
		kit.add("Block", { 1.9, 0.3, 1.9 }, { x, 4.7, 0 }, "turquoise")
	end
	kit.add("Block", { 33.4, 0.3, 9.4 }, { -22, ROOF, -27 }, "limeShade", { collide = true }) -- the roof
	kit.add("Block", { 29.2, 0.5, 0.3 }, { -24.1, ROOF + 0.35, -22.4 }, "lime", { collide = true })
	for k = 0, 4 do
		kit.add("Block", { 0.6, ROOF, 9 }, { -38.5 + k * 7, ROOF / 2, -27 }, "lime", { collide = true })
	end
	for n, x in Land.BINS do
		kit.add("Block", { 6.6, ROOF, 0.5 }, { x, ROOF / 2, -22.6 }, "lime", { collide = true })
		kit.add("Block", { 1.5, 1.5, 0.16 }, { x, 0.75, -22.3 }, "lurk")
		if n <= 2 then
			marked("Before_ciopen" .. n, function()
				kit.add("Block", { 1.4, 1.4, 0.16 }, { x, 0.72, -22.2 }, "timber")
				kit.ball({ 0.3, 0.3, 0.12 }, { x, 0.8, -22.1 }, "red")
			end)
			marked("After_ciopen" .. n, function()
				heap(kit, x, -21.9, 0.8)
			end)
		else
			kit.add("Block", { 1.4, 1.4, 0.16 }, { x, 0.72, -22.2 }, "timber")
			kit.ball({ 0.3, 0.3, 0.12 }, { x, 0.8, -22.1 }, "red")
		end
		kit.add("Block", { 1.9, 0.24, 0.2 }, { x, 1.62, -22.24 }, if n % 2 == 0 then "turquoise" else "red")
		-- The hatch in the roof, and what shows in it when it has been filled.
		kit.add("Cylinder", { 1.7, 0.3, 1.7 }, { x, ROOF + 0.24, -28 }, "brick")
		kit.add("Cylinder", { 1.3, 0.04, 1.3 }, { x, ROOF + 0.4, -28 }, "lurk")
		if n <= 2 then
			marked("After_cibin" .. n, function()
				kit.ball({ 1.2, 0.5, 1.2 }, { x, ROOF + 0.36, -28 }, "barley")
			end)
		end
	end
	Nile.stair(kit, -7.6, -14.6, 2.6, ROOF + 0.15) -- up to the roof at its east end
	kit.add("Block", { 3, 0.3, 2.4 }, { -7.6, ROOF, -21.6 }, "limeShade", { collide = true })
	start("Desk", -8, -8.4)
	Nile.desk(kit, 0, 0)
	start("YardSeat", Land.SEAT[1], Land.SEAT[2] + 2)
	start("JosephsSeat", -18, -18.4)
	kit.add("Block", { 4, 0.3, 3.4 }, { 0, 0.1, 0 }, "stone", { collide = true })
	for _, x in { -1.8, 1.8 } do
		for _, z in { -1.5, 1.5 } do
			kit.rod({ x, 0.2, z }, { x, 3, z }, 0.07, "red", true)
		end
	end
	kit.add("Block", { 4.4, 0.12, 3.8 }, { 0, 3.05, 0 }, "linen")
	kit.add("Block", { 4.5, 0.3, 0.08 }, { 0, 2.9, 1.9 }, "turquoise")
	kit.add("Block", { 1, 0.14, 1 }, { 0, 0.75, -0.6 }, "timber", { collide = true })
	kit.add("Block", { 1, 1.2, 0.14 }, { 0, 1.2, -1.1 }, "timber")
	kit.add("Block", { 0.9, 0.5, 0.9 }, { 0, 0.5, -0.6 }, "timberDark")
	start("Bread", -8.4, -20.8)
	kit.add("Block", { 2, 0.1, 0.8 }, { -0.4, 0.8, -0.2 }, "timber", { collide = true })
	for k = 0, 5 do
		kit.ball({ 0.36, 0.16, 0.36 }, { -1.2 + k * 0.34, 0.92, -0.2 }, "barley")
	end
	for k = 0, 3 do
		kit.rod({ -5.9, 0.3, -5 + k * 1.2 }, { -5.9, 1.5, -5 + k * 1.2 }, 0.05, "timber", true) -- measures hung on pegs
		Houses.pot(kit, 1.4, 13 + k * 1.1, 0, "barley", 0.9)
	end

	-- Joseph's house.
	start("House", 0, 0)
	local H, hx0, hx1, hz0, hz1 = 5.2, 18, 48, 0, 28
	Nile.wall(kit, hx0, hz0, hx0, 12.2, H, 0.6, "lime", true)
	Nile.wall(kit, hx0, 15.8, hx0, hz1, H, 0.6, "lime", true)
	Nile.wall(kit, hx0, hz0, hx1, hz0, H, 0.6, "lime", true)
	Nile.wall(kit, hx0, hz1, hx1, hz1, H, 0.6, "lime", true)
	Nile.wall(kit, hx1, hz0, hx1, hz1, H, 0.6, "lime", true)
	Nile.wall(kit, 44.4, hz0, 44.4, 12.4, H, 0.4, "plaster", true)
	Nile.wall(kit, 44.4, 15.6, 44.4, hz1, H, 0.4, "plaster", true) -- "he entered into his chamber" (GEN 43:30)
	Nile.door(kit, hx0, 14, 3.4, 3, H, "z")
	Nile.door(kit, 44.4, 14, 3, 2.9, H, "z")
	kit.add("Block", { 30, 0.14, 28 }, { 33, 0.06, 14 }, "stone", { collide = true })
	kit.add("Block", { 3.4, 0.25, 28 }, { 46.2, H + 0.1, 14 }, "limeShade", { collide = true })
	for _, z in { 2.6, 25.4 } do
		kit.add("Block", { 26, 0.25, 5 }, { 31.2, H + 0.1, z }, "limeShade", { collide = true })
	end
	for k = 0, 3 do
		for _, z in { 10.6, 18.4 } do
			Nile.column(kit, 22.6 + k * 6.2, z, H, 1.2, if k % 2 == 0 then "red" else "doorBlue")
		end
	end
	Nile.painted(kit, 21, 0.4, 7, 3.4)
	Nile.painted(kit, 21, 27.6, 7, 3.4)
	kit.add("Block", { 12, 0.04, 3 }, { 29, 0.15, 14.4 }, "red")
	kit.add("Block", { 11.4, 0.04, 2.2 }, { 29, 0.17, 14.4 }, "yellow")
	-- The long table of the brothers, and the Egyptians' table.
	for _, at in { { 32.4, 7, 17.6 }, { 32, 22, 12 } } do
		kit.add("Block", { at[3], 0.1, 0.9 }, { at[1], 0.82, at[2] }, "timber", { collide = true })
		for k = 0, 4 do
			kit.add("Block", { 0.14, 0.8, 0.7 }, { at[1] - at[3] / 2 + 0.6 + k * (at[3] - 1.2) / 4, 0.4, at[2] }, "timberDark")
		end
	end
	for k = 0, 7 do
		kit.add("Block", { 0.7, 0.42, 0.6 }, { 27.4 + k * 1.3, 0.35, 23.2 }, "timber")
	end
	start("OwnSeat", 43.2, 14)
	Nile.seat(kit, 0, 0, true)
	start("Oven", 21.4, 24.6)
	kit.add("Block", { 2.6, 0.1, 1 }, { 1.2, 0.8, 0.6 }, "timber", { collide = true })
	for k = 0, 6 do
		kit.ball({ 0.36, 0.16, 0.34 }, { 0.2 + k * 0.34, 0.92, 0.6 }, if k % 2 == 0 then "barley" else "brick")
	end
	for _, at in { { 20, 2.4 }, { 20, 26 }, { 43, 2.4 }, { 43, 25.6 } } do
		start("HouseVase", at[1], at[2], LEVEL + 0.12)
		Houses.pot(kit, 0, 0, 0, "water", 1.5)
		for k = 0, 3 do
			kit.rod({ 0, 1.1, 0 }, { 0.3 * math.cos(k * 1.57), 1.9, 0.3 * math.sin(k * 1.57) }, 0.03, "leafDark", true)
			kit.ball({ 0.24, 0.32, 0.24 }, { 0.3 * math.cos(k * 1.57), 2, 0.3 * math.sin(k * 1.57) }, if k % 2 == 0 then "white" else "bluePale")
		end
	end
	start("Porch", 15.6, 14)
	kit.add("Block", { 5, 0.25, 12 }, { 0, 4.4, 0 }, "limeShade")
	for _, z in { -5, -2.2, 2.2, 5 } do
		Nile.column(kit, -1.6, z, 4.3)
	end
	for k = 0, 3 do
		Houses.pot(kit, -4.6, -8 + k * 1.2, 0, "water", 1.2)
	end
	-- The forecourt: a wall toward the road, and a rail for asses.
	start("Forecourt", 0, 0)
	Nile.wall(kit, 8, -2, 18, -2, 2.6, 0.5)
	Nile.wall(kit, 8, -2, 8, 9, 2.6, 0.5)
	Nile.wall(kit, 8, 36, 48, 36, 2.6, 0.5)
	kit.rod({ 3, 0.9, 25 }, { 3, 0.9, 33 }, 0.06, "timber", true)
	for k = 0, 2 do
		kit.rod({ 3, 0, 25 + k * 4 }, { 3, 1.1, 25 + k * 4 }, 0.08, "timber", true)
	end
	start("Fodder", 8.6, 32.6)
	kit.ball({ 2.6, 1.6, 2 }, { 0, 0.4, 0 }, "grassLight")
	kit.ball({ 1.6, 1.4, 1.4 }, { 0.8, 0.4, 0.5 }, "straw")
	marked("After_cimealasses", function()
		kit.ball({ 1.6, 0.4, 0.8 }, { -5, 0.12, -5.6 }, "grassLight")
	end)

	-- The road north, the fields beside it, and the rest of the city.
	start("Road", 2, 0)
	for k = 0, 26 do
		kit.add("Block", { 4.4 + 0.4 * kit.uneven(k), 0.05, 2.6 }, { 0.2 * kit.uneven(k * 3), 0.02, 34 - k * 3.7 }, if k % 2 == 0 then "limeShade" else "stone")
	end
	for i, z in { -22, -30, -38, -46, -58 } do
		start("RoadPalms" .. i % 2, if i % 2 == 0 then -3.4 else 13, z)
		EdenPlants.draw.palm(kit, 1.15 + 0.15 * kit.uneven(i), i)
	end
	for k = 0, 5 do
		start("Town" .. k % 3, 20 + k * 9, -14 - 4 * (k % 2))
		Nile.house(kit, 0, 0, 7.6, 7, 3.6 + 1.2 * (k * 7 % 3), k)
		start("TownSouth" .. k % 3, -34 + k * 10, 24 + 5 * (k % 2))
		if k < 3 then
			Nile.house(kit, 0, 0, 8, 7, 3.6 + 1.2 * (k * 5 % 3), k + 1)
		end
		start("TownFar" .. k % 3, -40 + k * 18, 48 + 2 * (k % 2))
		Nile.house(kit, 0, 0, 9, 8, 4.4 + 1.3 * (k * 5 % 3), k + 2)
		start("TownEast" .. k % 3, 57, -24 + k * 12)
		Nile.house(kit, 0, 0, 8, 8, 4 + 1.2 * (k % 3), k)
	end
	for row = 0, 11 do
		local z = -66 + row * 11
		for k = 0, 8 do
			for side = -1, 1 do
				local x, dz = -46 - k * 1.8, z + side * 2.6
				if x > shore(dz) + 3 then
					start("Barley" .. row % 4, x, dz)
					kit.add("Block", { 1.8, 0.9, 0.5 }, { 0, 0.42, 0 }, if row % 2 == 0 then "straw" else "barleyGreen")
					kit.ball({ 1.9, 0.36, 0.7 }, { 0, 0.96, 0 }, if row % 2 == 0 then "barley" else "barleyGreen")
				end
			end
		end
	end
	for k = 0, 9 do
		for side = 0, 3 do
			start("RoadField" .. side, 18 + k * 2.6, -40 - side * 6.4)
			kit.add("Block", { 2.6, 0.8, 0.8 }, { 0, 0.4, 0 }, "straw")
			kit.ball({ 2.7, 0.36, 1 }, { 0, 0.86, 0 }, "barley")
		end
	end
	for i = 0, 26 do
		local z = -66 + i * 5.2
		start(EdenPlants.SOFT, shore(z) + 1, z, 0)
		for k = 0, 4 do
			local x = k * 0.24 - 0.5
			kit.rod({ x, -0.4, 0 }, { x * 1.4, 2 + 0.3 * kit.uneven(i + k), 0 }, 0.03, "reed", true)
			kit.ball({ 0.42, 0.26, 0.42 }, { x * 1.4, 2.1 + 0.3 * kit.uneven(i + k), 0 }, "grassLight")
		end
	end
	kit.start("FarBank", ox, oz, false, 0)
	kit.add("Block", { 130, 1, 420 }, { -165, 0, 0 }, "barleyGreen")
	for i = 0, 10 do
		kit.ball({ 8, 5, 10 }, { -104 - 6 * (i % 2), 2, -140 + i * 28 }, if i % 2 == 0 then "leafDark" else "palmLeaf")
	end
	for i = 0, 4 do
		kit.add("Block", { 46, 26 + 4 * kit.uneven(i), 72 }, { 128 + 6 * kit.uneven(i * 2), 8, -140 + i * 70 }, if i % 2 == 0 then "clod" else "ground")
	end

	start("Return", 6, 18)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -66, 0, 1, 184 }, { 66, 0, 1, 184 }, { 0, 66, 184, 1 }, { 0, -66, 184, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
