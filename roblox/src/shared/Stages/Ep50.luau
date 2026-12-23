--!strict
-- How episode 50 (LUK 1-2, MAT 1-2) is acted out. The player is an added shepherd
-- boy of Bethlehem. Zacharias in the temple, Gabriel at Nazareth and Joseph's dream
-- come first as story pictures the player only watches, because the text gives no
-- other witness there. The angel is light in the shape of a person, with no face,
-- as at Jacob's ladder; the heavenly host is lights filling the sky. The birth is
-- not shown; the baby is only a small swaddled bundle. The number of wise men is
-- never shown, because the text does not give it. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Nazareth = require("../Nazareth")
local Bethlehem = require("../Bethlehem")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local BOY = "a shepherd boy of Bethlehem"
local SO, NZ, BL = "solomon", "nazareth", "bethlehem"
local PORCH, COURT, SEAT = Solomon.PORCH, Solomon.COURT, Solomon.SEAT
local MARY, JOSEPH = Nazareth.MARY, Nazareth.JOSEPH
local WELL = Bethlehem.WELL
local FOLD = { 32, -12 }
local STABLE = { -12, -10 }
local HOUSE = { -20, 22 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function family(baby: boolean?): { any }
	return with(
		one(BL, if baby then "MaryBaby" else "Mary", "mary", { STABLE[1] + 0.8, STABLE[2] - 0.6 }, { face = { STABLE[1] + 0.4, STABLE[2] - 1.4 } }),
		one(BL, "JosephCarpenter", "joseph", { STABLE[1] - 1, STABLE[2] - 0.2 }, { face = { STABLE[1] + 0.4, STABLE[2] - 1.4 } }),
		one(BL, "donkey", "donkey", { STABLE[1] - 2, STABLE[2] - 1.6 }, { face = { STABLE[1], STABLE[2] - 1.6 } }),
		one(BL, "oxfat", "ox", { STABLE[1] + 2.4, STABLE[2] - 1.8 }, { face = { STABLE[1], STABLE[2] - 1.6 } })
	)
end
local SHEPHERDS = with(
	one(BL, "ShepherdFather", "father", { FOLD[1] - 6, FOLD[2] - 4 }, { face = { 26, -17 } }),
	one(BL, "ShepherdMan", "shepherd1", { FOLD[1] - 4, FOLD[2] - 6 }, { face = { 26, -17 } }),
	one(BL, "ShepherdMan", "shepherd2", { FOLD[1] - 9, FOLD[2] - 3 }, { face = { 26, -17 } }),
	one(BL, "sheepbrown", "sheep1", { FOLD[1] - 1, FOLD[2] + 1 }, { face = FOLD }),
	one(BL, "sheepshorn", "sheep2", { FOLD[1] + 1, FOLD[2] - 1 }, { face = FOLD }),
	one(BL, "goatspeck", "goat1", { FOLD[1], FOLD[2] + 1.6 }, { face = FOLD })
)

return {
	s1_temple = {
		place = "solcourt",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "solomon_house", "solomon_smoke" },
		cast = with(one(SO, "Zacharias", "zacharias", { PORCH[1] + 3, PORCH[2] }, { face = PORCH })),
		crowds = { crowd("people", SO, { COURT[1] + 4, COURT[2] - 4 }, PORCH, 80, 3, { act = "bow" }) },
		when = {
			["LUK 1:5"] = { look(SO, PORCH[1] + 3, PORCH[2], 1.6, 5, 2) },
			["LUK 1:9"] = { go("zacharias", { PORCH }, 0.5, { gone = true }) },
			["LUK 1:11"] = { look(SO, PORCH[1], PORCH[2], 3, 4, 3) },
		},
		before = {
			["LUK 1:11"] = steps(cue("people", { add = true, cast = { one(SO, "angel", "angel", { PORCH[1] - 1.4, PORCH[2] + 1.6 }, { face = PORCH }), one(SO, "Zacharias", "zacharias", { PORCH[1] - 1, PORCH[2] - 0.6 }, { face = { PORCH[1] - 1.4, PORCH[2] + 1.6 } }) } })),
			["LUK 1:21"] = steps(cue("people", { cast = with(one(SO, "Zacharias", "zacharias", { PORCH[1], PORCH[2] }, { path = { { PORCH[1] + 4, PORCH[2] } }, pace = 0.5 })), afresh = true })),
		},
		beats = {
			[1] = steps(message("The hour of incense", "The temple courts at evening. Outside, a great crowd praying. Inside the holy place, smoke rises from the golden altar of incense."), pause(3)),
			[3] = steps(message("A story picture", "You are out in the court, among the people praying. What happens inside is shown as a picture, because no one else saw it."), pause(2)),
			[9] = steps(
				look(SO, PORCH[1] + 4, PORCH[2], 1.6, 5, 3),
				message("Signs", "The old priest comes out at last. He tries to speak and cannot; he only makes signs with his hands. A murmur goes through the crowd: he has seen something in there."),
				pause(3)
			),
		},
	},

	s2_nazareth = {
		place = "nazdoor",
		hold = true,
		land = NZ,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		cast = with(one(NZ, "Mary", "mary", { MARY[1] + 3.2, MARY[2] + 0.6 }, { face = { MARY[1] + 5, MARY[2] - 0.6 } })),
		when = {
			["LUK 1:26"] = { look(NZ, MARY[1], MARY[2], 3, 20, 3) },
			["LUK 1:28"] = { look(NZ, MARY[1] + 4, MARY[2], 1.6, 4, 2) },
		},
		before = {
			["LUK 1:28"] = steps(cue("people", { add = true, cast = { one(NZ, "angel", "angel", { MARY[1] + 5.4, MARY[2] - 0.6 }, { face = { MARY[1] + 3.2, MARY[2] + 0.6 } }) } })),
		},
		beats = {
			[1] = steps(message("Nazareth", "A small hill village in Galilee: stone houses with flat roofs, a spring below, terraces of olive trees."), pause(3)),
			[9] = steps(look(NZ, MARY[1] + 3.2, MARY[2] + 0.6, 1.5, 3, 3), message("Through the doorway", "Quiet. Her answer stays in the air for a moment, and then the light fades."), cue("people", { cast = with(one(NZ, "Mary", "mary", { MARY[1] + 3.2, MARY[2] + 0.6 }, { face = { MARY[1] + 5, MARY[2] - 0.6 } })), afresh = true }), cue("light", { light = "evening", fade = 4 }), pause(3)),
		},
	},

	s3_joseph = {
		place = "nazjoseph",
		hold = true,
		land = NZ,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		cast = with(one(NZ, "JosephCarpenter", "joseph", { JOSEPH[1], JOSEPH[2] + 3 }, { lies = 1, face = { JOSEPH[1] + 4, JOSEPH[2] + 3 } })),
		when = {
			["MAT 1:18"] = { look(NZ, JOSEPH[1], JOSEPH[2] + 3, 1, 4, 3) },
			["MAT 1:20"] = { show("nazareth_dream", 2), cue("light", { light = "dream", fade = 2 }) },
			["MAT 1:24"] = { hide("nazareth_dream", 2), cue("light", { light = "dawn", fade = 3 }) },
		},
		before = {
			["MAT 1:24"] = steps(cue("people", { cast = with(one(NZ, "JosephCarpenter", "joseph", { JOSEPH[1], JOSEPH[2] + 3.4 }, { face = MARY })), afresh = true })),
		},
		beats = {
			[2] = steps(message("A dream", "Joseph asleep in a dark room. The dream comes as a soft light."), pause(2)),
		},
	},

	s4_journey = {
		place = "bethwell",
		as = BOY,
		wear = "own",
		land = BL,
		dark = true,
		rise = true,
		light = "evening",
		around = "flock",
		cast = with(one(BL, "ShepherdFather", "father", { WELL[1] + 3, WELL[2] + 4 }, { face = WELL }), one(BL, "sheepbrown", "sheep1", { -16, 14 }, { face = { -14, 12 } }), one(BL, "sheepshorn", "sheep2", { -14, 14.6 }, { face = { -16, 12 } })),
		crowds = { crowd("travellers", BL, { 30, 3 }, { -34, 0 }, 30, 4, { path = { { 30, 3 }, { -30, 2 } }, pace = 0.6 }) },
		when = {
			["LUK 2:1"] = { look(BL, 0, 3, 2, 30, 3) },
			["LUK 2:4"] = { look(BL, 10, 3, 1.6, 10, 2) },
		},
		beats = {
			[2] = steps(message("Home to be taxed", "Families on every road, travelling to be taxed. Bethlehem is a small town on a ridge, its houses built over caves, and every lodging is full."), pause(3)),
			[4] = steps(
				goal("Before night falls", { "flock" }, {
					part("Fill the skin at the well", "do:bethwater"),
					part("Pour it into the trough for the sheep", "do:bethtrough"),
				}),
				cut(with(
					one(BL, "JosephCarpenter", "joseph", { 20, 3.4 }, { path = { { -28, 2.4 } }, pace = 0.45 }),
					one(BL, "donkey", "donkey", { 21.4, 2.6 }, { path = { { -26.6, 1.6 } }, pace = 0.45 }),
					one(BL, "Mary", "mary", { 21.4, 4 }, { path = { { -26.6, 3 } }, pace = 0.45 })
				), "bethroad", true, "sunset", "flock"),
				look(BL, 16, 3, 1.6, 8, 3),
				message("From Galilee", "A tired couple walk up the road toward the town, the woman heavy with child."),
				pause(3)
			),
			[6] = steps(message("Not shown", "Only the words of the text are given here. The birth itself is not shown."), pause(3)),
		},
	},

	s5_field = {
		place = "bethhill",
		as = BOY,
		wear = "own",
		land = BL,
		dark = true,
		rise = true,
		light = "night",
		around = "flock",
		show = { "bethlehem_fold", "bethlehem_fire" },
		cast = SHEPHERDS,
		when = {
			["LUK 2:9"] = { cue("light", { light = "bright", fade = 1 }), look(BL, FOLD[1] - 6, FOLD[2] - 10, 3, 8, 3) },
			["LUK 2:13"] = { show("bethlehem_host", 2), look(BL, FOLD[1], FOLD[2], 22, 30, 4), cue("hear", { sound = "wings" }) },
			["LUK 2:15"] = { hide("bethlehem_host", 3), cue("light", { light = "night", fade = 3 }) },
		},
		before = {
			["LUK 2:9"] = steps(cue("people", { add = true, cast = { one(BL, "angel", "angel", { FOLD[1] - 6, FOLD[2] - 10 }, { face = { FOLD[1] - 6, FOLD[2] - 4 } }) } })),
			["LUK 2:15"] = steps(cue("people", { cast = SHEPHERDS, afresh = true })),
		},
		beats = {
			[1] = steps(message("Abiding in the field", "The hills east of the town at night: the stone fold, a small fire, the sheep and goats, and the lamps of Bethlehem up on the ridge."), pause(3)),
			[2] = steps(
				goal("Keep watch by night", { "watch" }, {
					part("Count the sheep into the fold", "do:bethcount"),
					part("Chase off the jackal", "do:bethjackal"),
					part("Keep the fire going", "do:bethfire"),
				}),
				pause(1)
			),
		},
	},

	s6_manger = {
		place = "bethwell",
		as = BOY,
		wear = "own",
		land = BL,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "bethlehem_stable" },
		done = { "flock", "watch" },
		cast = with(
			one(BL, "ShepherdFather", "father", { WELL[1] + 3, WELL[2] + 2 }, { follow = 1 }),
			one(BL, "ShepherdMan", "shepherd1", { WELL[1] + 4, WELL[2] + 3 }, { follow = 1 })
		),
		when = {
			["LUK 2:16"] = { look(BL, STABLE[1] + 0.4, STABLE[2] - 1.4, 0.8, 3, 3) },
			["LUK 2:19"] = { look(BL, STABLE[1] + 0.8, STABLE[2] - 0.6, 1.4, 3, 3) },
			["LUK 2:20"] = { cue("light", { light = "dawn", fade = 4 }) },
		},
		before = {
			["LUK 2:16"] = steps(cue("people", { cast = with(family(), one(BL, "ShepherdFather", "father", { STABLE[1] - 0.4, STABLE[2] + 1.6 }, { face = STABLE }), one(BL, "ShepherdMan", "shepherd1", { STABLE[1] + 1.4, STABLE[2] + 1.8 }, { face = STABLE })), afresh = true })),
		},
		beats = {
			[1] = steps(
				message("The sign", "A baby wrapped in swaddling cloths, lying in a manger. Search the dark lanes."),
				goal("Find the babe", { "search" }, {
					part("Look into a courtyard", "do:bethlane1"),
					part("Look in at a lit window", "do:bethlane2"),
					part("Look into the room where the animals are kept", "do:bethlane3"),
				}),
				pause(1)
			),
			[3] = steps(message("By lamplight", "Mary and Joseph, the baby asleep in the manger, the animals breathing nearby. You kneel with the other shepherds. No one speaks."), pause(4)),
			[5] = steps(
				cue("people", { cast = {}, afresh = true }),
				goal("Tell everyone", { "tell" }, {
					part("Tell the woman at the well", "do:bethtell1"),
					part("Tell the old men by the gate", "do:bethtell2"),
					part("Tell a family waking up", "do:bethtell3"),
				}),
				cue("people", { cast = family(), afresh = true }),
				pause(1)
			),
		},
	},

	s7_wise_men = {
		place = "solgate",
		as = BOY,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "flock", "watch", "search", "tell" },
		crowds = {
			crowd("market", SO, { 54, 16 }, { 60, 12 }, 40, 6),
			crowd("strangers", SO, { 62, 12 }, { 50, 14 }, 7, 7),
		},
		when = {
			["MAT 2:1"] = { look(SO, 62, 12, 1.8, 8, 3) },
			["MAT 2:3"] = { look(SO, SEAT[1], SEAT[2], 1.8, 6, 2) },
			["MAT 2:9"] = { show("bethlehem_star", 2), look(BL, HOUSE[1], HOUSE[2], 30, 20, 3) },
			["MAT 2:11"] = { show("bethlehem_gifts", 1), look(BL, HOUSE[1], HOUSE[2] - 3, 1.2, 4, 3) },
		},
		before = {
			["MAT 2:3"] = cut(with(
				one(SO, "Herod", "herod", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] - 4 } }),
				one(SO, "WiseMan", "scribe1", { SEAT[1] - 1.4, SEAT[2] - 4 }, { face = SEAT }),
				one(SO, "WiseMan", "scribe2", { SEAT[1] + 1.4, SEAT[2] - 4 }, { face = SEAT })
			), "solseat", false, "day", "inside", { cue("crowd", { id = "market", act = "gone" }), cue("crowd", { id = "strangers", act = "gone" }) }),
			["MAT 2:7"] = steps(cue("people", { add = true, cast = { one(SO, "Sage", "sage", { SEAT[1] + 3, SEAT[2] - 3 }, { face = SEAT }) } })),
			["MAT 2:11"] = cut(with(one(BL, "MaryBaby", "mary", { HOUSE[1], HOUSE[2] - 4 }, { face = { HOUSE[1], HOUSE[2] - 7 } }), one(BL, "Sage", "sage", { HOUSE[1] - 1, HOUSE[2] - 6.4 }, { face = { HOUSE[1], HOUSE[2] - 4 } }), one(BL, "Rider", "servant", { HOUSE[1] + 1.6, HOUSE[2] - 7.4 }, { face = { HOUSE[1], HOUSE[2] - 4 } })), "bethhouse", false, "night", "hush"),
		},
		beats = {
			[1] = steps(
				message("Some time later", "The text does not say how long. You are older now, in Jerusalem selling wool in the market, when strangers from the east come through the gate asking questions."),
				pause(3)
			),
			[8] = steps(
				cut(with(
					one(BL, "camelload", "camel1", { 30, 3 }, { path = { { -10, 6 } }, pace = 0.5 }),
					one(BL, "camelload", "camel2", { 33, 3.6 }, { path = { { -7, 7 } }, pace = 0.5 })
				), "bethroad", true, "night", "wayside", { show("bethlehem_star", 2) }),
				goal("Home by night", nil, { walkTo("Walk home along the Bethlehem road", "bethhome2", BL, { -6, 8 }, 5) }),
				message("A light ahead", "The strangers' camels are on the same road, and ahead of them, a bright light moving over the town."),
				pause(2)
			),
			[11] = steps(message("Gold, frankincense and myrrh", "The gifts as the text lists them. How many wise men there were, the text does not say."), pause(3)),
		},
	},

	s8_egypt = {
		place = "bethhouse",
		as = BOY,
		wear = "own",
		land = BL,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		cast = with(one(BL, "JosephCarpenter", "joseph", { HOUSE[1] + 1, HOUSE[2] - 4 }, { lies = 1, face = { HOUSE[1] + 4, HOUSE[2] - 4 } })),
		when = {
			["MAT 2:13"] = { cue("light", { light = "dream", fade = 2 }) },
			["MAT 2:14"] = { cue("light", { light = "dawn", fade = 4 }) },
		},
		beats = {
			[3] = steps(
				cue("people", { cast = with(
					one(BL, "JosephCarpenter", "joseph", { HOUSE[1], HOUSE[2] - 5 }, { path = { { HOUSE[1] + 8, HOUSE[2] + 14 } }, pace = 0.5, gone = true }),
					one(BL, "donkey", "donkey", { HOUSE[1] + 1.2, HOUSE[2] - 5 }, { path = { { HOUSE[1] + 9.2, HOUSE[2] + 14 } }, pace = 0.5, gone = true }),
					one(BL, "MaryBaby", "mary", { HOUSE[1] + 1.2, HOUSE[2] - 6.4 }, { path = { { HOUSE[1] + 9.2, HOUSE[2] + 12.6 } }, pace = 0.5, gone = true })
				), afresh = true }),
				look(BL, HOUSE[1] + 4, HOUSE[2] + 4, 1.6, 8, 4),
				message("Before dawn", "A donkey is led quietly out of town toward the south road. You do not know why."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
