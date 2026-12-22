--!strict
-- How episode 57 (MAT 28, JHN 20-21, LUK 24:13-35) is acted out. The player is an
-- added young companion who walks with the women to the tomb at dawn and keeps a
-- respectful distance. Matthew's and John's accounts of the morning are each
-- played in turn, as written, and not merged into one timeline (GUESS). Emmaus,
-- the shore and the mountain are story pictures, because the text names who was
-- there; the player is in the Jerusalem room when the two come back, and counts
-- the catch on the shore. The angel is a figure of light; Jesus' hands are shown
-- only from a distance, with no wounds drawn. Jesus says only the words of the
-- Gospels. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Benjamin = require("../Benjamin")
local Galilee = require("../Galilee")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local COMPANION = "a young companion of the women"
local SO, BN, GA = "solomon", "benjamin", "galilee"
local TOMB = { -56, -14 }
local DOOR = { TOMB[1], TOMB[2] + 3 } -- before the door of the tomb
local UPPER = { 0, 40 }
local FARM = Benjamin.FARM
local FIRE = { -2, 20 }

local function women(at: { number }, more: any?): { any }
	local m = more or { face = TOMB }
	return with(
		one(SO, "MaryMagdalene", "magdalene", at, m),
		one(SO, "OtherMary", "othermary", { at[1] + 1.4, at[2] + 0.4 }, m)
	)
end
local function eleven(): { any }
	local cast = {}
	local names = { "Simon", "JohnApostle", "James", "Andrew", "Thomas", "Nathanael", "Disciple", "Disciple", "Disciple", "Disciple", "Disciple" }
	for i, name in names do
		local side = if i % 2 == 0 then 1 else -1
		local k = (i - 1) // 2
		table.insert(cast, one(SO, name, "d" .. i, { UPPER[1] + side * (1 + k * 0.7), UPPER[2] - 1.4 + k * 0.4 }, { face = { UPPER[1], UPPER[2] } }))
	end
	return cast
end

return {
	s1_dawn = {
		place = "solmaster",
		as = COMPANION,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_tomb", "solomon_stone" },
		cast = women({ 21, 29 }, { follow = 1 }),
		when = {
			["MAT 28:1"] = { cue("light", { light = "dawn", fade = 6 }) },
			["MAT 28:2"] = { cue("shake", { fade = 2, size = 0.8 }), cue("hear", { sound = "quake" }), hide("solomon_stone", 0.4), show("solomon_rolled", 0.4) },
			["MAT 28:5"] = { look(SO, TOMB[1] + 2.6, TOMB[2], 2, 4, 3) },
			["MAT 28:9"] = { look(SO, -36, 0, 1.6, 6, 3) },
		},
		before = {
			["MAT 28:1"] = steps(cue("people", { add = true, cast = {
				one(SO, "Roman", "guard1", { TOMB[1] - 3, TOMB[2] + 2 }, { face = { TOMB[1] - 3, TOMB[2] + 8 } }),
				one(SO, "Roman", "guard2", { TOMB[1] + 3.6, TOMB[2] + 2.4 }, { face = { TOMB[1] + 3.6, TOMB[2] + 8 } }),
			} })),
			["MAT 28:2"] = steps(cue("people", { add = true, cast = { one(SO, "angel", "angel", { TOMB[1] + 2.6, TOMB[2] + 0.4 }, { face = { TOMB[1] + 3, TOMB[2] + 8 } }) } })),
			["MAT 28:4"] = steps(cue("people", { add = true, cast = {
				one(SO, "Roman", "guard1", { TOMB[1] - 3, TOMB[2] + 2 }, { lies = 1, face = TOMB }),
				one(SO, "Roman", "guard2", { TOMB[1] + 3.6, TOMB[2] + 2.4 }, { lies = 1, face = TOMB }),
			} })),
			["MAT 28:9"] = steps(cue("people", { cast = with(
				women({ -37, 1.4 }, { face = { -36, 0 } }),
				one(SO, "Jesus", "jesus", { -36, -1 }, { face = { -37, 1.4 } })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("First light", "A garden outside the city walls. The tomb cut into the rock, a great stone at the door, and Roman guards."), pause(3)),
			[2] = steps(
				goal("To the tomb", { "spices" }, { part("Take up the spices and a lamp", "do:solspice") }),
				goal("Through the dark streets", nil, { walkTo("Walk with the women to the tomb", "soldawn", SO, { DOOR[1] + 5, DOOR[2] + 4 }, 4) }),
				pause(0.5)
			),
			[4] = steps(cue("hear", { sound = "tap" }), message("The lamp", "The ground shakes. The stone is rolled back, and a figure of light is sitting on it. Your lamp falls from your hand."), pause(3)),
			[7] = steps(
				goal("Fear and great joy", nil, { walkTo("Run with the women from the tomb", "solrun", SO, { -38, 3 }, 4) }),
				pause(0.5)
			),
		},
	},

	s2_john = {
		place = "solmaster",
		as = COMPANION,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		show = { "solomon_tomb", "solomon_rolled", "solomon_linen" },
		done = { "spices" },
		cast = with(one(SO, "MaryMagdalene", "magdalene", { 24, 29 }, { face = { 22, 31 } })),
		when = {
			["JHN 20:1"] = { look(SO, TOMB[1], TOMB[2], 1.6, 8, 3) },
			["JHN 20:5"] = { look(SO, TOMB[1], TOMB[2] - 2.6, 0.5, 2.6, 4) },
			["JHN 20:11"] = { look(SO, TOMB[1] + 1, DOOR[2], 1.4, 4, 2) },
			["JHN 20:14"] = { look(SO, TOMB[1] + 4, DOOR[2] + 2, 1.6, 5, 2) },
		},
		before = {
			["JHN 20:2"] = steps(cue("people", { add = true, cast = { one(SO, "Simon", "simon", { 22, 31 }, { face = { 24, 29 } }), one(SO, "JohnApostle", "john", { 20.6, 31 }, { face = { 24, 29 } }) } })),
			["JHN 20:3"] = steps(go("john", { { DOOR[1] - 1, DOOR[2] + 1 } }, 2.2), go("simon", { { DOOR[1] + 1, DOOR[2] + 1.4 } }, 1.8)),
			["JHN 20:11"] = steps(cue("people", { cast = with(
				one(SO, "MaryMagdalene", "magdalene", { TOMB[1] + 1, DOOR[2] }, { face = TOMB }),
				one(SO, "angel", "angel1", { TOMB[1] - 0.4, TOMB[2] - 3.4 }, { face = DOOR }),
				one(SO, "angel", "angel2", { TOMB[1] + 0.4, TOMB[2] - 1.6 }, { face = DOOR })
			), afresh = true })),
			["JHN 20:14"] = steps(cue("people", { add = true, cast = { one(SO, "Jesus", "jesus", { TOMB[1] + 4, DOOR[2] + 2.6 }, { face = { TOMB[1] + 1, DOOR[2] } }) } })),
		},
		beats = {
			[1] = steps(message("As John tells it", "The same morning, shown again from John's account. Neither account is changed."), pause(3)),
			[5] = steps(
				goal("Running", nil, { walkTo("Run to the tomb behind Peter and the other disciple", "soljohn", SO, { DOOR[1] + 4, DOOR[2] + 4 }, 4) }),
				pause(0.5)
			),
			[7] = steps(look(SO, TOMB[1], TOMB[2] - 2.6, 0.4, 2, 4), message("By itself", "The linen clothes lying there, and the napkin folded up in a place by itself."), pause(3)),
		},
	},

	s3_emmaus = {
		place = "benroad",
		hold = true,
		land = BN,
		dark = true,
		rise = true,
		light = "sunset",
		around = "wayside",
		cast = with(
			one(BN, "Cleopas", "cleopas", { 30, -4 }, { path = { { -20, -4 } }, pace = 0.4 }),
			one(BN, "Disciple", "companion", { 31, -2.6 }, { path = { { -19, -2.6 } }, pace = 0.4 })
		),
		when = {
			["LUK 24:13"] = { look(BN, 20, -4, 1.6, 10, 3) },
			["LUK 24:30"] = { look(BN, FARM[1], FARM[2], 1.2, 4, 3) },
		},
		before = {
			["LUK 24:15"] = steps(cue("people", { add = true, cast = { one(BN, "Jesus", "jesus", { 26, -6 }, { path = { { -18, -5.4 } }, pace = 0.4 }) } })),
			["LUK 24:29"] = cut(with(
				one(BN, "Cleopas", "cleopas", { FARM[1] - 1, FARM[2] + 2 }, { face = FARM }),
				one(BN, "Disciple", "companion", { FARM[1] + 1, FARM[2] + 2 }, { face = FARM }),
				one(BN, "Jesus", "jesus", { FARM[1], FARM[2] + 0.6 }, { face = { FARM[1], FARM[2] + 3 } })
			), "benfarm", false, "evening", "inside"),
			["LUK 24:31"] = steps(cue("people", { cast = with(
				one(BN, "Cleopas", "cleopas", { FARM[1] - 1, FARM[2] + 2 }, { face = FARM }),
				one(BN, "Disciple", "companion", { FARM[1] + 1, FARM[2] + 2 }, { face = FARM })
			), afresh = true })),
			["LUK 24:35"] = steps(cue("people", { add = true, cast = { one(SO, "Cleopas", "cleopas", { UPPER[1] + 1, UPPER[2] + 2.4 }, { face = UPPER }), one(SO, "Disciple", "companion", { UPPER[1] - 1, UPPER[2] + 2.4 }, { face = UPPER }) } })),
		},
		beats = {
			[1] = steps(message("The road to Emmaus", "About seven miles from Jerusalem, through the hills in the late afternoon."), pause(2)),
			[2] = steps(message("A story picture", "Two travellers walk west, and a third joins them on the road."), pause(2)),
			[16] = steps(
				show("solomon_upper", 0.2),
				cut(eleven(), "solupper", true, "night", "inside"),
				message("Out of the night", "You are in the room in Jerusalem when the two of them burst in out of the dark."),
				pause(2)
			),
		},
	},

	s4_thomas = {
		place = "solupper",
		as = COMPANION,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "inside",
		show = { "solomon_upper" },
		done = { "spices" },
		cast = eleven(),
		when = {
			["JHN 20:24"] = { look(SO, UPPER[1] - 2.4, UPPER[2] - 0.6, 1.6, 4, 2) },
			["JHN 20:27"] = { look(SO, UPPER[1], UPPER[2] - 1, 1.6, 7, 3) },
		},
		before = {
			["JHN 20:26"] = steps(cue("people", { add = true, cast = { one(SO, "Jesus", "jesus", { UPPER[1], UPPER[2] - 1 }, { face = { UPPER[1] - 2.4, UPPER[2] - 0.6 } }) } })),
		},
		beats = {
			[3] = steps(
				message("Eight days later", "The disciples are together again, and this time Thomas is with them."),
				goal("Shut in", { "door" }, {
					part("Bar the door", "do:solbar"),
					part("Light the lamps", "do:sollamps2"),
				}),
				pause(1)
			),
			[6] = steps(message("His hands", "He holds out his hands to Thomas. You see it only from across the room."), pause(3)),
		},
	},

	s5_shore = {
		place = "galshore",
		hold = true,
		land = GA,
		dark = true,
		rise = true,
		light = "dawn",
		around = "shore",
		cast = with(
			one(GA, "Simon", "simon", { Galilee.ZEBEDEE[1] - 1, Galilee.ZEBEDEE[2] }, { face = { -2, 20 } }),
			one(GA, "Thomas", "thomas", { Galilee.ZEBEDEE[1] + 0.6, Galilee.ZEBEDEE[2] + 0.4 }, { face = { -2, 20 } }),
			one(GA, "Nathanael", "nathanael", { Galilee.ZEBEDEE[1] + 1.8, Galilee.ZEBEDEE[2] - 0.3 }, { face = { -2, 20 } }),
			one(GA, "James", "james", { Galilee.ZEBEDEE[1] + 2.8, Galilee.ZEBEDEE[2] + 0.3 }, { face = { -2, 20 } }),
			one(GA, "JohnApostle", "john", { Galilee.ZEBEDEE[1] - 2.4, Galilee.ZEBEDEE[2] + 0.3 }, { face = { -2, 20 } })
		),
		when = {
			["JHN 21:3"] = { look(GA, Galilee.ZEBEDEE[1], Galilee.ZEBEDEE[2], 1.6, 8, 3) },
			["JHN 21:4"] = { look(GA, FIRE[1], FIRE[2], 1.6, 6, 2) },
			["JHN 21:7"] = { go("simon", { { 1, 16 } }, 1) },
			["JHN 21:15"] = { look(GA, FIRE[1], FIRE[2], 1.4, 4, 3) },
		},
		before = {
			["JHN 21:4"] = steps(show("galilee_coals", 0.5), cue("people", { add = true, cast = { one(GA, "Jesus", "jesus", { FIRE[1] - 1.4, FIRE[2] - 0.6 }, { face = Galilee.ZEBEDEE }) } })),
			["JHN 21:12"] = steps(cue("people", { cast = with(
				one(GA, "Jesus", "jesus", { FIRE[1] - 1.4, FIRE[2] - 0.6 }, { face = FIRE }),
				one(GA, "Simon", "simon", { FIRE[1] + 1.4, FIRE[2] - 0.4 }, { face = FIRE }),
				one(GA, "Thomas", "thomas", { FIRE[1] + 1, FIRE[2] + 1.2 }, { face = FIRE }),
				one(GA, "Nathanael", "nathanael", { FIRE[1] - 0.4, FIRE[2] + 1.6 }, { face = FIRE }),
				one(GA, "James", "james", { FIRE[1] + 2.2, FIRE[2] + 0.8 }, { face = FIRE }),
				one(GA, "JohnApostle", "john", { FIRE[1] - 1.8, FIRE[2] + 1 }, { face = FIRE })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("The Sea of Tiberias", "Dawn on the lake. A boat close in to the shore, and a fire of coals on the beach with fish and bread."), pause(2)),
			[2] = steps(message("A story picture", "Seven of the disciples have been out fishing all night."), pause(2)),
			[12] = steps(
				cut({}, "galshore", true, "dawn", "shore", { show("galilee_coals", 0.2) }),
				goal("The catch", { "count" }, { part("Count the great fishes as they come ashore", "do:galcount") }),
				pause(0.5)
			),
		},
	},

	s6_mountain = {
		place = "galmount",
		hold = true,
		land = GA,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		cast = with(
			one(GA, "Jesus", "jesus", { Galilee.MOUNT[1], Galilee.MOUNT[2] }, { face = { Galilee.MOUNT[1] + 6, Galilee.MOUNT[2] + 2 } }),
			one(GA, "Simon", "simon", { Galilee.MOUNT[1] + 4, Galilee.MOUNT[2] + 1 }, { face = Galilee.MOUNT }),
			one(GA, "JohnApostle", "john", { Galilee.MOUNT[1] + 4.6, Galilee.MOUNT[2] + 2.4 }, { face = Galilee.MOUNT }),
			one(GA, "Thomas", "thomas", { Galilee.MOUNT[1] + 5, Galilee.MOUNT[2] - 0.6 }, { face = Galilee.MOUNT }),
			one(GA, "Andrew", "andrew", { Galilee.MOUNT[1] + 5.6, Galilee.MOUNT[2] + 1 }, { face = Galilee.MOUNT })
		),
		when = {
			["MAT 28:16"] = { look(GA, Galilee.MOUNT[1] + 2, Galilee.MOUNT[2], 2, 10, 3) },
		},
		beats = {
			[1] = steps(message("A mountain in Galilee", "A story picture: the eleven, standing on the mountain."), pause(2)),
			[4] = steps(look(GA, 30, 0, 6, 70, 8), message("Every nation", "The last words stay over a wide view of the land, the roads and the sea, leading on into the next part of the story."), pause(4)),
		},
	},
} :: { [string]: any }
