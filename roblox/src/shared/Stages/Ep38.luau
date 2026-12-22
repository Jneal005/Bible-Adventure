--!strict
-- How episode 38 (1KI 3-10) is acted out. The player is an added young man of
-- Israel who never speaks scripture lines. The dream at Gibeon is watched as a
-- cutaway at night, with the LORD's words as text only. The dead child is never
-- shown; the sword is brought but never raised over the living child. The player
-- cuts stone at the quarry and sets a block at the house in silence (6:7), never
-- going inside. At the dedication the cloud fills the house (8:10); the offerings
-- are smoke over the court. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")

local one, with, goal, part, walkTo, message, all = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, cut = Kit.look, Kit.go, Kit.show, Kit.cut
local MAN = "a young man of Israel"
local S = "solomon"
local HOUSE, PORCH, ALTAR, COURT, SEAT, QUARRY, GATE, STORE, GIBEON = Solomon.HOUSE, Solomon.PORCH, Solomon.ALTAR, Solomon.COURT, Solomon.SEAT, Solomon.QUARRY, Solomon.GATE, Solomon.STORE, Solomon.GIBEON

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = S, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local FRONT = { SEAT[1], SEAT[2] - 4 } -- before the king's seat
local COURTROOM = with(
	one(S, "Solomon", "solomon", { SEAT[1], SEAT[2] - 0.6 }, { face = FRONT }),
	one(S, "KingsGuard", "guard1", { SEAT[1] - 3.6, SEAT[2] - 1 }, { face = FRONT }),
	one(S, "KingsGuard", "guard2", { SEAT[1] + 3.6, SEAT[2] - 1 }, { face = FRONT }),
	one(S, "Mother1", "mother1", { FRONT[1] - 1.2, FRONT[2] }, { face = SEAT }),
	one(S, "Mother2", "mother2", { FRONT[1] + 1.2, FRONT[2] }, { face = SEAT })
)

return {
	s1_gibeon = {
		place = "solgibeon",
		hold = true,
		land = S,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_house" },
		cast = with(one(S, "SolomonYoung", "solomon", { GIBEON[1] + 3, GIBEON[2] + 1 }, { lies = 1, face = GIBEON })),
		when = {
			["1KI 3:5"] = { look(S, GIBEON[1] + 3, GIBEON[2] + 1, 0.8, 5, 3), cue("light", { light = "dream", fade = 3 }) },
			["1KI 3:15"] = { cue("light", { light = "dawn", fade = 3 }) },
		},
		beats = {
			[1] = steps(message("A new king", "David died, and his son Solomon became king. Saved to your journal."), pause(3)),
		},
	},

	s2_judgment = {
		place = "solseat",
		as = MAN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "solomon_house" },
		cast = COURTROOM,
		crowds = { crowd("people", { FRONT[1], FRONT[2] - 8 }, SEAT, 40, 3) },
		when = {
			["1KI 3:16"] = { look(S, FRONT[1], FRONT[2], 1.5, 6, 2) },
			["1KI 3:22"] = { look(S, FRONT[1], FRONT[2], 1.5, 4, 2) },
			["1KI 3:23"] = { look(S, SEAT[1], SEAT[2] - 0.6, 1.8, 4, 2) },
			["1KI 3:26"] = { look(S, FRONT[1] - 1.2, FRONT[2], 1.5, 3, 2) },
			["1KI 3:27"] = { go("mother1", { { FRONT[1] - 2, FRONT[2] - 1.4 } }, 0.8) },
			["1KI 3:28"] = { cue("crowd", { id = "people", act = "bow" }) },
		},
		before = {
			["1KI 3:24"] = steps(show("solomon_sword", 0.6)),
		},
		beats = {
			[1] = steps(
				message("The king's court", "You came to the city to sell wool, and pushed in at the back to watch."),
				goal("Into the court", nil, { walkTo("Push in near the front", "solpush", S, { FRONT[1] + 3, FRONT[2] - 5 }, 3) }),
				pause(1)
			),
			[3] = steps(message("An empty house at night", "Her story is all you have. Nobody else was there."), pause(2)),
			[5] = steps(message("How could anyone know?", "How could anyone know which of the two is the mother? Think about it, then watch what the king does."), pause(5)),
			[7] = steps(message("The sword", "The sword is brought and laid down. It is never raised."), pause(2)),
		},
	},

	s3_quarry = {
		place = "solquarry",
		as = MAN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		show = { "solomon_walls" },
		cast = with(
			one(S, "Hewer1", "hewer1", { QUARRY[1] - 2, QUARRY[2] + 4 }, { face = QUARRY }),
			one(S, "Hewer2", "hewer2", { QUARRY[1] + 1, QUARRY[2] + 6 }, { face = QUARRY })
		),
		when = {
			["1KI 5:13"] = { look(S, QUARRY[1], QUARRY[2], 2, 14, 3) },
			["1KI 6:1"] = { look(S, HOUSE[1], HOUSE[2], 3, 22, 3) },
		},
		before = {
			["1KI 6:1"] = cut(with(
				one(S, "Hewer1", "hewer1", { HOUSE[1] - 2, HOUSE[2] + 9 }, { face = HOUSE }),
				one(S, "Hewer2", "hewer2", { HOUSE[1] + 6, HOUSE[2] + 9 }, { face = HOUSE })
			), "solsite", true, "day", "hush", { show("solomon_walls", 0) }),
		},
		beats = {
			[2] = steps(
				goal("Hewers in the mountains", { "quarry" }, {
					part("Mark out a block", "do:solmark"),
					part("Cut a channel with the pick", "do:solchannel"),
					part("Drive in the wedges", "do:solwedge"),
					part("Square its faces", "do:solsquare"),
				}),
				pause(1)
			),
			[4] = steps(
				goal("Made ready here", { "fit" }, { part("Check it against the measure", "do:solcheck") }),
				pause(1)
			),
			[7] = steps(
				goal("In silence", { "place" }, { part("Ease the block into place", "do:solplace") }),
				pause(1)
			),
		},
	},

	s4_dedication = {
		place = "solcourt",
		as = MAN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "solomon_house" },
		done = { "quarry", "fit", "place" },
		cast = with(
			one(S, "Solomon", "solomon", { COURT[1] - 4, COURT[2] - 2 }, { face = PORCH }),
			one(S, "TemplePriest", "priest1", { PORCH[1] + 4, PORCH[2] - 2 }, { face = PORCH }),
			one(S, "TemplePriest", "priest2", { PORCH[1] + 4, PORCH[2] + 2 }, { face = PORCH }),
			one(S, "arkborne", "theark", { COURT[1] + 4, COURT[2] }, { face = PORCH })
		),
		crowds = { crowd("israel", { COURT[1] + 12, COURT[2] + 2 }, PORCH, 140, 5) },
		when = {
			["1KI 8:1"] = { look(S, COURT[1], COURT[2], 2, 20, 3) },
			["1KI 8:6"] = { go("theark", { { PORCH[1] + 3, PORCH[2] }, { PORCH[1], PORCH[2] } }, 0.6) },
			["1KI 8:10"] = { look(S, HOUSE[1], HOUSE[2], 6, 26, 4) },
			["1KI 8:14"] = { look(S, COURT[1] - 4, COURT[2] - 2, 1.6, 6, 2), cue("crowd", { id = "israel", act = "stand" }) },
			["1KI 8:22"] = { look(S, ALTAR[1], ALTAR[2], 1.6, 6, 2) },
		},
		before = {
			["1KI 8:10"] = steps(
				cue("people", { cast = with(
					one(S, "Solomon", "solomon", { COURT[1] - 4, COURT[2] - 2 }, { face = PORCH }),
					one(S, "TemplePriest", "priest1", { PORCH[1] + 6, PORCH[2] - 3 }, { face = PORCH }),
					one(S, "TemplePriest", "priest2", { PORCH[1] + 6, PORCH[2] + 3 }, { face = PORCH })
				), afresh = true }),
				show("solomon_cloud", 3)
			),
			["1KI 8:22"] = steps(go("solomon", { { ALTAR[1] + 3, ALTAR[2] } }, 0.8)),
		},
		beats = {
			[2] = steps(show("solomon_smoke", 2), message("Smoke over the court", "The offerings are past counting. All you see is the smoke going up."), pause(2)),
			[9] = steps(message("The heaven of heavens", "Saved to your journal."), pause(2)),
		},
	},

	s5_sheba = {
		place = "solgate",
		as = MAN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "solomon_house" },
		done = { "quarry", "fit", "place" },
		cast = with(
			one(S, "QueenSheba", "queen", { GATE[1] - 3, GATE[2] - 2 }, { face = { GATE[1] - 12, GATE[2] } }),
			one(S, "ShebaServant", "servant", { GATE[1] - 2, GATE[2] + 2 }, { face = { GATE[1] - 6, GATE[2] + 3 } }),
			{ one(S, "camelkneelload", "camel1", { GATE[1] - 4, GATE[2] + 5 }, { face = { GATE[1] - 10, GATE[2] } }), one(S, "camelkneelload", "camel2", { GATE[1] - 6, GATE[2] + 8 }, { face = { GATE[1] - 10, GATE[2] } }) }
		),
		when = {
			["1KI 10:1"] = { look(S, GATE[1] - 3, GATE[2], 1.8, 12, 3) },
			["1KI 10:6"] = { look(S, SEAT[1], SEAT[2] - 2, 1.6, 6, 2) },
		},
		before = {
			["1KI 10:4"] = cut(with(
				one(S, "Solomon", "solomon", { SEAT[1], SEAT[2] - 0.6 }, { face = FRONT }),
				one(S, "QueenSheba", "queen", { FRONT[1], FRONT[2] }, { face = SEAT }),
				one(S, "KingsGuard", "guard1", { SEAT[1] - 3.6, SEAT[2] - 1 }, { face = FRONT })
			), "solseat", true, "day", "city"),
		},
		beats = {
			[2] = steps(
				goal("The camel train", { "sheba" }, {
					part("Lift down a chest", "do:solunload1"),
					part("Carry it to the storehouse", "do:solstore1"),
					part("Lift down the spice bags", "do:solunload2"),
					part("Carry them in", "do:solstore2"),
				}),
				pause(1)
			),
		},
	},
} :: { [string]: any }
