--!strict
-- How episode 53 (MRK 5:21-43, JHN 6:1-21, LUK 10:25-37, LUK 15) is acted out.
-- The player is the "lad" with "five barley loaves, and two small fishes" (JHN
-- 6:9). The text gives him no name and no words, so he never speaks. That he was
-- in the Capernaum crowd and among the listeners later is added. The room where
-- the girl is raised is a story picture; the walking on the water is seen far off
-- from the shore. The parables are short story pictures, each marked on screen as
-- a parable Jesus told, not as events; the hurt man shows no injury. Jesus says
-- only the words of the Gospels. God is not drawn.

local Kit = require("../StageKit")
local Galilee = require("../Galilee")
local Benjamin = require("../Benjamin")

local one, with, goal, part, walkTo, message, all = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local LAD = "the lad"
local GA, BN = "galilee", "benjamin"
local JAIRUS, LANE, FAR, MOUNT, OUT = Galilee.JAIRUS, Galilee.LANE, Galilee.FAR, Galilee.MOUNT, Galilee.OUT
local ROOM = { JAIRUS[1] + 1, JAIRUS[2] } -- inside the ruler's house
local TEACHING = { FAR[1] - 2, FAR[2] - 2 }
local ROAD = { 6, -4 } -- Benjamin's road stands for the road down to Jericho
local FARM = Benjamin.FARM
local PARABLE = "A parable Jesus told"

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function teacher(at: { number }, face: { number }): { any }
	return with(one(GA, "Jesus", "jesus", at, { face = face }))
end

return {
	s1_jairus = {
		place = "galquay",
		as = LAD,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(
			one(GA, "Jesus", "jesus", { -6, -2 }, { face = { -14, -4 } }),
			one(GA, "Simon", "simon", { -5, -3.6 }, { face = { -14, -4 } })
		),
		crowds = { crowd("press", GA, { -12, -6 }, { -6, -2 }, 70, 3) },
		when = {
			["MRK 5:21"] = { look(GA, -6, -2, 1.6, 10, 3) },
			["MRK 5:27"] = { look(GA, LANE[1] + 2, LANE[2], 1.2, 4, 2) },
			["MRK 5:32"] = { look(GA, LANE[1] + 1, LANE[2] + 1.4, 1.4, 3, 2) },
			["MRK 5:38"] = { look(GA, JAIRUS[1] + 6, JAIRUS[2], 1.6, 6, 2) },
		},
		before = {
			["MRK 5:22"] = steps(cue("people", { add = true, cast = { one(GA, "Jairus", "jairus", { -8, -3 }, { face = { -6, -2 } }) } })),
			["MRK 5:25"] = steps(cue("people", { cast = with(
				one(GA, "Jesus", "jesus", { LANE[1] + 2, LANE[2] }, { face = { LANE[1] - 6, LANE[2] } }),
				one(GA, "Simon", "simon", { LANE[1] + 3, LANE[2] - 1.2 }, { face = LANE }),
				one(GA, "Jairus", "jairus", { LANE[1], LANE[2] - 0.6 }, { face = { LANE[1] + 2, LANE[2] } }),
				one(GA, "WomanHealed", "woman", { LANE[1] + 3.4, LANE[2] + 1.4 }, { face = { LANE[1] + 2, LANE[2] } })
			), afresh = true }), cue("crowd", { id = "press", act = "gone" }), cue("crowd", crowd("lane", GA, { LANE[1] + 4, LANE[2] }, LANE, 40, 4))),
			["MRK 5:38"] = cut(with(
				one(GA, "Jesus", "jesus", { JAIRUS[1] + 5, JAIRUS[2] }, { face = JAIRUS }),
				one(GA, "Jairus", "jairus", { JAIRUS[1] + 5, JAIRUS[2] + 1.4 }, { face = JAIRUS })
			), "galcourt", true, "day", "hush", {
				cue("crowd", { id = "lane", act = "gone" }),
				cue("crowd", crowd("mourners", GA, { JAIRUS[1] + 8, JAIRUS[2] }, JAIRUS, 14, 5)),
			}),
			["MRK 5:41"] = cut(with(
				one(GA, "Damsel", "damsel", ROOM, { lies = 1, face = { ROOM[1] + 2, ROOM[2] } }),
				one(GA, "Jesus", "jesus", { ROOM[1] + 1.2, ROOM[2] - 0.6 }, { face = ROOM }),
				one(GA, "Jairus", "jairus", { ROOM[1] + 1.4, ROOM[2] + 1.2 }, { face = ROOM }),
				one(GA, "Mary", "mother", { ROOM[1] + 0.2, ROOM[2] + 1.4 }, { face = ROOM })
			), "galcourt", false, "inside", "hush", { look(GA, ROOM[1], ROOM[2], 1, 3, 3) }),
			["MRK 5:42"] = steps(cue("people", { cast = with(
				one(GA, "Damsel", "damsel", { ROOM[1] + 0.6, ROOM[2] + 0.2 }, { path = { { ROOM[1] + 2.4, ROOM[2] + 0.4 } }, pace = 0.4 }),
				one(GA, "Jesus", "jesus", { ROOM[1] + 1.2, ROOM[2] - 0.6 }, { face = ROOM }),
				one(GA, "Jairus", "jairus", { ROOM[1] + 1.4, ROOM[2] + 1.2 }, { face = ROOM }),
				one(GA, "Mary", "mother", { ROOM[1] + 0.2, ROOM[2] + 1.4 }, { face = ROOM })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("The lanes of Capernaum", "A crowd pressing through streets only two or three metres wide. The synagogue ruler's house has a courtyard, and an upper room."), pause(3)),
			[5] = steps(
				goal("Keep up", nil, { walkTo("Slip between the people and keep up with the crowd", "galpress", GA, { LANE[1] + 6, LANE[2] + 1 }, 3) }),
				pause(0.5)
			),
			[18] = steps(message("Outside", "You wait in the courtyard with the mourners, the ones who laughed. What happens in the room is shown as a picture."), pause(3)),
		},
	},

	s2_loaves = {
		place = "galshore",
		as = LAD,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "bright",
		around = "wayside",
		cast = with(one(GA, "LadMother", "mother", { -4, 22 }, { face = { -2, 24 } })),
		crowds = { crowd("multitude", GA, { FAR[1] + 12, FAR[2] + 12 }, TEACHING, 160, 6) },
		when = {
			["JHN 6:1"] = { look(GA, FAR[1], FAR[2], 4, 30, 4) },
			["JHN 6:5"] = { look(GA, TEACHING[1], TEACHING[2], 1.6, 6, 2) },
			["JHN 6:10"] = { look(GA, FAR[1] + 12, FAR[2] + 12, 2, 20, 3) },
			["JHN 6:11"] = { look(GA, TEACHING[1], TEACHING[2], 1.4, 4, 3) },
		},
		before = {
			["JHN 6:1"] = cut(with(
				one(GA, "Jesus", "jesus", TEACHING, { face = { FAR[1] + 12, FAR[2] + 12 } }),
				one(GA, "Andrew", "andrew", { TEACHING[1] + 2, TEACHING[2] + 2 }, { face = TEACHING }),
				one(GA, "Simon", "simon", { TEACHING[1] - 1.6, TEACHING[2] + 2 }, { face = TEACHING }),
				one(GA, "James", "philip", { TEACHING[1] + 1, TEACHING[2] - 1.6 }, { face = TEACHING })
			), "galfar", true, "bright", "wayside", { show("galilee_bread", 0.5) }),
		},
		beats = {
			[1] = steps(message("Near Passover", "Spring on a grassy hillside. Barley loaves are small flat rounds; the fish are small and dried or salted, eaten with bread."), pause(3)),
			[2] = steps(
				message("For the day", "Your mother has packed your food for the day in a cloth: a few small barley loaves and a couple of fish."),
				goal("Round the lake", nil, { walkTo("Go round the lake with the great crowd", "galround", GA, { -6, 14 }, 4) }),
				pause(0.5)
			),
			[8] = steps(
				go("andrew", { { FAR[1] + 3, FAR[2] + 3 } }, 0.8),
				goal("The lad", { "lad" }, { part("Hold out your cloth with the loaves and fishes", "do:galoffer") }),
				hide("galilee_bread", 0.5),
				pause(1)
			),
			[11] = steps(
				goal("Feed them", { "serve" }, {
					part("Take bread and fish from the basket", "do:galbasket1"),
					part("Hand them along a row", "do:galserve1"),
					part("Fill your arms again", "do:galbasket2"),
					part("Another group", "do:galserve2"),
					part("Again", "do:galbasket3"),
					part("And another group", "do:galserve3"),
				}),
				pause(1)
			),
			[13] = steps(
				goal("The fragments", { "fragments" }, {
					all("Gather the pieces left on the hillside", { "do:galfrag1", "do:galfrag2", "do:galfrag3", "do:galfrag4", "do:galfrag5", "do:galfrag6", "do:galfrag7", "do:galfrag8", "do:galfrag9", "do:galfrag10", "do:galfrag11", "do:galfrag12" }),
				}),
				pause(1)
			),
		},
	},

	s3_water = {
		place = "galshore",
		as = LAD,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "evening",
		around = "shore",
		cast = with(
			one(GA, "Simon", "simon", { 4, 24 }, { path = { { 16, 32 } }, pace = 0.6, gone = true }),
			one(GA, "Andrew", "andrew", { 5, 25 }, { path = { { 17, 33 } }, pace = 0.6, gone = true })
		),
		when = {
			["JHN 6:16"] = { look(GA, 30, 30, 1.6, 30, 3) },
			["JHN 6:18"] = { cue("weather", { weather = "rain" }), cue("light", { light = "night", fade = 3 }) },
			["JHN 6:21"] = { cue("weather", {}) },
		},
		beats = {
			[2] = steps(message("From the shore", "At dusk you watch the boat pull away. The wind is rising."), pause(3)),
			[4] = steps(
				cue("people", { add = true, cast = { one(GA, "Jesus", "jesus", { 56, Galilee.WALK }, { path = { { 22, Galilee.WALK } }, pace = 0.4 }) } }),
				look(GA, 40, Galilee.WALK, 1.6, 40, 5),
				message("Over the water", "Far out in the dark, a figure walking over the rough water toward the boat. You cannot hear the words from here; they are shown as text."),
				pause(3)
			),
		},
	},

	s4_samaritan = {
		place = "gallane",
		as = LAD,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(teacher({ LANE[1] - 2, LANE[2] }, { LANE[1] + 4, LANE[2] }), one(GA, "Pharisee", "lawyer", { LANE[1] + 2, LANE[2] }, { face = { LANE[1] - 2, LANE[2] } })),
		crowds = { crowd("listeners", GA, { LANE[1] + 5, LANE[2] + 1 }, LANE, 30, 7) },
		when = {
			["LUK 10:25"] = { look(GA, LANE[1] + 2, LANE[2], 1.6, 4, 2) },
		},
		before = {
			["LUK 10:30"] = cut(with(
				one(BN, "Traveller", "man", { ROAD[1] + 2, ROAD[2] + 2 }, { lies = 1, face = ROAD }),
				one(BN, "Teacher", "priest", { ROAD[1] - 14, ROAD[2] - 2 }, { path = { { ROAD[1] + 18, ROAD[2] - 2 } }, pace = 0.6 }),
				one(BN, "Levite", "levite", { ROAD[1] - 22, ROAD[2] - 2.4 }, { path = { { ROAD[1] + 12, ROAD[2] - 2.4 } }, pace = 0.5 }),
				one(BN, "Samaritan", "samaritan", { ROAD[1] - 30, ROAD[2] }, { path = { { ROAD[1] + 0.6, ROAD[2] + 1 } }, pace = 0.5 }),
				one(BN, "assridden", "beast", { ROAD[1] - 31.4, ROAD[2] + 0.4 }, { path = { { ROAD[1] - 0.8, ROAD[2] + 1.4 } }, pace = 0.5 })
			), "benroad", false, "day", "far", { message(PARABLE, "A picture, not an event: the steep road down through dry, rocky hills, a man left lying beside it, a priest and a Levite passing by on the other side, and a Samaritan who stops.") }),
			["LUK 10:36"] = cut(with(teacher({ LANE[1] - 2, LANE[2] }, { LANE[1] + 4, LANE[2] }), one(GA, "Pharisee", "lawyer", { LANE[1] + 2, LANE[2] }, { face = { LANE[1] - 2, LANE[2] } })), "gallane", true, "day", "city"),
		},
		beats = {
			[1] = steps(message("A village courtyard", "People gathered to listen. The road in the story goes down about a thousand metres through dry, rocky hills from Jerusalem to Jericho."), pause(3)),
			[7] = steps(message(PARABLE, "What follows is a story Jesus told, shown as a picture."), pause(2)),
		},
	},

	s5_lost = {
		place = "galmount",
		as = LAD,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "day",
		around = "mount",
		cast = teacher({ MOUNT[1] + 2, MOUNT[2] - 4 }, { MOUNT[1] + 10, MOUNT[2] }),
		crowds = { crowd("sinners", GA, { MOUNT[1] + 9, MOUNT[2] }, { MOUNT[1] + 2, MOUNT[2] - 4 }, 30, 8), crowd("murmurers", GA, { MOUNT[1] + 4, MOUNT[2] - 12 }, { MOUNT[1] + 2, MOUNT[2] - 4 }, 8, 9) },
		when = {
			["LUK 15:1"] = { look(GA, MOUNT[1] + 9, MOUNT[2], 1.6, 8, 2) },
			["LUK 15:2"] = { look(GA, MOUNT[1] + 4, MOUNT[2] - 12, 1.6, 6, 2) },
			["LUK 15:20"] = { look(BN, FARM[1] + 6, FARM[2], 1.6, 10, 3) },
		},
		before = {
			["LUK 15:11"] = cut(with(
				one(BN, "ParableFather", "father", { FARM[1] + 2, FARM[2] + 2 }, { face = { FARM[1] + 20, FARM[2] } }),
				one(BN, "YoungerSon", "son", { FARM[1] + 30, FARM[2] }, { path = { { FARM[1] + 10, FARM[2] } }, pace = 0.4 })
			), "benfarm", false, "day", "far", { message(PARABLE, "A picture, not an event. The younger son takes his share and goes to a far country. He wastes it all and ends up feeding swine, and then he walks home.") }),
			["LUK 15:20"] = steps(go("father", { { FARM[1] + 9, FARM[2] } }, 1.6)),
			["LUK 15:22"] = steps(cue("people", { cast = with(
				one(BN, "ParableFather", "father", { FARM[1] + 9, FARM[2] }, { face = { FARM[1] + 10, FARM[2] } }),
				one(BN, "YoungerSonRobed", "son", { FARM[1] + 10, FARM[2] }, { face = { FARM[1] + 9, FARM[2] } })
			), afresh = true })),
			["LUK 15:25"] = steps(cue("people", { add = true, cast = { one(BN, "ElderSon", "elder", { FARM[1] + 18, FARM[2] + 8 }, { path = { { FARM[1] + 12, FARM[2] + 4 } }, pace = 0.5 }) } }), cue("hear", { sound = "timbrel" })),
		},
		beats = {
			[4] = steps(
				message(PARABLE, "A picture, not an event: one sheep missing out of a hundred, somewhere in the rocks."),
				cue("people", { add = true, cast = { one(GA, "ShepherdMan", "shepherd", { MOUNT[1] - 6, MOUNT[2] + 8 }, { follow = 1 }) } }),
				goal("The lost sheep", { "lostsheep" }, { part("Search the rocks with the shepherd", "do:galsheep") }),
				pause(1)
			),
			[6] = steps(
				cut(with(one(GA, "Townswoman", "woman", { JAIRUS[1] + 6, JAIRUS[2] + 2 }, { face = JAIRUS })), "galcourt", true, "dim", "inside", { show("galilee_lamp", 0.5), message(PARABLE, "A picture, not an event: a dark house, a lamp, and one silver coin missing.") }),
				goal("The lost coin", { "lostcoin" }, { part("Sweep the floor by lamplight", "do:galsweep") }),
				cut(teacher({ MOUNT[1] + 2, MOUNT[2] - 4 }, { MOUNT[1] + 10, MOUNT[2] }), "galmount", true, "day", "mount"),
				pause(1)
			),
			[8] = steps(look(BN, FARM[1] + 9, FARM[2], 1.4, 4, 3), message("Home", "The father runs to meet him, while he is still a long way off."), pause(3)),
			[10] = steps(
				cue("people", { cast = with(
					one(BN, "ElderSon", "elder", { FARM[1] + 12, FARM[2] + 4 }, { face = FARM }),
					one(BN, "ParableFather", "father", { FARM[1] + 10, FARM[2] + 2.6 }, { face = { FARM[1] + 12, FARM[2] + 4 } })
				), afresh = true }),
				look(BN, FARM[1] + 11, FARM[2] + 3, 1.6, 4, 3),
				message("Outside the feast", "The elder brother stands outside, and the father has come out to him. The story ends here. Whether he went in, the text does not say, and neither does the game."),
				pause(4)
			),
		},
	},
} :: { [string]: any }
