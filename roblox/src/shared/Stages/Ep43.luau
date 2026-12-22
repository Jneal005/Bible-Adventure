--!strict
-- How episode 43 (ISA 6, 2CH 32, 2KI 18-20) is acted out. Isaiah's vision is a
-- cutaway years earlier at the house of the LORD: smoke fills the house, the
-- seraphims are heard as wings and are not drawn, and the player never goes inside.
-- The player is an added young watchman of Jerusalem: he blocks the springs, digs in
-- the tunnel from the Gihon, and keeps watch on the wall, where, like the people, he
-- answers Rab-shakeh "not a word" (2KI 18:36). The prayer is heard from the gate of
-- the court. 2KI 19:35 and 19:37 are text only: at dawn the far camp's fires are
-- out and nothing moves. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Zion = require("../Zion")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local WATCHMAN = "a young watchman of Jerusalem"
local SO, Z = "solomon", "zion"
local HOUSE, PORCH, COURT, GATE = Solomon.HOUSE, Solomon.PORCH, Solomon.COURT, Solomon.GATE
local SPRING = Zion.SPRING
local OUTSIDE = { GATE[1] + 8, GATE[2] + 4 } -- Rab-shakeh, before the gate

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local ON_THE_WALL = with(
	one(SO, "Wallman", "wall1", { GATE[1] - 3, GATE[2] - 4 }, { face = OUTSIDE }),
	one(SO, "Wallman", "wall2", { GATE[1] - 3, GATE[2] + 5 }, { face = OUTSIDE }),
	one(SO, "Eliakim", "eliakim", { GATE[1] + 1, GATE[2] }, { face = OUTSIDE }),
	one(SO, "Shebna", "shebna", { GATE[1] + 1, GATE[2] + 1.6 }, { face = OUTSIDE })
)
local ASSYRIANS = with(
	one(SO, "Rabshakeh", "rabshakeh", OUTSIDE, { face = GATE }),
	one(SO, "AssyrianSoldier", "soldier1", { OUTSIDE[1] + 2, OUTSIDE[2] - 2 }, { face = GATE }),
	one(SO, "AssyrianSoldier", "soldier2", { OUTSIDE[1] + 2, OUTSIDE[2] + 2 }, { face = GATE })
)

return {
	s1_vision = {
		place = "solcourt",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "dream",
		around = "hush",
		show = { "solomon_house" },
		cast = with(one(SO, "IsaiahYoung", "isaiah", { PORCH[1] + 6, PORCH[2] }, { face = PORCH })),
		when = {
			["ISA 6:1"] = { look(SO, HOUSE[1], HOUSE[2], 6, 24, 3) },
			["ISA 6:3"] = { cue("hear", { sound = "wings" }) },
			["ISA 6:4"] = { cue("shake", { fade = 1, size = 0.3 }), show("solomon_cloud", 2) },
			["ISA 6:5"] = { look(SO, PORCH[1] + 6, PORCH[2], 1.5, 4, 2) },
			["ISA 6:6"] = { cue("hear", { sound = "wings" }) },
		},
		beats = {
			[1] = steps(message("Years earlier", "The northern kingdom of Israel kept turning to other gods, and fell to Assyria. Saved to your journal."), pause(3)),
			[6] = steps(message("Here am I", "Saved to your journal."), pause(2)),
		},
	},

	s2_tunnel = {
		place = "zionspring",
		as = WATCHMAN,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		cast = with(
			one(Z, "Hewer1", "digger1", { SPRING[1] - 12, SPRING[2] + 4 }, { face = { SPRING[1] - 14, SPRING[2] + 6 } }),
			one(Z, "Hewer2", "digger2", { SPRING[1] + 3, SPRING[2] - 1 }, { face = SPRING })
		),
		when = {
			["2CH 32:2"] = { look(Z, SPRING[1], SPRING[2], 2, 16, 3) },
			["2CH 32:30"] = { look(Z, SPRING[1], SPRING[2] - 2, 1, 4, 2), cue("light", { light = "dim", fade = 2 }) },
		},
		beats = {
			[2] = steps(
				goal("No water for them", { "stop" }, {
					part("Fill in a spring outside the walls", "do:zionstop1"),
					part("Dam and cover the brook", "do:zionstop2"),
				}),
				pause(1)
			),
			[5] = steps(
				message("Into the rock", "A narrow passage cut through the rock from the spring. One small lamp. Another crew is digging toward you from the other end."),
				goal("Two crews", { "tunnel" }, { part("Chip forward, and listen", "do:ziontunnel") }),
				message("Through", "The last thin wall of rock breaks. Lamplight on the other side, and shouting."),
				pause(1)
			),
			[6] = steps(message("Found in the rock", "A tunnel cut through rock really does run from the Gihon spring to the pool of Siloam. An old Hebrew inscription found inside tells of two crews meeting."), cue("light", { light = "day", fade = 2 }), pause(4)),
		},
	},

	s3_rabshakeh = {
		place = "solgate",
		as = WATCHMAN,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "solomon_house", "solomon_assyria", "solomon_fires" },
		done = { "stop", "tunnel" },
		cast = ON_THE_WALL,
		when = {
			["2KI 18:13"] = { look(SO, 77, 20, 2, 40, 3) },
			["2KI 18:19"] = { look(SO, OUTSIDE[1], OUTSIDE[2], 1.6, 6, 2) },
			["2KI 18:26"] = { look(SO, GATE[1] + 1, GATE[2] + 0.8, 1.6, 5, 2) },
			["2KI 18:28"] = { look(SO, OUTSIDE[1], OUTSIDE[2], 1.8, 8, 2) },
			["2KI 18:37"] = { go("eliakim", { { 40, 0 } }, 1, { gone = true }), go("shebna", { { 40, 2 } }, 1, { gone = true }) },
		},
		before = {
			["2KI 18:17"] = steps(cue("people", { add = true, cast = ASSYRIANS })),
		},
		beats = {
			[2] = steps(message("The army", "Tents from one end of the valley to the other, siege towers far off, chariots. Lachish has already fallen."), pause(2)),
			[9] = steps(message("Answer him not", "You want to shout back. The order was: answer him not. You keep your mouth shut and keep watching."), pause(4)),
		},
	},

	s4_prayer = {
		place = "solcourt",
		as = WATCHMAN,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "solomon_house", "solomon_assyria", "solomon_fires" },
		done = { "stop", "tunnel" },
		cast = with(one(SO, "HezekiahSackcloth", "hezekiah", { COURT[1] + 4, COURT[2] + 2 }, { face = PORCH })),
		when = {
			["2KI 19:1"] = { look(SO, COURT[1] + 4, COURT[2] + 2, 1.5, 6, 2) },
			["2KI 19:14"] = { go("hezekiah", { { PORCH[1] + 4, PORCH[2] } }, 0.8), look(SO, PORCH[1] + 4, PORCH[2], 1.4, 6, 2) },
		},
		beats = {
			[6] = steps(
				goal("At the gate of the court", { "duty" }, { part("Stand your watch at the gate", "do:solduty") }),
				message("From outside", "You see the king spread the letter out, and you hear him praying from where you stand."), pause(3)),
		},
	},

	s5_dawn = {
		place = "solgate",
		as = WATCHMAN,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_house", "solomon_assyria", "solomon_fires" },
		done = { "stop", "tunnel", "duty" },
		cast = with(one(SO, "Wallman", "wall1", { GATE[1] - 3, GATE[2] - 4 }, { face = { 76, 20 } })),
		when = {
			["2KI 19:20"] = { look(SO, 76, 20, 2, 30, 3) },
			["2KI 19:35"] = { look(SO, 77, 20, 1, 40, 4) },
		},
		before = {
			["2KI 19:35"] = steps(hide("solomon_fires", 3), cue("light", { light = "dawn", fade = 4 })),
		},
		beats = {
			[3] = steps(
				goal("The night watch", { "rampart" }, {
					part("Walk the rampart by the gate", "do:solwatch1"),
					part("To the south corner", "do:solwatch2"),
					part("To the north corner", "do:solwatch3"),
				}),
				pause(1)
			),
			[5] = steps(message("Dawn", "The campfires are out. Nothing moves in the camp, far off."), pause(3)),
			[7] = steps(message("Far away", "Told only in the words of the text."), pause(2)),
		},
	},
} :: { [string]: any }
