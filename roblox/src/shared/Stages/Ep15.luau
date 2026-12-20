--!strict
-- How episode 15 (JOB 1-2; 19:23-27; 38:1-40:5; 42) is acted out. The player is
-- an added servant who works with the oxen, and the first of the four who come to
-- the door. What is said in heaven is only read, over an empty sky, and nobody in
-- the story ever hears it. No one is seen hurt, the fall of the house is only
-- told, and Job's sores are not drawn. Out of the whirlwind come only the KJV's
-- words; each thing asked about is then somewhere to go and look.

local Kit = require("../StageKit")
local Uz = require("../Uz")
local Wilds = require("../Wilds")

local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a servant in Job's house"
local U, W = "uz", "wilds"
local DOOR = { -14, -6.4 }
local ASH = Uz.ASHES

-- Sitting on the ground: legs folded under, so that much lower.
local function seated(who: string, id: string, x: number, z: number, face: { number }, more: any?): any
	local made = one(U, who, id, { x, z, Uz.height(x, z) - 0.46 }, more)
	made.face = face
	return made
end
local TO_JOB = { ASH[1], ASH[2] }
local FRIENDS = with(
	seated("Eliphaz", "eliphaz", -42.8, -26, TO_JOB),
	seated("Bildad", "bildad", -43.2, -22.4, TO_JOB),
	seated("Zophar", "zophar", -46.4, -20.4, TO_JOB)
)
local SITTING = with(seated("JobMourning", "job", ASH[1], ASH[2], { -42, -22 }), FRIENDS)
local HERDS = with(
	flock(U, "sheep", "sheep", { -14, 42 }, 9),
	flock(U, "camel", "camel", { 10, 40 }, 5),
	flock(U, "donkey", "ass", { 48, 16 }, 4)
)

local function creature(kind: string, count: number): { any }
	local home = Wilds.HOMES[kind]
	local who = ({ goat = "ibex", ass = "asswild", ox = "oxwild", horse = "horsewar", raven = "raven" } :: any)[kind] or kind
	local list = {}
	for i = 1, count do
		local a = i * 2.4
		local at: { number } = { home[1] + math.cos(a) * 2.4 * math.sqrt(i - 1), home[2] + math.sin(a) * 2.4 * math.sqrt(i - 1) }
		list[i] = one(W, who, "wild" .. kind .. i, at, { graze = true })
	end
	return list
end
local NEST = Wilds.height(62, -15) + 10
local WILD = with(
	one(W, "lion", "wildlion1", { 55, 21 }, { face = { 40, 16 } }),
	one(W, "lion", "wildlion2", { 57.4, 18.6 }, { graze = true }),
	one(W, "raven", "wildraven1", { 35, -30, Wilds.height(35, -36) + 8 }, { path = { { 24, -24, Wilds.height(35, -36) + 10 }, { 44, -28, Wilds.height(35, -36) + 9 }, { 35, -36, Wilds.height(35, -36) + 6 } }, loop = true, pace = 5 }),
	creature("goat", 5),
	creature("ass", 5),
	creature("ox", 2),
	creature("ostrich", 3),
	creature("horse", 1),
	one(W, "eagle", "wildeagle1", { 63, -15, NEST }, { face = { 46, -8 } }),
	one(W, "hawk", "wildhawk1", { 52, -2, 24 }, { path = { { 40, -20, 26 }, { 60, 6, 23 }, { 76, -20, 27 }, { 52, -2, 24 } }, loop = true, pace = 6 })
)
local function view(place: string, light: string?, around: string, more: { any }?): { any }
	return cut(WILD, place, true, light, around, more)
end
local function listen(spot: string, title: string): any
	return goal(title, { spot .. "ing" }, { part("Listen", "do:" .. spot) })
end
local function found(text: string, kind: string, r: number): any
	return walkTo(text, "wild" .. kind, W, Wilds.HOMES[kind], r)
end
local SILENT = steps(cue("sleep", { seconds = 1 }), cue("light", { light = "night", fade = 0.5 }), cue("wake", { seconds = 1.5 }), pause(1.5), cue("sleep", { seconds = 1 }), cue("light", { light = "dawn", fade = 0.5 }), cue("wake", { seconds = 1.5 }), pause(1))

local function messenger(who: string, id: string, from: { number }, stop: { number }): any
	return cue("people", { add = true, cast = { one(U, who, id, from, { path = { stop }, pace = 5, turn = DOOR }) } })
end

return {
	s1_uz = {
		place = "uzgate",
		as = SERVANT,
		wear = "own",
		land = U,
		dark = true,
		rise = true,
		around = "flock",
		show = { "uz_feasthouse", "uz_rows", "uz_herds" },
		cast = with(
			one(U, "Job", "job", { -10, -4 }, { path = { { -10, -4 }, { -2, 3 }, { -12, -2 } }, loop = true, pace = 0.9, says = says("There you are. Were the lambs up before you again?", "He knows every servant's name, and asks after your mother's knee.") }),
			one(U, "JobWife", "wife", { -18, -8 }, { face = { -8, 2 } }),
			one(U, "UzMan1", "hand1", { 24, 4 }, { face = { 30, 0 }, says = says("The brown one pulls left. Do not let him talk you into it.") }),
			one(U, "UzMan2", "hand2", { -13, 36 }, { face = { -14, 42 } }),
			one(U, "JobSon1", "son1", { -27, 21 }, { face = { -24, 18 } }),
			one(U, "JobDaughter1", "daughter1", { -25, 19.6 }, { face = { -27, 21 } }),
			one(U, "JobSon2", "son2", { -24.4, 22 }, { face = { -26, 20 } }),
			HERDS,
			one(U, "oxplough", "team", { 31, 0 }, { face = { 48, 0 } })
		),
		when = {
			["JOB 1:1"] = { look(U, -10, -3, 1.6, 8, 2) },
			["JOB 1:3"] = { look(U, -2, 44, 1, 8, 3) },
			["JOB 1:4"] = { look(U, -32, 26, 2, 8, 2.5) },
		},
		beats = {
			[1] = steps(message("A great household, in the east", "Tents, stone houses, wide fields, and herds as far as you can see. Nobody knows today where the land of Uz was.", "Historical context"), pause(1)),
			[3] = steps(
				goal("A morning's ploughing", { "plough" }, { part("Yoke the oxen, in the field to the east", "do:uzyoke") }),
				cue("follow", { id = "team" }),
				goal("One straight row", nil, { walkTo("Lead them along the edge of the ploughed ground, to the far end", "uzrow", U, { 47, 3 }, 3) }),
				show("uz_newrow", 2),
				message("It is nearly straight", "The man at the next plough looks along it with one eye shut, and nods."),
				goal("They are thirsty too", { "drink" }, { part("Bring them back to the trough by the ditch", "do:uzwater") })
			),
		},
	},

	s2_heaven = {
		place = "uzsky",
		hold = true,
		plain = true,
		land = U,
		dark = true,
		rise = true,
		light = "bright",
		around = "hush",
		show = { "uz_feasthouse", "uz_rows", "uz_herds" },
		cast = {},
		when = { ["JOB 1:6"] = { look(U, 34, -100, 60, 4, 3) } },
		beats = {
			[2] = steps(message("Job never heard these words", "Nobody in this story is told of them. You have read them. The servant you play has not."), pause(1.5)),
		},
	},

	s3_messengers = {
		place = "uzplough",
		as = SERVANT,
		wear = "own",
		land = U,
		dark = true,
		rise = true,
		around = "flock",
		show = { "uz_feasthouse", "uz_rows", "uz_newrow", "uz_herds" },
		cast = with(
			one(U, "oxplough", "team", { 41, 2 }, { path = { { 41, 2 }, { 30, 2 } }, pace = 0.8 }),
			one(U, "UzMan1", "hand1", { 45, -3 }, { face = { 70, -6 }, says = says("Who is that, on the ridge?") }),
			flock(U, "donkey", "ass", { 48, 12 }, 4),
			one(U, "Job", "job", DOOR, { face = { 4, 4 } }),
			one(U, "JobWife", "wife", { -17, -8 }, { face = { -8, 2 } })
		),
		when = {
			["JOB 1:16"] = { messenger("UzMan2", "second", { -8, 38 }, { -10.6, -1.6 }), cue("hear", { sound = "breath" }) },
			["JOB 1:17"] = { messenger("UzMan3", "third", { 12, 34 }, { -9, -3 }) },
			["JOB 1:18"] = { messenger("UzMan1", "fourth", { -24, 16 }, { -16, -1.4 }) },
			["JOB 1:19"] = { look(U, -32, 46, 8, 6, 2), pause(2) },
			["JOB 1:20"] = { look(U, DOOR[1], DOOR[2], 1.4, 6, 2) },
		},
		before = {
			["JOB 1:13"] = { look(U, -10, -8, 1.6, 8, 2) },
			["JOB 1:14"] = steps(goal("At the door", { "tell" }, { part("Tell Job", "do:uztell") })),
			["JOB 1:18"] = steps(cue("around", { around = "gale" }), show("uz_wind", 1.5), hide("uz_feasthouse")),
			["JOB 1:20"] = steps(cue("change", { id = "job", who = "JobMourning" }), cue("bow", { id = "job", times = 1 }), pause(2)),
		},
		beats = {
			[1] = steps(
				look(U, 74, -4, 3, 8, 2),
				cue("people", { add = true, cast = with(
					one(U, "camelraider", "raid1", { 76, -10 }, { path = { { 58, -8 }, { 50, 8 } }, pace = 3 }),
					one(U, "camelraider", "raid2", { 78, -2 }, { path = { { 60, -2 }, { 49, 2 } }, pace = 2.8 }),
					one(U, "camelraider", "raid3", { 77, 6 }, { path = { { 60, 6 }, { 52, 14 } }, pace = 2.9 }),
					one(U, "camelraider", "raid4", { 79, 13 }, { path = { { 62, 14 }, { 53, 19 } }, pace = 2.7 })
				) }),
				cue("hear", { sound = "shout" }),
				message("Riders", "On the ridge, between you and the sun. Then more of them. They are not stopping. Run!"),
				goal("Run", nil, {
					walkTo("Over the first ditch, past the trough", "uzrun", U, { 15, 6 }, 6),
					walkTo("On, to Job's door", "uzdoor", U, { -11, -2 }, 4),
				}),
				message("At his door", "You cannot get your breath. He waits. You look behind you for the others, and the road is empty."),
				pause(1)
			),
			[3] = steps(pause(1)),
			[5] = steps(hide("uz_wind", 3), cue("around", { around = "hush" }), pause(1)),
		},
	},

	s4_ashes = {
		place = "uzsky",
		as = SERVANT,
		wear = "own",
		hold = true,
		plain = true,
		land = U,
		dark = true,
		rise = true,
		light = "bright",
		around = "hush",
		show = { "uz_rows", "uz_newrow" },
		cast = {},
		when = {
			["JOB 2:1"] = { look(U, 34, -100, 60, 4, 3) },
			["JOB 2:9"] = { look(U, ASH[1], ASH[2], 1, 6, 2) },
			["JOB 2:11"] = { look(U, -58, -32, 1.4, 6, 2) },
			["JOB 2:12"] = { cue("bow", { id = "friend", times = 1 }) },
		},
		before = {
			["JOB 2:8"] = cut(with(
				seated("JobMourning", "job", ASH[1], ASH[2], { -40, -18 }),
				one(U, "JobWife", "wife", { -42.6, -21.4 }, { face = TO_JOB })
			), "uzashes", true, "cool", "hush"),
			["JOB 2:11"] = steps(cue("people", { add = true, cast = with(
				one(U, "Eliphaz", "friend1", { -58, -33 }, { path = { { -58, -33 }, { -51, -27 } }, pace = 1 }),
				one(U, "Bildad", "friend2", { -59, -31 }, { path = { { -59, -31 }, { -51.6, -24.6 } }, pace = 1 }),
				one(U, "Zophar", "friend3", { -60, -32.6 }, { path = { { -60, -32.6 }, { -52.6, -26 } }, pace = 1 })
			) }), go("wife", { { -30, -14 }, { -18, -8 } }, 1, { gone = true })),
			["JOB 2:13"] = cut(SITTING, "uzashes", true, "evening", "hush"),
		},
		beats = {
			[3] = steps(pause(1)),
			[5] = steps(
				cue("light", { light = "dawn", fade = 3 }),
				goal("The first morning", { "sevendays" }, {
					part("Take bread from Job's door", "do:uzbread"),
					part("Set it down among them", "do:uzmorning"),
				}),
				SILENT,
				SILENT,
				cue("light", { light = "evening", fade = 3 }),
				goal("The seventh evening", { "sevennights" }, {
					part("Fill a skin at Job's door", "do:uzjar"),
					part("Pour water for them", "do:uzevening"),
					part("Sit with them", "do:uzsit"),
				}),
				pause(5)
			),
		},
	},

	s5_redeemer = {
		place = "uzashes",
		as = SERVANT,
		wear = "own",
		land = U,
		dark = true,
		rise = true,
		light = "cool",
		around = "wayside",
		show = { "uz_rows", "uz_newrow" },
		cast = SITTING,
		when = { ["JOB 19:23"] = { look(U, ASH[1], ASH[2], 1, 6, 2) } },
		beats = {
			[1] = steps(
				cue("hear", { sound = "shout" }),
				message("The silence is over", "They have been at it for days. You hear the voices from the well, and from the field, though not the words. All of it is in the Bible: Job 3 to 37."),
				goal("Voices", nil, { walkTo("Go nearer, to where you can hear him", "uznear", U, { -41, -19 }, 4) })
			),
			[3] = steps(goal("Written", { "written" }, { part("Look under the stone, by the edge of the ashes", "do:uzpage") }), pause(1)),
		},
	},

	s6_whirlwind = {
		place = "uzashes",
		as = SERVANT,
		wear = "own",
		land = U,
		dark = true,
		rise = true,
		light = "storm",
		around = "gale",
		show = { "uz_rows", "uz_newrow", "uz_whirl" },
		cast = SITTING,
		when = {
			["JOB 38:1"] = { cue("hear", { sound = "thunder" }), cue("shake", { fade = 2, size = 0.5 }), look(U, Uz.WHIRL[1], Uz.WHIRL[2], 24, 10, 3) },
			["JOB 38:4"] = { look(U, Uz.WHIRL[1], Uz.WHIRL[2], 24, 10, 2) },
			["JOB 40:1"] = { look(U, Uz.WHIRL[1], Uz.WHIRL[2], 24, 10, 2) },
			["JOB 40:4"] = { look(U, ASH[1], ASH[2], 1, 6, 2) },
		},
		before = {
			["JOB 38:12"] = cut(SITTING, "uzashes", true, "storm", "gale", { show("uz_whirl", 0) }),
			["JOB 38:39"] = view("willion", "cool", "wayside", { hide("wilds_rain") }),
			["JOB 38:41"] = view("wilraven", "cool", "wayside"),
			["JOB 39:1"] = view("wilgoat", "cool", "wayside"),
			["JOB 39:5"] = view("wilass", nil, "wayside"),
			["JOB 39:9"] = view("wilox", nil, "wayside"),
			["JOB 39:13"] = view("wilostrich", nil, "wayside"),
			["JOB 39:19"] = view("wilhorse", nil, "wayside"),
			["JOB 39:26"] = view("wileagle", nil, "gale"),
			["JOB 40:1"] = cut(SITTING, "uzashes", true, "storm", "gale", { show("uz_whirl", 0) }),
		},
		beats = {
			[3] = steps(
				view("wilstone", "dawn", "gale"),
				listen("wlstone", "Who laid it?"),
				view("wilnight", "night", "hush", { show("wilds_stars", 0) }),
				listen("wlstars", "Who heard them sing?"),
				view("wilsea", "storm", "shore", { hide("wilds_stars"), show("wilds_garment", 0) }),
				listen("wlsea", "Who shut it in?")
			),
			[6] = steps(
				view("wilsnow", "cool", "gale", { hide("wilds_garment") }),
				listen("wlsnow", "Who has been in the stores?"),
				view("wilwaste", "storm", "rain", { cue("weather", { weather = "rain" }) }),
				show("wilds_rain", 4),
				listen("wlwaste", "Who is it for?"),
				view("wilnight", "night", "hush", { cue("weather", {}), show("wilds_orion", 0) }),
				listen("wlorion", "Who can tie them, or let them go?"),
				view("wilmiddle", "storm", "storming", { hide("wilds_orion") }),
				listen("wlcloud", "Who sends them?")
			),
			[9] = steps(
				view("wilmiddle", nil, "wayside"),
				message("Nobody feeds them", "You can go where you like now. Find each of them, living as it lives. None of them needs you.", Kit.ADDED),
				goal("In the open country", nil, {
					found("The horse, by itself on the grass", "horse", 9),
					found("The great wild ox, north and west", "ox", 8),
					found("The ostriches, on the sand to the south-west", "ostrich", 9),
					found("The wild asses, far out in the waste", "ass", 10),
				}),
				goal("Among the rocks and trees", nil, {
					found("The wild goats, under the snow", "goat", 9),
					found("The ravens, at their nest in the tall tree", "raven", 9),
					found("The eagle, on her crag to the east", "eagle", 13),
					found("The lions, south of the crag. Not too near", "lion", 14),
				})
			),
			[10] = steps(message("The wild ox", "The King James Version says unicorn. The Hebrew word is the name of a strong wild animal, and most Bible dictionaries take it for the great wild ox, which is what is drawn here.", "Historical context"), pause(1)),
		},
	},

	s7_end = {
		place = "uznear",
		as = SERVANT,
		wear = "own",
		land = U,
		dark = true,
		rise = true,
		light = "cool",
		around = "hush",
		show = { "uz_rows", "uz_newrow" },
		cast = with(seated("JobMourning", "job", ASH[1], ASH[2], { -42, -22 }), FRIENDS),
		when = {
			["JOB 42:1"] = { look(U, ASH[1], ASH[2], 1, 6, 2) },
			["JOB 42:7"] = { look(U, -43, -24, 1, 6, 2) },
			["JOB 42:12"] = { look(U, -2, 44, 1, 8, 3) },
			["JOB 42:13"] = { look(U, -28, 20, 1.2, 8, 2) },
		},
		before = {
			["JOB 42:10"] = cut(with(
				one(U, "JobMourning", "job", { -43.4, -22.6 }, { face = { -40, -19 } }),
				one(U, "Eliphaz", "eliphaz", { -40, -18.4 }, { face = { -43, -22 } }),
				one(U, "Bildad", "bildad", { -38.6, -20.6 }, { face = { -43, -22 } }),
				one(U, "Zophar", "zophar", { -41.6, -17 }, { face = { -43, -22 } })
			), "uznear", true, "dawn", "hush"),
			["JOB 42:11"] = cut(with(
				one(U, "Job", "job", DOOR, { face = { -8, 4 } }),
				one(U, "JobWife", "wife", { -16, -6.6 }, { face = { -8, 4 } }),
				one(U, "UzMan2", "kin1", { -4, 6 }, { path = { { -4, 6 }, { -10.6, -2.4 } }, pace = 1 }),
				one(U, "HebWoman2", "kin2", { -3, 8 }, { path = { { -3, 8 }, { -12, -1.6 } }, pace = 1 }),
				one(U, "UzMan3", "kin3", { -1, 7 }, { path = { { -1, 7 }, { -9.6, -4 } }, pace = 1 }),
				HERDS,
				flock(U, "sheep", "more", { 2, 50 }, 10)
			), "uzhouse", true, nil, "camp", { show("uz_herds", 0), show("uz_more", 0), show("uz_feasthouse", 0) }),
			["JOB 42:13"] = cut(with(
				one(U, "JobAged", "job", { -30, 17 }, { face = { -28, 21 } }),
				one(U, "JobDaughter1", "jemima", { -32, 17.4 }, { face = { -30, 21 } }),
				one(U, "JobDaughter2", "kezia", { -28, 17.2 }, { face = { -30, 21 } }),
				one(U, "JobDaughter3", "keren", { -26.4, 17.8 }, { face = { -30, 21 } }),
				one(U, "JobSon1", "son1", { -33, 21 }, { face = { -30, 18 } }),
				one(U, "JobSon2", "son2", { -26, 21 }, { face = { -30, 18 } })
			), "uzfeast", true, "evening", "camp", { show("uz_cloth", 0) }),
		},
		beats = {
			[5] = steps(
				cut(with(
					one(U, "JobAged", "job", { -30, 17 }, { face = { -28, 21 }, says = says("He still asks after your mother's knee. She has been gone for twenty years. He remembers that too.") }),
					one(U, "JobWife", "wife", { -31.4, 16.8 }, { face = { -28, 21 } }),
					one(U, "JobDaughter1", "jemima", { -33.6, 17.6 }, { face = { -30, 21 } }),
					one(U, "JobDaughter2", "kezia", { -28, 17.2 }, { face = { -30, 21 } }),
					one(U, "JobDaughter3", "keren", { -26.4, 17.8 }, { face = { -30, 21 } }),
					one(U, "JobSon1", "son1", { -33, 21 }, { face = { -30, 18 } }),
					one(U, "JobSon2", "son2", { -27, 21.4 }, { face = { -30, 18 } }),
					one(U, "HebBoy", "grandson", { -25, 19 }, { face = { -30, 18 } }),
					one(U, "HebGirl", "granddaughter", { -24.4, 20.4 }, { face = { -30, 18 } }),
					HERDS,
					flock(U, "sheep", "more", { 2, 50 }, 10),
					one(U, "oxplough", "team", { 31, 0 }, { face = { 48, 0 } })
				), "uzfield", true, "evening", "flock", { show("uz_cloth", 0) }),
				message("Years later", "Your own hair has gone grey. The field is the same field."),
				goal("The same field", { "again" }, { part("Yoke the young oxen", "do:uzagain") }),
				cue("follow", { id = "team" }),
				goal("One more row", nil, { walkTo("To the far end, and leave them on the grass there", "uzlast", U, { 47, 3 }, 3) }),
				cue("settle", { at = { 46, 5 }, room = 2 }),
				goal("They are calling you", { "feast" }, { part("Go to the feast, by the house to the south-west", "do:uzfeasting") }),
				pause(4)
			),
		},
	},
} :: { [string]: any }
