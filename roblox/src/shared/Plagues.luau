--!strict
-- What EXO 5-12 adds to the land of bondage (Bondage): the river turned red, the
-- frogs, the swarms, hail and locusts past the border stones, the marked door,
-- and the room where the passover is eaten. Dead frogs are small cartoon heaps;
-- no hurt person or beast is drawn. Pure, in metres, like Bondage.

local Plagues = {}

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
Plagues.DIG = { 51.6, -6 }
Plagues.LAMBS = { { -29, 41.6 }, { -26.6, 40.6 }, { -24, 41.6 }, { -25, 46 } } -- the fourth has no blemish
Plagues.ROOM = { 0, -58 }
Plagues.STORE = { -77, 10 } -- the Egyptian neighbour's house

-- The darkness of EXO 10:23 and the swarms of EXO 8:22 stop at the border stones.
Plagues.GOSHEN = { { -33.4, -21 }, { 54, -21 }, { 54, 62 }, { -33.4, 62 } }

Plagues.PLACES = {
	lanemid = { at = { -8, 19.4 }, face = { 10, 20 } },
	lanewest = { at = { -20, 20 }, face = { -34, 20 } },
	border = { at = { -27, 16 }, face = { -60, 8 } },
	brinkred = { at = { 47, -8 }, face = { 62, -4 } },
	homefront = { at = { -11, 18 }, face = { -12, 14.6 } },
	foldgate = { at = { -20, 41 }, face = { -27, 42 } },
	passroom = { at = { 2.1, -56.6 }, face = { -1.4, -59.4 }, own = true },
	marchstart = { at = { -16, 22 }, face = { 10, 20 } },
}

local function lamb(n: number, object: string, says: string): any
	return { id = if n == 4 then "pglamb" else "pglame" .. n, group = "lambs", at = Plagues.LAMBS[n], object = object, action = if n == 4 then "Choose this one" else "Look it over", hold = 0.5, reach = 2.2, sound = "bleat", says = { text = says, label = ADDED } }
end
local function strike(id: string, x: number, z: number, object: string): any
	return { id = id, group = "strike", at = { x, z }, object = object, action = "Strike it with the hyssop", hold = 0.5, after = "pghyssop", reach = 3, sound = "rustle" }
end
Plagues.SPOTS = {
	-- "Stubble instead of straw" (EXO 5:12).
	{ id = "pgstub1", group = "stubble", at = { -27, -4 }, object = "A field already cut", action = "Gather the stubble", hold = 0.5, strokes = 3, gives = "straw", reach = 3.4, sound = "rustle" },
	{ id = "pgtip1", group = "stubble", at = { -16.6, -32.3 }, object = "The mud pit", action = "Scatter it in", takes = "straw", reach = 3 },
	{ id = "pgstub2", group = "stubble", at = { 25, -10 }, object = "The edge of the path", action = "Gather what is left", hold = 0.5, strokes = 3, gives = "straw", reach = 3.4, sound = "rustle" },
	{ id = "pgtip2", group = "stubble", at = { -11.6, -32.3 }, object = "The mud pit", action = "Scatter it in", takes = "straw", after = "pgtip1", reach = 3 },
	{ id = "pgtread", group = "stubble", at = { -14, -31.1 }, object = "Mud and stubble", action = "Tread it in", hold = 0.5, strokes = 3, after = "pgtip2", reach = 3.2, sound = "dig" },
	{ id = "pgmould", group = "stubble", at = { -14, -24.1 }, object = "Wooden mould", action = "Press bricks, as fast as you can", hold = 0.4, strokes = 5, after = "pgtread", reach = 3, sound = "dig" },
	-- "Digged round about the river for water to drink" (EXO 7:24).
	{ id = "pgdig", group = "digging", at = Plagues.DIG, object = "The sand by the river", action = "Dig for clean water", hold = 0.5, strokes = 4, reach = 3.2, sound = "dig", says = { text = "Water comes up slowly through the sand, and it is clear.", label = ADDED } },
	{ id = "pgfill", group = "digging", at = { Plagues.DIG[1], Plagues.DIG[2] + 0.05 }, object = "Clear water", action = "Fill the jar", hold = 0.6, gives = "water", after = "pgdig", reach = 3.2 },
	{ id = "pgjar", group = "digging", at = { -10, 15.5 }, object = "The jar at your door", action = "Pour it in", takes = "water", reach = 3 },
	-- EXO 8:3: "into thine ovens, and into thy kneadingtroughs".
	{ id = "pgfrogoven", group = "frogchase", at = { 2, 31.4 }, object = "The oven", action = "Chase them out", hold = 0.4, strokes = 2, reach = 3, sound = "tap" },
	{ id = "pgfrogbed", group = "frogchase", at = { -14.6, 16 }, object = "Your sleeping mat", action = "Shake them off", hold = 0.4, strokes = 2, reach = 3, sound = "rustle" },
	{ id = "pgfrogtrough", group = "frogchase", at = { -9.6, 16 }, object = "The kneading trough", action = "Lift them out", hold = 0.4, strokes = 2, reach = 3, sound = "tap" },
	{ id = "pgheap1", group = "frogheap", at = { -4, 18 }, object = "Dead frogs", action = "Rake them into a heap", hold = 0.5, strokes = 2, reach = 3.2, sound = "rustle" },
	{ id = "pgheap2", group = "frogheap", at = { 6, 22 }, object = "Dead frogs", action = "Rake them into a heap", hold = 0.5, strokes = 2, reach = 3.2, sound = "rustle" },
	{ id = "pgheap3", group = "frogheap", at = { -17, 21.6 }, object = "Dead frogs", action = "Rake them into a heap", hold = 0.5, strokes = 2, reach = 3.2, sound = "rustle", says = { text = "You hold your nose. Everybody does.", label = ADDED } },
	{ id = "pgitch", group = "itch", at = { -8, 19.4 }, object = "The dust itches", action = "Scratch", hold = 0.25, strokes = 5, reach = 30, sound = "rustle" },
	-- At the border stones.
	{ id = "pgerrand", group = "errand", at = { -32, 20 }, object = "A servant across the stones", action = "Give your father's message", hold = 0.5, reach = 3.4, says = { text = "He takes it with one hand and beats at the air with the other. \"None on your side,\" he says. \"Not one. How?\"", label = ADDED } },
	{ id = "pgcount1", group = "counting", at = { 30, 41.6 }, object = "The sheep", action = "Count them", hold = 0.8, reach = 4, sound = "bleat", says = { text = "Seven. There were seven yesterday.", label = ADDED } },
	{ id = "pgcount2", group = "counting", at = { 25, 36.6 }, object = "The oxen", action = "Count them", hold = 0.8, reach = 4, says = { text = "Both here, and both chewing.", label = ADDED } },
	{ id = "pgcount3", group = "counting", at = { 17, 37 }, object = "The donkey", action = "Look her over", hold = 0.8, reach = 4, says = { text = "She puts her nose in your hand. Not a mark on her.", label = ADDED } },
	{ id = "pgbeasts", group = "beasts", at = { -44, 4 }, object = "The neighbour's cattle", action = "Call them after you", hold = 0.6, reach = 4, says = { text = "Their master heard what was said to Pharaoh, and he is afraid. \"All of them, under a roof. Quickly!\"", label = ADDED } },
	-- EXO 12:3-11, in the order of the journal page.
	lamb(1, "A spotless white lamb, but it limps", "It puts one foot down too carefully. Not this one."),
	lamb(2, "An old ram", "Strong and quiet, but many years old. Not this one."),
	lamb(3, "A lamb with a torn ear", "A thorn did that, perhaps. Not this one."),
	lamb(4, "A lamb of the first year, whole and sound", "Eyes, feet, ears, back. There is nothing wrong with it anywhere."),
	{ id = "pgwood", group = "supper", at = { 16.4, 18 }, object = "Firewood", action = "Take an armful", gives = "wood", reach = 3 },
	{ id = "pgfire", group = "supper", at = { -6.6, 17 }, object = "The hearth by your door", action = "Lay the fire for roasting", takes = "wood", reach = 3 },
	{ id = "pgknead", group = "supper", at = { -9.6, 16.05 }, object = "The kneading trough", action = "Knead the dough, with no leaven", hold = 0.5, strokes = 4, reach = 3, sound = "rustle" },
	{ id = "pgbake", group = "supper", at = { 2, 31.45 }, object = "The oven", action = "Bake it at once, flat", hold = 1, after = "pgknead", reach = 3 },
	{ id = "pgherbs", group = "supper", at = { -27, 26 }, object = "Bitter herbs", action = "Pick a bunch", hold = 0.5, strokes = 2, gives = "branches", reach = 3, sound = "rustle" },
	{ id = "pgdish", group = "supper", at = { -14.6, 16.05 }, object = "The dish by your door", action = "Lay the herbs in it", takes = "branches", reach = 3 },
	-- EXO 12:22.
	{ id = "pghyssop", group = "strike", at = { -10.4, 15.7 }, object = "The bason, and a bunch of hyssop", action = "Dip the hyssop", hold = 0.6, reach = 3 },
	strike("pgpost1", -12.7, 15.2, "One side post"),
	strike("pgpost2", -11.3, 15.2, "The other side post"),
	strike("pglintel", -12, 15.3, "The lintel, over the door"),
	{ id = "pgshut", group = "shut", at = { -12, 15.1 }, object = "Your own door", action = "Go in, and shut it", hold = 0.8, reach = 3, sound = "shut" },
	-- EXO 12:34-36.
	{ id = "pgtrough", group = "packing", at = { -9.6, 16.1 }, object = "Dough, in its trough", action = "Bind it up in a cloth, on your shoulder", hold = 0.6, gives = "roll", reach = 3 },
	{ id = "pgpack", group = "packing", at = { -7.4, 18.6 }, object = "The donkey", action = "Tie it on", takes = "roll", reach = 3 },
	{ id = "pgask1", group = "asking", at = { 1, 18.4 }, object = "An Egyptian neighbour", action = "Ask, as Moses said", hold = 0.5, reach = 3, says = { text = "She pulls the silver off her own arm and closes your fingers over it.", label = ADDED } },
	{ id = "pgask2", group = "asking", at = { 5.4, 21.8 }, object = "An Egyptian neighbour", action = "Ask, as Moses said", hold = 0.5, reach = 3, says = { text = "\"Gold. Take it, and go,\" he says. He keeps looking back at his house.", label = ADDED } },
	{ id = "pgask3", group = "asking", at = { 9, 18.2 }, object = "An Egyptian neighbour", action = "Ask, as Moses said", hold = 0.5, reach = 3, says = { text = "A coat of good linen, folded twice. It is finer than anything you ever wore.", label = ADDED } },
} :: { any }

local function named(kit: any, name: string, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end
local function frog(kit: any, x: number, y: number, z: number, i: number, still: boolean?)
	local s = 0.9 + 0.35 * kit.uneven(i)
	local green = if i % 3 == 0 then "leafDark" else "reed"
	kit.ball({ 0.26 * s, (if still then 0.12 else 0.18) * s, 0.28 * s }, { x, y + 0.08 * s, z }, green)
	if not still then
		for _, side in { -0.06, 0.06 } do
			kit.ball({ 0.07 * s, 0.07 * s, 0.07 * s }, { x + side * s, y + 0.18 * s, z + 0.09 * s }, "yellow")
		end
	end
end

-- Sets are drawn from a place in the land; "height" is Bondage's own.
function Plagues.sets(height: (number, number) -> number, houses: { { any } }, shore: (number) -> number): { [string]: any }
	local function ground(kit: any, at: { number }, x: number, z: number): (number, number, number)
		return x - at[1], height(x, z) - height(at[1], at[2]), z - at[2]
	end
	local CENTRE, FIELDS, RIVER = { -10, 20 }, { -56, 20 }, { 84, 0 }
	local HOME = houses[2]
	local made: { [string]: any } = {}

	-- The Egyptians' corn, before the hail and after it (EXO 9:31).
	made.barley = { at = FIELDS, draw = function(kit: any)
		for row = 0, 6 do
			for k = 0, 16 do
				local x, y, z = ground(kit, FIELDS, -40 - k * 2.3, -14 + row * 12)
				kit.add("Block", { 2.3, 0.9, 5 }, { x, y + 0.45, z }, if row % 2 == 0 then "barleyGreen" else "straw")
				kit.ball({ 2.3, 0.4, 5 }, { x + 0.1 * kit.uneven(k + row), y + 0.95, z }, if row % 2 == 0 then "grassLight" else "barley")
			end
		end
	end }
	made.smitten = { at = FIELDS, draw = function(kit: any)
		for row = 0, 6 do
			for k = 0, 16 do
				local x, y, z = ground(kit, FIELDS, -40 - k * 2.3, -14 + row * 12)
				kit.add("Block", { 2.3, 0.12, 5 }, { x, y + 0.04, z }, if row % 2 == 0 then "withered" else "dry")
				for j = 0, 2 do
					kit.rod({ x - 0.8 + j * 0.8, y + 0.1, z - 1.6 + j }, { x + 0.1 + j * 0.8, y + 0.2, z - 0.8 + j * 1.4 }, 0.03, "straw", true)
				end
			end
		end
	end }
	made.bare = { at = FIELDS, draw = function(kit: any) -- EXO 10:15
		for row = 0, 6 do
			for k = 0, 16 do
				local x, y, z = ground(kit, FIELDS, -40 - k * 2.3, -14 + row * 12)
				kit.add("Block", { 2.3, 0.12, 5 }, { x, y + 0.04, z }, if (k + row) % 2 == 0 then "clod" else "clodDark")
			end
		end
	end }
	made.straw = { at = { -24.6, -36.8 }, draw = function(kit: any) -- what they were given, before EXO 5:7
		for n, at in { { 0.6, 0.2, 1.5 }, { -2, 2.2, 1.1 }, { 1.2, -2.4, 1.2 } } do
			local x, z, s = at[1], at[2], at[3]
			kit.ball({ 2.4 * s, 1.3 * s, 2 * s }, { x, 0.35, z }, "straw")
			kit.ball({ 1.4 * s, 1 * s, 1.3 * s }, { x + 0.9 * s, 0.25, z + 0.4 }, "barley")
			for k = 0, 8 do
				kit.rod({ x + math.cos(k * 2.4) * s, 0.05, z + math.sin(k * 2.4) * s * 1.1 }, { x + math.cos(k * 2.4 + 0.5) * s * 1.4, 0.08, z + math.sin(k * 2.4 + 0.5) * s * 1.4 }, 0.02, "straw", true)
			end
		end
	end }
	made.stubble = { at = { -1, -7 }, draw = function(kit: any)
		for n, at in { { -27, -4 }, { 25, -10 } } do
			for k = 0, 20 do
				local a, out = k * 2.4, 0.5 * math.sqrt(k)
				local x, y, z = ground(kit, { -1, -7 }, at[1] + math.cos(a) * out, at[2] + math.sin(a) * out)
				kit.rod({ x, y, z }, { x + 0.08 * math.cos(k), y + 0.28, z + 0.06 }, 0.025, if k % 2 == 0 then "straw" else "dry", true)
			end
		end
	end }

	made.blood = { at = RIVER, draw = function(kit: any) -- EXO 7:20
		local low = height(RIVER[1], RIVER[2])
		kit.add("Block", { 56, 0.1, 184 }, { 0, 0.04 - low, 0 }, "bloodRed")
		kit.add("Block", { 82, 0.1, 3.6 }, { -67, 0.82 - low, -46 }, "bloodRed")
		for i = 0, 11 do -- "the fish that was in the river died" (EXO 7:21)
			local z = -22 + i * 4 + kit.uneven(i)
			kit.ball({ 0.5, 0.16, 0.2 }, { shore(z) + 5.4 + 2 * kit.uneven(i * 3) - RIVER[1], 0.14 - low, z }, "fish")
		end
	end }
	made.well = { at = Plagues.DIG, draw = function(kit: any)
		named(kit, "After_pgdig", function()
			kit.add("Cylinder", { 1.5, 0.05, 1.5 }, { 0, 0.04, 0 }, "water")
			for k = 0, 9 do
				local a = k * math.pi / 5
				kit.ball({ 0.6, 0.35, 0.5 }, { math.cos(a) * 0.95, 0.08, math.sin(a) * 0.95 }, if k % 2 == 0 then "clod" else "ground")
			end
		end)
	end }

	local function homestuff(kit: any) -- a mat, a trough, beside the door
		local hx, hz = HOME[1] - CENTRE[1], HOME[2] - CENTRE[2]
		kit.add("Block", { 0.9, 0.07, 1.7 }, { hx - 2.6, 0.04, hz + 4 }, "reed")
		kit.add("Block", { 0.5, 0.12, 0.3 }, { hx - 2.6, 0.12, hz + 3.4 }, "cloth")
		kit.add("Block", { 1.1, 0.28, 0.55 }, { hx + 2.4, 0.36, hz + 4 }, "timber")
		kit.add("Block", { 0.95, 0.04, 0.42 }, { hx + 2.4, 0.5, hz + 4 }, "cloth")
		for _, side in { -0.4, 0.4 } do
			kit.add("Block", { 0.1, 0.3, 0.5 }, { hx + 2.4 + side, 0.12, hz + 4 }, "wood")
		end
	end
	made.home = { at = CENTRE, draw = homestuff }
	made.frogs = { at = CENTRE, draw = function(kit: any)
		for n, it in { { "pgfrogoven", 2, 31.2, 0.1, 0.5 }, { "pgfrogbed", -14.6, 16, 0.1, 0.5 }, { "pgfrogtrough", -9.6, 16, 0.5, 0.36 } } do
			named(kit, "Before_" .. it[1], function()
				for k = 0, 6 do
					local a = k * 2.4 + n
					frog(kit, (it[2] :: number) - CENTRE[1] + math.cos(a) * (it[5] :: number), it[4] :: number, (it[3] :: number) - CENTRE[2] + math.sin(a) * 0.4, k + n * 7)
				end
			end)
		end
		for k = 0, 29 do -- and everywhere else
			local a, out = k * 2.4, 2.4 + 3 * math.sqrt(k)
			local x, z = math.cos(a) * out * 1.3, math.sin(a) * out * 0.5
			if math.abs(z) < 6 then
				frog(kit, x, 0.02, z * 0.55, k + 40)
			end
		end
	end }
	made.heaps = { at = CENTRE, draw = function(kit: any)
		for n, at in { { -4, 18 }, { 6, 22 }, { -17, 21.6 } } do
			local x, z = at[1] - CENTRE[1], at[2] - CENTRE[2]
			named(kit, "Before_pgheap" .. n, function()
				for k = 0, 11 do
					local a = k * 2.4
					frog(kit, x + math.cos(a) * 0.5 * math.sqrt(k), 0.02, z + math.sin(a) * 0.45 * math.sqrt(k), k + n * 12, true)
				end
			end)
			named(kit, "After_pgheap" .. n, function()
				for k = 0, 17 do
					local a, out = k * 2.4, 0.62 * math.sqrt((k + 0.5) / 18)
					frog(kit, x + math.cos(a) * out, 0.62 * (1 - out / 0.7), z + math.sin(a) * out, k + n * 18, true)
				end
			end)
		end
	end }

	-- Swarm, Hailfall and Firefall are unseen boxes that small flying or falling
	-- things come from (server/BuildLands). All of it is past the border stones.
	made.flies = { at = FIELDS, draw = function(kit: any)
		for k = 0, 5 do
			kit.add("Block", { 16, 5, 24 }, { 12 - k % 2 * 18, 2.6, -26 + k // 2 * 26 }, "lurk", { name = "Swarm" })
		end
	end }
	made.locusts = { at = FIELDS, draw = function(kit: any)
		for k = 0, 5 do
			kit.add("Block", { 18, 14, 28 }, { 10 - k % 2 * 18, 7, -28 + k // 2 * 28 }, "hoof", { name = "Locusts" })
		end
		for k = 0, 90 do -- "they covered the face of the whole earth" (EXO 10:15)
			local x, y, z = ground(kit, FIELDS, -36.5 - (k * 7.3) % 34, -18 + (k * 11.7) % 74)
			kit.ball({ 0.16, 0.14, 0.4 }, { x, y + 0.1, z }, if k % 3 == 0 then "coatLight" else "coat")
		end
	end }
	made.darkness = { at = FIELDS, draw = function(kit: any) -- "even darkness which may be felt" (EXO 10:21)
		kit.add("Block", { 1, 60, 150 }, { 19, 28, 0 }, "pitch", { name = "Darkness" })
	end }
	made.hail = { at = FIELDS, draw = function(kit: any)
		for k = 0, 1 do
			kit.add("Block", { 22, 0.2, 90 }, { 10 - k * 22, 22, 0 }, "snow", { name = "Hailfall" })
		end
		kit.add("Block", { 40, 0.2, 80 }, { 0, 22, 0 }, "flameGlow", { name = "Firefall" })
		for k = 0, 11 do
			kit.ball({ 22, 6, 20 }, { 9 - k % 2 * 22, 25 + 2 * kit.uneven(k), -48 + k * 9 }, if k % 3 == 0 then "storm" else "nightCloud")
		end
		for k = 0, 60 do
			local x, y, z = ground(kit, FIELDS, -37 - (k * 7.3) % 36, -16 + (k * 11.7) % 70)
			kit.ball({ 0.26, 0.2, 0.26 }, { x, y + 0.08, z }, "snow")
		end
	end }

	made.passover = { at = { HOME[1], HOME[2] }, draw = function(kit: any)
		-- The bason and the hyssop stand at the door; only there is the blood seen.
		kit.add("Cylinder", { 0.5, 0.2, 0.5 }, { 1.6, 0.12, 3.7 }, "brickDark")
		kit.add("Cylinder", { 0.4, 0.02, 0.4 }, { 1.6, 0.23, 3.7 }, "bloodRed")
		for k = 0, 6 do
			kit.rod({ 1.9 + k * 0.03, 0.2, 3.7 }, { 1.8 + k * 0.06, 0.62, 3.6 + k * 0.04 }, 0.02, if k % 2 == 0 then "leaf" else "leafDark", true)
		end
		for n, x in { -0.66, 0.66 } do
			named(kit, "After_pgpost" .. n, function()
				kit.add("Block", { 0.22, 1.2, 0.05 }, { x, 1.25, 2.67 }, "bloodRed")
				kit.add("Block", { 0.12, 0.4, 0.05 }, { x + 0.03, 0.6, 2.67 }, "bloodRed")
			end)
		end
		named(kit, "After_pglintel", function()
			kit.add("Block", { 1.2, 0.2, 0.05 }, { 0, 2.08, 2.67 }, "bloodRed")
		end)
	end }
	made.hearth = { at = { -6.6, 17 }, draw = function(kit: any)
		for k = 0, 7 do
			local a = k * math.pi / 4
			kit.ball({ 0.3, 0.24, 0.3 }, { math.cos(a) * 0.6, 0.08, math.sin(a) * 0.6 }, "stoneDark")
		end
		named(kit, "After_pgfire", function()
			for k = 0, 3 do
				kit.rod({ -0.4, 0.12 + k * 0.07, -0.3 + k * 0.2 }, { 0.4, 0.14 + k * 0.07, 0.3 - k * 0.2 }, 0.06, "bark")
			end
			for k = 0, 8 do
				local out, tall = 0.1 * math.sqrt(k), 0.75 - 0.05 * k
				kit.ball({ 0.16, tall, 0.16 }, { math.cos(k * 2.4) * out, 0.3 + tall / 2, math.sin(k * 2.4) * out }, if k % 3 == 1 then "flameGlow" else "flameDeep")
			end
		end)
	end }
	return made
end

-- The room of EXO 12:8-11, seen only from inside: one lamp, a mat with the food
-- on it, and the door shut.
function Plagues.room(kit: any)
	local wide, deep, tall = 6.4, 5.6, 2.7
	kit.add("Block", { wide, 0.1, deep }, { 0, 0.02, 0 }, "clod", { collide = true })
	kit.add("Block", { wide + 0.4, 0.2, deep + 0.4 }, { 0, tall + 0.1, 0 }, "roofTan", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { wide, tall, 0.25 }, { 0, tall / 2, side * deep / 2 }, "plaster", { collide = true })
		kit.add("Block", { 0.25, tall, deep }, { side * wide / 2, tall / 2, 0 }, "brick", { collide = true })
	end
	kit.add("Block", { 1.1, 2, 0.1 }, { -1.4, 1, -deep / 2 + 0.17 }, "bark") -- the door, from within
	kit.add("Block", { 1.5, 0.2, 0.14 }, { -1.4, 2.08, -deep / 2 + 0.17 }, "timber")
	for _, x in { -2.06, -0.74 } do
		kit.add("Block", { 0.2, 2, 0.14 }, { x, 1, -deep / 2 + 0.17 }, "timber")
	end
	kit.add("Block", { 1.5, 0.1, 0.1 }, { -1.4, 1.1, -deep / 2 + 0.26 }, "wood") -- barred
	for k = -2, 2 do
		kit.rod({ k * 1.3, tall - 0.08, -deep / 2 }, { k * 1.3, tall - 0.08, deep / 2 }, 0.08, "wood")
	end
	kit.add("Block", { 2.2, 0.05, 1.5 }, { -0.2, 0.1, -0.4 }, "reed")
	kit.add("Cylinder", { 0.8, 0.08, 0.8 }, { -0.2, 0.17, -0.4 }, "brickDark")
	kit.ball({ 0.5, 0.2, 0.36 }, { -0.2, 0.26, -0.4 }, "barkDark") -- the roast meat
	for k = 0, 3 do
		kit.add("Cylinder", { 0.36, 0.03, 0.36 }, { 0.5 + 0.03 * k, 0.15 + k * 0.035, -0.2 }, "straw") -- flat, with no leaven
	end
	kit.ball({ 0.4, 0.14, 0.3 }, { -0.9, 0.19, -0.2 }, "leafDark")
	kit.add("Block", { 0.4, 0.7, 0.3 }, { 2.7, 0.4, 0.6 }, "brickDark")
	kit.add("Ball", { 0.16, 0.24, 0.16 }, { 2.7, 0.95, 0.6 }, "flameLight", { name = "Lamp" })
end

return Plagues
