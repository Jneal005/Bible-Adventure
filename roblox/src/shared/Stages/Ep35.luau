--!strict
-- How episode 35 (1SA 18, 20, 22, 24, 26) is acted out. The player is first
-- Jonathan's lad, who fetches the arrows and "knew not any thing" (20:39); then,
-- grown, one of the men who come to David at Adullam (22:2); and for the night in
-- Saul's camp, David himself (26:7-12). Saul's javelins miss and no one is hit.
-- In the cave the camera stays on the men in the dark; any move toward the king
-- is held back. In the camp the only actions are "take" and "leave". God is not
-- drawn.

local Kit = require("../StageKit")
local Benjamin = require("../Benjamin")
local Engedi = require("../Engedi")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local LAD = "Jonathan's lad"
local BN, EG = "benjamin", "engedi"
local FARM, FIELD = Benjamin.FARM, Benjamin.FIELD
local ADULLAM, CAVE, INSIDE, RIDGE, CAMP, SAUL, FAR = Engedi.ADULLAM, Engedi.CAVE, Engedi.INSIDE, Engedi.RIDGE, Engedi.CAMP, Engedi.SAUL, Engedi.FAR
local EZEL = { -64, 4 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local COURT = with(
	one(BN, "SaulKing", "saul", { FARM[1] + 2, FARM[2] - 3 }, { face = { FARM[1] + 6, FARM[2] - 4 } }),
	one(BN, "DavidYoung", "david", { FARM[1] + 6, FARM[2] - 4 }, { face = { FARM[1] + 2, FARM[2] - 3 } }),
	one(BN, "Jonathan", "jonathan", { FARM[1] + 7, FARM[2] - 2 }, { face = { FARM[1] + 6, FARM[2] - 4 } })
)
local BAND = with(
	one(EG, "DavidBand", "david", { ADULLAM[1] + 6, ADULLAM[2] + 2 }, { face = { ADULLAM[1] + 12, ADULLAM[2] + 6 } }),
	one(EG, "BandMan1", "man1", { ADULLAM[1] + 9, ADULLAM[2] + 5 }, { face = { ADULLAM[1] + 6, ADULLAM[2] + 2 } }),
	one(EG, "BandMan2", "man2", { ADULLAM[1] + 11, ADULLAM[2] + 2 }, { face = { ADULLAM[1] + 6, ADULLAM[2] + 2 }, says = says("I owed more than I'll ever earn. Here, nobody asks.") }),
	one(EG, "Abishai", "abishai", { ADULLAM[1] + 7, ADULLAM[2] + 5.4 }, { face = { ADULLAM[1] + 6, ADULLAM[2] + 2 } })
)
local IN_CAVE = with(
	one(EG, "DavidBand", "david", { INSIDE[1] - 1.4, INSIDE[2] - 1 }, { face = { CAVE[1], CAVE[2] + 1 } }),
	one(EG, "BandMan1", "man1", { INSIDE[1] + 1.4, INSIDE[2] - 1.6 }, { face = { CAVE[1], CAVE[2] + 1 } }),
	one(EG, "Abishai", "abishai", { INSIDE[1] - 3, INSIDE[2] - 0.6 }, { face = { CAVE[1], CAVE[2] + 1 } })
)
-- Saul's camp asleep: "a deep sleep from the LORD was fallen upon them" (26:12).
local function asleep(): { any }
	local list = { one(EG, "SaulAsleep", "saul", SAUL, { lies = 1, face = { SAUL[1] + 4, SAUL[2] } }), one(EG, "Abner", "abner", { SAUL[1] - 3, SAUL[2] + 1.4 }, { lies = 1, face = SAUL }) }
	for k = 1, 8 do
		local a = k * 0.78
		table.insert(list, one(EG, if k % 2 == 0 then "BandMan1" else "BandMan2", "sleeper" .. k, { SAUL[1] + math.cos(a) * 5, SAUL[2] + math.sin(a) * 4 }, { lies = 1, face = SAUL }))
	end
	return list
end

return {
	s1_jonathan = {
		place = "benfarm",
		as = LAD,
		wear = "own",
		land = BN,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = COURT,
		when = {
			["1SA 18:1"] = { look(BN, FARM[1] + 6.5, FARM[2] - 3, 1.5, 5, 2) },
			["1SA 18:4"] = { look(BN, FARM[1] + 6.5, FARM[2] - 3, 1.3, 4, 2) },
			["1SA 18:6"] = { cue("crowd", crowd("women", BN, { FARM[1] + 14, FARM[2] - 8 }, FARM, 24, 3, { act = "dance" })), cue("hear", { sound = "timbrel" }) },
			["1SA 18:8"] = { look(BN, FARM[1] + 2, FARM[2] - 3, 1.6, 4, 2) },
			["1SA 18:11"] = { cue("hear", { sound = "tap" }), cue("shake", { fade = 0.5, size = 0.2 }) },
		},
		beats = {
			[1] = steps(message("Saul's house at Gibeah", "You run errands for Jonathan, the king's son. Today you are polishing his bow, at the edge of the court, where nobody notices you."), pause(2)),
			[6] = steps(message("Twice", "The javelin hits the wall, twice. David steps aside both times. No one is hurt."), pause(2)),
		},
	},

	s2_arrows = {
		place = "benfarm",
		hold = true,
		land = BN,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		show = { "benjamin_ezel" },
		cast = with(
			one(BN, "DavidYoung", "david", { EZEL[1] + 3, EZEL[2] + 2 }, { face = { EZEL[1] + 5, EZEL[2] + 4 } }),
			one(BN, "Jonathan", "jonathan", { EZEL[1] + 5, EZEL[2] + 4 }, { face = { EZEL[1] + 3, EZEL[2] + 2 } })
		),
		when = {
			["1SA 20:1"] = { look(BN, EZEL[1] + 4, EZEL[2] + 3, 1.5, 6, 2) },
			["1SA 20:33"] = { cue("hear", { sound = "tap" }) },
			["1SA 20:37"] = { look(BN, FIELD[1] + 22, FIELD[2] - 1, 0.6, 8, 2) },
		},
		before = {
			["1SA 20:24"] = cut(with(
				one(BN, "SaulKing", "saul", { FARM[1] + 2, FARM[2] - 3 }, { face = { FARM[1] + 6, FARM[2] - 4 } }),
				one(BN, "Jonathan", "jonathan", { FARM[1] + 5, FARM[2] - 5 }, { face = { FARM[1] + 2, FARM[2] - 3 } }),
				one(BN, "Abner", "abner", { FARM[1] + 1, FARM[2] - 6 }, { face = { FARM[1] + 2, FARM[2] - 3 } })
			), "benfarm", false, "evening", "inside"),
			["1SA 20:35"] = cut(with(one(BN, "Jonathan", "jonathan", { FIELD[1] - 2, FIELD[2] }, { face = { FIELD[1] + 20, FIELD[2] } })), "benfarm", true, "dawn", "wayside", { show("benjamin_ezel", 0) }),
			["1SA 20:41"] = cut(with(
				one(BN, "DavidYoung", "david", { EZEL[1] + 2.6, EZEL[2] + 2 }, { face = { EZEL[1] + 3.6, EZEL[2] + 2.6 } }),
				one(BN, "Jonathan", "jonathan", { EZEL[1] + 3.6, EZEL[2] + 2.6 }, { face = { EZEL[1] + 2.6, EZEL[2] + 2 } })
			), "benfarm", false, "dawn", "hush", { show("benjamin_ezel", 0) }),
		},
		beats = {
			[9] = steps(message("Only heard of", "At the feast the javelin misses. You were not there; you only hear of it later."), pause(2)),
			[11] = steps(
				goal("The arrows", { "arrows" }, {
					part("Run and find the first arrow", "do:benarrow1"),
					part("Find the next", "do:benarrow2"),
					part("Find the one that went beyond you", "do:benarrow3"),
				}),
				pause(1)
			),
			[14] = steps(message("At the stone", "You are already on your way back to the city with the bow. Behind you, two friends say goodbye."), pause(3)),
		},
	},

	s3_adullam = {
		place = "engway",
		as = "a man of David's band",
		wear = "own",
		land = EG,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		done = { "arrows" },
		cast = BAND,
		crowds = { crowd("band", EG, { ADULLAM[1] + 14, ADULLAM[2] + 4 }, ADULLAM, 40, 5) },
		when = {
			["1SA 22:1"] = { look(EG, ADULLAM[1] + 6, ADULLAM[2] + 2, 1.5, 6, 2) },
		},
		beats = {
			[1] = steps(
				message("Years later", "You are grown, with debts and no land. People say David is in the hills of Judah, and that he turns no one away."),
				goal("Adullam", nil, { walkTo("Find the cave of Adullam", "engarrive", EG, { ADULLAM[1] + 8, ADULLAM[2] + 4 }, 5) }),
				pause(1)
			),
			[3] = steps(
				goal("Life in the band", { "band" }, {
					part("Keep watch from the rocks", "do:engwatch"),
					part("Fill a skin at the pool", "do:engfill"),
					part("Share the water and bread", "do:engshare"),
				}),
				pause(1)
			),
		},
	},

	s4_engedi = {
		place = "engcave",
		as = "a man of David's band",
		wear = "own",
		land = EG,
		dark = true,
		rise = true,
		light = "dim",
		around = "hush",
		done = { "arrows", "band" },
		cast = IN_CAVE,
		when = {
			["1SA 24:2"] = { look(EG, 40, -60, 4, 20, 3) },
			["1SA 24:3"] = { cue("people", { add = true, cast = { one(EG, "SaulKing", "saul", { CAVE[1] + 6, CAVE[2] + 6 }, { path = { { CAVE[1], CAVE[2] - 1 } }, pace = 1 }) } }) },
			["1SA 24:4"] = { look(EG, INSIDE[1], INSIDE[2] - 1, 1.5, 3, 2) },
			["1SA 24:8"] = { go("saul", { { CAVE[1] + 10, CAVE[2] + 12 } }, 1.2), go("david", { { CAVE[1] + 2, CAVE[2] + 3 } }, 1.2) },
			["1SA 24:16"] = { look(EG, CAVE[1] + 10, CAVE[2] + 12, 1.6, 5, 2) },
		},
		beats = {
			[1] = steps(message("En-gedi", "A spring and a green gorge in the dry cliffs above the Dead Sea. Caves in the rock, and wild goats on the ledges."), pause(2)),
			[3] = steps(message("In the dark", "You are deep in the side of the cave with the others. The king comes in alone. Nobody breathes."), pause(2)),
			[6] = steps(
				goal("Stay still", { "still" }, { part("Keep still in the dark", "do:engstill") }),
				pause(1)
			),
		},
	},

	s5_spear = {
		place = "engridge",
		as = "a man of David's band",
		wear = "own",
		land = EG,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "engedi_spear" },
		done = { "arrows", "band", "still" },
		cast = with(
			one(EG, "DavidBand", "david", { RIDGE[1] - 4, RIDGE[2] - 2 }, { face = CAMP }),
			one(EG, "Abishai", "abishai", { RIDGE[1] - 5.4, RIDGE[2] - 0.4 }, { face = CAMP })
		),
		when = {
			["1SA 26:5"] = { look(EG, CAMP[1], CAMP[2], 1, 20, 3) },
			["1SA 26:13"] = { look(EG, CAMP[1], CAMP[2], 1, 30, 3) },
			["1SA 26:22"] = { look(EG, FAR[1], FAR[2], 1.5, 10, 2) },
		},
		before = {
			["1SA 26:7"] = cut(with(asleep(), { one(EG, "Abishai", "abishai", { CAMP[1] - 12, CAMP[2] - 6 }, { follow = 1 }) }), "engcamp", true, "night", "hush", { show("engedi_spear", 0) }),
			["1SA 26:13"] = cut(with(
				asleep(),
				{ one(EG, "Abishai", "abishai", { FAR[1] - 1.4, FAR[2] + 1 }, { face = CAMP }) }
			), "engfar", true, "dawn", "hush", { hide("engedi_spear", 0) }),
			["1SA 26:14"] = steps(cue("people", { cast = with(
				one(EG, "SaulKing", "saul", { SAUL[1] + 2, SAUL[2] - 4 }, { face = FAR }),
				one(EG, "Abner", "abner", { SAUL[1] + 4, SAUL[2] - 5 }, { face = FAR }),
				one(EG, "Abishai", "abishai", { FAR[1] - 1.4, FAR[2] + 1 }, { face = CAMP })
			), afresh = true })),
		},
		beats = {
			[2] = steps(
				goal("Scout", { "scout" }, { part("Creep along the ridge and look down", "do:engspy") }),
				goal("Report", nil, { walkTo("Go back and tell David", "engreport", EG, { RIDGE[1] - 3, RIDGE[2] - 1 }, 3) }),
				pause(1)
			),
			[4] = steps(message("David", "From here you are David. Only you and Abishai go down."), pause(2)),
			[8] = steps(
				goal("Take, and leave", { "take" }, {
					part("Take the spear", "do:engspear"),
					part("Take the cruse of water", "do:engcruse"),
				}),
				hide("engedi_spear", 0),
				goal("Out of the camp", nil, { walkTo("Leave the way you came", "engleave", EG, { CAMP[1] - 16, CAMP[2] - 10 }, 5) }),
				pause(1)
			),
		},
	},
} :: { [string]: any }
