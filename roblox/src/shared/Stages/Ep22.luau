--!strict
-- How episode 22 (EXO 32-36; 39-40; LEV 16) is acted out. The player is the same
-- added young Israelite, now an apprentice in the workshop of Bezaleel and Aholiab.
-- The player never gives gold for the calf or bows to it. EXO 32:26-28 is only read;
-- no killing is shown, of people or of animals. Nothing inside the tabernacle is
-- shown, and God is shown only as cloud, light and fire.

local Kit = require("../StageKit")
local Dwelling = require("../Dwelling")
local Sinai = require("../Sinai")

local says, one, with, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut, change = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut, Kit.change
local YOUNG = "the young Israelite"
local S, D = "sinai", "dwelling"
local PEAK = look(S, Sinai.MOUNT[1], Sinai.MOUNT[2], 22, 10, 3)
local FAR_PEAK = look(D, Dwelling.MOUNT[1], Dwelling.MOUNT[2], 22, 10, 3)
local CALF = Sinai.CALF
local MID = Dwelling.MID
local DONE = { "rearing", "covering", "courting" }
local PUT_AWAY = { kind = "wear", wear = "own", tool = "none" }

local function kin(land: string, at: { { number } }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebMan1", "kin1", at[1], { face = face, says = words }),
		one(land, "HebWoman1", "kin2", at[2], { face = face }),
		one(land, "HebGirl", "kin3", at[3], { face = face })
	)
end
local function people(land: string, at: { number }, face: { number }, count: number, more: any?): any
	local made = { id = "israel", land = land, at = at, face = face, count = count, herds = 0, loose = 1.3, long = 1.8, seed = 12 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

-- The calf --------------------------------------------------------------------------
local EDGE = with(
	kin(S, { { -15.4, 16.6 }, { -13.6, 15.8 }, { -16.2, 18 } }, { 30, 4 }, says("We gave our word. All of us. I can still hear it.", "Your mother's earrings are in that fire. I did not stop her. I should have.")),
	one(S, "Aaron", "aaron", { 26.4, 6 }, { face = { 20, 8 } }),
	one(S, "HebMan2", "near1", { 22.6, 9 }, { face = { 26, 6 }, says = says("Forty days! He is not coming back.") }),
	one(S, "HebMan4", "near2", { 23, 6 }, { face = { 26, 6 } }),
	one(S, "HebWoman2", "near3", { 24, 10.6 }, { face = { 26, 6 } }),
	one(S, "HebOld", "oldman", { 7, 14 }, { face = { 0, -40 }, says = says("The cloud is still up there. Why is nobody looking at the cloud?") })
)
local DOWN = with(
	one(S, "MosesTables", "moses", { 2, -46 }, { path = { { 2, -46 }, { 6, -30 }, { 7.4, -20.6 } }, pace = 1.5 }),
	one(S, "Joshua", "joshua", { 4, -46 }, { path = { { 4, -46 }, { 8, -30 }, { 10, -21 } }, pace = 1.5 }),
	one(S, "Aaron", "aaron", { 25, 8 }, { face = { 14, -4 } }),
	kin(S, { { 1, -10.6 }, { 0.2, -9 }, { 1.8, -8.8 } }, { 8, -40 }, says("It is him. It is Moses."))
)
local GATE = with(
	one(S, "MosesOld", "moses", { -32, 2.4 }, { face = { -25, 12 } }),
	kin(S, { { -28, 14 }, { -29.4, 15 }, { -27.6, 16 } }, { -32, 2 })
)
local MORROW = with(
	one(S, "MosesOld", "moses", { 2, 12 }, { face = { -6, 24 } }),
	one(S, "Aaron", "aaron", { 8, 15 }, { face = { 2, 12 } }),
	one(S, "Joshua", "joshua", { 5, 11 }, { face = { -6, 24 } }),
	kin(S, { { -9, 23.4 }, { -10, 25 }, { -8.6, 25.6 } }, { 2, 12 }, says("He is going back up. After all that, he is going back up for us."))
)

-- The tabernacle outside the camp ----------------------------------------------------------
local AT_DOOR = with(
	kin(D, { { 27.2, 41.4 }, { 26, 42.6 }, { 33.2, 42.2 } }, { 34, 74 }, says("Stand up. He is going out.", "As a man speaketh unto his friend: that is how they tell it.")),
	one(D, "MosesOld", "moses", { 38, 44 }, { face = { 34, 60 } }),
	one(D, "Joshua", "joshua", { 39.6, 45 }, { face = { 34, 60 } }),
	one(D, "HebOld", "oldman", { 41, 36.6 }, { face = { 34, 74 } }),
	one(D, "HebMan2", "near1", { 46, 49.4 }, { face = { 34, 74 } }),
	one(D, "HebWoman2", "near2", { 20, 49.4 }, { face = { 34, 74 } })
)
local CLIMB = with(
	one(D, "MosesTables", "moses", { 3, -42 }, { face = { 0, -80 } }),
	kin(D, { { -3.4, -35 }, { -4.4, -33.6 }, { 3.2, -34 } }, { 0, -80 }, says("Two new stones. So it is not finished. It is not finished."))
)
local SHINING = with(
	one(D, "MosesShines", "moses", { 0, -62 }, { path = { { 0, -62 }, { 0.4, -42.6 } }, pace = 1.5 }),
	one(D, "Aaron", "aaron", { 3, -37.6 }, { face = { 0, -60 } }),
	one(D, "Hur", "elder1", { 5, -36.6 }, { face = { 0, -60 } }),
	kin(D, { { -3.4, -37 }, { -4.6, -35.8 }, { -3, -34.6 } }, { 0, -60 }, says("His face. Look at his face. No, do not look."))
)

-- The offering and the workshop ----------------------------------------------------------------
local TOLD = with(
	one(D, "MosesVail", "moses", { 9, 26.6 }, { face = { 14, 34 } }),
	one(D, "Aaron", "aaron", { 7, 27.4 }, { face = { 14, 34 } }),
	kin(D, { { 10.6, 36 }, { 9.2, 37 }, { 11.8, 37.2 } }, { 9, 27 }, says("Nobody is being made to. That is what I like about it.", "Choose something you would miss.")),
	one(D, "HebMan2", "giver1", { 8, 33 }, { face = { 9, 27 } }),
	one(D, "HebWoman2", "giver2", { 10, 34.6 }, { face = { 9, 27 } }),
	one(D, "HebMan4", "giver3", { 6, 34 }, { face = { 9, 27 } })
)
local SHOP = with(
	one(D, "Bezaleel", "bezaleel", { -6.6, 36.4 }, { face = { -8, 38 } }),
	one(D, "Aholiab", "aholiab", { -10.8, 31.8 }, { face = { -8, 31.6 } }),
	one(D, "HebMan3", "maker1", { -14.4, 32.6 }, { face = { -16, 31.6 }, says = says("Count the bands. Then count them again.") }),
	one(D, "HebWoman1", "maker2", { -6, 32.8 }, { face = { -8, 31.6 }, says = says("Blue, and purple, and scarlet. My hands are all three.") }),
	one(D, "HebMan2", "maker3", { 5.4, 32.6 }, { face = { 3, 31.6 } })
)
local RAISING = with(
	one(D, "MosesVail", "moses", { -1.6, 1 }, { face = { -10, 0 } }),
	one(D, "Bezaleel", "bezaleel", { -2, 7 }, { face = { -11, 2 } }),
	one(D, "Aholiab", "aholiab", { -6, 7.6 }, { face = { -11, 2 } }),
	one(D, "HebMan2", "hand1", { -14.6, 4.4 }, { face = { -14, 2 } }),
	one(D, "HebMan4", "hand2", { -8, 4.6 }, { face = { -8, 2 } }),
	one(D, "HebMan3", "hand3", { -16.6, -4.6 }, { face = { -16, -2 } }),
	one(D, "HebMan1", "kin1", { -5.4, 5.4 }, { face = { -11, 2 }, says = says("Take your end. Now, together!") })
)
local FILLED = with(
	one(D, "MosesVail", "moses", { 25, -1 }, { face = { 0, 0 } }),
	one(D, "Aaron", "aaron", { 26, -3 }, { face = { 0, 0 } }),
	one(D, "Bezaleel", "bezaleel", { 29, -4.6 }, { face = { 0, 0 } }),
	one(D, "Aholiab", "aholiab", { 30, -5.8 }, { face = { 0, 0 } }),
	kin(D, { { 29.4, 5.6 }, { 30.6, 6.6 }, { 28.8, 7 } }, { 0, 0 }, says("You made part of that. You carried it in your own arms."))
)
local DAY = with(
	one(D, "AaronHoly", "aaron", { 15, 1.6 }, { face = { 30, 2 } }),
	one(D, "goat", "goatone", { 17.4, -2.4 }, { face = { 30, 0 } }),
	one(D, "goat", "goattwo", { 17.6, -0.8 }, { face = { 30, 0 } }),
	one(D, "AaronsSon", "son1", { 13, -3.4 }, { face = { 30, 0 } }),
	one(D, "AaronsSon", "son2", { 13.4, 4.4 }, { face = { 30, 0 } }),
	kin(D, { { 29, 5.6 }, { 30.2, 6.6 }, { 28.4, 7 } }, { 10, 0 }, says("Quietly, now. Today of all days."))
)
local OUT_AGAIN = with(
	one(D, "AaronLinen", "aaron", { -3.4, 1 }, { path = { { -3.4, 1 }, { 4, 3 }, { 19.4, 0.8 } }, pace = 1.4 }),
	one(D, "goat", "goattwo", { 20.8, 0.8 }, { face = { 12, 0.8 } }),
	one(D, "HebMan3", "fitman", { 22, 2 }, { face = { 18, 0 } }), -- "a fit man" (LEV 16:21)
	one(D, "AaronsSon", "son1", { 13, -3.4 }, { face = { 20, 0 } }),
	one(D, "AaronsSon", "son2", { 13.4, 4.4 }, { face = { 20, 0 } }),
	kin(D, { { 29, 5.6 }, { 30.2, 6.6 }, { 28.4, 7 } }, { 20, 0 })
)

return {
	s1_calf = {
		place = "mntedge",
		as = YOUNG,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		show = { "sinai_tent", "sinai_cloud" },
		cast = EDGE,
		crowds = { people(S, { 35, 13 }, CALF, 60) },
		when = {
			["EXO 32:1"] = { PEAK },
			["EXO 32:2"] = { look(S, 26.4, 6, 1.4, 10, 2) },
			["EXO 32:3"] = { show("sinai_earrings", 2) },
			["EXO 32:4"] = { cue("hear", { sound = "hammer" }), pause(1), show("sinai_calf", 2), hide("sinai_earrings", 1), look(S, CALF[1] + 2, CALF[2], 3, 14, 3) },
			["EXO 32:6"] = { cue("hear", { sound = "timbrel" }), cue("crowd", { id = "israel", act = "dance" }) },
		},
		before = {
			["EXO 32:7"] = steps(
				cue("around", { around = "far" }),
				cue("light", { light = "evening", fade = 4 }),
				PEAK
			),
		},
		beats = {
			[2] = steps(
				goal("Away from the noise", nil, { walkTo("Go back to your father, at your own tent", "calfaway", S, { -13, 17.4 }, 3) }),
				message("The feast", "The music goes on and on behind you. From here it is only noise."),
				pause(6)
			),
			[4] = steps(pause(2)),
		},
	},

	s2_tables = {
		place = "mntbroken",
		as = YOUNG,
		wear = "own",
		land = S,
		dark = true,
		rise = true,
		plain = true,
		light = "evening",
		around = "city",
		show = { "sinai_tent", "sinai_cloud", "sinai_calf" },
		cast = DOWN,
		crowds = { people(S, { 35, 13 }, CALF, 60, { act = "dance" }) },
		when = {
			["EXO 32:15"] = { look(S, 6, -30, 1.4, 12, 2) },
			["EXO 32:19"] = {
				look(S, CALF[1], CALF[2], 3, 14, 2),
				pause(3),
				look(S, Sinai.BROKEN[1], Sinai.BROKEN[2], 0.8, 10, 1.5),
				change("moses", "MosesPlain"),
				show("sinai_broken", 0.2),
				cue("shake", { fade = 0.8, size = 0.4, sound = "tap" }),
				cue("crowd", { id = "israel", act = "stand" }),
				cue("around", { around = "hush" }),
			},
			["EXO 32:20"] = {
				go("moses", { { 16, -10 }, { 28, 0 } }, 3.4),
				look(S, CALF[1] + 2, CALF[2], 3, 14, 3),
				pause(5),
				show("sinai_calffire", 1.5),
				pause(4),
				hide("sinai_calf", 2),
				pause(2),
				hide("sinai_calffire", 2),
			},
			["EXO 32:21"] = { go("moses", { { 12, -8 } }, 4), go("aaron", { { 14.4, -7.4 } }, 4), look(S, 13, -8, 1.3, 10, 2) },
			["EXO 32:26"] = { cue("crowd", { id = "levi", land = S, path = { { -10, 22 }, { -27.6, 8.4 } }, pace = 3, count = 26, herds = 0, loose = 1.2, long = 1.4, seed = 4 }) },
			["EXO 32:27"] = { cue("crowd", { id = "levi", act = "gone" }), cue("light", { light = "night", fade = 6 }), look(S, -60, -90, 22, 0, 3) },
			["EXO 32:31"] = { go("moses", { { 0, -10 }, { 0, -40 }, { 0, -62 } }, 2.6, { gone = true }), look(S, 0, -30, 2, 10, 2) },
			["EXO 32:33"] = { PEAK },
		},
		before = {
			["EXO 32:25"] = cut(GATE, "mntgate", true, "sunset", "hush", {
				cue("crowd", { id = "israel", act = "gone" }),
				hide("sinai_broken"),
				show("sinai_gate"),
			}),
			["EXO 32:30"] = cut(MORROW, "mntcamp", true, "dawn", "hush", {
				hide("sinai_gate"),
				cue("crowd", people(S, { 14, 18 }, { 2, 12 }, 50)),
			}),
		},
		beats = {
			[2] = steps(
				goal("Beneath the mount", nil, { walkTo("Go and look at what is left of the two tables", "tablesbroken", S, { Sinai.BROKEN[1] - 1, Sinai.BROKEN[2] + 1.6 }, 2.6) }),
				message("The pieces", "There is writing on both sides (Exodus 32:15). You can find the edges, but nothing will make them one stone again."),
				pause(6)
			),
			[5] = steps(pause(3)),
		},
	},

	s3_presence = {
		place = "dwelhome",
		as = YOUNG,
		wear = "own",
		land = D,
		dark = true,
		rise = true,
		plain = true,
		around = "hush",
		cast = AT_DOOR,
		when = {
			["EXO 33:7"] = { show("dwelling_meeting", 2), look(D, 34, 73, 1.6, 8, 3) },
			["EXO 33:9"] = { cue("pillar", { land = D, at = { 34, 69 }, by = "cloud", fade = 4 }), look(D, 34, 69, 9, 8, 4) },
			["EXO 33:11"] = { look(D, 34, 73, 2, 8, 2) },
			["EXO 33:17"] = { look(D, 34, 73, 4, 8, 3) },
			["EXO 34:4"] = { go("moses", { { 0, -50 }, { 0, -66 } }, 1.6, { gone = true }), look(D, 0, -62, 4, 10, 3) },
			["EXO 34:5"] = { show("dwelling_cloud", 4), FAR_PEAK },
			["EXO 34:6"] = { show("dwelling_passing", 4), cue("light", { light = "bright", fade = 3 }) },
			["EXO 34:8"] = { hide("dwelling_passing", 5), cue("light", { light = "day", fade = 5 }) },
			["EXO 34:29"] = { look(D, 0, -48, 2, 10, 2) },
			["EXO 34:33"] = { change("moses", "MosesVail"), look(D, 0.4, -42.6, 1.4, 10, 1.5) },
		},
		before = {
			["EXO 33:7"] = steps(
				goal("No man did put on him his ornaments", { "stripping" }, { part("Take off your family's gold, and put it away in the tent", "do:dwelornament") })
			),
			["EXO 33:9"] = steps(
				goal("Every man at his tent door", nil, { walkTo("Stand at your own tent door, and look after Moses", "tentdoor", D, { 30, 41.4 }, 2.6) }),
				go("moses", { { 36, 52 }, { 34, 71.4 } }, 2.2, { gone = true }),
				go("joshua", { { 38, 53 }, { 35.4, 70.6 } }, 2.2),
				look(D, 36, 56, 1.4, 8, 2),
				pause(12)
			),
			["EXO 33:11"] = steps(
				cue("bow", { id = "kin1", times = 1, wait = 12 }),
				cue("bow", { id = "kin2", times = 1, wait = 12 }),
				cue("bow", { id = "kin3", times = 1, wait = 12 }),
				cue("bow", { id = "oldman", times = 1, wait = 12 }),
				cue("bow", { id = "near1", times = 1, wait = 12 }),
				cue("bow", { id = "near2", times = 1, wait = 12 }),
				goal("All the people rose up and worshipped", { "bowing" }, { part("Bow with everyone, at your tent door", "do:dwelbow") }),
				pause(2)
			),
			["EXO 33:12"] = steps(
				cue("light", { light = "evening", fade = 5 })
			),
			["EXO 34:4"] = cut(CLIMB, "dwelnorth", true, "dawn", "hush", {
				cue("pillar", {}),
				hide("dwelling_meeting"),
			}),
			["EXO 34:29"] = cut(SHINING, "dwelnorth", true, nil, "hush", {
				cue("crowd", people(D, { 12, -36 }, { 0, -60 }, 40)),
			}),
			["EXO 34:31"] = steps(
				cue("crowd", people(D, { 15, -31 }, { 0, -43 }, 40)),
				go("aaron", { { 5.4, -33.4 } }, 1.8),
				go("elder1", { { 7, -32.4 } }, 1.8),
				goal("They were afraid to come nigh him", nil, { walkTo("Step back with the others, toward the tents", "facestep", D, { -1, -30.4 }, 2.6) }),
				go("aaron", { { 2.6, -40 } }, 1.2),
				go("elder1", { { 4, -39 } }, 1.2)
			),
		},
		beats = {
			[3] = steps(
				message("Outside the camp", "It is a long way off, that tent. But everyone can see it, and anyone who looks for the LORD may walk out to it (Exodus 33:7)."),
				pause(6)
			),
			[6] = steps(pause(2)),
			[8] = steps(
				message("The vail", "When Moses turns round again, there is a cloth over his face. Now you can look at him."),
				pause(6)
			),
		},
	},

	s4_offering = {
		place = "dwelspeak",
		as = YOUNG,
		wear = "own",
		land = D,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		show = { "dwelling_workshop", "dwelling_gifts" },
		cast = TOLD,
		crowds = { people(D, { 2, 36 }, { 9, 27 }, 50) },
		when = {
			["EXO 35:5"] = { look(D, 9, 26.6, 1.4, 10, 2) },
			["EXO 35:20"] = { cue("crowd", { id = "israel", path = { { 2, 36 }, { -4, 42 }, { -10, 43 } }, pace = 1.6 }), go("moses", { { 4, 22 }, { 2, 20 } }, 1.2), go("aaron", { { 2, 23 }, { 0, 21 } }, 1.2) },
			["EXO 35:21"] = { show("dwelling_heap", 2), go("giver1", { { 14, 27 } }, 1.5), go("giver2", { { 16, 27.4 } }, 1.5), look(D, 16, 24, 0.8, 10, 3) },
			["EXO 35:27"] = { go("giver3", { { 12.4, 25.6 } }, 1.5) },
			["EXO 35:30"] = { look(D, 8, 28, 1.4, 10, 2) },
			["EXO 36:3"] = { show("dwelling_heapmost", 3), look(D, 16, 22, 1, 12, 3) },
			["EXO 36:6"] = { go("crier", { { 18, 31 }, { 26, 41 }, { 14, 40 }, { 2, 36 }, { 8, 30 } }, 2.2), cue("hear", { sound = "shout" }), look(D, 17, 31, 1.4, 12, 2) },
		},
		before = {
			["EXO 36:6"] = steps(
				cue("people", { add = true, cast = with(
					one(D, "CertainMan", "crier", { 12.6, 29.4 }, { face = { 9, 27 }, says = says("Enough! Keep your gifts at home! There is enough, and too much!") })
				) })
			),
			["EXO 35:30"] = steps(
				cue("people", { add = true, cast = with(
					one(D, "Bezaleel", "bezaleel", { 6.4, 28.4 }, { face = { 14, 34 } }),
					one(D, "Aholiab", "aholiab", { 5, 29.4 }, { face = { 14, 34 } }),
					one(D, "MosesVail", "moses", { 9, 26.6 }, { face = { 8, 29 } })
				) })
			),
		},
		beats = {
			[3] = steps(
				goal("A willing heart", { "willing" }, {
					part("Choose one thing to give, from the mat by your tent to the east, and lay it on the heap. It can be anything", "do:dwelgive"),
				}),
				hide("dwelling_gifts", 1),
				show("dwelling_heapmore", 2),
				goal("The work of the tabernacle", { "hauling" }, {
					part("Carry a beam from the heap to the carpenters", "do:dwelhaulwood"),
					part("Carry a bundle of cloth to the weavers", "do:dwelhaulcloth"),
					part("Carry red skins to the skin workers", "do:dwelhaulskin"),
				}),
				message("Yours", "You cannot tell any more which one was yours. Nobody could."),
				pause(5)
			),
			[6] = steps(
				message("Too much", "People turn round with their arms still full, and carry it all home again. Some of them are laughing."),
				pause(7)
			),
		},
	},

	s5_crafting = {
		place = "dwelshop",
		as = YOUNG,
		wear = "own",
		land = D,
		dark = true,
		rise = true,
		plain = true,
		around = "work",
		show = { "dwelling_workshop", "dwelling_holy", "dwelling_heapmore", "dwelling_mats" },
		cast = SHOP,
		when = {
			["EXO 39:32"] = { look(D, -8, 31.6, 1, 10, 3) },
			["EXO 39:33"] = { look(D, 0, 12, 1.2, 10, 3) },
			["EXO 39:43"] = { look(D, 0, 11.4, 1.6, 10, 2), change("moses", "MosesUp"), pause(5), change("moses", "MosesVail") },
		},
		before = {
			["EXO 39:43"] = steps(
				goal("The list", { "bringing" }, {
					part("The boards: from the carpenters' bench to Moses, on the mat to the north", "do:dwelshowboard"),
					part("The curtains: from the weavers' bench", "do:dwelshowcurtain"),
					part("The coverings: from the skin workers' bench", "do:dwelshowskin"),
					part("The pins: from the same bench, at the end", "do:dwelshowpin"),
				})
			),
		},
		beats = {
			[1] = steps(
				look(D, -6.6, 38, 1, 10, 2.5),
				message("The workshop", "Bezaleel does the gold work himself: the ark, the table, the candlestick (Exodus 37). He has given you the things that must be exactly the right size."),
				pause(6),
				message("A cubit", "It is as long as a man's arm, from the elbow to the end of the hand. Here there is a band of colour at every cubit, so count the bands."),
				goal("Ten cubits long", { "boards" }, {
					part("Find the board that is ten cubits long (Exodus 26:16)", "do:dwelboardten"),
					part("Smooth its edge, at the bench", "do:dwelplane"),
					all("Fit two silver sockets under it (Exodus 26:19)", { "do:dwelsockone", "do:dwelsocktwo" }),
				}),
				goal("Four cubits broad", { "curtains" }, {
					part("Find the curtain that is four cubits broad (Exodus 26:2)", "do:dwellinenfour"),
					part("Sew blue loops along its edge (Exodus 26:4)", "do:dwelloops"),
				}),
				goal("Five cubits high", { "posts" }, {
					part("Find the court pillar that is five cubits high (Exodus 27:18)", "do:dwelpostfive"),
					part("Beat out the brass pins for the court (Exodus 27:19)", "do:dwelpins"),
				}),
				message("Many days later", "Boards, curtains, coverings, sockets, pins. One morning there is nothing left to make."),
				cue("people", { add = true, cast = with(
					one(D, "MosesVail", "moses", { 0, 11.4 }, { face = { 0, 16 } }),
					one(D, "Aaron", "aaron", { 1.8, 11 }, { face = { 0, 16 } })
				) }),
				pause(4)
			),
			[3] = steps(
				message("Every thing", "There is a mark beside every line of the list."),
				pause(5)
			),
		},
	},

	s6_glory = {
		place = "dwelbuild",
		as = YOUNG,
		wear = "own",
		land = D,
		dark = true,
		rise = true,
		plain = true,
		light = "dawn",
		around = "work",
		show = { "dwelling_frame", "dwelling_cover", "dwelling_court" },
		cast = RAISING,
		when = {
			["EXO 40:17"] = { cue("light", { light = "day", fade = 8 }) },
			["EXO 40:20"] = { show("dwelling_holyout", 1.5), look(D, 0.8, 3.6, 1, 10, 2) },
			["EXO 40:21"] = { go("moses", { { -2.4, 2 }, { -3.8, 0.4 } }, 1.2) },
			["EXO 40:26"] = { hide("dwelling_holyout", 2) },
			["EXO 40:28"] = { show("dwelling_door", 2), look(D, Dwelling.TENT.east, 0, 2, 10, 2) },
			["EXO 40:29"] = { show("dwelling_altar", 2), go("moses", { { 0, 1.6 }, { 6, 2.6 } }, 1.4), look(D, 9, 0, 1.2, 12, 2) },
			["EXO 40:30"] = { show("dwelling_laver", 1.5), look(D, 2.4, 0, 1, 12, 2) },
			["EXO 40:34"] = { cue("around", { around = "hush" }), show("dwelling_covering", 5), pause(3), show("dwelling_glory", 3), look(D, MID + 4, 0, 5, 8, 3) },
			["EXO 40:38"] = {
				cue("light", { light = "night", fade = 5 }),
				cue("pillar", { land = D, at = { MID, 0 }, by = "fire", fade = 4 }),
				hide("dwelling_covering", 4),
				hide("dwelling_glory", 4),
				look(D, MID, 0, 9, 8, 4),
			},
		},
		before = {
			["EXO 40:19"] = steps(
				goal("The boards", { "rearing" }, {
					part("Raise the south side, with the others: sockets first, then boards", "do:dwelsouth"),
					part("Go round to the west end", "do:dwelwest"),
					part("Raise the north side", "do:dwelnorthside"),
					part("Slide the bars through the rings", "do:dwelbars"),
				})
			),
			["EXO 40:20"] = steps(
				goal("The tent over the tabernacle", { "covering" }, {
					part("Draw over the curtains of goats' hair, from the south side", "do:dwelhair"),
					part("Then the red skins", "do:dwelram"),
					part("Then the covering above them all", "do:dwelbadger"),
				})
			),
			["EXO 40:31"] = steps(
				cue("people", { add = true, cast = with(
					one(D, "AaronHoly", "aaron", { 3.8, 2 }, { face = { 2.4, 0 } }),
					one(D, "AaronsSon", "son1", { 4.4, -1.4 }, { face = { 2.4, 0 } }),
					one(D, "AaronsSon", "son2", { 1.4, -2 }, { face = { 2.4, 0 } })
				) })
			),
			["EXO 40:34"] = cut(FILLED, "dwelgate", true, nil, "city", {
				PUT_AWAY,
				hide("dwelling_gate"),
				show("dwelling_gateopen"),
				cue("crowd", people(D, { 34, -10 }, { 0, 0 }, 60)),
			}),
		},
		beats = {
			[2] = steps(
				goal("The court round about", { "courting" }, {
					part("The south side", "do:dwelcourtsouth"),
					part("The west side, behind the tabernacle", "do:dwelcourtwest"),
					part("The north side", "do:dwelcourtnorth"),
					part("The east side, beside the gate", "do:dwelcourteast"),
				}),
				show("dwelling_gate", 2),
				look(D, 22.5, 0, 1.4, 10, 2),
				message("Finished", "The last hanging is up: blue, and purple, and scarlet. It was all wood and wool, once, in people's tents."),
				pause(6)
			),
			[4] = steps(
				goal("In the sight of all", nil, { walkTo("Stand with your family, and look", "glorylook", D, { 29, 3.6 }, 2) }),
				look(D, MID, 0, 9, 8, 4),
				message("In the middle", "Not up on the mountain any more. Here, with the tents all round it."),
				pause(9)
			),
		},
	},

	s7_atonement = {
		place = "dwelgate",
		as = YOUNG,
		wear = "own",
		land = D,
		dark = true,
		rise = true,
		plain = true,
		around = "hush",
		show = { "dwelling_frame", "dwelling_cover", "dwelling_court", "dwelling_door", "dwelling_altar", "dwelling_laver", "dwelling_gateopen" },
		done = DONE,
		cast = DAY,
		crowds = { people(D, { 34, -10 }, { 10, 0 }, 60) },
		pillar = { land = D, at = { Dwelling.TENT.west + 3, 0 }, by = "cloud", fade = 0 },
		bound = { id = "courtline", land = D, ring = Dwelling.COURT, keep = "out", title = "The court", text = "Today the people stand outside, and wait.", label = Kit.ADDED },
		when = {
			["LEV 16:2"] = { look(D, MID, 0, 5, 8, 3) },
			["LEV 16:4"] = { change("aaron", "AaronLinen"), look(D, 15, 1.6, 1.4, 10, 2) },
			["LEV 16:7"] = { look(D, 17.4, -1.6, 0.7, 10, 2) },
			["LEV 16:9"] = { go("goatone", { { 10, -5 }, { 0, -6 }, { -6, -6 } }, 1.2, { gone = true }) },
			["LEV 16:12"] = { change("aaron", "AaronCenser"), look(D, 10, 1, 1.4, 10, 2) },
			["LEV 16:13"] = { go("aaron", { { 5, 2.8 }, { 0, 1 }, { -4, 0 } }, 1.4, { gone = true }), pause(6), show("dwelling_incense", 4), look(D, MID, 0, 6, 8, 3) },
			["LEV 16:21"] = { look(D, 20, 0.8, 1, 10, 2) },
			["LEV 16:23"] = { go("aaron", { { 5, 2.8 }, { 0, 1 }, { -4, 0 } }, 1.6, { gone = true }), look(D, 4, 1, 1.4, 10, 2) },
			["LEV 16:24"] = { cue("people", { add = true, cast = with(one(D, "AaronHoly", "aaron", { -3.4, 1 }, { path = { { -3.4, 1 }, { 2, 3 }, { 14, 2 } }, pace = 1.3 })) }), hide("dwelling_incense", 4) },
			["LEV 16:29"] = { cue("crowd", { id = "israel", act = "bow" }) },
			["LEV 16:34"] = { look(D, MID, 0, 8, 8, 3) },
		},
		before = {
			["LEV 16:20"] = steps(
				cue("people", { cast = OUT_AGAIN })
			),
		},
		beats = {
			[1] = steps(
				message("Some time later", "It is the seventh month, and the tenth day of it (Leviticus 16:29). Nobody is working. Nobody is even talking."),
				goal("Outside the hangings", nil, { walkTo("Stand with your family, outside the court", "atonestand", D, { 28, 3.4 }, 2) }),
				pause(2)
			),
			[4] = steps(
				message("Waiting", "All you can see is smoke. All anybody can do is wait until he comes out."),
				pause(6)
			),
			[6] = steps(
				cue("crowd", people(D, { 35, -13 }, { 30, 1 }, 60)),
				goal("Let them through", nil, { walkTo("Stand aside, to the south, so that the man can lead the goat out", "goataside", D, { 28, 9.4 }, 2.6) }),
				go("goattwo", { { 30, 1 }, { 58, 5 }, { 85, 9 } }, 2.1, { gone = true }),
				go("fitman", { { 29, 2 }, { 56.6, 6 }, { 84, 10 } }, 2.1, { gone = true }),
				look(D, 30, 1, 1, 10, 2),
				pause(6),
				look(D, 52, 4, 1.2, 10, 4),
				pause(9),
				message("Unto a land not inhabited", "You watch until it is as small as a stone, and then until it is nothing at all (Leviticus 16:22)."),
				look(D, 80, 8, 1.2, 10, 4),
				pause(14)
			),
		},
	},
} :: { [string]: any }
