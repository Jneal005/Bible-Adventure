--!strict
-- How episode 40 (1KI 17-19) is acted out. The player is an added young servant in
-- Obadiah's house. The ravens at Cherith and the widow of Zarephath are cutaways;
-- the widow's son is only carried upstairs and brought down alive. At Carmel the
-- bullocks are already laid out as meat; the player carries the twelve stones,
-- digs the trench, pours the water three times, and says the people's words with
-- them. The fire is flame on the altar, nothing more. 1KI 18:40 is text only over
-- a far view of the Kishon. At Horeb the wind, the earthquake and the fire are
-- effects, and the still small voice is text. God is not drawn.

local Kit = require("../StageKit")
local Samaria = require("../Samaria")
local Carmel = require("../Carmel")

local one, with, goal, part, walkTo, message, all = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a servant in Obadiah's house"
local SA, CA, SI = "samaria", "carmel", "sinai"
local OBADIAH, GATE, CAVE1, CAVE2, CHERITH, WIDOW, CITY = Samaria.OBADIAH, Samaria.GATE, Samaria.CAVE1, Samaria.CAVE2, Samaria.CHERITH, Samaria.WIDOW, Samaria.CITY
local TOP, BAAL, ALTAR, LOOK, FOOT = Carmel.TOP, Carmel.BAAL, Carmel.ALTAR, Carmel.LOOK, Carmel.FOOT

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function watchmen(): { any }
	local list = {}
	local rounds = {
		{ { 0, -24 }, { -20, -30 }, { -30, -22 }, { -10, -16 }, { 0, -24 } },
		{ { -46, -36 }, { -56, -44 }, { -48, -30 }, { -46, -36 } },
	}
	for i, round in rounds do
		list[i] = one(SA, "KingsGuard", "watch" .. i, round[1], { path = round, pace = 0.8, loop = true })
	end
	return list
end
local STOOD = { ALTAR[1], ALTAR[2] + 3 } -- where Elijah stands by the altar
local MOUNT = with(
	one(CA, "Elijah", "elijah", { TOP[1], TOP[2] + 2 }, { face = { TOP[1], TOP[2] + 10 } }),
	one(CA, "BaalProphet1", "baal1", { BAAL[1] - 1.6, BAAL[2] + 2 }, { face = BAAL }),
	one(CA, "BaalProphet2", "baal2", { BAAL[1] + 1.6, BAAL[2] + 2 }, { face = BAAL }),
	one(CA, "Ahab", "ahab", { TOP[1] + 12, TOP[2] + 8 }, { face = TOP })
)

return {
	s1_drought = {
		place = "samfields",
		hold = true,
		land = SA,
		dark = true,
		rise = true,
		light = "bright",
		around = "wayside",
		cast = with(one(SA, "Elijah", "elijah", { GATE[1] - 4, GATE[2] + 2 }, { face = { GATE[1] + 4, GATE[2] - 2 } }), one(SA, "Ahab", "ahab", { GATE[1] + 2, GATE[2] - 1 }, { face = { GATE[1] - 4, GATE[2] + 2 } })),
		when = {
			["1KI 17:1"] = { look(SA, GATE[1] - 1, GATE[2], 1.6, 6, 2) },
			["1KI 17:8"] = { look(SA, WIDOW[1], WIDOW[2], 1.6, 8, 2) },
			["1KI 17:22"] = { look(SA, WIDOW[1], WIDOW[2], 1.6, 5, 2) },
		},
		before = {
			["1KI 17:2"] = cut(with(
				one(SA, "Elijah", "elijah", { CHERITH[1] + 2, CHERITH[2] - 2 }, { face = CHERITH }),
				{ one(SA, "raven", "raven1", { CHERITH[1] - 10, CHERITH[2] - 8 }, { path = { { CHERITH[1] + 1, CHERITH[2] - 1 } }, pace = 3 }), one(SA, "raven", "raven2", { CHERITH[1] - 14, CHERITH[2] - 4 }, { path = { { CHERITH[1] + 3, CHERITH[2] - 1 } }, pace = 3 }) }
			), "samcherith", false, "dawn", "stream", { show("samaria_cherith", 0) }),
			["1KI 17:8"] = cut(with(
				one(SA, "Elijah", "elijah", { WIDOW[1] - 4, WIDOW[2] - 4 }, { face = WIDOW }),
				one(SA, "WidowZarephath", "widow", { WIDOW[1] - 1, WIDOW[2] - 3 }, { face = { WIDOW[1] - 4, WIDOW[2] - 4 } }),
				one(SA, "WidowSon", "son", { WIDOW[1] + 1, WIDOW[2] - 3 }, { face = { WIDOW[1] - 4, WIDOW[2] - 4 } })
			), "samwidow", false, "day", "wayside", { hide("samaria_cherith", 0) }),
			["1KI 17:19"] = steps(cue("people", { cast = with(
				one(SA, "Elijah", "elijah", { WIDOW[1] - 2.6, WIDOW[2] - 1.4 }, { path = { { WIDOW[1] - 2.6, WIDOW[2] + 1.4 } }, pace = 0.5, gone = true }),
				one(SA, "WidowZarephath", "widow", { WIDOW[1] - 1, WIDOW[2] - 3.4 }, { face = WIDOW })
			), afresh = true })),
			["1KI 17:22"] = steps(cue("people", { cast = with(
				one(SA, "Elijah", "elijah", { WIDOW[1] - 2.6, WIDOW[2] - 2 }, { face = { WIDOW[1] - 1, WIDOW[2] - 3.4 } }),
				one(SA, "WidowSon", "son", { WIDOW[1] - 1.8, WIDOW[2] - 2.6 }, { face = { WIDOW[1] - 1, WIDOW[2] - 3.4 } }),
				one(SA, "WidowZarephath", "widow", { WIDOW[1] - 1, WIDOW[2] - 3.4 }, { face = { WIDOW[1] - 1.8, WIDOW[2] - 2.6 } })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("Ahab and Jezebel", "Ahab king of Israel married Jezebel and served Baal. Saved to your journal."), pause(3)),
			[4] = steps(message("The brook", "Ravens come down with bread and meat, morning and evening. Then, day by day, the brook shrinks to a line of dry stones."), hide("samaria_cherith", 3), pause(3)),
			[10] = steps(message("Upstairs, and down again", "Elijah carried him up to the loft. He brings him down alive."), pause(2)),
		},
	},

	s2_caves = {
		place = "samhouse",
		as = SERVANT,
		wear = "own",
		land = SA,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		cast = with(one(SA, "Obadiah", "obadiah", { OBADIAH[1] - 1, OBADIAH[2] + 3 }, { face = { OBADIAH[1] - 4, OBADIAH[2] + 4 } }), watchmen()),
		when = {
			["1KI 18:1"] = { look(SA, CITY[1], CITY[2], 2, 26, 3) },
			["1KI 18:7"] = { look(SA, -4, -38, 1.6, 6, 2) },
			["1KI 18:17"] = { look(SA, GATE[1], GATE[2], 1.6, 6, 2) },
		},
		before = {
			["1KI 18:5"] = steps(cue("light", { light = "bright", fade = 3 }), cue("people", { cast = with(one(SA, "Obadiah", "obadiah", { -16, -18 }, { follow = 1 })), afresh = true })),
			["1KI 18:7"] = steps(cue("people", { add = true, cast = { one(SA, "Elijah", "elijah", { -8, -36 }, { face = { -4, -40 } }) } })),
			["1KI 18:17"] = cut(with(
				one(SA, "Elijah", "elijah", { GATE[1] - 4, GATE[2] + 2 }, { face = { GATE[1] + 2, GATE[2] - 1 } }),
				one(SA, "Ahab", "ahab", { GATE[1] + 2, GATE[2] - 1 }, { face = { GATE[1] - 4, GATE[2] + 2 } }),
				one(SA, "Obadiah", "obadiah", { GATE[1] + 3, GATE[2] + 2 }, { face = { GATE[1] - 4, GATE[2] + 2 } })
			), "samgate", true, "day", "wayside"),
		},
		beats = {
			[1] = steps(message("The third year", "Cracked fields, empty cisterns, thin animals. Obadiah's house stands near the king's."), pause(2)),
			[3] = steps(
				message("By night", "Bread and water for the men hidden in the caves. Keep clear of the queen's watchmen."),
				goal("By fifty in a cave", { "caves" }, {
					part("Take the bread from the storeroom", "do:sambread"),
					part("Leave it at the first cave", "do:samcave1"),
					part("Fill a water skin", "do:samskin"),
					part("Leave it at the second cave", "do:samcave2"),
				}),
				pause(1)
			),
			[5] = steps(
				goal("Grass for the horses", { "springs" }, {
					part("Search the first spring", "do:samspring1"),
					part("Search the brook bed", "do:samspring2"),
					part("Search the last spring", "do:samspring3"),
				}),
				pause(1)
			),
		},
	},

	s3_carmel = {
		place = "cartop",
		as = SERVANT,
		wear = "own",
		land = CA,
		dark = true,
		rise = true,
		light = "bright",
		around = "camp",
		show = { "carmel_baalwood" },
		cast = MOUNT,
		crowds = { crowd("people", CA, { TOP[1], TOP[2] + 14 }, TOP, 150, 4) },
		when = {
			["1KI 18:20"] = { look(CA, TOP[1], TOP[2], 2, 26, 3) },
			["1KI 18:21"] = { look(CA, TOP[1], TOP[2] + 2, 1.6, 5, 2) },
			["1KI 18:25"] = { look(CA, BAAL[1], BAAL[2], 1.6, 8, 2) },
			["1KI 18:30"] = { go("elijah", { STOOD }, 1), look(CA, ALTAR[1], ALTAR[2], 1.4, 6, 2) },
			["1KI 18:36"] = { look(CA, STOOD[1], STOOD[2], 1.6, 5, 2) },
			["1KI 18:38"] = { look(CA, ALTAR[1], ALTAR[2], 2.4, 10, 3) },
			["1KI 18:40"] = { look(CA, 80, 10, 1, 40, 4) },
		},
		before = {
			["1KI 18:26"] = steps(cue("people", { cast = with(
				one(CA, "Elijah", "elijah", { TOP[1], TOP[2] + 2 }, { face = BAAL }),
				one(CA, "BaalProphet1", "baal1", { BAAL[1] - 1.6, BAAL[2] + 2 }, { path = { { BAAL[1] - 1.6, BAAL[2] + 2 }, { BAAL[1], BAAL[2] - 2 }, { BAAL[1] + 1.6, BAAL[2] + 2 }, { BAAL[1] - 1.6, BAAL[2] + 2 } }, pace = 2, loop = true }),
				one(CA, "BaalProphet2", "baal2", { BAAL[1] + 1.6, BAAL[2] + 2 }, { path = { { BAAL[1] + 1.6, BAAL[2] + 2 }, { BAAL[1] - 1.6, BAAL[2] + 2 }, { BAAL[1], BAAL[2] - 2 }, { BAAL[1] + 1.6, BAAL[2] + 2 } }, pace = 2, loop = true }),
				one(CA, "Ahab", "ahab", { TOP[1] + 12, TOP[2] + 8 }, { face = TOP })
			), afresh = true }), cue("hear", { sound = "shout" })),
			["1KI 18:29"] = steps(cue("light", { light = "evening", fade = 6 })),
			["1KI 18:38"] = steps(cue("hear", { sound = "thunder" }), show("carmel_fire", 0.3), cue("shake", { fade = 1, size = 0.5 })),
			["1KI 18:39"] = steps(hide("carmel_fire", 2), hide("carmel_wet", 0), show("carmel_burnt", 0.5), cue("crowd", { id = "people", act = "bow" })),
		},
		beats = {
			[1] = steps(message("Mount Carmel", "A long ridge: the sea shining to the west, and far below to the east the valley of Jezreel and the brook Kishon."), pause(2)),
			[6] = steps(message("All morning", "They leap about their altar and shout. The meat lies on the wood, untouched by fire."), pause(3)),
			[9] = steps(
				goal("Twelve stones", { "stones", "trench" }, {
					all("Carry the twelve stones to the altar", { "do:carstone1", "do:carstone2", "do:carstone3", "do:carstone4", "do:carstone5", "do:carstone6", "do:carstone7", "do:carstone8", "do:carstone9", "do:carstone10", "do:carstone11", "do:carstone12" }),
					part("Dig the trench round it", "do:cartrench"),
				}),
				show("carmel_altar", 1),
				pause(1)
			),
			[11] = steps(
				goal("Four barrels, three times", { "barrels" }, {
					part("Fill at the spring", "do:carfill1"),
					part("Pour on the wood", "do:carpour1"),
					part("Fill again", "do:carfill2"),
					part("Pour a second time", "do:carpour2"),
					part("Fill a third time", "do:carfill3"),
					part("Pour a third time", "do:carpour3"),
				}),
				show("carmel_wet", 1),
				pause(1)
			),
			[15] = steps(
				goal("With all the people", { "say" }, { part("Say it with them", "do:carsay") }),
				pause(0.5)
			),
			[17] = steps(message("Far below", "Nothing is shown. The brook Kishon, far down in the valley."), pause(3)),
		},
	},

	s4_rain = {
		place = "carlook",
		as = SERVANT,
		wear = "own",
		land = CA,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = { "carmel_burnt" },
		done = { "stones", "trench", "barrels", "say" },
		cast = with(one(CA, "Elijah", "elijah", { LOOK[1] + 4, LOOK[2] + 1 }, { lies = 1, face = { LOOK[1] - 4, LOOK[2] } })),
		when = {
			["1KI 18:45"] = { cue("weather", { weather = "heavy" }), cue("light", { light = "storm", fade = 4 }), cue("hear", { sound = "thunder" }) },
		},
		beats = {
			[2] = steps(
				goal("Toward the sea", { "sky" }, { part("Watch the western sky", "do:carsky") }),
				pause(1)
			),
			[4] = steps(
				cue("people", { add = true, cast = {
					one(CA, "Elijah", "elijah", { LOOK[1] + 6, LOOK[2] + 2 }, { path = { { 0, 12 }, FOOT }, pace = 4, gone = true }),
					one(CA, "chariot", "chariot", { 10, 14 }, { path = { FOOT }, pace = 2.4, gone = true }),
				} }),
				goal("Down the mountain", nil, { walkTo("Run down the mountain in the rain", "carrun", CA, FOOT, 6) }),
				pause(1)
			),
		},
	},

	s5_horeb = {
		place = "samhouse",
		hold = true,
		land = SA,
		dark = true,
		rise = true,
		light = "storm",
		around = "rain",
		done = { "caves", "springs" },
		cast = with(one(SA, "Obadiah", "obadiah", { OBADIAH[1] - 1, OBADIAH[2] + 3 }, { face = { OBADIAH[1] - 4, OBADIAH[2] + 4 } })),
		when = {
			["1KI 19:1"] = { look(SA, OBADIAH[1] - 1, OBADIAH[2] + 3, 1.6, 5, 2) },
			["1KI 19:11"] = { cue("weather", { weather = "heavy" }), cue("hear", { sound = "wings" }) },
			["1KI 19:12"] = { cue("weather", {}), cue("shake", { fade = 1.5, size = 0.6 }), cue("light", { light = "dawn", fade = 5 }) },
		},
		before = {
			["1KI 19:4"] = cut(with(one(SI, "Elijah", "elijah", { -4, 20 }, { lies = 1, face = { 0, 14 } })), "mntcamp", false, "bright", "far", { cue("weather", {}) }),
			["1KI 19:9"] = cut(with(one(SI, "Elijah", "elijah", { -3, -18 }, { face = { 0, -60 } })), "mntfoot", false, "dim", "hush"),
		},
		beats = {
			[2] = steps(message("Only heard of", "In Obadiah's house you hear what the queen has sworn. Elijah is gone. Everything after this you only hear of."), pause(3)),
			[9] = steps(
				cut(with(one(SA, "Obadiah", "obadiah", { OBADIAH[1] - 1, OBADIAH[2] + 3 }, { face = { 0, 0 } })), "samfields", true, "cool", "rain", { cue("weather", { weather = "rain" }) }),
				message("Seven thousand", "Rain on the fields at last. Saved to your journal: the LORD has left seven thousand in Israel who have not bowed to Baal."),
				pause(4)
			),
		},
	},
} :: { [string]: any }
