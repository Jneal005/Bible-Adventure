--!strict
-- How episode 59 (ACT 3:1-10, ACT 4:1-31, ACT 6:8-8:4, ACT 8:26-40) is acted out.
-- The player is an added young believer in Jerusalem who sees the lame man
-- healed, waits in the house while Peter and John are before the council, and is
-- among those scattered abroad. The council and the desert road to Gaza are story
-- pictures, because the text names who was there. Stephen's death is shown with
-- care: the camera stays on his face looking up and on the young man Saul with the
-- coats, and no stone is ever shown. The Spirit is shown only as wind and light.
-- ACT 8:37 is shown as printed in the KJV, with no comment. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local BELIEVER = "a young believer in Jerusalem"
local SO, BN, WL = "solomon", "benjamin", "wilds"
local GATE = { 40, -12 } -- the gate called Beautiful, into the court
local UPPER = { 0, 40 }
local COUNCIL = { -28, -6 }
local OUTSIDE = { -56, 12 } -- by the old quarry, outside the city
local ROAD = { 0, -10 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function room(): { any }
	local cast = {}
	local names = { "Simon", "JohnApostle", "James", "Andrew", "Thomas", "Stephen", "Philip", "Disciple", "Disciple", "Townswoman", "Mary" }
	for i, name in names do
		local side = if i % 2 == 0 then 1 else -1
		local k = (i - 1) // 2
		table.insert(cast, one(SO, name, "r" .. i, { UPPER[1] + side * (1 + k * 0.7), UPPER[2] - 1.4 + k * 0.4 }, { face = { UPPER[1], UPPER[2] } }))
	end
	return cast
end
local function council(): { any }
	return with(
		one(SO, "HighPriest", "annas", { COUNCIL[1], COUNCIL[2] - 2.4 }, { face = COUNCIL }),
		one(SO, "Teacher", "elder1", { COUNCIL[1] - 2.2, COUNCIL[2] - 1.6 }, { face = COUNCIL }),
		one(SO, "Teacher", "elder2", { COUNCIL[1] + 2.2, COUNCIL[2] - 1.6 }, { face = COUNCIL }),
		one(SO, "Pharisee", "scribe1", { COUNCIL[1] - 3, COUNCIL[2] }, { face = COUNCIL }),
		one(SO, "TemplePriest", "scribe2", { COUNCIL[1] + 3, COUNCIL[2] }, { face = COUNCIL })
	)
end

return {
	s1_gate = {
		place = "solseat",
		as = BELIEVER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		cast = with(
			one(SO, "LameMan", "lame", { GATE[1] - 2, GATE[2] + 2 }, { lies = 1, face = { GATE[1] + 4, GATE[2] + 4 } }),
			one(SO, "Simon", "peter", { 46, 10 }, { path = { { GATE[1] + 0.6, GATE[2] + 3.4 } }, pace = 0.6 }),
			one(SO, "JohnApostle", "john", { 47, 11 }, { path = { { GATE[1] + 1.8, GATE[2] + 3.6 } }, pace = 0.6 })
		),
		crowds = { crowd("worshippers", SO, { 48, 4 }, GATE, 40, 3, { path = { { 48, 4 }, { GATE[1], GATE[2] - 6 } }, pace = 0.5 }) },
		when = {
			["ACT 3:1"] = { look(SO, GATE[1], GATE[2] + 3, 1.6, 8, 3) },
			["ACT 3:4"] = { look(SO, GATE[1] - 2, GATE[2] + 2, 0.8, 3, 2) },
		},
		before = {
			["ACT 3:7"] = steps(cue("people", { cast = with(
				one(SO, "LameMan", "lame", { GATE[1] - 1.6, GATE[2] + 2.4 }, { path = { { GATE[1], GATE[2] - 10 } }, pace = 1.6 }),
				one(SO, "Simon", "peter", { GATE[1] + 0.6, GATE[2] + 3.4 }, { path = { { GATE[1] + 1, GATE[2] - 8 } }, pace = 0.6 }),
				one(SO, "JohnApostle", "john", { GATE[1] + 1.8, GATE[2] + 3.6 }, { path = { { GATE[1] + 2, GATE[2] - 8 } }, pace = 0.6 })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("The ninth hour", "Three in the afternoon, the hour of prayer. Worshippers go up into the temple through the gate called Beautiful, and beggars sit beside it."), pause(3)),
			[2] = steps(
				goal("The hour of prayer", nil, { walkTo("Walk up to the gate called Beautiful", "solbeautiful", SO, { GATE[1] + 4, GATE[2] + 5 }, 3) }),
				message("At the gate", "You pass the man who is carried here every day. You have walked past him all your life."),
				pause(1)
			),
			[8] = steps(goal("Leaping", nil, { walkTo("Follow him into the temple through the crowd", "solleap", SO, { GATE[1], GATE[2] - 9 }, 4) }), pause(0.5)),
		},
	},

	s2_council = {
		place = "solcourt",
		as = BELIEVER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		cast = with(
			one(SO, "Simon", "peter", { 40, -22 }, { face = { 46, -20 } }),
			one(SO, "JohnApostle", "john", { 41, -23.4 }, { face = { 46, -20 } }),
			one(SO, "LameMan", "healed", { 42, -21 }, { face = { 46, -20 } })
		),
		crowds = { crowd("hearers", SO, { 48, -20 }, { 40, -22 }, 50, 4) },
		when = {
			["ACT 4:24"] = { look(SO, UPPER[1], UPPER[2] - 1, 1.6, 6, 3) },
			["ACT 4:31"] = { cue("shake", { fade = 2, size = 0.6 }), cue("around", { around = "gale" }), cue("light", { light = "bright", fade = 1 }) },
		},
		before = {
			["ACT 4:1"] = steps(cue("people", { add = true, cast = {
				one(SO, "TempleGuard", "captain", { 30, -24 }, { path = { { 38.6, -22 } }, pace = 0.8 }),
				one(SO, "TemplePriest", "priest", { 30, -22 }, { path = { { 38.4, -20.6 } }, pace = 0.8 }),
			} })),
			["ACT 4:7"] = steps(look(SO, COUNCIL[1], COUNCIL[2], 1.6, 6, 2)),
			["ACT 4:23"] = cut(room(), "solupper", true, "night", "inside", {
				show("solomon_upper", 0.2),
				hide("solomon_palace", 0.2),
				cue("people", { add = true, cast = { one(SO, "Simon", "peter", { UPPER[1] + 3, UPPER[2] + 5 }, { path = { { UPPER[1], UPPER[2] - 2 } }, pace = 0.6 }), one(SO, "JohnApostle", "john", { UPPER[1] + 4, UPPER[2] + 5.4 }, { path = { { UPPER[1] + 1, UPPER[2] - 2 } }, pace = 0.6 }) } }),
			}),
		},
		beats = {
			[2] = steps(
				show("solomon_palace", 0.2),
				cut(with(
					council(),
					one(SO, "Simon", "peter", { COUNCIL[1] - 0.6, COUNCIL[2] + 1.6 }, { face = { COUNCIL[1], COUNCIL[2] - 2.4 } }),
					one(SO, "JohnApostle", "john", { COUNCIL[1] + 0.8, COUNCIL[2] + 1.6 }, { face = { COUNCIL[1], COUNCIL[2] - 2.4 } }),
					one(SO, "LameMan", "healed", { COUNCIL[1] + 2, COUNCIL[2] + 2.4 }, { face = { COUNCIL[1], COUNCIL[2] - 2.4 } })
				), "solpalace", false, "day", "hush"),
				message("A story picture", "The council: rulers, elders and scribes in a half circle, and the high priest's family. You were not there; this is shown as a picture."),
				pause(2)
			),
			[12] = steps(
				goal("Back with them", nil, { walkTo("Come into the room where they have gathered", "solroom2", SO, { UPPER[1] + 2, UPPER[2] + 3 }, 2.4) }),
				message("Together", "Peter and John are back. Everyone in the house prays together."),
				pause(1)
			),
		},
	},

	s3_stephen = {
		place = "solquarry",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		cast = with(
			one(SO, "Stephen", "stephen", { COUNCIL[1], COUNCIL[2] + 1.6 }, { face = { COUNCIL[1], COUNCIL[2] - 2.4 } }),
			council()
		),
		when = {
			["ACT 6:8"] = { look(SO, COUNCIL[1], COUNCIL[2], 1.6, 6, 3) },
			["ACT 6:15"] = { look(SO, COUNCIL[1], COUNCIL[2] + 1.6, 1.7, 2, 4) },
			["ACT 7:55"] = { look(SO, COUNCIL[1], COUNCIL[2] + 1.6, 1.9, 1.8, 4), cue("light", { light = "bright", fade = 2 }) },
		},
		before = {
			["ACT 6:8"] = steps(show("solomon_palace", 0.2)),
			["ACT 7:57"] = cut(with(
				one(SO, "Stephen", "stephen", { OUTSIDE[1], OUTSIDE[2] }, { face = { OUTSIDE[1], OUTSIDE[2] - 8 } }),
				one(SO, "SaulYoung", "saul", { OUTSIDE[1] + 8, OUTSIDE[2] + 4 }, { face = OUTSIDE })
			), "solquarry", false, "day", "hush", { hide("solomon_palace", 0.2), look(SO, OUTSIDE[1] + 8, OUTSIDE[2] + 4, 1.4, 3, 3) }),
			["ACT 7:59"] = steps(look(SO, OUTSIDE[1], OUTSIDE[2], 1.7, 2, 4), cue("bow", { id = "stephen", times = 1 })),
			["ACT 8:1"] = steps(look(SO, OUTSIDE[1] + 8, OUTSIDE[2] + 4, 1.5, 3, 3), cue("light", { light = "dim", fade = 4 })),
		},
		beats = {
			[6] = steps(message("His answer", "Stephen's long answer to the council, all of ACT 7:1-53, is in the journal. The scene goes on to what the council did."), pause(3)),
			[10] = steps(look(SO, OUTSIDE[1], OUTSIDE[2], 1.7, 2, 4), message("With care", "The camera stays on Stephen's face, looking up, and on a young man named Saul who holds the coats. No stone is shown."), pause(3)),
		},
	},

	s4_scattered = {
		place = "solupper",
		as = BELIEVER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		cast = with(
			one(SO, "TempleGuard", "watch1", { 22, 40 }, { path = { { 22, 40 }, { 22, 30 } }, loop = true, pace = 0.4 }),
			one(SO, "TempleGuard", "watch2", { 34, 32 }, { path = { { 34, 32 }, { 46, 30 } }, loop = true, pace = 0.4 }),
			one(SO, "SaulYoung", "saul", { 16, 36 }, { face = { 18, 40 } })
		),
		when = {
			["ACT 8:3"] = { look(SO, 18, 38, 1.6, 8, 3) },
		},
		beats = {
			[2] = steps(
				message("Out of the city", "Men are going from house to house. Leave by the back ways, keep to the dark, and get out through the gate."),
				goal("Back streets", nil, { walkTo("Slip along the back of the houses", "solback1", SO, { 8, 52 }, 3) }),
				goal("Along the wall", nil, { walkTo("Keep to the shadow of the wall", "solback2", SO, { 44, 52 }, 3) }),
				goal("The gate", nil, { walkTo("Get out through the gate", "solback3", SO, { 62, 12 }, 3) }),
				cut({}, "benroad", true, "dawn", "wayside"),
				goal("Every where", { "word" }, {
					part("Tell the women at the well", "do:benword1"),
					part("Tell the old man at the gate", "do:benword2"),
					part("Tell the shepherds by their fire", "do:benword3"),
				}),
				pause(1)
			),
		},
	},

	s5_gaza = {
		place = "wilmiddle",
		hold = true,
		land = WL,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		cast = with(one(WL, "Philip", "philip", { ROAD[1] - 3, ROAD[2] }, { face = { ROAD[1], ROAD[2] - 20 } })),
		when = {
			["ACT 8:27"] = { look(WL, ROAD[1], ROAD[2] - 14, 2, 10, 3) },
			["ACT 8:30"] = { look(WL, ROAD[1], ROAD[2] - 1, 1.6, 4, 2) },
			["ACT 8:38"] = { look(WL, 0, 47, 1.4, 8, 3) },
			["ACT 8:39"] = { cue("around", { around = "gale" }), cue("light", { light = "bright", fade = 0.5 }) },
		},
		before = {
			["ACT 8:27"] = steps(cue("people", { add = true, cast = {
				one(WL, "chariot", "car", { ROAD[1] + 1, ROAD[2] - 30 }, { path = { { ROAD[1] + 1, ROAD[2] - 2 } }, pace = 1 }),
				one(WL, "Treasurer", "treasurer", { ROAD[1] + 2.6, ROAD[2] - 30 }, { path = { { ROAD[1] + 2.6, ROAD[2] - 1 } }, pace = 1 }),
			} })),
			["ACT 8:38"] = steps(go("philip", { { -0.6, 48 } }, 1), go("treasurer", { { 0.6, 48 } }, 1)),
			["ACT 8:39"] = steps(cue("people", { cast = with(one(WL, "Treasurer", "treasurer", { 0.6, 48 }, { path = { { 4, 20 } }, pace = 0.5 })), afresh = true })),
		},
		beats = {
			[1] = steps(message("The way to Gaza", "The desert road from Jerusalem down to Gaza: dry hills, and water somewhere along the way."), pause(2)),
			[2] = steps(message("A story picture", "Philip on the road, and a chariot coming south."), pause(2)),
			[14] = steps(message("As printed", "ACT 8:37 is shown as it is printed in the King James Bible. Some later Bibles leave it out or put it in a note; the game makes no comment."), pause(3)),
		},
	},
} :: { [string]: any }
