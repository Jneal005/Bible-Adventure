--!strict
-- How episode 8 (GEN 14:12-19:29, with passages left out) is acted out. The
-- player is an added servant of Abram's household, and Lot for the escape from
-- Sodom. The night raid (GEN 14:15) is the first fight in the game: nobody is
-- killed on the screen, there is no blood, and it can be done without striking
-- anyone. God is never drawn and the servant never hears him. Which of the three
-- men of GEN 18 is which is not said, because the game takes no side.

local Canaan = require("../Canaan")
local Dan = require("../Dan")
local Kit = require("../StageKit")
local Plain = require("../Plain")

local ADDED, PERIOD = Kit.ADDED, Kit.PERIOD
local cue, pause, steps, scene, says, one, with, flock, goal, part, walkTo, all, message = Kit.cue, Kit.pause, Kit.steps, Kit.scene, Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local ME = "the servant"

-- Scene 1: by night (GEN 14:12-16) --------------------------------------------
local C, D, P = "canaan", "dan", "plain"
local function here(who: string, id: string, at: { number }, more: any?): any
	return one(C, who, id, at, more)
end
local function dan(who: string, id: string, at: { number }, more: any?): any
	return one(D, who, id, at, more)
end
local MUSTER = with(
	here("Abram", "abram", { -32.6, 46.6 }, { face = { -26, 48 } }),
	here("Sarai", "sarai", { -42, 49 }, { face = { -33, 48 } }),
	here("HerdA1", "banda1", { -24.6, 43 }, { face = { -32, 47 }, says = says("Born in his own house, every one of us. We go.") }),
	here("YoungMan", "banda2", { -23, 44.4 }, { face = { -32, 47 } }),
	here("HerdA2", "banda3", { -22.6, 42.6 }, { face = { -32, 47 } }),
	here("YoungMan", "bandb1", { -20, 50 }, { face = { -32, 47 }, says = says("Three hundred and eighteen. I counted the fires.") }),
	here("HerdA2", "bandb2", { -19, 52 }, { face = { -32, 47 } }),
	here("HerdA1", "bandb3", { -21, 52.4 }, { face = { -32, 47 } }),
	here("CampWoman", "woman1", { -38, 56.6 }, { face = { -30, 50 }, says = says("They have a day's start, and carts. Carts are slow.") }),
	here("donkeyload", "donkey1", { -27, 56 }, { face = { -22, 50 } })
)
local CAMP = with(
	dan("KingMan2", "king1", { 3.6, -2.6 }, { face = { 5, -4 } }),
	dan("KingMan1", "king2", { 6.6, -5.6 }, { face = { 5, -4 } }),
	dan("KingMan1", "king3", { 13, 4.6 }, { face = { 14, 3 } }),
	dan("KingMan2", "king4", { 11, -10.4 }, { face = { 12, -9 } }),
	dan("donkey", "donkey1", { 24, -8 }, { graze = true }),
	dan("donkey", "donkey2", { 27, -6 }, { graze = true })
)
local CAPTIVES = {
	dan("Captive1", "bounda1", { -17.6, -29.9 }, { face = { -17, -26 } }),
	dan("Captive2", "bounda2", { -16.3, -29.9 }, { face = { -17, -26 } }),
	dan("Captive3", "boundb1", { -5.2, -37.1 }, { face = { -4, -33 } }),
	dan("Captive1", "boundb2", { -4.3, -37.2 }, { face = { -4, -33 } }),
	dan("CampGirl", "boundb3", { -3.4, -37.1 }, { face = { -4, -33 } }),
	dan("Captive2", "boundb4", { -2.6, -37.2 }, { face = { -4, -33 } }),
	dan("Lot", "lot", { 11, -40.1 }, { face = { 11, -36 } }),
}
local WAITING = {
	dan("Abram", "abram", { -21.4, 57.4 }, { face = { -20, 46 } }),
	dan("HerdA1", "band1", { -15, 58 }, { face = { -18, 46 }, says = says("Go from grass to grass. Stop when he stops.") }),
	dan("HerdA2", "band2", { -13.6, 59.4 }, { face = { -18, 46 } }),
}
local AT_DAWN = with(
	dan("Abram", "abram", { -14, 47 }, { face = { -11, 45 } }),
	dan("Lot", "lot", { -11, 45 }, { face = { -14, 47 } }),
	dan("Captive1", "free1", { -7, 48 }, { face = { -12, 47 }, says = says("I had stopped listening for anybody.") }),
	dan("Captive2", "free2", { -5.4, 47 }, { face = { -10, 47 } }),
	dan("Captive3", "free3", { -6, 50.4 }, { face = { -11, 47 }, says = says("All the way from the Jordan, for us. For us!") }),
	dan("CampGirl", "free4", { -8, 51 }, { path = { { -10, 53 }, { -7, 54 }, { -6, 52 } }, loop = true, pace = 1.8 }),
	dan("HerdA1", "band1", { -17, 50 }, { face = { -12, 46 }, says = says("My legs are shaking. Are yours? Good. Then it was real.") }),
	dan("HerdA2", "band2", { -18, 46 }, { face = { -12, 46 } }),
	dan("donkeyload", "donkey1", { -2, 44 }, { face = { -8, 46 } }),
	dan("donkeyload", "donkey2", { 0, 46.6 }, { face = { -8, 47 } })
)
local RAID: { any } = {
	{ kind = "raid", part = "creep" },
	message("The grass", "To crouch, {crouch}. Go from one patch of tall grass to the next. Crouched in the grass, you are all but unseen. If a watchman sees you, your own people pull you back.", ADDED),
	goal("Come near unseen", { "pebblea" }, {
		walkTo("Creep north, along the tall grass, to the great rock by the camp", "danrock", D, Dan.ROCK, 3.6),
		{ text = "If you need it: a loose stone to throw draws a watchman away", events = { "do:pebble1", "do:pebble2" }, need = 0 },
	}),
	{ kind = "raid" },
	cue("around", { around = "hush" }),
	cue("look", { at = { 6, -6 }, high = 1, land = D, seconds = 2 }),
	message("Wait", "Along the far side of the hollow, something moves. That is the other band.", ADDED),
	pause(5),
	-- He "divided himself against them" (GEN 14:15): the others come from the south.
	cue("people", { cast = with(CAMP, CAPTIVES, flock(D, "HerdA2", "rush", { 8, 34 }, 4), dan("Abram", "abram", { 2, 36 })) }),
	cue("go", { id = "rush", group = true, path = { { 8, 14 }, { 8, -6 } }, pace = 4.2, apart = 0.2, sound = "groan" }),
	cue("go", { id = "abram", path = { { 4, 14 } }, pace = 3.6 }),
	cue("go", { id = "king", group = true, path = { { 10, -24 }, { 20, -50 }, { 24, -70 } }, pace = 4.2, apart = 0.5, wait = 3, gone = true }),
	{ kind = "raid", part = "free" },
	message("Now!", "The camp wakes shouting. The captives are by the carts, and four guards stay with them. Strike and guard with the staff, or go round by the grass. Both ways are good.", ADDED),
	goal("Bring them out", { "captives" }, {
		part("Free the women by the first cart", "do:freeone"),
		part("Free the people by the second cart", "do:freetwo"),
		part("Free Lot, by the third cart", "do:freethree"),
		{ text = "If you need it: a loose stone north of the rock", events = { "do:pebble3" }, need = 0 },
	}),
	{ kind = "raid", part = "rout" },
	cue("light", { light = "dawn", fade = 9 }),
	message("They are running", "The last guards throw down what they carry and go north after the rest. Abram's men go after them, out of sight.", ADDED),
	pause(8),
	{ kind = "raid" },
	scene(AT_DAWN, "danmorning", "day", "camp"),
}

-- Mamre ------------------------------------------------------------------------
local NIGHT = with(
	here("Abram", "abram", { -10, 28 }, { face = { -6, 18 } }),
	here("HerdA1", "herd1", { -41.4, 57 }, { face = { -40, 56 } }),
	here("CampWoman", "woman1", { -38.6, 57 }, { face = { -40, 56 } }),
	flock(C, "sheep", "sheepa", { -28, 62 }, 4)
)
local NEWNAME = with(
	here("Abram", "abram", { -12, 40 }, { face = { -4, 34 } }),
	here("HerdA2", "herd1", { -22.4, 63 }, { face = { -22, 58 } }),
	here("CampWoman2", "woman1", { -39, 58 }, { face = { -40, 56 } }),
	here("CampGirl", "girl", { -44, 53 }, { face = { -40, 54 } }),
	here("Sarai", "sarai", { -46, 47 }, { face = { -40, 50 } }),
	flock(C, "sheep", "sheepa", { -24, 66 }, 5),
	flock(C, "goat", "goata", { -18, 58 }, 3)
)
local GUESTS = { { -30, 56.2 }, { -29.4, 58.2 }, { -31, 59.2 } }
local function men(): { any }
	local list = {}
	for i, at in GUESTS do
		list[i] = here("Stranger", "man" .. i, at, { face = { -38, 52 } })
	end
	return list
end
local TENT_DOOR = { -44, 48 }
local VISIT = with(
	here("Abraham", "abraham", { -41, 49.6 }, { face = { -34, 54 } }),
	here("Sarah", "sarah", TENT_DOOR, { face = { -40, 52 } }),
	here("ox", "calf", { -24, 67 }, { face = { -30, 66 }, scale = 0.6 }),
	flock(C, "ox", "oxen", { -18, 70 }, 3),
	here("CampWoman", "woman1", { -50, 57 }, { face = { -47, 57 }, says = says("Guests, in this heat? Quick, then. Quick!") })
)

-- Sodom (the player is Lot) ------------------------------------------------------
local function city(who: string, id: string, at: { number }, more: any?): any
	return one(P, who, id, at, more)
end
local X, Z = Plain.COURT[1], Plain.COURT[2]
local GATE = with(
	city("Stranger", "man1", { -14, -0.8 }, { path = { { -26, 0 }, { -34.6, 0 } }, pace = 1.2 }),
	city("Stranger", "man2", { -13, 1 }, { path = { { -26, 1.6 }, { -34, 1.8 } }, pace = 1.2 })
)
local FAMILY = {
	city("LotsWife", "wife", { X - 2.4, Z - 2 }, { face = { X, Z + 1 } }),
	city("LotsDaughter1", "daughter1", { X + 2.6, Z - 3 }, { face = { X, Z + 1 } }),
	city("LotsDaughter2", "daughter2", { X + 3.4, Z - 0.4 }, { face = { X, Z + 1 } }),
}
local FEAST = with(FAMILY, city("Stranger", "man1", { X - 0.4, Z + 3 }, { face = { X, Z } }), city("Stranger", "man2", { X + 1.6, Z + 3 }, { face = { X, Z } }))
local SONS = {
	city("SonInLaw1", "son1", { -52, -3 }, { face = { -56, 0 } }),
	city("SonInLaw2", "son2", { -50.4, -2.6 }, { face = { -56, 0 } }),
}
local MORNING = {
	city("Stranger", "man1", { -58.6, 1.2 }, { face = { -62, 2 } }),
	city("Stranger", "man2", { -58.4, 2.8 }, { face = { -62, 2 } }),
	city("LotsWife", "wife", { -58.8, 4.6 }, { face = { -58, 2 } }),
	city("LotsDaughter1", "daughter1", { -57.2, 4.4 }, { face = { -58, 2 } }),
	city("LotsDaughter2", "daughter2", { -57.6, -0.6 }, { face = { -58, 2 } }),
}
local WITHOUT = {
	city("Stranger", "man1", { -25.6, -1 }, { face = { -30, 0 } }),
	city("Stranger", "man2", { -25.8, 1.2 }, { face = { -30, 0 } }),
	city("LotsWife", "wife", { -28, 3.2 }, { face = { -26.6, 0 } }),
	city("LotsDaughter1", "daughter1", { -28, -3 }, { face = { -26.6, 0 } }),
	city("LotsDaughter2", "daughter2", { -26.6, -3.8 }, { face = { -26.6, 0 } }),
}
local IN_ZOAR = { -- "his wife looked back from behind him" (GEN 19:26): she is not with them
	city("LotsDaughter1", "daughter1", { 63.4, 4 }, { face = { 74, 3 } }),
	city("LotsDaughter2", "daughter2", { 63, 0.2 }, { face = { 74, 1 } }),
}

local function tally(number: number?): any
	return { cue = "tally", title = "If there be found", number = number }
end

return {
	s1_raid = {
		place = "mamremuster",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		light = "evening",
		around = "camp",
		done = { "stones" },
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_altar3", "canaan_staves", "canaan_cities" },
		cast = MUSTER,
		when = {
			["GEN 14:14"] = { { cue = "look", aside = 10, at = { -32.6, 46.6 }, high = 1.5, land = C, seconds = 2 } },
			["GEN 14:16"] = { { cue = "look", aside = 12, at = { -12, 46 }, high = 1.2, land = D, seconds = 2 } },
		},
		before = {
			["GEN 14:15"] = steps(
				scene(with(WAITING, CAMP, CAPTIVES), "danhalt", "night", "hush"),
				cue("show", { set = "dan_ropes" }),
				message("By Dan", "Days of walking, and no fires at night. Now there are fires below you, and they are not yours.", PERIOD)
			),
		},
		beats = {
			[3] = {
				message("Trained servants", "The whole camp is awake. You were born here, and you go with them.", ADDED),
				goal("Make ready", { "muster" }, {
					part("Take a staff", "do:musterstaff"),
					part("Send the first company to Abram's band", "do:musterone"),
					part("Send the second company to the other band", "do:mustertwo"),
				}),
				{ kind = "wear", wear = "own", tool = "staff" },
				{
					kind = "choice",
					title = "How hard should the night be?",
					text = "The night ends as the verses tell it, whatever you choose. You can also pass the guards without a fight.",
					label = ADDED,
					sets = "RaidLevel",
					options = {
						{ text = "Story: nothing can hurt me", label = ADDED, value = "story" },
						{ text = "Gentle: slower guards, lighter blows", label = ADDED, value = "gentle" },
						{ text = "Steady: watch their timing", label = ADDED, value = "steady" },
					},
				},
			},
			[5] = steps(table.unpack(RAID)),
		},
		later = {},
	},

	s2_stars = {
		place = "mamrestars",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		plain = true, -- the servant does not hear GEN 15
		done = { "stones", "muster" },
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_altar3", "canaan_cities" },
		cast = NIGHT,
		when = {
			["GEN 15:1"] = { { cue = "look", aside = 11, at = { -10, 28 }, high = 1.4, land = C, seconds = 2.5 } },
			["GEN 15:5"] = { { cue = "look", at = { -6, 4 }, high = 22, land = C, seconds = 3.5 } },
		},
		beats = {
			[2] = {
				message("Look up", "He has gone in. You stay out a while longer, and try it yourself.", ADDED),
				goal("Tell the stars", { "stars" }, { part("Count the stars", "do:starone"), part("Begin again", "do:startwo"), part("Try once more", "do:starthree") }),
				pause(8),
				message("How many?", "Your count: three hundred and something, given up. The sky has not become any smaller.", ADDED),
				pause(7),
				cue("sleep", { seconds = 3 }),
			},
		},
	},

	s3_name = {
		place = "mamrename",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		around = "flock",
		plain = true, -- nor GEN 17
		done = { "stones", "muster" },
		show = { "canaan_mamre", "canaan_altar3", "canaan_cities" },
		cast = NEWNAME,
		before = {
			["GEN 17:1"] = {
				cue("wake", { seconds = 3 }),
				message("Years later", "Twenty-four years have gone since Haran (Genesis 12:4 and 17:1). His beard is white. There is still no child of Sarai's in her tent.", ADDED),
				pause(6),
			},
		},
		when = {
			["GEN 17:1"] = { { cue = "change", id = "abram", who = "Abraham" }, { cue = "light", light = "bright", fade = 2.5 }, { cue = "look", aside = 11, at = { -12, 40 }, high = 1.4, land = C, seconds = 2.5 } },
			["GEN 17:3"] = { { cue = "bow", id = "abram", times = 1 } },
			["GEN 17:8"] = { { cue = "light", fade = 4 } },
		},
		beats = {
			[2] = {
				cue("go", { id = "abram", path = { { -28, 48 }, { -40, 51 } }, pace = 1.2 }),
				message("A new name", "He comes back into the camp and says it himself, once, slowly. Everybody has to learn it.", ADDED),
				goal("Pass it on", { "newname" }, { part("Tell the herdman by the flock", "do:nameherd"), part("Tell the woman by the fire", "do:namewoman"), part("Tell the child by the tents", "do:namechild") }),
				pause(4),
				cue("sleep", { seconds = 3 }),
			},
		},
	},

	s4_visitors = {
		place = "mamretent",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		light = "bright",
		around = "flock",
		done = { "stones", "muster", "newname" },
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_kitchen", "canaan_altar3", "canaan_cities" },
		cast = VISIT,
		before = {
			["GEN 18:2"] = { cue("people", { cast = with(VISIT, men()), afresh = true }) },
			["GEN 18:6"] = {
				cue("show", { set = "canaan_meal", fade = 2 }),
				cue("go", { id = "abraham", path = { { -33.4, 56.6 } }, pace = 1.4, face = GUESTS[2] }),
			},
		},
		when = {
			["GEN 18:2"] = {
				{ cue = "go", id = "abraham", path = { { -33, 55.6 } }, pace = 3, face = GUESTS[1] },
				{ cue = "look", aside = 10, at = { -31, 57 }, high = 1.3, land = C, seconds = 2 },
				{ cue = "bow", id = "abraham", times = 1, wait = 4 },
			},
			["GEN 18:9"] = { { cue = "look", aside = 12, at = TENT_DOOR, high = 1.3, land = C, seconds = 2.5 } },
			["GEN 18:13"] = { { cue = "look", aside = 12, at = { -31, 57 }, high = 1.3, land = C, seconds = 2.5 } },
			["GEN 18:15"] = { { cue = "look", aside = 12, at = TENT_DOOR, high = 1.3, land = C, seconds = 2.5 } },
		},
		beats = {
			[3] = {
				message("Hurry", "He is ninety-nine years old, and he is running. You run too.", ADDED),
				goal("A meal for three", { "meal" }, {
					part("Bring water for their feet", "do:mealfeet"),
					part("Bring Sarah the fine meal", "do:mealsarah"),
					part("Lead the calf behind the tents", "do:mealcalf"),
					part("Cook the meat", "do:mealdress"),
					part("Bring Abraham the butter and milk", "do:mealgive"),
				}),
			},
		},
	},

	s5_plea = {
		place = "mamretent",
		stay = true,
		as = ME,
		wear = "own",
		land = C,
		light = "bright",
		around = "flock",
		plain = true, -- what is said here is not said to the servant
		done = { "stones", "muster", "newname", "meal" },
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_kitchen", "canaan_meal", "canaan_altar3", "canaan_cities" },
		cast = with(here("Abraham", "abraham", { -33.4, 56.6 }, { face = GUESTS[2] }), here("Sarah", "sarah", TENT_DOOR, { face = { -34, 56 } }), men()),
		when = {
			["GEN 18:16"] = {
				{ cue = "go", id = "man", group = true, path = { { -18, 52 }, { 6, 48 }, { 30, 30 } }, pace = 1.4, apart = 0.5 },
				{ cue = "go", id = "abraham", path = { { -18, 53 }, { 6, 49 }, { 30, 31 } }, pace = 1.4, wait = 1 },
				{ cue = "look", at = { -18, 52 }, high = 1.2, land = C, seconds = 2.5, wait = 1 },
			},
			["GEN 18:22"] = { { cue = "look", aside = 10, at = Canaan.LOOKOUT, high = 1.4, land = C, seconds = 2.5 } },
			["GEN 18:24"] = { tally(50) },
			["GEN 18:28"] = { tally(45) },
			["GEN 18:29"] = { tally(40) },
			["GEN 18:30"] = { tally(30) },
			["GEN 18:31"] = { tally(20) },
			["GEN 18:32"] = { tally(10) },
			["GEN 18:33"] = { tally(nil), { cue = "go", id = "abraham", path = { { 48, -6 }, { 34, -12 } }, pace = 1 } },
		},
		before = {
			-- Only Abraham is seen here. The text says who stood before whom; a
			-- picture would have to choose.
			["GEN 18:22"] = scene({ here("Abraham", "abraham", Canaan.LOOKOUT, { face = { 72, 6 } }) }, "pleawatch", "evening", "hush"),
		},
		beats = {},
	},

	s6_sodom = {
		place = "sodomgate",
		as = "Lot",
		wear = "lot",
		land = P,
		dark = true,
		light = "evening",
		around = "city",
		done = {},
		show = {},
		cast = GATE,
		replies = { ["GEN 19:18"] = 6, ["GEN 19:19"] = 1, ["GEN 19:20"] = 1 },
		before = {
			["GEN 19:12"] = steps(
				scene(FEAST, "lotcourt", "evening", "inside"),
				cue("show", { set = "plain_lamp" }),
				goal("A table for two strangers", { "lotfeast" }, { part("Pour water for their feet", "do:lotwater"), part("Set unleavened bread before them", "do:lotserve") }),
				cue("light", { light = "night", fade = 3 }),
				pause(3)
			),
			["GEN 19:14"] = steps(
				scene(SONS, "sodomstreet", "night", "hush"),
				goal("Warn them", nil, { walkTo("Go to your sons in law, along the street", "sons", P, { -53.4, -1.6 }, 2.8) })
			),
			["GEN 19:15"] = steps(scene(MORNING, "sodomstreet", "dawn", "hush")),
			["GEN 19:17"] = steps(scene(WITHOUT, "withoutcity", "dawn", "hush")),
			["GEN 19:23"] = steps(
				cue("ahead", { verse = "GEN 19:17", way = { 1, 0 } }),
				cue("follow", { id = "daughter", group = true }),
				cue("go", { id = "wife", path = { { -10, 2 }, { 20, 0 }, { 40, 2 } }, pace = 2 }),
				cue("around", { around = "far" }),
				message("Run", "Follow the road east over the plain, to the little town under the hills. To run, hold {run}. Do not turn round.", ADDED),
				goal("Escape", nil, { walkTo("Reach Zoar, and do not look behind you", "zoar", P, Plain.ZOAR, 4) }),
				cue("people", { cast = IN_ZOAR, afresh = true }),
				cue("light", { light = "bright", fade = 3, seconds = 1 })
			),
			["GEN 19:24"] = {
				cue("look", { at = { 76, 3 }, high = 3, land = P, seconds = 1.5 }),
				cue("show", { set = "plain_fire", fade = 3 }),
				cue("light", { light = "sunset", fade = 4, sound = "thunder" }),
			},
			["GEN 19:26"] = {
				cue("ahead", { on = false }),
				cue("show", { set = "plain_pillar" }),
				cue("look", { aside = 8, at = Plain.PILLAR, high = 1, land = P, seconds = 3 }),
			},
		},
		when = {
			["GEN 19:1"] = { { cue = "look", aside = 10, at = { -30, 1 }, high = 1.3, land = P, seconds = 2 } },
			["GEN 19:3"] = { { cue = "go", id = "man", group = true, path = { { -42, 0 }, { -58, 1 }, { -62, 4 } }, pace = 1.3, apart = 0.6 } },
			["GEN 19:14"] = { { cue = "look", aside = 12, at = { -51.4, -2.8 }, high = 1.3, land = P, seconds = 1.5 } },
			["GEN 19:15"] = { { cue = "look", aside = 12, at = { -58.5, 2 }, high = 1.3, land = P, seconds = 1.5 } },
		},
		beats = {
			[1] = {
				cue("wake", { seconds = 3 }),
				message("Lot", "For this part of the story you are Lot, the son of Abraham's brother. It is evening, and you sit in the gate of Sodom.", ADDED),
				pause(5),
			},
			[4] = {
				cue("go", { id = "man", group = true, path = { { -50, 0 }, { -40, 0 }, { -29, 0 } }, pace = 2, apart = 0.5 }),
				cue("follow", { id = "wife" }),
				cue("follow", { id = "daughter", group = true }),
				goal("Out of the city", nil, { walkTo("Go with the men, along the street and out by the gate", "outgate", P, { -33, 0 }, 3.4) }),
			},
		},
	},

	s7_smoke = {
		place = "pleadawn",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		done = { "stones", "muster", "newname", "meal" },
		show = { "canaan_mamre", "canaan_altar3", "canaan_smoke" },
		cast = { here("Abraham", "abraham", { 62, -2 }, { face = { 90, 10 } }) },
		when = {
			["GEN 19:27"] = { { cue = "look", aside = 10, at = { 62, -2 }, high = 1.4, land = C, seconds = 2.5 } },
			["GEN 19:28"] = { { cue = "look", at = { 170, 70 }, high = 26, land = C, seconds = 3.5 } },
		},
		beats = {
			[2] = {
				goal("The place where he stood", nil, { walkTo("Go and stand beside Abraham", "beside", C, { 62, 0 }, 2.4) }),
				cue("look", { at = { 170, 70 }, high = 20, land = C, seconds = 3 }),
				message("Nothing to say", "He does not speak, and you do not ask. Somewhere under that smoke there was a road, and Lot was on it.", ADDED),
				pause(9),
				cue("sleep", { seconds = 4 }),
			},
		},
	},
} :: { [string]: any }
