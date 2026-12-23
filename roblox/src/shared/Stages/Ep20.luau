--!strict
-- How episode 20 (EXO 15:22-17:16) is acted out. The player is the same added
-- young Israelite, a little older: gathering for the family, and in the battle
-- one of the men Joshua chose (EXO 17:9). The glory of the LORD is only a light in
-- the cloud (16:10). Nothing the player does moves Moses' hands; Aaron and Hur do
-- that (17:12). Nobody is killed on the screen: beaten men fall, get up and run.

local Kit = require("../StageKit")
local Marah = require("../Marah")
local Rephidim = require("../Rephidim")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local YOUNG = "the young Israelite"
local M, R = "marah", "rephidim"
local SMALL = 0.94
local FOLLOW = cue("follow", { id = "kin", group = true })

local function kin(land: string, at: { { number } }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebMan1", "kin1", at[1], { face = face, says = words }),
		one(land, "HebWoman1", "kin2", at[2], { face = face }),
		one(land, "HebGirl", "kin3", at[3], { face = face })
	)
end
local function company(id: string, land: string, at: { number }, face: { number }, count: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0.15, loose = 1.4, long = 1.4, seed = 9 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

-- Marah and Elim -----------------------------------------------------------------
local DRY = with(
	kin(M, { { -68.6, 2.6 }, { -67, 3.4 }, { -67.6, 1.6 } }, { -60, 2 }, says("Don't talk. It makes it worse.", "There will be water. There has to be.")),
	one(M, "HebOld", "oldman", { -68, 10 }, { face = { -56, 2 }, says = says("Three days. I have counted every step of it.") }),
	one(M, "donkeyload", "donkey1", { -66, 13 }, { face = { -60, 4 } }),
	one(M, "MosesOld", "moses", { -56, -3 }, { face = { -40, -2 } }),
	flock(M, "sheep", "flock", { -64, -6 }, 5)
)

-- The camp where the manna fell --------------------------------------------------------
local MURMUR = with(
	kin(R, { { -51.4, 16.4 }, { -50.2, 17.6 }, { -51.6, 17.8 } }, { -48, 10 }),
	one(R, "MosesOld", "moses", { -47, 7 }, { face = { -55, 13 } }),
	one(R, "Aaron", "aaron", { -45.6, 8.4 }, { face = { -55, 13 } }),
	one(R, "HebMan2", "near1", { -51, 12.6 }, { face = { -47, 7 }, says = says("In Egypt there was always a pot on the fire.") }),
	one(R, "HebMan4", "near2", { -55, 9.4 }, { face = { -47, 7 }, says = says("My children are asking me for bread. Me!") })
)
local HOME = with(
	kin(R, { { -51.4, 17 }, { -50.2, 16 }, { -50.6, 18 } }, { -50, 18 }, says("What is it?", "Enough for today. That is what we were told.")),
	one(R, "HebMan2", "near1", { -46, 21 }, { face = { -40, 20 }, says = says("Man hu? What is it?") }),
	one(R, "HebWoman2", "near2", { -47, 14.6 }, { face = { -40, 16 } }),
	one(R, "CampGirl", "near3", { -36, 24 }, { path = { { -36, 24 }, { -32, 18 }, { -40, 13 } }, loop = true, pace = 1.2 }),
	one(R, "MosesOld", "moses", { -49, 9 }, { face = { -54, 16 } }),
	one(R, "Aaron", "aaron", { -50.4, 8 }, { face = { -54, 16 } })
)
local RESTING = with(
	kin(R, { { -49.4, 15.6 }, { -51, 14.9 }, { -49.2, 17.4 } }, { -50.6, 16.6 }, says("Sit. The bread is already here.")),
	one(R, "HebOld", "oldman", { -52.4, 15.4 }, { face = { -50.6, 16.6 } }),
	one(R, "MosesOld", "moses", { -49, 9 }, { face = { -54, 16 } }),
	one(R, "Aaron", "aaron", { -50.4, 8 }, { face = { -54, 16 } }),
	one(R, "HebMan2", "seeker1", { -40, 16 }, { path = { { -36, 20 }, { -42, 24 }, { -40, 14 } }, loop = true, pace = 0.8, says = says("There has to be some. There was some yesterday.") })
)
local CAMPED = company("israel", R, { -70, -2 }, { -50, 8 }, 50)

-- The rock -----------------------------------------------------------------------------
local CHIDING = with(
	kin(R, { { -9.6, -25.4 }, { -8.2, -24.6 }, { -9.4, -23.8 } }, { -15, -36 }, says("They are all asking whether God is with us at all.")),
	one(R, "MosesOld", "moses", { -15, -31 }, { face = { -13, -22 } }),
	one(R, "HebMan3", "elder1", { -18.6, -32 }, { face = { -13, -22 } }),
	one(R, "HebOld", "elder2", { -19.8, -30.4 }, { face = { -13, -22 } }),
	one(R, "Hur", "elder3", { -11, -32.6 }, { face = { -13, -22 } }),
	one(R, "HebMan2", "near1", { -16.6, -24 }, { face = { -15, -31 }, says = says("Give us water!") }),
	one(R, "HebMan4", "near2", { -18.4, -23 }, { face = { -15, -31 }, says = says("Did you bring us here to kill us with thirst?") })
)

-- The battle --------------------------------------------------------------------------------
local PICKED = with(
	one(R, "Joshua", "joshua", { 28.6, 5.4 }, { face = { 25, 8 }, says = says("Stay beside me. Keep your staff up.") }),
	one(R, "MosesOld", "moses", { 22, -1 }, { face = { 27, 7 } }),
	one(R, "Aaron", "aaron", { 20.4, -2.4 }, { face = { 27, 7 } }),
	one(R, "Hur", "hur", { 23.4, -2.6 }, { face = { 27, 7 } }),
	one(R, "HebMan2", "band1", { 25.6, 11.2 }, { face = { 28, 6 } }),
	one(R, "HebMan4", "band2", { 24, 4.2 }, { face = { 28, 6 } })
)
local TOP = Rephidim.HILL
local BIG = 1.75 -- drawn larger than life, so that the hands can be seen from the valley
local STAYED = with(
	one(R, "MosesUp", "stayed1", { TOP[1], TOP[2] + 0.3, Rephidim.height(TOP[1], TOP[2]) - 0.42 }, { face = { TOP[1], TOP[2] + 5 } }), -- sitting on the stone
	one(R, "AaronHold", "stayed2", { TOP[1] - 0.95, TOP[2] + 0.3 }, { face = { TOP[1], TOP[2] + 5 } }),
	one(R, "HurHold", "stayed3", { TOP[1] + 0.95, TOP[2] + 0.3 }, { face = { TOP[1], TOP[2] + 5 } })
)
local ON_HILL = with(
	one(R, "MosesUp", "moses", { TOP[1], TOP[2] + 0.4 }, { face = { 40, 8 }, scale = BIG }),
	one(R, "Aaron", "aaron", { TOP[1] - 1.6, TOP[2] + 0.3 }, { face = { 40, 8 }, scale = BIG }),
	one(R, "Hur", "hur", { TOP[1] + 1.6, TOP[2] + 0.3 }, { face = { 40, 8 }, scale = BIG }),
	one(R, "Joshua", "joshua", { 33, 2 }, { face = { 45, 6 } })
)
local WEST = { id = "linewest", land = R, at = { 34, 8 }, face = { 60, 8 }, count = 30, ranks = 3, gap = 9, who = "israel", seed = 3, act = "fight" }
local EAST = { id = "lineeast", land = R, at = { 46.5, 8 }, face = { 20, 8 }, count = 33, ranks = 3, gap = 9, who = "amalek", seed = 5, act = "fight" }
local VALLEY = { id = "valley", land = R, ring = { { 12, -8 }, { 66, -8 }, { 66, 22 }, { 12, 22 } }, keep = "in", title = "The valley", text = "Joshua chose you to stand here, with the others.", label = Kit.ADDED }
local AFTER = with(
	one(R, "MosesOld", "moses", { 41, -5.4 }, { face = { 40, -8 } }),
	one(R, "Aaron", "aaron", { 43.4, -6.4 }, { face = { 40, -8 } }),
	one(R, "Hur", "hur", { 36.8, -6 }, { face = { 40, -8 } }),
	one(R, "Joshua", "joshua", { 37.6, -2.4 }, { face = { 40, -8 }, says = says("Did you see his hands? Every time. Every time.") }),
	kin(R, { { 31, 0.6 }, { 29.8, -0.6 }, { 31.6, -0.8 } }, { 40, -8 }, says("You are in one piece. Let me look at you."))
)

return {
	s1_marah = {
		place = "marahroad",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = M,
		dark = true,
		rise = true,
		plain = true,
		around = "hush",
		thirst = { from = 0.5, to = 0.3, seconds = 60 },
		show = { "marah_tree", "marah_bitter" },
		cast = DRY,
		crowds = { company("israel", M, { -62, 12 }, { -40, 0 }, 60) },
		when = {
			["EXO 15:23"] = { look(M, Marah.POOL[1], Marah.POOL[2], 0.6, 0, 3) },
			["EXO 15:24"] = { cue("crowd", { id = "israel", act = "shout" }), look(M, -27, -2, 1.4, 12, 2) },
			["EXO 15:25"] = { cue("crowd", { id = "israel", act = "stand" }), look(M, -37.5, -12.5, 2, 12, 2), pause(3), hide("marah_tree", 1), show("marah_cast", 1), pause(1), hide("marah_bitter", 3), look(M, Marah.POOL[1], Marah.POOL[2], 0.5, 0, 3) },
		},
		before = {
			["EXO 15:27"] = steps(
				goal("The waters were made sweet", { "marahsweet" }, {
					part("Taste the water again", "do:marahdrink"),
					part("Fill your family's water skins", "do:marahfill"),
				}),
				cue("thirst", { to = 1, seconds = 1 }),
				pause(2),
				cut(with(
				kin(M, { { 16, 3 }, { 14.6, 4.4 }, { 15.6, 7 } }, { 30, 2 }, says("Go on, then. Run!")),
				one(M, "HebOld", "oldman", { 24, 7.6 }, { face = { 26, -6 } }),
				one(M, "MosesOld", "moses", { 22, 0 }, { face = { 36, 2 } }),
				flock(M, "sheep", "flock", { 34, 2 }, 6)
			), "elimgate", true, nil, "oasis", {
				cue("thirst", {}),
				show("marah_elimcamp"),
				cue("crowd", company("israel", M, { 6, 14 }, { 40, 2 }, 60)),
			})
			),
		},
		beats = {
			[2] = steps(
				message("The third day", "There was water in Egypt. You try not to think about it, and think about nothing else."),
				{ kind = "cue", cue = "crowd", id = "israel", land = M, path = { { -76, 10 }, { -58, 3 }, { -42, 1 }, { -27, 5 }, { -10, 6 } }, pace = 1.1 },
				FOLLOW,
				go("moses", { { -42, -2 }, { -31, -1.4 } }, 1.4),
				cue("thirst", { to = 0.12, seconds = 40 }),
				goal("No water", { "marahbitter" }, {
					walkTo("Keep walking, along the road to the east", "marahwalk", M, { -38, -2 }, 9),
					part("Water! Go down to the pool and drink", "do:marahtaste"),
				})
			),
			[5] = steps(
				message("Elim", "Green. You had forgotten there was such a colour. People are laughing, and running, and falling in."),
				goal("A place to rest", { "elimwells" }, {
					all("Find the twelve wells", (function()
						local list = {}
						for i in Marah.WELLS do
							list[i] = "do:elimwell" .. i
						end
						return list
					end)()),
					all("Count the seventy palm trees. They stand in groves of ten", (function()
						local list = {}
						for i in Marah.GROVES do
							list[i] = "do:elimpalms" .. i
						end
						return list
					end)()),
				}),
				message("Twelve, and seventy", "You have counted them all, and you tell everybody you meet."),
				pause(4)
			),
		},
	},

	s2_manna = {
		place = "sincamp",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		show = { "rephidim_jars" },
		cast = MURMUR,
		crowds = { CAMPED },
		when = {
			["EXO 16:2"] = { look(R, -47, 7, 1.4, 12, 2) },
			["EXO 16:9"] = { look(R, -45.6, 8.4, 1.4, 12, 2) },
			["EXO 16:10"] = { cue("pillar", { land = R, at = { -18, -14 }, by = "glory" }), look(R, -18, -14, 14, 0, 3) },
			["EXO 16:13"] = { look(R, -44, 18, 0.3, 0, 2), cue("shake", { fade = 1, size = 0.1, sound = "wings" }) },
			["EXO 16:15"] = { look(R, -49, 9, 1.4, 12, 2) },
			["EXO 16:20"] = { look(R, -60, 10.6, 0.5, 12, 2) },
			["EXO 16:21"] = { hide("rephidim_mannafirst", 6), look(R, -38, 18, 0.2, 0, 3) },
			["EXO 16:33"] = { look(R, -50.4, 8, 1.4, 12, 2) },
		},
		before = {
			["EXO 16:13"] = cut(HOME, "sinmorning", true, "sunset", "flock", {
				cue("pillar", { land = R, at = { -18, -14 }, by = "cloud" }),
				show("rephidim_quails"),
			}),
			["EXO 16:14"] = cut(HOME, "sinmorning", true, "dawn", "flock", {
				hide("rephidim_quails"),
				show("rephidim_dew"),
				show("rephidim_mannafirst"),
			}),
			["EXO 16:20"] = cut(HOME, "sinmorning", true, "dawn", "flock", { cue("light", { light = nil, fade = 9 }) }),
			["EXO 16:22"] = steps(
				goal("The next morning", { "mannasecond" }, { part("Something smells, north of your tent. Look in the neighbours' pot", "do:sinpot") }),
				pause(2),
				cut(HOME, "sinmorning", true, "dawn", "flock", {
				show("rephidim_mannasixth"),
				cue("light", { light = nil, fade = 40 }),
			}),
				message("The sixth day", "Moses has told everyone: today, gather for tomorrow as well."),
				goal("Twice as much", { "mannadouble" }, {
					{ text = "Gather two omers for each one of you (eight patches)", events = (function()
						local list = {}
						for i in Rephidim.SIXTH do
							list[i] = "do:mannasix" .. i
						end
						return list
					end)(), need = 8 },
					part("Measure it, at your family's tent", "do:sindouble"),
				}),
				pause(2)
			),
			["EXO 16:27"] = cut(RESTING, "sinmorning", true, nil, "hush", { hide("rephidim_mannasixth") }),
			["EXO 16:31"] = steps(
				goal("The seventh day", { "mannarest" }, {
					{ text = "If you like: walk out among the stones, and look for some", events = { "near:sinnone" }, near = { land = R, x = Rephidim.FIELD[1], z = Rephidim.FIELD[2], r = 4 }, need = 0 },
					part("Rest. Sit down with your family", "do:sinrest"),
				}),
				pause(4)
			),
		},
		beats = {
			[5] = steps(
				message("Evening", "They come in low over the tents, so many that the ground moves."),
				goal("At even", { "quails" }, {
					{ text = "Take up enough quails for your family (four of them)", events = { "do:sinquail1", "do:sinquail2", "do:sinquail3", "do:sinquail4", "do:sinquail5" }, need = 4 },
				}),
				pause(2)
			),
			[7] = steps(
				cue("light", { light = nil, fade = 40 }),
				hide("rephidim_dew", 8),
				goal("An omer for each one", { "mannaday" }, {
					{ text = "Gather manna before the sun is hot (four patches)", events = { "do:mannaone1", "do:mannaone2", "do:mannaone3", "do:mannaone4", "do:mannaone5", "do:mannaone6" }, need = 4 },
					part("Measure it, at your family's tent", "do:sinmeasure"),
					part("Taste a cake of it", "do:sintaste"),
				}),
				pause(2)
			),
			[11] = steps(pause(1)),
		},
	},

	s3_rock = {
		place = "rockcrowd",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		thirst = { from = 0.35, to = 0.12, seconds = 50 },
		cast = CHIDING,
		crowds = { company("israel", R, { -14, -12 }, { -15, -32 }, 60, { loose = 1.1 }) },
		when = {
			["EXO 17:2"] = { look(R, -15, -31, 1.4, 12, 2) },
			["EXO 17:3"] = { cue("crowd", { id = "israel", act = "shout" }) },
			["EXO 17:4"] = { cue("crowd", { id = "israel", act = "stand" }), look(R, -15, -31, 1.4, 12, 2) },
			["EXO 17:6"] = { look(R, Rephidim.ROCK[1], Rephidim.ROCK[2], 5, 0, 3) },
		},
		beats = {
			[3] = steps(
				go("moses", { { -14.6, -36 }, { -14.8, -39.4 } }, 1.2),
				go("elder1", { { -19, -36 } }, 1.1),
				go("elder2", { { -20.4, -35 } }, 1.1),
				go("elder3", { { -10.6, -36 } }, 1.1),
				look(R, -14, -38, 2, 10, 3),
				pause(6),
				cue("face", { at = Rephidim.ROCK }),
				cue("change", { id = "moses", who = "MosesUp" }),
				pause(2),
				cue("change", { id = "moses", who = "MosesOld" }),
				cue("shake", { fade = 1, size = 0.35, sound = "tap" }),
				pause(1),
				show("rephidim_spring", 2),
				cue("around", { around = "spring" }),
				cue("crowd", { id = "israel", act = "shout" }),
				message("Water", "It does not drip. It pours, as if it had been waiting."),
				cue("go", { id = "moses", path = { { -10.6, -34.4 } }, pace = 1 }),
				goal("That the people may drink", { "rockwater" }, {
					part("Drink", "do:rockdrink"),
					all("Fill your family's two water skins", { "do:rockskinone", "do:rockskintwo" }),
				}),
				cue("thirst", { to = 1, seconds = 1 }),
				pause(2),
				cue("thirst", {})
			),
		},
	},

	s4_amalek = {
		place = "valleywest",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		around = "city",
		cast = PICKED,
		crowds = { company("israel", R, { 10, 12 }, { 30, 6 }, 40, { herds = 0 }) },
		when = {
			["EXO 17:8"] = { look(R, 66, 8, 1, 0, 2) },
			["EXO 17:9"] = { look(R, 22, -1, 1.4, 12, 2) },
			["EXO 17:10"] = {
				look(R, TOP[1], TOP[2], 0.6, 9, 3),
				go("moses", { { 26, -12 }, { 33, -22 }, { TOP[1], TOP[2] } }, 2.6),
				go("aaron", { { 25, -12 }, { 32, -23 }, { TOP[1] - 1.2, TOP[2] } }, 2.6),
				go("hur", { { 27, -13 }, { 34, -23 }, { TOP[1] + 1.2, TOP[2] } }, 2.6),
			},
			["EXO 17:13"] = { cue("crowd", { id = "linewest", act = "shout" }) },
			["EXO 17:14"] = { look(R, 41, -5.4, 1.4, 12, 2) },
			["EXO 17:15"] = { show("rephidim_altar", 2), look(R, 40, -8, 1, 16, 3), cue("crowd", { id = "israel", act = "bow" }) },
		},
		before = {
			["EXO 17:12"] = cut(STAYED, "hilltop", false, "sunset", "battle", { show("rephidim_stone", 0) }),
			["EXO 17:14"] = cut(AFTER, "altarplace", true, "sunset", "camp", {
				cue("crowd", { id = "linewest", act = "gone" }),
				cue("crowd", { id = "lineeast", act = "gone" }),
				hide("rephidim_stone"),
				cue("crowd", company("israel", R, { 26, 14 }, { 40, -8 }, 50, { herds = 0 })),
			}),
		},
		beats = {
			[2] = steps(
				{ kind = "wear", wear = "own", tool = "staff" },
				{
					kind = "choice",
					title = "How hard should the battle be?",
					text = "It ends as the verses tell it, whatever you choose.",
					label = Kit.ADDED,
					sets = "RaidLevel",
					options = {
						{ text = "Story: nothing can hurt me", label = Kit.ADDED, value = "story" },
						{ text = "Gentle: slower men, lighter blows", label = Kit.ADDED, value = "gentle" },
						{ text = "Steady: watch their timing", label = Kit.ADDED, value = "steady" },
					},
				},
				cut(ON_HILL, "valleywest", true, "day", "battle", {
					cue("crowd", { id = "israel", act = "gone" }),
					cue("crowd", WEST),
					cue("crowd", EAST),
					Kit.bound(VALLEY),
				}),
				look(R, TOP[1], TOP[2], 0.6, 9, 3),
				{ kind = "raid", part = "line", land = R },
				message("Stand with Joshua", "On the hill, his hands are up. While they are up, go forward. When they come down, hold on. You cannot help him from here."),
				cue("light", { light = "sunset", fade = 110 }),
				goal("Until the sun goes down", nil, { part("Hold the line with Joshua's men until sunset", "line:held") }),
				message("Sunset", "They are running, all of them, back the way they came."),
				go("joshua", { { 42, 4 } }, 3),
				cue("crowd", { id = "lineeast", path = { { 56, 8 }, { 84, 4 }, { 120, 0 } }, pace = 4 }),
				cue("crowd", { id = "linewest", act = "shout" }),
				pause(6),
				{ kind = "raid" },
				{ kind = "wear", wear = "own", tool = "none" },
				Kit.bound(nil)
			),
			[5] = steps(
				message("Jehovah-nissi", "The stones are still warm from the day. Nobody says much. Everybody saw the hill."),
				pause(8)
			),
		},
	},
} :: { [string]: any }
