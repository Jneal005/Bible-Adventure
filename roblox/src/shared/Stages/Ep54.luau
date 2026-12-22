--!strict
-- How episode 54 (MAT 16:13-20, MAT 17:1-9, JHN 11:1-44) is acted out. Peter's
-- confession and the transfiguration are story pictures the player only watches,
-- because the text puts only the disciples there. The words about the rock and
-- the keys are shown as written, with no explanation. On the mountain the light
-- grows until the scene is almost white; Moses and Elias are figures in that
-- light, and the voice is the words alone. From scene 3 the player is an added
-- young neighbour in Bethany, one of those who came to comfort Martha and Mary
-- and who took away the stone. The tomb is seen closed; nothing about death is
-- shown. Jesus says only the words of the Gospels. God is not drawn.

local Kit = require("../StageKit")
local Engedi = require("../Engedi")
local Bethany = require("../Bethany")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local NEIGHBOUR = "a young neighbour in Bethany"
local EN, WL, BT = "engedi", "wilds", "bethany"
local SPRING = Engedi.SPRING
local MARTHA, HOME, TOMB = Bethany.MARTHA, Bethany.HOME, Bethany.TOMB
local PEAK = { 18, -40 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function twelve(land: string, at: { number }, face: { number }): { any }
	return with(
		one(land, "Jesus", "jesus", at, { face = face }),
		one(land, "Simon", "simon", { at[1] + 2, at[2] + 1 }, { face = at }),
		one(land, "Andrew", "andrew", { at[1] + 3, at[2] - 0.6 }, { face = at }),
		one(land, "James", "james", { at[1] + 1.4, at[2] + 2.4 }, { face = at }),
		one(land, "JohnApostle", "john", { at[1] + 2.6, at[2] + 2.6 }, { face = at }),
		one(land, "Thomas", "thomas", { at[1] + 3.6, at[2] + 1.6 }, { face = at }),
		one(land, "Disciple", "disciple1", { at[1] + 4, at[2] + 0.4 }, { face = at })
	)
end
local MOURNING = with(
	one(BT, "Martha", "martha", { MARTHA[1] - 5, MARTHA[2] - 1 }, { face = { MARTHA[1] - 8, MARTHA[2] } }),
	one(BT, "MaryBethany", "mary", { MARTHA[1] - 5, MARTHA[2] + 1.4 }, { face = { MARTHA[1] - 8, MARTHA[2] } })
)

return {
	s1_confession = {
		place = "enggorge",
		hold = true,
		land = EN,
		dark = true,
		rise = true,
		light = "bright",
		around = "stream",
		cast = twelve(EN, { SPRING[1] - 2, SPRING[2] + 8 }, { SPRING[1] + 8, SPRING[2] + 10 }),
		when = {
			["MAT 16:13"] = { look(EN, SPRING[1] - 2, SPRING[2] + 8, 1.6, 10, 3) },
			["MAT 16:16"] = { look(EN, SPRING[1], SPRING[2] + 9, 1.6, 4, 2) },
		},
		beats = {
			[1] = steps(message("Caesarea Philippi", "Far in the north: a cliff and a spring at the foot of Mount Hermon, and a Roman town with a temple cut into the rock. This land stands in for it."), pause(3)),
			[2] = steps(message("A story picture", "Only the disciples were there, so this is shown as a picture: they walk with Jesus on a road among the springs and rocks."), pause(2)),
			[9] = steps(message("As written", "The words about the rock and the keys are shown just as they are written. Christians understand them in different ways, and the game does not explain them."), pause(3)),
		},
	},

	s2_mountain = {
		place = "wilsnow",
		hold = true,
		land = WL,
		dark = true,
		rise = true,
		light = "day",
		around = "far",
		cast = with(
			one(WL, "Jesus", "jesus", PEAK, { face = { PEAK[1], PEAK[2] + 6 } }),
			one(WL, "Simon", "simon", { PEAK[1] - 1.6, PEAK[2] + 5 }, { face = PEAK }),
			one(WL, "James", "james", { PEAK[1], PEAK[2] + 5.6 }, { face = PEAK }),
			one(WL, "JohnApostle", "john", { PEAK[1] + 1.6, PEAK[2] + 5 }, { face = PEAK })
		),
		when = {
			["MAT 17:1"] = { look(WL, PEAK[1], PEAK[2], 2, 14, 3) },
			["MAT 17:5"] = { cue("light", { light = "dim", fade = 1 }) },
			["MAT 17:7"] = { cue("light", { light = "day", fade = 3 }) },
		},
		before = {
			["MAT 17:4"] = steps(cue("people", { add = true, cast = { one(WL, "angel", "moses", { PEAK[1] - 2.4, PEAK[2] - 0.6 }, { face = PEAK }), one(WL, "angel", "elias", { PEAK[1] + 2.4, PEAK[2] - 0.6 }, { face = PEAK }) } })),
			["MAT 17:6"] = steps(cue("people", { cast = with(
				one(WL, "Jesus", "jesus", PEAK, { face = { PEAK[1], PEAK[2] + 6 } }),
				one(WL, "Simon", "simon", { PEAK[1] - 1.6, PEAK[2] + 5 }, { lies = 1, face = PEAK }),
				one(WL, "James", "james", { PEAK[1], PEAK[2] + 5.6 }, { lies = 1, face = PEAK }),
				one(WL, "JohnApostle", "john", { PEAK[1] + 1.6, PEAK[2] + 5 }, { lies = 1, face = PEAK })
			), afresh = true })),
			["MAT 17:8"] = steps(cue("people", { cast = with(
				one(WL, "Jesus", "jesus", { PEAK[1], PEAK[2] + 3 }, { face = { PEAK[1], PEAK[2] + 6 } }),
				one(WL, "Simon", "simon", { PEAK[1] - 1.6, PEAK[2] + 5 }, { face = PEAK }),
				one(WL, "James", "james", { PEAK[1], PEAK[2] + 5.6 }, { face = PEAK }),
				one(WL, "JohnApostle", "john", { PEAK[1] + 1.6, PEAK[2] + 5 }, { face = PEAK })
			), afresh = true })),
		},
		beats = {
			[2] = steps(cue("light", { light = "bright", fade = 4 }), look(WL, PEAK[1], PEAK[2], 1.8, 5, 4), message("An high mountain", "The text does not name it. The light grows and grows until the whole scene is almost white."), pause(2)),
		},
	},

	s3_bethany = {
		place = "betcourt",
		as = NEIGHBOUR,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		cast = MOURNING,
		when = {
			["JHN 11:1"] = { look(BT, MARTHA[1], MARTHA[2], 2.4, 12, 3) },
			["JHN 11:7"] = { look(EN, SPRING[1], SPRING[2] + 9, 1.6, 6, 2) },
		},
		before = {
			["JHN 11:4"] = cut(twelve(EN, { SPRING[1] - 2, SPRING[2] + 8 }, { SPRING[1] + 8, SPRING[2] + 10 }), "enggorge", false, "day", "stream"),
		},
		beats = {
			[1] = steps(message("Bethany", "A village on the far side of the Mount of Olives, less than two miles from Jerusalem. Stone houses, olive and fig trees, and rock tombs on the slope outside."), pause(3)),
			[2] = steps(
				goal("Next door", { "help" }, {
					part("Fill a jug from your family's jar", "do:betwater"),
					part("Pour it into the jar in Martha's courtyard", "do:betpour"),
					part("Sweep the courtyard", "do:betsweep"),
				}),
				pause(1)
			),
			[5] = steps(
				cue("people", { add = true, cast = { one(BT, "Traveller", "messenger", { MARTHA[1] - 8, MARTHA[2] + 3 }, { path = { { -40, 4 } }, pace = 2, gone = true }) } }),
				look(BT, MARTHA[1] - 14, 4, 1.6, 12, 3),
				message("A messenger", "Someone runs off down the road toward the Jordan. What follows beyond the Jordan is shown as a picture."),
				pause(2)
			),
		},
	},

	s4_mourning = {
		place = "betcourt",
		as = NEIGHBOUR,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "bethany_stone" },
		done = { "help" },
		cast = MOURNING,
		crowds = { crowd("comforters", BT, { MARTHA[1] - 10, MARTHA[2] - 2 }, MARTHA, 26, 3) },
		when = {
			["JHN 11:17"] = { look(BT, TOMB[1], TOMB[2], 1.8, 10, 3) },
			["JHN 11:20"] = { go("martha", { { -2, 4 } }, 0.8) },
			["JHN 11:29"] = { go("mary", { { -2, 6 } }, 0.8) },
			["JHN 11:35"] = { look(BT, -4, 5, 1.6, 3, 3) },
		},
		before = {
			["JHN 11:20"] = steps(cue("people", { add = true, cast = { one(BT, "Jesus", "jesus", { -4, 5 }, { face = { 4, 4 } }) } })),
		},
		beats = {
			[2] = steps(message("Four days", "The burial is over. Only the closed tomb is seen, with the stone across it. The house is full of people come to comfort the sisters."), pause(3)),
			[3] = steps(
				goal("Comfort them", { "mourners" }, {
					part("Bring the bread your mother baked", "do:betbread"),
					part("Take it into the house", "do:betgive"),
					part("Sit with the family", "do:betsit"),
					part("Keep the lamps lit", "do:betlamps"),
				}),
				pause(1)
			),
			[12] = steps(
				cue("crowd", { id = "comforters", act = "gone" }),
				goal("After Mary", nil, { walkTo("Follow Mary out with the others", "betfollow", BT, { 0, 6 }, 4) }),
				cue("crowd", crowd("comforters2", BT, { 4, 8 }, { -4, 5 }, 22, 4)),
				pause(0.5)
			),
		},
	},

	s5_tomb = {
		place = "bettomb",
		as = NEIGHBOUR,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "bethany_stone" },
		done = { "help", "mourners" },
		cast = with(
			one(BT, "Jesus", "jesus", { TOMB[1] - 7, TOMB[2] }, { face = TOMB }),
			one(BT, "Martha", "martha", { TOMB[1] - 8, TOMB[2] + 2 }, { face = TOMB }),
			one(BT, "MaryBethany", "mary", { TOMB[1] - 8.6, TOMB[2] - 1.6 }, { face = TOMB })
		),
		crowds = { crowd("comforters", BT, { TOMB[1] - 12, TOMB[2] }, TOMB, 30, 5) },
		when = {
			["JHN 11:38"] = { look(BT, TOMB[1], TOMB[2], 1.4, 6, 3) },
			["JHN 11:43"] = { look(BT, TOMB[1] - 0.6, TOMB[2], 1.4, 5, 3) },
		},
		before = {
			["JHN 11:44"] = steps(cue("people", { add = true, cast = { one(BT, "LazarusBound", "lazarus", { TOMB[1] - 0.6, TOMB[2] + 0.2 }, { path = { { TOMB[1] - 3, TOMB[2] } }, pace = 0.2 }) } })),
		},
		beats = {
			[4] = steps(
				goal("Take away the stone", { "stone" }, {
					part("Lever it with the other men", "do:betlever"),
					part("Push it aside", "do:betshift"),
				}),
				hide("bethany_stone", 0.5),
				show("bethany_moved", 0.5),
				pause(1)
			),
			[8] = steps(
				goal("Loose him", { "loose" }, {
					part("Loose the grave clothes from his hands", "do:bethands"),
					part("And from his feet", "do:betfeet"),
				}),
				cue("people", { cast = with(
					one(BT, "Jesus", "jesus", { TOMB[1] - 7, TOMB[2] }, { face = TOMB }),
					one(BT, "Lazarus", "lazarus", { TOMB[1] - 3.4, TOMB[2] }, { face = { TOMB[1] - 8, TOMB[2] + 1 } }),
					one(BT, "Martha", "martha", { TOMB[1] - 5, TOMB[2] + 1.6 }, { face = { TOMB[1] - 3.4, TOMB[2] } }),
					one(BT, "MaryBethany", "mary", { TOMB[1] - 4.6, TOMB[2] - 1.4 }, { face = { TOMB[1] - 3.4, TOMB[2] } })
				), afresh = true }),
				look(BT, TOMB[1] - 4, TOMB[2], 1.5, 4, 3),
				pause(2)
			),
		},
	},
} :: { [string]: any }
