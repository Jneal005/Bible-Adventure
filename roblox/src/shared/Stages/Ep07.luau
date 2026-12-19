--!strict
-- How episode 7 (GEN 12:1-9 and 13:1-18) is acted out. The player is an added
-- young herder of Abram's household. They never hear God: his words to Abram are
-- read, and Abram is seen alone, far off. Abram builds each altar himself. The
-- herdmen's quarrel (GEN 13:7) is shouting at a distance; nobody fights.

local Canaan = require("../Canaan")
local Haran = require("../Haran")

local ADDED = "Gameplay addition"
local PERIOD = "Creative reconstruction"
local ME = "the young herder"

local function says(...: string): { any }
	local lines = {}
	for _, text in { ... } do
		table.insert(lines, { text = text, label = PERIOD })
	end
	return lines
end
local function one(land: string, who: string, id: string, at: { number }, more: any?): any
	local made = { who = who, id = id, land = land, at = at }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end
local function near(land: string, at: { number }, r: number): any
	return { x = at[1], z = at[2], r = r, land = land }
end
local function with(...: any): { any }
	local all = {}
	for _, list in { ... } do
		if list.who then
			table.insert(all, list)
		else
			for _, it in list do
				table.insert(all, it)
			end
		end
	end
	return all
end
-- Sheep or goats standing about a place.
local function flock(land: string, who: string, id: string, at: { number }, count: number, follow: number?): { any }
	local list = {}
	for i = 1, count do
		local a = i * 2.4
		list[i] = one(land, who, id .. i, { at[1] + math.cos(a) * 1.1 * math.sqrt(i), at[2] + math.sin(a) * 1.1 * math.sqrt(i) }, { graze = true, follow = if follow then follow + i else nil })
	end
	return list
end
local function goal(title: string, work: { string }?, parts: { any }): any
	for _, part in parts do
		part.label = ADDED
	end
	return { kind = "goal", title = title, label = ADDED, work = work, parts = parts }
end
local function part(text: string, ...: string): any
	return { text = text, events = { ... } }
end
local function walkTo(text: string, event: string, land: string, at: { number }, r: number): any
	return { text = text, events = { "near:" .. event }, near = near(land, at, r) }
end
local function all(text: string, events: { string }): any
	return { text = text, events = events, need = #events }
end
local function message(title: string, text: string, label: string?): any
	return { kind = "message", title = title, text = text, label = label or ADDED }
end

-- The places the verses name, in their order, on a map with no distances.
local MARKS = { { "Haran", 0.82, 0.12 }, { "Sichem", 0.36, 0.34 }, { "Beth-el", 0.33, 0.66 } }
local NO_ROAD = "Only the places the verses name. The text gives no road and no distances."
local function map(title: string, marks: { any }, stays: number, text: string?): any
	return { kind = "cue", cue = "map", title = title, text = text or NO_ROAD, label = ADDED, marks = marks, stays = stays, seconds = 0 }
end

-- Haran --------------------------------------------------------------------
local H = "haran"
local function abram(at: { number }, more: any?): any
	return one(H, "Abram", "abram", at, more)
end
local HOUSEHOLD = {
	one(H, "Sarai", "sarai", { -24, 6 }, { face = { -18, 4 } }),
	one(H, "Lot", "lot", { -10, -4 }, { face = { -6, 0 } }),
	one(H, "CampWoman", "woman1", { -16.6, 2.4 }, { face = { -16, 1.4 }, says = says("Flour for the road. My arms will ache tonight.", "Have you seen my good water jar?") }),
	one(H, "CampWoman2", "woman2", { -21, 11 }, { face = { -18, 12 }, says = says("My mother lives behind that wall. I said goodbye at dawn.") }),
	one(H, "HerdA1", "herd1", { -3, 8 }, { face = { -8, 4 }, says = says("All of it, down and tied. Cloth, poles, ropes.", "Goats first, then sheep. Goats think they are in charge.") }),
	one(H, "HerdA2", "herd2", { 2, -8 }, { face = { 8, -18 }, says = says("How far is it? Nobody has told me. I do not think anybody can.") }),
	one(H, "CampGirl", "girl", { -8, 10 }, { path = { { -2, 12 }, { 2, 6 }, { -4, 4 } }, loop = true, pace = 2.2, says = says("Are we going past the river? I have never been past the river!") }),
}
local DONKEYS = {
	one(H, "donkey", "donkey1", { -8, 0.6 }, { face = { -8, -4 } }),
	one(H, "donkey", "donkey2", { -5, 0.6 }, { face = { -5, -4 } }),
	one(H, "donkey", "donkey3", { -2, 0.6 }, { face = { -2, -4 } }),
}
local HERDS = with(flock(H, "sheep", "sheepa", { 10, -24 }, 4), flock(H, "goat", "goata", { 22, 18 }, 3), flock(H, "sheep", "sheepb", { -30, -22 }, 3))
-- The household strung out along the road, walking ahead of the flock.
local CARAVAN = {
	abram({ 22, 1 }, { path = { { 34, 0 }, { 50, 0.5 }, { 66, 2 } }, pace = 1.2 }),
	one(H, "Sarai", "sarai", { 18, 2 }, { path = { { 34, 0 }, { 50, 0.5 }, { 68, 6 } }, pace = 1.2 }),
	one(H, "Lot", "lot", { 19, -1 }, { path = { { 34, -1 }, { 50, 0.5 }, { 66, -3 } }, pace = 1.2 }),
	one(H, "donkeyload", "donkey1", { 15, 1 }, { path = { { 34, 0.6 }, { 50, 0.5 }, { 74, 2 } }, pace = 1.15 }),
	one(H, "donkeyload", "donkey2", { 12, 0.4 }, { path = { { 34, 0 }, { 50, 0.5 }, { 76, 4 } }, pace = 1.15 }),
	one(H, "donkeyload", "donkey3", { 9.4, 1 }, { path = { { 34, 0.6 }, { 50, 0.5 }, { 78, 6 } }, pace = 1.15 }),
	one(H, "CampWoman", "woman1", { 13, 3 }, { path = { { 34, 1 }, { 50, 1 }, { 68, 16 } }, pace = 1.2, says = says("Stay between the tall stones. The river is deep beyond them.") }),
	one(H, "HerdA1", "herd1", { 14, -3 }, { path = { { 26, -2 }, { 33, -3 } }, pace = 1.3, says = says("Let them drink before they cross. They pull less.", "Walk in front. They will come after you.") }),
	one(H, "CampGirl", "girl", { 16, 3.4 }, { path = { { 34, 1 }, { 50, 1 }, { 64, 8 } }, pace = 1.25, says = says("The water is so cold!") }),
}
local FLOCK = with(flock(H, "sheep", "sheepa", { 2, 4 }, 4, 0), flock(H, "goat", "goata", { 0, 0 }, 3, 4), flock(H, "sheep", "sheepb", { -2, 2 }, 2, 7))
local LAMBS = { one(H, "sheep", "lamb1", { 24, -27 }, { scale = 0.6, graze = true }), one(H, "sheep", "lamb2", { 27, 29 }, { scale = 0.6, graze = true }) }
local EVENING = {
	abram({ 78, 8 }, { face = { 70, 12 } }),
	one(H, "Sarai", "sarai", { 79, 6 }, { face = { 72, 12 } }),
	one(H, "Lot", "lot", { 66, 2 }, { face = { 70, 10 } }),
	one(H, "CampWoman", "woman1", { 69, 18.5 }, { face = { 67, 16 }, says = says("Bread first. Then sleep. Then do it all again.") }),
	one(H, "HerdA1", "herd1", { 75, 17 }, { face = { 72, 12 }, says = says("Raise it, then peg it. The other way round, it falls on you.") }),
	one(H, "donkey", "donkey1", { 82, 14 }, { graze = true }),
	one(H, "donkey", "donkey2", { 84, 17 }, { graze = true }),
}

-- Canaan -------------------------------------------------------------------
local C = "canaan"
local RISE, TOP = Canaan.RISE, Canaan.LOOKOUT
local function walker(who: string, at: { number }, more: any?): any
	return one(C, who, string.lower(who), at, more)
end
local ALONE = walker("Abram", { RISE[1] - 1, RISE[2] - 1 }, { face = { -60, -70 } })
local BY_OAKS = with(
	walker("Sarai", { -18, -25 }, { face = { -30, -36 } }),
	walker("Lot", { -14, -29 }, { face = { -30, -40 } }),
	one(C, "HerdA1", "herd1", { -27, -32 }, { face = { -38, -42 }, says = says("The people of this land are watching us from the hills.") }),
	one(C, "CampGirl", "girl", { -24, -31 }, { face = { -38, -42 }, says = says("Those trees are older than anybody!") }),
	flock(C, "sheep", "sheepa", { -24, -37 }, 4),
	flock(C, "goat", "goata", { -20, -33 }, 3)
)
local ON_HILL = with(
	walker("Sarai", { -8, -14 }, { face = { 2, -20 } }),
	walker("Lot", { -3, -12 }, { face = { 3, -20 } }),
	one(C, "HerdA1", "herd1", { -12, -8 }, { face = { -2, -16 }, says = says("Beth-el that way, where the sun goes down. Hai over there.") }),
	one(C, "CampWoman", "woman1", { -6, -5 }, { face = { -2, -14 }, says = says("You can see for days from up here.") }),
	flock(C, "sheep", "sheepa", { 6, -8 }, 4),
	flock(C, "goat", "goata", { -14, -20 }, 3)
)
-- Later, back from the south, and "very rich in cattle" (GEN 13:2).
local RICH = with(
	walker("Abram", { 2, -19 }, { face = { 4, -22 } }),
	ON_HILL,
	flock(C, "ox", "oxen", { -24, -16 }, 3),
	flock(C, "sheep", "lots", { 24, 4 }, 5),
	one(C, "donkey", "donkey1", { -10, -24 }, { graze = true }),
	one(C, "HerdL1", "lot1", { 20, 6 }, { face = { 10, -2 }, says = says("This grass is ours. We were here first this morning.") })
)
local AT_WELL = with(
	one(C, "HerdL1", "lot1", { 8, 31 }, { face = { 13, 30 }, says = says("Wait, wait! We are not finished!", "Keep your sheep back!") }),
	one(C, "HerdL2", "lot2", { 16, 31 }, { face = { 9, 30 }, says = says("There is not enough grass on these hills for all of us.") }),
	one(C, "HerdL3", "lot3", { 12.6, 38.6 }, { face = { 14, 35 } }),
	one(C, "HerdA1", "herd1", { 3, 32 }, { path = { { 4.4, 31 }, { 2.4, 33 } }, loop = true, pace = 0.8, says = says("We have walked all morning, and you stand there talking!") }),
	one(C, "HerdA2", "herd2", { 1, 34 }, { face = { 8, 32 }, says = says("They always come before us. Always.") }),
	one(C, "CampBoy", "boy", { -6, 44 }, { face = { -2, 46 }, says = says("If one of ours runs, they all run. Keep them quiet.") }),
	flock(C, "sheep", "lots", { 18, 35 }, 6),
	flock(C, "sheep", "sheepa", { -14, 24 }, 5, 0),
	flock(C, "goat", "goata", { -12, 22 }, 3, 5)
)
local DOWN = { { 66, 4 }, { 74, 12 }, { 82, 24 } } -- Lot's way to the plain
local ON_HEIGHT = with(
	walker("Abram", { TOP[1] + 1, TOP[2] - 2 }, { face = { TOP[1] + 2.4, TOP[2] + 0.4 } }),
	walker("Lot", { TOP[1] + 2.6, TOP[2] + 0.6 }, { face = { TOP[1] + 1, TOP[2] - 2 } }),
	one(C, "HerdL1", "lot1", { 48, 12 }, { face = { 56, 2 } }),
	one(C, "HerdL2", "lot2", { 50, 14 }, { face = { 57, 2 } }),
	one(C, "HerdA1", "herd1", { 47, -8 }, { face = { 56, -2 } }),
	flock(C, "sheep", "lots", { 52, 18 }, 6)
)
local LEFT = with(
	walker("Abram", { TOP[1] + 2, TOP[2] - 2 }, { face = { 80, -30 } }),
	one(C, "HerdA1", "herd1", { 45, 4 }, { face = { 56, -2 }, says = says("It is quiet without them.") }),
	flock(C, "sheep", "sheepa", { 44, 8 }, 5),
	flock(C, "goat", "goata", { 40, 2 }, 3)
)
local FOLLOWING = with(flock(C, "sheep", "sheepa", { 48, 4 }, 5, 0), flock(C, "goat", "goata", { 46, 2 }, 3, 5), walker("Abram", { TOP[1] - 4, TOP[2] - 6 }, { path = { { 30, -16 }, { -2, -20 }, { -30, 30 }, { -38, 50 } }, pace = 1.4 }))
local AT_MAMRE = with(
	walker("Abram", { -35.4, 48 }, { face = { Canaan.ALTAR3[1], Canaan.ALTAR3[2] } }),
	walker("Sarai", { -47, 50 }, { face = { -40, 52 } }),
	one(C, "HerdA1", "herd1", { -42, 57.6 }, { face = { -40, 56 }, says = says("No more pegs to pull up tomorrow. I hope.") }),
	one(C, "CampWoman", "woman1", { -38, 57.4 }, { face = { -40, 56 }, says = says("Listen to the leaves. This is a good place.") }),
	one(C, "CampGirl", "girl", { -41.4, 54 }, { face = { -40, 56 }, says = says("How many stars are there? Has anybody counted?") }),
	flock(C, "sheep", "sheepa", { -26, 54 }, 5),
	flock(C, "goat", "goata", { -30, 66 }, 3),
	one(C, "donkey", "donkey1", { -52, 46 }, { graze = true })
)

local function leg(title: string, text: string, event: string, at: { number }, r: number, marks: { any }): { any }
	return {
		goal(title, nil, { walkTo(text, event, C, at, r) }),
		map("The land", marks, 5, "It fills in as you walk."),
	}
end
local WALK: { any } = {
	{ kind = "cue", cue = "light", fade = 4, seconds = 0 },
	{ kind = "cue", cue = "around", around = "flock", seconds = 0 },
	{ kind = "cue", cue = "people", cast = FOLLOWING, afresh = true, seconds = 0 },
}
do
	local marks = {}
	for i, it in {
		{ "Eastward", "Look out over the plain from the height", "east", { 60, 20 }, 7, { "Jordan", 0.9, 0.5 } },
		{ "Northward", "Lead the flock north-west, to the great trees of Moreh", "north", { -42, -46 }, 11, { "Moreh", 0.28, 0.14 } },
		{ "Westward", "Go down the western hills, toward Beth-el", "west", { -56, -12 }, 11, { "Beth-el", 0.12, 0.44 } },
		{ "Southward", "Follow the valley south, to the trees of Mamre", "south", { -40, 52 }, 12, { "Mamre", 0.3, 0.84 } },
	} :: { any } do
		table.insert(marks, it[6])
		for _, step in leg(it[1], it[2], it[3], it[4], it[5], table.clone(marks)) do
			table.insert(WALK, step)
		end
		if i == 1 then
			table.insert(WALK, message("All of it", "The camp is moving again. Walk the land from one end to the other, and the map will fill.", ADDED))
		end
	end
	for _, step in {
		{ kind = "cue", cue = "sleep", seconds = 2 },
		{ kind = "cue", cue = "people", cast = AT_MAMRE, afresh = true, seconds = 0 },
		{ kind = "cue", cue = "show", set = "canaan_mamre", seconds = 0 },
		{ kind = "travel", place = "mamre" },
		{ kind = "cue", cue = "light", light = "evening", fade = 0.5, seconds = 0.6 },
		{ kind = "cue", cue = "wake", seconds = 3 },
	} :: { any } do
		table.insert(WALK, step)
	end
end

return {
	s1_call = {
		place = "harancamp",
		as = ME,
		wear = "own",
		land = H,
		dark = true,
		around = "flock",
		plain = true, -- the herder does not hear GEN 12:1-3
		done = {},
		show = { "haran_tent", "haran_camp" },
		cast = with(abram(Haran.CALL, { face = { -10, 80 } }), HOUSEHOLD, DONKEYS, HERDS),
		when = {
			["GEN 12:1"] = { { cue = "look", aside = 11, at = Haran.CALL, high = 1.4, land = H, seconds = 2.5 } },
			["GEN 12:4"] = { { cue = "go", id = "abram", path = { { -20, 22 }, { -6, 6 } }, pace = 1.4 } },
			["GEN 12:5"] = { { cue = "swap", dark = true, from = "haran_camp", set = "haran_packed" } },
		},
		beats = {
			[1] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				message("Outside Haran", "You keep Abram's goats and sheep, outside the walls of the town. This morning he has walked away from the tents, alone.", PERIOD),
				{ kind = "pause", seconds = 5 },
			},
			[4] = {
				message("Strike the tent", "Everything you own has to fit on a donkey. One tent is left standing: yours.", ADDED),
				goal("Break camp", { "ropes" }, { all("Untie the four tent ropes", { "do:rope1", "do:rope2", "do:rope3", "do:rope4" }) }),
				goal("Break camp", { "lower" }, { part("Lift out the poles", "do:poles"), part("Roll up the goat-hair cloth", "do:roll") }),
				goal("Load the donkeys", { "load" }, { part("Tie on the rolled tent", "do:load1"), part("Tie on the poles", "do:load2"), part("Tie on a sack of grain", "do:load3") }),
				goal("Round up the flock", { "gather" }, { part("Call the sheep from the green ground, north-east", "do:gather1"), part("Call the goats by the river road, east", "do:gather2"), part("Call the sheep by the town well, north-west", "do:gather3") }),
				map("The way ahead", { MARKS[1] }, 9, "Nothing else is marked yet."),
				message("How far?", "The elders ask how many days it is. Nobody can tell them.", ADDED),
				{ kind = "pause", seconds = 7 },
				{ kind = "cue", cue = "sleep", seconds = 3 },
			},
		},
	},

	s2_journey = {
		place = "haranroad",
		as = ME,
		wear = "own",
		land = H,
		dark = true,
		around = "flock",
		plain = true, -- nor GEN 12:7
		done = {},
		cast = with(CARAVAN, FLOCK, LAMBS),
		when = {
			["GEN 12:6"] = { { cue = "look", at = { -52, -56 }, high = 5, land = C, seconds = 3 } },
			["GEN 12:7"] = {
				{ cue = "light", light = "bright", fade = 2.5, wait = 0.2 },
				{ cue = "around", around = "hush", wait = 0.2 },
				{ cue = "look", aside = 10, at = { RISE[1], RISE[2] }, high = 1.5, land = C, seconds = 2.5 },
			},
			["GEN 12:8"] = {
				{ cue = "go", id = "abram", path = { { 2.6, -20.6 } }, pace = 1.3 },
				{ cue = "show", set = "canaan_altar2", fade = 3, wait = 6, sound = "tap" },
			},
			["GEN 12:9"] = { { cue = "go", id = "abram", path = { { -4, 4 }, { -2, 30 } }, pace = 1.3 }, { cue = "go", id = "sarai", path = { { -6, 4 }, { -3, 30 } }, pace = 1.3, wait = 2 }, { cue = "go", id = "lot", path = { { -3, 6 }, { -1, 30 } }, pace = 1.3, wait = 2.6 } },
		},
		beats = {
			[1] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				goal("The river road", { "road" }, {
					part("Call the lamb that has strayed north of the road", "do:stray1"),
					part("Call the lamb that has strayed south of it", "do:stray2"),
					walkTo("Bring the flock to the water to drink", "bank", H, { 32, 0 }, 6),
				}),
				message("The ford", "The water is shallow between the marker stones, and deep on either side.", ADDED),
				goal("The ford", nil, { walkTo("Lead the flock across, between the stones", "landing", H, { 57, 2 }, 6) }),
				{ kind = "cue", cue = "light", light = "evening", fade = 5, seconds = 2 },
				{ kind = "cue", cue = "sleep", seconds = 2 },
				{ kind = "cue", cue = "people", cast = with(EVENING, flock(H, "sheep", "sheepa", { 62, 22 }, 4), flock(H, "goat", "goata", { 58, 16 }, 3)), afresh = true, seconds = 0 },
				{ kind = "cue", cue = "show", set = "haran_camp2", seconds = 0 },
				{ kind = "cue", cue = "show", set = "haran_flat2", seconds = 0 },
				{ kind = "travel", place = "harannight" },
				{ kind = "cue", cue = "wake", seconds = 2 },
				goal("Camp before dark", { "pitch" }, { part("Raise the tent poles", "do:raise"), all("Drive in the four pegs", { "do:tentpeg1", "do:tentpeg2", "do:tentpeg3", "do:tentpeg4" }), part("Light the fire", "do:light") }),
				{ kind = "cue", cue = "around", around = "camp", seconds = 0 },
				{ kind = "cue", cue = "light", light = "night", fade = 4, seconds = 4 },
				message("Many days", "Water in the morning, grass at noon, tents at dusk. You stop counting the days.", PERIOD),
				map("The way so far", { MARKS[1], MARKS[2] }, 8),
				{ kind = "pause", seconds = 7 },
				{ kind = "cue", cue = "sleep", seconds = 3 },
				{ kind = "cue", cue = "around", around = "flock", seconds = 0 },
				{ kind = "cue", cue = "people", cast = with(ALONE, BY_OAKS), afresh = true, seconds = 0 },
				{ kind = "cue", cue = "show", set = "canaan_camp1", seconds = 0 },
				{ kind = "travel", place = "moreh" },
				{ kind = "cue", cue = "light", fade = 0.5, seconds = 0.6 },
				{ kind = "cue", cue = "wake", seconds = 3 },
			},
			[4] = {
				{ kind = "cue", cue = "light", fade = 3, seconds = 0 },
				{ kind = "cue", cue = "around", around = "flock", seconds = 0 },
				goal("Stones for Abram", { "stones" }, { all("Carry fieldstones to the rise, one at a time", { "do:heap1", "do:heap2", "do:heap3" }) }),
				message("He builds it himself", "Abram takes each stone from where you set it down. He lets nobody help him lay them.", ADDED),
				{ kind = "cue", cue = "go", id = "abram", path = { { RISE[1] + 1.8, RISE[2] + 1.6 }, { RISE[1] - 1.8, RISE[2] + 1.2 }, { RISE[1] - 1.6, RISE[2] - 1.4 }, { RISE[1] + 1.6, RISE[2] - 1.4 } }, loop = true, pace = 0.8, seconds = 2 },
				{ kind = "cue", cue = "show", set = "canaan_altar1a", fade = 2, sound = "tap", seconds = 2 },
				goal("Stones for Abram", nil, { walkTo("Go back to the flock and watch", "watch", C, { -25, -35 }, 5) }),
				{ kind = "cue", cue = "look", aside = 9, at = { RISE[1], RISE[2] }, high = 1, land = C, seconds = 2 },
				{ kind = "cue", cue = "show", set = "canaan_altar1", fade = 3, sound = "tap", seconds = 4 },
				{ kind = "pause", seconds = 3 },
				{ kind = "cue", cue = "sleep", seconds = 3 },
				{ kind = "cue", cue = "people", cast = with(walker("Abram", { -4, -16 }, { face = { 4, -22 } }), ON_HILL), afresh = true, seconds = 0 },
				{ kind = "cue", cue = "swap", from = "canaan_camp1", set = "canaan_camp", seconds = 0 },
				{ kind = "travel", place = "bethel" },
				map("The way so far", { MARKS[1], MARKS[2], MARKS[3] }, 7),
				{ kind = "cue", cue = "wake", seconds = 3 },
			},
		},
	},

	s3_strife = {
		place = "bethel",
		as = ME,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		done = { "stones" },
		show = { "canaan_altar1", "canaan_altar2", "canaan_camp", "canaan_lots" },
		cast = RICH,
		when = {
			["GEN 13:4"] = { { cue = "look", aside = 10, at = Canaan.ALTAR, high = 1.2, land = C, seconds = 2.5 } },
			["GEN 13:5"] = { { cue = "look", at = { 24, -4 }, high = 1.5, land = C, seconds = 2.5 } },
			["GEN 13:8"] = { { cue = "look", aside = 12, at = { TOP[1] + 2, TOP[2] - 1 }, high = 1.4, land = C, seconds = 2 } },
			["GEN 13:10"] = { { cue = "look", at = { 150, 14, -2 }, high = 0, land = C, seconds = 4 } },
			["GEN 13:11"] = {
				{ cue = "go", id = "lot", group = true, path = DOWN, pace = 1.4, apart = 0.5 },
				{ cue = "look", at = { 72, 12 }, high = 1, land = C, seconds = 3, wait = 2 },
			},
			["GEN 13:12"] = { { cue = "show", set = "canaan_lotsplain", fade = 3 } },
		},
		beats = {
			[3] = {
				{ kind = "cue", cue = "sleep", seconds = 2 },
				{ kind = "cue", cue = "people", cast = AT_WELL, afresh = true, seconds = 0 },
				{ kind = "travel", place = "canaanwell" },
				{ kind = "cue", cue = "wake", seconds = 2 },
				message("The well", "One well, and two households. You can hear the shouting from here.", ADDED),
				goal("The crowded well", nil, { walkTo("Bring your flock to the spreading tree and wait there", "waittree", C, Canaan.WAIT, 5) }),
				{
					kind = "goal",
					title = "The crowded well",
					label = ADDED,
					work = { "wait" },
					parts = {
						{ text = "Keep the flock calm", label = ADDED, events = { "do:soothe1", "do:soothe2" }, need = 2 },
						{ text = "Wait your turn under the tree", label = ADDED, events = { "turn:1", "turn:2", "turn:3", "turn:4", "turn:5" }, need = 5 },
					},
					turn = {
						event = "turn:", need = 5, every = 5, land = C, x = Canaan.WAIT[1], z = Canaan.WAIT[2], r = 7, at = { 7.4, 33 }, spoil = "do:pushin",
						title = "Now it is worse", text = "The shouting doubles, and both flocks scatter from the water. Go back to the tree. You will have to wait all over again.", label = ADDED,
					},
				},
				{ kind = "cue", cue = "go", id = "lots", group = true, path = { { 28, 28 }, { 34, 14 } }, pace = 1.5, apart = 0.3, seconds = 0 },
				{ kind = "cue", cue = "go", id = "lot1", path = { { 20, 28 }, { 30, 14 } }, pace = 1.4, seconds = 0 },
				{ kind = "cue", cue = "go", id = "lot2", path = { { 24, 27 }, { 33, 13 } }, pace = 1.4, seconds = 0 },
				{ kind = "cue", cue = "go", id = "lot3", path = { { 20, 32 }, { 31, 16 } }, pace = 1.4, seconds = 2 },
				message("Your turn", "They are moving off at last, looking back over their shoulders.", ADDED),
				goal("Water for the flock", { "drink" }, { part("Draw water and fill the trough", "do:pour1"), part("Draw again for the second trough", "do:pour2") }),
				{ kind = "cue", cue = "settle", at = { 14, 37 }, room = 3, seconds = 5 },
				{ kind = "cue", cue = "sleep", seconds = 2 },
				{ kind = "cue", cue = "people", cast = ON_HEIGHT, afresh = true, seconds = 0 },
				{ kind = "cue", cue = "hide", set = "canaan_lots", seconds = 0 },
				{ kind = "travel", place = "lookout" },
				{ kind = "cue", cue = "wake", seconds = 3 },
			},
			[6] = {
				goal("The plain below", nil, { walkTo("Stand at the edge of the height and look east", "edge", C, { 62, 0 }, 5) }),
				{ kind = "cue", cue = "look", at = { 82, 24 }, high = 0, land = C, seconds = 3 },
				message("Going down", "Lot's tents and flocks are already small against the green. Nobody here says anything.", ADDED),
				{ kind = "pause", seconds = 7 },
			},
		},
	},

	s4_promise = {
		place = "lookout",
		stay = true,
		as = ME,
		wear = "own",
		land = C,
		around = "hush",
		plain = true, -- the herder does not hear GEN 13:14-17
		done = { "stones" },
		show = { "canaan_altar1", "canaan_altar2", "canaan_lotsplain" },
		light = "bright",
		cast = LEFT,
		when = {
			["GEN 13:14"] = { { cue = "look", aside = 12, at = { TOP[1] + 2, TOP[2] - 2 }, high = 1.5, land = C, seconds = 2.5 } },
			["GEN 13:18"] = {
				{ cue = "look", aside = 10, at = Canaan.ALTAR3, high = 1, land = C, seconds = 2.5 },
				{ cue = "show", set = "canaan_altar3", fade = 3, wait = 3, sound = "tap" },
			},
		},
		beats = {
			[2] = WALK,
			[4] = {
				{ kind = "cue", cue = "show", set = "canaan_mamrefire", fade = 1, seconds = 0 },
				{ kind = "cue", cue = "around", around = "camp", seconds = 0 },
				{ kind = "cue", cue = "light", light = "night", fade = 6, seconds = 5 },
				message("Under the trees", "The tents are up, and the fire is low. Sit a while.", PERIOD),
				goal("Nightfall", nil, { walkTo("Go and sit by the fire", "fire", C, { -39, 57.6 }, 3.4) }),
				{ kind = "cue", cue = "look", at = { -30, 20 }, high = 40, land = C, seconds = 6 },
				{ kind = "pause", seconds = 4 },
				{ kind = "cue", cue = "sleep", seconds = 4 },
			},
		},
	},
} :: { [string]: any }
