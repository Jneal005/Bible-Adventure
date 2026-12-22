--!strict
-- How episode 45 (JER 1, 36, 38, 39; LAM 3) is acted out. Jeremiah's call is a
-- cutaway years earlier in the fields of Anathoth. The player is an added young
-- servant in the king's house: he keeps the fire in the winterhouse while the roll
-- is cut and burned (36:22-23), and is one of the thirty men who draw Jeremiah up
-- out of the dungeon with rags and cords (38:10-13). The king's flight is torches
-- slipping out of a gate; Riblah (39:5-7) is text only. The burning city is fire
-- and smoke, with no one shown hurt. Lamentations 3:22-26 is placed at the first
-- sunrise on the road, without saying who wrote it. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Benjamin = require("../Benjamin")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a servant in the king's house"
local SO, BN = "solomon", "benjamin"
local HOUSE, COURT, SEAT, GATE, STORE = Solomon.HOUSE, Solomon.COURT, Solomon.SEAT, Solomon.GATE, Solomon.STORE
local FARM = Benjamin.FARM
local HEARTH = { SEAT[1] + 3, SEAT[2] - 4 }
local PIT = { -14, 22 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

return {
	s1_call = {
		place = "benfarm",
		hold = true,
		land = BN,
		dark = true,
		rise = true,
		light = "dawn",
		around = "wayside",
		cast = with(one(BN, "JeremiahYoung", "jeremiah", { FARM[1] + 10, FARM[2] - 8 }, { face = { FARM[1] + 16, FARM[2] - 12 } })),
		when = {
			["JER 1:4"] = { look(BN, FARM[1] + 10, FARM[2] - 8, 1.5, 6, 3) },
			["JER 1:9"] = { cue("light", { light = "day", fade = 4 }) },
		},
		beats = {
			[1] = steps(message("Anathoth", "Years earlier, in the days of king Josiah: a young man in the fields."), pause(2)),
		},
	},

	s2_roll = {
		place = "solseat",
		as = SERVANT,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		show = { "solomon_house", "solomon_hearth" },
		cast = with(
			one(SO, "Jehoiakim", "king", { SEAT[1], SEAT[2] - 0.6 }, { face = HEARTH }),
			one(SO, "Shaphan", "jehudi", { HEARTH[1] + 1.6, HEARTH[2] - 1.4 }, { face = SEAT })
		),
		when = {
			["JER 36:9"] = { look(SO, COURT[1], COURT[2], 2, 12, 2) },
			["JER 36:20"] = { look(SO, SEAT[1], SEAT[2] - 0.6, 1.6, 5, 2) },
			["JER 36:23"] = { look(SO, HEARTH[1], HEARTH[2], 0.8, 3, 3) },
		},
		before = {
			["JER 36:4"] = cut(with(
				one(SO, "Jeremiah", "jeremiah", { STORE[1] - 2, STORE[2] - 5 }, { face = { STORE[1] + 0.4, STORE[2] - 6 } }),
				one(SO, "Baruch", "baruch", { STORE[1] + 0.4, STORE[2] - 6 }, { face = { STORE[1] - 2, STORE[2] - 5 } })
			), "solseat", false, "day", "inside"),
			["JER 36:9"] = cut(with(one(SO, "Baruch", "baruch", { COURT[1] + 2, COURT[2] + 2 }, { face = { COURT[1] + 8, COURT[2] + 4 } })), "solcourt", false, "day", "city", {
				cue("crowd", crowd("people", SO, { COURT[1] + 10, COURT[2] + 4 }, COURT, 40, 3)),
			}),
			["JER 36:20"] = cut(with(
				one(SO, "Jehoiakim", "king", { SEAT[1], SEAT[2] - 0.6 }, { face = HEARTH }),
				one(SO, "Shaphan", "jehudi", { HEARTH[1] + 1.6, HEARTH[2] - 1.4 }, { face = SEAT })
			), "solseat", true, "inside", "inside", { cue("crowd", { id = "people", act = "gone" }) }),
		},
		beats = {
			[3] = steps(message("Column after column", "Jeremiah speaks; Baruch writes, with ink, column after column down a long roll."), pause(3)),
			[8] = steps(
				goal("The winterhouse", { "hearth" }, { part("Keep the fire going on the hearth", "do:solfire") }),
				pause(1)
			),
			[10] = steps(message("Into the fire", "Every few columns the king cuts them off with a penknife and drops them on the fire you are tending. You can only watch the words burn."), cue("hear", { sound = "rustle" }), pause(4)),
		},
	},

	s3_dungeon = {
		place = "solseat",
		as = SERVANT,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "cool",
		around = "hush",
		show = { "solomon_house", "solomon_cistern" },
		done = { "hearth" },
		cast = with(one(SO, "Zedekiah", "king", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] - 4 } })),
		when = {
			["JER 38:6"] = { look(SO, PIT[1], PIT[2], 0.6, 5, 3) },
			["JER 38:7"] = { look(SO, SEAT[1], SEAT[2] - 2, 1.6, 5, 2) },
			["JER 38:13"] = { look(SO, PIT[1], PIT[2], 1.2, 5, 2) },
		},
		before = {
			["JER 38:7"] = steps(cue("people", { add = true, cast = { one(SO, "EbedMelech", "ebedmelech", { SEAT[1] - 2, SEAT[2] - 4 }, { face = SEAT }) } })),
			["JER 38:13"] = steps(cue("people", { add = true, cast = { one(SO, "Jeremiah", "jeremiah", { PIT[1] + 2, PIT[2] - 1.6 }, { face = { PIT[1] + 4, PIT[2] - 3 } }) } })),
		},
		beats = {
			[1] = steps(message("The siege", "Years later. Babylon's army round the city, food running out, the walls watched day and night. Inside the prison yard there is a dry cistern, deep in mire."), pause(3)),
			[8] = steps(
				cue("people", { add = true, cast = { one(SO, "EbedMelech", "ebedmelech", { STORE[1] - 5, STORE[2] - 4 }, { follow = 1 }) } }),
				goal("Old cast clouts", { "rags" }, {
					part("Gather old rags from the storeroom", "do:solrags"),
					part("Let them down on the cords", "do:solcistern"),
				}),
				pause(1)
			),
			[10] = steps(
				cue("people", { add = true, cast = { one(SO, "Hewer1", "puller1", { PIT[1] + 1.4, PIT[2] - 2.6 }, { face = PIT }), one(SO, "Hewer2", "puller2", { PIT[1] + 2.8, PIT[2] - 2 }, { face = PIT }) } }),
				goal("Draw him up", { "pull" }, { part("Pull with the others, steadily", "do:solpull") }),
				pause(1)
			),
		},
	},

	s4_fall = {
		place = "solseat",
		as = SERVANT,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_house", "solomon_cistern" },
		done = { "hearth", "rags", "pull" },
		when = {
			["JER 39:1"] = { look(SO, 74, 10, 2, 30, 3) },
			["JER 39:4"] = { look(SO, GATE[1], GATE[2], 1.4, 14, 3), cue("crowd", crowd("flight", SO, { GATE[1] - 4, GATE[2] }, { 80, 30 }, 8, 2, { torches = true, path = { { GATE[1] - 4, GATE[2] }, { 78, 40 } }, pace = 2 })) },
			["JER 39:8"] = { show("solomon_burning", 2), cue("light", { light = "sunset", fade = 3 }), cue("hear", { sound = "groan" }) },
			["JER 39:9"] = { look(SO, GATE[1] + 4, GATE[2] + 4, 1.6, 14, 3) },
			["JER 39:15"] = { look(SO, PIT[1] + 2, PIT[2] - 1.6, 1.6, 5, 2) },
		},
		before = {
			["JER 39:9"] = cut(with(
				one(SO, "Chaldean", "guard1", { GATE[1] + 2, GATE[2] - 3 }, { face = GATE }),
				one(SO, "Chaldean", "guard2", { GATE[1] + 2, GATE[2] + 3 }, { face = GATE })
			), "solgate", true, "dawn", "hush", { cue("crowd", crowd("captives", SO, { GATE[1] + 8, GATE[2] + 4 }, { 80, 40 }, 60, 6, { path = { { GATE[1] + 8, GATE[2] + 4 }, { 78, 44 } }, pace = 0.6 })) }),
			["JER 39:11"] = steps(cue("people", { add = true, cast = {
				one(SO, "EbedMelech", "ebedmelech", { GATE[1] - 4, GATE[2] + 6 }, { face = GATE }),
				one(SO, "Jeremiah", "jeremiah", { GATE[1] - 6, GATE[2] + 4 }, { face = GATE }),
			} })),
		},
		beats = {
			[3] = steps(message("By night", "Torches slipping out of a gate in the dark. What happened to the king afterwards is told only in the words of the text."), pause(3)),
			[5] = steps(
				cue("people", { add = true, cast = { one(SO, "OldWoman", "oldwoman", { SEAT[1] + 4, SEAT[2] + 2 }, { follow = 1 }) } }),
				goal("Out of the burning city", nil, { walkTo("Get to the gate through the smoke, helping the old woman", "solflee", SO, { GATE[1] - 6, GATE[2] + 2 }, 5) }),
				message("Out", "Smoke and falling timbers behind you. Soldiers at the gate are sorting people into lines."),
				pause(1)
			),
			[9] = steps(message("Free", "From the line of captives you see Ebed-melech standing free, and Jeremiah brought out from where he was kept and set free."), pause(3)),
		},
	},

	s5_mercies = {
		place = "benfarm",
		as = SERVANT,
		wear = "own",
		land = BN,
		dark = true,
		rise = true,
		light = "dawn",
		around = "far",
		done = { "hearth", "rags", "pull" },
		crowds = { crowd("captives", BN, { FARM[1] + 14, FARM[2] - 6 }, { FARM[1] + 40, FARM[2] - 40 }, 50, 8) },
		when = {
			["LAM 3:22"] = { look(BN, FARM[1] + 40, FARM[2] + 20, 4, 40, 6), cue("light", { light = "day", fade = 8 }) },
		},
		beats = {
			[1] = steps(
				message("North", "The long walk toward Babylon has begun."),
				goal("Looking back", nil, { walkTo("Climb the rise and look back south", "benlookback", BN, { FARM[1] + 20, FARM[2] - 2 }, 5) }),
				message("Smoke", "Far to the south, smoke still hangs over Jerusalem."),
				pause(2)
			),
			[4] = steps(message("New every morning", "These verses are placed here because they speak of this same loss. The game does not say who wrote them. Saved to your journal."), pause(4)),
		},
	},
} :: { [string]: any }
