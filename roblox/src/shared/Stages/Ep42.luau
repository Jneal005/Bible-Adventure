--!strict
-- How episode 42 (Jonah 1-4) is acted out. The player is an added young mariner on
-- the ship from Joppa, then an added young Ninevite. Jonah is drawn as a man and
-- speaks only his KJV lines. When he is cast forth the sea goes calm; the fish is
-- a dark shape passing under the water, and chapter 2 is heard in darkness. The
-- gourd is a short time-lapse on the hillside. The episode ends on the book's own
-- question, with no answer added. God is not drawn.

local Kit = require("../StageKit")
local Joppa = require("../Joppa")
local Nineveh = require("../Nineveh")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local MARINER = "a young mariner"
local YOUTH = "a young Ninevite"
local JP, NV = "joppa", "nineveh"
local QUAY, SHIP, SEA = Joppa.QUAY, Joppa.SHIP, Joppa.SEA
local GATE, STREET, PALACE, HOME, BOOTH = Nineveh.GATE, Nineveh.STREET, Nineveh.PALACE, Nineveh.HOME, Nineveh.BOOTH

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function crew(at: { number }): { any }
	return with(
		one(JP, "Shipmaster", "master", { at[1] - 5, at[2] }, { face = { at[1] + 4, at[2] } }),
		one(JP, "Mariner1", "mariner1", { at[1] + 2, at[2] - 1.2 }, { face = { at[1], at[2] } }),
		one(JP, "Mariner2", "mariner2", { at[1] - 2, at[2] + 1.2 }, { face = { at[1], at[2] } }),
		one(JP, "Mariner3", "mariner3", { at[1] + 4, at[2] + 1 }, { face = { at[1], at[2] } })
	)
end

return {
	s1_joppa = {
		place = "jopquay",
		as = MARINER,
		wear = "own",
		land = JP,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		cast = with(crew(SHIP), one(JP, "Jonah", "jonah", { QUAY[1] - 8, QUAY[2] - 4 }, { face = QUAY })),
		when = {
			["JON 1:3"] = { look(JP, QUAY[1] - 6, QUAY[2] - 3, 1.6, 6, 2) },
		},
		beats = {
			[2] = steps(message("Joppa", "A small harbour on a rocky coast. One merchant ship: a square sail, oars, a steering oar, and a hold for cargo jars."), pause(2)),
			[4] = steps(
				go("jonah", { { QUAY[1] - 3.4, QUAY[2] - 2.4 } }, 1),
				goal("Ready to sail", { "cargo", "fare" }, {
					part("Carry the cargo jars aboard", "do:jopjar1"),
					part("Hand it down into the hold", "do:jophold1"),
					part("Another jar", "do:jopjar2"),
					part("Into the hold", "do:jophold2"),
					part("The last jar", "do:jopjar3"),
					part("Into the hold", "do:jophold3"),
					part("Take the quiet passenger's fare", "do:jopfare"),
					part("Cast off", "do:jopcast"),
				}),
				go("jonah", { { SHIP[1], SHIP[2] } }, 1, { gone = true }),
				message("Below", "The passenger goes down into the hold and lies down."),
				pause(1)
			),
		},
	},

	s2_storm = {
		place = "jopdeck",
		as = MARINER,
		wear = "own",
		land = JP,
		dark = true,
		rise = true,
		light = "storm",
		around = "gale",
		cast = crew(SEA),
		when = {
			["JON 1:4"] = { cue("weather", { weather = "heavy" }), cue("shake", { fade = 2, size = 0.4 }), cue("hear", { sound = "thunder" }) },
			["JON 1:6"] = { look(JP, SEA[1] - 5, SEA[2], 1.6, 4, 2) },
			["JON 1:9"] = { look(JP, SEA[1], SEA[2], 1.6, 4, 2) },
			["JON 1:15"] = { cue("weather", {}), cue("light", { light = "day", fade = 2 }), cue("hear", { sound = "whale" }) },
		},
		before = {
			["JON 1:6"] = steps(cue("people", { add = true, cast = { one(JP, "Jonah", "jonah", { SEA[1] + 1, SEA[2] }, { face = { SEA[1] - 5, SEA[2] } }) } })),
			["JON 1:15"] = steps(go("jonah", { { SEA[1] + 1, SEA[2] + 6 } }, 1, { gone = true }), show("joppa_torn", 0)),
		},
		beats = {
			[2] = steps(
				show("joppa_torn", 0.5),
				goal("The tempest", { "lighten" }, {
					part("Hold the sail lines", "do:joplines"),
					part("Heave the first jar over", "do:jopthrow1"),
					part("And the next", "do:jopthrow2"),
					part("And the last", "do:jopthrow3"),
				}),
				pause(1)
			),
			[10] = steps(
				goal("For land", { "row" }, { part("Row hard for land", "do:joprow") }),
				pause(1)
			),
			[13] = steps(
				show("joppa_fire", 1),
				message("Calm", "The sea is flat at once. Nobody on deck says anything. Someone lights a small fire."),
				pause(3)
			),
		},
	},

	s3_fish = {
		place = "joprail",
		as = MARINER,
		wear = "own",
		land = JP,
		dark = true,
		rise = true,
		light = "day",
		around = "afloat",
		show = { "joppa_fire" },
		done = { "cargo", "fare", "lighten", "row" },
		cast = crew(SEA),
		when = {
			["JON 1:17"] = { look(JP, SEA[1] + 2, SEA[2] + 14, 0.6, 10, 3), show("joppa_fish", 1.5), cue("hear", { sound = "whale" }) },
			["JON 2:10"] = { cue("wake", { seconds = 2 }), look(JP, 0, 0, 1.4, 10, 2) },
		},
		before = {
			["JON 2:1"] = steps(hide("joppa_fish", 2), cue("sleep", { seconds = 2 })),
			["JON 2:10"] = steps(cue("people", { cast = { one(JP, "Jonah", "jonah", { 1, -10 }, { lies = 1, face = { -10, -10 } }) }, afresh = true }), cue("light", { light = "dawn", fade = 0 })),
		},
		beats = {
			[2] = steps(message("Under the water", "From the rail you see it: a huge dark shape passing under the water, where he went down. Then, darkness."), pause(3)),
		},
	},

	s4_nineveh = {
		place = "ninstreet",
		as = YOUTH,
		wear = "own",
		land = NV,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "cargo", "fare", "lighten", "row" },
		cast = with(
			one(NV, "Jonah", "jonah", STREET[1], { face = STREET[2] }),
			one(NV, "Ninevite1", "man1", { STREET[2][1], STREET[2][2] + 3 }, { face = STREET[2] }),
			one(NV, "Ninevite2", "woman1", { STREET[3][1], STREET[3][2] + 3 }, { face = STREET[3] }),
			{ one(NV, "oxfat", "ox", { HOME[1] + 4, HOME[2] + 5.4 }), one(NV, "sheep", "ewe", { HOME[1] + 1, HOME[2] + 7 }), one(NV, "donkey", "ass", { HOME[1] - 2, HOME[2] + 5.6 }) }
		),
		crowds = { crowd("city", NV, { -6, 2 }, STREET[3], 80, 3) },
		when = {
			["JON 3:3"] = { look(NV, GATE[1], GATE[2], 6, 30, 3) },
			["JON 3:6"] = { look(NV, PALACE[1], PALACE[2] + 6, 1.8, 6, 2) },
			["JON 3:10"] = { look(NV, 0, 0, 4, 30, 3) },
		},
		before = {
			["JON 3:5"] = steps(show("nineveh_sackcloth", 2), cue("crowd", { id = "city", act = "bow" })),
			["JON 3:6"] = steps(cue("people", { add = true, cast = { one(NV, "KingSackcloth", "king", { PALACE[1], PALACE[2] + 6 }, { lies = 1, face = { PALACE[1], PALACE[2] + 12 } }) } })),
		},
		beats = {
			[2] = steps(message("Nineveh", "A huge walled city by the Tigris. Great gates, palaces with carved stone, markets, crowds. You are carrying water home when a stranger walks in at the gate."), pause(2)),
			[4] = steps(
				go("jonah", { STREET[2], STREET[3], STREET[4], STREET[5] }, 0.7),
				goal("The stranger", nil, { walkTo("Follow the stranger through the streets", "ninfollow", NV, STREET[4], 5) }),
				message("Whispering", "People stop. They whisper. One by one they start taking off their fine clothes."),
				pause(1)
			),
			[7] = steps(
				goal("Man and beast", { "sackcloth", "fast" }, {
					part("Put sackcloth on the ox", "do:ninsack1"),
					part("On the sheep", "do:ninsack2"),
					part("On the ass", "do:ninsack3"),
					part("Sit down in the street, fasting", "do:ninsit"),
				}),
				pause(1)
			),
		},
	},

	s5_gourd = {
		place = "ninhill",
		hold = true,
		land = NV,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = { "nineveh_booth" },
		cast = with(one(NV, "Jonah", "jonah", { BOOTH[1], BOOTH[2] + 0.4 }, { face = { 0, 0 } })),
		when = {
			["JON 4:1"] = { look(NV, BOOTH[1], BOOTH[2], 1.6, 6, 2) },
			["JON 4:5"] = { look(NV, BOOTH[1], BOOTH[2], 2, 10, 3) },
			["JON 4:9"] = { look(NV, BOOTH[1], BOOTH[2], 1.4, 4, 2) },
		},
		beats = {
			[5] = steps(
				show("nineveh_gourd", 2),
				cue("light", { light = "dawn", fade = 2 }),
				pause(2),
				hide("nineveh_gourd", 1.5),
				show("nineveh_withered", 1.5),
				cue("light", { light = "bright", fade = 2 }),
				cue("hear", { sound = "sigh" }),
				pause(2)
			),
			[8] = steps(look(NV, 0, 0, 10, 60, 5), message("The question", "The book ends with this question. So does the story."), pause(5)),
		},
	},
} :: { [string]: any }
