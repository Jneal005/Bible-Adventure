--!strict
-- How episode 19 (EXO 13:17-15:21) is acted out. The player is the same added
-- young Israelite as in episode 18: never named, never spoken to by God, and no
-- part of how the sea is opened or shut. There is no fighting, for "the LORD
-- shall fight for you, and ye shall hold your peace" (EXO 14:14). The angel of God
-- (EXO 14:19) is shown only as the pillar that moves. Nobody is seen to drown:
-- the chariots are out of sight before the waters come again.

local Etham = require("../Etham")
local Kit = require("../StageKit")
local RedSea = require("../RedSea")
local Sea = require("../Sea")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, walks, show, hide, cut, bound = Kit.look, Kit.go, Kit.walks, Kit.show, Kit.hide, Kit.cut, Kit.bound
local YOUNG = "the young Israelite"
local E, R, P = "etham", "redsea", "palace"
local SMALL = 0.88

local function sea(open: number, seconds: number?): any
	return cue("sea", { land = R, open = open, seconds = seconds })
end
local function mid(x: number, off: number?): { number }
	return { x, Sea.mid(x) + (off or 0) }
end
local function reach(list: { { number } }, from: number, to: number): { { number } } -- part of a way
	local some = {}
	for _, at in list do
		if at[1] >= from and at[1] <= to then
			table.insert(some, at)
		end
	end
	return some
end

local function kin(land: string, at: { { number } }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebMan1", "kin1", at[1], { face = face, says = words or says("Stay where I can see you.", "Keep walking. Do not look down, look where they are going.") }),
		one(land, "HebWoman1", "kin2", at[2], { face = face, says = says("Is everybody here? Count again.") }),
		one(land, "HebGirl", "kin3", at[3], { face = face })
	)
end
local FOLLOW = cue("follow", { id = "kin", group = true })

-- The road out.
local LEAVING = with(
	kin(E, { { -64, 12 }, { -65.6, 11 }, { -66, 13 } }, { -58, 12 }),
	one(E, "wagonbones", "bones", { -57, 21 }, { face = { -40, 14 } }),
	one(E, "HebMan3", "bearer1", { -54.6, 18 }, { face = { -57, 20 }, says = says("This wagon goes in front of mine, and behind nobody's.") }),
	one(E, "donkeyload", "donkey1", { -71, 9 }, { face = { -60, 8 } }),
	one(E, "MosesOld", "moses", { -53, 8.4 }, { face = { -60, 12 } }),
	one(E, "Aaron", "aaron", { -53, 10.4 }, { face = { -60, 12 } })
)
local LAMBS = with(
	one(E, "sheep", "stray1", { -38, -9 }, { graze = true, scale = 0.7 }),
	one(E, "sheep", "stray2", { -14, 24 }, { graze = true, scale = 0.7 }),
	one(E, "sheep", "stray3", { 14, 3 }, { graze = true, scale = 0.7 })
)
local ENCAMPED = with(
	kin(E, { { 37, 7.6 }, { 35, 8 }, { 36.4, 9.2 } }, { 36, 6 }),
	one(E, "HebOld", "oldman", { 43, 7.4 }, { face = { 42, -6 } }),
	one(E, "wagonload", "cart", { 30, 12 }, { face = { 40, 14 } }),
	one(E, "wagonbones", "bones", { 50, 10 }, { face = { 60, 8 } }),
	flock(E, "sheep", "flock", { 28, -6 }, 6)
)
local function people(at: { number }, face: { number }, more: any?): any
	local made = { id = "israel", land = E, at = at, face = face, count = 80, herds = 0.2, loose = 1.5, long = 1.6, seed = 4 }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

-- Egypt.
local COURT = with(
	one(P, "PharaohExodus", "pharaoh", { 25.6, 0, 2.5 }, { face = { 12, 0 } }),
	one(P, "EgGuard", "guard1", { 22, -6 }, { face = { 12, 0 } }),
	one(P, "EgGuard2", "guard2", { 22, 6 }, { face = { 12, 0 } }),
	one(P, "EgScribe", "scribe1", { 17, 0.8 }, { face = { 25.6, 0 } }),
	one(P, "EgServant2", "servant1", { 16.6, -1 }, { face = { 25.6, 0 } })
)
local function host(more: any): any
	local made = { id = "host", who = "chariot", seed = 7 }
	for key, value in more do
		made[key] = value
	end
	return made
end

-- The camp by the sea, shut in.
local CAMP = with(
	kin(R, { { -51.6, 2 }, { -52.8, 0.8 }, { -51, 0.6 } }, { -44, 4 }),
	one(R, "MosesOld", "moses", { -36.4, -5 }, { face = { -46, 0 } }),
	one(R, "AaronRod", "aaron", { -37.6, -6.6 }, { face = { -46, 0 } }),
	one(R, "HebMan2", "near1", { -49, -2 }, { face = { -37, -5 }, says = says("No graves in Egypt, were there?") }),
	one(R, "HebMan4", "near2", { -47.6, -4 }, { face = { -37, -5 }, says = says("We should have stayed with the bricks.") })
)
local SHUT_IN = { id = "camp", land = R, ring = RedSea.CAMP, keep = "in", title = "No way out", text = "The sea is in front, the rocks are on both sides, and Pharaoh is behind.", label = Kit.ADDED }
local MOSES = look(R, -36.4, -5, 1.4, 12, 2)
local BEHIND = { land = R, at = { -74, 0 }, by = "both", toward = { 1, 0 }, fade = 0 }

-- The crossing, and the far side.
local ASLEEP = with(
	kin(R, { { -35, 6.4 }, { -33.8, 7.6 }, { -35.4, 8 } }, { -30, 0 }),
	one(R, "MosesOld", "moses", { -33.5, -8, 2.35 }, { face = { -10, 0 } }),
	one(R, "HebOld", "oldman", mid(-12, 3.4), { face = { 0, 4 } }),
	one(R, "sheep", "lostlamb", mid(18, -4.8), { scale = 0.7, graze = true }),
	flock(R, "sheep", "flock", { -45, -4 }, 5)
)
local LAST = with(
	kin(R, { mid(51, 2), mid(52.4, 0.6), mid(52, 3) }, { 60, 0 }),
	one(R, "HebOld", "oldman", mid(54, -1), { face = { 66, 0 } }),
	flock(R, "sheep", "flock", mid(56, 2), 4)
)
local OVER = with(
	kin(R, { { 77.6, 6 }, { 79, 7 }, { 78.2, 4.6 } }, { 60, 0 }),
	one(R, "MosesOld", "moses", { 71.6, -3 }, { face = { 50, 0 } }),
	one(R, "Aaron", "aaron", { 73.4, -5 }, { face = { 50, 0 } }),
	one(R, "HebOld", "oldman", { 79.6, 3 }, { face = { 60, 0 } })
)
local SHORE = { id = "shore", land = R, ring = { { 69, -42 }, { 94, -42 }, { 94, 42 }, { 69, 42 } }, keep = "in", title = "The sea", text = "It is deep again, and blue, as if there had never been a way through it.", label = Kit.ADDED }

local RINGLET = {}
for k = 0, 12 do
	local a = k * math.pi / 6
	RINGLET[k + 1] = { 82 + 3 * math.cos(a), 8 + 3 * math.sin(a) }
end
local function dances(who: string, id: string, from: number): any -- round and round (EXO 15:20)
	local path = {}
	for k = 0, 12 do
		path[k + 1] = RINGLET[(from + k) % 12 + 1]
	end
	return walks(R, who, id, RINGLET[from % 12 + 1], path, 1.5, { loop = true })
end

return {
	s1_pillar = {
		place = "succothout",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		plain = true,
		light = "dawn",
		around = "wayside",
		show = { "etham_booths" },
		cast = LEAVING,
		crowds = { people({ -40, 16 }, { -20, 4 }) },
		when = {
			["EXO 13:17"] = { cue("light", { light = nil, fade = 8 }), look(E, -53, 9.4, 1.4, 12, 2) },
			["EXO 13:18"] = { look(E, -30, 6, 1, 0, 3) },
			["EXO 13:19"] = { look(E, -57, 21, 1.2, 12, 3) },
			["EXO 13:21"] = { cue("pillar", { land = E, at = { -46, 4 }, by = "cloud" }), look(E, -46, 4, 14, 0, 4) },
		},
		beats = {
			[2] = steps(
				message("Succoth", "Everybody has tied up what they own. Nobody knows how far it is."),
				goal("Before the journey", { "leaving" }, {
					part("Tighten the straps on your family's donkey", "do:ethstrap"),
					part("Look at the painted chest on the wagon, by the booths to the south-east", "do:ethchest"),
				})
			),
			[4] = steps(
				{ kind = "cue", cue = "crowd", id = "israel", land = E, path = Etham.ROAD, pace = 1.2, loop = true },
				cue("people", { cast = LAMBS, add = true }),
				go("bones", { { -46, 4 }, { -26, 2 }, { -8, 14 }, { 12, 14 }, { 40, 2 }, { 60, 4 } }, 1.2, { gone = true }),
				go("moses", { { -46, 2 }, { -26, 0 }, { -8, 11 }, { 12, 11 }, { 40, 0 } }, 1.35, { gone = true }),
				go("aaron", { { -46, 5 }, { -26, 4 }, { -8, 15 }, { 12, 15 }, { 40, 3 } }, 1.35, { gone = true }),
				cue("pillar", { path = Etham.ROAD, ahead = 17, pace = 3, by = "cloud" }),
				FOLLOW,
				goal("The pillar of cloud", { "stragglers" }, {
					walkTo("Follow the pillar of cloud across the desert, until it stops", "ethamstop", E, { 34, 1 }, 5),
					all("On the way, turn back the lambs that wander from the crowd", { "do:ethstray1", "do:ethstray2", "do:ethstray3" }),
				}),
				cut(ENCAMPED, "ethamdusk", true, "sunset", "camp", {
					cue("pillar", { land = E, at = { 42, -6 }, by = "cloud", fade = 0 }),
					cue("crowd", people({ 52, 20 }, { 42, -6 }, { seed = 5 })),
					show("etham_mats"),
					hide("etham_booths"),
				}),
				message("Etham", "The cloud stands still, so everybody stops. This is the last place before the empty land."),
				goal("Where it stops", { "ethamcamp" }, {
					part("Take a mat from the cart, and spread it on a flat place", "do:ethmat"),
					part("Take water to the old man who sits apart", "do:ethdrink"),
				}),
				cue("light", { light = "night", fade = 5 }),
				pause(3),
				cue("pillar", { by = "fire" }),
				look(E, 42, -6, 12, 0, 3),
				message("Night", "The cloud has become fire. You could count the stitches in your sleeve by it."),
				pause(6),
				cue("pillar", { path = Etham.NIGHT, ahead = 12, pace = 2, by = "fire" }),
				FOLLOW,
				goal("By day and by night", nil, { walkTo("It is moving again. Follow the pillar of fire", "nightroad", E, { 62, -21 }, 5) }),
				message("The road by night", "Nobody needs a lamp. The whole desert is the colour of a hearth."),
				pause(5)
			),
		},
	},

	s2_trapped = {
		place = "ethamdusk",
		as = YOUNG,
		small = SMALL,
		land = E,
		dark = true,
		rise = true,
		hold = true,
		plain = true,
		light = "dawn",
		around = "wayside",
		cast = with(one(E, "MosesOld", "moses", { 39, -3 }, { face = { 42, -6 } })),
		crowds = { people({ 52, 20 }, { 42, -6 }) },
		pillar = { land = E, at = { 46, -10 }, by = "cloud", fade = 0 },
		when = {
			["EXO 14:1"] = { look(E, 39, -3, 1.4, 12, 2) },
			["EXO 14:5"] = { look(P, 25.6, 0, 2, 10, 2) },
			["EXO 14:7"] = { look(E, -22, 5, 1, 0, 2) },
			["EXO 14:10"] = { look(R, -88, 0, 2, 0, 3), pause(3), cue("crowd", { id = "israel", act = "shout" }) },
			["EXO 14:11"] = { look(R, -48, -3, 1.4, 10, 2), cue("crowd", { id = "israel", act = "stand" }) },
			["EXO 14:13"] = { cue("crowd", { id = "israel", land = R, at = { -50, 0 }, face = { -36, -5 } }), MOSES },
			["EXO 14:15"] = { MOSES },
			["EXO 14:19"] = { look(R, -40, 0, 14, 0, 3), pause(2), cue("pillar", { at = { -74, 0 }, pace = 7, by = "cloud" }), cue("light", { light = "evening", fade = 6 }) },
			["EXO 14:20"] = { cue("light", { light = "night", fade = 4 }), cue("pillar", { by = "both", toward = { 1, 0 } }), look(R, -74, 0, 12, 0, 3) },
		},
		before = {
			["EXO 14:13"] = cut(CAMP, "seacamp", true, nil, "shore"),
			["EXO 14:5"] = cut(COURT, "courtnear", false, nil, "hush"),
			["EXO 14:6"] = cut({}, "chariotroad", false, nil, "chase", {
				cue("crowd", { id = "israel", act = "gone" }),
				cue("pillar", { at = { 200, 0 }, leaving = true }),
				show("etham_dust"),
				cue("crowd", host({ land = E, count = 60, wide = 4, path = { { -66, 13 }, { -46, 11 }, { -20, 10 }, { 14, 12 }, { 50, 8 } }, pace = 7, loop = true, begun = 9 })),
			}),
			["EXO 14:10"] = cut(CAMP, "seacamp", true, nil, "shore", {
				hide("etham_dust"),
				cue("crowd", { id = "host", act = "gone" }),
				cue("crowd", host({ land = R, count = 40, at = { -93, 0 }, face = { -40, 0 }, long = 1.5 })),
				sea(0),
				show("redsea_tents"),
				show("redsea_dust"),
				cue("pillar", { land = R, at = { -33, 5 }, by = "cloud", fade = 0 }),
				cue("crowd", people({ -56, 0 }, { -90, 0 }, { land = R, seed = 6, long = 1 })),
				bound(SHUT_IN),
			}),
		},
		beats = {
			[3] = steps(pause(1)),
			[5] = steps(
				message("Shut in", "Everybody is shouting. Somebody must have thought of a way out."),
				goal("A way out", nil, {
					walkTo("Try the edge of the sea, to the east", "trysea", R, { -36.5, 1 }, 3.5),
					walkTo("Try the rocks to the north", "trynorth", R, { -58, -29 }, 4),
					walkTo("Try the rocks to the south", "trysouth", R, { -58, 29 }, 4),
				}),
				message("No way out", "There is none. You go back, and stand close to your father.")
			),
		},
	},

	s3_crossing = {
		place = "searank",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		light = "night",
		around = "shore",
		show = { "redsea_tents", "redsea_fires" },
		cast = ASLEEP,
		crowds = { people({ -60, 2 }, { -30, 0 }, { land = R, torches = true, seed = 6 }) },
		pillar = BEHIND,
		sea = { land = R, open = 0 },
		bound = SHUT_IN,
		when = {
			["EXO 14:21"] = {
				cue("change", { id = "moses", who = "MosesUp" }),
				look(R, -33.5, -8, 3.4, 8, 2),
				pause(3),
				cue("around", { around = "gale" }),
				cue("shake", { fade = 3, size = 0.4 }),
				show("redsea_wind"),
				sea(1, 16),
				look(R, -10, 0, 1.5, 0, 4),
			},
		},
		before = {
			["EXO 14:22"] = steps(
				cue("crowd", { id = "israel", land = R, path = RedSea.CROSS, pace = 1.2, loop = true }),
				bound(nil)
			),
		},
		beats = {
			[2] = steps(
				pause(9),
				message("All that night", "The wind blows in your face hour after hour, and you hold on to your father's belt. Then somebody near the front stops talking, and everybody looks."),
				pause(9)
			),
			[4] = steps(
				cue("around", { around = "between" }),
				hide("redsea_wind", 3),
				FOLLOW,
				cue("follow", { id = "flock", group = true }),
				goal("On dry ground", { "helping" }, {
					walkTo("Go down, and walk through the sea between the waters", "seathrough", R, mid(46), 5),
					part("Help the old man along the way", "do:seaoldman"),
					part("Call the lost lamb away from the wall", "do:sealamb"),
					{ text = "If you like: touch the wall of water, meet a fish, find a shell", events = { "do:seawall", "do:seafish", "do:seashell" }, need = 0 },
				})
			),
		},
	},

	s4_morning = {
		place = "seamiddle",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		light = "night",
		around = "between",
		cast = LAST,
		crowds = { { id = "israel", land = R, path = reach(RedSea.CROSS, 36, 92), pace = 1.2, count = 50, herds = 0.3, begun = 60, torches = true, seed = 6 } },
		pillar = { land = R, at = { -36, 0 }, by = "both", toward = { 1, 0 }, fade = 0 },
		sea = { land = R, open = 1 },
		when = {
			["EXO 14:23"] = { cue("crowd", host({ land = R, count = 30, wide = 5, path = reach(RedSea.CROSS, -60, 32), pace = 5, begun = 5 })), look(R, 8, Sea.mid(8), 2, 0, 3) },
			["EXO 14:24"] = { look(R, -36, 0, 12, 0, 2), pause(1), cue("shake", { fade = 2, size = 0.5, sound = "thunder" }) },
			["EXO 14:25"] = { cue("crowd", { id = "host", act = "halt" }), look(R, 12, Sea.mid(12), 1.6, 0, 2) },
			["EXO 14:26"] = { look(R, 71.6, -3, 1.4, 12, 2) },
			["EXO 14:27"] = { cue("change", { id = "moses", who = "MosesUp" }), look(R, 40, Sea.mid(40), 2, 0, 2), pause(2), cue("around", { around = "gale" }), cue("shake", { fade = 4, size = 0.5 }), sea(0, 9) },
			["EXO 14:28"] = { cue("around", { around = "shore" }) },
			["EXO 14:30"] = { cue("change", { id = "moses", who = "MosesOld" }), cue("light", { light = nil, fade = 8 }), look(R, 50, 0, 1, 0, 3) },
			["EXO 14:31"] = { cue("crowd", { id = "israel", act = "bow" }), look(R, 84, 0, 1, 8, 2) },
		},
		before = {
			["EXO 14:26"] = cut(OVER, "farshore", true, "dawn", "between", {
				cue("crowd", { id = "host", act = "gone" }),
				cue("crowd", { id = "israel", act = "gone" }),
				cue("crowd", people({ 85, 0 }, { 60, 0 }, { land = R, seed = 6, loose = 1.1, long = 0.6, count = 90 })),
				cue("pillar", { leaving = true }),
				bound(SHORE),
			}),
		},
		beats = {
			[2] = steps(
				message("Behind you", "Wheels, and horses, and men shouting. But none of it is coming any nearer."),
				FOLLOW,
				cue("light", { light = "dawn", fade = 12 }),
				goal("The far side", nil, { walkTo("Turn round, and climb up to the far shore with the others", "seaclimb", R, { 73, 1 }, 4) })
			),
			[4] = steps(pause(1)),
		},
	},

	s5_song = {
		place = "songshore",
		as = YOUNG,
		small = SMALL,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		plain = true,
		around = "song",
		sea = { land = R, open = 0 },
		bound = SHORE,
		cast = with(
			kin(R, { { 77.6, 11 }, { 79, 12.4 }, { 77, 12.8 } }, { 82, 6 }, says("I never sang in Egypt. Not once.", "Your grandfather should have seen this.")),
			one(R, "MosesOld", "moses", { 80, 1.6 }, { face = { 74, 8 } }),
			one(R, "Aaron", "aaron", { 81.4, 0.4 }, { face = { 74, 8 } }),
			one(R, "MiriamOld", "miriam", { 82.6, 4.4 }, { face = { 76, 8 } })
		),
		crowds = { people({ 86, -5 }, { 79, 8 }, { land = R, seed = 6, loose = 1.1, long = 0.6, count = 70 }), { id = "more", land = R, at = { 84, 17.5 }, face = { 79, 8 }, count = 40, seed = 8, long = 0.7 } },
		when = {
			["EXO 15:1"] = { look(R, 80, 1.6, 1.4, 12, 2), cue("crowd", { id = "israel", act = "sing" }), cue("crowd", { id = "more", act = "sing" }) },
			["EXO 15:4"] = { look(R, 50, 0, 1, 0, 3) },
			["EXO 15:6"] = { look(R, 85, -9, 1.4, 0, 3) },
			["EXO 15:8"] = { look(R, 46, 6, 1, 0, 3) },
			["EXO 15:11"] = { look(R, 84, 18, 1.4, 0, 3) },
			["EXO 15:13"] = { look(R, 80, 1.6, 1.4, 12, 2) },
			["EXO 15:17"] = { look(R, 130, -40, 18, 0, 3) },
			["EXO 15:18"] = { cue("crowd", { id = "israel", act = "shout" }), cue("crowd", { id = "more", act = "shout" }) },
			["EXO 15:19"] = { look(R, 50, 0, 1, 0, 3), cue("crowd", { id = "israel", act = "stand" }), cue("crowd", { id = "more", act = "stand" }) },
			["EXO 15:20"] = {
				cue("people", { cast = with(dances("Timbrel1", "dance1", 0), dances("Timbrel2", "dance2", 3), dances("Timbrel3", "dance3", 6), dances("HebWoman1", "kin2", 9)), add = true }),
				look(R, 82, 7, 1.2, 10, 2),
				cue("crowd", { id = "more", act = "dance" }),
			},
			["EXO 15:21"] = { look(R, 82.6, 4.4, 1.4, 10, 2), cue("crowd", { id = "israel", act = "sing" }) },
		},
		before = {
			["EXO 15:3"] = steps(
				message("The song", "Everybody is singing, and you find that you are too."),
				goal("Sing unto the LORD", { "singing" }, { part("Clap with them. Press as the ring closes", "do:seaclap") })
			),
		},
		beats = {
			[2] = steps(pause(1)),
			[5] = steps(
				message("Miriam", "One of the women puts a timbrel into your hands, and pulls you in."),
				goal("With timbrels and with dances", { "dancing" }, { part("Strike the timbrel with them. Press as the ring closes", "do:seatimbrel") }),
				cue("crowd", { id = "israel", act = "dance" }),
				message("By the sea", "They sing it again from the beginning, and again after that. You will know this song when you are old."),
				pause(8)
			),
		},
	},
} :: { [string]: any }
