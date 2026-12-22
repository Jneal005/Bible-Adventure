--!strict
-- How episode 33 (1SA 8-10, 13, 15) is acted out. The player is "one of the
-- servants" Kish sends with Saul to look for the asses (1SA 9:3); he is unnamed.
-- His two lines (9:6, 9:8) are the KJV's own, given when the player chooses to
-- answer. Samuel sends him on ahead (9:27), so the anointing (10:1) is watched as a
-- cutaway. The war with Amalek (15:4-9) is only read; the player is with the
-- baggage and the spared flocks. God is not drawn.

local Kit = require("../StageKit")
local Benjamin = require("../Benjamin")

local says, one, with, flock, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "one of the servants of Kish"
local B = "benjamin"
local FARM, CITY, WELL, HIGH, TOMB, HILL, MIZPEH, BAGGAGE, GILGAL = Benjamin.FARM, Benjamin.CITY, Benjamin.WELL, Benjamin.HIGH, Benjamin.TOMB, Benjamin.HILL, Benjamin.MIZPEH, Benjamin.BAGGAGE, Benjamin.GILGAL

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = B, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local RAMAH = { -28, -38 }
local AT_GILGAL = { GILGAL[1] - 4, GILGAL[2] + 8 }

return {
	s1_ramah = {
		place = "benramah",
		hold = true,
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(one(B, "SamuelOld", "samuel", RAMAH, { face = { -20, -34 } })),
		crowds = { crowd("elders", { -18, -32 }, RAMAH, 24, 3) },
		when = {
			["1SA 8:4"] = { look(B, -18, -32, 1.4, 10, 2) },
			["1SA 8:7"] = { look(B, RAMAH[1], RAMAH[2], 1.4, 5, 3) },
			["1SA 8:10"] = { look(B, RAMAH[1], RAMAH[2], 1.4, 8, 2) },
			["1SA 8:19"] = { cue("crowd", { id = "elders", act = "shout" }), look(B, -18, -32, 1.2, 12, 2) },
		},
		beats = {
			[1] = steps(message("Samuel's years", "The ark was taken by the Philistines and came back, and Samuel judged Israel all his life (1 Samuel 4-7, in your journal). Now he is old."), pause(1)),
			[6] = steps(
				message("What a king will take", "Your sons, to run before his chariots. Your daughters, to be his cooks and bakers. Your best fields and vineyards, and a tenth of your flocks, for his servants."),
				pause(4)
			),
		},
	},

	s2_asses = {
		place = "benfarm",
		as = SERVANT,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "flock",
		cast = with(
			one(B, "Kish", "kish", { FARM[1] + 4, FARM[2] - 4 }, { face = { FARM[1] + 8, FARM[2] - 2 } }),
			one(B, "Saul", "saul", { FARM[1] + 6, FARM[2] - 6 }, { face = { FARM[1] + 4, FARM[2] - 4 } })
		),
		when = {
			["1SA 9:2"] = { look(B, FARM[1] + 6, FARM[2] - 6, 1.6, 5, 2.5) },
			["1SA 9:3"] = { look(B, FARM[1] + 8, FARM[2] - 2, 0.6, 6, 2) },
			["1SA 9:11"] = { look(B, WELL[1], WELL[2], 1.2, 8, 2) },
		},
		before = {
			["1SA 9:5"] = cut(with(one(B, "Saul", "saul", { -19.4, -12.6 }, { face = { -40, 30 } })), "benroad", true, "evening", "wayside"),
			["1SA 9:6"] = steps(goal("Before he turns back", { "answer" }, { part("Answer Saul", "do:benanswer") })),
			["1SA 9:8"] = steps(goal("Something to give", { "silver" }, { part("Feel in your pouch", "do:bensilver") })),
			["1SA 9:11"] = cut(with(
				one(B, "Saul", "saul", { WELL[1] + 4, WELL[2] + 4 }, { face = WELL }),
				one(B, "Maiden1", "maiden1", { WELL[1] + 1.4, WELL[2] + 0.4 }, { face = { WELL[1] + 4, WELL[2] + 4 } }),
				one(B, "Maiden2", "maiden2", { WELL[1] + 2.4, WELL[2] - 1 }, { face = { WELL[1] + 4, WELL[2] + 4 } })
			), "benwell", true, "evening", "city"),
		},
		beats = {
			[1] = steps(message("Gibeah", "A hill farm in Benjamin with stone pens. This morning the pens are open, and the asses are gone."), pause(1)),
			[3] = steps(
				cue("people", { add = true, cast = { one(B, "Saul", "saul", { FARM[1] + 6, FARM[2] - 6 }, { follow = 1 }) } }),
				goal("The lost asses", { "track" }, {
					part("Find the hoof prints", "do:benprint1"),
					part("Follow the trail", "do:benprint2"),
					part("Keep following", "do:benprint3"),
					part("Look for more", "do:benprint4"),
				}),
				pause(1)
			),
		},
	},

	s3_seer = {
		place = "bencity",
		as = SERVANT,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		done = { "track", "answer", "silver" },
		cast = with(
			one(B, "Saul", "saul", { CITY[1] + 10, CITY[2] + 6 }, { face = CITY }),
			one(B, "SamuelOld", "samuel", { CITY[1] + 6, CITY[2] + 1 }, { face = { CITY[1] + 10, CITY[2] + 6 } })
		),
		crowds = { crowd("guests", { HIGH[1] + 6, HIGH[2] + 4 }, HIGH, 30, 4) },
		when = {
			["1SA 9:18"] = { look(B, CITY[1] + 8, CITY[2] + 3, 1.5, 4, 2) },
			["1SA 9:22"] = { look(B, HIGH[1] + 4, HIGH[2] + 2, 1.2, 10, 2) },
		},
		before = {
			["1SA 9:22"] = cut(with(
				one(B, "Saul", "saul", { HIGH[1] + 3.6, HIGH[2] + 0.4 }, { face = { HIGH[1] + 8, HIGH[2] + 4 } }),
				one(B, "SamuelOld", "samuel", { HIGH[1] + 1.6, HIGH[2] + 1.4 }, { face = { HIGH[1] + 3.6, HIGH[2] + 0.4 } })
			), "benhigh", true, "sunset", "city"),
			["1SA 9:25"] = cut(with(
				one(B, "Saul", "saul", { CITY[1] + 6, CITY[2] }, { face = { CITY[1] + 4, CITY[2] + 1 } }),
				one(B, "SamuelOld", "samuel", { CITY[1] + 4, CITY[2] + 1 }, { face = { CITY[1] + 6, CITY[2] } })
			), "bencity", true, "dawn", "city", { cue("crowd", { id = "guests", act = "gone" }) }),
			["1SA 10:1"] = steps(
				cut(with(
					one(B, "Saul", "saul", { CITY[1] + 12, CITY[2] + 4 }, { face = { CITY[1] + 10, CITY[2] + 4 } }),
					one(B, "SamuelHorn", "samuel", { CITY[1] + 10, CITY[2] + 4 }, { face = { CITY[1] + 12, CITY[2] + 4 } })
				), "bencity", false, "dawn", "city"),
				look(B, CITY[1] + 11, CITY[2] + 4, 1.5, 14, 2)
			),
		},
		beats = {
			[4] = steps(goal("At the feast", { "feast" }, { part("Sit down in the chief place with Saul", "do:benseat") }), pause(1)),
			[6] = steps(
				message("Sent on ahead", "Samuel tells you to go on ahead down the road. You do. You look back once: the two of them are standing alone at the edge of the city."),
				pause(2)
			),
		},
	},

	s4_signs = {
		place = "benroad",
		as = SERVANT,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		done = { "track", "answer", "silver", "feast" },
		cast = with(
			one(B, "Saul", "saul", { 10, -5 }, { follow = 1 }),
			one(B, "HebMan2", "tombman1", { TOMB[1] + 2, TOMB[2] + 2 }, { face = { 10, -5 } }),
			one(B, "HebMan3", "tombman2", { TOMB[1] + 3, TOMB[2] + 0.6 }, { face = { 10, -5 } })
		),
		when = {
			["1SA 10:10"] = { cue("crowd", crowd("prophets", HILL, { 0, 0 }, 14, 5, { act = "sing" })), look(B, HILL[1], HILL[2], 1.4, 10, 2) },
			["1SA 10:14"] = { look(B, -2, -2, 1.5, 5, 2) },
		},
		before = {
			["1SA 10:14"] = steps(cue("people", { cast = with(
				one(B, "Saul", "saul", { -4, -2 }, { face = { -1, -3 } }),
				one(B, "SaulsUncle", "uncle", { -1, -3 }, { face = { -4, -2 } })
			), afresh = true })),
			["1SA 10:17"] = cut(with(one(B, "SamuelOld", "samuel", { MIZPEH[1] + 2, MIZPEH[2] - 2 }, { face = { 14, 34 } })), "benmizpeh", true, "day", "camp", { cue("crowd", crowd("tribes", { 14, 34 }, MIZPEH, 120, 6)) }),
		},
		beats = {
			[2] = steps(
				goal("The signs", nil, {
					walkTo("Two men, by Rachel's sepulchre", "benseen1", B, { TOMB[1] + 4, TOMB[2] + 1 }, 4),
				}),
				cue("people", { add = true, cast = {
					one(B, "BethelMan1", "bethel1", { TOMB[1] + 16, TOMB[2] + 6 }, { path = { { TOMB[1] + 30, TOMB[2] + 14 } }, pace = 0.8 }),
					one(B, "BethelMan2", "bethel2", { TOMB[1] + 15, TOMB[2] + 7.4 }, { path = { { TOMB[1] + 29, TOMB[2] + 15.4 } }, pace = 0.8 }),
					one(B, "BethelMan3", "bethel3", { TOMB[1] + 14, TOMB[2] + 5 }, { path = { { TOMB[1] + 28, TOMB[2] + 13 } }, pace = 0.8 }),
				} }),
				goal("The signs", nil, { walkTo("Three men going up, by the oak", "benseen2", B, { TOMB[1] + 16, TOMB[2] + 4 }, 4) }),
				cue("crowd", crowd("prophets", { HILL[1] + 4, HILL[2] - 2 }, { 10, 0 }, 14, 5, { act = "sing" })),
				cue("hear", { sound = "timbrel" }),
				goal("The signs", nil, { walkTo("Prophets with harps and drums, on the hill", "benseen3", B, { HILL[1] - 6, HILL[2] - 4 }, 5) }),
				message("Just as he said", "Every one of them, in the order Samuel named them."),
				pause(1)
			),
			[7] = steps(
				message("Where is he?", "His name has been called, and he is not here. Someone says he went toward the baggage."),
				goal("Hidden among the stuff", { "search" }, {
					all("Search the baggage", { "do:benheap1", "do:benheap2", "do:benheap3" }),
				}),
				cue("people", { add = true, cast = { one(B, "Saul", "saul", { BAGGAGE[1] + 2, BAGGAGE[2] + 4 }, { path = { { MIZPEH[1] + 4, MIZPEH[2] - 2 } }, pace = 1.2 }) } }),
				pause(2)
			),
		},
	},

	s5_gilgal = {
		place = "bengilgal",
		as = SERVANT,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "benjamin_full" },
		done = { "track", "answer", "silver", "feast", "search" },
		cast = with(one(B, "SaulKing", "saul", AT_GILGAL, { face = { GILGAL[1] + 10, GILGAL[2] } })),
		crowds = { crowd("army", { GILGAL[1] + 4, GILGAL[2] + 4 }, AT_GILGAL, 80, 7) },
		when = {
			["1SA 13:6"] = { cue("crowd", { id = "army", path = { { GILGAL[1] + 4, GILGAL[2] + 4 }, { 80, 40 } }, pace = 1.6 }) },
			["1SA 13:9"] = { show("benjamin_smoke", 2), look(B, GILGAL[1] - 8, GILGAL[2], 2, 14, 3) },
			["1SA 13:10"] = { cue("people", { add = true, cast = { one(B, "SamuelOld", "samuel", { 20, -10 }, { path = { { AT_GILGAL[1] - 3, AT_GILGAL[2] + 1 } }, pace = 1, face = AT_GILGAL }) } }) },
			["1SA 13:13"] = { look(B, AT_GILGAL[1] - 3, AT_GILGAL[2] + 1, 1.4, 4, 2) },
		},
		beats = {
			[3] = steps(
				goal("Seven days", { "count" }, { part("Count the tents", "do:bencount") }),
				hide("benjamin_full", 2),
				show("benjamin_few", 2),
				cue("crowd", crowd("army", { GILGAL[1] + 4, GILGAL[2] + 4 }, AT_GILGAL, 24, 7)),
				message("The seventh day", "Six hundred men are left, perhaps. Samuel has not come."),
				pause(2)
			),
		},
	},

	s6_amalek = {
		place = "bengilgal",
		as = SERVANT,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "day",
		around = "flock",
		show = { "benjamin_few" },
		done = { "track", "answer", "silver", "feast", "search", "count" },
		cast = with(
			one(B, "SamuelOld", "samuel", { AT_GILGAL[1] - 6, AT_GILGAL[2] }, { face = { AT_GILGAL[1] - 2, AT_GILGAL[2] } }),
			one(B, "SaulKing", "saul", { AT_GILGAL[1] - 2, AT_GILGAL[2] }, { face = { AT_GILGAL[1] - 6, AT_GILGAL[2] } }),
			flock(B, "sheep", "sheep", { AT_GILGAL[1] + 10, AT_GILGAL[2] + 6 }, 10),
			flock(B, "ox", "ox", { AT_GILGAL[1] + 14, AT_GILGAL[2] + 2 }, 4)
		),
		when = {
			["1SA 15:1"] = { look(B, AT_GILGAL[1] - 6, AT_GILGAL[2], 1.4, 5, 2) },
			["1SA 15:14"] = { look(B, AT_GILGAL[1] + 12, AT_GILGAL[2] + 4, 1, 6, 2), cue("hear", { sound = "bleat" }) },
			["1SA 15:22"] = { look(B, AT_GILGAL[1] - 6, AT_GILGAL[2], 1.4, 4, 2) },
			["1SA 15:27"] = { look(B, AT_GILGAL[1] - 4, AT_GILGAL[2], 1.2, 3, 2) },
			["1SA 15:34"] = { go("samuel", { { -24, -36 } }, 1.2), look(B, -10, -20, 1, 20, 3) },
		},
		beats = {
			[4] = steps(
				message("With the baggage", "The war is told only in the Bible's words. You are back with the baggage, driving the sheep and oxen that were kept."),
				pause(2)
			),
		},
	},
} :: { [string]: any }
