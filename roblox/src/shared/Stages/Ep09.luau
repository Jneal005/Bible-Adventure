--!strict
-- How episode 9 (GEN 21:1-7 and 22:1-19) is acted out. The player is an added
-- servant, one of the "two of his young men" (GEN 22:3). They never hear God, and
-- never go up the mountain: GEN 22:9-14 is read while they look at it from below.
-- No altar, knife or binding is drawn.

local Kit = require("../StageKit")
local Moriah = require("../Moriah")

local ADDED, PERIOD = Kit.ADDED, Kit.PERIOD
local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local ME = "the young man"


local B, M = "beersheba", "moriah"
local NOTE = "Creative reconstruction"

-- The feast (added), and the years after it.
local FEAST = {
	one(B, "SarahBaby", "sarah", { -9.4, -3.6 }, { face = { -7, 4 } }),
	one(B, "Abraham", "abraham", { -7, -3.8 }, { face = { -7, 6 } }),
	one(B, "YoungMan", "young", { -4, 8 }, { face = { -8, 4 }, says = says("My father's father would not believe it. A son, at a hundred!", "Eat! When will there be another day like this one?") }),
	one(B, "CampWoman", "woman1", { -11.6, 7.4 }, { face = { -8, 3 }, says = says("I laughed until I had to sit down.", "He has such small hands.") }),
	one(B, "CampWoman2", "woman2", { -12.2, 2 }, { face = { -8, 0 }, says = says("The bread is there, in the basket. Mind, it is hot!") }),
	one(B, "HerdA1", "herd1", { -8.4, 8.4 }, { face = { -8, 3 }, says = says("We will hear the singing from here to the sea.") }),
	one(B, "CampGirl", "girl", { -3, 2 }, { path = { { 2, 5 }, { -1, 10 }, { -13, 10 }, { -3, 2 } }, loop = true, pace = 2.4, says = says("Can I hold him? Please, can I hold him?") }),
	one(B, "CampBoy", "boy", { -14, 9 }, { path = { { -3, 11 }, { 3, 4 }, { -14, 9 } }, loop = true, pace = 2.3 }),
}
local FLOCK = with(flock(B, "sheep", "sheepa", { 24, -20 }, 5), flock(B, "goat", "goata", { 34, 4 }, 3))
local LITTLE = with(
	one(B, "IsaacSmall", "isaac", { -4, 5 }, { follow = 1, pace = 1.7 }),
	one(B, "Sarah", "sarah", { -8, -4 }, { face = { 4, 2 } }),
	one(B, "sheep", "lamb", { 20, -12.6 }, { scale = 0.5, face = { 16, -8 } }),
	one(B, "HerdA1", "herd1", { 22, -13.4 }, { face = { 20, -10 }, says = says("Born in the night. Gently, now, both of you.") }),
	one(B, "CampWoman", "woman1", { -10.6, 1 }, { face = { -8, 0 }, says = says("That child goes wherever you go.") }),
	FLOCK
)
local BIGGER = with(
	one(B, "IsaacBoy", "isaac", { -1, 7 }, { follow = 1, pace = 1.8 }),
	one(B, "Sarah", "sarah", { -8, -4 }, { face = { 4, 2 } }),
	one(B, "YoungMan", "young", { 22, 11 }, { face = { 26, 14 }, says = says("Careful at the rim. It is deep, and older than any of us.") }),
	FLOCK
)

-- The night, and early in the morning (GEN 22:1-3).
local NIGHT = with(one(B, "Abraham", "abraham", { -34, 22 }, { face = { -50, 40 } }), FLOCK)
local LEAVING = {
	one(B, "Abraham", "abraham", { 12.4, 4.4 }, { face = { 10, 3.4 } }),
	one(B, "Isaac", "isaac", { 8, 11.4 }, { face = { 6, 8 } }),
	one(B, "YoungMan", "young", { 2.4, 11 }, { face = { 6, 8 }, says = says("It is hardly light. Did he tell you where we are going?", "Fill the skin right up. I do not know how far it is.") }),
	one(B, "donkey", "donkey1", { 6, 8 }, { face = { 12, 10 } }),
}

-- The road. Abraham and Isaac walk ahead; the donkey comes after the player.
local function road(from: number, to: number, x: number, z: number): { any }
	local path = {}
	for i = from, to do
		table.insert(path, Moriah.PATH[i])
	end
	local start = Moriah.PATH[from - 1]
	return {
		one(M, "Abraham", "abraham", { start[1] + x, start[2] + z }, { path = path, pace = 1.75 }),
		one(M, "Isaac", "isaac", { start[1] + x + 1, start[2] + z + 1 }, { path = path, pace = 1.7 }),
	}
end
local function coming(at: { number }, ...: string): { any }
	return {
		one(M, "YoungMan", "young", { at[1], at[2] }, { follow = 2, pace = 1.7, says = says(...) }),
		one(M, "donkeywood", "donkey1", { at[1] - 1, at[2] + 2 }, { follow = 1, pace = 1.6 }),
	}
end
local DAY1 = with(road(2, 3, 2, -4), coming({ -62, 77 }, "Quiet, isn't it? I keep wanting to sing, and then I look at him.", "Wood, and fire. But I see nothing else."))
local DAY2 = with(road(4, 6, 7, 1), coming({ -44, 49 }, "Did you sleep? He did not. He was looking at the sky.", "Somebody should see to those stones."))
local DAY3 = with(road(7, 9, 4, -5), coming({ 26, 36 }, "The third day. My feet are sure of it."))
local W = Moriah.WAIT
local HERE = {
	one(M, "Abraham", "abraham", { W[1] - 1, W[2] - 6 }, { path = { { W[1] - 1, W[2] - 6 }, { W[1] - 1, W[2] - 6.3 } }, pace = 2.2, face = { 4, -40 } }),
	one(M, "Isaac", "isaac", { W[1] + 1.4, W[2] - 5 }, { path = { { W[1] + 1.4, W[2] - 5 }, { W[1] + 1, W[2] - 5.1 } }, pace = 2.2, face = { 5, 0 } }),
	one(M, "YoungMan", "young", { 14.6, 11.6 }, { path = { { 14.6, 11.6 } }, face = { 6, 4 }, says = says("So we wait. I am not sorry to sit down.", "I can still see them. There, below the dark trees.") }),
	one(M, "donkeywood", "donkey1", { 12, 5.2 }, { path = { { 12, 5.2 } }, face = { 6, 4 } }),
}
local WAITING = { HERE[3], one(M, "donkey", "donkey1", { 12, 5.2 }, { graze = true }) }
local UP = Moriah.UP
local DOWN = {}
for i = #UP - 1, 1, -1 do
	table.insert(DOWN, UP[i])
end
local function back(...: { number }): { { number } }
	local path = table.clone(DOWN)
	for _, at in { ... } do
		table.insert(path, at)
	end
	return path
end

-- Home at Beer-sheba (GEN 22:19).
local HOME = with(
	one(B, "Abraham", "abraham", { 24, 5 }, { path = { { 10, 4 }, { -4, 1 } }, pace = 1.3 }),
	one(B, "Isaac", "isaac", { 25, 3.4 }, { path = { { 10, 2 }, { -5.6, -3 } }, pace = 1.5 }),
	one(B, "Sarah", "sarah", { -7, -4 }, { face = { 10, 0 } }),
	one(B, "YoungMan", "young", { 30, 7 }, { follow = 2, says = says("Home. I could sleep until the new moon.") }),
	one(B, "donkey", "donkey1", { 32, 5 }, { follow = 1 }),
	one(B, "CampWoman", "woman1", { -11, 1 }, { face = { -8, 0 }, says = says("You are back! Sit, sit. There is bread.") }),
	one(B, "CampGirl", "girl", { -3, 3 }, { face = { 14, 4 }, says = says("They're back! They're back!") }),
	FLOCK
)

local function later(cast: { any }, title: string, text: string): { any }
	return {
		{ kind = "cue", cue = "sleep", seconds = 2 },
		{ kind = "cue", cue = "people", cast = cast, afresh = true, seconds = 0 },
		{ kind = "cue", cue = "wake", seconds = 2 },
		message(title, text, NOTE),
	}
end
local function steps(...: { any }): { any }
	local list = {}
	for _, some in { ... } do
		for _, step in if some.kind then { some } else some do
			table.insert(list, step)
		end
	end
	return list
end
local function night(fire: string?): { any }
	local list = { { kind = "cue", cue = "light", light = "night", fade = 5, seconds = 4 }, { kind = "cue", cue = "around", around = "camp", seconds = 0 } } :: { any }
	if fire then
		table.insert(list, { kind = "cue", cue = "show", set = fire, fade = 1, seconds = 1 })
	end
	table.insert(list, { kind = "pause", seconds = 4 })
	table.insert(list, { kind = "cue", cue = "sleep", seconds = 3 })
	return list
end
local function morning(cast: { any }, place: string): { any }
	return {
		{ kind = "cue", cue = "people", cast = cast, afresh = true, seconds = 0 },
		{ kind = "travel", place = place },
		{ kind = "cue", cue = "light", fade = 0.5, seconds = 0.6 },
		{ kind = "cue", cue = "around", around = "hush", seconds = 0 },
		{ kind = "cue", cue = "wake", seconds = 3 },
	}
end
local SUMMIT = { Moriah.TOP[1], Moriah.TOP[2], Moriah.HEIGHT - 3 }

return {
	s1_isaac = {
		place = "beerfeast",
		as = ME,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "beersheba_tents", "beersheba_feast" },
		cast = FEAST,
		when = {
			["GEN 21:2"] = { { cue = "look", aside = 14, at = { -8.4, -3.6 }, high = 1.2, land = B, seconds = 2.5 } },
		},
		beats = {
			[3] = steps(
				goal("The feast", { "feast" }, {
					part("Carry the bread to the mats", "do:laybread"),
					part("Carry the milk", "do:laymilk"),
					part("Carry the figs", "do:layfruit"),
				}),
				message("All that hear", "The whole camp is laughing, and nobody wants to be the first to stop.", NOTE),
				{ kind = "pause", seconds = 6 },
				later(LITTLE, "Some years later", "He can walk now, and he has decided to walk after you."),
				{ kind = "cue", cue = "hide", set = "beersheba_feast", seconds = 0 },
				goal("The one who follows you", { "lambs" }, { part("Take Isaac to the fold, east of the tents, and show him the new lamb", "do:newlamb") }),
				{ kind = "pause", seconds = 5 },
				later(BIGGER, "Years go by", "He asks about everything: the stars, the goats, why the well is so deep."),
				goal("Water with Isaac", { "beerwell" }, { part("Draw water at the well and fill the trough", "do:beerpour") }),
				{ kind = "pause", seconds = 5 },
				{ kind = "cue", cue = "sleep", seconds = 3 }
			),
		},
	},

	s2_journey = {
		place = "beernight",
		as = ME,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "night",
		around = "camp",
		plain = true, -- the player does not hear GEN 22:1-2
		show = { "beersheba_tents", "beersheba_fire" },
		cast = NIGHT,
		when = {
			["GEN 22:1"] = { { cue = "look", aside = 10, at = { -34, 22 }, high = 1.4, land = B, seconds = 2 } },
			["GEN 22:4"] = { { cue = "look", aside = 8, at = SUMMIT, high = 0, land = M, seconds = 4 } },
			["GEN 22:5"] = { { cue = "look", aside = 12, at = { W[1] - 1, W[2] - 6 }, high = 1.4, land = M, seconds = 2 } },
		},
		beats = {
			[2] = steps(
				{ kind = "cue", cue = "sleep", seconds = 2 },
				{ kind = "cue", cue = "people", cast = LEAVING, afresh = true, seconds = 0 },
				{ kind = "cue", cue = "hide", set = "beersheba_fire", seconds = 0 },
				{ kind = "cue", cue = "show", set = "beersheba_wood", seconds = 0 },
				{ kind = "travel", place = "beerfeast" },
				{ kind = "cue", cue = "light", light = "dawn", fade = 0.5, seconds = 0.6 },
				{ kind = "cue", cue = "around", around = "hush", seconds = 0 },
				{ kind = "cue", cue = "look", aside = 14, at = { 12, 4 }, high = 1.2, land = B, seconds = 0.2 },
				{ kind = "cue", cue = "wake", seconds = 3 }
			),
			[4] = steps(
				goal("Early in the morning", { "leave" }, {
					part("Fill a water skin at the well and hang it on the donkey", "do:loadskin"),
					part("Tie the split wood on the donkey", "do:loadwood"),
				}),
				{ kind = "cue", cue = "sleep", seconds = 2 },
				morning(DAY1, "moriahroad"),
				message("The first day", "Nobody says much. Piles of stones mark the way, and the donkey comes after you.", ADDED),
				goal("The first day", { "day1" }, {
					part("Find the spring, west of the first turning, and fill the skins", "do:spring"),
					walkTo("Follow the stone piles to the first resting place", "camp1", M, Moriah.CAMP1, 6),
				}),
				{ kind = "cue", cue = "light", light = "evening", fade = 4, seconds = 1 },
				goal("Before dark", { "dusk1" }, {
					all("Gather dry brush for the fire", { "do:brush1", "do:brush2", "do:brush3" }),
					part("Light the fire", "do:fire1"),
				}),
				night(),
				{ kind = "cue", cue = "hide", set = "moriah_fire1", seconds = 0 },
				morning(DAY2, "moriahcamp1"),
				goal("The second day", { "day2" }, {
					all("Roll the fallen stones off the path", { "do:fallen1", "do:fallen2", "do:fallen3" }),
					walkTo("Bring the donkey on to the second resting place", "camp2", M, Moriah.CAMP2, 6),
					part("Give the donkey water there", "do:givewater"),
				}),
				{ kind = "cue", cue = "light", light = "evening", fade = 3, seconds = 2 },
				night("moriah_fire2"),
				{ kind = "cue", cue = "hide", set = "moriah_fire2", seconds = 0 },
				morning(DAY3, "moriahcamp2"),
				goal("The third day", nil, { walkTo("Follow the path to the open ground", "third", M, W, 7) }),
				{ kind = "cue", cue = "people", cast = HERE, seconds = 0 }
			),
		},
	},

	s3_waiting = {
		place = "moriahwait",
		stay = true,
		as = ME,
		wear = "own",
		land = M,
		around = "hush",
		plain = true,
		cast = HERE,
		when = {
			["GEN 22:6"] = {
				{ cue = "change", id = "isaac", who = "IsaacWood" },
				{ cue = "change", id = "abraham", who = "AbrahamFire" },
				{ cue = "change", id = "donkey1", who = "donkey" },
				{ cue = "look", aside = 12, at = { W[1], W[2] - 5.6 }, high = 1.3, land = M, seconds = 2 },
			},
			["GEN 22:8"] = {
				{ cue = "go", id = "abraham", path = UP, pace = 1.7, gone = true, wait = 2 },
				{ cue = "go", id = "isaac", path = UP, pace = 1.7, gone = true, wait = 2.9 },
			},
			["GEN 22:9"] = { { cue = "look", aside = 8, at = SUMMIT, high = 0, land = M, seconds = 4 } },
			["GEN 22:11"] = { { cue = "look", aside = 8, at = SUMMIT, high = 10, land = M, seconds = 5 } },
		},
		beats = {
			[2] = steps(
				goal("Wait with the donkey", { "wait" }, {
					part("Tie the donkey's rope to the olive tree", "do:tether"),
					part("Gather dry grass and feed it", "do:fodderlay"),
				}),
				message("Far up the slope", "Two small figures are climbing. Every time you look, they are smaller.", ADDED),
				{ kind = "cue", cue = "look", aside = 8, at = { 4, -40, 12 }, high = 0, land = M, seconds = 3 },
				{ kind = "pause", seconds = 14 },
				{ kind = "cue", cue = "people", cast = WAITING, seconds = 0 },
				message("Over the top", "They are gone from sight. There is only the wind in the grass.", ADDED),
				{ kind = "pause", seconds = 6 }
			),
			[8] = {
				{ kind = "cue", cue = "show", set = "moriah_smoke", fade = 6, seconds = 1 },
				{ kind = "cue", cue = "look", aside = 8, at = SUMMIT, high = 4, land = M, seconds = 5 },
				{ kind = "pause", seconds = 5 },
			},
		},
	},

	s4_promise = {
		place = "moriahwait",
		stay = true,
		as = ME,
		wear = "own",
		land = M,
		around = "hush",
		plain = true,
		show = { "moriah_smoke" },
		cast = WAITING,
		when = {
			["GEN 22:15"] = { { cue = "look", aside = 8, at = SUMMIT, high = 8, land = M, seconds = 4 } },
			["GEN 22:19"] = {
				one(M, "Abraham", "abraham", { UP[5][1], UP[5][2] }, { cue = "walk", path = { UP[4], UP[3], UP[2], UP[1], { 5, 5 } }, pace = 2 }),
				one(M, "Isaac", "isaac", { UP[5][1] + 1, UP[5][2] + 2 }, { cue = "walk", path = { UP[4], UP[3], UP[2], UP[1], { 10.6, 5 } }, pace = 2.5 }),
				{ cue = "look", aside = 8, at = { 6, -43, 14 }, high = 0, land = M, seconds = 3 },
			},
		},
		beats = {
			[3] = steps(
				{ kind = "pause", seconds = 12 },
				message("Two of them", "Both of them are coming back down. Isaac runs the last of it, and takes the donkey's rope from your hand.", ADDED),
				{ kind = "pause", seconds = 8 },
				{ kind = "cue", cue = "go", id = "isaac", path = { { 22, 9 }, { 35, 20 } }, pace = 1.6, seconds = 0 },
				{ kind = "cue", cue = "go", id = "donkey1", path = { { 22, 10 }, { 34, 20 } }, pace = 1.5, wait = 1, seconds = 0 },
				{ kind = "cue", cue = "go", id = "abraham", path = { { 22, 9 }, { 33, 19 } }, pace = 1.4, wait = 1, seconds = 0 },
				{ kind = "cue", cue = "go", id = "young", path = { { 24, 11 }, { 33, 22 } }, pace = 1.4, wait = 2, seconds = 0 },
				goal("Together", nil, { walkTo("Walk with them, back along the path", "homeward", M, { 33, 19 }, 7) }),
				{ kind = "cue", cue = "sleep", seconds = 3 },
				{ kind = "cue", cue = "people", cast = HOME, afresh = true, seconds = 0 },
				{ kind = "cue", cue = "show", set = "beersheba_tents", seconds = 0 },
				{ kind = "cue", cue = "show", set = "beersheba_fire", seconds = 0 },
				{ kind = "travel", place = "beerhome" },
				{ kind = "cue", cue = "light", light = "evening", fade = 0.5, seconds = 0.6 },
				{ kind = "cue", cue = "around", around = "camp", seconds = 0 },
				{ kind = "cue", cue = "wake", seconds = 3 },
				goal("Beer-sheba", nil, { walkTo("Walk home to the fire", "hearth", B, { -8, 0 }, 5) }),
				{ kind = "cue", cue = "light", light = "sunset", fade = 4, seconds = 2 },
				{ kind = "pause", seconds = 6 },
				{ kind = "cue", cue = "sleep", seconds = 4 }
			),
		},
	},
} :: { [string]: any }
