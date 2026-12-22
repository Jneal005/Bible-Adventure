--!strict
-- How episode 61 (ACT 10, ACT 12:1-17) is acted out. In Acts 10 the player is one
-- of the "two of his household servants" Cornelius sends to Joppa (ACT 10:7),
-- unnamed in the text; their only words are the shared words of ACT 10:22. The
-- vision on the roof is a story picture: the sheet is seen let down above the
-- roof, and Peter is out of sight on it. When the Holy Ghost falls on the
-- household it is shown only as light and wind and voices praising; no figure is
-- drawn. Caesarea and Simon the tanner's house at Joppa are both on the new Roman
-- city land (Creative reconstruction). In Acts 12, years later, the player is one
-- of the many gathered praying in Mary's house in Jerusalem; James's death is the
-- verse text only, and Peter in prison is a story picture, with the angel as a
-- figure of light. God is not drawn.

local Kit = require("../StageKit")
local Colony = require("../Colony")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a household servant of Cornelius"
local SO, CO = "solomon", "colony"
local C, T = Colony.CORNELIUS, Colony.TANNER
local COURT = { C[1], C[2] + 7 }
local GATE = { T[1] + 7, T[2] - 6 }
local PALACE = { -28, -6 }
local HOUSE = { 22, 31 } -- Mary's house; its gate opens north
local STREETGATE = { 22, 24 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function household(): { any }
	return with(
		one(CO, "Cornelius", "cornelius", { COURT[1], COURT[2] - 1 }, { face = { COURT[1], COURT[2] + 4 } }),
		one(CO, "Roman", "soldier", { COURT[1] + 3, COURT[2] + 1 }, { face = COURT }),
		one(CO, "Householder", "servant2", { COURT[1] - 3, COURT[2] + 1 }, { face = COURT })
	)
end

return {
	s1_caesarea = {
		place = "colcornelius",
		as = SERVANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		cast = household(),
		when = {
			["ACT 10:1"] = { look(CO, COURT[1], COURT[2] - 1, 1.6, 6, 3) },
			["ACT 10:3"] = { look(CO, COURT[1], COURT[2] - 2, 2, 4, 3), cue("light", { light = "bright", fade = 1 }) },
			["ACT 10:7"] = { cue("light", { light = "day", fade = 3 }) },
		},
		before = {
			["ACT 10:3"] = steps(cue("people", { add = true, cast = { one(CO, "angel", "angel", { COURT[1], COURT[2] - 3 }, { face = COURT }) } })),
			["ACT 10:7"] = steps(cue("people", { cast = household(), afresh = true })),
		},
		beats = {
			[1] = steps(message("Caesarea", "Herod's new Roman port on the coast: a stone harbour, a theatre, temples, and soldiers' quarters. A centurion's house stands round its courtyard."), pause(3)),
			[3] = steps(
				goal("The household", { "household" }, {
					part("Take up a basket of bread", "do:colalms"),
					part("Give it out to the poor at the gate", "do:colpoor"),
					part("Set the courtyard ready for the ninth hour", "do:colmats"),
				}),
				pause(1)
			),
			[8] = steps(
				cue("people", { cast = with(one(CO, "Roman", "soldier", { COURT[1] + 3, COURT[2] + 2 }, { follow = 1 }), one(CO, "Householder", "servant2", { COURT[1] - 3, COURT[2] + 2 }, { follow = 2 })), afresh = true }),
				message("South to Joppa", "About thirty miles down the coast road, with the other servant and the soldier. (Joppa is drawn on the same city land.)"),
				goal("The coast road", nil, { walkTo("Go down the coast road to the tanner's house", "coljoppa", CO, { GATE[1] + 2, GATE[2] + 1 }, 4) }),
				pause(0.5)
			),
		},
	},

	s2_rooftop = {
		place = "coltanner",
		as = SERVANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		done = { "household" },
		cast = with(
			one(CO, "Roman", "soldier", { GATE[1] + 3, GATE[2] + 2 }, { face = GATE }),
			one(CO, "Householder", "servant2", { GATE[1] + 1, GATE[2] + 2.6 }, { face = GATE })
		),
		when = {
			["ACT 10:11"] = { look(CO, T[1], T[2], 7, 7, 4) },
			["ACT 10:16"] = { hide("colony_sheet", 2) },
		},
		before = {
			["ACT 10:21"] = steps(cue("people", { add = true, cast = { one(CO, "Simon", "peter", { T[1] + 4, T[2] - 1 }, { path = { { GATE[1] - 1, GATE[2] } }, pace = 0.5 }) } })),
		},
		beats = {
			[1] = steps(message("By the sea side", "Joppa: Simon the tanner's house by the shore, with its vats, a flat roof, and a stair up the outside wall."), pause(2)),
			[2] = steps(show("colony_sheet", 2), look(CO, T[1], T[2], 6, 8, 3), message("A story picture", "Up on the roof, where you cannot see: a great sheet let down, full of four-footed beasts, creeping things and birds."), pause(2)),
			[9] = steps(
				goal("At the gate", { "gate" }, { part("Knock and call: does Simon Peter lodge here?", "do:colknock2") }),
				pause(0.5)
			),
		},
	},

	s3_house = {
		place = "colcornelius",
		as = SERVANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		done = { "household", "gate" },
		cast = with(
			household(),
			one(CO, "Simon", "peter", { COURT[1], COURT[2] + 3 }, { face = { COURT[1], COURT[2] - 1 } })
		),
		crowds = { crowd("kinsmen", CO, { COURT[1], COURT[2] + 1 }, { COURT[1], COURT[2] + 3 }, 26, 5) },
		when = {
			["ACT 10:25"] = { cue("bow", { id = "cornelius", times = 1 }), look(CO, COURT[1], COURT[2] + 1, 1.4, 4, 3) },
			["ACT 10:34"] = { look(CO, COURT[1], COURT[2] + 3, 1.6, 5, 3) },
			["ACT 10:44"] = { cue("around", { around = "gale" }), cue("light", { light = "bright", fade = 1.5 }), cue("crowd", { id = "kinsmen", act = "sing" }) },
			["ACT 10:47"] = { cue("around", { around = "shore" }), cue("light", { light = "day", fade = 3 }) },
		},
		beats = {
			[8] = steps(cue("hear", { sound = "shout" }), message("All of us", "The whole household, you too, is caught up in it: joy, and voices praising God. Your own words are your own."), pause(3)),
		},
	},

	s4_prison = {
		place = "solmaster",
		as = "a young believer in Jerusalem, years later",
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		cast = with(one(SO, "MaryMark", "mary", { HOUSE[1] + 2, HOUSE[2] }, { face = HOUSE })),
		crowds = { crowd("praying", SO, { HOUSE[1], HOUSE[2] - 0.6 }, HOUSE, 22, 6, { act = "bow" }) },
		when = {
			["ACT 12:7"] = { cue("light", { light = "bright", fade = 0.5 }) },
			["ACT 12:10"] = { cue("hear", { sound = "shut" }) },
			["ACT 12:11"] = { cue("light", { light = "night", fade = 2 }) },
		},
		before = {
			["ACT 12:7"] = steps(cue("people", { add = true, cast = { one(SO, "angel", "angel", { PALACE[1] + 1.6, PALACE[2] + 1 }, { face = PALACE }) } })),
			["ACT 12:8"] = steps(cue("people", { cast = with(
				one(SO, "Simon", "peter", { PALACE[1], PALACE[2] + 1 }, { path = { { -30, 12 } }, pace = 0.5 }),
				one(SO, "angel", "angel", { PALACE[1] + 1.6, PALACE[2] + 1 }, { path = { { -28, 12 } }, pace = 0.5 }),
				one(SO, "Roman", "soldier1", { PALACE[1] - 1, PALACE[2] }, { lies = 1, face = PALACE }),
				one(SO, "Roman", "soldier2", { PALACE[1] + 1, PALACE[2] - 0.4 }, { lies = 1, face = PALACE })
			), afresh = true })),
			["ACT 12:11"] = steps(cue("people", { cast = with(one(SO, "Simon", "peter", { -30, 12 }, { face = { -30, 20 } })), afresh = true }), look(SO, -30, 12, 1.6, 5, 3)),
			["ACT 12:12"] = cut(with(one(SO, "MaryMark", "mary", { HOUSE[1] + 2, HOUSE[2] }, { face = HOUSE })), "solmaster", true, "night", "hush", {
				hide("solomon_palace", 0.2),
				cue("crowd", crowd("praying", SO, { HOUSE[1], HOUSE[2] - 0.6 }, HOUSE, 22, 6, { act = "bow" })),
			}),
		},
		beats = {
			[2] = steps(message("Only the words", "For ACT 12:2 only the words of the verse are shown."), pause(2)),
			[4] = steps(
				message("Years later", "Jerusalem, at Passover time. Many are gathered at Mary's house (she is John Mark's mother), praying all night long."),
				goal("Prayer was made", { "vigil" }, {
					part("Pray with them", "do:solprayer"),
					part("Keep the lamps filled", "do:solvigil"),
				}),
				pause(1)
			),
			[6] = steps(
				show("solomon_palace", 0.2),
				cut(with(
					one(SO, "Simon", "peter", { PALACE[1], PALACE[2] + 1 }, { lies = 1, face = { PALACE[1], PALACE[2] + 4 } }),
					one(SO, "Roman", "soldier1", { PALACE[1] - 1, PALACE[2] }, { face = PALACE }),
					one(SO, "Roman", "soldier2", { PALACE[1] + 1, PALACE[2] - 0.4 }, { face = PALACE }),
					one(SO, "Roman", "keeper", { PALACE[1], PALACE[2] + 5 }, { face = { PALACE[1], PALACE[2] + 8 } })
				), "solpalace", false, "night", "hush"),
				message("A story picture", "The prison: Peter asleep, chained, a soldier either side of him, and guards at the door."),
				pause(2)
			),
		},
	},

	s5_rhoda = {
		place = "solmaster",
		as = "a young believer in Jerusalem, years later",
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		done = { "vigil" },
		cast = with(
			one(SO, "MaryMark", "mary", { HOUSE[1] + 2, HOUSE[2] }, { face = HOUSE }),
			one(SO, "Rhoda", "rhoda", { STREETGATE[1] - 0.6, STREETGATE[2] + 1.6 }, { face = STREETGATE })
		),
		crowds = { crowd("praying", SO, { HOUSE[1], HOUSE[2] - 0.6 }, HOUSE, 22, 6) },
		when = {
			["ACT 12:13"] = { cue("hear", { sound = "tap" }) },
			["ACT 12:16"] = { cue("hear", { sound = "tap" }) },
		},
		before = {
			["ACT 12:14"] = steps(go("rhoda", { { HOUSE[1] - 1, HOUSE[2] - 1.6 } }, 1.6)),
		},
		beats = {
			[2] = steps(
				goal("The damsel", nil, { walkTo("Go to the door of the room where she is telling them", "solrhoda", SO, { HOUSE[1] - 1, HOUSE[2] - 3 }, 2.4) }),
				pause(0.5)
			),
			[5] = steps(
				message("Still knocking", "Past the people arguing in the hall, out to the gate."),
				goal("The gate", { "bar" }, { part("Lift the bar of the gate", "do:solgatebar") }),
				cue("people", { add = true, cast = { one(SO, "Simon", "peter", { STREETGATE[1], STREETGATE[2] - 0.4 }, { path = { { STREETGATE[1], STREETGATE[2] + 3 } }, pace = 0.5 }) } }),
				look(SO, STREETGATE[1], STREETGATE[2] + 2, 1.6, 4, 3),
				pause(2)
			),
		},
	},
} :: { [string]: any }
