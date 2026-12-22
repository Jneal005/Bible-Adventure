--!strict
-- How episode 28 (JDG 4-5) is acted out. The player is an added young runner of
-- mount Ephraim who carries Deborah's word north (JDG 4:6 says only that she "sent
-- and called Barak"). The runner goes with them to Kedesh and Tabor, carries
-- water, and watches; they never fight. The flood of the Kishon (JDG 5:21) is
-- seen from the hill; no one is shown drowning or dying, and the deaths of 4:16
-- are only read. JDG 4:17-22 is watched from far outside Jael's tent, and 4:21 is
-- read on a dark screen: nothing inside the tent is shown. God is not drawn.

local Kit = require("../StageKit")
local Ephraim = require("../Ephraim")
local Tabor = require("../Tabor")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local RUNNER = "the young runner"
local E, T = "ephraim", "tabor"
local PALM, SEAT = Ephraim.PALM, Ephraim.SEAT
local CAMP, LOOK, KEDESH, TENT, ROWS = Tabor.CAMP, Tabor.LOOK, Tabor.KEDESH, Tabor.TENT, Tabor.ROWS
local NORTH = Ephraim.BYWAY[#Ephraim.BYWAY]

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function chariots(more: any): any
	local made = { id = "chariots", land = T, who = "chariot", seed = 9, count = 36, at = ROWS, face = { -20, 0 }, long = 1.6 }
	for key, value in more do
		made[key] = value
	end
	return made
end
-- Deborah under her palm, with Barak before her.
local AT_PALM = with(
	one(E, "Deborah", "deborah", SEAT, { face = { 6, 2 } }),
	one(E, "Barak", "barak", { 5.4, 0.6 }, { face = SEAT })
)
local ON_TABOR = with(
	one(T, "Deborah", "deborah", { CAMP[1] + 2, CAMP[2] + 1 }, { face = { 40, 10 } }),
	one(T, "BarakSpear", "barak", { CAMP[1] + 3.4, CAMP[2] - 0.6 }, { face = { CAMP[1] + 2, CAMP[2] + 1 } }),
	one(T, "NaphMan1", "man1", { CAMP[1] - 1, CAMP[2] + 3 }, { face = { 40, 10 } }),
	one(T, "ZebMan1", "man2", { CAMP[1] + 1, CAMP[2] - 3.4 }, { face = { 40, 10 }, says = says("I'm from Zebulun. My father said I was too young. I said Deborah is going, and she's older than him.") }),
	one(T, "ZebMan2", "man3", { CAMP[1] - 2.6, CAMP[2] - 1.6 }, { face = { 40, 10 } })
)

return {
	s1_palm = {
		place = "ephpalm",
		as = RUNNER,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		cast = with(
			one(E, "Deborah", "deborah", SEAT, { face = { 6, 2 } }),
			one(E, "Petitioner", "woman", { -3.4, 4.4 }, { face = SEAT }),
			one(E, "Traveller", "traveller", Ephraim.LOST, { face = { -40, 10 } }),
			one(E, "HebMan2", "waiting1", { 4.4, 3.6 }, { face = SEAT, says = says("Iron chariots. Nine hundred of them, my cousin says. Nobody goes down to the plain now.") }),
			one(E, "HebMan3", "waiting2", { 6, 1.6 }, { face = SEAT, says = says("We came the long way round, over the hills. Two days instead of one.") })
		),
		crowds = { crowd("waiting", E, { 2, 7 }, PALM, 14, 2) },
		when = {
			["JDG 4:3"] = { look(E, 40, -60, 1, 0, 3) },
			["JDG 4:4"] = { look(E, SEAT[1], SEAT[2], 1.4, 6, 2.5) },
		},
		beats = {
			[1] = steps(
				message("After Joshua", "Joshua is gone. Again and again, Israel turns away from the LORD; enemies come, the people cry out, and a judge is raised up to save them. Then it starts again (Judges 2:11-19, in your journal)."),
				pause(1)
			),
			[3] = steps(message("The palm of Deborah", "Terraced hills between Ramah and Beth-el, small villages, and one tall palm. People walk a long way to sit in its shade and be heard."), pause(2)),
			[5] = steps(
				goal("Under the palm", { "palm" }, {
					part("Fill a jar at the spring", "do:ephfill"),
					part("Bring water to the old woman who is waiting", "do:ephgive"),
					part("Show the lost traveller a safe path", "do:ephlost"),
				}),
				pause(1)
			),
		},
	},

	s2_kedesh = {
		place = "ephhome",
		as = RUNNER,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		light = "dawn",
		around = "wayside",
		done = { "palm" },
		cast = with( -- Deborah speaks only the Bible's words; the old man tells you the way
			one(E, "Deborah", "deborah", SEAT, { face = { -10, 14 } }),
			one(E, "HebElder", "old", { -9, 12.4 }, { face = { -10.6, 14.6 }, says = says("You are the runner? Then go north to Kedesh, and keep to the hills. Find Barak, son of Abinoam. She has sent for him.") })
		),
		when = {
			["JDG 4:6"] = { look(E, SEAT[1], SEAT[2], 1.4, 5, 2) },
			["JDG 4:8"] = { look(E, 5.4, 0.6, 1.5, 5, 2) },
			["JDG 4:9"] = { look(E, SEAT[1], SEAT[2], 1.4, 5, 2) },
			["JDG 4:11"] = { show("tabor_tent", 2), look(T, TENT[1], TENT[2], 1, 14, 3) },
			["JDG 4:13"] = { look(T, ROWS[1], ROWS[2], 0.6, 10, 3) },
		},
		before = {
			["JDG 4:6"] = cut(AT_PALM, "ephpalm", true, "day", "wayside"),
			["JDG 4:10"] = cut(with(
				one(T, "Barak", "barak", { KEDESH[1] + 8, KEDESH[2] + 3 }, { face = { KEDESH[1] + 16, KEDESH[2] + 6 } }),
				one(T, "Deborah", "deborah", { KEDESH[1] + 9.2, KEDESH[2] + 4.6 }, { face = { KEDESH[1] + 16, KEDESH[2] + 6 } })
			), "tabkedesh", true, "day", "camp", { cue("crowd", crowd("tribes", T, { KEDESH[1] + 18, KEDESH[2] + 8 }, KEDESH, 90, 5)) }),
			["JDG 4:12"] = steps(cue("crowd", chariots({})), pause(0.5)),
		},
		beats = {
			[1] = steps(
				goal("Sent north", { "message" }, {
					part("Take the bread and water skin", "do:ephpack"),
					walkTo("Take the byway north, through the hills", "ephnorthgo", E, NORTH, 5),
				}),
				cut(with(one(T, "Barak", "barak", { KEDESH[1] + 8, KEDESH[2] + 3 }, { face = { KEDESH[1] + 14, KEDESH[2] + 5 } })), "tabkedesh", true, "evening", "wayside"),
				message("Kedesh in Naphtali", "Three days on goat paths. You keep off the open plain the whole way. At last, a small walled town in the north, and a man at its gate who is Barak."),
				goal("The message", nil, { walkTo("Go to Barak", "tabbarak", T, { KEDESH[1] + 9.6, KEDESH[2] + 3.6 }, 3) }),
				pause(1)
			),
			[5] = steps(message("How he was called", "The Bible says Deborah sent and called Barak. It does not say who went. Your journey is the game's own."), pause(2)),
		},
	},

	s3_tabor = {
		place = "tabcamp",
		as = RUNNER,
		wear = "own",
		land = T,
		dark = true,
		rise = true,
		light = "cool",
		around = "camp",
		show = { "tabor_tent" },
		done = { "palm", "message" },
		cast = ON_TABOR,
		crowds = {
			crowd("tribes", T, { CAMP[1] - 6, CAMP[2] + 6 }, { 40, 10 }, 100, 5),
			chariots({}),
		},
		when = {
			["JDG 4:14"] = { look(T, CAMP[1] + 2, CAMP[2] + 1, 1.4, 5, 2) },
			["JDG 4:15"] = {
				cue("crowd", { id = "tribes", path = { { CAMP[1], CAMP[2] }, { 0, 6 }, { 30, 10 } }, pace = 2 }),
				go("barak", { { -10, 4 }, { 20, 8 } }, 2),
				look(T, ROWS[1], ROWS[2], 0.8, 10, 3),
			},
			["JDG 4:16"] = { look(T, 60, 10, 0.6, 20, 3) },
		},
		beats = {
			[1] = steps(message("Mount Tabor", "A round, steep hill, covered in oaks, standing alone over a wide flat valley. Far below, the Kishon winds through the plain, and the chariots glint in rows."), pause(2)),
			[2] = steps(
				goal("Before the battle", { "water", "watch" }, {
					part("Fill the water skins at the spring", "do:tabfill"),
					part("Hand the skins round the men", "do:tabgive"),
					part("Look down at the plain", "do:tabcount"),
				}),
				pause(1)
			),
			[5] = steps(
				cue("light", { light = "storm", fade = 6 }),
				cue("around", { around = "storming" }),
				cue("weather", { weather = "heavy" }),
				cue("hear", { sound = "thunder" }),
				look(T, ROWS[1], ROWS[2], 0.6, 14, 3),
				message("The storm", "Clouds come down over the plain. The rain falls so hard you cannot see the far hills. The river rises, the wheels sink into the mud, and the chariots cannot move."),
				pause(3),
				cue("crowd", { id = "chariots", act = "gone" }),
				show("tabor_flood", 4),
				show("tabor_stuck", 3),
				pause(3),
				cue("weather", {}),
				cue("light", { light = "cool", fade = 6 }),
				look(T, ROWS[1], ROWS[2], 0.6, 10, 3),
				message("Afterward", "The water goes down. Chariots lie on their sides in the mud with no one in them. You never left the hill, and you never held a weapon."),
				pause(3)
			),
		},
	},

	s4_jael = {
		place = "tabtent",
		hold = true,
		land = T,
		dark = true,
		rise = true,
		light = "evening",
		around = "far",
		show = { "tabor_tent", "tabor_stuck" },
		cast = with(
			one(T, "Jael", "jael", { TENT[1] - 4, TENT[2] + 1 }, { face = { 34, -40 } }),
			one(T, "Sisera", "sisera", { 20, -20 }, { path = { { 20, -20 }, { TENT[1] - 6, TENT[2] + 3 } }, pace = 1.4 })
		),
		when = {
			["JDG 4:17"] = { look(T, TENT[1] - 4, TENT[2] + 1, 1, 12, 3) },
			["JDG 4:20"] = { go("sisera", { { TENT[1], TENT[2] } }, 1, { gone = true }) },
			["JDG 4:22"] = { look(T, TENT[1] - 4, TENT[2] + 1, 1, 12, 3) },
			["JDG 4:23"] = { look(T, ROWS[1], ROWS[2], 0.6, 20, 3) },
		},
		before = {
			["JDG 4:21"] = steps(cue("sleep", { seconds = 1.4 })),
			["JDG 4:22"] = steps(
				cue("people", { add = true, cast = { one(T, "Barak", "barak", { 30, -34 }, { path = { { 30, -34 }, { TENT[1] - 8, TENT[2] + 4 } }, pace = 1.4 }) } }),
				cue("wake", { seconds = 2 })
			),
		},
		beats = {
			[3] = steps(message("Not shown", "What happened inside the tent is told only in the Bible's words. You stay far off."), pause(2)),
		},
	},

	s5_song = {
		place = "ephpalm",
		as = RUNNER,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		light = "day",
		around = "song",
		done = { "palm", "message", "water", "watch" },
		cast = with(
			one(E, "DeborahSong", "deborah", { PALM[1] + 2, PALM[2] + 3 }, { face = { 8, 8 } }),
			one(E, "BarakSpear", "barak", { PALM[1] + 4, PALM[2] + 2 }, { face = { 8, 8 } }),
			one(E, "Timbrel1", "drum1", { 9, 9 }, { face = PALM }),
			one(E, "Timbrel2", "drum2", { 11, 7 }, { face = PALM }),
			one(E, "Petitioner", "woman", { 6, 11 }, { face = PALM })
		),
		crowds = { crowd("village", E, { 8, 12 }, PALM, 50, 8, { act = "sing" }) },
		before = {
			["JDG 5:14"] = steps(
				message("Who came, and who stayed", "The song names the tribes. Ephraim, Benjamin, Machir, Zebulun, Issachar and Naphtali came. Reuben, Gilead, Dan and Asher stayed home."),
				pause(2)
			),
		},
		beats = {
			[9] = steps(
				goal("The song at the wells", { "song" }, { part("Keep the beat on the hand drum", "do:ephdrum") }),
				message("Home", "The road below the village is busy again. People walk it in the daytime, in the open, as if it had always been safe."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
