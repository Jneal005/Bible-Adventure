--!strict
-- How episode 5 (GEN 6:5-9:17) is acted out. The player is Japheth, one of the
-- eight who went in (GEN 7:13), and says nothing, for the text gives him no
-- words. The people of the towns are never met, and nobody is shown in the
-- water: the flood is heard and felt from inside, and seen only as a grey sea.

local Ararat = require("../Ararat")
local Ark = require("../Ark")
local Hold = require("../Hold")
local Valley = require("../Valley")

local ADDED = "Gameplay addition"
local PERIOD = "Creative reconstruction"
local ME = "Japheth"
local LOW, MIDDLE, HIGH = Hold.DECKS[1], Hold.DECKS[2], Hold.DECKS[3]
local SILL = Valley.SILL

local function near(land: string, at: { number }, r: number): any
	return { x = at[1], z = at[2], y = at[3], r = r, land = land }
end
local function one(land: string, who: string, at: { number }, more: any?): any
	local made = { who = who, id = who, land = land, at = at }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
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
-- "count" of a kind round a point. "from" makes them walk in from somewhere.
local function herd(land: string, kind: string, id: string, count: number, at: { number }, from: { number }?, spread: number?): { any }
	local list = {}
	for i = 1, count do
		local a, out = i * 2.4, (spread or (if kind == "ox" then 1.7 elseif kind == "dove" or kind == "tortoise" or kind == "hare" then 0.6 else 1.1)) * math.sqrt(i)
		local spot: { number } = { at[1] + math.cos(a) * out, at[2] + math.sin(a) * out, at[3] }
		local begin: { number } = if from then { from[1] + math.cos(a) * out, from[2] + math.sin(a) * out } else spot
		table.insert(list, { who = kind, id = id .. "_" .. i, land = land, at = begin, path = if from then { spot } else nil, pace = if from then 2.6 else nil, graze = kind ~= "lion" and kind ~= "leopard" })
	end
	return list
end

-- The valley.
local function family(working: boolean): { any }
	return {
		one("valley", "Noah", { 20, -11 }, { face = { 14, -24 } }),
		one("valley", "Shem", { -20, -12 }, if working then { path = { { -20, -18 }, { -3, -19 }, { -20, -12 } }, loop = true, pace = 1.1 } else { face = { 0, -20 } }),
		one("valley", "Ham", { 30, -18.5 }, { face = { 30, -24 } }),
		one("valley", "NoahsWife", { -8, -8.4 }, { face = { -8, -11 } }),
		one("valley", "ShemsWife", { 29, -6 }, { face = { 31, -9 } }),
		one("valley", "HamsWife", { 33, -5.6 }, { face = { 31, -9 } }),
		one("valley", "JaphethsWife", { -15, -10.5 }, { face = { -17, -10 } }),
	}
end
local DONE_ALL = { "frame", "pitch", "door", "stores" }
local FINISHED = { "valley_pitched", "valley_ramp", "valley_door" }

local arriving = {}
for i, it in Valley.KINDS do
	local from = if i % 3 == 0 then { -62, 8 } elseif i % 3 == 1 then { 66, 14 } else { 10, 30 }
	for _, animal in herd("valley", it.kind, it.kind, it.count, it.at, from) do
		table.insert(arriving, animal)
	end
end
local INTO_ARK = { cue = "go", kind = "cue", group = true, apart = 1.2, path = Valley.WAY, pace = 1.6, gone = true }
local function inward(who: string, wait: number): any
	local step = table.clone(INTO_ARK) :: any
	step.id, step.wait, step.seconds = who, wait, 0
	return step
end

-- A stage of the building is done, and time goes by while the screen is dark.
-- The text does not say how long it took, so no number is shown.
local function season(from: string, to: string, light: string?, title: string, text: string): { any }
	return {
		{ kind = "cue", cue = "sleep", seconds = 2 },
		{ kind = "cue", cue = "swap", from = from, set = to, seconds = 0.5 },
		{ kind = "cue", cue = "light", light = light, fade = 0.5, seconds = 0.5 },
		{ kind = "cue", cue = "wake", seconds = 2 },
		{ kind = "message", title = title, text = text, label = PERIOD },
	}
end
local function joined(...: any): { any }
	local all = {}
	for _, steps in { ... } do
		for _, step in steps do
			table.insert(all, step)
		end
	end
	return all
end
local function events(prefix: string, from: number, to: number): { string }
	local list = {}
	for i = from, to do
		table.insert(list, prefix .. i)
	end
	return list
end

-- Inside the ark. Each kind is in its room.
local CREW = {
	herd("hold", "ox", "ox", 2, { 15, 7.6, LOW }),
	herd("hold", "goat", "goat", 4, { -9, 7.6, LOW }),
	herd("hold", "sheep", "sheep", 4, { -21, -7.6, LOW }),
	herd("hold", "lion", "lion", 2, { 21, -7.6, LOW }),
	herd("hold", "leopard", "leopard", 2, { 15, -7.6, LOW }),
	herd("hold", "fox", "fox", 2, { 15, 7.6, MIDDLE }),
	herd("hold", "hare", "hare", 2, { -15, 7.6, MIDDLE }),
	herd("hold", "tortoise", "tortoise", 2, { 21, 7.6, MIDDLE }),
	herd("hold", "dove", "dove", 5, { -15, 7, HIGH }),
	herd("hold", "stork", "stork", 4, { 15, -7.6, HIGH }),
}
local BEASTS = with(table.unpack(CREW))
local KIN = {
	one("hold", "Noah", { -2.6, 8.6, HIGH }, { face = { 0, 12 } }),
	one("hold", "NoahsWife", { 12, 6.2, HIGH }, { face = { 14, 8 } }),
	one("hold", "JaphethsWife", { 16.6, 5.6, HIGH }, { face = { 14, 7 } }),
	one("hold", "Shem", { 4, 0, LOW }, { path = { { 22, 0, LOW }, { 4, 0, LOW } }, loop = true, pace = 0.9 }),
	one("hold", "ShemsWife", { -10, 0, MIDDLE }, { path = { { -22, 0, MIDDLE }, { -10, 0, MIDDLE } }, loop = true, pace = 0.8 }),
	one("hold", "Ham", { 20, 0, MIDDLE }, { face = { 24, -4 } }),
	one("hold", "HamsWife", { -8, 1.6, LOW }, { face = { -9, 6 } }),
}
local ABOARD = with(BEASTS, KIN)
-- All of them watch at the window while the bird is out.
local WATCHERS = with(
	BEASTS,
	one("hold", "Noah", { -2.6, 8.8, HIGH }, { face = { 0, 12 } }),
	one("hold", "NoahsWife", { 4.6, 8.4, HIGH }, { face = { 1, 12 } }),
	one("hold", "Shem", { -4.4, 7.4, HIGH }, { face = { 0, 12 } }),
	one("hold", "JaphethsWife", { 5.8, 7, HIGH }, { face = { 1, 12 } })
)
local OUTSIDE = { 0.6, 12.6, HIGH + 1.6 }
local function bird(kind: string, path: { { number } }, gone: boolean, at: { number }?): any
	return { cue = "walk", who = kind, id = kind, land = "hold", at = at or OUTSIDE, path = path, fly = true, pace = 6, gone = gone }
end
local SILL_OF_WINDOW = { 1.4, 10.9, HIGH + 1.15 }

-- The mountain.
local function outside(from: number): { any }
	return {
		one("ararat", "Noah", { Ararat.ALTAR[1] + 2.6, Ararat.ALTAR[2] + 2 }, { face = Ararat.ALTAR }),
		one("ararat", "NoahsWife", { -22, 11 - from }, { face = Ararat.ALTAR }),
		one("ararat", "Shem", { -24, 13 - from }, { face = Ararat.ALTAR }),
		one("ararat", "ShemsWife", { -22.6, 14 - from }, { face = Ararat.ALTAR }),
		one("ararat", "Ham", { -21, -2.6 }, { face = Ararat.ALTAR }),
		one("ararat", "HamsWife", { -19.4, -1.6 }, { face = Ararat.ALTAR }),
		one("ararat", "JaphethsWife", { -18, 4.6 }, { face = Ararat.ALTAR }),
	}
end
local SITTING = {
	one("ararat", "Noah", { 12, 20.4 }, { face = { 8, 60 } }),
	one("ararat", "NoahsWife", { 13.4, 20.6 }, { face = { 10, 60 } }),
	one("ararat", "Shem", { 15.2, 21.6 }, { face = { 10, 60 } }),
	one("ararat", "ShemsWife", { 15.6, 23 }, { face = { 10, 60 } }),
	one("ararat", "Ham", { 9, 21.4 }, { face = { 6, 60 } }),
	one("ararat", "HamsWife", { 8.4, 22.8 }, { face = { 6, 60 } }),
	one("ararat", "JaphethsWife", { 10.6, 23.4 }, { face = { 6, 60 } }),
}
local WILD = with(
	herd("ararat", "lion", "wild1", 2, { 18, 16 }),
	herd("ararat", "fox", "wild2", 2, { -6, 16 }),
	herd("ararat", "goat", "wild3", 4, { 24, 12 }),
	herd("ararat", "hare", "wild4", 2, { 2, 15 }),
	herd("ararat", "stork", "wild5", 3, { -10, 22 })
)
local stalls = {}
for _, it in Ararat.OUT do
	for k, kind in it.kinds do
		for _, animal in herd("ararat", kind, it.id .. "_" .. k, if k == 1 or it.id == "outbird" then 4 else 2, { Ararat.ARK[1] + Ark.DOOR.x, Ararat.ARK[2] + Ark.WIDE / 2 - 3.2, Ararat.HIGH + Ark.BED + Ark.DOOR.low }, nil, 0.3) do
			table.insert(stalls, animal)
		end
	end
end

return {
	s1_grieved = {
		place = "hillwatch",
		as = ME,
		hold = true,
		land = "valley",
		dark = true,
		light = "evening",
		around = "far",
		see = { 10, 90 },
		done = {},
		cast = {
			one("valley", "Noah", { -22, 33 }, { face = { 0, 90 } }),
			one("valley", "NoahsWife", { -20.6, 33.4 }, { face = { 0, 90 } }),
		},
		beats = {
			[1] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "message", title = "You are Japheth", text = "You live apart from the towns, with your father Noah. Smoke hangs over their broken walls, and the shouting never stops.", label = PERIOD },
				{ kind = "pause", seconds = 7 },
			},
		},
	},

	s2_build = {
		place = "arkyard",
		as = ME,
		wear = "own",
		land = "valley",
		dark = true,
		rise = true,
		around = "work",
		done = {},
		show = { "valley_stakes" },
		cast = family(true),
		beats = {
			[5] = joined({
				{ kind = "cue", cue = "wake", seconds = 1 },
				{ kind = "message", title = "Three hundred cubits", text = "A cubit is from your elbow to your fingertip. Your father's cord has a knot every ten. Walk along it and see how long the ark will be.", label = ADDED },
				{
					kind = "goal",
					title = "Measure the ark",
					label = ADDED,
					parts = {
						{ text = "Stand at the first stake, in the west", label = ADDED, events = { "near:stake1" }, near = near("valley", Valley.STAKES[1], 4) },
						{ text = "Walk the cord to the east: 300 cubits", label = ADDED, events = { "near:stake2" }, near = near("valley", Valley.STAKES[2], 4) },
						{ text = "Walk its width, north: 50 cubits", label = ADDED, events = { "near:stake3" }, near = near("valley", Valley.STAKES[3], 5) },
					},
				},
				{ kind = "cue", cue = "sleep", seconds = 2 },
				{ kind = "cue", cue = "hide", set = "valley_stakes", seconds = 0 },
				{ kind = "cue", cue = "show", set = "valley_keel", seconds = 0.5 },
				{ kind = "travel", place = "arkyard" },
				{ kind = "cue", cue = "wake", seconds = 2 },
				{
					kind = "goal",
					title = "Gopher wood",
					label = ADDED,
					work = { "frame" },
					parts = {
						{ text = "Carry beams from the timber pile to the frame", label = ADDED, need = 3, events = events("do:beam", 1, 3) },
						{ text = "Fix each beam with wooden pegs", label = ADDED, need = 3, events = events("do:peg", 1, 3) },
					},
				},
			}, season("valley_keel", "valley_ribs", "dawn", "The ribs", "Season follows season. The ribs stand up like a forest, and floors are laid for lower, second and third stories."), {
				{ kind = "pause", seconds = 8 },
			}, season("valley_ribs", "valley_hull", nil, "The walls", "Planks close the sides. Now it must be pitched, within and without."), {
				{ kind = "cue", cue = "show", set = "valley_ramp", seconds = 0 },
				{
					kind = "goal",
					title = "Within and without",
					label = ADDED,
					work = { "pitch" },
					parts = {
						{ text = "Spread pitch on the outside wall", label = ADDED, need = 3, events = events("do:without", 1, 3) },
						{ text = "Go up the ramp and spread pitch within", label = ADDED, events = { "do:within" } },
					},
				},
				{
					kind = "goal",
					title = "The door",
					label = ADDED,
					work = { "door" },
					parts = {
						{ text = "Set the door in the side, at the top of the ramp", label = ADDED, events = { "do:leaf" } },
					},
				},
			}, season("valley_hull", "valley_pitched", "evening", "It is finished above", "A window runs under the roof, a cubit high. The ark stands complete, dark with pitch."), {
				{ kind = "cue", cue = "show", set = "valley_door", seconds = 0 },
				{ kind = "travel", place = "arkview" },
				{ kind = "pause", seconds = 7 },
				{ kind = "cue", cue = "light", seconds = 2 },
			}),
			[12] = {
				{
					kind = "goal",
					title = "Filling the store rooms",
					label = ADDED,
					work = { "stores" },
					parts = {
						{ text = "Carry grain up into the ark", label = ADDED, events = { "do:storegrain" } },
						{ text = "Carry up dried fruit", label = ADDED, events = { "do:storefruit" } },
						{ text = "Carry up hay and fodder", label = ADDED, events = { "do:storefodder" } },
					},
				},
			},
		},
	},

	s3_enter = {
		place = "arkfoot",
		as = ME,
		wear = "own",
		land = "valley",
		dark = true,
		rise = true,
		around = "work",
		done = DONE_ALL,
		show = FINISHED,
		cast = family(false),
		when = {
			["GEN 7:11"] = { { cue = "light", light = "storm", fade = 3 } :: any, { cue = "hear", sound = "thunder", wait = 2.5 }, { cue = "shake", fade = 4, size = 0.8, wait = 2.5 } },
			["GEN 7:12"] = { { cue = "around", around = "rain" } },
		},
		beats = {
			[7] = {
				{ kind = "cue", cue = "people", cast = with(family(false), arriving), seconds = 0 },
				{ kind = "cue", cue = "around", around = "flock", seconds = 0 },
				{ kind = "cue", cue = "wake", seconds = 2 },
				{ kind = "cue", cue = "look", at = { 30, 14 }, high = 1, land = "valley", seconds = 1.5 },
				{ kind = "message", title = "They come", text = "Out of the hills they come, every kind, and nobody drives them. Go to each and lead it to the ramp.", label = ADDED },
				{
					kind = "goal",
					title = "Two and two, and by sevens",
					label = ADDED,
					work = { "kinds" },
					parts = {
						{ text = "Clean beasts, by sevens: sheep, goats, oxen", label = ADDED, need = 3, events = { "do:insheep", "do:ingoat", "do:inox" } },
						{ text = "Birds, by sevens: doves, storks", label = ADDED, need = 2, events = { "do:indove", "do:instork" } },
						{ text = "Others, by two: lions, leopards, foxes, hares, tortoises", label = ADDED, need = 5, events = { "do:inlion", "do:inleopard", "do:infox", "do:inhare", "do:intortoise" } },
					},
				},
				inward("NoahsWife", 1),
				inward("Shem", 2),
				inward("Ham", 2.5),
				inward("HamsWife", 4),
				inward("JaphethsWife", 5),
				inward("Noah", 6),
				{
					kind = "goal",
					title = "Into the ark",
					label = ADDED,
					parts = {
						{ text = "Go up the ramp with your family", label = ADDED, events = { "near:sill" }, near = near("valley", { Valley.WAY[2][1], Valley.WAY[2][2], SILL }, 2.5) },
					},
				},
				{ kind = "cue", cue = "sleep", seconds = 1.5 },
				{ kind = "cue", cue = "people", cast = ABOARD, seconds = 0 },
				{ kind = "cue", cue = "show", set = "hold_shore", seconds = 0 },
				{ kind = "cue", cue = "show", set = "hold_door", seconds = 0 },
				{ kind = "cue", cue = "show", set = "hold_cover", seconds = 0 },
				{ kind = "travel", place = "holddoor" },
				{ kind = "cue", cue = "wake", seconds = 2 },
			},
			[19] = {
				{ kind = "cue", cue = "move", set = "hold_door", fade = 5, turn = { land = "hold", at = { Hold.DOOR[1], Hold.DOOR[2], LOW }, x = -math.pi / 2 }, sound = "groan", seconds = 4.7 },
				{ kind = "cue", cue = "hear", sound = "shut", seconds = 0.2 },
				{ kind = "cue", cue = "shake", fade = 1.5, size = 1, seconds = 0 },
				{ kind = "cue", cue = "light", light = "inside", fade = 1, seconds = 0 },
				{ kind = "cue", cue = "around", around = "inside", seconds = 1 },
				{ kind = "message", title = "The door", text = "None of you touched it. It is shut, and the rain drums on the roof.", label = ADDED },
				{ kind = "pause", seconds = 6 },
			},
		},
	},

	s4_flood = {
		place = "window",
		as = ME,
		wear = "own",
		land = "hold",
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		weather = "window",
		see = { 0.6, 14, HIGH + 0.4 },
		done = {},
		show = { "hold_shut", "hold_cover", "hold_sea" },
		cast = ABOARD,
		when = {
			["GEN 7:17"] = { { cue = "shake", fade = 5, size = 1.2, sound = "groan" } },
			["GEN 7:18"] = { { cue = "shake", fade = 4, size = 0.8 } },
			["GEN 7:20"] = { { cue = "hear", sound = "thunder" } },
		},
		beats = {
			[10] = {
				{ kind = "message", title = "Life on board", text = "Day after day the waters hold. There is work on all three decks, and the ramps are in the middle.", label = ADDED },
				{
					kind = "goal",
					title = "The daily round",
					label = ADDED,
					work = { "round" },
					parts = {
						{ text = "Lowest deck: feed the oxen and the goats", label = ADDED, need = 2, events = { "do:feedox", "do:feedgoat" } },
						{ text = "Lowest deck: clear the empty stall", label = ADDED, events = { "do:stall" } },
						{ text = "Lowest deck: calm the sheep, in the west", label = ADDED, events = { "do:calm" } },
						{ text = "Carry water to the lions, and up to the foxes", label = ADDED, need = 2, events = { "do:waterlion", "do:waterfox" } },
						{ text = "Middle deck: stop the leak with pitch", label = ADDED, events = { "do:leak" } },
					},
				},
				{ kind = "cue", cue = "shake", fade = 4, size = 1.2, sound = "thunder", seconds = 4 },
			},
		},
	},

	s5_remembered = {
		place = "window",
		as = ME,
		wear = "own",
		land = "hold",
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		weather = "window",
		see = { 0.6, 14, HIGH + 0.4 },
		done = { "round" },
		show = { "hold_shut", "hold_cover", "hold_sea", "hold_loose" },
		cast = ABOARD,
		beats = {
			[2] = {
				{ kind = "cue", cue = "around", around = "after", seconds = 3 },
				{ kind = "cue", cue = "weather", seconds = 0 },
				{ kind = "cue", cue = "swap", from = "hold_sea", set = "hold_calm", seconds = 0 },
				{ kind = "cue", cue = "light", light = "dawn", fade = 4, seconds = 4 },
				{ kind = "message", title = "Quiet", text = "A wind is blowing, and the drumming on the roof has stopped. Light comes in at the window.", label = ADDED },
				{ kind = "pause", seconds = 5 },
				{ kind = "cue", cue = "around", around = "afloat", seconds = 0 },
			},
			[6] = {
				{ kind = "travel", place = "holdround" },
				{ kind = "cue", cue = "hear", sound = "groan", seconds = 1 },
				{ kind = "cue", cue = "shake", fade = 5, size = 2.2, sound = "shut", seconds = 0.3 },
				{ kind = "cue", cue = "move", set = "hold_loose", by = { 7, 0, 0.6 }, fade = 2.5, seconds = 4 },
				{ kind = "message", title = "It does not move", text = "A long grinding, and then stillness. The floor no longer rocks under your feet.", label = ADDED },
				{ kind = "pause", seconds = 4 },
				{ kind = "cue", cue = "around", around = "after", seconds = 0 },
			},
			[8] = {
				{ kind = "cue", cue = "show", set = "hold_peaks", seconds = 0 },
				{ kind = "cue", cue = "light", fade = 3, seconds = 0 },
				{
					kind = "goal",
					title = "The window",
					label = ADDED,
					parts = {
						{ text = "Climb the ramps to the third story, and look out", label = ADDED, events = { "near:window" }, near = near("hold", { 0.6, 8.4, HIGH }, 3.2) },
					},
				},
				{ kind = "cue", cue = "look", at = { 14, 170 }, high = 14, land = "hold", seconds = 4 },
			},
		},
	},

	s6_dove = {
		place = "window",
		as = ME,
		wear = "own",
		land = "hold",
		dark = true,
		rise = true,
		around = "after",
		see = { 0.6, 14, HIGH + 0.4 },
		done = { "round" },
		show = { "hold_shut", "hold_cover", "hold_calm", "hold_peaks" },
		cast = WATCHERS,
		when = {
			["GEN 8:7"] = { bird("raven", { { 8, 40, 16 }, { 30, 90, 24 } }, true) },
			["GEN 8:8"] = { bird("dovewing", { { -4, 36, 14 }, { -30, 80, 20 } }, true) },
			["GEN 8:9"] = { bird("dovewing", { OUTSIDE, SILL_OF_WINDOW, { -1.8, 9.6, HIGH + 1.3 } }, true, { -20, 70, 18 }) },
			["GEN 8:10"] = { bird("dovewing", { { -4, 36, 14 }, { -30, 80, 20 } }, true) },
			["GEN 8:11"] = { bird("doveleaf", { OUTSIDE, SILL_OF_WINDOW }, false, { -20, 70, 18 }) },
			["GEN 8:12"] = { { cue = "go", id = "doveleaf", path = { SILL_OF_WINDOW }, gone = true, wait = 0.5 } :: any, { cue = "walk", who = "dovewing", id = "dovewing", land = "hold", at = OUTSIDE, path = { { 4, 40, 15 }, { 20, 90, 22 } }, fly = true, pace = 6, gone = true } },
		},
		beats = {
			[5] = {
				{ kind = "message", title = "Seven days", text = "The dove is safe inside. You go back to the daily round, and wait.", label = ADDED },
				{
					kind = "goal",
					title = "Waiting",
					label = ADDED,
					work = { "again" },
					parts = {
						{ text = "Take seed from the sack to the doves, in the west of this deck", label = ADDED, events = { "do:feeddove" } },
						{ text = "Take seed to the storks, in the north-east", label = ADDED, events = { "do:feedstork" } },
					},
				},
				{ kind = "cue", cue = "light", light = "evening", fade = 3, seconds = 3 },
				{
					kind = "goal",
					title = "Waiting",
					label = ADDED,
					parts = {
						{ text = "Come back to the window and keep watch", label = ADDED, events = { "near:watch" }, near = near("hold", { 0.6, 8.2, HIGH }, 3) },
					},
				},
				{ kind = "cue", cue = "look", at = { 0, 60 }, high = 14, land = "hold", seconds = 1 },
			},
		},
	},

	s7_forth = {
		place = "window",
		as = ME,
		wear = "own",
		land = "hold",
		dark = true,
		rise = true,
		around = "hush",
		done = { "round", "again" },
		show = { "hold_shut", "hold_cover", "hold_peaks" },
		cast = ABOARD,
		when = {
			["GEN 8:13"] = { { cue = "hide", set = "hold_cover", fade = 3, sound = "groan", wait = 3 } },
		},
		beats = {
			[8] = {
				{ kind = "cue", cue = "sleep", seconds = 1.5 },
				{ kind = "cue", cue = "people", cast = with(outside(0), stalls), seconds = 0 },
				{ kind = "travel", place = "arkdoor" },
				{ kind = "cue", cue = "around", around = "flock", seconds = 0 },
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "message", title = "Dry ground", text = "Earth under your feet, and wind with the smell of green things in it. Let them all go out.", label = ADDED },
				{
					kind = "goal",
					title = "After their kinds",
					label = ADDED,
					work = { "out" },
					parts = {
						{ text = "Open the stalls and rooms, by the ramp", label = ADDED, need = 4, events = { "do:outherd", "do:outbeast", "do:outsmall", "do:outbird" } },
					},
				},
				{ kind = "pause", seconds = 12 },
			},
		},
	},

	s8_altar = {
		place = "altarwatch",
		as = ME,
		wear = "own",
		land = "ararat",
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		see = { Ararat.ALTAR[1] - 2.6, Ararat.ALTAR[2] - 4.4 }, -- the altar a little to one side
		done = { "out" },
		cast = outside(0),
		when = {
			["GEN 8:20"] = { { cue = "show", set = "ararat_altar", fade = 2, wait = 1 } :: any, { cue = "show", set = "ararat_smoke", fade = 4, wait = 6 } },
		},
		beats = {},
	},

	s9_bow = {
		place = "ararat",
		as = ME,
		wear = "own",
		land = "ararat",
		dark = true,
		rise = true,
		around = "flock",
		see = { 0, 90 },
		done = { "out" },
		show = { "ararat_altar" },
		cast = with(SITTING, WILD),
		beats = {
			[8] = { -- "the fear of you and the dread of you" (GEN 9:2)
				{ kind = "cue", cue = "go", id = "wild1", group = true, path = { { 56, 40 } }, pace = 1.7, seconds = 0 },
				{ kind = "cue", cue = "go", id = "wild2", group = true, path = { { -40, 46 } }, pace = 2, seconds = 0 },
				{ kind = "cue", cue = "go", id = "wild3", group = true, path = { { 48, 24 } }, pace = 1.7, seconds = 0 },
				{ kind = "cue", cue = "go", id = "wild4", group = true, path = { { -12, 54 } }, pace = 2.2, seconds = 0 },
				{ kind = "cue", cue = "go", id = "wild5", group = true, path = { { -38, 38 } }, pace = 1.4, seconds = 0 },
				{ kind = "message", title = "They keep away", text = "On the ark they would press against your hand. Now, when you take a step, they move off.", label = ADDED },
				{ kind = "pause", seconds = 7 },
			},
			[15] = {
				{ kind = "cue", cue = "show", set = "ararat_cloud", fade = 4, seconds = 1 },
				{ kind = "cue", cue = "look", at = { 0, 118 }, high = 34, land = "ararat", seconds = 3 },
				{ kind = "cue", cue = "show", set = "ararat_bow", fade = 5, seconds = 6 },
			},
			[20] = {
				{
					kind = "goal",
					title = "Under the bow",
					label = ADDED,
					parts = {
						{ text = "Walk where you like. When you are ready, sit with your family on the ledge", label = ADDED, events = { "near:seat" }, near = near("ararat", { Ararat.SEAT[1], Ararat.SEAT[2] + 0.6 }, 2.6) },
					},
				},
				{ kind = "cue", cue = "look", at = { 0, 118 }, high = 30, land = "ararat", seconds = 5 },
			},
		},
	},
} :: { [string]: any }
