--!strict
-- How episode 31 (RUT 1-4) is acted out. The player is an added young gleaner of
-- Bethlehem, one of "the maidens" (RUT 2:8). The years in Moab and the road home
-- are watched from far off, as a story told later; the deaths are only read, over
-- three small stones. The threshing floor at night (RUT 3:6-15) is seen from a
-- distance under the stars, with the grain heap in front, and nothing added to
-- what the verses say. God is not drawn and does not speak in Ruth.

local Kit = require("../StageKit")
local Bethlehem = require("../Bethlehem")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local GLEANER = "the young gleaner"
local B, M = "bethlehem", "moabroad"
local GATE, WELL, HOME, FIELD, FLOOR = Bethlehem.GATE, Bethlehem.WELL, Bethlehem.HOME, Bethlehem.FIELD, Bethlehem.FLOOR

local function people(id: string, at: { number }, face: { number }, count: number, seed: number): any
	return { id = id, land = B, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.4, seed = seed }
end
-- Along the road from the east, toward the gate.
local ROAD = { { 60, 3 }, { 30, 3 }, { 4, 3.4 }, { -10, 4 } }
local REAP = { { 10, 22 }, { 36, 22 }, { 36, 26 }, { 10, 26 }, { 10, 30 }, { 36, 30 } }
local function reapers(): { any }
	local list = {}
	for i, who in { "Reaper1", "Reaper2", "Reaper3" } do
		local path = {}
		for k, at in REAP do
			path[k] = { at[1] - i * 1.6, at[2] + (i - 2) * 0.5 }
		end
		list[i] = one(B, who, "reaper" .. i, path[1], { path = path, pace = 0.35, loop = true })
	end
	return list
end
local function maidens(at: { number }): { any }
	return with(
		one(B, "Maiden1", "maiden1", at, { face = FIELD, says = says("Stay by us. The edges are ours to pick, and the master does not mind.") }),
		one(B, "Maiden2", "maiden2", { at[1] + 1.4, at[2] + 0.8 }, { face = FIELD })
	)
end
local ELDERS = {}
for k = 1, 10 do -- "ten men of the elders of the city" (RUT 4:2)
	local side = if k <= 5 then -1 else 1
	ELDERS[k] = one(B, if k % 2 == 0 then "Elder1" else "Elder2", "elder" .. k, { GATE[1] + 0.6 + (k % 2) * 0.5, side * (1.6 + ((k - 1) % 5) * 1.25) }, { face = { GATE[1] + 4, 0 } })
end

return {
	s1_moab = {
		place = "moabmark",
		hold = true,
		land = M,
		dark = true,
		rise = true,
		light = "dim",
		around = "wayside",
		cast = with(
			one(M, "Naomi", "naomi", { -57.6, 11.4 }, { face = { -60, 9 } }),
			one(M, "Ruth", "ruth", { -55.8, 12.6 }, { face = { -60, 9 } }),
			one(M, "Orpah", "orpah", { -55.4, 10.6 }, { face = { -60, 9 } })
		),
		when = {
			["RUT 1:3"] = { show("moabroad_markerone", 2), look(M, -60, 9, 0.6, 6, 2.5) },
			["RUT 1:5"] = { hide("moabroad_markerone", 0), show("moabroad_markerthree", 2), look(M, -60, 9, 0.6, 6, 2.5) },
			["RUT 1:14"] = { go("orpah", { { -40, 1.6 }, { -10, 1 }, { 30, 0.8 } }, 1.1) },
			["RUT 1:16"] = { look(M, -31.6, 2.4, 1.5, 4, 2) },
		},
		before = {
			["RUT 1:6"] = steps(
				cut(with(
					one(M, "Naomi", "naomi", { -36, 2 }, { path = { { -36, 2 }, { -62, 1 } }, pace = 0.6 }),
					one(M, "Ruth", "ruth", { -34.6, 3.2 }, { path = { { -34.6, 3.2 }, { -60.6, 2.2 } }, pace = 0.6 }),
					one(M, "Orpah", "orpah", { -34.4, 0.8 }, { path = { { -34.4, 0.8 }, { -60.4, -0.2 } }, pace = 0.6 })
				), "moabway", false, "dawn", "wayside", { show("moabroad_markerthree", 0) }),
				look(M, -40, 2, 1.4, 8, 2)
			),
			["RUT 1:8"] = steps(
				cue("people", { cast = with(
					one(M, "Naomi", "naomi", { -33, 2 }, { face = { -31.6, 3.6 } }),
					one(M, "Ruth", "ruth", { -31.6, 3.6 }, { face = { -33, 2 } }),
					one(M, "Orpah", "orpah", { -31.4, 1.2 }, { face = { -33, 2 } })
				), afresh = true }),
				look(M, -32, 2.2, 1.4, 5, 2)
			),
		},
		beats = {
			[1] = steps(
				message("Before Israel had a king", "This happened in the time of the judges, long before Israel had a king. The book of Judges ends with a sad line, kept in your journal (JDG 21:25). This is a gentler story from the same years."),
				pause(1)
			),
			[3] = steps(message("Three stones", "Ten years go by. You will not see what happened; there are only three small stones by the road, and one woman with her two daughters in law."), pause(3)),
			[8] = steps(message("Whither thou goest", "Ruth's words are kept in your journal. Naomi does not answer for a long time."), pause(3)),
		},
	},

	s2_return = {
		place = "bethwell",
		as = GLEANER,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "bethlehem_barley" },
		cast = with(
			one(B, "HebWoman1", "neighbour", { -22.6, 11.6 }, { face = WELL, says = says("Barley's nearly ready. My husband says three days. He always says three days.") }),
			one(B, "HebWoman2", "neighbour2", { -25.6, 7 }, { face = WELL }),
			one(B, "HebElder", "old", { GATE[1] + 0.6, -2 }, { face = { 0, 3 } })
		),
		crowds = { people("townsfolk", { -30, -8 }, { -24, 0 }, 24, 3) },
		when = {
			["RUT 1:19"] = { cue("crowd", { id = "townsfolk", at = { -6, 6 }, face = { -2, 3.4 } }), look(B, -2, 3.4, 1.5, 8, 2) },
			["RUT 1:20"] = { look(B, -2, 3.4, 1.4, 4, 2) },
			["RUT 1:22"] = { look(B, FIELD[1], FIELD[2], 1, 10, 3) },
		},
		beats = {
			[1] = steps(message("Beth-lehem in Judah", "A small town on its hill, with terraces of barley below. It is early spring, and the barley is turning gold."), pause(1)),
			[2] = steps(
				goal("Morning at the well", { "well" }, { part("Draw water at the well", "do:bethdraw") }),
				cue("people", { add = true, cast = {
					one(B, "Naomi", "naomi", ROAD[1], { path = ROAD, pace = 1 }),
					one(B, "Ruth", "ruth", { 61.6, 4.4 }, { path = { { 61.6, 4.4 }, { 31.6, 4.4 }, { 5.6, 4.8 }, { -8.6, 5.4 } }, pace = 1 }),
				} }),
				message("Two women on the road", "Two women are coming up the road from the east, slowly, covered in dust. One of the older women at the well puts her jar down and stares."),
				goal("Who are they?", nil, { walkTo("Go down to the road with the women of the town", "bethmeet", B, { -6, 4 }, 5) }),
				pause(2)
			),
		},
	},

	s3_field = {
		place = "bethfield",
		as = GLEANER,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		show = { "bethlehem_barley" },
		done = { "well" },
		cast = with(
			reapers(),
			one(B, "Overseer", "overseer", { 4, 20 }, { face = FIELD }),
			one(B, "RuthGleaning", "ruth", { 2.4, 18.6 }, { face = FIELD }),
			maidens({ 5.6, 21 })
		),
		when = {
			["RUT 2:4"] = { go("boaz", { { 0, 8 }, { 4, 18.6 } }, 1.2), look(B, 4, 18.6, 1.5, 8, 2) },
			["RUT 2:5"] = { look(B, 4, 20, 1.5, 6, 2) },
			["RUT 2:10"] = { look(B, 6, 22, 1, 5, 2) },
			["RUT 2:12"] = { look(B, 4, 18.6, 1.6, 5, 2) },
		},
		before = {
			["RUT 2:4"] = steps(cue("people", { add = true, cast = { one(B, "Boaz", "boaz", { -16, 3 }, { face = { 0, 10 } }) } }), pause(1)),
			["RUT 2:15"] = cut(with(
				reapers(),
				one(B, "Boaz", "boaz", { 6, 20 }, { face = { 16, 24 } }),
				one(B, "Overseer", "overseer", { 7.4, 21 }, { face = { 6, 20 } }),
				one(B, "RuthGleaning", "ruth", { 24, 30 }, { face = FIELD }),
				maidens({ 21, 28 })
			), "bethfield", true, "day", "work"),
			["RUT 2:18"] = cut(with(
				one(B, "Naomi", "naomi", { HOME[1] + 0.6, HOME[2] + 2.4 }, { face = { -22, -11 } }),
				one(B, "RuthGleaning", "ruth", { -23.4, -11.4 }, { face = { HOME[1] + 0.6, HOME[2] + 2.4 } })
			), "bethhome", true, "evening", "city"),
		},
		beats = {
			[2] = steps(
				message("The edges of the field", "The law says the corners of a field are not reaped, and what falls is not picked up again: they are left for the poor and the stranger (Leviticus 19:9-10, in your journal)."),
				goal("Gleaning", { "glean" }, {
					part("Show the stranger where to begin", "do:bethshow"),
					all("Pick up the stalks the reapers drop", { "do:bethglean1", "do:bethglean2", "do:bethglean3", "do:bethglean4" }),
				}),
				pause(1)
			),
			[10] = steps(
				cut(with(
					one(B, "Boaz", "boaz", { 15.6, 41.4 }, { face = { 13, 40.6 } }),
					one(B, "RuthGleaning", "ruth", { 13.4, 39.2 }, { face = { 15.6, 41.4 } }),
					one(B, "Reaper1", "reaper1", { 10.4, 42.4 }, { face = { 13, 40.6 } }),
					one(B, "Reaper2", "reaper2", { 11.2, 39.4 }, { face = { 13, 40.6 } }),
					one(B, "Maiden2", "maiden2", { 14, 43 }, { face = { 13, 40.6 } })
				), "bethmeal", true, "day", "work"),
				goal("Midday, in the shade", { "meal" }, { part("Dip your bread, and pass the bowl along", "do:bethbowl") }),
				pause(2)
			),
			[12] = steps(
				look(B, 24, 30, 1, 6, 2),
				message("On purpose", "Two of the young men are dropping whole handfuls near her, and walking on as if nothing fell."),
				goal("A handful", { "handful" }, { part("Let a handful fall near her too", "do:bethdrop") }),
				pause(1)
			),
			[14] = steps(
				cue("light", { light = "evening", fade = 4 }),
				goal("Until even", { "thresh" }, {
					part("Beat out the gleaned barley with a stick", "do:bethbeat"),
					part("Toss it up, so the wind takes the chaff", "do:bethwinnow"),
				}),
				message("About an ephah", "A heap you could hardly carry, from one woman, from the edges of one field, in one day."),
				pause(2)
			),
			[17] = steps(
				cut(maidens({ 6, 21 }), "bethfield", true, "day", "work", { show("bethlehem_barley", 0) }),
				message("Weeks go by", "Day after day in the same field, beside the same maidens, and Ruth with them."),
				pause(3),
				hide("bethlehem_barley", 2),
				show("bethlehem_wheat", 2),
				look(B, FIELD[1], FIELD[2], 1, 10, 3),
				message("Wheat harvest", "The barley is all in. Now it is the wheat, taller and paler. Then that is in too."),
				pause(3)
			),
		},
	},

	s4_floor = {
		place = "bethhome",
		as = GLEANER,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		show = { "bethlehem_wheat" },
		done = { "well", "glean", "meal", "handful", "thresh" },
		cast = with(
			one(B, "Naomi", "naomi", { HOME[1] + 0.6, HOME[2] + 2.4 }, { face = { -24.4, -12 } }),
			one(B, "Ruth", "ruth", { -24.4, -12 }, { face = { HOME[1] + 0.6, HOME[2] + 2.4 } })
		),
		when = {
			["RUT 3:1"] = { look(B, HOME[1] + 0.6, HOME[2] + 2.4, 1.4, 5, 2) },
			["RUT 3:8"] = { look(B, FLOOR[1] + 1.6, FLOOR[2] + 1.4, 0.6, 10, 3) },
			["RUT 3:15"] = { look(B, FLOOR[1], FLOOR[2], 0.8, 10, 2) },
			["RUT 3:16"] = { look(B, HOME[1] + 0.6, HOME[2] + 2.4, 1.4, 5, 2) },
		},
		before = {
			["RUT 3:6"] = cut({}, "bethfar", false, "night", "hush", { show("bethlehem_heap", 0) }),
			["RUT 3:16"] = cut(with(
				one(B, "Naomi", "naomi", { HOME[1] + 0.6, HOME[2] + 2.4 }, { face = { -24.4, -12 } }),
				one(B, "Ruth", "ruth", { -24.4, -12 }, { face = { HOME[1] + 0.6, HOME[2] + 2.4 } })
			), "bethhome", true, "dawn", "city"),
		},
		beats = {
			[2] = steps(
				cut(with(
					one(B, "Boaz", "boaz", { FLOOR[1] - 1.6, FLOOR[2] + 1.6 }, { face = FLOOR }),
					one(B, "Reaper1", "reaper1", { FLOOR[1] + 2.2, FLOOR[2] - 1 }, { face = FLOOR }),
					one(B, "Reaper3", "reaper3", { FLOOR[1] - 0.4, FLOOR[2] - 2.6 }, { face = FLOOR })
				), "bethfloor", true, "sunset", "wayside", { show("bethlehem_heap", 0) }),
				goal("The evening wind", { "floor" }, { part("Toss the barley up into the wind, with the men", "do:bethfloorwork") }),
				message("Home before dark", "The wind drops. Someone says you have done enough, and should go home before it is dark. You go."),
				pause(2)
			),
			[4] = steps(message("From far off", "The night is quiet, under the stars, and you see it only from far away, with the heap of grain in front. The words are the Bible's own."), pause(2)),
		},
	},

	s5_gate = {
		place = "bethgate",
		as = GLEANER,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "bethlehem_wheat" },
		done = { "well", "glean", "meal", "handful", "thresh", "floor" },
		cast = with(
			one(B, "Boaz", "boaz", { GATE[1] + 1.8, 0.4 }, { face = { GATE[1] + 5, 0 } }),
			one(B, "Maiden1", "maiden1", { -22, 6.4 }, { face = GATE, says = says("Something is happening at the gate. Come on, you can see from here if you stand on the step.") })
		),
		crowds = { people("gate", { -24, 2 }, GATE, 40, 6) },
		when = {
			["RUT 4:1"] = { go("kinsman", { { -10, 3 }, { GATE[1] + 4.4, 0.6 } }, 1.1), look(B, GATE[1] + 2, 0, 1.4, 8, 2) },
			["RUT 4:2"] = { cue("people", { add = true, cast = ELDERS }), look(B, GATE[1] + 1, 0, 1.2, 8, 2) },
			["RUT 4:6"] = { look(B, GATE[1] + 4.4, 0.6, 1.4, 4, 2) },
			["RUT 4:8"] = { show("bethlehem_shoe", 1), look(B, GATE[1] + 1.6, 0.6, 0.9, 2, 2.5) },
			["RUT 4:11"] = { cue("crowd", { id = "gate", act = "shout" }), cue("hear", { sound = "shout" }) },
		},
		before = {
			["RUT 4:1"] = steps(cue("people", { add = true, cast = { one(B, "Kinsman", "kinsman", { 10, 3 }, { face = { -30, 0 } }) } }), pause(1)),
			["RUT 4:11"] = steps(goal("The people answer", { "witness" }, { part("Say it, with all the people in the gate", "do:bethwitness") })),
		},
		beats = {
			[1] = steps(goal("At the gate", nil, { walkTo("Squeeze in through the crowd to see", "bethcrowd", B, { GATE[1] + 9, 2 }, 4) }), pause(1)),
			[6] = steps(message("The shoe", "He bends down, unties it, and holds it out. That is all. Everyone who saw it can say what was agreed."), pause(3)),
			[9] = steps(message("Witnesses", "Your voice was one of all of them. If anyone ever asks, you were there."), pause(2)),
		},
	},

	s6_obed = {
		place = "bethhome",
		as = GLEANER,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "well", "glean", "meal", "handful", "thresh", "floor", "witness" },
		cast = with(
			one(B, "NaomiBaby", "naomi", { HOME[1] + 0.6, HOME[2] + 2.4 }, { face = { -22, -11 } }),
			one(B, "HebWoman1", "neighbour", { -23.6, -13.4 }, { face = { HOME[1] + 0.6, HOME[2] + 2.4 } }),
			one(B, "HebWoman2", "neighbour2", { -24.6, -10.6 }, { face = { HOME[1] + 0.6, HOME[2] + 2.4 } })
		),
		when = {
			["RUT 4:14"] = { look(B, HOME[1] + 0.6, HOME[2] + 2.4, 1.2, 5, 2) },
			["RUT 4:17"] = { look(B, HOME[1] + 0.6, HOME[2] + 2.4, 1.1, 3, 2) },
		},
		beats = {
			[4] = steps(
				goal("In the sun", { "cup" }, {
					part("Fill a cup at the well", "do:bethfill"),
					part("Bring Naomi the water", "do:bethnaomi"),
				}),
				pause(1)
			),
			[6] = steps(
				message("The family tree", "Pharez, Hezron, Ram, Amminadab, Nahshon, Salmon, Boaz, Obed, Jesse..."),
				pause(3),
				message("And then", "David. The shepherd boy who will be king. His great-grandmother came from Moab, with nothing."),
				pause(4)
			),
		},
	},
} :: { [string]: any }
