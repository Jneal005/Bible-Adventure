--!strict
-- How episode 51 (LUK 2:41-52, MAT 3-4) is acted out. Scene 1: the player is an
-- added boy of Nazareth, about twelve, going up to the Passover "in the company"
-- of "their kinsfolk and acquaintance" (LUK 2:44), who helps search for the boy
-- Jesus for three days. Scenes 2-3: about eighteen years later the same person,
-- grown, is in the crowd that went out to John at the Jordan. Scene 4, the
-- temptation, has no human witness, so it is a story picture. Jesus is an
-- ordinary man of Galilee and says only the words of the Gospels; the Spirit is
-- a dove, as the text says, and the voice from heaven is the words alone. God is
-- not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Jordan = require("../Jordan")
local Wilds = require("../Wilds")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local BOY = "a boy of Nazareth"
local MAN = "a man of Nazareth"
local SO, JR, WL = "solomon", "jordan", "wilds"
local HOUSE, PORCH = Solomon.HOUSE, Solomon.PORCH
local TEACHERS = { 40, -24 } -- the teachers sitting in the court
local CAMP = { -20, 30 }
local RIVER = { 14, 6 } -- where John baptizes, at the east edge of the water

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function teachers(boy: boolean): { any }
	local cast = with(
		one(SO, "Teacher", "teacher1", { TEACHERS[1] - 2, TEACHERS[2] - 1 }, { face = TEACHERS }),
		one(SO, "Teacher", "teacher2", { TEACHERS[1] + 2, TEACHERS[2] - 1 }, { face = TEACHERS }),
		one(SO, "Pharisee", "teacher3", { TEACHERS[1], TEACHERS[2] - 2.4 }, { face = TEACHERS })
	)
	if boy then
		table.insert(cast, one(SO, "JesusBoy", "jesus", TEACHERS, { face = { TEACHERS[1], TEACHERS[2] - 2.4 } }))
	end
	return cast
end
local PARENTS = with(
	one(SO, "Mary", "mary", { CAMP[1] + 2, CAMP[2] + 2 }, { follow = 1 }),
	one(SO, "JosephCarpenter", "joseph", { CAMP[1] + 3, CAMP[2] + 1 }, { follow = 1 })
)

return {
	s1_passover = {
		place = "solgibeon",
		as = BOY,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "song",
		cast = with(
			one(SO, "Pilgrim", "uncle", { CAMP[1] - 4, CAMP[2] + 2 }, { face = CAMP }),
			one(SO, "Townswoman", "aunt", { CAMP[1] - 2, CAMP[2] + 4 }, { face = CAMP }),
			one(SO, "donkeyload", "donkey", { -27, 31 }, { face = { -24, 31 } })
		),
		crowds = { crowd("pilgrims", SO, { -10, 40 }, HOUSE, 50, 3, { act = "sing" }) },
		when = {
			["LUK 2:41"] = { look(SO, HOUSE[1], HOUSE[2], 8, 40, 3) },
			["LUK 2:46"] = { look(SO, TEACHERS[1], TEACHERS[2], 1.4, 5, 3) },
			["LUK 2:51"] = { look(SO, 40, -14, 1.6, 8, 2) },
		},
		before = {
			["LUK 2:43"] = cut(with(one(SO, "Pilgrim", "uncle", { CAMP[1] - 4, CAMP[2] + 2 }, { face = CAMP }), one(SO, "Townswoman", "aunt", { CAMP[1] - 2, CAMP[2] + 4 }, { face = CAMP })), "solgibeon", true, "evening", "camp", { cue("crowd", { id = "pilgrims", act = "gone" }) }),
			["LUK 2:46"] = steps(cue("people", { cast = with(teachers(true), one(SO, "Mary", "mary", { TEACHERS[1] - 1, TEACHERS[2] + 3 }, { face = TEACHERS }), one(SO, "JosephCarpenter", "joseph", { TEACHERS[1] + 1, TEACHERS[2] + 3 }, { face = TEACHERS })), afresh = true })),
		},
		beats = {
			[1] = steps(message("Going up", "The pilgrim road from Galilee at Passover: families on foot and on donkeys, singing as they go, camping at night. Jerusalem is packed, and the temple stands over it all."), pause(3)),
			[3] = steps(
				goal("The pilgrims' camp", { "camp" }, {
					part("Lift down a water skin", "do:solskin"),
					part("Fill the cooking pot", "do:solpot"),
					part("Take up the rolled tent", "do:soltentup"),
					part("Pitch it", "do:solpitch"),
				}),
				cue("people", { add = true, cast = teachers(true) }),
				goal("The temple courts", nil, { walkTo("Go up to the temple courts, where the teachers sit", "solteachers", SO, { 40, -18 }, 5) }),
				pause(1)
			),
			[5] = steps(message("Not in the camp", "The first night on the road home. Word goes round the tents: Joseph and Mary cannot find their son anywhere in the company."), pause(3)),
			[7] = steps(
				cut(PARENTS, "solseat", true, "day", "city"),
				goal("Three days", { "search" }, {
					part("Ask in the market", "do:solask1"),
					part("Ask at a lodging place", "do:solask2"),
					part("Look in the temple courts", "do:solask3"),
				}),
				pause(1)
			),
		},
	},

	s2_wilderness_voice = {
		place = "jorbrink",
		as = MAN,
		wear = "own",
		land = JR,
		dark = true,
		rise = true,
		light = "bright",
		around = "stream",
		show = { "jordan_water" },
		cast = with(one(JR, "JohnBaptist", "john", { RIVER[1] + 2, RIVER[2] }, { face = { 30, 10 } })),
		crowds = { crowd("crowd", JR, { 34, 12 }, RIVER, 90, 4) },
		when = {
			["MAT 3:1"] = { look(JR, RIVER[1] + 2, RIVER[2], 1.6, 6, 3) },
			["MAT 3:7"] = { look(JR, RIVER[1] + 2, RIVER[2], 1.6, 4, 2) },
		},
		before = {
			["MAT 3:7"] = steps(cue("people", { add = true, cast = { one(JR, "Pharisee", "pharisee1", { RIVER[1] + 6, RIVER[2] + 1 }, { face = RIVER }), one(JR, "Pharisee", "pharisee2", { RIVER[1] + 7, RIVER[2] - 1 }, { face = RIVER }) } })),
		},
		beats = {
			[1] = steps(message("The Jordan", "Eighteen years later. The valley north of the Dead Sea: dry hills, a green band of reeds and tamarisk along the river, and crowds camped on the banks."), pause(3)),
			[6] = steps(message("Camel's hair", "John's coat of camel's hair and his leather belt, just as the text says. On a flat rock: locusts and wild honey."), pause(3)),
			[8] = steps(
				goal("Into the river", nil, { walkTo("Go down to the water's edge with the crowd", "jorwade", JR, { RIVER[1] + 4, RIVER[2] + 2 }, 3) }),
				pause(1)
			),
		},
	},

	s3_baptism = {
		place = "jorbrink",
		as = MAN,
		wear = "own",
		land = JR,
		dark = true,
		rise = true,
		light = "bright",
		around = "stream",
		show = { "jordan_water" },
		cast = with(
			one(JR, "JohnBaptist", "john", { RIVER[1] + 2, RIVER[2] }, { face = { RIVER[1] + 8, RIVER[2] - 2 } }),
			one(JR, "Jesus", "jesus", { RIVER[1] + 14, RIVER[2] - 4 }, { path = { { RIVER[1] + 3.6, RIVER[2] - 1 } }, pace = 0.5 })
		),
		crowds = { crowd("crowd", JR, { 34, 12 }, RIVER, 60, 4) },
		when = {
			["MAT 3:13"] = { look(JR, RIVER[1] + 4, RIVER[2] - 1, 1.6, 6, 3) },
			["MAT 3:16"] = { cue("light", { light = "bright", fade = 1 }), look(JR, RIVER[1] + 3, RIVER[2] - 0.6, 2.4, 4, 4) },
		},
		before = {
			["MAT 3:16"] = steps(cue("people", { cast = with(
				one(JR, "JohnBaptist", "john", { RIVER[1] + 2, RIVER[2] }, { face = { RIVER[1] + 4, RIVER[2] - 1 } }),
				one(JR, "JesusWet", "jesus", { RIVER[1] + 1, RIVER[2] - 1 }, { path = { { RIVER[1] + 4, RIVER[2] - 1 } }, pace = 0.4 }),
				one(JR, "dovewing", "dove", { RIVER[1] + 4, RIVER[2] - 1.4 }, { face = { RIVER[1] + 4, RIVER[2] - 1 } })
			), afresh = true })),
		},
		beats = {
			[6] = steps(look(JR, RIVER[1] + 4, RIVER[2] - 1, 1.6, 4, 3), message("The boy in the temple", "You last saw him as a boy among the teachers. He is the one coming up out of the water."), pause(3)),
		},
	},

	s4_temptation = {
		place = "wilmiddle",
		hold = true,
		land = WL,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		cast = with(one(WL, "Jesus", "jesus", { 0, 6 }, { path = { { -20, -10 }, { Wilds.STONE[1] + 10, Wilds.STONE[2] + 8 } }, pace = 0.4 })),
		when = {
			["MAT 4:1"] = { look(WL, -10, 0, 2, 20, 4) },
			["MAT 4:3"] = { look(WL, Wilds.STONE[1] + 8, Wilds.STONE[2] + 6, 0.6, 5, 3) },
			["MAT 4:8"] = { look(WL, 20, -50, 8, 40, 4) },
			["MAT 4:11"] = { cue("light", { light = "dawn", fade = 3 }) },
		},
		before = {
			["MAT 4:2"] = steps(cue("light", { light = "sunset", fade = 4 })),
			["MAT 4:3"] = steps(cue("people", { cast = with(one(WL, "Jesus", "jesus", { Wilds.STONE[1] + 10, Wilds.STONE[2] + 8 }, { face = Wilds.STONE })), afresh = true }), cue("light", { light = "day", fade = 2 })),
			["MAT 4:5"] = cut(with(one(SO, "Jesus", "jesus", { PORCH[1] + 1, PORCH[2] - 4 }, { face = { PORCH[1] + 20, PORCH[2] } })), "solfar", false, "day", "far", { look(SO, PORCH[1], PORCH[2], 9, 14, 3) }),
			["MAT 4:8"] = cut(with(one(WL, "Jesus", "jesus", { 18, -40 }, { face = { 22, -70 } })), "wilsnow", false, "bright", "far"),
			["MAT 4:11"] = steps(cue("people", { add = true, cast = { one(WL, "angel", "angel1", { 15, -38 }, { face = { 18, -40 } }), one(WL, "angel", "angel2", { 21, -38 }, { face = { 18, -40 } }) } })),
		},
		beats = {
			[1] = steps(message("A story picture", "Your part of the journey ends here. No one else was there for what follows, so it is shown as a picture: a lone figure walking into the wilderness hills."), pause(3)),
			[12] = steps(message("It is written", "Three short pictures: stones on the ground, the high corner of the temple, and the kingdoms of the world spread out below a mountain. Each time he answers with the words of scripture."), pause(4)),
		},
	},
} :: { [string]: any }
