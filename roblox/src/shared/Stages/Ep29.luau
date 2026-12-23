--!strict
-- How episode 29 (JDG 6:1-8:28) is acted out. The player is an added young man
-- of Abi-ezer, one of Gideon's "ten men of his servants" (JDG 6:27) and then one of
-- the three hundred (7:6-8). The winepress (6:11-24) and the overheard dream
-- (7:9-15) are watched as cutaways. The angel of the LORD is only a shape with no
-- face, seen from far off, and God is not drawn. The offering on the new altar is
-- only smoke from a distance. There is no combat: the three hundred "stood every
-- man in his place" (7:21), and the fighting of 7:22 is only read.

local Kit = require("../StageKit")
local Ophrah = require("../Ophrah")
local Harod = require("../Harod")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a young man of Abi-ezer"
local O, H = "ophrah", "harod"
local OAK, PRESS, BAAL, FLOOR = Ophrah.OAK, Ophrah.PRESS, Ophrah.BAAL, Ophrah.FLOOR
local SPRING, CAMP, MIDIAN, WATCH, PLACE = Harod.SPRING, Harod.CAMP, Harod.MIDIAN, Harod.WATCH, Harod.PLACE

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function camels(land: string, at: { number }, count: number, more: any?): any
	local made = { id = "camels", land = land, who = "camelraider", at = at, face = { -20, 0 }, count = count, loose = 2.2, long = 2, seed = 12 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local SERVANTS = with(
	one(O, "Gideon", "gideon", { BAAL[1] + 4, BAAL[2] - 2 }, { face = BAAL }),
	one(O, "AbiMan1", "abi1", { BAAL[1] + 2, BAAL[2] - 3.4 }, { face = BAAL }),
	one(O, "OphMan", "abi2", { BAAL[1] - 1, BAAL[2] - 3 }, { face = BAAL })
)
local THREE_HUNDRED = with(
	one(H, "GideonHorn", "gideon", { PLACE[1] - 1.4, PLACE[2] - 1 }, { face = MIDIAN }),
	one(H, "AbiMan1", "abi1", { PLACE[1] + 1.4, PLACE[2] + 1.2 }, { face = MIDIAN }),
	one(H, "AbiMan2", "abi2", { PLACE[1] - 0.2, PLACE[2] + 2.4 }, { face = MIDIAN }),
	one(H, "AbiMan3", "abi3", { PLACE[1] + 2.4, PLACE[2] - 1.4 }, { face = MIDIAN })
)

return {
	s1_raiders = {
		place = "ophridge",
		as = SERVANT,
		wear = "own",
		land = O,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		cast = with(
			one(O, "OphWoman", "mother", { -30, -6 }, { face = { 30, 28 }, says = says("Quickly. Not the house. They always look in the houses.") }),
			one(O, "OphMan", "father", { 34, 26 }, { face = { -40, -6 } }),
			one(O, "HebBoy", "boy", { 28, 30 }, { face = { -40, -6 } })
		),
		when = {
			["JDG 6:3"] = { show("ophrah_tents", 3), cue("crowd", camels(O, { 90, 10 }, 40)), look(O, 84, 20, 1, 20, 3) },
			["JDG 6:5"] = { look(O, 70, 20, 0.8, 24, 3) },
			["JDG 6:6"] = { look(O, -40, -6, 1.4, 10, 2) },
		},
		beats = {
			[2] = steps(message("Ophrah", "A hill village of the clan of Abi-ezer, in Manasseh. Terraces, olive trees, and caves in the rock. Every harvest, people watch the far side of the valley."), pause(2)),
			[3] = steps(
				cue("crowd", camels(O, { 100, 0 }, 40, { path = { { 100, 0 }, { 80, 20 } }, pace = 1 })),
				message("Camels on the far side", "Dust on the far hills, then the shapes of camels, more than you can count. The grain must be in the caves before they cross."),
				goal("To the caves", { "cave" }, {
					all("Carry the sacks up to the cave", { "do:ophgrain1", "do:ophgrain2", "do:ophgrain3" }),
					part("Hide the cave mouth", "do:ophhide"),
				}),
				pause(1)
			),
		},
	},

	s2_winepress = {
		place = "ophpress",
		hold = true,
		land = O,
		dark = true,
		rise = true,
		light = "cool",
		around = "wayside",
		show = { "ophrah_rock" },
		cast = with(
			one(O, "Gideon", "gideon", { PRESS[1] + 0.4, PRESS[2] }, { face = { PRESS[1] - 2, PRESS[2] } }),
			one(O, "OakStranger", "stranger", { OAK[1] + 0.6, OAK[2] + 1.6 }, { face = PRESS })
		),
		when = {
			["JDG 6:11"] = { look(O, PRESS[1], PRESS[2], 1, 10, 3) },
			["JDG 6:13"] = { go("gideon", { { OAK[1] + 2.6, OAK[2] + 3 } }, 1), look(O, OAK[1] + 1, OAK[2] + 2, 1.2, 12, 2) },
			["JDG 6:19"] = { look(O, OAK[1] - 3, OAK[2] - 2, 0.8, 10, 2) },
			["JDG 6:21"] = { show("ophrah_rockfire", 1), cue("hear", { sound = "breath" }) },
		},
		before = {
			["JDG 6:22"] = steps(
				cue("people", { cast = { one(O, "Gideon", "gideon", { OAK[1] + 2.6, OAK[2] + 3 }, { face = { OAK[1] - 3, OAK[2] - 2 } }) }, afresh = true }),
				hide("ophrah_rockfire", 3)
			),
		},
		beats = {
			[1] = steps(message("At the winepress", "Watched from far off. A man is threshing wheat down in a winepress, where no one would look for it. Under the oak, someone is sitting."), pause(2)),
		},
	},

	s3_altar = {
		place = "ophaltar",
		as = SERVANT,
		wear = "own",
		land = O,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "ophrah_baal" },
		done = { "cave" },
		cast = SERVANTS,
		when = {
			["JDG 6:25"] = { look(O, BAAL[1], BAAL[2], 1, 8, 3) },
			["JDG 6:29"] = { look(O, -14, 4, 1.4, 10, 2) },
			["JDG 6:31"] = { look(O, -10, 8, 1.6, 4, 2) },
			["JDG 6:34"] = { cue("hear", { sound = "trumpetmid" }), look(O, -6, 12, 1.4, 6, 2) },
			["JDG 6:35"] = { cue("crowd", crowd("gathered", O, { 10, 0 }, { -6, 12 }, 80, 3)), look(O, 10, 0, 1, 16, 3) },
		},
		before = {
			["JDG 6:28"] = steps(
				cut(with(
					one(O, "OphMan", "man1", { -10, 10 }, { face = BAAL }),
					one(O, "HebMan2", "man2", { -12, 12 }, { face = BAAL }),
					one(O, "Joash", "joash", { -16, 6 }, { face = { -10, 10 } })
				), "ophvillage", true, "dawn", "city", { hide("ophrah_baal", 0), show("ophrah_thrown", 0), show("ophrah_newaltar", 0) }),
				cue("crowd", crowd("townsmen", O, { -8, 14 }, BAAL, 30, 5))
			),
			["JDG 6:34"] = steps(cue("people", { add = true, cast = { one(O, "GideonHorn", "gideon", { -6, 12 }, { face = { 10, 0 } }) } })),
		},
		beats = {
			[2] = steps(
				message("By night", "Ten of you, and Gideon. The town is asleep. If anyone wakes, they will know whose altar it was."),
				goal("Pull it down", { "altar" }, {
					part("Pull down the altar of Baal, stone by stone", "do:ophbaal"),
					part("Cut down the grove beside it", "do:ophgrove"),
				}),
				hide("ophrah_baal", 2),
				show("ophrah_thrown", 2),
				look(O, -14, 18, 1, 20, 3),
				show("ophrah_newaltar", 3),
				message("Smoke", "On the rock above, a new altar, and smoke going up into the dark. You see it from where you stand, and go home before light."),
				pause(3)
			),
		},
	},

	s4_fleece = {
		place = "ophfloor",
		as = SERVANT,
		wear = "own",
		land = O,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		show = { "ophrah_thrown", "ophrah_newaltar", "ophrah_fleece" },
		done = { "cave", "altar" },
		cast = with(one(O, "Gideon", "gideon", { FLOOR[1] - 2, FLOOR[2] + 1 }, { face = FLOOR })),
		when = {
			["JDG 6:37"] = { look(O, FLOOR[1], FLOOR[2], 0.5, 6, 2) },
			["JDG 6:39"] = { look(O, FLOOR[1] - 2, FLOOR[2] + 1, 1.4, 5, 2) },
			["JDG 6:40"] = { look(O, FLOOR[1], FLOOR[2], 0.5, 6, 2) },
		},
		beats = {
			[2] = steps(goal("The fleece", { "fleece" }, { part("Wring out the fleece", "do:ophwring") }), pause(1)),
		},
	},

	s5_spring = {
		place = "harspring",
		as = SERVANT,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "harod_camp" },
		done = { "cave", "altar", "fleece" },
		cast = with(one(H, "Gideon", "gideon", { SPRING[1] + 4, SPRING[2] + 4 }, { face = { SPRING[1] + 10, SPRING[2] } })),
		crowds = {
			crowd("israel", H, { CAMP[1] + 10, CAMP[2] }, SPRING, 120, 4),
			camels(H, MIDIAN, 60),
		},
		when = {
			["JDG 7:1"] = { look(H, MIDIAN[1], MIDIAN[2], 1, 24, 3) },
			["JDG 7:3"] = { cue("crowd", { id = "israel", path = { { CAMP[1] + 10, CAMP[2] }, { -80, 60 } }, pace = 2.4 }) },
			["JDG 7:4"] = { cue("crowd", crowd("tenthousand", H, { SPRING[1] + 14, SPRING[2] + 6 }, SPRING, 60, 6)) },
			["JDG 7:6"] = { cue("crowd", { id = "tenthousand", act = "bow" }) },
			["JDG 7:8"] = { cue("crowd", { id = "tenthousand", path = { { SPRING[1] + 14, SPRING[2] + 6 }, { -80, 70 } }, pace = 2 }) },
		},
		beats = {
			[3] = steps(
				goal("At the water", { "drink" }, { part("Drink from the stream", "do:harlap") }),
				message("Down on their knees", "Almost everyone around you is down on their knees to drink. A few, like you, drank from their hands. The Bible does not say why the test was this one, so neither does the game."),
				pause(3)
			),
		},
	},

	s6_night = {
		place = "harwatch",
		hold = true,
		land = H,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "harod_camp" },
		done = { "cave", "altar", "fleece", "drink" },
		cast = with(
			one(H, "Gideon", "gideon", { WATCH[1] - 3, WATCH[2] + 3 }, { face = WATCH }),
			one(H, "Phurah", "phurah", { WATCH[1] - 4, WATCH[2] + 4.4 }, { face = WATCH }),
			one(H, "Midianite1", "dreamer", { WATCH[1] + 1.6, WATCH[2] - 1 }, { face = { WATCH[1] + 3, WATCH[2] - 2 } }),
			one(H, "Midianite2", "fellow", { WATCH[1] + 3, WATCH[2] - 2 }, { face = { WATCH[1] + 1.6, WATCH[2] - 1 } })
		),
		crowds = { camels(H, MIDIAN, 60) },
		when = {
			["JDG 7:12"] = { look(H, MIDIAN[1], MIDIAN[2], 0.6, 24, 3) },
			["JDG 7:13"] = { look(H, WATCH[1] + 2.2, WATCH[2] - 1.4, 1.4, 4, 2) },
			["JDG 7:19"] = { look(H, MIDIAN[1], MIDIAN[2], 0.8, 18, 3) },
			["JDG 7:21"] = {
				cue("crowd", crowd("midian", H, MIDIAN, { 40, -40 }, 90, 9, { torches = true, path = { MIDIAN, { 40, -30 }, { 70, -60 } }, pace = 3 })),
				cue("crowd", { id = "camels", path = { MIDIAN, { 60, -40 }, { 90, -70 } }, pace = 3 }),
				cue("hear", { sound = "shout" }),
			},
		},
		before = {
			["JDG 7:15"] = cut(with(
				one(H, "GideonHorn", "gideon", { CAMP[1] + 3, CAMP[2] + 1 }, { face = { CAMP[1] + 8, CAMP[2] } }),
				one(H, "AbiMan1", "abi1", { CAMP[1] + 6, CAMP[2] + 2 }, { face = { CAMP[1] + 3, CAMP[2] + 1 } }),
				one(H, "AbiMan2", "abi2", { CAMP[1] + 7, CAMP[2] - 1 }, { face = { CAMP[1] + 3, CAMP[2] + 1 } })
			), "harcamp", true, "night", "hush"),
			["JDG 7:19"] = steps(
				goal("The signal", { "signal" }, { part("When Gideon blows, break your pitcher and blow", "do:harbreak") }),
				cue("hear", { sound = "trumpetloud" }),
				cue("crowd", crowd("threehundred", H, PLACE, MIDIAN, 30, 11, { torches = true, act = "shout" }))
			),
		},
		beats = {
			[3] = steps(message("At the edge of their camp", "Watched from the dark. Two men creep down to the tents and lie still, and hear two others talking."), pause(2)),
			[6] = steps(
				goal("Round the camp", { "gear" }, {
					part("Take a trumpet, a pitcher, and a lamp", "do:hargear"),
					part("Creep to your place with the lamp hidden", "do:harstand"),
				}),
				cue("people", { cast = THREE_HUNDRED, afresh = true }),
				pause(1)
			),
			[8] = steps(
				message("Stand in your place", "Lamps all round the hills at once, and trumpets, and shouting. You stay where you are. Below, the camp wakes into a panic."),
				show("harod_sherds", 0),
				pause(3)
			),
			[10] = steps(message("Far below", "Torches running in every direction, and noise, all through the valley. You stand on the hill and do not go down."), pause(2)),
		},
	},
} :: { [string]: any }
