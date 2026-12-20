--!strict
-- How episode 25 (DEU 6, 30, 31, 34) is acted out. The player is an added young
-- Israelite of Judah, a child of the one who grew up in the wilderness, and hears
-- Moses as one of "all Israel" (DEU 31:1). Nobody goes up the mountain with him.
-- The land he was shown is seen by eyes without a body; who shows it is never
-- drawn. His death and burial are only read.

local Kit = require("../StageKit")
local Nebo = require("../Nebo")
local Plains = require("../Plains")

local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local YOUNG = "the young Israelite"
local L, N = "plains", "nebo"
local MOSES = Plains.SPEAK

local function people(id: string, at: { number }, face: { number }, count: number, seed: number): any
	return { id = id, land = L, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
end
local HEARERS = { people("hearers", { 2, 12 }, MOSES, 70, 5), people("hearersnorth", { -30, 4 }, MOSES, 40, 8) }
local function speaking(joshua: { number }?): { any }
	return with(
		one(L, "MosesAged", "moses", { MOSES[1], MOSES[2] + 1 }, { face = { 0, 10 } }),
		one(L, "JoshuaAged", "joshua", joshua or { MOSES[1] + 5, MOSES[2] - 1 }, { face = { 0, 10 } })
	)
end
local function family(at: { number }, face: { number }, words: any?): { any }
	return with(
		one(L, "HebMan1", "father", { at[1], at[2] }, { face = face, says = words }),
		one(L, "HebWoman1", "mother", { at[1] + 1.5, at[2] + 0.8 }, { face = face }),
		one(L, "HebGirl", "sister", { at[1] - 1.3, at[2] + 0.9 }, { face = face })
	)
end
local function seen(name: string, seconds: number?): any
	local at = (Nebo.SEEN :: any)[name]
	return steps(look(N, at[1], at[2], at[3], 0, 2.5), pause(seconds or 2.8))
end
local RIVERWARD = { -60, 10 }

return {
	s1_shema = {
		place = "plainhome",
		as = YOUNG,
		wear = "own",
		land = L,
		dark = true,
		rise = true,
		light = "dawn",
		around = "camp",
		show = { "plains_shard" },
		cast = with(
			flock(L, "goat", "goat", Plains.FOLD, 6),
			family({ 30.6, 18.6 }, { 42, 14 }, says("Take them down to the water before the sun is high. And come straight back. Moses is going to speak.")),
			one(L, "HebMan3", "neighbour", { 12, 19 }, { face = { 12, 22 }, says = says("Everyone is to come. Everyone, they said, down to the little ones.") }),
			one(L, "HebWoman2", "baker", { 24.6, 20 }, { face = { 24, 18 } })
		),
		before = {
			["DEU 6:1"] = cut(with(speaking(), family({ -1.6, 5.6 }, MOSES)), "plainhear", true, "day", "camp", {
				cue("crowd", HEARERS[1]),
				cue("crowd", HEARERS[2]),
			}),
		},
		when = {
			["DEU 6:1"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
			["DEU 6:4"] = { cue("around", { around = "hush" }), look(L, MOSES[1], MOSES[2], 1.8, 6, 2) },
			["DEU 6:7"] = { look(L, -1.6, 5.6, 1.2, 10, 2) },
		},
		beats = {
			[1] = steps(
				message("The plains of Moab", "Every tent you have ever slept in has been a tent like these. Over the river there are trees. You have been looking at them for weeks."),
				pause(1)
			),
			[2] = steps(goal("Before the people gather", { "chores", "choreshome" }, {
				part("Let the goats out of the fold", "do:plaingoats"),
				walkTo("Lead them west through the camp, down to the river", "plaindrink", L, { -44, 22 }, 5),
				part("Bring them home, and close the fold", "do:plaingate"),
			})),
			[5] = steps(message("Hear, O Israel", "Nobody coughs, nobody whispers. The words are kept in your journal."), pause(4)),
			[7] = steps(
				cut(with(family({ 23.6, 17 }, { 27, 19 }), flock(L, "goat", "goat", Plains.FOLD, 6)), "plainevening", true, "evening", "camp", {
					cue("crowd", { id = "hearers", act = "gone" }),
					cue("crowd", { id = "hearersnorth", act = "gone" }),
				}),
				look(L, 22.3, 17.9, 1, 8, 2),
				{
					kind = "order",
					title = "Your sister wants to learn them",
					text = "She has the words, but not their order. Help her. What comes first, and what comes after?",
					label = Kit.ADDED,
					refs = { "DEU 6:4", "DEU 6:5" },
				},
				message("She has it", "She says it three times, faster each time, and then once slowly, as he did."),
				pause(1)
			),
			[8] = steps(goal("Something to keep", { "shard" }, { part("Scratch the words on a piece of broken jar, by the tent", "do:plainshard") }), pause(1)),
		},
	},

	s2_when_thy_son_asketh = {
		place = "plainhear",
		as = YOUNG,
		wear = "own",
		land = L,
		dark = true,
		rise = true,
		around = "camp",
		cast = with(speaking(), family({ -1.6, 5.6 }, MOSES)),
		crowds = HEARERS,
		done = { "chores", "choreshome", "shard" },
		when = {
			["DEU 6:10"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
			["DEU 6:20"] = { look(L, -2.9, 6.5, 1, 8, 2) },
			["DEU 6:21"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
		},
		beats = {
			[4] = steps(
				cut(with(
					family({ 21.6, 19 }, { 24, 18 }),
					one(L, "HebElder", "old", { 25.6, 19.4 }, { face = { 23, 17 } }),
					one(L, "HebBoy", "child", { 23, 15.4 }, { face = { 25.6, 19.4 } })
				), "plainevening", true, "night", "camp", {
					cue("crowd", { id = "hearers", act = "gone" }),
					cue("crowd", { id = "hearersnorth", act = "gone" }),
				}),
				look(L, 25.6, 19.4, 1.3, 8, 2),
				message("The old one by the fire", "\"You want to know what I saw? I was smaller than you are. Come closer, then. The fire is warm, and my voice is not what it was.\"", Kit.PERIOD),
				cut({}, "farshore", false, "dream", "shore"),
				message("What the old one saw", "\"The sea. We had walked through it in the night, and I was carried, and I remember that my feet were dry. In the morning I looked back, and there was no road there.\"", Kit.PERIOD),
				pause(4),
				cut({}, "mntfoot", false, "dream", "hush", { show("sinai_cloud", 0) }),
				message("What the old one saw", "\"And the mountain. I hid my face in my mother's coat. I could feel the ground shaking through her. I have never been so frightened, and I have never since been sure that frightened is the word.\"", Kit.PERIOD),
				pause(4),
				cut(with(
					family({ 21.6, 19 }, { 24, 18 }),
					one(L, "HebElder", "old", { 25.6, 19.4 }, { face = { 23, 17 } }),
					one(L, "HebBoy", "child", { 23, 15.4 }, { face = { 25.6, 19.4 } })
				), "plainevening", true, "night", "camp"),
				message("The fire burns down", "\"Now you have heard it from someone who was there. One day I will not be here to ask. Then they will ask you.\"", Kit.PERIOD),
				pause(2)
			),
		},
	},

	s3_choose_life = {
		place = "plainhear",
		as = YOUNG,
		wear = "own",
		land = L,
		dark = true,
		rise = true,
		around = "camp",
		cast = with(speaking(), family({ -1.6, 5.6 }, MOSES)),
		crowds = HEARERS,
		done = { "chores", "choreshome", "shard" },
		when = {
			["DEU 30:11"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
			["DEU 30:12"] = { look(L, MOSES[1], MOSES[2] - 10, 24, 0, 2.5) },
			["DEU 30:13"] = { look(L, -90, 10, 2, 8, 2.5) },
			["DEU 30:14"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
			["DEU 30:19"] = { cue("around", { around = "hush" }), look(L, MOSES[1], MOSES[2], 1.8, 6, 2) },
		},
		beats = {
			[4] = steps(
				show("plains_paths", 1),
				look(L, Plains.FORK[1], Plains.FORK[2], 0, 8, 2.5),
				message("Two paths in the dust", "Somebody has drawn them with a stick: one toward the river, and one back toward the desert. The small children are already walking on them."),
				goal("Two paths", nil, { walkTo("Walk toward the river", "plainpath", L, { Plains.FORK[1] - 11, Plains.FORK[2] - 7 }, 4) }),
				look(L, RIVERWARD[1], RIVERWARD[2], 2, 8, 2),
				pause(3)
			),
		},
	},

	s4_be_strong = {
		place = "plainfar",
		as = YOUNG,
		wear = "own",
		land = L,
		dark = true,
		rise = true,
		around = "camp",
		cast = with(speaking(), family({ 12, 22.6 }, MOSES), one(L, "HebMan4", "tall", { 11.6, 17.6 }, { face = MOSES, says = says("A hundred and twenty years. My father was born, and grew old, and he was the same.") })),
		crowds = { people("hearers", { 2, 8 }, MOSES, 90, 5), people("hearersnorth", { -30, 4 }, MOSES, 40, 8) },
		done = { "chores", "choreshome", "shard" },
		when = {
			["DEU 31:1"] = { look(L, MOSES[1], MOSES[2], 1.6, 6, 2) },
			["DEU 31:3"] = { look(L, -90, 0, 3, 8, 2.5) },
			["DEU 31:6"] = { look(L, MOSES[1], MOSES[2], 1.6, 6, 2) },
			["DEU 31:7"] = { go("joshua", { { MOSES[1] + 1.8, MOSES[2] + 1 } }, 1.2, { face = { MOSES[1], MOSES[2] + 1 } }), look(L, MOSES[1] + 1, MOSES[2], 1.6, 6, 2) },
		},
		beats = {
			[4] = steps(
				message("Over all those heads", "From here they are as small as your thumb: the old man, and the one beside him, standing very straight."),
				pause(4)
			),
		},
	},

	s5_nebo = {
		place = "plaindawn",
		as = YOUNG,
		wear = "own",
		land = L,
		dark = true,
		rise = true,
		plain = true,
		light = "dim",
		around = "hush",
		cast = with(
			one(L, "MosesAged", "moses", { 56, -38 }, { face = { 132, -46 } }),
			one(L, "HebGirl", "sister", { 45.6, -10.6 }, { follow = 1 }),
			one(L, "HebMan2", "friend1", { 59.6, -22.4 }, { face = { 80, -40 }, says = says("He is going by himself.") }),
			one(L, "HebWoman2", "friend2", { 60.4, -18.6 }, { face = { 80, -40 } })
		),
		done = { "chores", "choreshome", "shard" },
		before = {
			["DEU 34:1"] = cut({}, "nebotop", false, "bright", "wayside"),
			["DEU 34:5"] = cut(with(
				one(L, "HebGirl", "sister", { 60.6, -18.6 }, { face = { 132, -46 } }),
				one(L, "HebMan2", "friend1", { 59.6, -22.4 }, { face = { 132, -46 } }),
				one(L, "HebWoman2", "friend2", { 64, -17 }, { face = { 132, -46 } })
			), "plainrise", true, "evening", "hush", { hide("plains_figure", 0) }),
			["DEU 34:8"] = cut(with(
				family({ 21.6, 17 }, { 24, 19 }),
				one(L, "HebElder", "old", { 25.6, 19.4 }, { face = { 23, 17 } })
			), "plainevening", true, "dim", "hush", { cue("crowd", people("mourners", { 6, 12 }, { 20, 14 }, 40, 3)) }),
			["DEU 34:9"] = cut(with(
				one(L, "JoshuaAged", "joshua", { MOSES[1], MOSES[2] + 1 }, { face = { 0, 10 } }),
				family({ -1.6, 5.6 }, MOSES)
			), "plainhear", true, "day", "camp", { cue("crowd", { id = "mourners", act = "gone" }), cue("crowd", HEARERS[1]) }),
		},
		when = {
			["DEU 34:1"] = steps(pause(1), seen("gilead"), seen("dan")),
			["DEU 34:2"] = steps(seen("naphtali"), seen("ephraim"), seen("judah"), seen("sea")),
			["DEU 34:3"] = steps(seen("south"), seen("jericho"), seen("zoar")),
			["DEU 34:4"] = steps(seen("jericho", 1)),
			["DEU 34:5"] = { look(L, Plains.SUMMIT[1], Plains.SUMMIT[2], 40, 4, 2.5) },
			["DEU 34:8"] = { cue("hear", { sound = "sigh" }), look(L, 21.6, 17, 1, 8, 2) },
			["DEU 34:9"] = { look(L, MOSES[1], MOSES[2], 1.6, 8, 2) },
		},
		beats = {
			[1] = steps(
				goal("Before dawn", nil, { walkTo("Climb the low rise at the east edge of the camp", "plainclimb", L, { 62, -21 }, 4) }),
				go("moses", { { 66, -40 }, { 79, -44 } }, 1),
				look(L, 66, -40, 1.6, 8, 2),
				message("He does not look back", "He walks like a much younger man. There is one path up there, and only one person on it."),
				pause(5),
				cue("light", { light = "sunset", fade = 6 }),
				show("plains_figure", 2),
				look(L, Plains.SUMMIT[1], Plains.SUMMIT[2], 46, 4, 2.5),
				message("The top of the mountain", "The sun comes up behind it. Your sister sees him first, and points: something very small, standing still."),
				pause(4)
			),
			[3] = steps(pause(3)),
			[5] = steps(pause(4)),
			[7] = steps(
				goal("Thirty days", { "mourning" }, { part("Sit down with your family", "do:plainmourn") }),
				cue("light", { light = "night", fade = 3 }), pause(4),
				cue("light", { light = "dawn", fade = 3 }), pause(4),
				cue("light", { light = "evening", fade = 3 }), pause(4),
				cue("light", { light = "night", fade = 3 }), pause(4),
				cue("light", { light = "dawn", fade = 3 }), pause(3),
				message("Nobody strikes a tent", "People cook, and forget to eat. They sit down together and begin sentences about him. Thirty mornings, and each of them comes up behind that mountain."),
				pause(2)
			),
			[9] = steps(
				cut(with(family({ -41, -3.4 }, { -90, -8 })), "plainriver", true, "evening", "stream", { cue("crowd", { id = "hearers", act = "gone" }) }),
				goal("The river's edge", { "lastlook" }, { part("Look across at Jericho, with the potsherd in your hand", "do:plainlook") }),
				look(L, -90, -8, 3, 6, 2.5),
				pause(6)
			),
		},
	},
} :: { [string]: any }
