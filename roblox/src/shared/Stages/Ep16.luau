--!strict
-- How episode 16 (EXO 1-2) is acted out. The player is an added child of Israel in
-- Goshen, from a family of brick-makers: never named, never spoken to by God, and
-- changing nothing that the text records. By the river the child only watches (EXO
-- 2:4 gives that to the sister alone). The killing of EXO 2:12 is neither shown nor
-- seen, for the text says "there was no man". What happens in Midian is a cutaway.

local Kit = require("../StageKit")
local Bondage = require("../Bondage")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps, scene = Kit.cue, Kit.pause, Kit.steps, Kit.scene
local CHILD, GROWN = "the brick-maker's child", "the brick-maker"
local B, G, M = "bondage", "goshen", "midian"
local SMALL = 0.74 -- a child's height beside the others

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
local function walks(land: string, who: string, id: string, from: { number }, path: { { number } }, pace: number?, more: any?): any
	local made = one(land, who, id, from, { path = path, pace = pace or 1.2 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function change(id: string, who: string): any
	return cue("change", { id = id, who = who })
end
local function show(set: string, fade: number?): any
	return cue("show", { set = set, fade = fade or 0.4 })
end
local function hide(set: string): any
	return cue("hide", { set = set })
end
local function wear(what: string?): any
	return { kind = "wear", wear = what }
end
local function hold(on: boolean): any
	return { kind = "hold", on = on }
end
local function sleep(seconds: number): any
	return cue("sleep", { seconds = seconds })
end
local function wake(seconds: number): any
	return cue("wake", { seconds = seconds })
end
-- Elsewhere, with nothing to do but watch.
local function away(cast: { any }, place: string, mood: string?, around: string): { any }
	return steps(sleep(2), wear(nil), hold(true), scene(cast, place, mood, around))
end
local function back(cast: { any }, place: string, mood: string?, around: string): { any }
	return steps(sleep(2), hold(false), wear("own"), scene(cast, place, mood, around))
end

-- One: "the land was filled with them" (EXO 1:7).
local FILLED = with(
	one(G, "HebMan1", "gman1", { 8, 0 }, { face = { 14, -6 } }),
	one(G, "HebWoman1", "gwoman1", { 10, -1.6 }, { face = { 4, 2 } }),
	walks(G, "HebBoy", "gboy1", { 6, 8 }, { { 14, 4 }, { 16, 12 }, { 6, 10 } }, 2.2, { loop = true }),
	walks(G, "HebGirl", "ggirl1", { 8, 9 }, { { 16, 5 }, { 17, 13 }, { 8, 11 } }, 2.1, { loop = true }),
	walks(G, "HebWoman2", "gwoman2", { 24, -4 }, { { 12, -12 }, { 24, -4 } }, 1, { loop = true }),
	one(G, "HebMan3", "gman3", { 20, -13 }, { face = { 10, -4 } }),
	one(G, "HebMan2", "gman2", { 24, 10 }, { face = { 14, 2 } }),
	one(G, "HebWoman1", "gwoman3", { 25, 12 }, { face = { 14, 2 } }),
	one(G, "HebGirl", "ggirl2", { 23, 12.6 }, { face = { 14, 2 } }),
	one(G, "HebBoy", "gboy2", { -2, -15 }, { face = { 6, -4 } }),
	flock(G, "sheep", "gsheep", { 36, 6 }, 8),
	flock(G, "goat", "ggoat", { 12, 24 }, 5),
	one(G, "ox", "gox", { 40, -12 }, { graze = true })
)
local LORDS = with( -- "taskmasters to afflict them" (EXO 1:11); nobody is struck on screen
	one(B, "Taskmaster1", "task1", { -18.6, -28.4 }, { face = { -14, -34 }, says = says("Who told you to stop?", "More water! That mud is like stone.") }),
	walks(B, "Taskmaster2", "task2", { 0, -24 }, { { 2, -14 }, { -18, -13.6 }, { 0, -24 } }, 0.9, { loop = true, says = says("I count at sunset. I always count.") })
)
local WORKERS = with(
	one(B, "HebMan1", "yard1", { -16.4, -36 }, { face = { -13, -33 }, says = says("Keep your feet moving, little one. It sets if you stand still.") }),
	one(B, "HebMan2", "yard2", { -11.6, -35.6 }, { face = { -14, -33 } }),
	one(B, "HebWoman1", "yard3", { -19.4, -25.2 }, { face = { -19, -23 }, says = says("Press it into the corners, or it breaks when you turn it out.") }),
	one(B, "HebMan3", "yard4", { -9.4, -26.6 }, { face = { -9.6, -24.6 }, says = says("My father kept sheep. He had hands like wool. Look at mine.") }),
	walks(B, "HebMan4", "yard5", { 8, -22 }, { { -6, -15.2 }, { 8, -14 }, { 10.6, -22 } }, 1, { loop = true, says = says("Four walls of their city are out of this yard. Not one of the rooms is ours.") }),
	walks(B, "HebWoman2", "yard6", { -4, -42 }, { { -10, -37 }, { -4, -42 } }, 0.9, { loop = true })
)
local YARD = with(LORDS, WORKERS)

-- Two: the night.
local NIGHT = with(
	walks(B, "Shiphrah", "shiphrah", { 22, 21 }, { { 11, 20.4 }, { 10, 24 } }, 1.9, { face = { 10, 26 } }),
	walks(B, "Puah", "puah", { 24, 21.4 }, { { 14, 19.4 }, { 11.4, 23.6 } }, 1.9, { face = { 10, 26 } }),
	one(B, "HebWoman1", "mother", { -9.4, 15.8 }, { face = { -8, 20 }, says = says("They say the midwives would not do it. May it go well with them.", "Stay by the wall, where it is dark.") }),
	one(B, "HebMan1", "father", { -14.6, 15.6 }, { face = { -8, 20 }, says = says("Go by the houses, quickly, and come straight back.") })
)
local function soldiers(loop: boolean): { any }
	local list = {}
	for k = 0, 3 do
		local x, z = 44 + k * 1.5, 19.2 + k % 2 * 1.7
		list[k + 1] = walks(B, if k % 2 == 0 then "EgGuard" else "EgGuard2", "soldier" .. k, { x, z }, { { -26 + k * 1.5, z }, { -26 + k * 1.5, z - 4 }, { -44, z } }, 1.5, { gone = not loop })
	end
	return list
end

-- Three: the river's brink.
local AFAR = { 47.4, 0 } -- "his sister stood afar off" (EXO 2:4)
local SISTER = one(B, "Miriam", "miriam", { 19, 18.6 }, { face = { 30, 18 } })
local BATHERS = with(
	walks(B, "PharaohsDaughter", "princess", { 51, -36 }, { { 52, -10 }, { 53.6, 3.6 } }, 1.3, { face = Bondage.ARK }),
	walks(B, "EgMaid1", "maiden1", { 49.6, -38 }, { { 50.4, -12 }, { 55.2, 2.6 } }, 1.3, { face = Bondage.ARK }),
	walks(B, "EgMaid2", "maiden2", { 52.6, -39 }, { { 53, -14 }, { 57, 1.2 } }, 1.3, { face = { 58, -2 } }),
	walks(B, "EgMaid1", "maiden3", { 50.8, -42 }, { { 51.6, -17 }, { 51.6, -3 } }, 1.3, { face = { 58, -4 } })
)

-- Four.
local MOSES = one(B, "MosesPrince", "moses", { 10, -8 }, { face = { -10, -26 } })
local BEHIND = { 18, -27 }
local STRIVING = with(
	one(B, "HebMan2", "strive1", { -3.4, -11.6 }, { face = { -1.8, -11.6 } }),
	one(B, "HebMan4", "strive2", { -1.8, -11.6 }, { face = { -3.4, -11.6 } }),
	one(B, "HebMan3", "yard4", { -8, -8.4 }, { face = { -2, -11 } }),
	one(B, "HebWoman1", "yard3", { -7.4, -6.6 }, { face = { -2, -11 } })
)
local SEVEN = { "MidDaughter1", "Zipporah", "MidDaughter2", "MidDaughter3", "MidDaughter4", "MidDaughter5", "MidDaughter6" }
local function daughters(at: (number) -> { number }, face: { number }, more: any?): { any }
	local list = {}
	for k, who in SEVEN do
		local made = one(M, who, "dau" .. k, at(k), { face = face })
		for key, value in more or {} do
			made[key] = value
		end
		list[k] = made
	end
	return list
end
local function byTrough(k: number): { number }
	return { -35.4 + k * 1.4, 34.9 + k % 2 * 0.9 }
end
local function drawBack(at: (number) -> { number }, pace: number): { any }
	local list = {}
	for k in SEVEN do
		list[k] = go("dau" .. k, { at(k) }, pace, { face = { -31, 32 } })
	end
	return list
end
local WATERING = with(
	daughters(byTrough, { -31, 32 }),
	flock(M, "sheep", "msheep", { -36, 39.4 }, 7),
	one(M, "MosesPrince", "moses", { -25.6, 28.4 }, { face = { -30, 33 } })
)
local TENTS = with(one(M, "Reuel", "reuel", { -51.4, 51.6 }, { face = { -49, 53 } }), daughters(function(k: number): { number }
	local out, side = 1.2 + (k - 1) // 2 * 0.8, if k % 2 == 0 then 0.5 else -0.5
	return { -51.4 + out - side, 51.6 + out + side }
end, { -51.4, 51.6 }))
local DWELLS = with( -- "she bare him a son" (EXO 2:22)
	one(M, "Reuel", "reuel", { -55.4, 51 }, { face = { -51.6, 50.6 } }),
	one(M, "ZipporahBabe", "dau2", { -51.6, 50.4 }, { face = { -49, 47 } }),
	one(M, "MosesMidian", "moses", { -50.4, 50.8 }, { face = { -51.6, 50 } }),
	one(M, "MidDaughter1", "dau1", { -48.6, 52.6 }, { face = { -51, 50 } }),
	flock(M, "sheep", "msheep", { -41, 52 }, 6)
)

-- Five: the night of EXO 2:23.
local F = Bondage.FIRE
local ROUND = {}
for k, who in { "HebMan1", "HebWoman1", "HebMan3", "HebWoman2", "HebMan4", "HebBoy", "HebWoman1", "HebMan2", "HebGirl" } do
	local a = 5.75 + k * 0.526 -- leaving a place for one more
	local out = 3.9 + k % 2 * 1.1
	ROUND[k] = one(B, who, "cry" .. k, { F[1] + math.cos(a) * out, F[2] + math.sin(a) * -out }, { face = F })
end

return {
	s1_new_king = {
		place = "goshencamp",
		as = CHILD,
		small = SMALL,
		land = G,
		dark = true,
		rise = true,
		hold = true,
		around = "flock",
		show = { "goshen_tents", "goshen_fires", "bondage_straw", "bondage_barley" },
		cast = FILLED,
		when = {
			["EXO 1:1"] = { look(G, 14, -6, 1.6, 12, 4) },
			["EXO 1:3"] = { look(G, 32, -2, 1.6, 12, 4) },
			["EXO 1:5"] = { look(G, 22, 12, 1.6, 12, 4) },
			["EXO 1:7"] = { look(G, 10, 24, 1.6, 12, 4) },
			["EXO 1:8"] = { look(B, -56, -50, 7, 10, 4) },
			["EXO 1:11"] = { look(B, -18.6, -28.4, 1.4, 14, 3) },
			["EXO 1:12"] = { look(B, -14, -34, 1.2, 12, 3) },
			["EXO 1:13"] = { look(B, 0, -20, 1.4, 12, 3) },
			["EXO 1:14"] = { look(B, -14, -24, 1, 12, 3) },
		},
		before = {
			["EXO 1:8"] = back(YARD, "brickyard", "bright", "work"),
		},
		beats = {
			[4] = steps(
				message("The brick yard", "You are a child of Israel, and your family makes bricks for Pharaoh. This person is added to the story; the Bible does not speak of you."),
				pause(5),
				goal("Mud and straw", { "brickday", "brickrest" }, {
					part("Pour water from the channel into the mud pit", "do:brpour"),
					part("Scatter chopped straw over it", "do:brtip"),
					part("Tread it until it is thick", "do:brtread"),
					{ text = "If you like: rest in the shade while nobody looks", events = { "do:brrest" }, need = 0 },
				}),
				goal("The mould", { "brickshape" }, {
					part("Press bricks in the wooden mould", "do:brmould"),
					part("Carry a load of dry ones to your stack", "do:brstack"),
				}),
				message("The count", "The taskmaster walks round your stack twice. It is enough, he says, for today."),
				pause(5),
				sleep(2),
				cue("people", { cast = YARD, afresh = true }),
				{ kind = "travel", place = "brickpath" },
				wake(2),
				message("Another day", "Yesterday's count was one load. Today it is two."),
				goal("More than yesterday", { "brickmore", "brickrest" }, {
					part("Carry a load to your stack", "do:brstack2"),
					part("And another", "do:brstack3"),
				}),
				cue("light", { light = "sunset", fade = 5, seconds = 4 }),
				message("Sunset", "You walk home with mud to the knees. So does everybody.")
			),
		},
	},

	s2_midwives = {
		place = "lanenight",
		as = CHILD,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "night",
		around = "camp",
		show = { "bondage_lamps", "bondage_straw", "bondage_barley" },
		cast = with(
			one(B, "HebWoman1", "mother", { -9.4, 15.8 }, { face = { -10, 17.4 } }),
			one(B, "HebMan1", "father", { -14.6, 15.6 }, { face = { -10, 17.4 } })
		),
		beats = {
			[2] = steps(
				cue("people", { cast = NIGHT }),
				look(B, 14, 20.6, 1.2, 12, 3),
				message("Two women, hurrying", "They go from door to door with a small lamp, and they do not stop to talk. Everyone knows who they are."),
				pause(8)
			),
			[4] = steps(
				message("Word in the village", "Soldiers are coming down the lane tonight. There are three houses with a new baby in them."),
				pause(4),
				goal("Before they come", { "warnings" }, { all("Warn the three houses on the east side of the lane", { "do:doorwarn1", "do:doorwarn2", "do:doorwarn3" }) }),
				message("Footsteps", "You can hear them at the far end, all in step. Home, now."),
				goal("Home", nil, { walkTo("Get back to your own doorway", "homedoor", B, { -12, 16 }, 2.6) }),
				cue("people", { cast = with(soldiers(false), one(B, "HebWoman1", "mother", { -9.4, 15.4 }, { face = { 4, 20 } })), afresh = true }),
				look(B, 20, 20, 1.2, 12, 2),
				{
					kind = "goal",
					title = "Keep watch",
					label = Kit.ADDED,
					parts = { { text = "Stand still by the door until they have gone by", label = Kit.ADDED, events = { "turn:1", "turn:2", "turn:3", "turn:4", "turn:5", "turn:6" }, need = 6 } },
					turn = { land = B, x = -12, z = 16, r = 3, at = { 10, 20 }, event = "turn:", need = 6, every = 6 },
				},
				message("Past", "They looked at you, and they looked at the door, and they went on. Nobody in the lane says a word."),
				pause(5)
			),
		},
	},

	s3_basket = {
		place = "lanedawn",
		show = { "bondage_straw", "bondage_barley" },
		as = CHILD,
		small = SMALL,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		cast = with(SISTER, one(B, "MosesMotherArk", "mosesmother", { 20.6, 16.4 }, { face = { 30, 19 } })),
		when = {
			["EXO 2:1"] = { look(B, 20, 12, 1.4, 12, 3) },
			["EXO 2:3"] = { look(B, 24, 18, 1, 12, 2), go("mosesmother", { { 34, 18.2 }, { 46, 13 } }, 1.2, { gone = true }) },
			["EXO 2:4"] = { look(B, AFAR[1], AFAR[2], 1.2, 12, 3) },
			["EXO 2:5"] = {
				cue("people", { cast = with(BATHERS, one(B, "Miriam", "miriam", AFAR, { face = { 58, 8 } })), seconds = 1 }),
				look(B, 52.4, -8, 1.4, 12, 3),
				pause(9),
				look(B, Bondage.ARK[1], Bondage.ARK[2], 0.6, 12, 3),
				go("maiden1", { { 55.6, 2.6 }, { 59, 6.6 } }, 1.5, { face = Bondage.ARK, seconds = 5 }),
			},
			["EXO 2:6"] = {
				hide("bondage_ark"),
				go("maiden1", { { 55.9, 4.6 } }, 1.2, { face = { 54.6, 5 }, seconds = 3 }),
				show("bondage_arkopen"),
				look(B, 54, 4.2, 0.7, 10, 2),
				cue("hear", { seconds = 2 }),
				change("princess", "PharaohsDaughterBabe"),
			},
			["EXO 2:7"] = { go("miriam", { { 51.8, 3.2 } }, 1.9, { face = { 53.6, 3.6 } }), look(B, 52.8, 4, 0.9, 10, 2) },
			["EXO 2:8"] = {
				go("miriam", { { 44, 4 }, { 37, 10 } }, 2.4, { seconds = 8 }),
				cue("walk", { who = "MosesMother", id = "mosesmother", land = B, at = { 36, 11 }, path = { { 52.2, 5 } }, pace = 2, face = { 53.6, 3.6 } }),
				go("miriam", { { 50.8, 3.8 } }, 2.2, { face = { 53.6, 3.6 } }),
			},
			["EXO 2:9"] = { change("princess", "PharaohsDaughter"), change("mosesmother", "MosesMotherBabe"), look(B, 52.8, 4, 0.9, 10, 2) },
			["EXO 2:10"] = { look(B, 52.8, 4, 0.9, 10, 2) },
		},
		before = {
			["EXO 2:10"] = steps(
				sleep(2),
				hide("bondage_arkopen"),
				cue("people", {
					cast = with(
						one(B, "PharaohsDaughter", "princess", { 53.6, 3.6 }, { face = { 52, 4.8 } }),
						one(B, "EgMaid1", "maiden1", { 55.2, 2.4 }, { face = { 52, 4.8 } }),
						one(B, "MosesMother", "mosesmother", { 51.4, 5.2 }, { face = { 53.6, 3.6 } }),
						one(B, "MosesSmall", "moses", { 52.4, 4.9 }, { face = { 53.6, 3.6 } })
					),
					afresh = true,
				}),
				cue("light", { light = "bright", fade = 0.5, seconds = 0.6 }),
				wake(2),
				message("Some years later", "You are in the reeds again, cutting them for your mother."),
				pause(4)
			),
		},
		beats = {
			[2] = steps(
				show("bondage_ark"),
				go("miriam", { { 31, 18.4 }, { 37, 17 } }, 1.5, { face = { 48, 12 } }),
				message("A girl you know", "She is going down to the river behind her mother, and she keeps looking round. Follow, and do not let her see you."),
				goal("After her", nil, { walkTo("Go along the lane to the first palm tree", "rivpalm", B, { 36.4, 20.4 }, 2.6) }),
				cue("face", { at = { 36, 20 } }),
				message("She has stopped", "She turns and looks back up the path."),
				{
					kind = "goal",
					title = "Not a sound",
					label = Kit.ADDED,
					parts = { { text = "Stand still behind the palm", label = Kit.ADDED, events = { "turn:7", "turn:8", "turn:9" }, need = 3 } },
					turn = { land = B, x = 36.4, z = 20.4, r = 3, at = { 48, 12 }, event = "turn:", need = 9, every = 0.7 },
				},
				go("miriam", { { 44, 12 }, { 47, 4 }, AFAR }, 1.6, { face = { 58, 8 } }),
				goal("After her", nil, { walkTo("Go down to the tall reeds at the water's edge", "rivreeds", B, Bondage.HIDE, 1.8) }),
				hold(true),
				wear(nil), -- through the child's own eyes, between the stalks
				look(B, Bondage.ARK[1], Bondage.ARK[2], 0.4, 14, 3),
				message("In the reeds", "Something is floating there among the stalks, dark with pitch. It makes a very small sound."),
				pause(6)
			),
			[6] = steps(
				message("Nobody saw you", "You never told anyone that you were there."),
				pause(4),
				wear("own"),
				hold(false)
			),
		},
	},

	s4_moses = {
		place = "brickpath",
		show = { "bondage_straw", "bondage_barley" },
		as = GROWN,
		wear = "own",
		land = B,
		dark = true,
		around = "work",
		cast = YARD,
		when = {
			["EXO 2:11"] = { cue("walk", { who = "MosesPrince", id = "moses", land = B, at = { 22, -6 }, path = { { 9, -9.4 }, { 8.6, -14 } }, pace = 1.2, face = { -14, -28 } }), look(B, 9, -11, 1.4, 12, 3) },
			["EXO 2:13"] = { cue("walk", { who = "MosesPrince", id = "moses", land = B, at = { 14, -8 }, path = { { 0.4, -10.4 } }, pace = 1.4, face = { -2.6, -11.6 } }), look(B, -2.2, -11.4, 1.3, 14, 3) },
			["EXO 2:14"] = { look(B, -1, -11, 1.3, 14, 2) },
			["EXO 2:15"] = { go("moses", { { 8, -2 }, { 24, 2 }, { 36, -14 }, { 40, -60 } }, 2.4, { gone = true }), look(B, 14, 0, 1.4, 12, 4) },
			["EXO 2:16"] = { look(M, -31, 34, 1.2, 12, 3) },
			["EXO 2:17"] = with(
				cue("walk", { who = "MidShepherd1", id = "rough1", land = M, at = { -46, 24 }, path = { { -36.6, 31.6 } }, pace = 2, face = { -31, 35 } }),
				cue("walk", { who = "MidShepherd2", id = "rough2", land = M, at = { -47, 27 }, path = { { -37.4, 33.6 } }, pace = 2, face = { -31, 35 } }),
				cue("walk", { who = "MidShepherd3", id = "rough3", land = M, at = { -49, 25 }, path = { { -38.6, 32.4 } }, pace = 2, face = { -31, 35 } }),
				look(M, -35, 33, 1.3, 12, 3),
				pause(3),
				drawBack(function(k: number): { number }
					return { -27 - k % 4 * 1.3, 40 + k // 4 * 1.5 }
				end, 1.9),
				pause(3),
				go("moses", { { -33.6, 31 } }, 2.2, { face = { -38, 32.6 }, seconds = 5 }),
				go("rough", { { -52, 22 } }, 1.8, { group = true, apart = 0.3, gone = true, seconds = 4 }),
				drawBack(byTrough, 1.5),
				show("midian_trough"),
				look(M, -32, 34, 1.2, 12, 3)
			),
			["EXO 2:18"] = { look(M, -51, 51.8, 1.3, 12, 3) },
			["EXO 2:19"] = { look(M, -49.6, 53.2, 1.3, 12, 2) },
			["EXO 2:20"] = { look(M, -51.4, 51.6, 1.4, 12, 2) },
			["EXO 2:21"] = { cue("walk", { who = "MosesPrince", id = "moses", land = M, at = { -38, 42 }, path = { { -48.6, 48.6 }, { -52.4, 50 } }, pace = 1.4, face = { -51.4, 51.6 } }), look(M, -51.6, 51, 1.4, 12, 3) },
			["EXO 2:22"] = { look(M, -51.4, 50.4, 1.1, 14, 3) },
		},
		before = {
			["EXO 2:12"] = steps(
				go("moses", { { 8.6, -8 }, { 17, -9 }, { 19, -20 } }, 1.3, { gone = true }),
				message("Back to work", "The taskmaster near the long wall has been shouting all morning. You keep your head down, as everyone does."),
				pause(6),
				message("A cry", "One shout, from the other side of the bricks, and then nothing at all."),
				pause(4),
				show("bondage_scuffs")
			),
			["EXO 2:13"] = steps(sleep(2), scene(with(STRIVING, LORDS[1]), "brickpath", "bright", "work"), pause(1)),
			["EXO 2:16"] = steps(away(WATERING, "midianwell", "bright", "flock"), message("Far away, in Midian", "You are not there. This is what was told afterward."), pause(4)),
			["EXO 2:18"] = scene(TENTS, "midiancamp", "evening", "hush"),
			["EXO 2:22"] = steps(sleep(2), scene(DWELLS, "midiancamp", "bright", "flock")),
		},
		beats = {
			[1] = steps(
				wake(3),
				message("Years have gone by", "You are grown now. You work a full day in the yard, every day, as your father did."),
				pause(5),
				goal("A day's work", { "brickgrown" }, { part("Carry dry bricks to the end of the long wall", "do:brwall") })
			),
			[3] = steps(
				goal("Behind the wall", { "brickbehind" }, { part("Go round the long wall of bricks, and look", "do:brscuff") }),
				pause(3)
			),
		},
	},

	s5_cry = {
		place = "yardnight",
		as = GROWN,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		light = "night",
		around = "camp",
		show = { "bondage_fire", "bondage_lamps", "bondage_straw", "bondage_barley" },
		cast = ROUND,
		when = {
			["EXO 2:23"] = { look(B, F[1], F[2], 1, 12, 3) },
			["EXO 2:24"] = { look(B, 60, -20, 9, 10, 5) },
		},
		before = {
			["EXO 2:24"] = steps(cue("light", { light = "dawn", fade = 14, seconds = 2 })),
		},
		beats = {
			[2] = steps(
				message("After the count", "An old man has begun to speak, very low, with his face down. He is speaking to the God of Abraham. Then somebody else begins."),
				pause(4),
				cue("bow", { id = "cry", times = 1 }),
				goal("With the others", { "brickpray" }, { part("Sit down by the fire with them, and pray", "do:brpray") }),
				cue("bow", { id = "cry", times = 2 }),
				pause(4)
			),
		},
	},
} :: { [string]: any }
