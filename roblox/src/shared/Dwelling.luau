--!strict
-- The camp before the mount as it was when the tabernacle was made (EXO 33-40) and
-- on the day of atonement (LEV 16). The tabernacle and its court have the measures
-- of EXO 26-27, with a cubit of 0.45 metres (Historical context). Flat curtains
-- over the top are one way to understand the tent. Nothing is drawn inside it.
-- Pure, in metres; +X is east, +Z south; the door is toward the east (27:13-16).

local Camp = require("./Camp")
local Midian = require("./Midian")
local Shapes = require("./Shapes")
local Sinai = require("./Sinai")

local Land = {}

Land.NAME = "Dwelling"
Land.ORIGIN = { 600, 6100 }
Land.GROUND = 100
Land.BLOCKS = 16
local LEVEL = 1.8
local C = 0.45 -- a cubit
Land.CUBIT = C
Land.HOME = { 30, 34 }
Land.MEETING = { 34, 74 }
Land.MOUNT = { 0, -150 }
Land.TENT = { west = -18, east = -18 + 30 * C, half = 5 * C, high = 10 * C } -- thirty cubits by ten, and ten high
local T = Land.TENT
local MID = (T.west + T.east) / 2
Land.MID = MID
local EX, EZ = 50 * C, 25 * C -- half the court: a hundred cubits by fifty (EXO 27:18)
Land.COURT = { { -EX, -EZ }, { EX, -EZ }, { EX, EZ }, { -EX, EZ } }

Land.PLACES = {
	dwelhome = { at = { 30, 41.6 }, face = { 34, 74 } },
	dwelnorth = { at = { 0, -36 }, face = { 0, -80 } },
	dwelspeak = { at = { 14, 34 }, face = { 10, 27 } },
	dwelgive = { at = { 30, 40 }, face = { 30, 34 } },
	dwelshop = { at = { -10, 27 }, face = { -12, 20 } },
	dwelbuild = { at = { -4, 8.6 }, face = { -12, 0 } },
	dwelgate = { at = { 29.4, 2.2 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local dunes = 0.6 * math.sin(x * 0.07 + 1) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.2 + z * 0.14)
	return LEVEL + (dunes + 0.5) * smooth((math.abs(x) - 60) / 16) + 9 * smooth((-z - 48) / 34)
end
function Land.kind(_: number, z: number, _: number): string
	return if z < -54 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local HEAP = { 16, 24 }
Land.HEAP = HEAP
Land.SPOTS = {
	{ id = "dwelornament", group = "stripping", at = { 29, 37.2 }, object = "Your family's earrings and bracelets", action = "Take them off, and put them away", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "dwelbow", group = "bowing", at = { 30, 41.4 }, object = "Everyone is bowing, each at their own tent door", action = "Bow with them", hold = 0.8, reach = 6, sound = "rustle" },
	-- A willing heart: one of these, whichever the player likes (EXO 35:21-23).
	{ id = "dwelgold", group = "willing", at = { 27.4, 37.6 }, object = "Gold bracelets, the best thing your family owns", action = "Choose the gold", gives = "bracelets", reach = 2, sound = "rustle" },
	{ id = "dwelblue", group = "willing", at = { 29.2, 37.6 }, object = "Blue, purple and scarlet cloth, spun at home", action = "Choose the cloth", gives = "cloth", reach = 2, sound = "rustle" },
	{ id = "dwelred", group = "willing", at = { 31, 37.6 }, object = "Rams' skins, dyed red", action = "Choose the skins", gives = "ramskin", reach = 2, sound = "rustle" },
	{ id = "dwelwood", group = "willing", at = { 32.8, 37.6 }, object = "Good shittim wood, kept dry", action = "Choose the wood", gives = "beam", reach = 2, sound = "rustle" },
	{ id = "dwelgive", group = "willing", at = { HEAP[1] + 1.4, HEAP[2] + 2.6 }, object = "The gifts of the people", action = "Lay yours with the others", hold = 0.6, takes = "any", reach = 3.4, sound = "rustle" },
	{ id = "dwelheapwood", group = "hauling", at = { 13.6, 26 }, object = "Wood, from many tents", action = "Take up a beam", gives = "beam", reach = 2, sound = "tap" },
	{ id = "dwelheapcloth", group = "hauling", at = { 15.8, 26.6 }, object = "Cloth, from many tents", action = "Take up a bundle", gives = "cloth", reach = 2, sound = "rustle" },
	{ id = "dwelheapskin", group = "hauling", at = { 18, 26 }, object = "Skins, from many tents", action = "Take up the skins", gives = "ramskin", reach = 2, sound = "rustle" },
	{ id = "dwelhaulwood", group = "hauling", at = { -18, 30.4 }, object = "The carpenters' bench", action = "Set the beam down", hold = 0.4, takes = "beam", reach = 3, sound = "tap" },
	{ id = "dwelhaulcloth", group = "hauling", at = { -8, 28.4 }, object = "The weavers' bench", action = "Set the cloth down", hold = 0.4, takes = "cloth", reach = 3, sound = "rustle" },
	{ id = "dwelhaulskin", group = "hauling", at = { 3, 28.4 }, object = "The skin workers' bench", action = "Set the skins down", hold = 0.4, takes = "ramskin", reach = 3, sound = "rustle" },
	-- The workshop: count the bands, for each band is one cubit.
	{ id = "dwelboardnine", group = "boards", at = { -18, 20 }, object = "A board, with a band at every cubit", action = "Choose this board", hold = 0.6, reach = 2.2, sound = "tap", says = line("Nine bands. It is a cubit too short, and it is sent back.") },
	{ id = "dwelboardten", group = "boards", at = { -18, 23 }, object = "A board, with a band at every cubit", action = "Choose this board", hold = 0.6, reach = 2.2, sound = "tap", says = line("Ten bands. This is the one.") },
	{ id = "dwelboardeleven", group = "boards", at = { -18, 26 }, object = "A board, with a band at every cubit", action = "Choose this board", hold = 0.6, reach = 2.2, sound = "tap", says = line("Eleven bands. It is a cubit too long, and it is sent back.") },
	{ id = "dwelplane", group = "boards", after = "dwelboardten", at = { -20, 30.4 }, object = "The board, rough along one edge", action = "Smooth it", hold = 0.4, strokes = 4, reach = 3, sound = "tap" },
	{ id = "dwelsockone", group = "boards", after = "dwelplane", at = { -23, 28 }, object = "A silver socket", action = "Fit it under the board", hold = 0.6, reach = 2, sound = "hammer" },
	{ id = "dwelsocktwo", group = "boards", after = "dwelsockone", at = { -23, 25.6 }, object = "Another silver socket", action = "Fit it under the board", hold = 0.6, reach = 2, sound = "hammer" },
	{ id = "dwellinenthree", group = "curtains", at = { -11.6, 21.4 }, object = "Fine linen, with a band at every cubit across", action = "Choose this curtain", hold = 0.6, reach = 2, sound = "rustle", says = line("Three bands. Too narrow. It is sent back.") },
	{ id = "dwellinenfive", group = "curtains", at = { -8.4, 21.4 }, object = "Fine linen, with a band at every cubit across", action = "Choose this curtain", hold = 0.6, reach = 2, sound = "rustle", says = line("Five bands. Too broad. It is sent back.") },
	{ id = "dwellinenfour", group = "curtains", at = { -5.2, 21.4 }, object = "Fine linen, with a band at every cubit across", action = "Choose this curtain", hold = 0.6, reach = 2, sound = "rustle", says = line("Four bands. This is the one.") },
	{ id = "dwelloops", group = "curtains", after = "dwellinenfour", at = { -8, 28.4 }, object = "The edge of the curtain", action = "Sew on a blue loop", hold = 0.4, strokes = 4, reach = 3, sound = "rustle" },
	{ id = "dwelpostfour", group = "posts", at = { 1, 21.4 }, object = "A pillar for the court, with a band at every cubit", action = "Choose this pillar", hold = 0.6, reach = 1.8, sound = "tap", says = line("Four bands. Too short. It is sent back.") },
	{ id = "dwelpostsix", group = "posts", at = { 3.4, 21.4 }, object = "A pillar for the court, with a band at every cubit", action = "Choose this pillar", hold = 0.6, reach = 1.8, sound = "tap", says = line("Six bands. Too tall. It is sent back.") },
	{ id = "dwelpostfive", group = "posts", at = { 5.8, 21.4 }, object = "A pillar for the court, with a band at every cubit", action = "Choose this pillar", hold = 0.6, reach = 1.8, sound = "tap", says = line("Five bands. This is the one.") },
	{ id = "dwelpins", group = "posts", after = "dwelpostfive", at = { 3, 28.4 }, object = "A brass pin for the court", action = "Beat it to a point", hold = 0.4, strokes = 4, reach = 3, sound = "hammer" },
	-- "And they brought the tabernacle unto Moses" (EXO 39:33).
	{ id = "dwelpileboard", group = "bringing", at = { -20, 30.4 }, object = "Finished boards", action = "Take one up", gives = "beam", reach = 3, sound = "tap" },
	{ id = "dwelpilecurtain", group = "bringing", at = { -8, 28.4 }, object = "Finished curtains", action = "Take them up", gives = "cloth", reach = 2.4, sound = "rustle" },
	{ id = "dwelpileskin", group = "bringing", at = { 1.4, 28.4 }, object = "Finished coverings", action = "Take them up", gives = "ramskin", reach = 1.8, sound = "rustle" },
	{ id = "dwelpilepin", group = "bringing", at = { 4.6, 28.4 }, object = "Finished pins", action = "Take them up", gives = "peg", reach = 1.8, sound = "tap" },
	-- Raising it: sockets and boards first, then bars, then the coverings, then the court.
	{ id = "dwelsouth", group = "rearing", at = { MID, 3.4 }, object = "The sockets and boards of the south side", action = "Raise them, all of you together", hold = 0.6, strokes = 3, reach = 4.4, sound = "groan" },
	{ id = "dwelwest", group = "rearing", after = "dwelsouth", at = { T.west - 1.4, 0 }, object = "The sockets and boards of the west end", action = "Raise them, all of you together", hold = 0.6, strokes = 2, reach = 3.6, sound = "groan" },
	{ id = "dwelnorthside", group = "rearing", after = "dwelwest", at = { MID, -3.4 }, object = "The sockets and boards of the north side", action = "Raise them, all of you together", hold = 0.6, strokes = 3, reach = 4.4, sound = "groan" },
	{ id = "dwelbars", group = "rearing", after = "dwelnorthside", at = { T.west + 2, -3.4 }, object = "The bars, to hold the boards together", action = "Slide them through the rings", hold = 0.6, strokes = 2, reach = 4, sound = "tap" },
	{ id = "dwelhair", group = "covering", at = { MID, 3.6 }, object = "The curtains of goats' hair", action = "Draw them over", hold = 0.8, strokes = 2, reach = 4.4, sound = "rustle" },
	{ id = "dwelram", group = "covering", after = "dwelhair", at = { MID + 3, 3.6 }, object = "The second covering, of red skins", action = "Draw it over", hold = 0.8, strokes = 2, reach = 4.4, sound = "rustle" },
	{ id = "dwelbadger", group = "covering", after = "dwelram", at = { MID - 3, 3.6 }, object = "The covering of badgers' skins", action = "Draw it over, above the rest", hold = 0.8, strokes = 2, reach = 4.4, sound = "rustle" },
	{ id = "dwelcourtsouth", group = "courting", at = { 0, EZ - 1.2 }, object = "Twenty pillars, and the hangings of the south side", action = "Set them up", hold = 0.6, strokes = 2, reach = 3.6, sound = "dig" },
	{ id = "dwelcourtwest", group = "courting", at = { -EX + 1.4, 3 }, object = "Ten pillars, and the hangings of the west side", action = "Set them up", hold = 0.6, strokes = 2, reach = 3.2, sound = "dig" },
	{ id = "dwelcourtnorth", group = "courting", at = { 0, -EZ + 1.2 }, object = "Twenty pillars, and the hangings of the north side", action = "Set them up", hold = 0.6, strokes = 2, reach = 3.6, sound = "dig" },
	{ id = "dwelcourteast", group = "courting", at = { EX - 1.2, 7.4 }, object = "The pillars and hangings on each side of the gate", action = "Set them up", hold = 0.6, strokes = 2, reach = 3.4, sound = "dig" },
} :: { any }
Land.MATS = { { -4.5, 14 }, { -1.5, 14 }, { 1.5, 14 }, { 4.5, 14 } }
for i, it in { { "board", "beam", "The boards" }, { "curtain", "cloth", "The curtains" }, { "skin", "ramskin", "The coverings" }, { "pin", "peg", "The pins" } } do
	table.insert(Land.SPOTS, { id = "dwelshow" .. it[1], group = "bringing", at = { Land.MATS[i][1], 15 }, object = it[3] .. ", on the list of what was commanded", action = "Lay it before Moses", hold = 0.5, takes = it[2], reach = 1.9, sound = "rustle" })
end

-- A measured length: one band for each cubit, light and dark by turns.
local function banded(kit: any, n: number, at: { number }, way: number, thick: number, wide: number, a: string, b: string)
	for k = 0, n - 1 do
		local size, off = { thick, thick, wide }, (k - (n - 1) / 2) * C
		size[way] = C
		local to = { at[1], at[2], at[3] }
		to[way] += off
		kit.add("Block", size, to, if k % 2 == 0 then a else b)
	end
end
local function bench(kit: any, x: number, z: number, long: number)
	kit.add("Block", { long, 0.1, 1 }, { x, 0.8, z }, "timber", { collide = true })
	for _, side in { -1, 1 } do
		kit.rod({ x + side * (long / 2 - 0.2), 0, z - 0.3 }, { x + side * (long / 2 - 0.2), 0.8, z - 0.3 }, 0.05, "wood", true)
		kit.rod({ x + side * (long / 2 - 0.2), 0, z + 0.3 }, { x + side * (long / 2 - 0.2), 0.8, z + 0.3 }, 0.05, "wood", true)
	end
end
local function awning(kit: any, x: number, z: number, wide: number, color: string)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			kit.rod({ x + sx * wide / 2, 0, z + sz * 1.6 }, { x + sx * wide / 2, 2.6, z + sz * 1.6 }, 0.05, "wood", true)
		end
	end
	kit.add("Block", { wide + 0.5, 0.06, 3.7 }, { x, 2.62, z }, color)
	kit.add("Block", { wide + 0.5, 0.4, 0.05 }, { x, 2.42, z - 1.85 }, "tentLight")
end
-- The ark, two cubits and a half long, a cubit and a half broad and high, with
-- its crown, rings, staves, and the cherubims on the mercy seat (EXO 37:1-9).
local function ark(kit: any, x: number, y: number, z: number)
	local w, h = 2.5 * C, 1.5 * C
	kit.add("Block", { w, h, h }, { x, y + h / 2, z }, "gold")
	kit.add("Block", { w + 0.08, 0.07, h + 0.08 }, { x, y + h, z }, "yellow")
	for _, side in { -1, 1 } do
		kit.rod({ x - 1.1, y + 0.16, z + side * (h / 2 + 0.06) }, { x + 1.1, y + 0.16, z + side * (h / 2 + 0.06) }, 0.04, "gold", true)
		kit.ball({ 0.16, 0.3, 0.18 }, { x + side * 0.42, y + h + 0.17, z }, "gold")
		for _, wing in { -1, 1 } do -- wings spread on high, toward one another
			kit.rod({ x + side * 0.42, y + h + 0.26, z + wing * 0.06 }, { x + side * 0.1, y + h + 0.46, z + wing * 0.16 }, 0.045, "yellow", true)
		end
	end
end
local function holy(kit: any, x: number, z: number)
	ark(kit, x, 0.5, z)
	local w, h = 2 * C, 1.5 * C -- the table, two cubits by one, a cubit and a half high (25:23)
	kit.add("Block", { w, 0.08, C }, { x + 2.6, 0.5 + h, z }, "gold")
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			kit.rod({ x + 2.6 + a * (w / 2 - 0.06), 0.5, z + b * 0.16 }, { x + 2.6 + a * (w / 2 - 0.06), 0.5 + h, z + b * 0.16 }, 0.035, "gold", true)
		end
	end
	local c = x + 4.8 -- the candlestick, with six branches out of its sides (25:31-32)
	kit.add("Cylinder", { 0.44, 0.08, 0.44 }, { c, 0.54, z }, "gold")
	kit.rod({ c, 0.5, z }, { c, 1.6, z }, 0.035, "gold", true)
	for k = 1, 3 do
		for _, side in { -1, 1 } do
			kit.chain({ { c, 0.72 + (3 - k) * 0.2, z }, { c + side * k * 0.13, 0.86 + (3 - k) * 0.2, z }, { c + side * k * 0.17, 1.56, z } }, 0.026, { "gold" })
		end
	end
	for k = -3, 3 do
		kit.ball({ 0.1, 0.07, 0.1 }, { c + k * 0.17, 1.6, z }, "yellow")
	end
	kit.add("Block", { 7.4, 0.06, 1.6 }, { x + 2.4, 0.46, z }, "indigo")
	kit.add("Block", { 7, 0.44, 1.3 }, { x + 2.4, 0.22, z }, "timberDark")
end
local function named(kit: any, name: string, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for k = first, #kit.specs do
		kit.specs[k].name = name
	end
end
-- Hangings of fine twined linen on pillars five cubits high (EXO 27:9-18).
local function hangings(kit: any, from: { number }, to: { number }, count: number)
	local dx, dz = (to[1] - from[1]) / count, (to[2] - from[2]) / count
	for k = 0, count do
		local x, z = from[1] + dx * k, from[2] + dz * k
		kit.rod({ x, 0, z }, { x, 5 * C, z }, 0.06, "timber", true)
		kit.add("Cylinder", { 0.3, 0.14, 0.3 }, { x, 0.07, z }, "brickFired")
		kit.add("Cylinder", { 0.18, 0.1, 0.18 }, { x, 5 * C, z }, "silver")
	end
	for k = 0, count - 1 do
		local long = math.abs(dx) + math.abs(dz)
		kit.add("Block", { if dx ~= 0 then long - 0.08 else 0.05, 4.7 * C, if dz ~= 0 then long - 0.08 else 0.05 }, { from[1] + dx * (k + 0.5), 2.6 * C, from[2] + dz * (k + 0.5) }, if k % 2 == 0 then "linen" else "linenShade", { collide = true })
	end
end
local function gifts(kit: any, n: number, seed: number) -- what the people brought (EXO 35:22-28)
	for k = 0, n - 1 do
		local a, out = k * 2.4 + seed, 0.5 * math.sqrt(k)
		local x, z = math.cos(a) * out * 1.3, math.sin(a) * out * 0.8
		local y = 0.16 + math.max(0, 1.1 - out * 0.4) * (k % 3) * 0.5 * n / 40
		local kind = (k + seed) % 6
		if kind == 0 then
			kit.ball({ 0.3, 0.18, 0.3 }, { x, y + 0.1, z }, "gold")
		elseif kind == 1 then
			kit.add("Block", { 0.7, 0.2, 0.5 }, { x, y, z }, "indigo")
		elseif kind == 2 then
			kit.add("Block", { 0.7, 0.2, 0.5 }, { x, y, z }, "red")
		elseif kind == 3 then
			kit.rod({ x - 0.9, y, z }, { x + 0.9, y + 0.05, z + 0.2 }, 0.08, "timber", true)
		elseif kind == 4 then
			kit.ball({ 0.9, 0.22, 0.6 }, { x, y, z }, "redPale")
		else
			kit.add("Block", { 0.6, 0.24, 0.5 }, { x, y, z }, if k % 2 == 0 then "linen" else "grapeFruit")
		end
	end
end
local COVERS = { { "dwelhair", "woolDark", 0, 0.06 }, { "dwelram", "red", 0.5, 0.12 }, { "dwelbadger", "wool", 1, 0.18 } }
local MOUNT = { Land.MOUNT[1], Land.MOUNT[2], Sinai.height(Sinai.MOUNT[1], Sinai.MOUNT[2]) }

Land.SETS = {
	cloud = { at = MOUNT, draw = Sinai.SETS.cloud.draw },
	-- EXO 34:5-7, as it might look from the camp: only light on the mountain.
	passing = { at = MOUNT, draw = function(kit: any)
		for k = 0, 13 do
			local x, y = -46 + k * 7, 44 - MOUNT[3] + 12 * math.sin(k * 0.24)
			kit.add("Ball", { 22, 6 + 5 * math.sin(k * 0.24), 8 }, { x, y, 34 }, "glory", { name = "Glory" })
			kit.add("Ball", { 34, 26, 20 }, { x, y, 34 }, "glory", { name = "Halo" })
		end
	end },
	-- "And Moses took the tabernacle, and pitched it without the camp" (EXO 33:7).
	meeting = { at = Land.MEETING, turned = true, draw = function(kit: any)
		Camp.tent(kit, 3, true)
		for n in Camp.PEGS do
			Camp.rope(kit, n)
		end
	end },
	gifts = { at = { 30, 37.6 }, draw = function(kit: any)
		kit.add("Block", { 7.4, 0.04, 1.2 }, { 0, 0.02, 0 }, "redPale")
		kit.add("Cylinder", { 0.5, 0.1, 0.5 }, { -2.6, 0.08, 0 }, "brick")
		for k = 0, 4 do
			kit.add("Cylinder", { 0.18, 0.05, 0.18 }, { -2.6 + 0.12 * math.cos(k * 1.3), 0.16, 0.12 * math.sin(k * 1.3) }, "gold")
		end
		for k, color in { "indigo", "grapeFruit", "red" } do
			kit.add("Block", { 0.8, 0.13, 0.5 }, { -0.8, 0.1 + (k - 1) * 0.13, 0 }, color)
		end
		for k = 0, 2 do
			kit.ball({ 1, 0.16, 0.7 }, { 1 + 0.06 * k, 0.1 + k * 0.1, 0 }, if k % 2 == 0 then "red" else "redPale")
			kit.rod({ 2.1, 0.1 + k // 2 * 0.15, (k % 2 - 0.5) * 0.24 }, { 3.5, 0.1 + k // 2 * 0.15, (k % 2 - 0.5) * 0.24 }, 0.08, "timber", true)
		end
	end },
	heap = { at = HEAP, draw = function(kit: any)
		gifts(kit, 26, 1)
	end },
	heapmore = { at = { HEAP[1] - 0.6, HEAP[2] - 1.4 }, draw = function(kit: any)
		gifts(kit, 46, 2)
	end },
	heapmost = { at = { HEAP[1] + 0.8, HEAP[2] - 3.4 }, draw = function(kit: any)
		gifts(kit, 70, 4)
	end },
	workshop = { at = { 0, 0 }, draw = function(kit: any)
		awning(kit, -18, 31.4, 8, "tent")
		awning(kit, -8, 31.4, 6, "redPale")
		awning(kit, 3, 31.4, 6, "tentLight")
		awning(kit, -6.6, 38, 9.4, "cloth")
		for _, x in { -20, -16, -8, 3 } do
			bench(kit, x, 31.6, 3.4)
		end
		for k = 0, 5 do -- boards waiting, and shavings
			kit.rod({ -25.4 + k % 3 * 0.3, 0.12 + k // 3 * 0.24, 20 }, { -25.4 + k % 3 * 0.3, 0.12 + k // 3 * 0.24, 25 }, 0.12, if k % 2 == 0 then "timber" else "bark", true)
			kit.ball({ 0.4, 0.08, 0.3 }, { -20 + k * 0.5, 0.04, 30 }, "straw")
		end
		for i, n in { 9, 10, 11 } do -- "Ten cubits shall be the length of a board" (EXO 26:16)
			local z = 17 + i * 3 - 0.9
			for _, side in { -1, 1 } do
				kit.add("Block", { 0.2, 0.5, 0.7 }, { -18 + side * 1.5, 0.25, z }, "bark")
			end
			banded(kit, n, { -18, 0.56, z }, 1, 0.12, 1.5 * C, "gold", "timberDark")
		end
		for i, n in { 3, 5, 4 } do -- "the breadth of one curtain four cubits" (26:2)
			local x = -14.8 + i * 3.2
			for _, side in { -1, 1 } do
				kit.rod({ x + side * (n * C / 2 + 0.1), 0, 20 }, { x + side * (n * C / 2 + 0.1), 2.3, 20 }, 0.04, "wood", true)
			end
			kit.rod({ x - n * C / 2 - 0.2, 2.2, 20 }, { x + n * C / 2 + 0.2, 2.2, 20 }, 0.035, "wood", true)
			for k = 0, n - 1 do
				kit.add("Block", { C, 1.8, 0.04 }, { x + (k - (n - 1) / 2) * C, 1.24, 20 }, if k % 2 == 0 then "indigo" else "linen")
			end
		end
		for i, n in { 4, 6, 5 } do -- "and the height five cubits" (27:18)
			local x = -1.4 + i * 2.4
			banded(kit, n, { x, n * C / 2, 20 }, 2, 0.18, 0.18, "red", "timber")
			kit.add("Cylinder", { 0.36, 0.1, 0.36 }, { x, 0.05, 20 }, "brickFired")
		end
		for k = 0, 11 do -- silver sockets, and brass pins
			kit.add("Block", { 0.3, 0.2, 0.3 }, { -24 + k % 3 * 0.36, 0.1 + k // 6 * 0.2, 27 + k // 3 % 2 * 0.36 }, "silver")
			kit.rod({ 4.2 + k % 6 * 0.1, 0.9, 31.4 + k // 6 * 0.2 }, { 4.2 + k % 6 * 0.1, 0.9, 31.55 + k // 6 * 0.2 }, 0.025, "brickFired", true)
		end
		for k, color in { "indigo", "grapeFruit", "red", "linen" } do
			kit.add("Block", { 0.5, 0.16, 0.6 }, { -9.1 + k * 0.56, 0.93, 31.6 }, color)
		end
		for k = 0, 2 do
			kit.ball({ 1.1, 0.16, 0.8 }, { 2.4, 0.92 + k * 0.09, 31.6 }, "red")
		end
	end },
	holy = { at = { -9, 38 }, draw = function(kit: any) -- the work Bezaleel did himself (37:1-24)
		holy(kit, 0, 0)
	end },
	holyout = { at = { -1.6, 3.6 }, draw = function(kit: any) -- brought to the door, for Moses to set in place
		holy(kit, 0, 0)
	end },
	mats = { at = { 0, 14 }, draw = function(kit: any)
		for i, at in Land.MATS do
			kit.add("Block", { 2.4, 0.04, 1.3 }, { at[1], 0.03, 0 }, if i % 2 == 0 then "indigo" else "redPale")
		end
		named(kit, "After_dwelshowboard", function()
			kit.add("Block", { 2, 0.14, 0.6 }, { -4.5, 0.12, 0 }, "gold")
		end)
		named(kit, "After_dwelshowcurtain", function()
			for k, color in { "linen", "indigo", "red" } do
				kit.add("Block", { 1, 0.12, 0.7 }, { -1.5, 0.1 + (k - 1) * 0.12, 0 }, color)
			end
		end)
		named(kit, "After_dwelshowskin", function()
			kit.ball({ 1.4, 0.2, 0.9 }, { 1.5, 0.12, 0 }, "red")
			kit.ball({ 1.2, 0.2, 0.8 }, { 1.6, 0.24, 0 }, "wool")
		end)
		named(kit, "After_dwelshowpin", function()
			for k = -3, 3 do
				kit.rod({ 4.5 + k * 0.14, 0.1, -0.2 }, { 4.5 + k * 0.14, 0.1, 0.2 }, 0.03, "brickFired", true)
			end
		end)
	end },
	frame = { at = { 0, 0 }, draw = function(kit: any)
		local function board(x: number, z: number, along: boolean)
			local w = 1.5 * C - 0.04
			kit.add("Block", { if along then w else 0.16, T.high - 0.1, if along then 0.16 else w }, { x, T.high / 2 + 0.05, z }, "gold", { collide = true })
			for _, side in { -1, 1 } do -- "two sockets under one board" (26:19)
				kit.add("Block", { 0.28, 0.16, 0.28 }, { x + (if along then side * 0.17 else 0), 0.08, z + (if along then 0 else side * 0.17) }, "silver")
			end
		end
		for _, it in { { 1, "dwelsouth" }, { -1, "dwelnorthside" } } :: { any } do
			named(kit, "After_" .. it[2], function()
				for k = 0, 19 do -- twenty boards on each side (26:18, 20)
					board(T.west + (k + 0.5) * 1.5 * C, it[1] * T.half, true)
				end
			end)
		end
		named(kit, "After_dwelwest", function()
			for k = 0, 5 do -- six for the west (26:22); the two of the corners are within these
				board(T.west - 0.08, (k - 2.5) * 1.5 * C, false)
			end
		end)
		named(kit, "After_dwelbars", function()
			for _, side in { -1, 1 } do
				for k = 1, 5 do -- five bars (26:26)
					kit.rod({ T.west, k * 0.75, side * (T.half + 0.14) }, { T.east, k * 0.75, side * (T.half + 0.14) }, 0.05, "yellow", true)
				end
			end
		end)
	end },
	cover = { at = { 0, 0 }, draw = function(kit: any)
		for i, it in COVERS :: { any } do
			local short, off = it[3], it[4]
			named(kit, "After_" .. it[1], function()
				local long, wide = T.east - T.west + 0.5 - short * 1.4, T.half * 2 + 0.5 + off * 2
				local x, down = T.west + long / 2 - 0.3, T.high - 0.45 - short * 0.7
				kit.add("Block", { long, 0.06, wide }, { x, T.high + off, 0 }, it[2])
				for _, side in { -1, 1 } do
					kit.add("Block", { long, down, 0.06 }, { x, T.high + off - down / 2, side * wide / 2 }, it[2])
				end
				kit.add("Block", { 0.06, down, wide }, { T.west - 0.3 - off, T.high + off - down / 2, 0 }, it[2])
				for k = 0, 9 do -- seams
					for _, side in { -1, 1 } do
						kit.add("Block", { 0.06, down, 0.03 }, { x - long / 2 + (k + 0.5) * long / 10, T.high + off - down / 2, side * (wide / 2 + 0.03) }, ({ "wool", "redPale", "woolDark" })[i])
					end
				end
			end)
		end
	end },
	door = { at = { T.east, 0 }, draw = function(kit: any) -- "the hanging at the door of the tabernacle" (EXO 40:28)
		for k = -2, 2 do -- five pillars (26:37)
			kit.rod({ 0.1, 0, k * 0.98 }, { 0.1, T.high - 0.1, k * 0.98 }, 0.07, "gold", true)
			kit.add("Cylinder", { 0.34, 0.14, 0.34 }, { 0.1, 0.07, k * 0.98 }, "brickFired")
		end
		for k = 0, 8 do
			kit.add("Block", { 0.06, T.high - 0.3, T.half * 2 / 9 }, { 0, T.high / 2, (k - 4) * T.half * 2 / 9 }, ({ "indigo", "grapeFruit", "red" })[k % 3 + 1], { collide = true })
		end
	end },
	altar = { at = { 9, 0 }, draw = function(kit: any) -- five cubits by five, three high, with horns (27:1-2)
		local w, h = 5 * C, 3 * C
		kit.add("Block", { w, h, w }, { 0, h / 2, 0 }, "brickFired", { collide = true })
		kit.add("Block", { w + 0.1, 0.1, w + 0.1 }, { 0, h * 0.5, 0 }, "roofTan")
		kit.add("Block", { w - 0.3, 0.06, w - 0.3 }, { 0, h + 0.01, 0 }, "pitch")
		for _, a in { -1, 1 } do
			for _, b in { -1, 1 } do
				kit.rod({ a * (w / 2 - 0.1), h, b * (w / 2 - 0.1) }, { a * (w / 2 - 0.02), h + 0.28, b * (w / 2 - 0.02) }, 0.07, "brickFired")
			end
			kit.rod({ -w * 0.7, h * 0.7, a * (w / 2 + 0.08) }, { w * 0.7, h * 0.7, a * (w / 2 + 0.08) }, 0.05, "brickFired", true)
		end
		for k = 0, 4 do
			kit.add("Ball", { 0.5, 0.6 + k % 2 * 0.2, 0.5 }, { (k - 2) * 0.32, h + 0.2, 0.2 * (k % 2) }, if k % 2 == 0 then "flame" else "flameLight", { name = "Fire" })
		end
		for k = 0, 5 do
			kit.add("Ball", { 0.7 + k * 0.3, 0.7 + k * 0.3, 0.7 + k * 0.3 }, { 0.2 * math.sin(k * 1.4) - k * 0.1, h + 1 + k * 0.9, 0.2 * math.cos(k) }, "smoke", { name = "HazeSmoke" })
		end
	end },
	laver = { at = { 2.4, 0 }, draw = function(kit: any) -- "between the tent of the congregation and the altar" (40:30)
		kit.add("Cylinder", { 0.9, 0.2, 0.9 }, { 0, 0.1, 0 }, "brickFired")
		kit.add("Cylinder", { 0.36, 0.7, 0.36 }, { 0, 0.5, 0 }, "brickFired", { collide = true })
		kit.ball({ 1.3, 0.5, 1.3 }, { 0, 0.95, 0 }, "brickFired")
		kit.add("Cylinder", { 1.1, 0.06, 1.1 }, { 0, 1.18, 0 }, "water")
	end },
	court = { at = { 0, 0 }, draw = function(kit: any)
		named(kit, "After_dwelcourtsouth", function()
			hangings(kit, { -EX, EZ }, { EX, EZ }, 20)
		end)
		named(kit, "After_dwelcourtnorth", function()
			hangings(kit, { -EX, -EZ }, { EX, -EZ }, 20)
		end)
		named(kit, "After_dwelcourtwest", function()
			hangings(kit, { -EX, -EZ }, { -EX, EZ }, 10)
		end)
		named(kit, "After_dwelcourteast", function() -- fifteen cubits on each side of the gate (27:14-15)
			hangings(kit, { EX, -EZ }, { EX, -EZ + 15 * C }, 3)
			hangings(kit, { EX, EZ - 15 * C }, { EX, EZ }, 3)
		end)
	end },
	gate = { at = { EX, 0 }, draw = function(kit: any) -- "an hanging of twenty cubits, of blue, and purple, and scarlet" (27:16)
		for k = 0, 11 do
			kit.add("Block", { 0.06, 4.7 * C, 20 * C / 12 }, { 0, 2.6 * C, (k - 5.5) * 20 * C / 12 }, ({ "indigo", "grapeFruit", "red", "linen" })[k % 4 + 1], { collide = true })
		end
	end },
	gateopen = { at = { EX, 0 }, draw = function(kit: any) -- the same, drawn aside
		for _, side in { -1, 1 } do
			for k = 0, 3 do
				kit.rod({ 0.05 * (k % 2), 0.2, side * (4.4 - k * 0.2) }, { 0.05 * (k % 2), 4.9 * C, side * (4.4 - k * 0.2) }, 0.11, ({ "indigo", "grapeFruit", "red", "linen" })[k + 1], true)
			end
		end
		kit.rod({ 0, 5 * C, -4.5 }, { 0, 5 * C, 4.5 }, 0.03, "silver", true)
	end },
	covering = { at = { MID, 0 }, draw = function(kit: any) -- "Then a cloud covered the tent" (EXO 40:34)
		for k = 0, 63 do
			local a, out = k * 2.4, 0.92 * math.sqrt(k)
			local size = 4.4 - out * 0.16 + 0.7 * kit.uneven(k)
			kit.add("Ball", { size * 1.2, size, size }, { math.cos(a) * out * 1.25, 5.2 + (7 - out) * 0.45 * (k % 3), math.sin(a) * out * 0.6 }, if k % 3 == 0 then "dove" elseif k % 3 == 1 then "snow" else "white", { name = "Cloud" })
		end
	end },
	glory = { at = { T.east, 0 }, draw = function(kit: any) -- only light, at the door, too bright to see into
		kit.add("Ball", { 1.2, T.high * 0.96, T.half * 1.9 }, { 0.1, T.high / 2, 0 }, "glory", { name = "Glory" })
		for k = 1, 3 do
			kit.add("Ball", { 2 + k * 2.4, T.high + k * 1.6, T.half * 2 + k * 2 }, { 0.3, T.high / 2, 0 }, "glory", { name = "Halo" })
		end
	end },
	incense = { at = { T.east - 1.6, 0 }, draw = function(kit: any) -- LEV 16:13, seen from outside as smoke
		for k = 0, 9 do
			local size = 0.8 + k * 0.36
			kit.add("Ball", { size, size, size }, { 0.5 * math.sin(k * 1.2) + k * 0.24, T.high + 0.6 + k * 0.9, 0.5 * math.cos(k * 0.9) }, "smoke", { name = "HazeSmoke" })
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, y or Land.height(x, z))
	end
	for i, at in { Land.HOME, { 42, 33 }, { 54, 36 }, { 20, 46 }, { 48, 46 }, { 64, 42 }, { 8, 50 }, { -6, 48 }, { -22, 46 }, { -34, 40 }, { -40, 26 }, { -38, 12 }, { -42, -2 }, { -38, -16 }, { -52, 18 }, { -54, 4 }, { -50, -14 }, { 48, 22 }, { 60, 26 }, { 46, -18 }, { 60, -22 }, { 72, -14 }, { -28, -26 }, { -15, -28 }, { 14, -28 }, { 27, -26 }, { 38, -30 }, { -24, -38 }, { 24, -39 } } do
		start("Tent" .. i, at[1], at[2], nil, at[2] < -20)
		Camp.tent(kit, i)
	end
	for i, at in { { 38, 40 }, { 12, 42 }, { -32, 32 }, { -44, 8 }, { 54, 16 }, { 8, -24 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	for i, at in { { 76, 30 }, { 70, -34 }, { -70, 34 }, { -72, -20 }, { 60, 62 }, { -50, 62 }, { 6, 70 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Midian.acacia(kit, 1 + 0.35 * kit.uneven(i), i)
	end
	for i = 1, 60 do
		local x, z = -80 + i * 37 % 160, -50 - 13 * math.abs(kit.uneven(i))
		start("Rocks" .. i % 4, x, z)
		local s = 0.7 + 1.4 * kit.uneven(i + 3) ^ 2
		kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rockRed" else "rockRedDark")
		kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rockRed")
	end
	kit.start("Mount", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(Land.MOUNT[1], 0, Land.MOUNT[2], 112, 88, 7, BARE)
	kit.mountain(-120, 0, -125, 110, 40, 4, BARE)
	kit.mountain(122, 0, -130, 110, 44, 9, BARE)
	kit.mountain(170, 0, 60, 90, 22, 12, BARE)
	kit.mountain(0, 0, 190, 120, 24, 15, BARE)
	kit.mountain(-165, 0, 20, 90, 28, 18, BARE)

	start("Return", 4, 60)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 10, 1, 190 }, { 88, 10, 1, 190 }, { 0, 90, 190, 1 }, { 0, -68, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
