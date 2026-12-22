--!strict
-- What John was shown (REV 4-5, 7, 19-22), drawn as he describes it and no more.
-- At the north end, the throne set in heaven, with no one drawn on it: only light,
-- "a rainbow round about the throne, in sight like unto an emerald" (4:3), the
-- four and twenty seats (4:4), "seven lamps of fire" (4:5) and "a sea of glass
-- like unto crystal" (4:6). Round it all, the holy city as REV 21 measures it in
-- its own way: a wall with three gates on each side (21:13), twelve foundations
-- in their colours (21:19-20), a street of gold, and "a pure river of water of
-- life" from the throne down the middle of the street, with the tree of life on
-- either side (22:1-2). The city is drawn small to fit a land; the text's numbers
-- are given as numbers and not drawn to scale. Colours of the stones are a guess
-- from their names (GUESS). Pure, in metres; +X is east, +Z south.

local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Vision"
Land.ORIGIN = { 2900, 12500 }
Land.GROUND = 125
Land.BLOCKS = 6
Land.THRONE = { 0, -30 }
Land.SEA = { 0, -18 } -- the sea of glass before the throne
Land.WALL = 42 -- the city wall runs round at x, z = +-42
Land.GATES = { -16, 0, 16 } -- three gates on each side
Land.RIVER = 1.4 -- the river's half width, down x = 0

-- the twelve foundations, first to last (REV 21:19-20), as colours of the palette
Land.STONES = { "turquoise", "doorBlue", "linen", "grass", "redPale", "red", "yellow", "leafLight", "gold", "lime", "flame", "indigoLight" }

Land.PLACES = {
	visdoor = { at = { 6, 30 }, face = { 0, -30 } },
	visthrone = { at = { 6, -6 }, face = Land.THRONE },
	visseats = { at = { 14, -22 }, face = Land.THRONE },
	viswide = { at = { 6, 20 }, face = Land.THRONE },
	visgate = { at = { 6, 36 }, face = { 0, 46 } },
	visriver = { at = { 4, -12 }, face = { 0, 30 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function inSea(x: number, z: number): boolean
	return math.abs(x - Land.SEA[1]) < 10 and math.abs(z - Land.SEA[2]) < 4
end
function Land.height(x: number, z: number): number
	if math.abs(x) < Land.RIVER and z > -12 and z < Land.WALL - 1 then
		return 1.6 -- the river's bed, shallow
	end
	local dais = 1.2 * (1 - smooth((math.sqrt((x - Land.THRONE[1]) ^ 2 + (z - Land.THRONE[2]) ^ 2) - 6) / 3))
	return 2 + dais
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(x) < Land.RIVER and z > -12 and z < Land.WALL - 1 then
		return "Water"
	elseif inSea(x, z) then
		return "Ice"
	elseif math.abs(x) > Land.WALL or math.abs(z) > Land.WALL then
		return "Snow"
	elseif math.abs(x) < 5 then
		return "Sandstone" -- the street of the city was pure gold (21:21)
	end
	return "Limestone"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local T, W = Land.THRONE, Land.WALL
Land.SPOTS = {
	-- episode 66: the throne room, each thing as the text describes it
	{ id = "visseats", group = "throne", at = { T[1] + 12, T[2] + 4 }, object = "Seats round about the throne", action = "Count them", strokes = 6, beat = 0.8, reach = 3, sound = "breath", says = line("Four and twenty seats, and an elder in white on every one.") },
	{ id = "vislamps", group = "throne", at = { T[1] - 4, T[2] + 7 }, object = "Lamps of fire before the throne", action = "Count them", strokes = 4, beat = 0.8, reach = 3, sound = "breath", says = line("Seven.") },
	{ id = "visglass", group = "throne", at = { Land.SEA[1] + 11, Land.SEA[2] }, object = "A sea, clear as glass", action = "Look into it", hold = 1.4, reach = 3, sound = "breath" },
	{ id = "visbeasts", group = "throne", at = { T[1] - 10, T[2] + 6 }, object = "Four living ones, round about the throne", action = "Look", hold = 1.4, reach = 4, sound = "wings" },
	-- episode 67: the holy city as it is measured
	{ id = "visgateeast", group = "gates", at = { W - 4, 0 }, object = "Three gates on the east", action = "Read the names over them", hold = 1.2, reach = 3, sound = "breath" },
	{ id = "visgatenorth", group = "gates", at = { 16, -(W - 4) }, object = "Three gates on the north", action = "Read the names over them", hold = 1.2, reach = 3, sound = "breath" },
	{ id = "visgatesouth", group = "gates", at = { -16, W - 4 }, object = "Three gates on the south", action = "Read the names over them", hold = 1.2, reach = 3, sound = "breath" },
	{ id = "visgatewest", group = "gates", at = { -(W - 4), 16 }, object = "Three gates on the west", action = "Read the names over them", hold = 1.2, reach = 3, sound = "breath", says = line("Twelve gates, and on each the name of one of the twelve tribes.") },
	{ id = "visfound", group = "found", at = { -(W - 4), -16 }, object = "The foundations of the wall", action = "Trace them, first to last", strokes = 12, beat = 0.8, reach = 3, sound = "tap", says = line("Jasper, sapphire, chalcedony, emerald, sardonyx, sardius, chrysolite, beryl, topaz, chrysoprasus, jacinth, amethyst. Twelve, with twelve names on them.") },
}

Land.SETS = {
	door = { at = { 0, 0 }, draw = function(kit: any) -- "a door was opened in heaven" (4:1)
		kit.add("Block", { 3, 5, 0.2 }, { 0, 16, 0 }, "glory")
	end },
	throne = { at = T, draw = function(kit: any) -- "a throne was set in heaven" (4:2), with no figure drawn
		kit.add("Block", { 3, 0.8, 2.4 }, { 0, 1.6, 0 }, "gold")
		kit.add("Block", { 3, 3.4, 0.5 }, { 0, 3, -1.2 }, "gold")
		kit.ball({ 4, 5, 4 }, { 0, 4, 0 }, "glory")
		for k = 0, 23 do -- the rainbow, "like unto an emerald"
			local a = k / 24 * math.pi * 2
			kit.ball({ 1, 1, 1 }, { math.cos(a) * 4.4, 4 + math.sin(a) * 4.4, -0.6 }, if k % 2 == 0 then "grass" else "leafLight")
		end
	end },
	seats = { at = T, draw = function(kit: any) -- "four and twenty seats" (4:4)
		for k = 0, 23 do
			local a = math.pi * (0.1 + 0.8 * k / 23)
			local x, z = -math.cos(a) * 9, math.sin(a) * 6
			kit.add("Block", { 0.9, 0.6, 0.9 }, { x, 0.3, z }, "white")
			kit.add("Block", { 0.9, 1.2, 0.2 }, { x, 0.9, z + 0.4 }, "white")
		end
	end },
	lamps = { at = { T[1], T[2] + 4 }, draw = function(kit: any) -- "seven lamps of fire burning before the throne" (4:5)
		for k = 0, 6 do
			kit.rod({ -3 + k, 0, 0 }, { -3 + k, 1.2, 0 }, 0.05, "gold")
			kit.ball({ 0.3, 0.5, 0.3 }, { -3 + k, 1.5, 0 }, "flame")
		end
	end },
	sea = { at = Land.SEA, draw = function(kit: any) -- "a sea of glass like unto crystal" (4:6)
		kit.add("Block", { 20, 0.1, 8 }, { 0, 0.06, 0 }, "riverFoam")
	end },
	book = { at = T, draw = function(kit: any) -- "a book written within and on the backside, sealed with seven seals" (5:1)
		kit.add("Cylinder", { 1.2, 0.3, 0.3 }, { 1.4, 3, 0.6 }, "linen", { axis = { 1, 0, 0 } })
		for k = 0, 6 do
			kit.ball({ 0.08, 0.08, 0.08 }, { 0.9 + k * 0.16, 3, 0.76 }, "red")
		end
	end },
	lamb = { at = { T[1], T[2] + 2 }, draw = function(kit: any) -- "in the midst of the throne ... stood a Lamb" (5:6): shown only as light
		kit.ball({ 1.4, 1.4, 1.4 }, { 0, 1.2, 0 }, "glory")
	end },
	rider = { at = { 10, 4 }, draw = function(kit: any) -- "Faithful and True" (19:11): shown only as light, above the white horse
		kit.ball({ 1.6, 2.2, 1.6 }, { 0, 3, 0 }, "glory")
	end },
	books = { at = { T[1], T[2] + 5 }, draw = function(kit: any) -- "the books were opened" (20:12)
		for k = -2, 2 do
			kit.add("Block", { 1.4, 0.12, 1 }, { k * 1.8, 1.1, 0 }, "linen")
			kit.add("Block", { 0.3, 1, 0.3 }, { k * 1.8, 0.5, 0 }, "gold")
		end
	end },
	descending = { at = { 0, 0 }, draw = function(kit: any) -- "coming down from God out of heaven" (21:2), seen from far below
		kit.add("Block", { 30, 3, 30 }, { 0, 40, -10 }, "gold")
		kit.ball({ 40, 6, 40 }, { 0, 38, -10 }, "glory")
	end },
	city = { at = { 0, 0 }, draw = function(kit: any) -- the wall, its gates and foundations (21:12-21)
		for side = 0, 3 do
			for g = 0, 3 do -- the wall between and beside the three gates
				local from, to = if g == 0 then -W else Land.GATES[g] + 2, if g == 3 then W else Land.GATES[g + 1] - 2
				local mid, long = (from + to) / 2, to - from
				for f = 1, 12 do
					local y = 0.25 * (f - 1)
					local size = if side % 2 == 0 then { long, 0.25, 1.4 } else { 1.4, 0.25, long }
					local at = if side == 0 then { mid, y + 0.12, -W } elseif side == 1 then { W, y + 0.12, mid } elseif side == 2 then { mid, y + 0.12, W } else { -W, y + 0.12, mid }
					kit.add("Block", size, at, Land.STONES[f], { collide = true })
				end
				local size = if side % 2 == 0 then { long, 4, 1.2 } else { 1.2, 4, long }
				local at = if side == 0 then { mid, 5, -W } elseif side == 1 then { W, 5, mid } elseif side == 2 then { mid, 5, W } else { -W, 5, mid }
				kit.add("Block", size, at, "turquoise", { collide = true }) -- "the wall of it was of jasper" (21:18)
			end
			for _, g in Land.GATES do -- "every several gate was of one pearl" (21:21)
				local at = if side == 0 then { g, 6.4, -W } elseif side == 1 then { W, 6.4, g } elseif side == 2 then { g, 6.4, W } else { -W, 6.4, g }
				kit.ball({ 4, 1.6, 1.6 }, at, "white")
			end
		end
	end },
	trees = { at = { 0, 0 }, draw = function(kit: any) -- "on either side of the river, was there the tree of life" (22:2)
		for k = 0, 7 do
			for _, s in { -1, 1 } do
				local x, z = s * 3.4, -6 + k * 6
				kit.rod({ x, 0, z }, { x, 2.6, z }, 0.22, "bark")
				kit.ball({ 3, 2.2, 3 }, { x, 3.4, z }, if k % 2 == 0 then "lifeLeaf" else "lifeLeafLight")
				for f = 0, 2 do
					kit.ball({ 0.3, 0.3, 0.3 }, { x + (f - 1) * 0.8, 2.6, z + 1 }, "lifeFruit")
				end
			end
		end
	end },
	multitude = { at = { 0, 0 }, draw = function(kit: any) -- "palms in their hands" (7:9), far beyond counting
		for k = 0, 59 do
			local x, z = -28 + (k % 12) * 5, 0 + (k // 12) * 5
			kit.rod({ x, 0, z }, { x + 0.2, 2.6, z }, 0.04, "palmLeaf")
			kit.ball({ 0.5, 0.3, 0.2 }, { x + 0.2, 2.7, z }, "palmLeaf")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	kit.start("River", ox, oz + (W - 1 - 12) / 2, false, 0) -- "clear as crystal" (22:1)
	kit.add("Block", { Land.RIVER * 2 - 0.2, 0.5, W - 1 + 12 }, { 0, 1.75, 0 }, "water")
	kit.start("Light", ox, oz, false, 0)
	kit.ball({ 30, 4, 30 }, { 0, 34, -10 }, "glory") -- "the glory of God did lighten it" (21:23), as light only

	kit.start("Return", ox + 6, oz + 26, false, 2)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -56, 0, 1, 114 }, { 56, 0, 1, 114 }, { 0, 56, 114, 1 }, { 0, -56, 114, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
