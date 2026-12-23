--!strict
-- How episode 13 (GEN 37, 39, 40) is acted out. The player is Joseph, who says
-- only what the Bible gives him to say. Nothing is shown of the coat being
-- dipped in blood, of Potiphar's wife beyond a far doorway, or of the baker's end.
-- Where the text says "the LORD was with" Joseph, a soft warm light rests for a
-- moment on his work.

local Kit = require("../StageKit")
local Dothan = require("../Dothan")
local Dream = require("../Dream")
local Egypt = require("../Egypt")

local ADDED = Kit.ADDED
local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps, scene = Kit.cue, Kit.pause, Kit.steps, Kit.scene
local JOSEPH = "Joseph"
local C, D, N, E = "canaan", "dothan", "dream", "egypt"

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
local function wear(what: string): any
	return { kind = "wear", wear = what }
end
-- The warm light comes, stays a little, and goes.
local function favour(set: string, x: number, z: number, text: string): { any }
	return steps(
		cue("show", { set = "egypt_" .. set, fade = 2 }),
		look(E, x, z, 1.2, 18, 3),
		message("It goes well", text, ADDED),
		pause(5),
		cue("hide", { set = "egypt_" .. set, fade = 3 })
	)
end
-- People standing in a ring, looking in.
local function ring(land: string, who: { { string } }, middle: { number }, far: number, from: number, to: number): { any }
	local list = {}
	for i, it in who do
		local a = math.rad(from + (to - from) * (i - 1) / math.max(1, #who - 1))
		list[i] = one(land, it[1], it[2], { middle[1] + math.cos(a) * far, middle[2] + math.sin(a) * far }, { face = middle })
	end
	return list
end

-- One: the vale of Hebron.
local HEBRON = with(
	one(C, "JacobOld", "jacob", { -45, 55 }, { face = { -38, 58 } }),
	one(C, "Benjamin", "benjamin", { -43.6, 56.4 }, { face = { -34, 58 } }),
	one(C, "Brother1", "bro1", { -37.6, 61.6 }, { face = { -40, 56 } }),
	one(C, "Brother2", "bro2", { -35.6, 61 }, { face = { -40, 56 } }),
	one(C, "Brother4", "bro4", { -34.4, 59.4 }, { face = { -40, 56 } }),
	one(C, "Reuben", "elder1", { -45, 63.6 }, { face = { -40, 56 } }),
	one(C, "Brother6", "elder2", { -43, 64 }, { face = { -40, 56 } }),
	flock(C, "sheep", "sheepj", { -25, 55 }, 6)
)
-- He tells his dreams (GEN 37:5-10).
local TELLING = with(
	one(C, "JacobOld", "jacob", { -45, 55 }, { face = { -38, 57 } }),
	ring(
		C,
		{ { "Judah", "teller1" }, { "Brother1", "teller2" }, { "Brother2", "teller3" }, { "Brother3", "teller4" }, { "Brother4", "teller5" }, { "Reuben", "teller6" }, { "Brother6", "teller7" } },
		{ -39.5, 56 },
		3.6,
		95,
		290
	)
)
local SHEAVES: { any }, HEAVENS: { any } = {}, {}
for n = 1, 11 do
	SHEAVES[n] = one(N, "sheaf", "sheaf" .. n, Dream.round(n, 11, 5), { face = Dream.SHEAVES })
	-- An arch of stars, with the sun and the moon in the middle of it.
	local a = math.rad(14 + (n - 1) * 15.2)
	HEAVENS[n] = one(N, "dreamstar", "light" .. n, { Dream.STARS[1] - math.cos(a) * 19, Dream.STARS[2], 3 + math.sin(a) * 14 }, { face = { 110, 8 } })
end
table.insert(HEAVENS, one(N, "dreamsun", "lightsun", { Dream.STARS[1] - 6, Dream.STARS[2] + 1, 1.5 }, { face = { 110, 8 } }))
table.insert(HEAVENS, one(N, "dreammoon", "lightmoon", { Dream.STARS[1] + 6, Dream.STARS[2] + 1, 2.5 }, { face = { 110, 8 } }))
local FIELDMEN = with(
	one(N, "Judah", "binder1", { -5, 8 }, { face = { -2, 4 } }),
	one(N, "Reuben", "binder2", { -8, 3 }, { face = { -3, 1 } }),
	one(N, "Brother3", "binder3", { 9, 2 }, { face = { 4, 0 } }),
	one(N, "Brother5", "binder4", { 6, -7 }, { face = { 2, -3 } })
)

-- Two: Shechem, with nobody in it.
local SENDING = with(one(C, "JacobOld", "jacob", { -39, 56 }, { face = { -34, 58 } }), one(C, "Benjamin", "benjamin", { -41, 57.4 }, { face = { -34, 58 } }))

-- Three: Dothan.
local TEN = {
	{ "Judah", "ten1" },
	{ "Brother1", "ten2" },
	{ "Brother2", "ten3" },
	{ "Brother3", "ten4" },
	{ "Brother4", "ten5" },
	{ "Brother5", "ten6" },
	{ "Brother6", "ten7" },
	{ "Brother7", "ten8" },
	{ "Brother8", "ten9" },
}
local BRETHREN = with(
	ring(D, TEN, Dothan.CAMP, 3.2, -20, 300),
	one(D, "Reuben", "reuben", { 0.4, -9.6 }, { face = { -4, -6 } }),
	flock(D, "sheep", "flocka", { -22, -20 }, 6),
	flock(D, "goat", "flockb", { -24, 6 }, 4)
)
local W = Dothan.WITHIN
local function rim(who: { { string } }, from: number, to: number): { any }
	local list = ring(D, who, W, 2.5, from, to)
	for _, it in list do
		it.at[3] = 3 + Dothan.RIM
	end
	return list
end
local LOOKING = rim({ { "Brother2", "rim1" }, { "Judah", "rim2" }, { "Brother6", "rim3" }, { "Brother1", "rim4" } }, 200, 340)
local DRAWING = rim({ { "Midianite1", "draw1" }, { "Midianite2", "draw2" } }, 250, 295)
local CAMELS = {}
for n = 1, 5 do
	local z = 2 + n * 5
	CAMELS[n] = one(D, if n % 2 == 0 then "camel" else "camelload", "camelc" .. n, { Dothan.road(z), z }, { face = { Dothan.road(z + 20), z + 20 } })
end
-- Reuben is not among them: he comes back later, and finds the pit empty (GEN 37:29).
local CARAVAN = with(
	CAMELS,
	one(D, "Ishmeelite1", "ish1", { 23, 4 }, { face = { 24.6, -2 } }),
	one(D, "Ishmeelite2", "ish2", { 28.4, 16 }, { face = { 27, 40 } }),
	one(D, "Midianite1", "mid1", { 20.4, -3.6 }, { face = { 23, 2 } }),
	one(D, "Midianite2", "mid2", { 21, -6 }, { face = { 23, 2 } }),
	one(D, "Judah", "ten1", { 17, -6 }, { face = { 24, -2 } }),
	one(D, "Brother1", "ten2", { 15.6, -4.6 }, { face = { 24, -2 } }),
	one(D, "Brother5", "ten3", { 15, -7 }, { face = { 24, -2 } })
)
local ROADCAMP = with(
	one(D, "camelkneelload", "rest1", { 24, 63 }, { face = { 14, 60 } }),
	one(D, "camelkneelload", "rest2", { 27, 58 }, { face = { 18, 50 } }),
	one(D, "camelkneel", "rest3", { 12, 66 }, { face = { 20, 60 } }),
	one(D, "Ishmeelite1", "ish1", { 22, 59 }, { face = { 18, 60 } }),
	one(D, "Ishmeelite2", "ish2", { 20.6, 61.6 }, { face = { 18, 59 } }),
	-- Seen only from here, a long way off.
	one(D, "BrotherCoat", "far1", { 4, 6 }, { cue = "walk", path = { { -8, 24 }, { -24, 48 } }, pace = 0.8 }),
	one(D, "Brother2", "far2", { 2.4, 4.4 }, { cue = "walk", path = { { -10, 23 }, { -26, 47 } }, pace = 0.8 }),
	one(D, "Judah", "far3", { 5.6, 3.6 }, { cue = "walk", path = { { -7, 21 }, { -23, 45 } }, pace = 0.8 })
)

-- Four: the house of Potiphar.
local ARRIVING = with(
	one(E, "Potiphar", "potiphar", { -31, 7 }, { face = { -37, 8 } }),
	one(E, "EgGuard", "guard1", { -30, 4.4 }, { face = { -40, 6 } }),
	one(E, "EgGuard2", "guard2", { -30, 11.6 }, { face = { -40, 10 } }),
	one(E, "Ishmeelite1", "ish1", { -34.6, 6 }, { face = { -31, 7 } }),
	one(E, "Ishmeelite2", "ish2", { -40, 11.6 }, { face = { -31, 8 } }),
	one(E, "camelkneelload", "camel1", { -43, 9 }, { face = { -34, 8 } }),
	one(E, "camelload", "camel2", { -46, 3 }, { face = { -36, 4 } })
)
local HOUSEHOLD = with(
	one(E, "Potiphar", "potiphar", { 1.6, 1 }, { face = { -4, 4 } }),
	one(E, "EgServant1", "serv1", { -17, 7 }, { face = { -12, 9 }, says = says("Mind the edge of the pool. The stone is wet.") }),
	one(E, "EgServant2", "serv2", { 22, 22 }, { face = { 18, 26 }, says = says("You carry well. Some come here and will not lift a hand.") }),
	one(E, "EgServant3", "serv3", { 8, 24 }, { face = { 14, 20 }, says = says("The big jars first. The cook counts them.") }),
	one(E, "EgMaid1", "maid1", { 11.6, 27.6 }, { face = { 11, 26 }, says = says("Bread for sixty, every day. And he wants it hot.") }),
	one(E, "EgMaid2", "maid2", { 18, 29.4 }, { face = { 20, 28 }, says = says("Nine years I have been here. You asked my name on your first day. Nobody else has asked it yet.") }),
	one(E, "EgReaper1", "reaper1", { -44, 7 }, { face = { -50, 6 } }),
	one(E, "EgReaper2", "reaper2", { -45.6, 9.4 }, { face = { -50, 9 } }),
	one(E, "EgReaper1", "reaper3", { -43.4, 11 }, { face = { -50, 12 } }),
	one(E, "EgGuard", "guard1", { -26, 5.6 }, { face = { -36, 8 } })
)
local WIFE = with(one(E, "PotipharsWife", "wife", { Egypt.INNER[1], Egypt.INNER[2] }, { face = { 13, -3 } }))
local ACCUSED = with(
	one(E, "PotipharsWife", "wife", { 6.4, -3 }, { face = { 0, -3 } }),
	one(E, "EgServant1", "serv1", { -6, 8 }, { cue = "walk", path = { { -1, 1 }, { 1.4, -1.6 } }, pace = 1.8, face = { 6, -3 } }),
	one(E, "EgServant3", "serv3", { -2, 14 }, { cue = "walk", path = { { -1, 3 }, { 1.2, -4.8 } }, pace = 1.8, face = { 6, -3 } }),
	one(E, "EgGuard", "guard1", { -26, 5.6 }, { face = { -12, 0 } })
)

-- Five: the prison.
local WARD = with(
	one(E, "PrisonKeeper", "keeper", { 19.6, -24.6 }, { face = { 16, -22 }, says = says("Water, then bread, then the yard. Every day the same.", "I used to count the keys at night. Now I sleep.") }),
	one(E, "EgGuard", "guard1", { 21, -19.4 }, { face = { 21, -30 } }),
	one(E, "Prisoner1", "cell1", { 14.4, -33.4 }, { face = { 14, -28 }, says = says("You came yesterday, too. Most do not.") }),
	one(E, "Prisoner2", "cell2", { 21.4, -33.4 }, { face = { 21, -28 }, says = says("Is it morning? I lose count in here.") }),
	one(E, "Prisoner3", "cell3", { 28.6, -34 }, { face = { 28.6, -28 }, says = says("They lost the key to this one. They always say they will look tomorrow.") })
)
local QUARREL = with(
	WARD,
	one(E, "Prisoner4", "quarrel1", { 23, -21.4 }, { face = { 25, -21.8 } }),
	one(E, "Prisoner5", "quarrel2", { 25, -21.8 }, { face = { 23, -21.4 } })
)
local OFFICERS = with(
	one(E, "Butler", "butler", { 35, -28.6 }, { face = { 31, -25 } }),
	one(E, "Baker", "baker", { 37.8, -28 }, { face = { 32, -25 } }),
	one(E, "EgGuard", "guard1", { 21, -19.4 }, { face = { 21, -30 } }),
	one(E, "Prisoner1", "cell1", { 14.4, -33.4 }, { face = { 14, -28 } }),
	one(E, "Prisoner2", "cell2", { 21.4, -33.4 }, { face = { 21, -28 } })
)
local COMMITTED = with(
	one(E, "Butler", "butler", { 22.6, -22 }, { cue = "walk", path = { { 27, -25 }, { 35, -28.6 } }, pace = 1.1 }),
	one(E, "Baker", "baker", { 20.6, -21 }, { cue = "walk", path = { { 26, -24 }, { 37.8, -28 } }, pace = 1.1 }),
	one(E, "EgGuard", "guard1", { 21, -19.4 }, { face = { 30, -27 } }),
	one(E, "EgGuard2", "guard2", { 19, -22 }, { cue = "walk", path = { { 25, -23 } }, pace = 1.1 }),
	one(E, "PrisonKeeper", "keeper", { 18, -24.6 }, { face = { 24, -24 } })
)
local BIRDS = {}
for n = 1, 3 do
	local a = n * 2.1
	BIRDS[n] = one(N, "dove", "bird" .. n, { Dream.BASKETS[1] + math.cos(a) * 0.3, Dream.BASKETS[2] + math.sin(a) * 0.3, 3.84 }, { face = Dream.BASKETS, graze = true })
end
local BASKETS = with(one(N, "Baker", "dreambaker", Dream.BASKETS, { face = { -110, 102 } }), BIRDS)

return {
	s1_dreams = {
		place = "mamre",
		as = JOSEPH,
		wear = "plain",
		land = C,
		dark = true,
		rise = true,
		around = "flock",
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_altar3" },
		cast = HEBRON,
		when = {
			["GEN 37:1"] = { look(C, -45, 55, 1.2, 14, 3) },
			["GEN 37:4"] = { { cue = "face", at = { -60, 80 } }, look(C, -36, 61, 1.2, 14, 2) },
			["GEN 37:8"] = { { cue = "face", at = { -34, 58 } } },
			["GEN 37:10"] = { look(C, -45, 55, 1.2, 14, 2) },
			["GEN 37:11"] = { go("teller", { { -36, 72 } }, 1.3, { group = true, apart = 1 }) },
		},
		before = {
			["GEN 37:1"] = steps(message("You are Joseph", "You walk in Joseph's place, in the camp of Jacob, who is called Israel. He says only what the Bible gives him to say.", ADDED), pause(4)),
			["GEN 37:4"] = steps(wear("colours"), pause(2)),
			["GEN 37:5"] = scene(TELLING, "mamre", "evening", "camp"),
			["GEN 37:9"] = scene(TELLING, "mamre", "dawn", "hush"),
		},
		beats = {
			[2] = steps(
				cue("people", { cast = HEBRON }),
				goal("Bread for your brothers", { "hebronmeal" }, {
					part("Carry bread to the brothers by the fire", "do:hebronbro1"),
					part("Carry bread to the two who stand apart", "do:hebronbro2"),
				}),
				pause(3),
				goal("The flock", { "hebronsheep" }, { part("Call the sheep", "do:hebronflock") }),
				goal("Out to the grass", nil, { walkTo("Lead them out to the north, over the rise", "hebrongrass", C, { -24, 38 }, 7) }),
				cue("settle", { at = { -24, 36 }, room = 5 }),
				pause(4)
			),
			[4] = steps(
				scene(FIELDMEN, "sheaffield", "dream", "none"),
				message("In the dream", "You are in a field, and it is harvest.", ADDED),
				goal("Binding sheaves", { "binding" }, {
					part("Bind a sheaf", "do:bindone"),
					part("Bind your own sheaf", "do:bindtwo"),
				}),
				cue("people", { cast = with(FIELDMEN, one(N, "sheaf", "mysheaf", Dream.SHEAVES, { scale = 1.35 }), SHEAVES) }),
				cue("show", { set = "dream_mine", fade = 2 }),
				look(N, 0, 0, 1, 10, 3),
				pause(3),
				cue("bow", { id = "sheaf", times = 2 }),
				pause(7)
			),
			[6] = steps(
				scene(HEAVENS, "starplain", "dream", "none"),
				look(N, 110, -34, 10, 4, 3),
				goal("Another dream", nil, { walkTo("Walk out under the lights", "starlight", N, { 110, -6 }, 5) }),
				look(N, 110, -34, 9, 4, 3),
				cue("bow", { id = "light", times = 2 }),
				pause(8),
				cue("sleep", { seconds = 3 })
			),
		},
	},

	s2_search = {
		place = "mamre",
		as = JOSEPH,
		wear = "colours",
		land = C,
		dark = true,
		rise = true,
		around = "hush",
		show = { "canaan_mamre", "canaan_mamrefire", "canaan_altar3", "canaan_shechemhearth" },
		cast = SENDING,
		when = {
			["GEN 37:13"] = { look(C, -39, 56, 1.3, 14, 3) },
			["GEN 37:15"] = { look(C, -17, -42, 1.2, 12, 2) },
			["GEN 37:17"] = { go("certain", { { -30, -62 } }, 1.2, { gone = true }) },
		},
		beats = {
			[2] = steps(
				goal("Seek your brethren", nil, { walkTo("Go out of the camp, to the north", "outofhebron", C, { -26, 36 }, 7) }),
				cue("map", {
					title = "Hebron to Shechem",
					text = "The verses name these places. How long the walk took, they do not say.",
					label = ADDED,
					marks = { { "Hebron", 0.5, 0.86 }, { "Shechem", 0.5, 0.45 } },
					seconds = 6,
				}),
				scene({}, "moreh", nil, "far"),
				message("Shechem", "This is where they said they would be.", ADDED),
				goal("Nobody here", { "shechem" }, {
					part("Feel the ashes of the hearth", "do:shechemash"),
					part("Look at the trampled grass", "do:shechemtrack"),
					part("Call out across the fields", "do:shechemcall"),
				}),
				cue("light", { light = "evening", fade = 5 }),
				one(C, "CertainMan", "certain", { -34, -58 }, { kind = "cue", cue = "walk", path = { { -17, -42 } }, pace = 2.2, face = { -12, -38 }, seconds = 0 }),
				pause(7)
			),
		},
	},

	s3_pit = {
		place = "dothanroad",
		as = JOSEPH,
		wear = "colours",
		land = D,
		dark = true,
		rise = true,
		around = "hush",
		show = { "dothan_fire" },
		cast = BRETHREN,
		when = {
			["GEN 37:18"] = { look(D, -5, -6, 1.2, 8, 3), { cue = "face", at = { 2, 36 } } },
			["GEN 37:21"] = { look(D, 0.4, -9.6, 1.2, 8, 2) },
			["GEN 37:27"] = { { cue = "light", light = "shadow", fade = 2 } },
			["GEN 37:29"] = { look(D, -2, 14, 1.2, 14, 3) },
			["GEN 37:32"] = { look(D, -12, 28, 1.2, 14, 3) },
			["GEN 37:34"] = { { cue = "light", light = "night", fade = 6 } },
		},
		before = {
			["GEN 37:18"] = steps(
				message("Dothan", "There they are, down by the fire, with the flocks all round them.", ADDED),
				goal("Your brethren", nil, { walkTo("Go down toward them", "dothanview", D, { 3, 36 }, 6) })
			),
			["GEN 37:23"] = steps(
				goal("Go to them", nil, { walkTo("Go on to the fire", "dothanfire", D, { 0, 1 }, 4) }),
				cue("light", { light = "dim", fade = 2 }),
				cue("face", { at = { 0, 1 } }),
				pause(3)
			),
			["GEN 37:24"] = steps(
				cue("sleep", { seconds = 1.5 }),
				wear("plain"),
				cue("show", { set = "dothan_pit" }),
				scene(LOOKING, "pitfloor", "shadow", "none"),
				look(D, W[1], W[2] - 2.5, 6.6, 0, 2)
			),
			["GEN 37:29"] = scene(ROADCAMP, "dothandusk", "sunset", "camp"),
		},
		beats = {
			[3] = steps(
				cue("people", { cast = {} }),
				look(D, W[1] - 1, W[2] - 2.6, 4.9, 0, 3),
				goal("The pit", { "pit" }, {
					part("Try the wall", "do:climb1"),
					part("Try the far side", "do:climb2"),
					part("Stand on the loose stone and reach", "do:climb3"),
					part("Call up to them", "do:callout"),
				}),
				message("You cannot climb out", "There is a circle of sky, and that is all. Somebody will have to come.", ADDED),
				pause(4)
			),
			[5] = steps(
				cue("people", { cast = DRAWING }),
				cue("show", { set = "dothan_rope", fade = 1 }),
				look(D, W[1] + 0.2, W[2] - 2.4, 5.4, 0, 2),
				goal("A rope comes down", { "rope" }, { part("Take hold of the rope", "do:takerope") }),
				scene(CARAVAN, "caravan", nil, "hush"),
				cue("hide", { set = "dothan_rope" }),
				cue("hide", { set = "dothan_pit" }),
				message("Sold", "A cord runs from your wrists to the last saddle. The men do not ask your name.", ADDED),
				pause(4),
				go("camelc", { { 27, 40 }, { 24, 76 } }, 1.1, { group = true, apart = 2, gone = true }),
				go("ish1", { { 24.6, 30 }, { 22.6, 70 } }, 1.1, { gone = true }),
				go("ish2", { { 28, 36 }, { 25, 74 } }, 1.1, { gone = true }),
				goal("South", nil, { walkTo("Walk behind the camels", "caravansouth", D, { 27, 38 }, 7) }),
				cue("light", { light = "evening", fade = 6 }),
				look(D, 4, -6, 1.2, 14, 3),
				message("Behind you", "Nobody is running after you.", ADDED),
				pause(5)
			),
		},
	},

	s4_potiphar = {
		place = "egyptgate",
		as = JOSEPH,
		wear = "plain",
		land = E,
		dark = true,
		rise = true,
		around = "work",
		cast = ARRIVING,
		when = {
			["GEN 39:1"] = { look(E, -31, 7, 1.3, 14, 3) },
			["GEN 39:3"] = { { cue = "show", set = "egypt_favourwork", fade = 2 }, look(E, 15, 19, 1.2, 16, 3) },
			["GEN 39:4"] = { { cue = "hide", set = "egypt_favourwork", fade = 3 }, look(E, 1.6, 1, 1.3, 14, 2) },
			["GEN 39:7"] = { look(E, 25.2, -3, 1.2, 16, 3) },
			["GEN 39:11"] = { look(E, 20, 3, 1.6, 10, 2) },
			["GEN 39:12"] = { { cue = "light", light = "dim", fade = 3 } },
			["GEN 39:14"] = { look(E, 5, -3, 1.2, 16, 3) },
			["GEN 39:16"] = { { cue = "light", light = "evening", fade = 5 } },
			["GEN 39:19"] = {
				one(E, "Potiphar", "potiphar", { -26, 8 }, { cue = "walk", path = { { -14, 2 }, { -9.4, -3 } }, pace = 1.8, face = { -6, -5 } }),
				look(E, -14, 1, 1.2, 14, 3),
			},
		},
		before = {
			["GEN 39:2"] = steps(cue("sleep", { seconds = 2 }), wear("linen"), scene(HOUSEHOLD, "egyptcourt", nil, "work")),
			["GEN 39:7"] = steps(cue("sleep", { seconds = 2 }), wear("garment"), scene(WIFE, "househall", nil, "hush")),
			["GEN 39:13"] = steps(cue("people", { cast = ACCUSED })),
			["GEN 39:20"] = scene(WARD, "prison", "shadow", "hush"),
		},
		beats = {
			[1] = steps(
				message("Egypt", "White walls, date palms, and a river wider than any you have seen. Nobody here speaks as you do.", ADDED),
				pause(5)
			),
			[3] = steps(
				goal("The smallest work in the house", { "chores" }, {
					part("Carry water to the first kitchen jar", "do:egjar1"),
					part("Fill the second jar", "do:egjar2"),
					part("Sweep the sand from the porch", "do:egsweep"),
				}),
				favour("favourcourt", 1, 13, "Potiphar has been watching. Tomorrow you will have the storehouses (GEN 39:3)."),
				goal("Over the storehouses", { "stores" }, {
					part("Bring a sack of grain to the first storeroom", "do:egstore1"),
					part("Bring a sack to the second", "do:egstore2"),
					part("Count the sealed jars", "do:egcount"),
				}),
				favour("favourstores", 36, 4, "Nothing is missing and nothing is spoiled. He gives you the keys (GEN 39:3)."),
				goal("Over the house and the field", { "oversee" }, {
					part("Ask what the kitchen needs", "do:egbakers"),
					part("Look over the garden", "do:eggarden"),
					part("Set the reapers to the next strip", "do:egreapers"),
				}),
				favour("favourfield", -46, 12, "All that he has is in your hand, in the house and in the field (GEN 39:5)."),
				pause(2)
			),
			[5] = steps(
				wear("linen"),
				cue("show", { set = "egypt_garment" }),
				{ kind = "choice", text = "Flee", label = ADDED },
				goal("Get out", nil, { walkTo("Out of the door, into the garden", "fledout", E, { -5, -5 }, 5) }),
				cue("hide", { set = "egypt_garment", fade = 1 }),
				cue("people", { cast = {} }),
				pause(2)
			),
		},
	},

	s5_prison = {
		place = "prison",
		as = JOSEPH,
		wear = "linen",
		land = E,
		dark = true,
		rise = true,
		light = "shadow",
		around = "hush",
		show = { "egypt_celldoor" },
		replies = { ["GEN 40:12"] = 6, ["GEN 40:18"] = 6 },
		cast = WARD,
		when = {
			["GEN 39:21"] = { { cue = "show", set = "egypt_favouryard", fade = 2 }, look(E, 24, -25, 1.2, 14, 3) },
			["GEN 39:22"] = { look(E, 19.6, -24.6, 1.3, 14, 2) },
			["GEN 39:23"] = { { cue = "hide", set = "egypt_favouryard", fade = 4 } },
			["GEN 40:3"] = { look(E, 26, -24, 1.2, 12, 3) },
			["GEN 40:5"] = { { cue = "light", light = "night", fade = 3 } },
			["GEN 40:6"] = { { cue = "light", light = "dawn", fade = 3 } },
			["GEN 40:7"] = { look(E, 36, -28.4, 1.3, 12, 2) },
			["GEN 40:9"] = { look(E, 35, -28.6, 1.4, 12, 2) },
			["GEN 40:16"] = { look(E, 37.8, -28, 1.4, 12, 2) },
			["GEN 40:20"] = {
				go("guard2", { { 25, -22 }, { 21, -19 }, { 21, -11 } }, 1.2, { gone = true }),
				go("butler", { { 25, -23 }, { 21, -19 }, { 21, -10 } }, 1.2, { gone = true }),
				go("baker", { { 26, -24 }, { 21, -19 }, { 21, -10 } }, 1.2, { gone = true }),
				look(E, 27, -24, 1.2, 12, 3),
			},
			["GEN 40:22"] = { { cue = "light", light = "shadow", fade = 4 }, look(E, 36, -29, 0.8, 12, 2) },
			["GEN 40:23"] = { look(E, 21, -18, 1.4, 12, 2) },
		},
		before = {
			["GEN 40:3"] = steps(cue("people", { cast = COMMITTED, afresh = true })),
			["GEN 40:5"] = scene(OFFICERS, "prisonnight", "shadow", "camp"),
			["GEN 40:20"] = steps(
				cue("people", { cast = with(OFFICERS, one(E, "EgGuard2", "guard2", { 32.4, -27.6 }, { face = { 35, -28 } })) }),
				message("The third day", "The bolt is drawn early, and the guards have come for both of them.", ADDED),
				pause(3)
			),
		},
		beats = {
			[2] = steps(
				goal("In the ward", { "ward" }, {
					part("Take water to the first cell", "do:pcell1"),
					part("Take bread to the second cell", "do:pcell2"),
					part("Sweep the yard", "do:psweep"),
				}),
				cue("light", { light = "night", fade = 3, seconds = 4 }),
				cue("people", { cast = QUARREL }),
				cue("light", { light = "shadow", fade = 3, seconds = 2 }),
				message("The keys", "Days go by, and the keeper hands you one key, and then another. This morning he gives you the ring.", ADDED),
				goal("The keeper's ring", { "keys" }, {
					part("Open the cell that nobody could open", "do:pdoor"),
					part("Trim and light the first lamp", "do:plamp1"),
					part("Trim and light the second lamp", "do:plamp2"),
					part("Settle the two who are shouting", "do:pquarrel"),
				}),
				cue("show", { set = "egypt_favouryard", fade = 2 }),
				pause(5),
				cue("hide", { set = "egypt_favouryard", fade = 3 })
			),
			[5] = steps(
				scene(with(one(N, "Butler", "dreambutler", { -113, 2 }, { face = Dream.VINE })), "vineplain", "dream", "none"),
				cue("show", { set = "dream_vinebare", fade = 1 }),
				cue("show", { set = "dream_cup", fade = 1 }),
				look(N, -110, -6, 1.8, 10, 2),
				goal("The butler's dream", nil, { walkTo("Walk up to the vine", "vinenear", N, { -110, -2 }, 4.5) }),
				cue("swap", { from = "dream_vinebare", set = "dream_vineblossom", sound = "rustle" }),
				look(N, -110, -6, 2, 14, 2),
				pause(4),
				cue("swap", { from = "dream_vineblossom", set = "dream_vineripe", sound = "rustle" }),
				pause(3),
				goal("Ripe grapes", { "vinecup" }, { part("Press the grapes into Pharaoh's cup", "do:presscup") }),
				cue("show", { set = "dream_cupfull", fade = 0.5 }),
				look(N, -106, -2, 1.2, 14, 2),
				pause(4),
				scene(OFFICERS, "prisonnight", "dawn", "hush")
			),
			[8] = steps(
				cue("hide", { set = "dream_vineripe" }),
				cue("hide", { set = "dream_cup" }),
				cue("hide", { set = "dream_cupfull" }),
				scene(BASKETS, "basketplain", "dream", "none"),
				cue("show", { set = "dream_baskets", fade = 0.5 }),
				look(N, -110, 92, 2, 10, 2),
				goal("The baker's dream", nil, { walkTo("Walk up to the baker", "basketsnear", N, { -110, 96 }, 4) }),
				look(N, -110, 92, 2.6, 14, 2),
				pause(5),
				scene(OFFICERS, "prisonnight", "dawn", "hush")
			),
			[13] = steps(
				cue("hide", { set = "egypt_lamp2" }),
				scene(WARD, "prison", "shadow", "hush"),
				message("Think on me", "That was all you asked of him (GEN 40:14). Every time the gate opens, you look up.", ADDED),
				goal("The days go on", { "lastdays" }, {
					part("Take water to the first cell", "do:dcell1"),
					part("Take water to the third cell", "do:dcell2"),
					part("Sweep the yard", "do:dsweep"),
				}),
				cue("light", { light = "night", fade = 5, seconds = 3 }),
				message("Nobody comes", "It is evening again, and there is the lamp to see to.", ADDED),
				goal("One more lamp", { "lastlamp" }, { part("Light the lamp", "do:dlamp") }),
				cue("show", { set = "egypt_favouryard", fade = 4 }),
				pause(7),
				cue("sleep", { seconds = 3 })
			),
		},
	},
} :: { [string]: any }
