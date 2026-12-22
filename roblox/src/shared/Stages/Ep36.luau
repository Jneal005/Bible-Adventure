--!strict
-- How episode 36 (2SA 5-7, 1CH 15) is acted out. The player is an added young
-- Levite who plays the cymbals. The climb up "the gutter" (2SA 5:8) is men going up
-- from the spring in the dark, without saying which shaft it was. When Uzzah puts
-- out his hand (6:6-7) the camera turns to the crowd; his death is not shown. On
-- the second journey the player carries a stave, never the ark itself (1CH 15:15).
-- The offerings by the road are smoke only. God is not drawn.

local Kit = require("../StageKit")
local Zion = require("../Zion")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, cut = Kit.look, Kit.go, Kit.show, Kit.cut
local LEVITE = "a Levite musician"
local Z = "zion"
local ABINADAB, NACHON, OBED, GATE, TENT, PALACE, SPRING, ROAD = Zion.ABINADAB, Zion.NACHON, Zion.OBED, Zion.GATE, Zion.TENT, Zion.PALACE, Zion.SPRING, Zion.ROAD

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = Z, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function after(from: number): { { number } }
	local list = {}
	for i = from, #ROAD do
		table.insert(list, ROAD[i])
	end
	return list
end
local MUSIC = with(
	one(Z, "Levite1", "harp", { ROAD[2][1] - 2, ROAD[2][2] + 3 }, { face = NACHON }),
	one(Z, "Levite2", "timbrel", { ROAD[2][1] + 1, ROAD[2][2] + 3.6 }, { face = NACHON }),
	one(Z, "Levite3", "horn", { ROAD[2][1] - 4, ROAD[2][2] + 2 }, { face = NACHON })
)
local CART = with(
	one(Z, "wagonark", "cart", { ROAD[1][1], ROAD[1][2] }, { face = ROAD[2] }),
	one(Z, "Ahio", "ahio", { ROAD[1][1] + 5, ROAD[1][2] + 1 }, { face = ROAD[2] }),
	one(Z, "Uzzah", "uzzah", { ROAD[1][1] + 1, ROAD[1][2] + 2 }, { face = ROAD[2] }),
	one(Z, "DavidCrowned", "david", { ROAD[1][1] + 3, ROAD[1][2] - 3 }, { face = ROAD[2] })
)

return {
	s1_zion = {
		place = "zionfar",
		hold = true,
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "zion_tent" },
		cast = with(
			one(Z, "DavidCrowned", "david", { GATE[1] - 10, GATE[2] + 4 }, { face = GATE }),
			one(Z, "Jebusite", "jebusite1", { GATE[1] + 1, GATE[2] - 4 }, { face = { GATE[1] - 10, GATE[2] } }),
			one(Z, "Jebusite", "jebusite2", { GATE[1] + 1, GATE[2] + 4 }, { face = { GATE[1] - 10, GATE[2] } })
		),
		crowds = { crowd("tribes", { GATE[1] - 16, GATE[2] + 8 }, GATE, 60, 2) },
		when = {
			["2SA 5:1"] = { look(Z, GATE[1] - 14, GATE[2] + 6, 1.5, 16, 3) },
			["2SA 5:6"] = { look(Z, GATE[1] + 1, GATE[2], 3, 10, 2) },
			["2SA 5:9"] = { look(Z, PALACE[1], PALACE[2], 4, 22, 3) },
		},
		before = {
			["2SA 5:9"] = cut(with(
				one(Z, "DavidCrowned", "david", { PALACE[1] - 2, PALACE[2] - 6 }, { face = PALACE }),
				one(Z, "BandMan1", "man1", { PALACE[1] - 5, PALACE[2] - 7 }, { face = PALACE })
			), "zionpalace", false, "day", "city"),
		},
		beats = {
			[1] = steps(message("Years have passed", "Saul and Jonathan died in battle on mount Gilboa, and David mourned them. He reigned first in Hebron. Saved to your journal."), pause(3)),
			[4] = steps(message("Jebus", "A small walled town on a narrow ridge above a spring, with steep valleys on three sides. Its people think it cannot be taken."), pause(2)),
			[6] = steps(
				cut(with(
					one(Z, "BandMan1", "climber1", { SPRING[1], SPRING[2] }, { path = { { SPRING[1] + 2, SPRING[2] - 10 } }, pace = 0.8 }),
					one(Z, "BandMan2", "climber2", { SPRING[1] - 1.4, SPRING[2] + 1.4 }, { path = { { SPRING[1] + 1, SPRING[2] - 9 } }, pace = 0.8 })
				), "zionspring", false, "night", "hush"),
				message("Up from the spring", "In the dark, men climb up from the spring into the town. Which shaft it was, nobody now knows for sure."),
				pause(3)
			),
		},
	},

	s2_cart = {
		place = "zionabinadab",
		as = LEVITE,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "song",
		show = { "zion_tent" },
		cast = with(CART, MUSIC),
		crowds = { crowd("israel", { ROAD[1][1] + 8, ROAD[1][2] + 8 }, ROAD[1], 80, 4) },
		when = {
			["2SA 6:3"] = { look(Z, ROAD[1][1], ROAD[1][2], 1.4, 8, 2) },
			["2SA 6:5"] = { go("cart", { ROAD[2], ROAD[3] }, 0.6), go("ahio", { ROAD[2], { ROAD[3][1] + 4, ROAD[3][2] } }, 0.6), go("uzzah", { ROAD[2], { ROAD[3][1] - 1, ROAD[3][2] + 2 } }, 0.6) },
			["2SA 6:6"] = { look(Z, ROAD[3][1] - 8, ROAD[3][2] + 8, 1.4, 10, 1.5), cue("hear", { sound = "groan" }) },
			["2SA 6:7"] = { cue("people", { cast = with(one(Z, "wagonark", "cart", NACHON, { face = ROAD[4] }), one(Z, "DavidCrowned", "david", { NACHON[1] - 4, NACHON[2] - 3 }, { face = NACHON })), afresh = true }), cue("crowd", { id = "israel", act = "halt" }) },
			["2SA 6:10"] = { look(Z, OBED[1], OBED[2], 1.6, 10, 2) },
		},
		before = {
			["2SA 6:6"] = steps(message("The music stops", "The oxen stumble. You look away at the crowd. Everyone has stopped."), pause(1)),
			["2SA 6:10"] = cut(with(
				one(Z, "arkborne", "theark", { OBED[1] - 4, OBED[2] - 4 }, { path = { { OBED[1] + 1, OBED[2] - 3 } }, pace = 0.6 }),
				one(Z, "ObedEdom", "obed", { OBED[1] + 2, OBED[2] - 3 }, { face = { OBED[1] - 4, OBED[2] - 4 } })
			), "zionobed", false, "day", "hush"),
		},
		beats = {
			[3] = steps(
				goal("Cymbals", { "cymbals" }, { part("Keep time with the harps and timbrels", "do:zioncymbals") }),
				pause(1)
			),
			[7] = steps(
				message("Three months later", "Everyone is talking about the house of Obed-edom."),
				cut(with(one(Z, "ObedEdom", "obed", { OBED[1] + 2, OBED[2] - 3 }, { face = { OBED[1] + 6, OBED[2] + 4 } }), { one(Z, "sheep", "ewe1", { OBED[1] + 9, OBED[2] + 5 }), one(Z, "sheepbrown", "lamb1", { OBED[1] + 10, OBED[2] + 6 }) }), "zionobed", true, "day", "flock"),
				goal("Obed-edom's house", { "obed" }, {
					part("Look at his field", "do:zionfield"),
					part("Count the new lambs", "do:zionflock"),
					part("Greet his household", "do:zionhouse"),
				}),
				pause(1)
			),
		},
	},

	s3_shoulders = {
		place = "zionobed",
		as = LEVITE,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "zion_tent" },
		done = { "cymbals", "obed" },
		cast = with(
			one(Z, "arkborne", "theark", { OBED[1] + 4, OBED[2] - 8 }, { face = ROAD[5] }),
			one(Z, "DavidEphod", "david", { OBED[1] + 8, OBED[2] - 8 }, { face = ROAD[5] }),
			one(Z, "Levite1", "harp", { OBED[1], OBED[2] - 9 }, { face = ROAD[5] }),
			one(Z, "Levite3", "horn", { OBED[1] - 2, OBED[2] - 7 }, { face = ROAD[5] })
		),
		crowds = { crowd("israel", { 22, 14 }, ROAD[6], 120, 7) },
		when = {
			["1CH 15:15"] = { look(Z, OBED[1] + 4, OBED[2] - 8, 1.2, 4, 2) },
			["2SA 6:14"] = { look(Z, ROAD[6][1], ROAD[6][2], 1.4, 6, 2), cue("crowd", { id = "israel", act = "dance" }) },
			["2SA 6:15"] = { cue("hear", { sound = "trumpetmid" }), cue("crowd", { id = "israel", act = "shout" }) },
			["2SA 6:16"] = { look(Z, PALACE[1], PALACE[2] - 4, 1.6, 4, 2) },
			["2SA 6:17"] = { look(Z, TENT[1], TENT[2], 1.6, 8, 2) },
		},
		before = {
			["2SA 6:16"] = steps(cue("people", { add = true, cast = { one(Z, "Michal", "michal", { PALACE[1], PALACE[2] - 4.2 }, { face = GATE }) } })),
			["2SA 6:20"] = cut(with(
				one(Z, "DavidEphod", "david", { PALACE[1] - 1, PALACE[2] - 6 }, { face = { PALACE[1], PALACE[2] - 4.2 } }),
				one(Z, "Michal", "michal", { PALACE[1], PALACE[2] - 4.2 }, { face = { PALACE[1] - 1, PALACE[2] - 6 } })
			), "zionpalace", false, "evening", "hush"),
		},
		beats = {
			[2] = steps(message("Rings and staves", "The ark was made with rings and staves so the Levites could carry it on their shoulders (Exodus 25:14; Numbers 7:9). Saved to your journal."), pause(2)),
			[4] = steps(
				goal("The stave", { "stave" }, { part("Take your place at a stave", "do:zionstave") }),
				go("theark", after(5), 0.7),
				go("david", after(5), 0.8),
				goal("Up the hill road", nil, { walkTo("Walk in step, up to the city gate", "ziongo", Z, GATE, 5) }),
				pause(1)
			),
			[6] = steps(show("zion_smoke", 2), message("Six paces", "Smoke rises beside the road where the offerings are made."), pause(2)),
			[10] = steps(
				goal("A cake, a piece of meat, a flagon", { "share" }, {
					part("Take a basket", "do:zionbasket"),
					part("Give to a family", "do:zionshare1"),
					part("Give to an old woman", "do:zionshare2"),
					part("Give to the children", "do:zionshare3"),
				}),
				pause(1)
			),
		},
	},

	s4_covenant = {
		place = "ziontent",
		as = LEVITE,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "zion_tent" },
		done = { "cymbals", "obed", "stave", "share" },
		cast = with(
			one(Z, "DavidCrowned", "david", { PALACE[1] - 1, PALACE[2] - 5 }, { face = { PALACE[1] + 2, PALACE[2] - 6 } }),
			one(Z, "Nathan", "nathan", { PALACE[1] + 2, PALACE[2] - 6 }, { face = { PALACE[1] - 1, PALACE[2] - 5 } })
		),
		when = {
			["2SA 7:1"] = { look(Z, PALACE[1], PALACE[2] - 5.5, 1.5, 5, 2) },
			["2SA 7:4"] = { cue("light", { light = "night", fade = 4 }) },
			["2SA 7:18"] = { look(Z, TENT[1], TENT[2], 1.4, 6, 2) },
		},
		before = {
			["2SA 7:18"] = steps(cue("people", { cast = with(one(Z, "DavidCrowned", "david", { TENT[1] + 1, TENT[2] + 3 }, { face = TENT })), afresh = true })),
		},
		beats = {
			[5] = steps(message("A house for ever", "Saved to your journal."), pause(2)),
			[10] = steps(
				cue("light", { light = "evening", fade = 3 }),
				goal("Night over the city", { "tune" }, { part("Tune your cymbals outside the tent", "do:ziontune") }),
				pause(2)
			),
		},
	},
} :: { [string]: any }
