--!strict
-- How episode 44 (2KI 22-23) is acted out. The player is an added young worker
-- among the carpenters, builders and masons repairing the house of the LORD. He
-- works in the court and the side chambers, never in the holy place. The text
-- says Hilkiah found the book (22:8), so the player only clears the way and
-- carries lamps. The reading before the king is a cutaway; the player hears
-- afterwards that the king tore his clothes. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, cut = Kit.look, Kit.go, Kit.show, Kit.cut
local WORKER = "a young builder"
local SO = "solomon"
local HOUSE, PORCH, COURT, SEAT = Solomon.HOUSE, Solomon.PORCH, Solomon.COURT, Solomon.SEAT
local CHAMBERS = { HOUSE[1], HOUSE[2] + 9 } -- the side chambers, outside the house
local COLLEGE = { 45, 40 } -- Huldah's door in the new quarter

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = SO, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local MESSENGERS = with(
	one(SO, "Hilkiah", "hilkiah", { COLLEGE[1] - 4, COLLEGE[2] - 2 }, { follow = 1 }),
	one(SO, "Shaphan", "shaphan", { COLLEGE[1] - 5, COLLEGE[2] - 1 }, { follow = 1 })
)

return {
	s1_repairs = {
		place = "solsite",
		as = WORKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		show = { "solomon_house" },
		cast = with(
			one(SO, "Hewer1", "mason1", { CHAMBERS[1] - 6, CHAMBERS[2] + 1 }, { face = HOUSE }),
			one(SO, "Hewer2", "mason2", { CHAMBERS[1] + 6, CHAMBERS[2] + 1 }, { face = HOUSE })
		),
		when = {
			["2KI 22:1"] = { look(SO, HOUSE[1], HOUSE[2], 5, 24, 3) },
			["2KI 22:3"] = { look(SO, CHAMBERS[1], CHAMBERS[2], 1.6, 8, 2) },
		},
		beats = {
			[1] = steps(message("Years of neglect", "After Hezekiah, the kings Manasseh and Amon led the people to worship other gods. The house has been left to fall apart. Saved to your journal."), pause(3)),
			[4] = steps(
				goal("Repair the breaches", { "repair" }, {
					part("Lift a block of hewn stone", "do:solhewn"),
					part("Set it in the breach", "do:solbreach"),
					part("Shoulder a new beam", "do:soltimber"),
					part("Fit it in place of the rotten one", "do:solbeam"),
					part("Clear out the dust and broken pots", "do:solsweep"),
				}),
				pause(1)
			),
		},
	},

	s2_found = {
		place = "solsite",
		as = WORKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "dim",
		around = "hush",
		show = { "solomon_house" },
		done = { "repair" },
		cast = with(one(SO, "Hilkiah", "hilkiah", { CHAMBERS[1] - 4, CHAMBERS[2] + 2 }, { face = CHAMBERS })),
		when = {
			["2KI 22:8"] = { look(SO, CHAMBERS[1], CHAMBERS[2] - 1, 1.4, 4, 2) },
		},
		before = {
			["2KI 22:9"] = cut(with(
				one(SO, "Josiah", "josiah", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] - 4 } }),
				one(SO, "Shaphan", "shaphan", { SEAT[1], SEAT[2] - 4 }, { face = SEAT })
			), "solseat", false, "day", "inside"),
			["2KI 22:12"] = steps(cue("people", { cast = with(
				one(SO, "JosiahRent", "josiah", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] - 4 } }),
				one(SO, "Hilkiah", "hilkiah", { SEAT[1] - 1.4, SEAT[2] - 4 }, { face = SEAT }),
				one(SO, "Shaphan", "shaphan", { SEAT[1] + 1.4, SEAT[2] - 4 }, { face = SEAT })
			), afresh = true })),
		},
		beats = {
			[1] = steps(
				goal("The dark storeroom", { "storeroom" }, {
					part("Drag the heavy chest aside", "do:solchest1"),
					part("Clear the rubble", "do:solchest2"),
					part("Drag the last chest clear", "do:solchest3"),
				}),
				go("hilkiah", { { CHAMBERS[1], CHAMBERS[2] - 1.4 } }, 0.8),
				pause(2)
			),
			[5] = steps(message("Torn clothes", "You were not in the king's room. Afterwards, everyone is saying it: when he heard the words, the king tore his clothes."), pause(3)),
		},
	},

	s3_huldah = {
		place = "solseat",
		as = WORKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		show = { "solomon_house" },
		done = { "repair", "storeroom" },
		cast = MESSENGERS,
		when = {
			["2KI 22:14"] = { look(SO, COLLEGE[1], COLLEGE[2], 1.6, 6, 2) },
		},
		before = {
			["2KI 22:15"] = steps(cue("people", { add = true, cast = { one(SO, "Huldah", "huldah", { COLLEGE[1] + 1.4, COLLEGE[2] - 1 }, { face = { COLLEGE[1] - 3, COLLEGE[2] - 1 } }) } })),
		},
		beats = {
			[1] = steps(
				message("The new quarter", "Narrow lanes, and the king's messengers need a light. You carry the lamp."),
				goal("To Huldah's door", { "huldah" }, {
					part("Take up a lamp", "do:soltorch"),
					part("Light the way to her door", "do:solcollege"),
				}),
				pause(1)
			),
		},
	},

	s4_covenant = {
		place = "solcourt",
		as = WORKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "solomon_house" },
		done = { "repair", "storeroom", "huldah" },
		cast = with(one(SO, "Josiah", "josiah", { PORCH[1] + 6, PORCH[2] + 3 }, { face = { COURT[1] + 10, COURT[2] + 4 } })),
		crowds = { crowd("people", { COURT[1] + 12, COURT[2] + 2 }, PORCH, 140, 7) },
		when = {
			["2KI 23:1"] = { look(SO, PORCH[1] + 6, PORCH[2] + 3, 1.8, 10, 2) },
			["2KI 23:3"] = { cue("crowd", { id = "people", act = "stand" }) },
			["2KI 23:21"] = { look(SO, 22, 40, 1.4, 10, 2) },
		},
		before = {
			["2KI 23:21"] = cut(with(one(SO, "Elder3", "father", { 21, 41 }, { face = { 22.6, 39.8 } })), "solseat", true, "evening", "city"),
		},
		beats = {
			[3] = steps(
				goal("The covenant", { "covenant" }, { part("Stand with all the people", "do:solstand") }),
				pause(0.5)
			),
			[4] = steps(message("The land made clean", "Josiah removed the idols and the high places from the land. Saved to your journal."), pause(3)),
			[6] = steps(
				goal("The passover", { "passover" }, {
					part("Knead the dough with no leaven", "do:solunleaven"),
					part("Gather the bitter herbs", "do:solherbs"),
					part("Turn the roast on the fire", "do:solroast"),
				}),
				pause(1)
			),
		},
	},
} :: { [string]: any }
