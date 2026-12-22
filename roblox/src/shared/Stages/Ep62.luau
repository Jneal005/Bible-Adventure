--!strict
-- How episode 62 (ACT 13:1-4, ACT 16:9-40, ACT 17:16-34) is acted out. The player
-- is an added young member of the Philippian jailer's household, one of "all his
-- house" who believed (ACT 16:31-34); the text names none of them. The sending at
-- Antioch, Paul's vision in the night and Athens are story pictures. Antioch,
-- Philippi and Athens are all drawn on the Roman city land, and the river outside
-- Philippi is the river of the Damascus land (Creative reconstruction). The
-- beating is text only; the player sees only the two men brought in and later
-- washed, with no wounds shown. The earthquake shakes the prison and the lamp goes
-- out. God is not drawn.

local Kit = require("../StageKit")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local HOUSEHOLD = "a young member of the jailer's household"
local CO, DA = "colony", "damascus"
local JAIL = { -6, -44 }
local FORUM = { -10, 0 }
local LYDIA = { 16, 13 }
local RIVER = { -26, 0 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function jailed(standing: boolean): { any }
	local more = if standing then { face = { JAIL[1], JAIL[2] + 6 } } else { lies = 1, face = { JAIL[1], JAIL[2] + 6 } }
	return with(
		one(CO, "Paul", "paul", { JAIL[1] - 0.8, JAIL[2] - 0.6 }, more),
		one(CO, "Silas", "silas", { JAIL[1] + 0.8, JAIL[2] - 0.6 }, more)
	)
end

return {
	s1_sent = {
		place = "colgate",
		hold = true,
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(
			one(CO, "Barnabas", "barnabas", { 30, -2 }, { face = { 28, 1 } }),
			one(CO, "Saul", "saul", { 31.4, -0.6 }, { face = { 28, 1 } }),
			one(CO, "Teacher", "simeon", { 27, 1.4 }, { face = { 30, -1 } }),
			one(CO, "Ananias", "lucius", { 28.6, 2.6 }, { face = { 30, -1 } }),
			one(CO, "Disciple", "manaen", { 26.4, -1 }, { face = { 30, -1 } })
		),
		when = {
			["ACT 13:1"] = { look(CO, 29, 0, 1.6, 7, 3) },
			["ACT 13:3"] = { cue("bow", { id = "barnabas", times = 1 }), cue("bow", { id = "saul", times = 1 }) },
			["ACT 13:4"] = { go("barnabas", { { 60, 0 } }, 0.6, { gone = true }), go("saul", { { 61, 1 } }, 0.6, { gone = true }) },
		},
		beats = {
			[1] = steps(message("Antioch in Syria", "A great city with a long colonnaded street, and a church of Jews and Gentiles meeting in houses."), pause(3)),
			[2] = steps(message("A story picture", "Prophets and teachers, praying and fasting."), pause(2)),
			[6] = steps(look(CO, 0, 30, 6, 60, 4), message("Across the sea", "Years and many cities later, the story crosses the sea to Macedonia. The journeys between are in the journal and on the map."), pause(4)),
		},
	},

	s2_lydia = {
		place = "colprison",
		as = HOUSEHOLD,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(one(CO, "Jailer", "jailer", { 0, -38 }, { face = JAIL })),
		when = {
			["ACT 16:9"] = { cue("light", { light = "dream", fade = 2 }) },
			["ACT 16:10"] = { cue("light", { light = "day", fade = 2 }) },
		},
		before = {
			["ACT 16:9"] = cut(with(
				one(CO, "Paul", "paul", { -30, -2.6 }, { lies = 1, face = { -30, 4 } }),
				one(CO, "Traveller", "macedonian", { -30, 2 }, { face = { -30, -2.6 } })
			), "colananias", false, "night", "hush"),
			["ACT 16:13"] = cut(with(
				one(DA, "Lydia", "lydia", { RIVER[1] + 3, RIVER[2] + 1 }, { face = { RIVER[1] + 5, RIVER[2] - 1 } }),
				one(DA, "Townswoman", "woman1", { RIVER[1] + 3.6, RIVER[2] + 2.4 }, { face = { RIVER[1] + 5, RIVER[2] - 1 } }),
				one(DA, "Paul", "paul", { RIVER[1] + 5, RIVER[2] - 1 }, { face = { RIVER[1] + 3, RIVER[2] + 1 } }),
				one(DA, "Silas", "silas", { RIVER[1] + 6, RIVER[2] - 2 }, { face = { RIVER[1] + 3, RIVER[2] + 1 } })
			), "damgarden", true, "day", "stream"),
		},
		beats = {
			[3] = steps(
				cut(with(one(CO, "Jailer", "jailer", { 0, -38 }, { face = JAIL })), "colprison", true, "day", "city"),
				message("Philippi", "A Roman colony on the great road across Macedonia: a forum, a theatre on the hill, a river outside the gate, and the city jail, partly cut into the rock."),
				pause(3)
			),
			[4] = steps(
				goal("Errands", { "errands" }, {
					part("Buy oil in the forum", "do:colforum"),
					part("Fill the jail's lamps", "do:coljailoil"),
				}),
				cut({}, "damgarden", true, "day", "stream"),
				message("Down by the river", "Outside the gate, by the river, where women gather to pray on the sabbath."),
				pause(1)
			),
		},
	},

	s3_damsel = {
		place = "colgate",
		as = HOUSEHOLD,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "errands" },
		cast = with(
			one(CO, "Paul", "paul", { 10, 0 }, { face = { 0, 0 } }),
			one(CO, "Silas", "silas", { 11, 1.4 }, { face = { 0, 0 } }),
			one(CO, "Damsel", "damsel", { 7, 1.6 }, { face = { 10, 0 } })
		),
		crowds = { crowd("forum", CO, { FORUM[1] - 6, FORUM[2] }, { 10, 0 }, 60, 3) },
		when = {
			["ACT 16:16"] = { look(CO, 8, 0.6, 1.4, 5, 3) },
			["ACT 16:18"] = { look(CO, 7, 1.6, 1.2, 3, 3) },
			["ACT 16:22"] = { cue("crowd", { id = "forum", act = "shout" }), cue("hear", { sound = "shout" }) },
		},
		before = {
			["ACT 16:19"] = steps(cue("people", { add = true, cast = {
				one(CO, "Householder", "master1", { 0, -2 }, { path = { { 9, -0.6 } }, pace = 1 }),
				one(CO, "Pharisee", "master2", { -1, 2 }, { path = { { 9, 1.8 } }, pace = 1 }),
			} })),
			["ACT 16:20"] = steps(cue("people", { add = true, cast = {
				one(CO, "Magistrate", "magistrate1", { FORUM[1], FORUM[2] - 2 }, { face = { 10, 0 } }),
				one(CO, "Magistrate", "magistrate2", { FORUM[1] + 1.4, FORUM[2] - 2.6 }, { face = { 10, 0 } }),
			} }), look(CO, FORUM[1], FORUM[2], 1.6, 8, 3)),
		},
		beats = {
			[7] = steps(
				message("Text only", "The beating is given only in the words of the text, over the crowd in the forum."),
				pause(2),
				cut(with(
					one(CO, "Paul", "paul", { 0, -36 }, { path = { { JAIL[1] - 0.8, JAIL[2] - 0.6 } }, pace = 0.5 }),
					one(CO, "Silas", "silas", { 1, -36 }, { path = { { JAIL[1] + 0.8, JAIL[2] - 0.6 } }, pace = 0.5 }),
					one(CO, "Jailer", "jailer", { 2, -35 }, { path = { { JAIL[1] + 1, JAIL[2] + 2 } }, pace = 0.5 })
				), "colprison", true, "evening", "hush", { show("colony_prison", 0.2) }),
				message("The inner prison", "You watch the two men brought in and shut in the inner prison, their feet locked in wooden stocks."),
				pause(3)
			),
		},
	},

	s4_midnight = {
		place = "colprison",
		as = HOUSEHOLD,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "colony_prison" },
		done = { "errands" },
		cast = with(jailed(false), one(CO, "Jailer", "jailer", { 0, -38 }, { follow = 1 })),
		when = {
			["ACT 16:25"] = { cue("around", { around = "song" }), look(CO, JAIL[1], JAIL[2], 1.2, 5, 3) },
			["ACT 16:26"] = { cue("shake", { fade = 3, size = 1 }), cue("hear", { sound = "quake" }), cue("around", { around = "hush" }) },
			["ACT 16:29"] = { look(CO, -3, -38, 1.4, 4, 3) },
		},
		before = {
			["ACT 16:27"] = steps(cue("people", { cast = with(jailed(true), one(CO, "Jailer", "jailer", { -3, -38 }, { face = JAIL })), afresh = true })),
			["ACT 16:30"] = steps(cue("people", { cast = with(
				one(CO, "Paul", "paul", { -6.8, -38 }, { face = { -3, -38 } }),
				one(CO, "Silas", "silas", { -5.4, -37 }, { face = { -3, -38 } }),
				one(CO, "Jailer", "jailer", { -3, -38 }, { face = { -6, -38 } })
			), afresh = true }), cue("bow", { id = "jailer", times = 1 })),
		},
		beats = {
			[1] = steps(message("The inner prison", "A dark stone room, wooden stocks and a heavy door. The jailer's house is above it and beside it."), pause(2)),
			[2] = steps(
				goal("The night round", { "round" }, {
					part("Take up the jailer's lamp", "do:collamp"),
					part("Light his way along the cell doors", "do:colround"),
				}),
				pause(0.5)
			),
			[5] = steps(cue("light", { light = "night", fade = 0.2 }), message("Dark", "The ground shakes. Doors swing open, chains fall loose, and your lamp goes out."), pause(2)),
			[8] = steps(
				goal("A light", { "light" }, {
					part("Run for a light", "do:collight"),
					part("Bring it to him", "do:colbring"),
				}),
				pause(0.5)
			),
			[13] = steps(
				goal("The same hour", { "care" }, {
					part("Fill a basin", "do:colwater3"),
					part("Wash them", "do:colwash3"),
					part("Set food on the table", "do:coltable"),
				}),
				pause(1)
			),
		},
	},

	s5_morning = {
		place = "colprison",
		as = HOUSEHOLD,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "city",
		show = { "colony_prison" },
		done = { "errands", "round", "light", "care" },
		cast = with(
			one(CO, "Paul", "paul", { -6, -38 }, { face = { 0, -38 } }),
			one(CO, "Silas", "silas", { -5, -36.6 }, { face = { 0, -38 } }),
			one(CO, "Jailer", "jailer", { -2, -37 }, { face = { -6, -38 } })
		),
		when = {
			["ACT 16:35"] = { cue("light", { light = "day", fade = 6 }) },
		},
		before = {
			["ACT 16:35"] = steps(cue("people", { add = true, cast = { one(CO, "Roman", "serjeant1", { 4, -34 }, { face = { -2, -37 } }), one(CO, "Roman", "serjeant2", { 5, -35.4 }, { face = { -2, -37 } }) } })),
		},
		beats = {
			[5] = steps(
				cut(with(
					one(CO, "Lydia", "lydia", { LYDIA[1], LYDIA[2] - 4 }, { face = { LYDIA[1] + 4, LYDIA[2] - 6 } }),
					one(CO, "Paul", "paul", { LYDIA[1] + 2, LYDIA[2] - 5 }, { path = { { 40, 1 }, { 62, 0 } }, pace = 0.5, gone = true }),
					one(CO, "Silas", "silas", { LYDIA[1] + 3, LYDIA[2] - 6 }, { path = { { 41, -0.6 }, { 63, -0.6 } }, pace = 0.5, gone = true })
				), "collydia", true, "day", "city"),
				look(CO, 40, 0, 2, 16, 5),
				message("The road", "You watch Paul and Silas leave Lydia's house and walk away along the Roman road."),
				pause(3)
			),
		},
	},

	s6_athens = {
		place = "colathens",
		hold = true,
		land = CO,
		dark = true,
		rise = true,
		light = "bright",
		around = "city",
		show = { "colony_altars" },
		cast = with(
			one(CO, "Paul", "paul", { -34, 2 }, { face = { -32, -1 } }),
			one(CO, "Philosopher", "stoic", { -32, -1 }, { face = { -34, 2 } }),
			one(CO, "Philosopher", "epicurean", { -30.6, 0 }, { face = { -34, 2 } })
		),
		crowds = { crowd("athenians", CO, { -30, -2 }, { -34, 2 }, 30, 7) },
		when = {
			["ACT 17:16"] = { look(CO, -34, 7, 2, 10, 4) },
			["ACT 17:22"] = { look(CO, -34, 2, 1.6, 6, 3) },
		},
		beats = {
			[1] = steps(message("Athens", "Later, word comes back of Athens: the Acropolis above, temples and statues everywhere, the market where the philosophers talk, and the rocky hill of Mars."), pause(3)),
			[2] = steps(message("A story picture", "You only hear about this afterwards, so it is shown as a picture."), pause(2)),
			[7] = steps(
				look(CO, -40, 7, 1, 3, 2), look(CO, -36, 7.8, 1, 3, 2), look(CO, -32, 7, 1, 3, 2),
				look(CO, -32, 6.6, 0.7, 1.6, 4),
				message("Among the altars", "Altar after altar, and on one of them a plaque: TO THE UNKNOWN GOD."),
				pause(2)
			),
		},
	},
} :: { [string]: any }
