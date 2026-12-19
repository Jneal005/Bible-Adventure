--!strict
-- How episode 17 (EXO 3:1-4:23, 4:27-31) is acted out. First the player is an
-- added young shepherd of Jethro's, who helps Moses take the flock to Horeb. From
-- EXO 3:2 to 4:17 the player is Moses, who was alone there, and says only what the
-- Bible gives him to say. God is not drawn: there is the fire in the bush, as the
-- text has it, and his words. Each sign is done at his word and by nothing else.

local Kit = require("../StageKit")
local Midian = require("../Midian")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps, scene = Kit.cue, Kit.pause, Kit.steps, Kit.scene
local ME, MOSES = "the young shepherd", "Moses"
local M, B = "midian", "bondage"
local BUSH, HOLY = Midian.BUSH, Midian.HOLY

local function look(land: string, x: number, z: number, high: number?, aside: number?, seconds: number?): any
	return cue("look", { aside = aside or 12, at = { x, z }, high = high or 1.2, land = land, seconds = seconds or 2 })
end
local function go(id: string, path: { { number } }, pace: number?, more: any?): any
	local made = cue("go", { id = id, path = path, pace = pace or 1.4 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function change(id: string, who: string): any
	return cue("change", { id = id, who = who })
end
local function wear(changes: any?, tool: string?): any
	return { kind = "wear", wear = "own", change = changes, tool = tool }
end
local function hold(on: boolean): any
	return { kind = "hold", on = on }
end
local function ground(): any -- "Moses hid his face" (EXO 3:6)
	return look(M, HOLY[1] - 1.4, HOLY[2] + 1.6, 0, 0, 2.5)
end

local HOME = with(
	one(M, "Reuel", "jethro", { -48.6, 51.8 }, { face = { -46, 47 }, says = says("The grass is gone for a day's walk round. You will have to go far.", "Bring the goats home with all their legs.") }),
	one(M, "Zipporah", "zipporah", { -56.4, 52.4 }, { face = { -53, 53 } })
)
local SETTING_OUT = with(
	HOME,
	one(M, "MosesMidian", "moses", { -41, 44 }, { face = { -46, 46 }, says = says("Keep them close to you. They know your step.") }),
	flock(M, "sheep", "flocka", { -38, 53 }, 8),
	flock(M, "goat", "flockb", { -36, 50 }, 3)
)
local AT_REST = with(flock(M, "sheep", "flocka", { 8, -12 }, 8), flock(M, "goat", "flockb", { 12, -8 }, 5))
local GOING = with(
	one(M, "Reuel", "jethro", { -50.6, 50.6 }, { face = { -46.6, 49 } }),
	one(M, "MosesMidian", "moses", { -47.6, 49.4 }, { face = { -50.6, 50.6 } }),
	one(M, "Zipporah", "zipporah", { -51, 46.8 }, { face = { -47, 46 } }),
	one(M, "HebBoy", "son1", { -50, 46 }, { face = { -46, 46 } }), -- "his sons" (EXO 4:20)
	one(M, "MosesSmall", "son2", { -50.4, 45 }, { face = { -46, 46 } }),
	one(M, "donkey", "donkey1", { -42.4, 42.4 }, { face = { -40, 40 } }),
	flock(M, "sheep", "flocka", { -36, 56 }, 5)
)
local MEETING = with( -- EXO 4:27
	one(M, "MosesMidian", "moses", { 21.4, -23 }, { face = { 30, -30 } }),
	one(M, "donkeyfamily", "donkey1", { 16, -15 }, { graze = true }),
	one(M, "Aaron", "aaron", { 33, -33 }, { path = { { 22.6, -24.2 } }, pace = 1.7, face = { 21.4, -23 } })
)
local ELDERS = {}
for k, who in { "HebMan3", "HebMan1", "HebWoman2", "HebMan4", "HebMan2", "HebWoman1", "HebMan3", "HebGirl", "HebMan1", "HebBoy", "HebWoman1", "HebMan4" } do
	ELDERS[k] = one(B, who, "elder" .. k, { -4 + (k - 1) % 6 * 1.7 + (k // 7) * 0.8, 21 + (k - 1) // 6 * 1.7 }, { face = { 0.8, 16 } })
end
local GATHERED = with(
	ELDERS,
	one(B, "Aaron", "aaron", { -0.2, 16.8 }, { face = { 1, 21 } }),
	one(B, "MosesMidian", "moses", { 1.6, 16.2 }, { face = { 1, 21 } })
)

return {
	s1_flock = {
		place = "midiancamp",
		as = ME,
		wear = "own",
		land = M,
		dark = true,
		around = "flock",
		cast = SETTING_OUT,
		when = {
			["EXO 3:1"] = { go("moses", { { 24, -24 } }, 1.1), look(M, 60, -60, 30, 10, 4) },
		},
		beats = {
			[1] = steps(
				cue("wake", { seconds = 3 }),
				message("The tents of Jethro", "Years have gone by in Midian. You are a young shepherd here, and you keep the flock with Moses. This person is added to the story."),
				pause(5)
			),
			[2] = steps(
				look(M, -38, 48, 0.8, 12, 2),
				cue("follow", { id = "flock", group = true }),
				go("moses", { { -24, 22 }, { -2, -4 } }, 1.5, { face = { 4, -10 } }),
				goal("Where there is grass", nil, { walkTo("Lead the flock out across the desert after Moses, to the rock pool", "rockpool", M, { 0, -6 }, 5) }),
				cue("settle", { at = { 6, -12 }, room = 4 }),
				goal("Water", { "rockpool" }, { part("Clear the stones out of the pool, so that they can drink", "do:poolclear") }),
				cue("people", { cast = with(one(M, "goat", "stray1", { 30, -8 }, { graze = true }), one(M, "goat", "stray2", { 9, -33 }, { graze = true })) }),
				message("Two are missing", "Two of the goats have gone up among the rocks, as goats do."),
				goal("Off the cliffs", { "strays" }, { all("Find both goats and turn them back", { "do:strayeast", "do:straynorth" }) }),
				cue("follow", { id = "stray", group = true }),
				go("moses", { { 16, -18 } }, 1.4, { face = { 40, -38 } }),
				goal("The foot of the mountain", nil, { walkTo("Bring them back to Moses, below the mountain", "horebbelow", M, { 14, -16 }, 5) }),
				cue("settle", { at = { 10, -12 }, room = 5 })
			),
		},
	},

	s2_bush = {
		place = "horebfoot",
		as = MOSES,
		wear = "own",
		tool = "staff",
		land = M,
		dark = true,
		light = "sunset",
		around = "hush",
		show = { "midian_bushfire" },
		cast = AT_REST,
		replies = { ["EXO 3:3"] = 4, ["EXO 3:4"] = 30 },
		when = {
			["EXO 3:2"] = { look(M, BUSH[1], BUSH[2], 1.6, 10, 3) },
			["EXO 3:4"] = { look(M, BUSH[1], BUSH[2], 1.4, 12, 2) },
			["EXO 3:6"] = { ground() },
		},
		before = {
			["EXO 3:5"] = steps(hold(true)),
		},
		beats = {
			[1] = steps(
				cue("wake", { seconds = 3 }),
				message("You are Moses", "The young shepherd stays below with the flock. From here you walk in Moses' place, alone, and say only what the Bible gives him to say."),
				pause(7)
			),
			[3] = steps(
				pause(1),
				goal("This great sight", nil, { walkTo("Turn aside, and go up toward the bush", "bushnear", M, HOLY, 1.8) }),
				message("Still green", "Fire is in every branch of it, and not one leaf has curled.")
			),
			[6] = steps(
				cue("show", { set = "midian_holy", fade = 3 }),
				goal("Holy ground", { "shoes" }, { part("Put off thy shoes", "do:shoesoff") }),
				wear({ unshod = true }, "staff"),
				pause(2)
			),
			[8] = steps(ground(), cue("light", { light = "dim", fade = 4, seconds = 4 })),
		},
	},

	s3_send = {
		place = "holyground",
		as = MOSES,
		wear = "own",
		change = { unshod = true },
		tool = "staff",
		land = M,
		hold = true,
		light = "dim",
		around = "hush",
		show = { "midian_bushfire", "midian_holy" },
		done = { "shoes" },
		cast = AT_REST,
		replies = { ["EXO 3:11"] = 6, ["EXO 3:13"] = 6 },
		when = {
			["EXO 3:8"] = { look(M, -60, 20, 4, 0, 5), cue("light", { light = "evening", fade = 6 }) }, -- out over the wide land
			["EXO 3:11"] = { ground() },
			["EXO 3:12"] = { look(M, 62, -60, 12, 18, 4) }, -- "upon this mountain"
			["EXO 3:13"] = { ground() },
			["EXO 3:14"] = { look(M, BUSH[1], BUSH[2], 2.4, 16, 3), cue("great", { ref = "EXO 3:14", first = 6, last = 10, wait = 1.5, seconds = 0 }) },
			["EXO 3:16"] = { cue("great", {}), look(M, -60, 20, 3, 0, 4) },
			["EXO 3:20"] = { look(M, BUSH[1], BUSH[2], 1.4, 14, 3) },
		},
		beats = {},
	},

	s4_signs = {
		place = "holyground",
		as = MOSES,
		wear = "own",
		change = { unshod = true },
		tool = "staff",
		land = M,
		hold = true,
		light = "evening",
		around = "hush",
		show = { "midian_bushfire", "midian_holy" },
		done = { "shoes" },
		cast = AT_REST,
		replies = { ["EXO 4:1"] = 6, ["EXO 4:2"] = 16, ["EXO 4:10"] = 7, ["EXO 4:13"] = 4 },
		when = {
			["EXO 4:1"] = { look(M, BUSH[1], BUSH[2], 1.4, 14, 2) },
			["EXO 4:10"] = { ground() },
			["EXO 4:11"] = { look(M, BUSH[1], BUSH[2], 1.4, 14, 3) },
			["EXO 4:14"] = { cue("light", { light = "dim", fade = 3 }) },
			["EXO 4:16"] = { cue("light", { light = "evening", fade = 5 }) },
		},
		before = {
			["EXO 4:4"] = steps(
				goal("As you were told", { "rodcast" }, { part("Cast the rod on the ground", "do:rodcast") }),
				wear({ unshod = true }, "none"),
				cue("people", { cast = with(one(M, "serpentrod", "serpent", Midian.ROD, { face = { HOLY[1], HOLY[2] } })) }),
				look(M, Midian.ROD[1], Midian.ROD[2], 0.2, 14, 1.2),
				hold(false),
				goal("Away from it", nil, { walkTo("Get back from it", "rodflee", M, { 37, -33 }, 2.6) })
			),
			["EXO 4:5"] = steps(
				goal("As you were told", { "rodtake" }, { part("Go back, and take it by the tail", "do:rodtake") }),
				go("serpent", { { Midian.ROD[1], Midian.ROD[2] + 0.1 } }, 2, { gone = true }),
				wear({ unshod = true }, "staff"),
				hold(true)
			),
			["EXO 4:7"] = steps(
				goal("As you were told", { "handin" }, { part("Put your hand inside your cloak, and take it out", "do:handin") }),
				wear({ unshod = true, hand = "white" }, "none"),
				look(M, 26, -54, 0.9, 0, 2), -- side on, so that the hand is seen
				message("Your hand", "It is as white as snow."),
				pause(4)
			),
			["EXO 4:8"] = steps(
				goal("As you were told", { "handout" }, { part("Put your hand in again, and take it out", "do:handout") }),
				wear({ unshod = true }, "none"),
				message("Your hand", "It is like the rest of your skin again."),
				pause(4)
			),
		},
		beats = {
			[2] = steps(message("A rod", "It is wood again, dry and smooth, the same one you have leaned on for years."), pause(5)),
			[4] = steps(wear({ unshod = true }, "staff"), look(M, BUSH[1], BUSH[2], 1.4, 14, 2)),
		},
	},

	s5_return = {
		place = "midiancamp",
		as = ME,
		wear = "own",
		land = M,
		dark = true,
		plain = true,
		around = "flock",
		cast = GOING,
		when = {
			["EXO 4:18"] = { look(M, -49, 50, 1.3, 12, 3) },
			["EXO 4:20"] = {
				cue("people", { cast = { one(M, "donkeyfamily", "donkey1", { -42.4, 42.4 }, { face = { -40, 40 } }), one(M, "MosesMidian", "moses", { -40.6, 43.8 }, { face = { -40, 40 } }) } }),
				go("zipporah", { { -51, 46.8 } }, 1, { gone = true }),
				go("son", { { -50, 46 } }, 1, { group = true, gone = true, apart = 0 }),
				look(M, -42.4, 42.4, 1.2, 12, 2),
			},
			["EXO 4:21"] = { look(M, -6, 4, 1.4, 10, 3) },
			["EXO 4:27"] = { look(M, 22, -23.6, 1.3, 12, 3) },
			["EXO 4:29"] = { look(B, 1, 20, 1.3, 12, 2) },
			["EXO 4:30"] = { look(B, 0.6, 16.4, 1.4, 12, 2) },
			["EXO 4:31"] = { cue("bow", { id = "elder", times = 2 }), look(B, 1, 20, 1, 12, 2) },
		},
		before = {
			["EXO 4:18"] = steps(
				cue("wake", { seconds = 3 }),
				message("You are the young shepherd again", "You and the flock are home at the tents of Jethro, and Moses has gone straight to speak with him."),
				pause(6)
			),
			["EXO 4:20"] = steps(
				goal("For the road", { "riding" }, {
					part("Tie a water skin on the donkey", "do:rideskin"),
					part("Tie a rolled tent cloth on it", "do:rideroll"),
				}),
				change("donkey1", "donkeyload"),
				pause(2)
			),
			["EXO 4:27"] = steps(
				cue("sleep", { seconds = 2 }),
				{ kind = "wear", wear = nil },
				hold(true),
				scene(MEETING, "horebmeet", "bright", "hush"),
				message("At the mountain", "You are not there. This is what was told afterward."),
				pause(4)
			),
			["EXO 4:29"] = scene(GATHERED, "eldersmeet", "evening", "hush"),
		},
		beats = {
			[2] = steps(pause(1)),
			[4] = steps(
				go("moses", { { -34, 32 }, { -24, 12 }, { -4, 2 }, { 30, 10 } }, 1.3),
				go("donkey", { { -35.6, 34 }, { -25, 14 }, { -6, 3 }, { 28, 10.4 } }, 1.25),
				goal("As far as the edge", nil, { walkTo("Walk with them to the edge of the pasture", "campedge", M, { -27, 18 }, 4) }),
				message("The road to Egypt", "They grow small on the road. The flock is in your hands now.")
			),
		},
	},
} :: { [string]: any }
