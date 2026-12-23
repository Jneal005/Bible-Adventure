--!strict
-- How episode 32 (1SA 1-3) is acted out. The player is an added young Levite
-- helper at the house of the LORD in Shiloh, who grows up beside Samuel. The
-- player never goes inside the house and never hears the LORD's voice: only
-- Samuel's answers and running feet. The lamp of God (3:3) is tended inside by
-- Samuel; the player only hands him the oil at the door. Offerings are smoke from
-- far off, and no animal is shown killed. God is not drawn.

local Kit = require("../StageKit")
local Shiloh = require("../Shiloh")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local HELPER = "a young Levite helper"
local SH = "shiloh"
local DOOR, POST, COURT, SLEEP, CAMPS = Shiloh.DOOR, Shiloh.POST, Shiloh.COURT, Shiloh.SLEEP, Shiloh.CAMPS

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = SH, at = at, face = face, count = count, herds = 0.15, loose = 1.5, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local ELI = one(SH, "Eli", "eli", POST, { face = { 16, -2 } })
local FAMILY = with(
	one(SH, "Elkanah", "elkanah", { 32, -12 }, { face = { 36, -16 } }),
	one(SH, "Hannah", "hannah", { 30.4, -13.4 }, { face = { 36, -16 } }),
	one(SH, "Peninnah", "peninnah", { 34, -11 }, { face = { 30.4, -13.4 } })
)
-- At night in the court: Samuel lying down near the door, Eli in his place.
local NIGHT = with(
	one(SH, "SamuelYouth", "samuel", { DOOR[1] + 3, DOOR[2] + 3.6 }, { face = DOOR }),
	one(SH, "EliOld", "eli", { POST[1] - 1, POST[2] - 4 }, { lies = 1, face = DOOR })
)

return {
	s1_hannah = {
		place = "shicourt",
		as = HELPER,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "shiloh_shut" },
		cast = with(ELI, FAMILY),
		crowds = { crowd("pilgrims", { 40, -4 }, DOOR, 50, 2) },
		when = {
			["1SA 1:4"] = { show("shiloh_smoke", 3), look(SH, 16, 0, 2, 16, 3) },
			["1SA 1:7"] = { look(SH, 30.4, -13.4, 1.4, 5, 2) },
			["1SA 1:9"] = { go("hannah", { { DOOR[1] + 4, DOOR[2] + 2 } }, 1), look(SH, POST[1], POST[2], 1.2, 6, 2) },
			["1SA 1:12"] = { look(SH, DOOR[1] + 4, DOOR[2] + 2, 1.4, 4, 2) },
			["1SA 1:17"] = { look(SH, POST[1], POST[2], 1.2, 4, 2) },
			["1SA 1:19"] = { hide("shiloh_smoke", 2), cue("crowd", { id = "pilgrims", act = "gone" }) },
			["1SA 1:24"] = { show("shiloh_smoke", 3) },
			["1SA 1:26"] = { look(SH, POST[1] + 1.4, POST[2] + 1.4, 1.3, 4, 2) },
		},
		before = {
			["1SA 1:21"] = cut(with(
				one(SH, "Elkanah", "elkanah", { 32, -12 }, { face = { 30.4, -13.4 } }),
				one(SH, "HannahBaby", "hannah", { 30.4, -13.4 }, { face = { 32, -12 } })
			), "shicamps", true, "day", "camp", { hide("shiloh_smoke", 0) }),
			["1SA 1:24"] = cut(with(
				ELI,
				one(SH, "Hannah", "hannah", { POST[1] + 2.4, POST[2] + 1.4 }, { face = POST }),
				one(SH, "SamuelSmall", "samuel", { POST[1] + 2.2, POST[2] + 2.6 }, { face = POST }),
				one(SH, "Elkanah", "elkanah", { POST[1] + 4, POST[2] + 2 }, { face = POST })
			), "shidoor", true, "day", "camp"),
		},
		beats = {
			[1] = steps(message("Shiloh", "A hilltop town in mount Ephraim, and the house of the LORD with its doorposts, and Eli's seat beside them. It is the yearly feast, and families are arriving with animals and baskets."), pause(1)),
			[4] = steps(
				goal("Feast day", { "chores" }, {
					part("Fill a water jar at the well", "do:shifill"),
					part("Pour it into the big jars by the court", "do:shijars"),
					part("Carry firewood to the court", "do:shiwood"),
					part("Show a family where to camp", "do:shiguide"),
				}),
				pause(1)
			),
			[12] = steps(message("Smoke", "Smoke goes up from the altar. You see only that, from across the court."), pause(2)),
		},
	},

	s2_song = {
		place = "shifar",
		hold = true,
		land = SH,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "shiloh_shut" },
		done = { "chores" },
		cast = with(
			ELI,
			one(SH, "Hannah", "hannah", { POST[1] + 2.4, POST[2] + 1.4 }, { face = { 30, 0 } }),
			one(SH, "SamuelSmall", "samuel", { POST[1] + 2.2, POST[2] + 2.6 }, { face = POST })
		),
		when = {
			["1SA 2:1"] = { look(SH, POST[1] + 2.4, POST[2] + 1.4, 1.4, 6, 3) },
			["1SA 2:6"] = { look(SH, 0, 0, 6, 40, 4) },
			["1SA 2:11"] = { go("hannah", { { 40, 10 }, { 70, 30 } }, 1.2), look(SH, 40, 10, 1, 20, 3) },
		},
		before = {
			["1SA 2:11"] = steps(cue("people", { add = true, cast = { one(SH, "Elkanah", "elkanah", { POST[1] + 4, POST[2] + 2 }, { path = { { 40, 12 }, { 70, 32 } }, pace = 1.2 }) } })),
		},
		beats = {
			[3] = steps(message("Hannah's song", "Kept in your journal as Hannah's song."), pause(2)),
			[5] = steps(
				cut(with(ELI, one(SH, "SamuelSmall", "samuel", { 22, 4 }, { follow = 1 })), "shicourt", true, "day", "camp"),
				goal("The new boy", { "show" }, {
					part("Show Samuel where the water is", "do:shishow1"),
					part("Show him where the lamp things are kept", "do:shishow2"),
					part("Show him where he will sleep", "do:shishow3"),
				}),
				pause(1)
			),
		},
	},

	s3_sons = {
		place = "shicamps",
		as = HELPER,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "shiloh_shut", "shiloh_smoke" },
		done = { "chores", "show" },
		cast = with(
			one(SH, "HebMan2", "worshipper", { CAMPS[1] - 4, CAMPS[2] + 2 }, { face = { CAMPS[1] - 2, CAMPS[2] + 2 } }),
			one(SH, "PriestServant", "servant", { CAMPS[1] + 2, CAMPS[2] + 4 }, { path = { { CAMPS[1] - 1.6, CAMPS[2] + 2.4 } }, pace = 1.2, face = { CAMPS[1] - 2, CAMPS[2] + 2 } })
		),
		when = {
			["1SA 2:13"] = { look(SH, CAMPS[1] - 2, CAMPS[2] + 2, 0.8, 4, 2) },
			["1SA 2:16"] = { look(SH, CAMPS[1] - 4, CAMPS[2] + 2, 1.5, 3, 2) },
		},
		before = {
			["1SA 2:18"] = cut(with(
				ELI,
				one(SH, "SamuelEphod", "samuel", { DOOR[1] + 3, DOOR[2] + 2 }, { face = POST })
			), "shicourt", true, "day", "camp"),
		},
		beats = {
			[3] = steps(message("The fleshhook", "The priest's servant pushes a three-pronged hook into the family's pot and takes what comes up. The man's face falls. You can only watch."), pause(3)),
			[5] = steps(
				cue("people", { add = true, cast = { one(SH, "Hannah", "hannah", { 26, 6 }, { path = { { COURT[1] + 7, COURT[2] - 3 } }, pace = 1.2 }) } }),
				message("Every year", "Every year his mother comes up with a new little coat, a size bigger."),
				goal("The little coat", { "coat" }, { part("Help Samuel try on the new coat", "do:shicoat") }),
				pause(2)
			),
		},
	},

	s4_call = {
		place = "shinight",
		as = HELPER,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "shiloh_shut", "shiloh_sleepers" },
		done = { "chores", "show", "coat" },
		cast = with(
			one(SH, "SamuelYouth", "samuel", { DOOR[1] + 3, DOOR[2] + 2 }, { face = DOOR }),
			one(SH, "EliOld", "eli", POST, { face = { 16, -2 } })
		),
		when = {
			["1SA 3:4"] = { go("samuel", { { POST[1] - 1, POST[2] - 3 } }, 2.4), cue("hear", { sound = "rustle" }) },
			["1SA 3:5"] = { go("samuel", { { DOOR[1] + 3, DOOR[2] + 3.6 } }, 1.4) },
			["1SA 3:6"] = { go("samuel", { { POST[1] - 1, POST[2] - 3 } }, 2.4), cue("hear", { sound = "rustle" }) },
			["1SA 3:7"] = { go("samuel", { { DOOR[1] + 3, DOOR[2] + 3.6 } }, 1.4) },
			["1SA 3:8"] = { go("samuel", { { POST[1] - 1, POST[2] - 3 } }, 2.4), cue("hear", { sound = "rustle" }), look(SH, POST[1] - 1, POST[2] - 4, 0.6, 4, 2) },
			["1SA 3:9"] = { go("samuel", { { DOOR[1] + 3, DOOR[2] + 3.6 } }, 1.4) },
			["1SA 3:10"] = { look(SH, DOOR[1] + 3, DOOR[2] + 3.6, 0.6, 3, 2) },
			["1SA 3:16"] = { look(SH, POST[1], POST[2], 1.2, 4, 2) },
		},
		before = {
			["1SA 3:4"] = steps(cue("people", { cast = NIGHT, afresh = true }), cue("light", { light = "night", fade = 3 })),
			["1SA 3:15"] = steps(cue("sleep", { seconds = 1.2 }), cue("light", { light = "dawn", fade = 0.5 }), cue("people", { cast = with(
				one(SH, "SamuelYouth", "samuel", { DOOR[1] + 1.4, DOOR[2] + 1.6 }, { face = DOOR }),
				one(SH, "EliOld", "eli", { POST[1] - 1, POST[2] - 4 }, { lies = 1, face = DOOR })
			), afresh = true }), cue("wake", { seconds = 1.5 })),
			["1SA 3:16"] = steps(cue("people", { cast = with(
				one(SH, "SamuelYouth", "samuel", { DOOR[1] + 2.6, DOOR[2] + 0.4 }, { face = POST }),
				one(SH, "EliOld", "eli", POST, { face = { DOOR[1] + 2.6, DOOR[2] + 0.4 } })
			), afresh = true })),
			["1SA 3:19"] = cut(with(
				one(SH, "Samuel", "samuel", { COURT[1] + 4, COURT[2] }, { face = { 30, 0 } })
			), "shicourt", true, "bright", "camp", { show("shiloh_open", 0), hide("shiloh_shut", 0), hide("shiloh_sleepers", 0), cue("crowd", crowd("listeners", { 30, 0 }, COURT, 60, 9)) }),
		},
		beats = {
			[2] = steps(
				goal("Evening", { "lamp" }, {
					part("Fill the small jar with oil", "do:shioil"),
					part("Hand Samuel the oil at the door", "do:shihand"),
					part("Lie down on your mat in the court", "do:shimat"),
				}),
				pause(1)
			),
			[6] = steps(message("Running feet", "Three times you wake to Samuel running past to Eli. You hear nothing else. The third time, Eli sits up for a long while."), pause(2)),
			[10] = steps(
				hide("shiloh_sleepers", 0),
				goal("Morning", { "doors" }, { part("Help Samuel open the doors", "do:shidoors") }),
				hide("shiloh_shut", 1),
				show("shiloh_open", 1),
				message("Quiet", "He does not say anything. He does not look at Eli's seat."),
				pause(2)
			),
		},
	},
} :: { [string]: any }
