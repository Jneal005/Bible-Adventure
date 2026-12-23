--!strict
-- How episode 26 (JOS 2-6) is acted out. First the player is one of the "two men"
-- sent to Jericho, then again the young Israelite of Judah. Rahab's name is only
-- Rahab. The captain of the LORD's host is a dark shape, and the game does not say
-- who he is. Nobody is seen in the fallen city: JOS 6:21 and 6:24 are read over
-- dust and smoke, far off.

local Kit = require("../StageKit")
local Jericho = require("../Jericho")
local Jordan = require("../Jordan")

local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut, bound = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut, Kit.bound
local SPY, YOUNG = "one of the two men", "the young Israelite"
local J, R, P = "jericho", "jordan", "plains"
local ROOF = 11.14 -- the height of Rahab's roof
local WALLS = { "jericho_wall", "jericho_flax" }

local function people(land: string, id: string, at: { number }, face: { number }, count: number, seed: number): any
	return { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
end

-- Jericho, by night ---------------------------------------------------------------------
local function mate(at: { number }, words: any?, more: any?): any
	local made = one(J, "HebMan2", "mate", at, { face = { -20, 4 }, says = words })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function shittim(second: boolean?): { any }
	return with(
		one(P, "JoshuaAged", "joshua", { 22, 17 }, { face = { 26, 16.4 } }),
		one(P, "HebMan2", "mate", { 25, 14.4 }, { face = { 22, 17 }, says = if second then says("Three days on a rock. I could eat a goat.") else says("Two of us. Good. Two can be quiet.") })
	)
end
local STREET = with(
	one(J, "KingsMan", "king1", { -10, 2 }, { face = { -15, 4 } }),
	one(J, "KingsMan", "king2", { -9, 0.4 }, { face = { -15, 4 } }),
	one(J, "KingsMan", "king3", { -7.6, 3 }, { face = { -15, 4 } }),
	one(J, "Rahab", "rahab", { -13.4, 4 }, { face = { -10, 2 } })
)

-- The river ------------------------------------------------------------------------------
local function family(land: string, at: { number }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebMan1", "father", { at[1], at[2] }, { face = face, says = words }),
		one(land, "HebWoman1", "mother", { at[1] + 1.5, at[2] + 0.8 }, { face = face }),
		one(land, "HebGirl", "sister", { at[1] - 1.3, at[2] + 0.9 }, { face = face })
	)
end
local function ring(at: { number }): { { number } }
	local list = {}
	for k, it in Jordan.SPACE do
		list[k] = { at[1] + it[1] - Jordan.ARK[1], at[2] + it[2] - Jordan.ARK[2] }
	end
	return list
end
local CAMPARK = { 30, -14 }
local function space(id: string, at: { number }): any
	return bound({ id = id, land = R, ring = ring(at), keep = "out", title = "A space between", text = "You have come too near. You step back, and keep your distance from the ark.", label = Kit.ADDED })
end
local TWELVE = {}
for i = 1, 12 do
	TWELVE[i] = one(R, "StoneMan" .. i % 3 + 1, "stone" .. i, { -3 + (i % 4) * 1.6, -5 + i % 3 * 1.2 }, { face = { -40, 0 } })
end
local OVER = { people(R, "over", { -40, 6 }, { 0, -8 }, 70, 4), people(R, "overnorth", { -38, -20 }, { 0, -10 }, 40, 9) }

-- The march ------------------------------------------------------------------------------
local HUSH = { { text = "You open your mouth, and shut it again. Joshua said it plainly: not a word (JOS 6:10).", label = Kit.ADDED } }
local function at(t: number, out: number?): { number }
	return Jericho.lap(t, t + 0.1, out)[1]
end
local function marchers(t: number): { any }
	local list = with(one(J, "arkborne", "thearks", at(t + 0.05), { face = at(t + 0.08) }))
	for i = 1, 7 do
		table.insert(list, one(J, "PriestHorn", "horn" .. i, at(t + 0.075 + i * 0.009), { face = at(t + 0.2) }))
	end
	return list
end
local function march(t: number, far: number): { any }
	local list = {
		cue("crowd", { id = "armed", land = J, path = Jericho.lap(t + 0.17, t + 0.17 + far), pace = 2, count = 60, herds = 0, wide = 4, seed = 4 }),
		go("thearks", Jericho.lap(t + 0.05, t + 0.05 + far), 2),
		cue("crowd", { id = "rear", land = J, path = Jericho.lap(t - 0.05, t - 0.06 + far), pace = 2, count = 60, herds = 0, wide = 4, seed = 8 }),
	}
	for i = 1, 7 do
		table.insert(list, go("horn" .. i, Jericho.lap(t + 0.075 + i * 0.009, t + 0.075 + i * 0.009 + far), 2))
	end
	return list
end
local function waypoint(text: string, event: string, t: number): any
	return walkTo(text, event, J, at(t), 7)
end
local ROUND = {
	people(J, "round1", at(-0.28, 36), { 0, 0 }, 50, 3),
	people(J, "round2", at(-0.42, 37), { 0, 0 }, 60, 5),
	people(J, "round3", at(-0.16, 37), { 0, 0 }, 50, 7),
}

return {
	s1_spies = {
		place = "plainevening",
		as = SPY,
		wear = "own",
		land = P,
		dark = true,
		rise = true,
		light = "evening",
		around = "camp",
		cast = shittim(),
		before = {
			["JOS 2:2"] = cut(with(STREET, mate({ -20.4, 3.4, ROOF }, says("Get down!"))), "jerroof", true, "night", "city", {}),
			["JOS 2:22"] = steps(cue("light", { light = "dawn", fade = 3 })),
			["JOS 2:23"] = cut(shittim(true), "plainevening", true, "evening", "camp", { cue("crowd", { id = "torches", act = "gone" }) }),
		},
		when = {
			["JOS 2:1"] = { look(P, 22, 17, 1.6, 8, 2) },
			["JOS 2:3"] = { look(J, -10, 2, 1, 8, 2) },
			["JOS 2:4"] = { look(J, -13.4, 4, 1, 8, 2) },
			["JOS 2:7"] = { cue("go", { id = "king", group = true, path = { { 6, 0.5 }, { 24, 0 }, { 60, 0 } }, pace = 2.4, apart = 0.6, gone = true }), pause(2), cue("hear", { sound = "shut" }) },
			["JOS 2:8"] = { cue("go", { id = "rahab", path = { { -14, 4 } }, pace = 1.4, gone = true }), pause(1), cue("people", { add = true, cast = { one(J, "Rahab", "rahabup", { -20.8, 1.6, ROOF }, { face = { -19, 2.6 } }) } }), look(J, -20.8, 1.6, ROOF - 6.6, 10, 2) },
			["JOS 2:18"] = { look(J, -24, 4, 4, 8, 2) },
			["JOS 2:21"] = { show("jericho_line", 1), look(J, -25, 4, 3, 6, 2) },
		},
		beats = {
			[2] = steps(
				cut(with(
					mate({ 48, 4.4 }, says("Walk as if your feet hurt. Everybody else's do."), { follow = 1 }),
					one(J, "CanaanMan1", "farmer1", { 42, 0.6 }, { path = { { 42, 0.6 }, { 24, 0.4 }, { 10, 0.6 } }, pace = 1.1 }),
					one(J, "donkeyload", "farmass", { 45, -0.8 }, { path = { { 45, -0.8 }, { 24, -0.6 }, { 8, -1 } }, pace = 1.1 }),
					one(J, "CanaanWoman", "farmer2", { 50, 0.4 }, { path = { { 50, 0.4 }, { 24, 0.6 }, { 4, 1.6 } }, pace = 1 }),
					one(J, "CanaanMan2", "farmer3", { 53, -1 }, { path = { { 53, -1 }, { 24, -0.4 }, { 12, 1 } }, pace = 1 }),
					one(J, "KingsMan", "gateman1", { 25.4, -2.4 }, { face = { 40, 0 } }),
					one(J, "KingsMan", "gateman2", { 25.4, 2.4 }, { face = { 40, 0 }, says = says("Come on, come on. We shut it at dark, and I am not opening it twice.") })
				), "jerroad", true, "evening", "wayside", { show(WALLS[1], 0), show(WALLS[2], 0) }),
				message("Jericho", "A town on a mound, with a wall all round it, beside a spring that never stops. Palm trees, and blue flax in the fields. There is a house built into the wall itself.", "Historical context"),
				pause(2)
			),
			[3] = steps(
				cue("around", { around = "city" }),
				goal("Before the gate is shut", nil, {
					walkTo("Go in through the gate with the farmers", "jergate", J, { 17, 0 }, 4),
					walkTo("Cross the town to the house on the far wall", "jerhouse", J, { -12.6, 3.4 }, 3),
				})
			),
			[5] = steps(
				goal("On the roof", { "flaxhide" }, { part("Hide under the flax, and keep still until the voices pass", "do:jerflax") }),
				pause(1)
			),
			[9] = steps(
				goal("Out of the window", { "cordwork" }, { part("Climb down by the cord", "do:jercord") }),
				cut(with(
					one(J, "Rahab", "rahabup", { -22.6, 4, ROOF }, { face = { -40, 4 } }),
					mate({ -33, 6 }, nil, { face = { -24, 4 } })
				), "jerfoot", true, "night", "hush"),
				look(J, -24, 4, 5, 8, 2)
			),
			[11] = steps(
				cut(with(mate({ -78.6, 8.6 }, says("Do not stand against the sky."), { face = { -54, 8 } })), "jercave", true, "night", "wayside", {
					cue("crowd", { id = "torches", land = J, path = { { Jericho.ROAD, -60 }, { Jericho.ROAD + 1, 0 }, { Jericho.ROAD, 60 } }, pace = 1.6, count = 12, herds = 0, wide = 3, torches = 8, loop = true, seed = 6 }),
				}),
				goal("The mountain", { "cavehide" }, {
					part("Keep still while the torches pass on the road below", "do:jerstill"),
					part("And again, the second night", "do:jerstilltwo"),
				}),
				message("The third day", "No torches. A shepherd on the road, and two crows. You count to a thousand before you stand up."),
				pause(1)
			),
		},
	},

	s2_jordan = {
		place = "jorcamp",
		as = YOUNG,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		light = "dawn",
		around = "camp",
		show = { "jordan_water", "jordan_brim" },
		crowds = { people(R, "camp", { 58, 12 }, { 20, 0 }, 50, 4) },
		cast = with(
			one(R, "arkborne", "theark", CAMPARK, { face = { 0, -10 } }),
			one(R, "JoshuaAged", "joshua", { 43, 6 }, { face = { 52, 13 } }),
			family(R, { 52.4, 13.6 }, { 20, 0 }, says("Roll it tighter. We may not stop until tonight.")),
			flock(R, "goat", "goat", { 54, 18 }, 5)
		),
		when = {
			["JOS 3:1"] = { look(R, 0, 0, 1, 8, 2) },
			["JOS 3:3"] = { look(R, CAMPARK[1], CAMPARK[2], 1.2, 8, 2) },
			["JOS 3:9"] = { look(R, 43, 6, 1.5, 8, 2) },
			["JOS 3:14"] = { go("theark", { { 17, -10 } }, 1.2), look(R, 18, -10, 1.2, 8, 2) },
			["JOS 3:16"] = {
				cue("hear", { sound = "quake" }), show("jordan_heap", 3), hide("jordan_water", 4), look(R, 2, -80, 6, 6, 2.5), pause(4),
				cue("around", { around = "hush" }), look(R, 0, -10, 0, 6, 2),
			},
			["JOS 3:17"] = { go("theark", { { 10, -10 }, Jordan.ARK }, 1.2) },
		},
		before = {
			["JOS 3:14"] = cut(with(
				one(R, "arkborne", "theark", { 24, -12 }, { face = { 0, -10 } }),
				one(R, "JoshuaAged", "joshua", { 23, 2 }, { face = { 0, -8 } }),
				family(R, { 28.6, 12 }, { 0, 0 }, says("Stay where I can touch you.")),
				flock(R, "goat", "goat", { 31, 16 }, 5)
			), "jorbrink", true, "day", "gale", { bound(nil), cue("crowd", { id = "camp", act = "gone" }), cue("crowd", people(R, "waiting", { 36, 8 }, { 0, 0 }, 80, 6)) }),
		},
		beats = {
			[2] = steps(
				space("jorspace", CAMPARK),
				message("A space between", "You are yourself again: the young Israelite of Judah. The ark goes first, under its blue cloth, and everyone else stays far behind it, so that everyone can see which way it goes."),
				pause(2)
			),
			[5] = steps(
				look(R, 0, 0, 1, 8, 2),
				message("The Jordan at harvest", "Brown, and fast, and far too wide. It has climbed out of its bed and is standing in the trees. Whole branches go by, turning over.", "Historical context"),
				pause(2)
			),
			[7] = steps(
				space("jorstood", Jordan.ARK),
				cue("crowd", { id = "waiting", land = R, path = { { 34, 12 }, { 14, 16 }, { -14, 16 }, { -40, 8 } }, pace = 1.5, count = 80, herds = 10, wide = 8, seed = 6 }),
				cue("follow", { id = "father" }),
				cue("follow", { id = "mother" }),
				cue("follow", { id = "sister" }),
				cue("follow", { id = "goat", group = true }),
				goal("On dry ground", nil, {
					walkTo("Go down into the river's bed with your family and the goats", "jorbed", R, { 6, 11 }, 6),
					walkTo("Pass the priests, standing firm, and go up the other side", "jorover", R, { -23, 10 }, 5),
				}),
				bound(nil),
				message("The other side", "Stones that nobody has ever stood on, and they are dry. Your sister picks one up and puts it in her sleeve."),
				pause(1)
			),
		},
	},

	s3_stones = {
		place = "jorfar",
		as = YOUNG,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		around = "hush",
		show = { "jordan_heap", "jordan_brim" },
		crowds = OVER,
		bound = { id = "joredge", land = R, ring = { { -18, -70 }, { 60, -70 }, { 60, 70 }, { -18, 70 } }, keep = "out", title = "Everyone is over", text = "Nobody goes back down into the river's bed, only the twelve.", label = Kit.ADDED },
		cast = with(
			one(R, "arkborne", "theark", Jordan.ARK, { face = { -20, -10 } }),
			one(R, "JoshuaAged", "joshua", { -21, -3 }, { face = { 0, -8 } }),
			family(R, { -25.6, 10 }, { 0, -8 }, says("Watch this. Remember it. I mean it: remember it."))
		),
		when = {
			["JOS 4:1"] = { look(R, -21, -3, 1.5, 8, 2) },
			["JOS 4:8"] = { cue("people", { add = true, cast = TWELVE }), look(R, 0, -6, 1, 8, 2) },
			["JOS 4:9"] = { show("jordan_midst", 1) },
			["JOS 4:11"] = { go("theark", { { -16, -10 }, { -31, -14 } }, 1.2), look(R, -10, -10, 1, 8, 2) },
			["JOS 4:18"] = { cue("hear", { sound = "quake" }), hide("jordan_heap", 1.5), show("jordan_water", 2), cue("around", { around = "gale" }), look(R, 0, -20, 1, 8, 2) },
			["JOS 4:20"] = { look(R, Jordan.PITCHED[1], Jordan.PITCHED[2], 0.5, 8, 2) },
			["JOS 4:21"] = { look(R, -54, -8, 1.5, 8, 2) },
		},
		before = {
			["JOS 4:19"] = cut(with(
				one(R, "JoshuaAged", "joshua", { -54, -8 }, { face = { -46, -3 } }),
				family(R, { -44, -1 }, { -50, -12 }, says("When you have children, you will bring them here."))
			), "jorgilgal", true, "evening", "camp", {
				bound(nil),
				show("jordan_pitched", 0),
				cue("crowd", { id = "over", act = "gone" }),
				cue("crowd", { id = "overnorth", act = "gone" }),
				cue("crowd", people(R, "gilgal", { -40, -14 }, { -50, -12 }, 50, 4)),
			}),
		},
		beats = {
			[3] = steps(
				cue("go", { id = "stone", group = true, path = { { -14, -2 }, { -22, 4.6 }, { -38, 3 }, { -48, -6 } }, pace = 1.4, apart = 1.3 }),
				look(R, -14, -2, 1.2, 8, 2),
				pause(9),
				look(R, -20, 4, 1.2, 8, 2),
				pause(10),
				message("Twelve", "You count them as they pass, out loud, with your sister. Twelve men, twelve stones, every one from where the priests' feet are."),
				pause(1)
			),
			[6] = steps(
				goal("The river comes back", nil, { walkTo("Hurry up the bank, away from the water", "jorbank", R, { -34, 9 }, 5) }),
				look(R, 0, 0, 1, 8, 2),
				pause(2)
			),
		},
	},

	s4_gilgal = {
		place = "jorevening",
		as = YOUNG,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		light = "evening",
		around = "camp",
		show = { "jordan_water", "jordan_pitched", "jordan_brim" },
		cast = with(
			family(R, { -60.6, 15.2 }, { -59, 13.4 }, says("Forty years ago, to the night, my father's father put on his shoes and ate standing up.")),
			one(R, "HebMan3", "neighbour", { -57.6, 11.4 }, { face = { -59, 13.4 } })
		),
		crowds = { people(R, "gilgal", { -66, 0 }, { -66, -2 }, 26, 4) },
		before = {
			["JOS 5:11"] = cut(with(family(R, { -60, 22 }, { -54, 22 }), one(R, "HebWoman2", "baker", { -57.8, 11.6 }, { face = { -59, 13.4 } })), "jormorning", true, "dawn", "camp"),
			["JOS 5:13"] = cut(with(
				one(J, "JoshuaAged", "joshua", { 46.6, -30.6 }, { face = { 41, -28.6 } }),
				one(J, "HostCaptain", "captain", { 41, -28.6 }, { face = { 46.6, -30.6 } })
			), "jercaptain", false, "dim", "hush", { show(WALLS[1], 0), show("jericho_line", 0) }),
		},
		when = {
			["JOS 5:13"] = { look(J, 42, -29, 1.6, 4, 2) },
			["JOS 5:14"] = { pause(1), cue("fall", { id = "joshua", way = 1 }) },
		},
		beats = {
			[3] = steps(
				goal("The morning after", { "noman", "newcorn" }, {
					part("Look for the manna, on the ground by the tent", "do:jorground"),
					part("Gather ears of barley in the field", "do:jorears"),
					part("Roast them on the hearth, for the family", "do:jorroast"),
				}),
				message("Bread from a field", "Your mother still has the small pot she gathered into every day of her life. She turns it over, and sits down on it."),
				pause(2)
			),
			[5] = steps(pause(3), cue("sleep", { seconds = 2 }), pause(1)),
		},
	},

	s5_jericho = {
		place = "jermarch",
		as = YOUNG,
		wear = "own",
		land = J,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		show = { WALLS[1], WALLS[2], "jericho_line" },
		crowds = {
			people(J, "armed", at(0.17, 36), { 0, 0 }, 60, 4),
			people(J, "rear", at(-0.09, 36), { 0, 0 }, 60, 8),
		},
		cast = with(
			marchers(0),
			one(J, "JoshuaAged", "joshua", { 40, -2 }, { face = { 34, 6 } }),
			one(J, "HebMan1", "father", { 35.6, 9 }, { follow = 1, says = HUSH }),
			one(J, "HebMan4", "tall", { 37, 10 }, { follow = 2, says = HUSH })
		),
		when = {
			["JOS 6:1"] = { look(J, 21.6, 0, 4, 8, 2) },
			["JOS 6:6"] = { look(J, 40, -2, 1.5, 8, 2) },
			["JOS 6:13"] = { cue("hear", { sound = "trumpetmid" }) },
			["JOS 6:14"] = {
				cue("light", { light = "night", fade = 2 }), pause(2.4), cue("light", { light = "dawn", fade = 2 }), cue("hear", { sound = "trumpetlow" }), pause(2.4),
				cue("light", { light = "night", fade = 2 }), pause(2.4), cue("light", { light = "dawn", fade = 2 }), cue("hear", { sound = "trumpetlow" }), pause(2),
			},
			["JOS 6:16"] = { cue("hear", { sound = "trumpetloud" }), look(J, -30, 30, 1.5, 8, 2) },
			["JOS 6:17"] = { look(J, -25, 4, 3, 4, 2) },
			["JOS 6:23"] = {
				cue("people", { add = true, cast = with(
					one(J, "HebMan2", "spy1", { 28, 1 }, { path = { { 28, 1 }, { 52, 4 } }, pace = 1.3 }),
					one(J, "Rahab", "rahab", { 26, 0.4 }, { path = { { 26, 0.4 }, { 50, 3 } }, pace = 1.3 }),
					one(J, "RahabFather", "oldfather", { 24.6, 1.6 }, { path = { { 24.6, 1.6 }, { 48.6, 4.6 } }, pace = 1.3 }),
					one(J, "RahabMother", "oldmother", { 24, 0 }, { path = { { 24, 0 }, { 48, 2.4 } }, pace = 1.3 }),
					one(J, "RahabBrother", "brother", { 22.6, 1 }, { path = { { 22.6, 1 }, { 46.4, 3.4 } }, pace = 1.3 }),
					one(J, "HebMan3", "spy2", { 21, 0.4 }, { path = { { 21, 0.4 }, { 45, 2.6 } }, pace = 1.3 })
				) }),
				look(J, 32, 1, 1.2, 8, 2),
			},
			["JOS 6:24"] = { show("jericho_smoke", 3), look(J, 0, 0, 12, 8, 2) },
		},
		before = {
			["JOS 6:12"] = cut(with(marchers(0), one(J, "JoshuaAged", "joshua", { 40, -2 }, { face = { 34, 6 } }), one(J, "HebMan1", "father", { 35.6, 9 }, { face = { 33, -10 }, says = HUSH })), "jermarch", true, "dawn", "hush"),
			["JOS 6:15"] = cut(with(
				one(J, "JoshuaAged", "joshua", { -31, 31 }, { face = { -22, 22 } }),
				one(J, "arkborne", "thearks", { -33, 17 }, { face = { -22, 12 } }),
				one(J, "PriestHorn", "horn1", { -29, 20 }, { face = { -20, 14 } }),
				one(J, "PriestHorn", "horn2", { -30.4, 18.4 }, { face = { -20, 14 } }),
				one(J, "PriestHorn", "horn3", { -27.4, 21.4 }, { face = { -20, 14 } }),
				one(J, "HebMan1", "father", { -26, 26 }, { face = { -18, 16 }, says = HUSH })
			), "jerlast", true, "dawn", "hush", {
				cue("crowd", { id = "armed", act = "gone" }),
				cue("crowd", { id = "rear", act = "gone" }),
				cue("crowd", ROUND[1]),
				cue("crowd", ROUND[2]),
				cue("crowd", ROUND[3]),
			}),
			["JOS 6:21"] = cut(with(one(J, "HebMan1", "father", { 61.6, 10 }, { face = { 0, 0 } }), one(J, "HebGirl", "sister", { 59, 10 }, { face = { 0, 0 } })), "jerdust", true, "dim", "hush", {
				cue("crowd", { id = "round1", act = "gone" }),
				cue("crowd", { id = "round2", act = "gone" }),
				cue("crowd", { id = "round3", act = "gone" }),
			}),
			["JOS 6:26"] = cut(with(
				one(R, "JoshuaAged", "joshua", { -54, 8 }, { face = { -57, 12 } }),
				family(R, { -58.4, 10.6 }, { -54, 8 })
			), "jorevening", true, "evening", "camp", { cue("crowd", people(R, "gilgal", { -50, 14 }, { -54, 8 }, 40, 4)) }),
		},
		beats = {
			[4] = steps(
				cue("hear", { sound = "trumpetmid" }),
				march(0, 0.98),
				goal("Round the city, without a word", nil, {
					waypoint("Walk behind the ark, to the north side", "jernorth", 0.25),
					waypoint("On, to the side of the mountain", "jerwest", 0.5),
					waypoint("On, to the south side", "jersouth", 0.75),
					waypoint("And back to where you began", "jerback", 0.97),
				}),
				cue("hear", { sound = "trumpetlow" }),
				message("The first day", "All those people, and only the horns, and feet. Up on the wall they shouted things, and then they stopped shouting."),
				pause(2)
			),
			[8] = steps(
				look(J, -25, 4, 3, 2, 2),
				message("The seventh time", "There is something red in a window, on the wall. Then the horns, one long blast that does not end."),
				cue("hear", { sound = "trumpetloud" }),
				goal("The seventh day, the seventh time", { "shouting" }, { part("Shout, with all the people", "do:jershout") }),
				cue("crowd", { id = "round1", act = "shout" }),
				cue("crowd", { id = "round2", act = "shout" }),
				cue("crowd", { id = "round3", act = "shout" }),
				cue("hear", { sound = "shout" }),
				pause(1.2),
				cue("hear", { sound = "quake" }),
				show("jericho_dust", 0.8),
				pause(0.8),
				hide("jericho_line", 0.3),
				hide(WALLS[2], 0.3),
				hide(WALLS[1], 0.6),
				show("jericho_fallen", 0.4),
				pause(5),
				hide("jericho_dust", 6),
				pause(3)
			),
			[10] = steps(pause(4)),
			[12] = steps(
				cut(with(
					one(R, "Rahab", "rahab", { -63, 44.4 }, { face = { -58, 40 }, says = says("They kept their word. Both of them came, and called me by my name.") }),
					one(R, "RahabFather", "oldfather", { -69.6, 43 }, { face = { -62, 40 } }),
					one(R, "RahabMother", "oldmother", { -68.4, 41.8 }, { face = { -62, 40 } }),
					one(R, "RahabBrother", "brother", { -62, 47.4 }, { face = { -66, 46 }, says = says("Where do I tie this? We never lived in a tent.") }),
					one(R, "HebWoman1", "mother", { -56, 37 }, { face = { -62, 42 } })
				), "jorrahab", true, "evening", "camp", { show("jordan_rahabtent", 0), show("jordan_things", 0), show("jordan_water", 0) }),
				goal("A tent outside the camp", { "newtent" }, {
					part("Fill their jar with water", "do:jorpour"),
					part("Spread the bedding on their floor", "do:jorspread"),
				}),
				pause(1)
			),
		},
	},
} :: { [string]: any }
