--!strict
-- How episode 23 (NUM 13-14, 20:1-13, 21:4-9) is acted out. The player is Caleb
-- while the land is searched, and says nothing but his words in the verses. From
-- NUM 13:26 the player is an added young Israelite of Judah, who grows up in the
-- wilderness (14:31). The glory of the LORD is only light over the tabernacle. The
-- battle of 14:45 is not shown, nor any death; the bitten are seen lying down, and
-- those who look at the serpent of brass get up.

local Kit = require("../StageKit")
local Edomway = require("../Edomway")
local Eshcol = require("../Eshcol")
local Kadesh = require("../Kadesh")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut, change = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut, Kit.change
local YOUNG = "the young Israelite"
local E, K, W = "eshcol", "kadesh", "edomway"
local SMALL = 0.8
local function wear(outfit: string, small: any): any
	return { kind = "wear", wear = outfit, small = small }
end
local function bite(more: any?): any
	return cue("bite", more)
end
local function company(id: string, land: string, at: { number }, face: { number }, count: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.4, seed = 11 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

-- The twelve, in the order of NUM 13:4-15. The player stands in Caleb's place.
local TWELVE = { "Shammua", "Shaphat", "Caleb", "Igal", "Oshea", "Palti", "Gaddiel", "Gaddi", "Ammiel", "Sethur", "Nahbi", "Geuel" }
local function rowAt(i: number): number
	return -8.6 + (i - 1) * 1.5
end
local ROW, CALLED = {}, {} :: { [string]: { any } }
for i, who in TWELVE do
	if who ~= "Caleb" then
		table.insert(ROW, one(K, who, "spy" .. i, { 39, rowAt(i) }, { face = { 30, 0 } }))
		CALLED["NUM 13:" .. i + 3] = { go("spy" .. i, { { 36, rowAt(i) } }, 1.6, { face = { 30, 0 } }) }
	end
end
local HIS = { 36, rowAt(3) }
CALLED["NUM 13:17"] = { look(K, 34, -52, 5, 10, 3) }

-- The hill country ------------------------------------------------------------------
local FRIENDS = with(
	one(E, "Oshea", "mate1", { 6, 57.6 }, { follow = 1 }),
	one(E, "SpyMan", "bearer", { 2.4, 58 }, { follow = 2 }),
	one(E, "Palti", "mate3", { 4, 59.4 }, { follow = 3 })
)
local function giant(who: string, id: string, at: { number }): any
	return one(E, who, id, at, { face = { -30, -20 }, scale = 1.62 })
end
local HEBRON = with(
	giant("AnakSon1", "anak1", { -50, -30 }),
	giant("AnakSon2", "anak2", { -50.6, -26.4 }),
	giant("AnakSon1", "anak3", { -49.6, -33.8 }),
	one(E, "CanaanMan1", "guard1", { -48, -28 }, { face = { -30, -20 } }),
	one(E, "CanaanMan2", "guard2", { -48, -31.8 }, { face = { -30, -20 } }),
	one(E, "CanaanWoman", "gatewoman", { -44, -22 }, { path = { { -44, -22 }, { -52, -20 }, { -46, -34 } }, loop = true, pace = 1 }),
	flock(E, "goat", "townflock", { -38, -40 }, 4)
)
local VINEYARD = with(
	one(E, "SpyMan", "bearer", { 67, -12.4 }, { face = { 70, -10 } }),
	one(E, "Oshea", "mate1", { 66.6, -3 }, { follow = 1 }),
	one(E, "Palti", "mate3", { 64, 1 }, { follow = 2 }),
	one(E, "Shammua", "wait1", { Eshcol.MEET[1] - 2.6, Eshcol.MEET[2] - 1 }, { face = { 20, 30 } }),
	one(E, "Gaddiel", "wait2", { Eshcol.MEET[1] - 1.4, Eshcol.MEET[2] + 2.6 }, { face = { 20, 30 } }),
	one(E, "Nahbi", "wait3", { Eshcol.MEET[1] - 4, Eshcol.MEET[2] + 1.4 }, { face = { 20, 30 } })
)

-- The camp at Kadesh ------------------------------------------------------------------
local function kin(land: string, at: { { number } }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebMan1", "kin1", at[1], { face = face, says = words }),
		one(land, "HebWoman1", "kin2", at[2], { face = face }),
		one(land, "HebGirl", "kin3", at[3], { face = face })
	)
end
local BACK = {} -- the twelve, coming in from the north
for i, who in TWELVE do
	table.insert(BACK, one(K, who, "spy" .. i, { 46 + (i % 3) * 1.4, -22 - i * 1.3 }, { face = { 36, 0 } }))
end
local PLACES = { { 34.6, -3.6 }, { 35.8, -5 }, { 35, 1.2 }, { 36.8, -3.4 }, { 33.8, 1.4 }, { 37, -6.4 }, { 38.4, -4.8 }, { 38.4, -2.6 }, { 39.8, -6.2 }, { 40, -3.6 }, { 41, -5 }, { 39.4, -8 } }
local COME_IN = {}
for i in TWELVE do
	COME_IN[i] = go("spy" .. i, { { 44 + i % 3, -14 }, PLACES[i] }, 2.6, { face = { 30, 0 }, wait = i * 0.3 })
end
local LEADERS = with(
	one(K, "MosesOld", "moses", { 29, -0.6 }, { face = { 40, 0 } }),
	one(K, "Aaron", "aaron", { 29.4, -2.6 }, { face = { 40, 0 } })
)
local HOME = with(
	kin(K, { { 45, 9 }, { 44.6, 10.6 }, { 42, 10.8 } }, { 32, 0 }, says("Can you see them? Can you see what they are carrying?")),
	one(K, "HebMan2", "near1", { 40, 11 }, { face = { 32, 0 }, says = says("Forty days. My wife had stopped setting his bowl.") })
)
local IN_COUNCIL = {}
for i, who in TWELVE do
	table.insert(IN_COUNCIL, one(K, who, "spy" .. i, PLACES[i], { face = if i == 3 or i == 5 then { 46, 6 } else { 30, 0 } }))
end
local NIGHT = with(
	LEADERS,
	IN_COUNCIL,
	kin(K, { { 45, 9 }, { 44.6, 10.6 }, { 43, 11.4 } }, { 32, 0 }),
	one(K, "HebMan2", "near1", { 40.6, 9.6 }, { face = { 33, 2 }, says = says("Back to Egypt! Who is with me?") }),
	one(K, "HebMan4", "near2", { 36, 9 }, { face = { 33, 2 }, says = says("They will take our children. Our children!") }),
	one(K, "HebWoman2", "near3", { 46.6, 5 }, { face = { 33, 2 }, says = says("I cannot stop crying. I have been crying since it got dark.") })
)
local ISRAEL = company("israel", K, { 53, 2 }, { 32, 0 }, 90)
local BEFORE_LORD = with(
	one(K, "MosesOld", "moses", { 25.6, 0.4 }, { face = { 0, 0 } }),
	one(K, "Aaron", "aaron", { 27, -1.6 }, { face = { 0, 0 } }),
	kin(K, { { 45, 9 }, { 44.6, 10.6 }, { 43, 11.4 } }, { 24, 0 })
)
local MORNING = with(
	one(K, "MosesOld", "moses", { 28, 1 }, { face = { 44, -16 } }),
	one(K, "Aaron", "aaron", { 27.4, -1.6 }, { face = { 44, -16 } }),
	one(K, "Oshea", "spy5", { 30, 3.4 }, { face = { 44, -16 } }),
	one(K, "Caleb", "spy3", { 30.6, -3 }, { face = { 44, -16 } }),
	kin(K, { { 43.6, 23.4 }, { 45, 24 }, { 44.4, 25.6 } }, { 44, -10 }, says("Stay here. We are staying here.")),
	one(K, "HebMan2", "back1", { 46, -21.4 }, { face = { 44, 0 } }),
	one(K, "HebMan4", "back2", { 37, -23.4 }, { face = { 44, 0 }, lies = nil })
)
local MARCH = { { 44, -14 }, { 44, -30 }, { 44, -44 }, { 44, -58 } }

-- The wandering, and the waters of Meribah ------------------------------------------------
local function walkers(land: string, at: { number }, to: { { number } }): { any }
	return with(
		one(land, "HebMan1", "kin1", { at[1] - 1.6, at[2] + 1.6 }, { follow = 1 }),
		one(land, "HebWoman1", "kin2", { at[1] - 2.4, at[2] }, { follow = 2 }),
		one(land, "donkeyload", "kindonkey", { at[1] + 2, at[2] - 2 }, { path = to, pace = 1.5 })
	)
end
local function aged(at: { number }, beside: { number }, face: { number }): { any }
	return with(
		one(K, "MosesAged", "moses", at, { face = face }),
		one(K, "AaronAged", "aaron", beside, { face = face })
	)
end
local GROWN = with( -- nearly forty years on
	one(K, "HebMan3", "kin1", { -40, 48.6 }, { face = { -54, 36 }, says = says("I have dreamed of water three nights running.") }),
	one(K, "HebWoman2", "kin2", { -39.6, 46 }, { face = { -54, 36 } }),
	one(K, "HebBoy", "kin3", { -41, 49.6 }, { face = { -54, 36 } }),
	one(K, "HebMan2", "near1", { -45.4, 48.8 }, { face = { -50, 38 }, says = says("Not a fig, not a vine. Not even water!") }),
	flock(K, "sheep", "flock", { -33.4, 38.4 }, 6),
	one(K, "donkey", "donkey1", { -37, 33 }, { face = { -36, 36 } })
)
local AT_ROCK = company("israel", K, { -38, 52 }, { -54, 36 }, 60, { herds = 0.1 })
local STRIKE = steps(change("moses", "MosesAgedUp"), pause(0.9), cue("hear", { sound = "hammer" }), change("moses", "MosesAged"))

-- The serpents -------------------------------------------------------------------------
local CAMP = with(
	one(W, "MosesAged", "moses", { -3, 3 }, { face = { 8, 12 } }),
	one(W, "HebWoman2", "kin2", { 20.6, 13 }, { face = { 18, 8 }, says = says("Keep the little ones off the ground!") }),
	one(W, "HebBoy", "smallboy", { 18.4, 7.2 }, { face = { 12, 14 } }),
	one(W, "HebMan2", "near1", { 7, 19 }, { face = { 0, 4 }, says = says("This road goes nowhere. It only goes round.") }),
	one(W, "HebWoman1", "near2", { -10, 12 }, { face = { 0, 4 }, says = says("The same bread. Every day, the same bread.") })
)
local SNAKES = {}
for i, at in { { 14, 10 }, { 8, 8 }, { -2, 14 }, { -10, 4 }, { 2, -6 }, { 16, 0 }, { -14, 14 }, { 10, 20 }, { 22, 14 } } do
	local x, z = at[1], at[2]
	table.insert(SNAKES, one(W, "serpentfiery", "snake" .. i, at, { path = { { x + 3, z + 1.4 }, { x + 1, z - 3 }, { x - 3, z - 1 }, { x - 1, z + 2.6 } }, loop = true, pace = 1.1 + 0.1 * (i % 3) }))
end
local BITTEN = {}
for i, at in Edomway.BITTEN do
	table.insert(BITTEN, one(W, ({ "HebWoman1", "HebMan4", "HebOld", "HebGirl" })[i], "bitten" .. i, at, { face = { at[1] * 2 + 1, at[2] * 2 }, lies = -1 }))
end
table.insert(BITTEN, one(W, "MidDaughter4", "mother", { -6.4, -7 }, { face = { -5, -8 } }))

return {
	s1_send = {
		place = "kadroll",
		as = "Caleb",
		wear = "caleb",
		land = K,
		dark = true,
		rise = true,
		plain = true,
		around = "camp",
		show = { "kadesh_cloud" },
		cast = with(LEADERS, ROW),
		crowds = { ISRAEL },
		when = CALLED,
		before = {
			["NUM 13:7"] = steps(goal("Your name", nil, { walkTo("Moses has called your name. Step forward", "kadstep", K, HIS, 1.3) })),
		},
		beats = {
			[3] = steps(
				message("Twelve men, one from each tribe", "You are Caleb, of the tribe of Judah. In the crowd the twelve families are already counting the days."),
				pause(2)
			),
		},
	},

	s2_search = {
		place = "eshsouth",
		as = "Caleb",
		wear = "caleb",
		land = E,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		show = { "eshcol_cluster", "eshcol_gathered" },
		cast = with(FRIENDS, HEBRON),
		when = {
			["NUM 13:22"] = { look(E, Eshcol.GATE[1], Eshcol.GATE[2], 5, 14, 4) },
		},
		beats = {
			[2] = steps(
				message("Forty days", "Moses gave you questions to answer: the land, its people, their towns. You keep the answers in your journal. Two things can only be learned near the great town in the west."),
				goal("What Moses asked", { "esheasy" }, {
					part("Is the land good or bad? Look at the corn, east of the path", "do:eshland"),
					part("Is it fat or lean? Feel the dug earth, beyond the corn", "do:eshsoil"),
					part("Is there wood in it, or not? Go to the oaks, to the west", "do:eshwood"),
					part("Are the people few or many? Look north from the bare hill", "do:eshmany"),
				}),
				goal("The town on the height", nil, { walkTo("Go to the edge of the tall grass, below the barley", "eshedge", E, { 10, 8 }, 4) }),
				{ kind = "raid", part = "creep", land = E },
				message("Men of the land", "Three men watch this hillside. To crouch, {crouch}. Crouched in the tall grass you are all but unseen. If one sees you, your friends pull you back, and you try again."),
				goal("Strong or weak, tents or walls", { "eshhard" }, {
					walkTo("Go west from one patch of tall grass to the next, to the great rock", "eshrock", E, { -25.4, -9 }, 3.4),
					part("Tents, or strong holds? Look from the rock's north side", "do:eshwalls"),
					part("Are the people strong or weak? Look from its south side", "do:eshanak"),
				}),
				{ kind = "raid" },
				message("The children of Anak", "You have never felt so small. You think about it for a moment. Then you think about who brought you out of Egypt."),
				pause(3),
				cut(VINEYARD, "eshvine", true, nil, "stream", { wear("caleb") })
			),
			[4] = steps(
				goal("The fruit of the land", { "eshfruit" }, {
					part("Pick pomegranates, south along the terrace", "do:eshpomegranate"),
					part("Pick figs, a little farther on", "do:eshfig"),
				}),
				message("Too much for one man", "It will not go in any basket. One of the twelve has cut a staff. He takes one end, and looks at you."),
				goal("Between two, upon a staff", { "eshbearing" }, {
					walkTo("Take one end of the staff, and wade the brook together where it is shallow", "eshford", E, { Eshcol.brook(Eshcol.FORD), Eshcol.FORD }, 4),
					part("Carry it up into the hills, to the south-west, where the others wait", "do:eshset"),
				}),
				pause(3)
			),
		},
	},

	s3_report = {
		place = "kadgate",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = K,
		dark = true,
		rise = true,
		plain = true,
		around = "camp",
		show = { "kadesh_cloud", "kadesh_fruit" },
		cast = with(LEADERS, HOME, BACK),
		crowds = { ISRAEL },
		when = {
			["NUM 13:26"] = COME_IN,
			["NUM 13:27"] = { look(K, 33, 3.4, 1.2, 10, 3) },
			["NUM 13:28"] = { look(K, 38, -4, 1.4, 12, 2) },
			["NUM 13:30"] = { go("spy3", { { 36.6, 4 } }, 2, { face = { 44, 8 } }), look(K, 36.6, 4, 1.5, 8, 2) },
			["NUM 13:31"] = { go("spy3", { PLACES[3] }, 1.4, { face = { 38, -4 } }), look(K, 38, -4, 1.4, 12, 2) },
			["NUM 13:33"] = { cue("crowd", { id = "israel", act = "shout" }) },
			["NUM 14:5"] = { look(K, 29.2, -1.6, 0.8, 10, 2), cue("fall", { id = "moses" }), cue("fall", { id = "aaron" }) },
			["NUM 14:6"] = { look(K, 34.6, 1.4, 1.4, 10, 2) },
			["NUM 14:10"] = { cue("crowd", { id = "israel", act = "shout" }), pause(1.5), show("kadesh_glory", 2), look(K, -8, 0, 7, 10, 3), cue("crowd", { id = "israel", act = "stand" }) },
		},
		before = {
			["NUM 14:1"] = cut(NIGHT, "kadnight", true, "night", "city", {
				cue("crowd", { id = "israel", act = "shout" }),
			}),
		},
		beats = {
			[1] = steps(
				message("They are back!", "You are a child of Judah, and you have pushed to the front of the crowd. From the hills in the north, twelve men are coming."),
				pause(3)
			),
			[6] = steps(
				goal("The whole camp is shouting", { "kadnight" }, {
					{ text = "They want another captain, and Egypt. You can stand still and listen, or walk away to your tent in the south", events = { "near:kadaway", "do:kadlisten" }, near = Kit.near(K, { 43, 26 }, 5) },
				}),
				pause(1)
			),
		},
	},

	s4_forty = {
		place = "kadnight",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = K,
		dark = true,
		rise = true,
		plain = true,
		light = "night",
		around = "hush",
		show = { "kadesh_cloud", "kadesh_glory" },
		cast = BEFORE_LORD,
		crowds = { ISRAEL },
		when = {
			["NUM 14:13"] = { look(K, 25.6, 0.4, 1.4, 10, 2) },
			["NUM 14:25"] = { look(K, -8, 0, 7, 10, 3) },
			["NUM 14:35"] = { hide("kadesh_glory", 4) },
			["NUM 14:39"] = { cue("crowd", { id = "israel", act = "bow" }) },
			["NUM 14:40"] = { cue("crowd", { id = "march", land = K, path = MARCH, pace = 1.5 }), look(K, 44, -50, 4, 14, 3) },
			["NUM 14:44"] = { look(K, 10, 0, 3, 10, 3) },
		},
		before = {
			["NUM 14:40"] = cut(MORNING, "kadhome", true, "dawn", "camp", {
				cue("crowd", { id = "israel", act = "gone" }),
				cue("crowd", company("march", K, { 44, -10 }, { 44, -40 }, 60, { ranks = 5 })),
			}),
		},
		beats = {
			[5] = steps(
				message("They go up without him", "Some of your friends' fathers are in that line. Moses has not moved. Nor has the ark, behind its curtains."),
				goal("Where Moses stays", nil, { walkTo("Do not follow them. Go and stand by Moses, at the gate of the court", "kadstay", K, { 30, 1 }, 3.4) }),
				cue("crowd", { id = "march", act = "gone" }),
				cue("light", { light = "evening", fade = 5 }),
				pause(5),
				cue("crowd", company("broken", K, { 44, -56 }, { 44, -10 }, 40, { loose = 2 })),
				cue("crowd", { id = "broken", land = K, path = { { 44, -56 }, { 42, -34 }, { 48, -14 }, { 58, -4 } }, pace = 3.6 }),
				cue("hear", { sound = "groan" }),
				look(K, 44, -46, 3, 14, 3),
				message("Evening", "They come down running, in twos and threes, with nothing in their hands. Nobody is singing."),
				goal("Water for the tired", { "kadreturn" }, {
					part("Bring water to the man by the path", "do:kadgiveone"),
					part("And to the one sitting in the sand", "do:kadgivetwo"),
				}),
				pause(2)
			),
		},
	},

	s5_meribah = {
		place = "edomroad",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = W,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		cast = walkers(W, { -66, 30 }, { { -50, 27 }, { -30, 28 } }),
		crowds = { company("israel", W, { -78, 28 }, { -40, 28 }, 60, { herds = 0.2 }) },
		pillar = { land = W, at = { -20, 26 }, by = "cloud" },
		when = {
			["NUM 20:5"] = { cue("crowd", { id = "israel", act = "shout" }) },
			["NUM 20:6"] = { cue("fall", { id = "moses" }), cue("fall", { id = "aaron" }), pause(1.5), show("kadesh_glory", 2), look(K, -8, 0, 7, 10, 3) },
			["NUM 20:8"] = { cue("fall", { id = "moses", way = 0 }), cue("fall", { id = "aaron", way = 0 }) },
			["NUM 20:10"] = { look(K, -51, 37.4, 2, 10, 2) },
			["NUM 20:11"] = steps(STRIKE, pause(0.8), STRIKE, cue("shake", { fade = 1.4, size = 0.4 }), show("kadesh_water", 1.2), cue("around", { around = "stream" }), look(K, -53, 37, 2, 10, 2)),
			["NUM 20:12"] = { look(K, -49.6, 38.6, 1.4, 10, 2) },
		},
		before = {
			["NUM 20:6"] = cut(with(aged({ 26, 0.6 }, { 26.6, -1.6 }, { 0, 0 })), "kadgate", true, "evening", "hush", {
				wear("own", false),
				cue("crowd", { id = "israel", act = "gone" }),
			}),
			["NUM 20:9"] = cut(with(GROWN, aged({ -50.4, 38.6 }, { -48.2, 37.4 }, { -44, 46 })), "kadrock", true, nil, "city", {
				wear("own", false),
				hide("kadesh_glory"),
				cue("crowd", AT_ROCK),
			}),
		},
		beats = {
			[1] = steps(
				message("The wilderness", "The camp moves when the cloud moves. This year you still have to run to keep up."),
				cue("crowd", { id = "israel", land = W, path = { { -78, 28 }, { -50, 29 }, { -34, 28 } }, pace = 1.3 }),
				goal("Another road", nil, { walkTo("Follow the cloud, to the east", "edomwalk", W, { -40, 27 }, 8) }),
				cut(walkers("marah", { -72, 4 }, { { -60, 4 }, { -44, 3 } }), "marahroad", true, "sunset", "wayside", {
					wear("own", 0.9),
					cue("crowd", company("israel", "marah", { -76, 10 }, { -40, 4 }, 50, { herds = 0.2 })),
					cue("pillar", { land = "marah", at = { -30, 0 }, by = "fire" }),
				}),
				message("Another year", "You carry the tent poles now. Some who walked beside you are not here any more, and their children are."),
				goal("Another road", nil, { walkTo("Follow the pillar of fire", "marahagain", "marah", { -54, 3 }, 7) }),
				cut(with(
					one("rephidim", "HebMan3", "kin1", { -50.6, 18 }, { face = { -44, 18 } }),
					one("rephidim", "HebWoman1", "kin2", { -49.6, 20.4 }, { face = { -44, 18 } })
				), "sinmorning", true, "dawn", "camp", {
					wear("own", 0.97),
					cue("crowd", { id = "israel", act = "gone" }),
					cue("pillar", {}),
					show("rephidim_mannafirst"),
				}),
				message("Every morning", "The manna is there. It has been there every morning you can remember. You have never planted anything, and you have never gone hungry."),
				pause(8),
				cut(with(GROWN, aged({ -50.4, 41 }, { -48.2, 39.8 }, { -44, 46 })), "kadrock", true, nil, "city", {
					wear("own", false),
					hide("rephidim_mannafirst"),
					show("kadesh_cloud"),
					cue("crowd", AT_ROCK),
					cue("thirst", { from = 0.3, to = 0.12, seconds = 50 }),
				}),
				message("Nearly forty years", "You are grown. There are children now who call you old. And the skins are empty again.")
			),
			[5] = steps(
				goal("Water out of the rock", { "kadwater" }, {
					part("Drink", "do:kaddrink"),
					all("Fill the water skins", { "do:kadskinone", "do:kadskintwo" }),
					part("Water the animals: dip from the stream, and pour it in the trough", "do:kadtrough"),
				}),
				cue("thirst", { to = 1, seconds = 2 }),
				pause(3),
				cue("thirst", {})
			),
		},
	},

	s6_serpent = {
		place = "edomcamp",
		as = YOUNG,
		wear = "own",
		land = W,
		dark = true,
		rise = true,
		plain = true,
		around = "camp",
		cast = CAMP,
		crowds = { company("israel", W, { 10, 32 }, { 0, 6 }, 50) },
		when = {
			["NUM 21:5"] = { cue("crowd", { id = "israel", act = "shout" }), look(W, -3, 3, 1.4, 10, 2) },
			["NUM 21:6"] = { cue("people", { cast = SNAKES, add = true }), cue("around", { around = "hush" }), look(W, 10, 9, 0.3, 8, 2) },
			["NUM 21:7"] = { cue("crowd", { id = "israel", act = "bow" }), look(W, -3, 3, 1.2, 10, 2) },
			["NUM 21:9"] = { cue("hear", { sound = "hammer" }), show("edomway_pole", 1.5) },
		},
		beats = {
			[2] = steps(
				message("In the bedding, under the jars", "Somebody screams, and then somebody else. They are fast, and they are everywhere."),
				goal("Help your neighbours", { "serphelp" }, {
					part("Get the small boy off the ground, by the cart", "do:serpchild"),
					part("Shake out the bedding by the tent in the west", "do:serpbed"),
				}),
				cue("people", { cast = BITTEN, add = true }),
				goal("Help your neighbours", { "serplast" }, { part("An old man has fallen, near the middle of the camp. Help him up", "do:serpold") }),
				cue("hear", { sound = "groan" }),
				show("edomway_remedies"),
				bite({ land = W }),
				message("Your heel", "You did not see it. It burns, and then the burning climbs. The tents lean over, and lean back.")
			),
			[4] = steps(
				bite({ land = W, at = Edomway.POLE, high = Edomway.HIGH, event = "look:brass" }),
				goal("Look, and live", { "serpbitten" }, {
					part("Lift your eyes to the serpent of brass, on the pole in the middle of the camp, and keep them there", "look:brass"),
					{ text = "Herbs and bandages are here too, if you want to try them", events = { "do:serpherb", "do:serpcloth" }, need = 0 },
				}),
				bite({ on = false }),
				cue("around", { around = "camp" }),
				cue("crowd", { id = "israel", act = "stand" }),
				message("It is gone", "You did nothing but look. The ground is still. You can feel your foot, and it is only a foot."),
				goal("Tell the others where to look", { "serppoint" }, {
					part("The woman by the pole", "do:serpone"),
					part("The man with the bitten foot", "do:serptwo"),
					part("The old man", "do:serpthree"),
					part("The girl and her mother, north of the pole", "do:serpfour"),
				}),
				go("snake", { { 0, -30 }, { 0, -52 } }, 2.6, { group = true, gone = true, apart = 0.1 }),
				look(W, 0, 0, Edomway.HIGH, 12, 3),
				pause(5)
			),
		},
	},
} :: { [string]: any }
