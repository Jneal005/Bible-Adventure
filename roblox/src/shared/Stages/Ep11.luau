--!strict
-- How episode 11 (GEN 25:27-34, 27:1-45, 28:10-22) is acted out. First the player
-- is an added shepherd in Isaac's camp, who sees what is done and takes no part
-- in it. From GEN 28:10 the player is Jacob, who went alone.

local Kit = require("../StageKit")
local Bethel = require("../Bethel")

local ADDED, PERIOD = Kit.ADDED, Kit.PERIOD
local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local ME, JACOB = "the shepherd", "Jacob"
local B, H = "beersheba", "bethel"

local function cue(name: string, more: any?): any
	local made = { kind = "cue", cue = name, seconds = 0 }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end
local function pause(seconds: number): any
	return { kind = "pause", seconds = seconds }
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
local function scene(cast: { any }, place: string, light: string?, around: string): { any }
	return {
		cue("sleep", { seconds = 2.5 }),
		cue("people", { cast = cast, afresh = true }),
		{ kind = "travel", place = place },
		cue("light", { light = light, fade = 0.5, seconds = 0.6 }),
		cue("around", { around = around }),
		cue("wake", { seconds = 2.5 }),
	}
end

-- The flock coming in, and the pottage (GEN 25:29).
local COOK = one(B, "Jacob", "jacob", { -9.4, 1.2 }, { face = { -8, 0 } })
local IN = with(
	COOK,
	one(B, "RebekahOlder", "rebekah", { -6, -4 }, { face = { -8, 0 } }),
	one(B, "IsaacOld", "isaac", { -9.6, -4.4 }, { face = { -6, 2 } }),
	one(B, "HerdA1", "herd1", { 31, 18 }, { face = { 34, 24 }, says = says("All of them? Good. The trough is dry, though.", "Smell that? Red lentils. I have thought of nothing else since noon.") }),
	one(B, "CampWoman", "woman1", { -13, 3.6 }, { face = { -8, 0 }, says = says("The fire wants wood, if you have the arms for it.") }),
	flock(B, "sheep", "sheepa", { 38, 36 }, 6, 0),
	flock(B, "goat", "goata", { 41, 33 }, 4, 6)
)

-- The blessing (GEN 27). Two tents: Isaac's, and the one where Rebekah stands.
local MORNING = with(
	one(B, "IsaacOld", "isaac", { -8.4, -4.2 }, { face = { -6, 0 } }),
	one(B, "Esau", "esau", { -7, -2.6 }, { face = { -8.4, -4.2 } }),
	one(B, "RebekahOlder", "rebekah", { -1, -5.4 }, { face = { -7, -3 } }),
	one(B, "Jacob", "jacob", { 3, -5 }, { face = { -1, -5 } }),
	one(B, "CampWoman", "woman1", { -13, 3.6 }, { face = { -8, 0 } }),
	flock(B, "sheep", "sheepa", { 24, -20 }, 6),
	flock(B, "goat", "goata", { 18, -11 }, 4)
)
local PASTURE = with(
	one(B, "HerdA1", "herd1", { 40, 2 }, { follow = 9, says = says("The grass is better out there. We will be gone until evening.", "There was whispering by the tents when we left. Did you hear it?") }),
	flock(B, "sheep", "sheepa", { 36, 6 }, 6, 0),
	flock(B, "goat", "goata", { 38, 8 }, 2, 6)
)
local SMOOTH = with(
	one(B, "IsaacOld", "isaac", { -8.4, -4.2 }, { face = { -7, -2.4 } }),
	one(B, "JacobEsau", "jacob", { -6.8, -2 }, { face = { -8.4, -4.2 } }),
	one(B, "RebekahOlder", "rebekah", { 0.4, -5.2 }, { face = { -7, -3 } }),
	one(B, "CampWoman", "woman1", { -14, 4.6 }, { face = { -18, 8 }, says = says("Do not ask me. I have seen nothing.") }),
	flock(B, "sheep", "sheepa", { 24, -20 }, 6),
	flock(B, "goat", "goata", { 18, -11 }, 2)
)
local TENSE = with(
	one(B, "IsaacOld", "isaac", { -10, -5.6 }, { face = { -10, -9 } }),
	one(B, "Esau", "esau", { -32, 16 }, { face = { -50, 34 } }),
	one(B, "RebekahOlder", "rebekah", { 1.4, -5 }, { face = { 3, -5 } }),
	one(B, "Jacob", "jacob", { 3, -4.8 }, { face = { 1, -5 } }),
	one(B, "HerdA1", "herd1", { -10.4, -2 }, { face = { -8, 0 }, says = says("Nobody is talking tonight. Not even the dogs.") }),
	one(B, "CampWoman", "woman1", { -11.4, 2 }, { face = { -8, 0 }, says = says("Leave him be. He wants nothing from us.") }),
	flock(B, "sheep", "sheepa", { 24, -20 }, 6)
)

return {
	s1_pottage = {
		place = "beereast",
		as = ME,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "evening",
		around = "flock",
		plain = true,
		show = { "beersheba_tents", "beersheba_wood", "beersheba_pottage" },
		cast = IN,
		when = {
			["GEN 25:27"] = { { cue = "look", aside = 12, at = { -9.4, 1.2 }, high = 1, land = B, seconds = 2 } },
			["GEN 25:29"] = {
				one(B, "Esau", "esau", { 8, 12 }, { cue = "walk", path = { { -5.6, 2 } }, pace = 1.1 }),
				{ cue = "look", aside = 12, at = { 2, 7 }, high = 1, land = B, seconds = 2 },
			},
			["GEN 25:31"] = { { cue = "look", aside = 12, at = { -7.4, 1.4 }, high = 1, land = B, seconds = 2 } },
			["GEN 25:34"] = { { cue = "go", id = "esau", path = { { 4, 10 }, { 20, 30 } }, pace = 1.7, wait = 5 } },
		},
		beats = {
			[1] = steps(
				message("Isaac's camp", "Many years have gone by. Isaac and Rebekah have two grown sons, and you keep their flocks.", ADDED),
				goal("Evening", nil, { walkTo("Bring the flock in to the well", "flockin", B, { 30, 19 }, 5) }),
				cue("settle", { at = { 33, 20 }, room = 4 })
			),
			[3] = steps(
				goal("Camp chores", { "beerflock", "firewood" }, {
					part("Draw water and fill the trough for the flock", "do:flockpour"),
					part("Bring split wood to the fire, where Jacob is cooking", "do:feedfire"),
				}),
				cue("swap", { from = "beersheba_pottage", set = "beersheba_cooking", fade = 1, seconds = 1 }),
				pause(3)
			),
		},
	},

	s2_blessing = {
		place = "beerfeast",
		as = ME,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "beersheba_tents" },
		cast = MORNING,
		when = {
			["GEN 27:1"] = { { cue = "look", aside = 12, at = { -7.8, -3.4 }, high = 1.2, land = B, seconds = 2 } },
			["GEN 27:5"] = {
				{ cue = "go", id = "esau", path = { { -14, 8 }, { -30, 30 } }, pace = 2, gone = true },
				{ cue = "look", aside = 10, at = { 0, -5.2 }, high = 1.2, land = B, seconds = 3 },
			},
			["GEN 27:6"] = { { cue = "go", id = "jacob", path = { { 0.8, -4.6 } }, pace = 1.3 } },
			["GEN 27:14"] = { { cue = "go", id = "jacob", path = { { 12, -9 }, { 3, -5 } }, pace = 2.4 } },
			["GEN 27:16"] = { { cue = "change", id = "jacob", who = "JacobEsau" } },
			["GEN 27:18"] = { { cue = "look", aside = 12, at = { -7.6, -3 }, high = 1.2, land = B, seconds = 2 } },
			["GEN 27:30"] = {
				{ cue = "go", id = "jacob", path = { { 1.4, -4.6 } }, pace = 2 },
				one(B, "EsauVenison", "esau", { -24, 16 }, { cue = "walk", path = { { -12, 5 }, { -6.8, -2 } }, pace = 2 }),
				{ cue = "look", aside = 10, at = { -14, 6 }, high = 1.2, land = B, seconds = 3 },
			},
			["GEN 27:32"] = { { cue = "look", aside = 12, at = { -7.6, -3 }, high = 1.2, land = B, seconds = 2 } },
			["GEN 27:34"] = { { cue = "light", light = "dim", fade = 5 }, { cue = "face", at = { -6.8, -2 } } },
			["GEN 27:41"] = { { cue = "go", id = "esau", path = { { -12, 6 }, { -32, 16 } }, pace = 2.2 } },
			["GEN 27:42"] = { { cue = "look", aside = 12, at = { 1, -5 }, high = 1.2, land = B, seconds = 3 } },
		},
		beats = {
			[3] = steps(
				scene(PASTURE, "beerhome", nil, "flock"),
				cue("look", { aside = 6, at = { 46, -14 }, high = 0, land = B, seconds = 2 }),
				message("Out with the flock", "You are sent to the far pasture for the day. Whatever is happening at the tents, you are not part of it.", ADDED),
				goal("The far pasture", { "counting" }, {
					walkTo("Lead the flock east to the green field", "farpasture", B, { 46, -14 }, 6),
					part("Count the goats", "do:countgoats"),
				}),
				cue("settle", { at = { 46, -16 }, room = 5 }),
				pause(4),
				scene(SMOOTH, "beerfeast", "evening", "camp"),
				message("Something is wrong", "Those are Esau's clothes. But you know that walk, and it is not Esau's.", ADDED),
				pause(5)
			),
			[7] = steps(
				scene(TENSE, "beerfeast", "sunset", "camp"),
				cue("show", { set = "beersheba_fire" }),
				goal("A quiet camp", { "quiet" }, {
					walkTo("Walk past Esau, who stands by himself at the edge of the camp", "pastesau", B, { -26, 13 }, 5),
					part("Cover the coals for the night", "do:covercoals"),
				}),
				cue("light", { light = "night", fade = 4, seconds = 2 }),
				cue("hide", { set = "beersheba_fire", fade = 2 }),
				pause(3),
				cue("change", { id = "jacob", who = "JacobGoing" }),
				cue("go", { id = "jacob", path = { { 6, 2 }, { 18, 0 }, { 36, -30 } }, pace = 1.5 }),
				cue("look", { aside = 10, at = { 8, 1 }, high = 1.2, land = B, seconds = 3 }),
				message("In the dark", "A staff, a small bag, and nobody beside him.", ADDED),
				pause(8),
				cue("sleep", { seconds = 3 })
			),
		},
	},

	s3_flight = {
		place = "bethelroad",
		as = JACOB,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		around = "hush",
		cast = {},
		beats = {
			[1] = steps(message("You are Jacob", "From here you walk in Jacob's place, alone. He says only what the Bible gives him to say.", ADDED), pause(4)),
			[3] = steps(
				goal("Alone", { "flight" }, {
					part("Find water: there is a spring west of the first stone pile", "do:bethelspring"),
					walkTo("Follow the stone piles north, up into the hills", "halfway", H, Bethel.HALF, 6),
				}),
				cue("light", { light = "sunset", fade = 6, seconds = 1 }),
				message("The sun is going down", "There is no house in sight, and no tent.", ADDED),
				goal("Before it is dark", nil, { walkTo("Climb on to the open hilltop", "hilltop", H, Bethel.TOP, 8) }),
				cue("light", { light = "night", fade = 6, seconds = 1 }),
				cue("around", { around = "camp" }),
				goal("A place to sleep", { "night" }, { part("Choose a stone, and set it down for a pillow", "do:liedown") }),
				pause(3)
			),
		},
	},

	s4_dream = {
		place = "betheltop",
		as = JACOB,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		light = "dream",
		around = "none",
		show = { "bethel_ladder", "bethel_above" },
		done = { "night" },
		cast = Bethel.angels(),
		when = {
			["GEN 28:12"] = { { cue = "look", aside = 11, at = { 0, -80 }, high = 13, land = H, seconds = 5 } },
			["GEN 28:13"] = { { cue = "look", aside = 9, at = { 0, -100 }, high = 52, land = H, seconds = 4 } },
		},
		before = {
			["GEN 28:16"] = steps(
				cue("sleep", { seconds = 3 }),
				cue("people", { cast = {}, afresh = true }),
				cue("hide", { set = "bethel_ladder" }),
				cue("hide", { set = "bethel_above" }),
				{ kind = "travel", place = "betheltop" },
				cue("around", { around = "camp" }),
				cue("light", { light = "night", fade = 0.5 }),
				cue("wake", { seconds = 3 })
			),
		},
		beats = {
			[2] = steps(
				goal("The ladder", nil, { walkTo("Walk toward the foot of it", "ladderfoot", H, { 0, -48 }, 4) }),
				message("Up and down", "Shapes of light go up, and shapes of light come down. You cannot follow them. You can only look.", ADDED),
				cue("look", { aside = 14, at = { 0, -90 }, high = 42, land = H, seconds = 4 }),
				pause(12)
			),
			[5] = steps(
				cue("light", { light = "dawn", fade = 5, seconds = 4 }),
				cue("around", { around = "hush" }),
				goal("Early in the morning", { "pillar" }, {
					part("Set up the stone that was your pillow", "do:pillar"),
					part("Take the oil from the bag, and pour it on the top", "do:pouroil"),
				}),
				cue("light", { fade = 6, seconds = 2 }),
				cue("look", { aside = 25, at = { 1, -35.6 }, high = 0.5, land = H, seconds = 4 })
			),
		},
	},
} :: { [string]: any }
