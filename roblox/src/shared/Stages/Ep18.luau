--!strict
-- How episode 18 (EXO 5:1-6:13, 7:1-12:42) is acted out. The player is an added
-- young Israelite of the brick-maker's family: never named, never spoken to by
-- God, and no plague comes by anything they do. Pharaoh's court is only watched,
-- for they are not there. Nobody is struck on screen, no hurt person or beast is
-- drawn, the lamb is never seen killed, and the night of EXO 12:29 is kept inside
-- one house, where there is only silence and then a far-off cry.

local Kit = require("../StageKit")
local Plagues = require("../Plagues")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, walks, change, show, hide, cut, bound = Kit.look, Kit.go, Kit.walks, Kit.change, Kit.show, Kit.hide, Kit.cut, Kit.bound
local YOUNG = "the young brick-maker"
local B, P = "bondage", "palace"
local SMALL = 0.88

-- Pharaoh's court.
local COURT = with(
	one(P, "PharaohExodus", "pharaoh", { 25.6, 0, 2.5 }, { face = { 12, 0 } }),
	one(P, "EgGuard", "guard1", { 22, -6 }, { face = { 12, 0 } }),
	one(P, "EgGuard2", "guard2", { 22, 6 }, { face = { 12, 0 } }),
	one(P, "Magician1", "magic1", { 20.6, 3.8 }, { face = { 16, 0 } }),
	one(P, "Magician2", "magic2", { 19.4, 4.8 }, { face = { 16, 0 } }),
	one(P, "EgScribe", "scribe1", { 19.6, -4.4 }, { face = { 16, 0 } })
)
local TWO = with(
	one(P, "MosesOld", "moses", { 16.4, -0.9 }, { face = { 25.6, 0 } }),
	one(P, "AaronRod", "aaron", { 16.2, 0.9 }, { face = { 25.6, 0 } })
)
local function court(cast: any, light: string?, more: { any }?): { any }
	return cut(with(COURT, cast), "courtnear", false, light, "hush", more)
end
local PHARAOH, BEFORE = look(P, 25.6, 0, 2, 10, 2), look(P, 16.4, 0, 1.4, 10, 2)

-- The village.
local MA = with(
	one(B, "MosesOld", "moses", { -3.6, 20.6 }, { face = { -8, 20 } }),
	one(B, "AaronRod", "aaron", { -3.2, 19 }, { face = { -8, 19.6 } })
)
local MOSES = look(B, -3.6, 20.2, 1.4, 12, 2)
local FAMILY = with(
	one(B, "HebMan1", "father", { -18.2, 17.6 }, { face = { -8, 20 }, says = says("Stay where I can see you.", "Your grandfather made bricks for the king before this one.") }),
	one(B, "HebWoman1", "mother", { -5.4, 16.2 }, { face = { -8, 19 }, says = says("Bread first, and then questions.") }),
	one(B, "HebGirl", "sister", { -4.2, 16.6 }, { face = { -5.4, 16.2 } })
)
local HUSHED = with( -- the night of the passover, and the going out
	one(B, "HebMan1", "father", { -14.6, 18.4 }, { face = { -8, 20 }, says = says("Keep hold of me.") }),
	one(B, "HebWoman1", "mother", { -5.4, 16.2 }, { face = { -8, 19 } }),
	one(B, "HebGirl", "sister", { -4.2, 16.6 }, { face = { -5.4, 16.2 } })
)
local NEIGHBOURS = with(
	walks(B, "HebMan3", "near1", { 12, 19 }, { { 2, 20.6 }, { 12, 19 } }, 1, { loop = true }),
	one(B, "HebWoman2", "near2", { 11, 22.6 }, { face = { 13, 22 } }),
	one(B, "HebMan2", "near3", { 12.8, 22 }, { face = { 11, 22.6 } })
)
local LANE = with(FAMILY, NEIGHBOURS)
local function lane(cast: any, place: string?, light: string?, more: { any }?, around: string?): { any }
	return cut(with(LANE, cast), place or "lanemid", true, light, around or "flock", more)
end

local OFFICERS = { "HebMan3", "HebMan4", "HebMan2" } -- "the officers of the children of Israel" (EXO 5:14)
local function officers(land: string, at: (number) -> { number }, face: { number }): { any }
	local list = {}
	for k, who in OFFICERS do
		list[k] = one(land, who, "officer" .. k, at(k), { face = face })
	end
	return list
end
local YARD = with(
	one(B, "Taskmaster1", "task1", { -18.6, -28.4 }, { face = { -14, -34 }, says = says("The same count. The same! Do not talk to me of straw.") }),
	walks(B, "Taskmaster2", "task2", { 0, -24 }, { { 2, -14 }, { -18, -13.6 }, { 0, -24 } }, 1.1, { loop = true, says = says("Faster!") }),
	one(B, "HebMan1", "father", { -16.4, -36 }, { face = { -13, -33 }, says = says("Take whatever they left standing. Roots, anything.") }),
	walks(B, "HebWoman1", "mother", { 22, -8 }, { { 12, -14 }, { -8, -30 }, { 22, -8 } }, 1.4, { loop = true }),
	walks(B, "HebWoman2", "near2", { -26, -6 }, { { -19, -20 }, { -17, -31 }, { -26, -6 } }, 1.4, { loop = true }),
	officers(B, function(k: number): { number }
		return { -4 + k * 1.2, -12.4 }
	end, { -8, -18 })
)
local ROUND = {} -- they close round, and their backs are all that is seen (EXO 5:14)
for k = 0, 9 do
	local a = k * math.pi / 5
	ROUND[k + 1] = one(B, if k % 3 == 0 then "Taskmaster1" elseif k % 3 == 1 then "EgGuard" else "EgGuard2", "ring" .. k, { -2 + math.cos(a) * 5.4, -12.4 + math.sin(a) * 5.4 }, { path = { { -2 + math.cos(a) * 2.5, -12.4 + math.sin(a) * 2.5 } }, pace = 1, face = { -2, -12.4 } })
end

local FROGS = {}
for k = 1, 12 do
	FROGS[k] = one(B, "frog", "frog" .. k, { -22 + k * 3, 18 + k * 7 % 5 }, { graze = true })
end
local HERDS = with(
	flock(B, "sheep", "ours", { 34, 43 }, 7),
	one(B, "ox", "ox1", { 24, 35.8 }, { face = { 20, 37 } }),
	one(B, "ox", "ox2", { 26.6, 38 }, { face = { 20, 37 } }),
	one(B, "donkey", "donkey1", { 16, 37.6 }, { face = { 20, 37 } })
)
local ACROSS = one(B, "EgServant1", "across", { -35.4, 20 }, { face = { -32, 20 } })
local CATTLE = with(
	one(B, "ox", "cattle1", { -46, 2.8 }, { face = { -50, 3 } }),
	one(B, "ox", "cattle2", { -49, 5 }, { face = { -53, 5 } }),
	one(B, "donkey", "cattle3", { -45.6, 5.4 }, { face = { -50, 5 } }),
	one(B, "EgFarmer1", "owner", { -42.6, 5.6 }, { face = { -38, 4 } })
)
local LAMBS = {}
for k, at in Plagues.LAMBS do
	LAMBS[k] = one(B, if k == 2 then "goat" else "sheep", "lamb" .. k, at, { face = { -22, 42 } })
end
local EGYPT = with( -- EXO 12:33, "the Egyptians were urgent upon the people"
	one(B, "EgMaid1", "giver1", { 1, 17.6 }, { face = { -4, 19 } }),
	one(B, "EgFarmer2", "giver2", { 5.4, 22.6 }, { face = { 1, 20 } }),
	one(B, "EgMaid2", "giver3", { 9, 17.4 }, { face = { 5, 19.6 } }),
	one(B, "donkey", "donkey1", { -7.4, 19.2 }, { face = { -2, 19.6 } })
)

local STONES = "The border stones"
local function keep(id: string, text: string, dark: boolean?): any
	return bound({ id = id, land = B, ring = Plagues.GOSHEN, keep = "in", title = STONES, text = text, label = Kit.ADDED, dark = dark })
end
local function quiet(land: string): any -- the great company is gone
	return cue("crowd", { id = "israel", land = land, act = "gone" })
end
local NIGHTLY = { "bondage_home", "bondage_lamps", "bondage_bare" }

return {
	s1_straw = {
		place = "courtnear",
		as = YOUNG,
		small = SMALL,
		land = P,
		dark = true,
		rise = true,
		hold = true,
		plain = true,
		around = "hush",
		show = { "bondage_barley", "bondage_stubble", "bondage_home" },
		cast = with(COURT, TWO),
		when = {
			["EXO 5:1"] = { BEFORE },
			["EXO 5:2"] = { PHARAOH },
			["EXO 5:3"] = { BEFORE },
			["EXO 5:4"] = { PHARAOH },
			["EXO 5:10"] = { look(B, -18.6, -28.4, 1.4, 12, 2) },
			["EXO 5:15"] = { look(P, 16.4, 0, 1.2, 10, 2) },
			["EXO 5:17"] = { PHARAOH },
			["EXO 5:20"] = { look(P, -34.5, -4, 1.4, 10, 2) },
			["EXO 5:22"] = { MOSES },
			["EXO 6:9"] = { MOSES, cue("crowd", { id = "israel", land = B, at = { 9, 21 }, face = { 24, 21 }, pace = 1 }) },
		},
		before = {
			["EXO 5:10"] = cut(YARD, "brickyard", true, nil, "work"),
			["EXO 5:15"] = court(officers(P, function(k: number): { number }
				return { 15 + k % 2, -2.4 + k * 1.2 }
			end, { 25.6, 0 })),
			["EXO 5:20"] = cut(
				with(
					one(P, "MosesOld", "moses", { -34, -5 }, { face = { -32, -1 } }),
					one(P, "AaronRod", "aaron", { -35.6, -5 }, { face = { -33, -1 } }),
					officers(P, function(k: number): { number }
						return { -35.6 + k * 1.1, -1.6 }
					end, { -34.6, -5 })
				),
				"street",
				false,
				nil,
				"city"
			),
			["EXO 5:22"] = lane(one(B, "MosesOld", "moses", { -3.6, 20.6 }, { face = { 6, 14 } }), nil, "evening", nil, "hush"),
			["EXO 6:9"] = cut(with(MA, FAMILY), "lanemid", true, "evening", "hush", { cue("crowd", { id = "israel", land = B, count = 46, long = 1.6, at = { 6, 20.4 }, face = { -3.6, 20 } }) }),
		},
		beats = {
			[2] = steps(message("Pharaoh's court", "You are not there. This is what was said, and what came of it.")),
			[4] = steps(
				message("The young brick-maker", "You are a child of the same family as before, born years later. No straw came today. This person is added to the story."),
				goal("No straw", { "stubble" }, {
					part("Gather stubble from the cut field, and scatter it in the pit", "do:pgtip1"),
					part("Find more by the path to the east", "do:pgtip2"),
					part("Tread it in", "do:pgtread"),
					part("Press as many bricks as you can before dark", "do:pgmould"),
				}),
				cue("light", { light = "sunset", fade = 4, seconds = 3 }),
				message("Sunset", "The taskmaster counts, and counts again. It is not enough. Nobody's is."),
				cue("people", { cast = ROUND, add = true }),
				look(B, -2, -12.4, 1.4, 10, 3),
				pause(3),
				message("The officers", "They call out the men of Israel who were set over the work, and close round them. You cannot see past their backs. Your father turns your face away."),
				look(B, -16, -38, 0.6, 0, 2),
				pause(5)
			),
		},
	},

	s2_court = {
		place = "lanemid",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		plain = true,
		around = "flock",
		show = { "bondage_barley", "bondage_home" },
		cast = with(LANE, MA),
		when = {
			["EXO 7:1"] = { MOSES },
			["EXO 7:10"] = {
				PHARAOH,
				pause(2),
				change("aaron", "Aaron"),
				cue("people", { cast = { one(P, "serpentrod", "serpent1", { 19.4, 0 }, { face = { 25, 0 }, scale = 1.7 }) }, add = true }),
				look(P, 19.4, 0, 0.4, 10, 2),
			},
			["EXO 7:11"] = {
				change("magic2", "Magician1"),
				cue("people", { cast = with(one(P, "serpentrod", "serpent2", { 20.2, 2.4 }, { face = { 18, 0 }, scale = 1.5 }), one(P, "serpentrod", "serpent3", { 18.4, 3 }, { face = { 18, 0 }, scale = 1.5 })), add = true }),
				look(P, 19.6, 2.4, 0.4, 10, 2),
			},
			["EXO 7:12"] = {
				go("serpent1", { { 19.8, 1.6 }, { 18.4, 2.2 }, { 18.2, 0 } }, 1.1, { face = { 25, 0 } }),
				pause(1),
				go("serpent2", { { 20, 1.8 } }, 1, { gone = true }),
				pause(2),
				go("serpent3", { { 18.4, 2.5 } }, 1, { gone = true }),
			},
			["EXO 7:13"] = { PHARAOH },
		},
		before = {
			["EXO 7:10"] = court(TWO),
		},
		beats = {
			[2] = steps(pause(1)),
		},
	},

	s3_blood = {
		place = "lanemid",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		plain = true,
		around = "flock",
		show = { "bondage_barley", "bondage_home", "bondage_well" },
		cast = with(LANE, MA),
		when = {
			["EXO 7:14"] = { MOSES },
			["EXO 7:20"] = { look(B, 55.4, -2, 1, 12, 2), pause(2), show("bondage_blood", 3) },
			["EXO 7:21"] = { look(B, 64, 0, 0.1, 12, 2) },
			["EXO 7:23"] = { go("pharaoh", { { 48, -18 } }, 1.2, { gone = true }), go("court", { { 47, -19 } }, 1.2, { group = true, gone = true }) },
			["EXO 7:24"] = { look(B, 52, 6, 0.6, 12, 2) },
			["EXO 8:1"] = { MOSES },
			["EXO 8:6"] = { cue("around", { around = "frogs" }), show("bondage_frogs", 2), cue("people", { cast = FROGS, add = true }), look(B, 2, 20, 0.2, 10, 2) },
			["EXO 8:12"] = { MOSES },
			["EXO 8:13"] = { cue("around", { around = "flock" }), hide("bondage_frogs", 2), go("frog", { { -8, 20 } }, 1, { group = true, gone = true }), show("bondage_heaps", 1) },
			["EXO 8:16"] = { MOSES },
			["EXO 8:17"] = { look(B, 2, 20, 0.1, 10, 2) },
		},
		before = {
			["EXO 7:20"] = cut(
				with(
					one(B, "PharaohExodus", "pharaoh", { 53, -5 }, { face = { 58, -2 } }),
					one(B, "EgGuard", "court1", { 51.4, -6.4 }, { face = { 58, -2 } }),
					one(B, "EgServant1", "court2", { 51, -4.4 }, { face = { 58, -2 } }),
					one(B, "MosesOld", "moses", { 55.6, -1.2 }, { face = { 62, -1 } }),
					one(B, "AaronRod", "aaron", { 56.2, -2.6 }, { face = { 62, -2 } })
				),
				"brinkred",
				true,
				nil,
				"after"
			),
			["EXO 7:24"] = steps(cue("people", {
				cast = with(
					one(B, "EgFarmer1", "dig1", { 52.4, 3 }, { face = { 53.4, 4 } }),
					one(B, "EgMaid1", "dig2", { 54, 5 }, { face = { 53.2, 4 } }),
					one(B, "EgFarmer3", "dig3", { 51.4, 10 }, { face = { 52.4, 11 } }),
					one(B, "EgBoy", "dig4", { 53, 12 }, { face = { 52.2, 11 } })
				),
				add = true,
			})),
			["EXO 8:1"] = lane(MA, nil, nil, { hide("bondage_blood") }),
			["EXO 8:8"] = steps(goal("Frogs", { "frogchase" }, {
				part("Chase them out of the oven, down the path to the south", "do:pgfrogoven"),
				part("Shake them off your sleeping mat", "do:pgfrogbed"),
				part("Lift them out of the kneading trough", "do:pgfrogtrough"),
			})),
			["EXO 8:16"] = lane(MA, nil, nil, { hide("bondage_heaps") }),
			["EXO 8:18"] = steps(
				message("The dust", "It is on your arms and down your neck, and it is moving."),
				goal("Lice", { "itch" }, { part("Scratch until you can stand still", "do:pgitch") })
			),
		},
		beats = {
			[2] = steps(
				message("Seven days", "Nobody can drink from the river. All along the bank, people are digging."),
				goal("Clean water", { "digging" }, {
					part("Dig in the sand near the river until clear water comes", "do:pgdig"),
					part("Fill a jar, and carry it home to your own door", "do:pgjar"),
				})
			),
			[4] = steps(goal("Upon heaps", { "frogheap" }, { all("Rake the dead frogs in the lane into heaps", { "do:pgheap1", "do:pgheap2", "do:pgheap3" }) })),
			[6] = steps(pause(1)),
		},
	},

	s4_goshen = {
		place = "lanemid",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		plain = true,
		around = "flock",
		show = { "bondage_barley", "bondage_home" },
		cast = with(LANE, MA),
		when = {
			["EXO 8:20"] = { MOSES },
			["EXO 8:24"] = { show("bondage_flies", 1), look(B, -50, 14, 3, 0, 3) },
			["EXO 8:31"] = { cue("around", { around = "flock" }), hide("bondage_flies") },
			["EXO 9:1"] = { MOSES },
			["EXO 9:6"] = { look(B, 30, 41, 0.8, 12, 3) },
			["EXO 9:8"] = { MOSES },
			["EXO 9:10"] = { BEFORE },
			["EXO 9:11"] = { look(P, 20, 4.2, 1.3, 10, 2), go("magic1", { { 12, 6 }, { -6, 8 } }, 1.9, { gone = true }), go("magic2", { { 11, 7 }, { -7, 9 } }, 1.8, { gone = true }) },
			["EXO 9:12"] = { PHARAOH },
			["EXO 9:13"] = { MOSES },
			["EXO 9:23"] = { cue("shake", { fade = 2, size = 0.6, sound = "thunder" }), look(B, -56, 10, 5, 0, 3) },
			["EXO 9:24"] = { cue("hear", { sound = "thunder" }) },
			["EXO 9:26"] = { look(B, -12, 20, 1.2, 0, 4) },
			["EXO 9:28"] = { look(B, -56, 10, 5, 0, 3), cue("hear", { sound = "thunder" }) },
			["EXO 9:33"] = { cue("around", { around = "after" }), hide("bondage_hail", 2), hide("bondage_barley"), show("bondage_smitten"), cue("light", { light = nil, fade = 5 }) },
		},
		before = {
			["EXO 8:25"] = steps(
				keep("swarms", "Past the stones the air is black with flies. On this side there is not one."),
				cue("around", { around = "swarm" }),
				cue("people", { cast = with(ACROSS), add = true }),
				goal("A message to the border", { "errand" }, { part("Go west along the lane to the border stones, and give your father's message to the servant there", "do:pgerrand") }),
				goal("Home", nil, { walkTo("Go back to your own door", "flieshome", B, { -11, 18 }, 3) }),
				bound(nil)
			),
			["EXO 9:1"] = lane(with(MA, HERDS)),
			["EXO 9:10"] = court(TWO),
			["EXO 9:13"] = lane(MA, nil, "dawn"),
			["EXO 9:21"] = steps(
				cut(with(CATTLE, FAMILY), "border", true, nil, "flock"),
				goal("He feared the word", { "beasts" }, {
					part("An Egyptian neighbour wants his cattle under a roof. Cross the stones, and call them", "do:pgbeasts"),
				}),
				cue("follow", { id = "cattle", group = true }),
				goal("Under a roof", nil, { walkTo("Lead them west, to his white house", "hailstore", B, { -73, 4 }, 4) }),
				cue("settle", { at = { -76, 4 }, room = 2 }),
				message("Safe", "He bars the gate behind them, and looks up. \"Home,\" he tells you. \"Run.\""),
				pause(4)
			),
			["EXO 9:23"] = steps(
				cut(FAMILY, "border", true, "storm", "hail", { show("bondage_hail") }),
				keep("hail", "One step farther and it would fall on you. Here the ground is dry.")
			),
		},
		beats = {
			[2] = steps(message("No flies", "You look at your arms, at the bread, at the baby next door. Not one fly. It was never so before."), pause(5)),
			[4] = steps(goal("All alive", { "counting" }, { all("Count your family's animals, behind the houses to the south-east", { "do:pgcount1", "do:pgcount2", "do:pgcount3" }) }), message("Across the stones", "You listen. Egypt's pastures have always been noisy in the evening. Tonight there is nothing."), pause(5)),
			[6] = steps(pause(1)),
			[8] = steps(goal("Where it stopped", nil, { walkTo("Walk up to the border stones, and look", "hailedge", B, { -32, 14 }, 3) }), bound(nil), message("The line", "Ice on that side, beaten corn, a broken tree. On this side, dust. You could draw the line with a stick."), pause(6)),
		},
	},

	s5_locusts = {
		place = "lanemid",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		plain = true,
		around = "flock",
		show = { "bondage_smitten", "bondage_home" },
		cast = with(LANE, MA),
		when = {
			["EXO 10:1"] = { MOSES },
			["EXO 10:3"] = { BEFORE },
			["EXO 10:6"] = { go("moses", { { 4, -0.8 }, { -8, -1 } }, 1.4), go("aaron", { { 4, 0.8 }, { -8, 1 } }, 1.4) },
			["EXO 10:7"] = { look(P, 19.6, -4.4, 1.3, 10, 2) },
			["EXO 10:8"] = { go("moses", { { 16.4, -0.9 } }, 1.9, { face = { 25.6, 0 } }), go("aaron", { { 16.2, 0.9 } }, 1.9, { face = { 25.6, 0 } }), PHARAOH },
			["EXO 10:11"] = { go("moses", { { -8, -1 } }, 1.9, { gone = true }), go("aaron", { { -8, 1 } }, 1.9, { gone = true }) },
			["EXO 10:13"] = { cue("light", { light = "storm", fade = 4 }), look(B, -56, 10, 4, 0, 3) },
			["EXO 10:14"] = { cue("around", { around = "locusts" }), show("bondage_locusts", 2) },
			["EXO 10:15"] = { hide("bondage_smitten"), show("bondage_bare"), look(B, -50, 14, 1, 0, 3) },
			["EXO 10:19"] = { cue("around", { around = "after" }), hide("bondage_locusts", 3), cue("light", { light = nil, fade = 5 }), look(B, 50, 10, 6, 0, 4) },
			["EXO 10:21"] = { MOSES },
			["EXO 10:22"] = { cue("light", { light = "night", fade = 5 }), show("bondage_darkness", 4), look(B, -50, 14, 3, 0, 4) },
			["EXO 10:23"] = { show("bondage_lamps", 2), look(B, 4, 20, 1.4, 12, 3) },
			["EXO 10:24"] = { PHARAOH },
			["EXO 10:25"] = { BEFORE },
			["EXO 10:28"] = { PHARAOH },
			["EXO 10:29"] = { BEFORE },
		},
		before = {
			["EXO 10:3"] = court(TWO),
			["EXO 10:12"] = cut(with(FAMILY), "border", true, nil, "flock"),
			["EXO 10:21"] = lane(MA),
			["EXO 10:24"] = court(with(TWO), "night"),
		},
		beats = {
			[2] = steps(
				keep("locusts", "Not a blade is left on that side. You do not want to walk on it."),
				goal("Every green thing", nil, { walkTo("Go to the stones, and look over", "locustedge", B, { -32, 14 }, 3) }),
				message("What was left", "Yesterday there was still grass between the beaten rows. Today the earth is as bare as a floor."),
				pause(5),
				bound(nil)
			),
			[4] = steps(
				cut(LANE, "lanewest", true, "night", "camp"),
				keep("darkness", "Beyond the stones there is nothing to see at all, not even your own hand. You can only turn back.", true),
				goal("Three days of it", nil, { { text = "There is light in the houses of Goshen. Go west, to the border stones, and see", events = { "edge:darkness" } } }),
				goal("Back to the light", nil, { walkTo("Go back to the lamps in the lane", "lightagain", B, { -12, 19 }, 4) }),
				bound(nil)
			),
		},
	},

	s6_passover = {
		place = "lanemid",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		plain = true,
		around = "flock",
		show = { "bondage_bare", "bondage_home", "bondage_hearth" },
		cast = with(LANE, MA),
		when = {
			["EXO 11:1"] = { MOSES },
			["EXO 11:4"] = { BEFORE },
			["EXO 11:7"] = { PHARAOH },
			["EXO 11:8"] = { BEFORE, pause(3), go("moses", { { 4, -0.8 }, { -8, -1 } }, 2, { gone = true }), go("aaron", { { 4, 0.8 }, { -8, 1 } }, 1.9, { gone = true }) },
			["EXO 12:1"] = { MOSES },
			["EXO 12:15"] = { MOSES },
			["EXO 12:21"] = { MOSES },
			["EXO 12:27"] = { pause(3), cue("crowd", { id = "israel", act = "bow" }), look(B, 8, 20.4, 0.8, 8, 2) },
		},
		before = {
			["EXO 11:4"] = court(TWO),
			["EXO 12:1"] = lane(MA),
			["EXO 12:15"] = lane(MA, nil, "evening"),
			["EXO 12:21"] = cut(with(MA, FAMILY), "lanemid", true, nil, "hush", { cue("crowd", { id = "israel", land = B, count = 60, long = 1.7, at = { 8, 20.4 }, face = { -3.6, 20 } }) }),
		},
		beats = {
			[3] = steps(
				cut(with(LAMBS, one(B, "HebMan1", "father", { -19.4, 43.8 }, { face = { -21, 40 }, says = says("Look at every one of them twice.") })), "foldgate", true, nil, "flock"),
				message("The tenth day", "Your father sends you to the fold. It must be a male of the first year, with nothing wrong with it (Exodus 12:5)."),
				goal("Without blemish", { "lambs" }, {
					part("Look at the lambs, and choose the one that is right", "do:pglamb"),
					{ text = "If you like: look the others over first", events = { "do:pglame1", "do:pglame2", "do:pglame3" }, need = 0 },
				}),
				cue("follow", { id = "lamb4" }),
				goal("Kept up", nil, { walkTo("Bring it home, north to the lane", "lambhome", B, { -10, 18.4 }, 3) }),
				message("Four days", "It sleeps beside your mat until the fourteenth day, and your sister has given it a name. Then your father takes it away, and you are sent for firewood."),
				pause(7),
				cut(LANE, "homefront", true, "evening", "flock"),
				goal("The fourteenth day", { "supper" }, {
					part("Carry wood from along the lane to the hearth by your door", "do:pgfire"),
					part("Knead the dough, with no leaven in it", "do:pgknead"),
					part("Bake it at once, in the oven down the path to the south", "do:pgbake"),
					part("Pick bitter herbs at the west end of the village, and lay them in the dish", "do:pgdish"),
				}),
				message("Dressed for the road", "Shoes on your feet, a belt round your waist, a staff by the door. Nobody in the house has ever eaten a meal like this.")
			),
			[6] = steps(
				cut(HUSHED, "homefront", true, "sunset", "hush", { quiet(B), show("bondage_passover") }),
				goal("The blood on the door", { "strike" }, {
					part("Dip the hyssop in the bason", "do:pghyssop"),
					all("Strike the two side posts, and the lintel over them", { "do:pgpost1", "do:pgpost2", "do:pglintel" }),
				}),
				goal("Until the morning", { "shut" }, { part("Go in with your family, and shut the door", "do:pgshut") }),
				cue("sleep", { seconds = 2 })
			),
		},
	},

	s7_midnight = {
		place = "passroom",
		as = YOUNG,
		small = SMALL,
		land = B,
		dark = true,
		rise = true,
		hold = true,
		plain = true,
		light = "night",
		around = "none",
		show = NIGHTLY,
		cast = with(
			one(B, "HebMan1", "father", { -1.6, -58.6 }, { face = { -0.2, -58.4 } }),
			one(B, "HebWoman1", "mother", { -0.8, -59.8 }, { face = { -0.2, -58.4 } }),
			one(B, "HebGirl", "sister", { 0.6, -59.7 }, { face = { -0.2, -58.4 } })
		),
		when = {
			["EXO 12:29"] = { look(B, -1.4, -60.6, 1.1, 0, 3) },
			["EXO 12:30"] = { pause(3), cue("hear", { sound = "groan" }) },
			["EXO 12:31"] = { PHARAOH },
			["EXO 12:33"] = { look(B, 3, 19, 1.3, 10, 2) },
			["EXO 12:37"] = { look(B, -24, 20, 1.2, 0, 3) },
		},
		before = {
			["EXO 12:29"] = steps(
				message("Inside", "The door is shut, and the blood is on the other side of it. You eat standing up, in haste, with your shoes on. Nobody speaks."),
				pause(9)
			),
			["EXO 12:31"] = cut(
				with(one(P, "PharaohExodus", "pharaoh", { 25.6, 0, 2.5 }, { face = { 12, 0 } }), TWO),
				"courtnear",
				false,
				"night",
				"none"
			),
			["EXO 12:33"] = cut(with(HUSHED, EGYPT), "homefront", true, "night", "camp", { show("bondage_passover") }),
			["EXO 12:37"] = cut(HUSHED, "marchstart", true, "night", "wayside", {
				cue("crowd", { id = "israel", land = B, count = 130, herds = 0.28, wide = 4, torches = true, loop = true, begun = 70, pace = 1.3, path = { { -33, 20.4 }, { -5, 20.4 }, { -1, 24 }, { -1, 44 }, { -2, 54 }, { -2, 65 } } }),
			}),
		},
		beats = {
			[2] = steps(pause(2)),
			[4] = steps(
				goal("In haste", { "packing", "asking" }, {
					part("Bind up the dough in its trough, and tie it on the donkey", "do:pgpack"),
					all("Ask your Egyptian neighbours in the lane, as Moses said", { "do:pgask1", "do:pgask2", "do:pgask3" }),
				}),
				message("Go", "They want nothing back. They only want you gone before anything else happens.")
			),
			[6] = steps(
				goal("Out of bondage", nil, { walkTo("Walk with them, south out of the village", "marchout", B, { -2, 52 }, 5) }),
				cue("light", { light = "dawn", fade = 8, seconds = 5 }),
				message("Succoth", "You walk all night. When it grows light you look back, and you cannot see one brick of it."),
				pause(7)
			),
		},
	},
} :: { [string]: any }
