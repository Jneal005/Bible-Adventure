--!strict
-- How episode 30 (JDG 13-16, leaving out 16:1-3) is acted out. The player is an
-- added young Danite of Zorah, a cousin in Manoah's clan who grows up beside
-- Samson and sees his life from the edge. The angel of the LORD is only a shape
-- with no face, far off, and God is not drawn. The lion (14:5-6) is heard, not
-- seen. No one is shown struck or killed: Ashkelon (14:19), 15:8, Lehi (15:15)
-- and the house of Dagon (16:30) are only read, the last over a far cloud of dust.
-- Samson's blinding (16:21) is only read; after it he wears a cloth over his eyes.
-- The player is never at the temple, and walks home with his brethren (16:31).

local Kit = require("../StageKit")
local Sorek = require("../Sorek")
local Lehi = require("../Lehi")

local says, one, with, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local COUSIN = "a young cousin from Zorah"
local S, L = "sorek", "lehi"
local FIELD, ZORAH, TIMNATH, VINES, GRAIN, DELILAH, ROAD = Sorek.FIELD, Sorek.ZORAH, Sorek.TIMNATH, Sorek.VINES, Sorek.GRAIN, Sorek.DELILAH, Sorek.ROAD
local ETAM, LEHI, SPRING, DAGON, MILL = Lehi.ETAM, Lehi.LEHI, Lehi.SPRING, Lehi.DAGON, Lehi.MILL
local ROCK = { FIELD[1] - 4, FIELD[2] - 3 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local GOATS = { "goat", "goatspeck", "goat", "goat", "goatspeck" }
local function goats(): { any }
	local list = {}
	for i, who in GOATS do
		list[i] = one(S, who, "goat" .. i, { FIELD[1] + 4 + i * 1.3, FIELD[2] + 5 + (i % 2) * 1.4 }, { graze = true })
	end
	return list
end
-- Manoah and his wife by the rock, once the flame has gone up (JDG 13:20).
local AFTER_FLAME = with(
	goats(),
	one(S, "Manoah", "manoah", { ROCK[1] + 2.4, ROCK[2] + 1.6 }, { face = ROCK }),
	one(S, "ManoahsWife", "wife", { ROCK[1] + 3.4, ROCK[2] }, { face = ROCK })
)
-- Patrols in the valley of Lehi (15:9), walking their rounds.
local function patrols(): { any }
	local list = {}
	for i, round in { { { 0, 24 }, { 10, 40 }, { 0, 24 } }, { { 22, 22 }, { 30, 44 }, { 22, 22 } }, { { 44, 18 }, { 50, 36 }, { 44, 18 } } } do
		list[i] = one(L, if i % 2 == 0 then "PhilMan2" else "PhilMan1", "patrol" .. i, round[1], { path = round, pace = 0.9, loop = true })
	end
	return list
end

return {
	s1_birth = {
		place = "sorfield",
		as = COUSIN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "flock",
		cast = with(
			goats(),
			one(S, "ManoahsWife", "wife", { FIELD[1] - 2, FIELD[2] + 1 }, { face = { FIELD[1] - 8, FIELD[2] - 4 } })
		),
		when = {
			["JDG 13:3"] = { cue("people", { add = true, cast = { one(S, "OakStranger", "stranger", { FIELD[1] - 8, FIELD[2] - 4 }, { face = FIELD }) } }), look(S, FIELD[1] - 4, FIELD[2] - 2, 1.2, 14, 3) },
			["JDG 13:6"] = { go("wife", { { ZORAH[1] - 4, ZORAH[2] + 4 } }, 1.4), cue("people", { add = true, cast = { one(S, "Manoah", "manoah", { ZORAH[1] - 6, ZORAH[2] + 6 }, { face = { ZORAH[1] - 4, ZORAH[2] + 4 } }) } }) },
			["JDG 13:11"] = { look(S, FIELD[1] - 6, FIELD[2] - 3, 1.2, 14, 3) },
			["JDG 13:19"] = { show("sorek_rock", 1), look(S, ROCK[1], ROCK[2], 0.8, 12, 2) },
			["JDG 13:20"] = { show("sorek_flame", 1), cue("people", { cast = AFTER_FLAME, afresh = true }), cue("bow", { id = "manoah", times = 1 }), cue("bow", { id = "wife", times = 1 }) },
			["JDG 13:21"] = { hide("sorek_flame", 3) },
		},
		before = {
			["JDG 13:9"] = steps(
				cue("people", { cast = with(goats(),
					one(S, "ManoahsWife", "wife", { FIELD[1] - 2, FIELD[2] + 1 }, { face = { FIELD[1] - 8, FIELD[2] - 4 } }),
					one(S, "OakStranger", "stranger", { FIELD[1] - 8, FIELD[2] - 4 }, { face = FIELD })
				), afresh = true }),
				cue("people", { add = true, cast = { one(S, "Manoah", "manoah", { ZORAH[1] - 4, ZORAH[2] + 6 }, { path = { { FIELD[1] - 6, FIELD[2] - 1 } }, pace = 1.6, face = { FIELD[1] - 8, FIELD[2] - 4 } }) } })
			),
			["JDG 13:24"] = cut(with(
				one(S, "ManoahsWifeBaby", "wife", { ZORAH[1] - 4, ZORAH[2] + 4 }, { face = { ZORAH[1] - 8, ZORAH[2] + 6 } }),
				one(S, "Manoah", "manoah", { ZORAH[1] - 5.6, ZORAH[2] + 3 }, { face = { ZORAH[1] - 4, ZORAH[2] + 4 } })
			), "sorzorah", true, "day", "city", { hide("sorek_rock", 0) }),
		},
		beats = {
			[2] = steps(message("Zorah", "A hill village of the tribe of Dan, above the valley of Sorek. From the top terrace you can see west to the Philistine towns."), pause(2)),
			[6] = steps(
				message("From the edge of the field", "You are minding your uncle's goats at the edge of the field, close enough to see, too far to hear much."),
				goal("The goats", { "goats" }, { part("Keep the goats out of the field", "do:sorgoats") }),
				pause(1)
			),
			[12] = steps(
				cut(with(one(S, "SamsonBoy", "samson", { 26, 4 }, { path = { { 26, 4 }, { 38, 2 }, { ZORAH[1] - 2, ZORAH[2] - 2 } }, pace = 3.2 })), "sorterraces", true, "day", "city"),
				message("Years go by", "You grow up together. No razor ever touches his hair; the whole family knows why."),
				goal("A race", { "race" }, { part("Race him to the top terrace", "do:sorrace") }),
				pause(1)
			),
		},
	},

	s2_riddle = {
		place = "sortimnath",
		as = COUSIN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "goats", "race" },
		cast = with(
			one(S, "Samson", "samson", { TIMNATH[1] + 10, TIMNATH[2] + 2 }, { face = TIMNATH }),
			one(S, "TimnathWoman", "woman", { TIMNATH[1] + 7, TIMNATH[2] - 1 }, { face = { TIMNATH[1] + 10, TIMNATH[2] + 2 } })
		),
		when = {
			["JDG 14:5"] = { look(S, VINES[1], VINES[2], 1, 10, 3) },
			["JDG 14:6"] = { cue("hear", { sound = "groan" }), cue("shake", { fade = 1, size = 0.3 }) },
			["JDG 14:8"] = { look(S, VINES[1], VINES[2], 1, 8, 2) },
			["JDG 14:18"] = { cue("crowd", { id = "companions", act = "shout" }) },
		},
		before = {
			["JDG 14:5"] = cut(with(
				one(S, "Manoah", "manoah", { VINES[1] + 10, VINES[2] - 6 }, { face = TIMNATH }),
				one(S, "ManoahsWife", "wife", { VINES[1] + 11, VINES[2] - 4.6 }, { face = TIMNATH }),
				one(S, "Samson", "samson", { VINES[1] + 4, VINES[2] }, { path = { { VINES[1] + 4, VINES[2] }, { VINES[1] - 2, VINES[2] + 2 } }, pace = 1.2 })
			), "sorvines", true, "day", "wayside"),
			["JDG 14:7"] = steps(cue("people", { cast = with(
				one(S, "Samson", "samson", { VINES[1] + 2, VINES[2] - 2 }, { path = { { TIMNATH[1] + 10, TIMNATH[2] + 2 } }, pace = 1.4 }),
				one(S, "Manoah", "manoah", { VINES[1] + 10, VINES[2] - 6 }, { face = TIMNATH }),
				one(S, "ManoahsWife", "wife", { VINES[1] + 11, VINES[2] - 4.6 }, { face = TIMNATH })
			), afresh = true })),
			["JDG 14:10"] = cut(with(
				one(S, "Samson", "samson", { TIMNATH[1] + 8, TIMNATH[2] + 4 }, { face = { TIMNATH[1] + 12, TIMNATH[2] + 6 } }),
				one(S, "Manoah", "manoah", { TIMNATH[1] + 6, TIMNATH[2] + 6 }, { face = { TIMNATH[1] + 8, TIMNATH[2] + 4 } })
			), "sortimnath", true, "evening", "city", { cue("crowd", crowd("companions", S, { TIMNATH[1] + 13, TIMNATH[2] + 6 }, { TIMNATH[1] + 8, TIMNATH[2] + 4 }, 30, 4)) }),
		},
		beats = {
			[3] = steps(message("Heard, not seen", "A roar from among the vines. Leaves shaking, a struggle you cannot see. Then Samson walks out alone, and says nothing about it."), pause(2)),
			[6] = steps(
				goal("The riddle", { "riddle" }, { part("Try to work out the riddle", "do:sorriddle") }),
				message("Seven days", "Nobody at the feast can answer it. You can't either. The answer comes only when the people of Timnath give it."),
				pause(1)
			),
			[9] = steps(message("Only read", "What happened at Ashkelon is told only in the Bible's words."), pause(2)),
		},
	},

	s3_lehi = {
		place = "sorzorah",
		as = COUSIN,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "goats", "race", "riddle" },
		cast = with(one(S, "Samson", "samson", { TIMNATH[1] + 10, TIMNATH[2] + 2 }, { face = TIMNATH })),
		when = {
			["JDG 15:1"] = { look(S, TIMNATH[1] + 10, TIMNATH[2] + 2, 1.4, 12, 3) },
			["JDG 15:5"] = { show("sorek_fire", 2), look(S, GRAIN[1], GRAIN[2], 0.6, 20, 3) },
			["JDG 15:11"] = { look(L, ETAM[1] - 3, ETAM[2] + 2, 1.6, 10, 3) },
		},
		before = {
			["JDG 15:4"] = cut({}, "sorhills", false, "night", "hush"),
			["JDG 15:6"] = steps(hide("sorek_fire", 3), show("sorek_burnt", 3), cue("light", { light = "dawn", fade = 4 })),
			["JDG 15:9"] = cut(with(
				one(L, "JudahMan", "judah1", { ETAM[1] - 6, ETAM[2] + 6 }, { face = ETAM }),
				one(L, "HebMan2", "judah2", { ETAM[1] - 7.4, ETAM[2] + 4.6 }, { face = ETAM }),
				one(L, "HebMan3", "judah3", { ETAM[1] - 5, ETAM[2] + 7.6 }, { face = ETAM })
			), "lehrock", false, "day", "wayside", { cue("crowd", crowd("philistines", L, { 0, 6 }, ETAM, 70, 7)) }),
			["JDG 15:14"] = cut(with(
				one(L, "Samson", "samson", { LEHI[1], LEHI[2] }, { face = { 0, 6 } }),
				one(L, "JudahMan", "judah1", { LEHI[1] + 4, LEHI[2] - 1 }, { face = LEHI })
			), "lehridge", true, "day", "wayside", { cue("crowd", crowd("philistines", L, { 2, 6 }, LEHI, 70, 7, { act = "shout" })) }),
		},
		beats = {
			[3] = steps(message("Fire in the night", "From the hills you see lines of fire racing across the Philistines' fields, and smoke going up red against the dark."), pause(3)),
			[5] = steps(message("Only read", "What was done to the woman and her father, and the slaughter after it, are told only in the Bible's words."), pause(2)),
			[7] = steps(
				cut(patrols(), "lehwest", true, "day", "wayside", { cue("crowd", crowd("philistines", L, { 0, 6 }, ETAM, 70, 7)) }),
				message("Spread in Lehi", "Philistine soldiers everywhere in the valley. Zorah needs to know. Keep low, keep to the scrub, and keep away from the men on their rounds."),
				goal("Through the valley", nil, { walkTo("Get through the valley without being seen", "lehthrough", L, Lehi.WAY[#Lehi.WAY], 5) }),
				pause(1)
			),
			[10] = steps(
				look(L, LEHI[1], LEHI[2], 1, 16, 3),
				message("From the ridge", "The new cords fall off his arms. The Philistines scatter in a cloud of dust. You see no more than that from here; the rest is only read."),
				cue("crowd", { id = "philistines", path = { { 2, 6 }, { -40, -10 }, { -80, -20 } }, pace = 3.4 }),
				pause(3)
			),
			[12] = steps(
				show("lehi_spring", 2),
				goal("Water", { "spring" }, {
					part("Take a water skin", "do:lehskin"),
					part("Bring it down to him", "do:lehgive"),
				}),
				pause(1)
			),
		},
	},

	s4_delilah = {
		place = "sorvalley",
		hold = true,
		land = S,
		dark = true,
		rise = true,
		light = "evening",
		around = "wayside",
		done = { "goats", "race", "riddle", "spring" },
		show = { "sorek_burnt" },
		cast = with(
			one(S, "Delilah", "delilah", { DELILAH[1] + 3.6, DELILAH[2] + 1 }, { face = { DELILAH[1] + 8, DELILAH[2] } }),
			one(S, "PhilLord1", "lord1", { 40, ROAD }, { path = { { 40, ROAD }, { DELILAH[1] + 7, ROAD + 2 } }, pace = 1.2 }),
			one(S, "PhilLord2", "lord2", { 42, ROAD - 1.4 }, { path = { { 42, ROAD - 1.4 }, { DELILAH[1] + 8, ROAD + 0.8 } }, pace = 1.2 })
		),
		when = {
			["JDG 16:5"] = { look(S, DELILAH[1] + 7, ROAD + 2, 1.4, 10, 3) },
			["JDG 16:18"] = { show("sorek_silver", 1), look(S, DELILAH[1] + 4, DELILAH[2], 1, 12, 3) },
		},
		before = {
			["JDG 16:6"] = steps(cue("people", { cast = { one(S, "Delilah", "delilah", { DELILAH[1] + 3.6, DELILAH[2] + 1 }, { face = { DELILAH[1] + 8, DELILAH[2] } }) }, afresh = true }), look(S, DELILAH[1], DELILAH[2], 1.4, 14, 3)),
			["JDG 16:21"] = steps(cue("sleep", { seconds = 1.4 })),
			["JDG 16:22"] = steps(
				cue("people", { cast = { one(L, "SamsonMill", "samson", { MILL[1] + 2.6, MILL[2] }, { path = { { MILL[1] + 2.6, MILL[2] }, { MILL[1], MILL[2] + 2.6 }, { MILL[1] - 2.6, MILL[2] }, { MILL[1], MILL[2] - 2.6 }, { MILL[1] + 2.6, MILL[2] } }, pace = 0.5, loop = true }) }, afresh = true }),
				{ kind = "travel", place = "lehmill" } :: any,
				cue("light", { light = "dim", fade = 0.5 }),
				cue("around", { around = "inside" }),
				cue("wake", { seconds = 2 })
			),
		},
		beats = {
			[2] = steps(message("The valley of Sorek", "Watched from the road. You are not at the house. You only see who goes up to it: lords of the Philistines, more than once, carrying something heavy."), pause(2)),
			[9] = steps(message("Only read", "What they did to him is told only in the Bible's words. At the mill in Gaza he wears a cloth over his eyes, and turns the stone round and round."), pause(3)),
		},
	},

	s5_dagon = {
		place = "lehgaza",
		hold = true,
		land = L,
		dark = true,
		rise = true,
		light = "day",
		around = "far",
		show = { "lehi_temple", "lehi_spring" },
		done = { "goats", "race", "riddle", "spring" },
		crowds = { crowd("feast", L, { DAGON[1] + 12, DAGON[2] + 8 }, DAGON, 100, 8, { act = "shout" }) },
		when = {
			["JDG 16:23"] = { look(L, DAGON[1], DAGON[2], 2, 24, 3) },
			["JDG 16:27"] = { look(L, DAGON[1], DAGON[2], 4, 28, 3) },
		},
		before = {
			["JDG 16:30"] = steps(
				look(L, DAGON[1], DAGON[2], 3, 34, 2),
				cue("hear", { sound = "quake" }),
				cue("shake", { fade = 2, size = 0.6 }),
				hide("lehi_temple", 1),
				show("lehi_fallen", 1),
				show("lehi_dust", 1),
				cue("crowd", { id = "feast", act = "gone" })
			),
			["JDG 16:31"] = cut(with(
				one(L, "HebMan1", "brother1", { 70, 36 }, { path = { { 70, 36 }, { 82, 46 } }, pace = 0.8 }),
				one(L, "HebMan2", "brother2", { 68.6, 34 }, { path = { { 68.6, 34 }, { 80.6, 44 } }, pace = 0.8 }),
				one(L, "HebMan3", "brother3", { 71.4, 33.6 }, { path = { { 71.4, 33.6 }, { 83.4, 43.6 } }, pace = 0.8 })
			), "lehhome", true, "sunset", "wayside", { hide("lehi_dust", 0) }),
		},
		beats = {
			[5] = steps(message("From far off", "You are not there. Far off on the coast, a great house with people crowded on its roof; then dust going up. No one is shown. The Bible's words tell what happened."), pause(3)),
			[7] = steps(
				goal("Home to Zorah", nil, { walkTo("Walk home with his brethren", "lehhomeward", L, { 80, 44 }, 5) }),
				message("Evening", "The hills between Zorah and Eshtaol are gold in the last light. Nobody says much."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
