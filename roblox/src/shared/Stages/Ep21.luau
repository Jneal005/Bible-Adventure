--!strict
-- How episode 21 (EXO 19-20; 24) is acted out. The player is the same added young
-- Israelite, in the camp before the mount. They never pass the bounds (EXO 19:12);
-- the one sight beyond them (24:9-11) is watched by nobody, and shows only the
-- pavement and the sky. God is shown as the verses tell it: cloud, fire, smoke,
-- voice. The commandments are read whole, on stone-coloured pages, and are not
-- numbered, because Christians number them in different ways.

local Kit = require("../StageKit")
local Sinai = require("../Sinai")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut, bound = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut, Kit.bound
local YOUNG = "the young Israelite"
local H = "sinai"
local SMALL = 0.96
local PEAK = look(H, Sinai.MOUNT[1], Sinai.MOUNT[2], 22, 10, 3)

local function kin(at: { { number } }, face: { number }, words: any?): { any }
	return with(
		one(H, "HebMan1", "kin1", at[1], { face = face, says = words }),
		one(H, "HebWoman1", "kin2", at[2], { face = face }),
		one(H, "HebGirl", "kin3", at[3], { face = face })
	)
end
local function people(at: { number }, face: { number }, count: number, more: any?): any
	local made = { id = "israel", land = H, at = at, face = face, count = count, herds = 0, loose = 1.3, long = 2, seed = 9 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local LINE = bound({ id = "mountline", land = H, ring = Sinai.LINE, keep = "in", title = "The bounds", text = "Nobody goes past the stones. Not a hand, not a foot.", label = Kit.ADDED })

local ARRIVED = with(
	kin({ { -16.4, 18.4 }, { -11.4, 19 }, { -10, 21 } }, { -14, 20 }, says("Hold that end. No, the other end.", "Look at the size of it. I have never seen a mountain stand up like that.")),
	one(H, "MosesOld", "moses", { 4, 14 }, { face = { 0, -40 } }),
	one(H, "Aaron", "aaron", { 8, 15 }, { face = { 4, 14 } }),
	one(H, "HebOld", "oldman", { 2, 24 }, { face = { 0, -40 }, says = says("So this is the place.") }),
	flock(H, "sheep", "flock", { -20, 27 }, 6),
	one(H, "donkeyload", "donkey1", { -19, 23 }, { face = { -14, 20 } })
)
local ELDERS = with(
	one(H, "HebOld", "elder1", { 1, 11 }, { face = { 4, 14 } }),
	one(H, "Hur", "elder2", { 3, 9.6 }, { face = { 4, 14 } }),
	one(H, "HebMan3", "elder3", { 5.6, 10 }, { face = { 4, 14 } })
)
local WASHING = with(
	kin({ { -11.4, 15.6 }, { -10.6, 18 }, { -12.4, 18.4 } }, { -8, 15 }, says("Everything we own. Every thread of it.", "Two more days. Are you frightened? So am I.")),
	one(H, "MosesOld", "moses", { -2, 8 }, { face = { -8, 15 } }),
	one(H, "HebWoman2", "wash1", { -46.6, 14 }, { face = { -50, 14 } }),
	one(H, "HebMan4", "wash2", { -46, 1 }, { face = { -50, 0 } }),
	one(H, "HebMan2", "mark1", { 16, -21 }, { face = { 16, -25 }, says = says("Not one stone nearer. That is what we were told.") }),
	one(H, "Joshua", "joshua", { -16, -20 }, { face = { 0, -24 } }),
	flock(H, "sheep", "flock", { -38, 26 }, 6)
)
local STRAYS = {}
for i, at in Sinai.STRAYS do
	STRAYS[i] = one(H, "sheep", "stray" .. i, at, { scale = 0.7, face = { at[1], -60 }, graze = true })
end
local THIRD = with(
	kin({ { -9.6, 10.6 }, { -10.6, 12.4 }, { -4, 10.4 } }, { 0, -60 }, says("Stay close. Hold on to my sleeve.")),
	one(H, "MosesOld", "moses", { 0, 4 }, { face = { -7, 13 } }),
	one(H, "Aaron", "aaron", { 3, 4 }, { face = { -7, 13 } })
)
local AT_FOOT = with(
	kin({ { -6.2, -21 }, { -7.6, -19.6 }, { 0.4, -20.8 } }, { 0, -60 }, says("I can feel it in my teeth.")),
	one(H, "MosesOld", "moses", { 2.6, -24 }, { face = { 0, -60 } }),
	one(H, "Aaron", "aaron", { 5, -23 }, { face = { 0, -60 } }),
	one(H, "HebOld", "oldman", { -10, -20.6 }, { face = { 0, -60 } })
)
local COVENANT = with(
	kin({ { 18.6, -3.4 }, { 17.4, -2 }, { 18.8, -0.4 } }, { 28, -12 }, says("Twelve stones. One for each of us. That one is ours.")),
	one(H, "MosesOld", "moses", { 25.6, -9 }, { face = { 22, -1 } }),
	one(H, "Aaron", "aaron", { 31.6, -7.4 }, { face = { 24, -4 } }),
	one(H, "Joshua", "joshua", { 33, -8.6 }, { face = { 24, -4 } }),
	one(H, "HebMan2", "young1", { 30, -10 }, { face = { 28, -12 } }), -- "young men of the children of Israel" (EXO 24:5)
	one(H, "HebMan4", "young2", { 25.8, -12.6 }, { face = { 28, -12 } })
)
local SEVENTY = {}
for i = 0, 17 do -- some of the "seventy of the elders of Israel" (EXO 24:9)
	SEVENTY[i + 1] = one(H, ({ "HebOld", "Hur", "HebMan3", "HebMan2", "HebOld", "HebMan4" })[i % 6 + 1], "seventy" .. i, { 58 + (i % 6 - 2.5) * 2.2 + 0.5 * (i // 6), -43 - i // 6 * 2.4 }, { face = { 58, -80 } })
end
SEVENTY[19] = one(H, "MosesOld", "moses", { 57, -51 }, { face = { 58, -80 } })
SEVENTY[20] = one(H, "Aaron", "aaron", { 59.6, -50.6 }, { face = { 58, -80 } })
local NIGHT = with(
	kin({ { -10.4, 14 }, { -11.4, 15.6 }, { -5, 14.4 } }, { 0, -60 }, says("Come in and sleep. It will still be there in the morning.")),
	one(H, "MosesOld", "moses", { -1, -18 }, { face = { 0, -60 } }),
	one(H, "Joshua", "joshua", { 1.4, -17 }, { face = { 0, -60 } }),
	one(H, "Aaron", "aaron", { 4, -12 }, { face = { 0, -60 } }),
	one(H, "Hur", "hur", { 6.4, -11 }, { face = { 0, -60 } })
)

return {
	s1_camp = {
		place = "mntcamp",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		show = { "sinai_bundle" },
		cast = ARRIVED,
		crowds = { people({ 14, 12 }, { 0, -40 }, 60) },
		when = {
			["EXO 19:2"] = { PEAK },
			["EXO 19:3"] = { go("moses", { { 2, 0 }, { 0, -30 }, { 0, -58 } }, 2.4, { gone = true }), look(H, 0, -40, 3, 10, 3) },
		},
		before = {
			["EXO 19:7"] = steps(cue("people", { cast = with({ one(H, "MosesOld", "moses", { 4, 14 }, { face = { 3, 10 } }) }, ELDERS), add = true })),
		},
		beats = {
			[2] = steps(
				message("Before the mount", "Everyone has stopped. Nobody has said how long for."),
				goal("Make camp", { "pitching" }, {
					all("Drive in the two tent pegs", { "do:mntpegone", "do:mntpegtwo" }),
					part("Lift the tent pole, with your father", "do:mntpole"),
				}),
				hide("sinai_bundle", 0.4),
				show("sinai_tent", 0.8),
				goal("Water and grass", { "pitching" }, {
					part("Find the water, west of the camp", "do:mntstream"),
					part("Bring the flock to the grass beside it", "do:mntflock"),
				}),
				cue("go", { id = "flock", group = true, path = { { -30, 25 }, { -38, 25 } }, pace = 1.6, apart = 0.3 }),
				pause(2)
			),
			[5] = steps(
				cue("crowd", { id = "israel", act = "shout" }),
				goal("All the people answered together", { "answering" }, { part("Answer with everyone else", "do:mntanswer") }),
				pause(3)
			),
		},
	},

	s2_ready = {
		place = "mntready",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "stream",
		show = { "sinai_tent", "sinai_washing", "sinai_markers" },
		done = { "pitching", "answering" },
		cast = WASHING,
		crowds = { people({ 18, 14 }, { 0, -40 }, 50) },
		when = {
			["EXO 19:9"] = { PEAK },
			["EXO 19:12"] = { look(H, 0, -25, 1, 10, 3) },
			["EXO 19:14"] = { look(H, -2, 8, 1.4, 12, 2) },
		},
		beats = {
			[2] = steps(
				goal("Wash their clothes", { "washing" }, {
					all("Wash your father's coat, then your own clothes, at the stream", { "do:mntwashone", "do:mntwashtwo" }),
					part("Hang them on the rope to dry", "do:mntdry"),
				}),
				cue("people", { cast = STRAYS, add = true }),
				message("The stones", "There is a line of stones all along the foot of the mountain now, with gaps still in it. Some of the lambs have not been told."),
				LINE,
				goal("Set bounds", { "bounding" }, {
					all("Set up a marker in each of the four gaps, north of the camp", { "do:mntmark1", "do:mntmark2", "do:mntmark3", "do:mntmark4" }),
					all("Turn back the three lambs, before they reach the line", { "do:mntstray1", "do:mntstray2", "do:mntstray3" }),
				}),
				message("Finished", "Nobody needs to be told twice. Even the children play with their backs to it."),
				pause(4),
				bound(nil)
			),
		},
	},

	s3_fire = {
		place = "mntdawn",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		light = "dawn",
		around = "hush",
		show = { "sinai_tent", "sinai_markers" },
		done = { "pitching", "answering", "washing", "bounding" },
		cast = THIRD,
		crowds = { people({ 2, 18 }, { 0, -60 }, 80) },
		when = {
			["EXO 19:16"] = {
				PEAK,
				cue("light", { light = "storm", fade = 5 }),
				show("sinai_cloud", 4),
				pause(3),
				show("sinai_bolt", 0.15),
				cue("shake", { fade = 2, size = 0.4, sound = "thunder" }),
				pause(0.6),
				hide("sinai_bolt", 0.5),
				pause(1.5),
				cue("hear", { sound = "trumpetlow" }),
			},
			["EXO 19:17"] = { go("moses", { { 0, -10 }, { 0, -22 } }, 1.6), cue("crowd", people({ 2, -6 }, { 0, -60 }, 80)) },
			["EXO 19:18"] = { PEAK, show("sinai_fire", 3), hide("sinai_cloud", 4), cue("around", { around = "mount" }), cue("shake", { fade = 5, size = 0.7 }) },
			["EXO 19:19"] = { cue("hear", { sound = "trumpetmid" }) },
			["EXO 19:20"] = { go("moses", { { 0, -40 }, { 0, -60 } }, 2.4), look(H, 0, -40, 3, 10, 2) },
			["EXO 19:21"] = { PEAK },
			["EXO 19:25"] = { go("moses", { { 1, -24.4 } }, 3), look(H, 1, -24, 2, 12, 3) },
		},
		before = {
			["EXO 19:18"] = cut(AT_FOOT, "mntfoot", true, "storm", "storming", {
				cue("crowd", people({ 2, -2 }, { 0, -60 }, 80, { long = 2.6 })),
				LINE,
			}),
		},
		beats = {
			[2] = steps(
				message("The bounds", "The stones under your feet are shaking. Nobody is talking. Nobody is going home, either."),
				cue("shake", { fade = 5, size = 0.6, sound = "quake" }),
				pause(5),
				show("sinai_bolt", 0.15),
				cue("hear", { sound = "thunder" }),
				pause(0.6),
				hide("sinai_bolt", 0.5),
				goal("And all the mount quaked", nil, { walkTo("Come up to the line of stones, and stand there", "mntstand", H, { 0, -23 }, 4) }),
				PEAK,
				cue("hear", { sound = "trumpetmid" }),
				cue("shake", { fade = 6, size = 0.7, sound = "quake" }),
				pause(7),
				cue("hear", { sound = "trumpetloud" }),
				cue("shake", { fade = 6, size = 0.8 }),
				message("The trumpet", "It does not stop for breath. It grows louder, and louder again."),
				pause(8)
			),
		},
	},

	s4_words = {
		place = "mntfoot",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		light = "storm",
		around = "words",
		show = { "sinai_tent", "sinai_markers", "sinai_fire" },
		done = { "pitching", "answering", "washing", "bounding" },
		cast = AT_FOOT,
		crowds = { people({ 2, -2 }, { 0, -60 }, 80, { long = 2.6 }) },
		bound = LINE.bound,
		when = {
			["EXO 20:1"] = { PEAK },
			["EXO 20:18"] = { cue("around", { around = "storming" }), cue("shake", { fade = 3, size = 0.5, sound = "thunder" }), cue("crowd", people({ 2, 8 }, { 0, -60 }, 80, { long = 2.6 })), go("kin", { { -6, -6 } }, 2.4, { group = true }) },
			["EXO 20:20"] = { look(H, 2.6, -24, 1.4, 12, 2) },
			["EXO 20:21"] = { go("moses", { { 1, -34 }, { 0, -60 } }, 1.4, { gone = true }), look(H, 0, -44, 5, 10, 3) },
			["EXO 20:22"] = { PEAK },
		},
		beats = {
			[2] = steps(pause(2)),
			[4] = steps(
				goal("Stood afar off", nil, { walkTo("Step back from the mountain, to your family", "mntback", H, { -4, -4 }, 4) }),
				PEAK,
				message("One man", "Everyone has gone backwards except Moses. He is walking the other way."),
				pause(6)
			),
		},
	},

	s5_covenant = {
		place = "mntaltar",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		show = { "sinai_tent", "sinai_markers", "sinai_cloud" },
		done = { "pitching", "answering", "washing", "bounding" },
		cast = COVENANT,
		crowds = { people({ 12, 6 }, { 28, -12 }, 70) },
		replies = { ["EXO 24:7"] = 20 },
		when = {
			["EXO 24:3"] = { look(H, 25.6, -9, 1.4, 12, 2), pause(2), cue("crowd", { id = "israel", act = "shout" }) },
			["EXO 24:4"] = { show("sinai_altar", 2), look(H, 28, -14, 1, 14, 3) },
			["EXO 24:7"] = { cue("crowd", { id = "israel", act = "shout" }) },
			["EXO 24:8"] = { cue("crowd", { id = "israel", act = "bow" }), cue("change", { id = "moses", who = "MosesUp" }), pause(3), cue("change", { id = "moses", who = "MosesOld" }) },
			["EXO 24:10"] = { look(H, 58, -62, 0.4, 0, 4) },
			["EXO 24:13"] = { go("moses", { { 0, -34 }, { 0, -60 } }, 1.5, { gone = true }), go("joshua", { { 2, -33 }, { 1.4, -59 } }, 1.5, { gone = true }), look(H, 0, -40, 3, 10, 3) },
			["EXO 24:15"] = { PEAK },
			["EXO 24:17"] = { show("sinai_fire", 3), hide("sinai_cloud", 4), cue("around", { around = "mount" }), PEAK },
		},
		before = {
			["EXO 24:9"] = cut(SEVENTY, "mntpave", false, "bright", "hush", {
				cue("crowd", { id = "israel", act = "gone" }),
				hide("sinai_cloud"),
				show("sinai_pavement"),
			}),
			["EXO 24:12"] = cut(NIGHT, "mntnight", true, "evening", "camp", {
				hide("sinai_pavement"),
				show("sinai_cloud"),
				cue("crowd", people({ 8, 6 }, { 0, -60 }, 50)),
			}),
		},
		beats = {
			[3] = steps(
				goal("Under the hill", nil, { walkTo("Walk round the altar, and look at the twelve pillars", "mntpillars", H, { 33, -14 }, 3.4) }),
				pause(3)
			),
			[5] = steps(pause(2)),
			[7] = steps(
				cue("light", { light = "night", fade = 8 }),
				message("The seventh day", "Moses has gone into the cloud. From here it looks as if the whole top of the mountain is burning, and it does not burn away."),
				goal("Before you sleep", nil, { walkTo("Sit with your family, by the fire", "mntsleep", H, { -7.5, 15.5 }, 2) }),
				PEAK,
				message("Day 1 of 40", "You scratch a line on the tent pole. You do not know yet how many lines there will be (Exodus 24:18)."),
				pause(9)
			),
		},
	},
} :: { [string]: any }
