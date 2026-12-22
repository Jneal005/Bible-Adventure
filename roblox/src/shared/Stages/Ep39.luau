--!strict
-- How episode 39 (1KI 11-12, 2CH 11) is acted out. The player is an added young
-- man of Ephraim, a labourer on Jeroboam's crews. The prophet's tearing of his
-- garment is not watched: the player finds the twelve pieces on the grass after.
-- The two councils are cutaways. Adoram's death is KJV text only: the player sees
-- the king's chariot racing away. The calf at Beth-el is seen from the road, as in
-- episode 22. The high places on the hill are small smoking altars, with no idol
-- figures. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Shechem = require("../Shechem")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, cut = Kit.look, Kit.go, Kit.show, Kit.cut
local MAN = "a young man of Ephraim"
local SO, SH, BT = "solomon", "shechem", "bethel"
local HOUSE, PORCH, SEAT = Solomon.HOUSE, Solomon.PORCH, Solomon.SEAT
local OAK = Shechem.OAK
local PIECES = { -52, 40 }
local CALF = { 9, -38 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local KING = { OAK[1] + 2, OAK[2] + 6 } -- Rehoboam before the oak at Shechem
local AT_SHECHEM = with(
	one(SH, "Rehoboam", "rehoboam", KING, { face = { 20, 10 } }),
	one(SH, "KingsGuard", "guard1", { KING[1] - 2.4, KING[2] - 1 }, { face = { 20, 10 } }),
	one(SH, "JeroboamKing", "jeroboam", { 16, 8 }, { face = KING })
)

return {
	s1_heart = {
		place = "solfar",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "sunset",
		around = "city",
		show = { "solomon_house", "solomon_shrines" },
		cast = with(one(SO, "SolomonOld", "solomon", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] - 4 } })),
		when = {
			["1KI 11:1"] = { look(SO, SEAT[1], SEAT[2] - 0.6, 1.8, 6, 2) },
			["1KI 11:5"] = { look(SO, -56, -40, 2, 18, 3) },
			["1KI 11:9"] = { look(SO, HOUSE[1], HOUSE[2], 5, 30, 3) },
		},
		beats = {
			[3] = steps(message("On the hill facing Jerusalem", "Small altars smoking in the sunset, on the hill across from the house of the LORD."), pause(3)),
		},
	},

	s2_garment = {
		place = "solseat",
		as = MAN,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		show = { "solomon_house", "solomon_breach" },
		cast = with(one(SO, "Jeroboam", "jeroboam", { 54, 44 }, { face = { 62, 46 } })),
		when = {
			["1KI 11:26"] = { look(SO, 54, 44, 1.6, 6, 2) },
			["1KI 11:29"] = { look(SO, PIECES[1], PIECES[2], 1.2, 12, 2) },
		},
		before = {
			["1KI 11:29"] = cut(with(
				one(SO, "Jeroboam", "jeroboam", { PIECES[1] + 3, PIECES[2] - 1 }, { face = PIECES }),
				one(SO, "Ahijah", "ahijah", { PIECES[1] - 2, PIECES[2] + 1 }, { face = { PIECES[1] + 3, PIECES[2] - 1 } })
			), "solgibeon", false, "day", "wayside", { show("solomon_pieces", 0) }),
			["1KI 11:40"] = cut(with(one(SO, "Jeroboam", "jeroboam", { 60, 14 }, { path = { { 76, 10 } }, pace = 3, gone = true })), "solgate", false, "evening", "hush"),
		},
		beats = {
			[2] = steps(
				goal("The breaches of the city", { "walls" }, {
					part("Lift a stone", "do:solstone"),
					part("Set it in the breach", "do:sollay"),
					part("Lift another", "do:solstone2"),
					part("Set it in", "do:sollay2"),
				}),
				pause(1)
			),
			[4] = steps(message("Twelve pieces", "Later, crossing the field, you find twelve pieces of a new garment lying in the grass."), pause(3)),
		},
	},

	s3_shechem = {
		place = "sheroad",
		as = MAN,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		cast = AT_SHECHEM,
		crowds = { crowd("israel", SH, { 24, 14 }, KING, 160, 8) },
		when = {
			["1KI 12:1"] = { look(SH, 24, 14, 2, 26, 3) },
			["1KI 12:4"] = { look(SH, 16, 8, 1.6, 5, 2) },
			["1KI 12:13"] = { look(SH, KING[1], KING[2], 1.6, 4, 2) },
			["1KI 12:16"] = { cue("crowd", { id = "israel", act = "shout" }), cue("hear", { sound = "shout" }) },
			["1KI 12:18"] = { cue("crowd", crowd("chariot", SH, KING, { 70, 30 }, 1, 3, { who = "chariot", path = { KING, { 70, 30 } }, pace = 4 })), look(SH, 40, 20, 1.4, 20, 2) },
			["1KI 12:20"] = { look(SH, 16, 8, 1.8, 6, 2) },
		},
		before = {
			["1KI 12:6"] = cut(with(
				one(SH, "Rehoboam", "rehoboam", { OAK[1], OAK[2] + 2 }, { face = { OAK[1] + 3, OAK[2] + 3 } }),
				one(SH, "OldCounsellor1", "old1", { OAK[1] + 3, OAK[2] + 3 }, { face = { OAK[1], OAK[2] + 2 } }),
				one(SH, "OldCounsellor2", "old2", { OAK[1] + 3.4, OAK[2] + 1.4 }, { face = { OAK[1], OAK[2] + 2 } })
			), "sheear", false, "evening", "hush"),
			["1KI 12:8"] = cut(with(
				one(SH, "Rehoboam", "rehoboam", { OAK[1], OAK[2] + 2 }, { face = { OAK[1] - 3, OAK[2] + 3 } }),
				one(SH, "YoungCounsellor1", "young1", { OAK[1] - 3, OAK[2] + 3 }, { face = { OAK[1], OAK[2] + 2 } }),
				one(SH, "YoungCounsellor2", "young2", { OAK[1] - 3.4, OAK[2] + 1.4 }, { face = { OAK[1], OAK[2] + 2 } })
			), "sheear", false, "evening", "hush"),
			["1KI 12:12"] = cut(AT_SHECHEM, "sheroad", true, "day", "camp", {
				cue("crowd", crowd("israel", SH, { 24, 14 }, KING, 160, 8)),
			}),
		},
		beats = {
			[1] = steps(message("Shechem", "Between mount Ebal and mount Gerizim, the same valley where Joshua made the covenant. All the tribes are here."), pause(2)),
			[4] = steps(
				message("Three days", "Three days of waiting. People talk."),
				goal("The heavy yoke", { "talk" }, {
					part("Listen to two men from Ephraim", "do:shetalk1"),
					part("Listen to a woman with a basket", "do:shetalk2"),
					part("Listen to an old farmer", "do:shetalk3"),
				}),
				pause(1)
			),
		},
	},

	s4_calves = {
		place = "betheltop",
		as = MAN,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		show = { "bethel_calf" },
		done = { "walls", "talk" },
		crowds = { crowd("bethel", BT, { CALF[1] + 4, CALF[2] + 8 }, CALF, 50, 2, { act = "bow" }) },
		cast = with(one(BT, "JeroboamKing", "jeroboam", { CALF[1] - 2, CALF[2] + 4 }, { face = CALF })),
		when = {
			["1KI 12:28"] = { look(BT, CALF[1], CALF[2], 2, 16, 3) },
		},
		beats = {
			[3] = steps(message("From the road", "A golden calf on a stand, and a crowd around it, as at Sinai long ago."), pause(2)),
			[5] = steps(
				cue("people", { add = true, cast = {
					one(BT, "Levite1", "levite", { -2, -22 }, { follow = 1 }),
					one(BT, "OphWoman", "family1", { -3, -24 }, { follow = 1 }),
					one(BT, "OphMan", "family2", { -1, -25 }, { follow = 1 }),
				} }),
				goal("South", nil, { walkTo("Keep walking south toward Jerusalem", "bethelsouth", BT, { -11, 70 }, 6) }),
				pause(1)
			),
		},
	},

	s5_jerusalem = {
		place = "solcourt",
		as = MAN,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "solomon_house" },
		done = { "walls", "talk" },
		crowds = { crowd("pilgrims", SO, { PORCH[1] + 22, PORCH[2] + 6 }, PORCH, 24, 6) },
		when = {
			["2CH 11:13"] = { look(SO, HOUSE[1], HOUSE[2], 5, 24, 3) },
		},
		beats = {
			[3] = steps(
				goal("The house again", nil, { walkTo("Go up to the court of the house", "solarrive", SO, { PORCH[1] + 14, PORCH[2] + 4 }, 4) }),
				message("Fewer from the north", "The court has fewer pilgrims from the north than it used to."),
				look(SO, 0, -58, 3, 40, 4),
				pause(3)
			),
		},
	},
} :: { [string]: any }
