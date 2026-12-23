--!strict
-- How episode 63 (ACT 27, ACT 28:1-16, 30-31) is acted out. The player is an added
-- young sailor on the Alexandrian grain ship, one of "the shipmen" (ACT 27:27,
-- 30); the player works and survives but never says Paul's or the centurion's
-- words. The ship, the Fair Havens and Melita are all on the Joppa land (Creative
-- reconstruction): the ship at the quay for the harbour, the ship out at sea for
-- the voyage, and the beach below the town for the island. The wreck is a wade
-- through the surf to the shore, and nobody can be lost, as the text says. The
-- viper is shown only as Paul shaking his hand over the fire. Rome is a story
-- picture. God is not drawn.

local Kit = require("../StageKit")
local Joppa = require("../Joppa")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SAILOR = "a young sailor on the grain ship"
local JO, CO = "joppa", "colony"
local S, SHIP = Joppa.SEA, Joppa.SHIP
local FIRE = { -3, 8 }

local function crew(at: { number }): { any }
	return with(
		one(JO, "Paul", "paul", { at[1], at[2] + 0.8 }, { face = { at[1] + 4, at[2] } }),
		one(JO, "Centurion", "julius", { at[1] + 2, at[2] - 1 }, { face = { at[1], at[2] + 0.8 } }),
		one(JO, "Shipmaster", "master", { at[1] + 4, at[2] + 0.6 }, { face = { at[1], at[2] + 0.8 } }),
		one(JO, "Sailor", "sailor1", { at[1] - 3, at[2] - 1 }, { face = { at[1] + 4, at[2] } }),
		one(JO, "Roman", "soldier1", { at[1] + 6, at[2] - 0.8 }, { face = { at[1], at[2] } })
	)
end

return {
	s1_sail = {
		place = "jopquay",
		as = SAILOR,
		wear = "own",
		land = JO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		cast = crew({ SHIP[1] - 2, SHIP[2] }),
		when = {
			["ACT 27:1"] = { look(JO, SHIP[1], SHIP[2], 2.4, 12, 3) },
			["ACT 27:10"] = { look(JO, SHIP[1] - 2, SHIP[2] + 0.8, 3.6, 4, 3) },
		},
		beats = {
			[1] = steps(message("A grain ship of Alexandria", "A big Roman merchant ship carrying wheat: one great square mainsail, a small foresail, two steering oars, and a boat towing behind. Two hundred and seventy-six people aboard."), pause(3)),
			[3] = steps(
				message("The Fair Havens", "A small harbour on the south of Crete. The ship is waiting out the season here."),
				goal("Learn the ship", { "learn" }, {
					part("Fill a water skin at the spring", "do:jopspring"),
					part("Pour it into the casks on deck", "do:jopcask"),
					part("Coil a loose rope", "do:jopcoil"),
					part("Trim the mainsail", "do:joptrim"),
					part("Take a turn at the steering oars", "do:jopsteer"),
				}),
				pause(1)
			),
		},
	},

	s2_storm = {
		place = "jopdeck",
		as = SAILOR,
		wear = "own",
		land = JO,
		dark = true,
		rise = true,
		light = "storm",
		around = "gale",
		done = { "learn" },
		cast = crew({ S[1] + 1, S[2] }),
		when = {
			["ACT 27:14"] = { cue("weather", { weather = "heavy" }), cue("shake", { fade = 4, size = 0.4 }) },
			["ACT 27:20"] = { cue("light", { light = "night", fade = 4 }) },
			["ACT 27:21"] = { look(JO, S[1] + 1, S[2] + 0.8, 1.6, 4, 3) },
		},
		beats = {
			[2] = steps(
				goal("Euroclydon", { "storm" }, {
					part("Haul in the ship's boat", "do:jopboat"),
					part("Pass cables under the hull", "do:jopgird"),
					part("Strike the sail", "do:jopstrike"),
				}),
				goal("Lighten her", { "lighten" }, {
					part("Heave cargo overboard", "do:jopthrow1"),
					part("And more", "do:jopthrow2"),
					part("Throw out the tackling", "do:jopthrow3"),
				}),
				pause(0.5)
			),
			[4] = steps(message("Many days", "No sun, no stars. Night and day look the same."), pause(3)),
		},
	},

	s3_night = {
		place = "jopdeck",
		as = SAILOR,
		wear = "own",
		land = JO,
		dark = true,
		rise = true,
		light = "night",
		around = "gale",
		done = { "learn", "storm", "lighten" },
		cast = crew({ S[1] + 1, S[2] }),
		when = {
			["ACT 27:27"] = { cue("weather", { weather = "rain" }) },
			["ACT 27:32"] = { look(JO, S[1] - 7, S[2] - 1.4, 1.4, 4, 2), cue("hear", { sound = "clap" }) },
			["ACT 27:33"] = { cue("light", { light = "dawn", fade = 6 }), cue("weather", {}) },
			["ACT 27:35"] = { look(JO, S[1] + 1, S[2] + 0.8, 1.4, 3, 3) },
		},
		beats = {
			[2] = steps(
				goal("Sound the depth", { "sound" }, {
					part("Cast the lead line", "do:jopsound1"),
					part("Cast it again", "do:jopsound2"),
				}),
				goal("Four anchors", { "anchors" }, {
					part("The first anchor", "do:jopanchor1"),
					part("The second", "do:jopanchor2"),
					part("The third", "do:jopanchor3"),
					part("The fourth", "do:jopanchor4"),
				}),
				pause(0.5)
			),
			[6] = steps(look(JO, S[1] - 7, S[2] - 1.4, 1.4, 4, 3), message("At the ropes", "You are near the shipmen at the boat's ropes when the soldiers cut them, and the boat falls away into the dark."), pause(2)),
			[9] = steps(
				goal("At dawn", { "dawn" }, {
					part("Eat with everyone", "do:jopbread"),
					part("Throw the wheat into the sea", "do:jopwheat"),
				}),
				pause(0.5)
			),
		},
	},

	s4_wreck = {
		place = "jopdeck",
		as = SAILOR,
		wear = "own",
		land = JO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "gale",
		done = { "learn", "storm", "lighten", "sound", "anchors", "dawn" },
		cast = crew({ S[1] + 1, S[2] }),
		when = {
			["ACT 27:39"] = { look(JO, 0, 4, 3, 30, 3) },
			["ACT 27:41"] = { cue("shake", { fade = 2, size = 0.8 }), cue("hear", { sound = "groan" }) },
		},
		beats = {
			[2] = steps(show("joppa_torn", 0.4), message("Aground", "The bow sticks fast where two seas meet, and the stern begins to break up in the waves."), pause(2)),
			[4] = steps(
				message("To land", "Into the water, holding on to whatever floats, and kick for the shore. Nobody is left behind."),
				cue("people", { cast = with(
					one(JO, "Paul", "paul", { S[1] - 2, S[2] + 3 }, { path = { { 0, 6 } }, pace = 0.6 }),
					one(JO, "Centurion", "julius", { S[1], S[2] + 3.4 }, { path = { { 1, 5 } }, pace = 0.6 }),
					one(JO, "Sailor", "sailor1", { S[1] - 4, S[2] - 3 }, { path = { { -1, 3 } }, pace = 0.6 })
				), afresh = true }),
				goal("Through the surf", nil, { walkTo("Get through the surf to the shore", "jopashore", JO, { -2, 6 }, 4) }),
				cue("weather", {}),
				pause(0.5)
			),
		},
	},

	s5_melita = {
		place = "jopquay",
		as = SAILOR,
		wear = "own",
		land = JO,
		dark = true,
		rise = true,
		light = "cool",
		around = "shore",
		cast = with(
			one(JO, "Paul", "paul", { FIRE[1] + 1.4, FIRE[2] + 0.6 }, { face = FIRE }),
			one(JO, "Islander", "islander1", { FIRE[1] - 1.4, FIRE[2] + 1 }, { face = FIRE }),
			one(JO, "Islander", "islander2", { FIRE[1], FIRE[2] - 1.6 }, { face = FIRE })
		),
		when = {
			["ACT 28:1"] = { cue("weather", { weather = "rain" }) },
			["ACT 28:3"] = { look(JO, FIRE[1] + 1.4, FIRE[2] + 0.6, 1.2, 3, 3) },
			["ACT 28:7"] = { cue("weather", {}) },
		},
		before = {
			["ACT 28:7"] = steps(cue("people", { add = true, cast = { one(JO, "Publius", "publius", { -14, 4 }, { face = FIRE }) } })),
		},
		beats = {
			[1] = steps(message("Melita", "A rocky island, cold rain, and the islanders, who speak a language of their own, kindling a fire on the beach for everyone."), pause(3)),
			[2] = steps(
				goal("The fire", { "fire" }, {
					part("Gather sticks", "do:jopsticks"),
					part("Lay them on the fire", "do:jopfire"),
				}),
				show("joppa_beachfire", 0.5),
				pause(0.5)
			),
			[7] = steps(
				message("Three months", "Winter on the island."),
				goal("Winter", { "winter" }, {
					part("Help mend an islander's net", "do:jopmend"),
					part("Take up the food they bring", "do:jopgift"),
					part("Stow it on the next ship", "do:jopstow"),
				}),
				pause(1)
			),
		},
	},

	s6_rome = {
		place = "colananias",
		hold = true,
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(
			one(CO, "Paul", "paul", { -30, -6.6 }, { face = { -30, -2 } }),
			one(CO, "Roman", "soldier", { -28, -6.4 }, { face = { -30, -2 } }),
			one(CO, "Pilgrim", "visitor1", { -30.6, -3 }, { face = { -30, -6.6 } }),
			one(CO, "Townswoman", "visitor2", { -29, -2.6 }, { face = { -30, -6.6 } })
		),
		when = {
			["ACT 28:16"] = { look(CO, -30, -5, 1.6, 6, 3) },
		},
		beats = {
			[1] = steps(message("Rome", "A story picture, and your last sight of him: in Rome, in his own hired house, with a soldier who keeps him, and people coming and going."), pause(3)),
		},
	},
} :: { [string]: any }
