--!strict
-- How episode 55 (MAT 21:1-13, MAT 26:17-75, JHN 13:1-17) is acted out. The player
-- is an added young servant in the house where the upper room is; the text says
-- only that the disciples were sent "to such a man" (MAT 26:18). He never enters
-- the upper room while the twelve are there: the foot washing and the supper are
-- story pictures. The words over the bread and the cup are shown exactly as
-- written, with no explanation. In the garden he watches from among the olive
-- trees. The sword flashes once and the servant clutches his head, with no wound
-- shown; there is no fight for the player. Jesus says only the words of the
-- Gospels. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Bethany = require("../Bethany")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a young servant of the householder"
local SO, BT = "solomon", "bethany"
local COURT, GATE = Solomon.COURT, Solomon.GATE
local UPPER = { 0, 40 }
local FIRE = { -28, -6 }
local GARDEN = Bethany.GARDEN
local PRAY = { GARDEN[1] - 6, GARDEN[2] - 4 } -- "a stone's cast" further on (LUK 22:41)

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function room(): { any }
	local cast = with(one(SO, "Jesus", "jesus", { UPPER[1], UPPER[2] - 2 }, { face = { UPPER[1], UPPER[2] + 2 } }))
	local names = { "Simon", "JohnApostle", "James", "Andrew", "Thomas", "Judas", "Disciple", "Disciple", "Disciple", "Disciple", "Disciple", "Disciple" }
	for i, name in names do
		local side = if i % 2 == 0 then 1 else -1
		local k = (i - 1) // 2
		table.insert(cast, one(SO, name, "d" .. i, { UPPER[1] + side * (1.2 + k * 0.6), UPPER[2] - 1.6 + k * 0.5 }, { face = { UPPER[1], UPPER[2] - 1 } }))
	end
	return cast
end
local function three(at: { number }, lie: boolean): { any }
	local more = if lie then { lies = 1, face = PRAY } else { face = PRAY }
	return with(
		one(BT, "Simon", "simon", at, more),
		one(BT, "James", "james", { at[1] + 1.4, at[2] + 0.6 }, more),
		one(BT, "JohnApostle", "john", { at[1] - 1.2, at[2] + 0.8 }, more)
	)
end

return {
	s1_entry = {
		place = "betroad",
		as = SERVANT,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		crowds = { crowd("pilgrims", BT, { -30, 4 }, { -10, 4 }, 90, 3) },
		when = {
			["MAT 21:1"] = { look(BT, -16, 4, 4, 30, 3) },
			["MAT 21:7"] = { look(BT, -4, 4, 1.8, 6, 2) },
			["MAT 21:9"] = { cue("crowd", { id = "pilgrims", act = "shout" }), cue("hear", { sound = "shout" }) },
			["MAT 21:12"] = { look(SO, 36, -26, 1.4, 6, 2) },
		},
		before = {
			["MAT 21:6"] = steps(cue("people", { cast = with(
				one(BT, "Jesus", "jesus", { -2, 4.4 }, { path = { { -40, 4.4 } }, pace = 0.35 }),
				one(BT, "assridden", "colt", { -2, 3.6 }, { path = { { -40, 3.6 } }, pace = 0.35 }),
				one(BT, "Simon", "simon", { 0, 5.6 }, { path = { { -38, 5.6 } }, pace = 0.35 })
			), afresh = true })),
			["MAT 21:10"] = cut({}, "solgate", true, "bright", "city", {
				cue("crowd", { id = "pilgrims", act = "gone" }),
				cue("crowd", crowd("city", SO, { 54, 14 }, GATE, 60, 4, { act = "halt" })),
			}),
			["MAT 21:12"] = cut(with(
				one(SO, "Jesus", "jesus", { 36, -22.6 }, { face = { 36, -26 } }),
				one(SO, "Changer", "changer1", { 32, -27 }, { face = { 36, -22 } }),
				one(SO, "Changer", "changer2", { 39, -27 }, { face = { 36, -22 } })
			), "solcourt", true, "bright", "city", {
				show("solomon_tables", 0.2),
				cue("crowd", { id = "city", act = "gone" }),
				cue("crowd", crowd("court", SO, { 44, -20 }, { 36, -24 }, 50, 5)),
			}),
		},
		beats = {
			[1] = steps(message("Over the Mount of Olives", "The road down from Bethphage into Jerusalem at Passover: crowds of pilgrims, branches of palm and olive, and below, the temple shining in the sun."), pause(3)),
			[6] = steps(
				goal("In the way", { "road" }, {
					part("Spread your cloak on the road", "do:betcloak"),
					part("Cut branches from the trees", "do:betcut"),
					part("Strew them in the way", "do:betstrew"),
				}),
				pause(0.5)
			),
			[10] = steps(message("The Court of the Gentiles", "Under the colonnades: tables of money changers and stalls of dove sellers, where pilgrims change their coins and buy their offerings."), pause(3)),
			[13] = steps(
				hide("solomon_tables", 0.2),
				show("solomon_overturned", 0.2),
				cue("hear", { sound = "shut" }),
				cue("people", { cast = with(one(SO, "Jesus", "jesus", { 36, -22.6 }, { face = { 36, -26 } })), afresh = true }),
				message("Over", "Tables go over and coins scatter across the stones. No one is hurt; you step back with the crowd."),
				pause(3)
			),
		},
	},

	s2_room = {
		place = "solmaster",
		as = SERVANT,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(one(SO, "Householder", "master", { 22, 31 }, { face = { 22, 27 } })),
		when = {
			["MAT 26:19"] = { look(SO, 22, 30, 1.6, 6, 2) },
			["MAT 26:20"] = { cue("light", { light = "evening", fade = 3 }) },
		},
		before = {
			["MAT 26:19"] = steps(cue("people", { add = true, cast = { one(SO, "Simon", "simon", { 20, 27 }, { face = { 22, 31 } }), one(SO, "JohnApostle", "john", { 21.6, 26.4 }, { face = { 22, 31 } }) } })),
		},
		beats = {
			[4] = steps(
				goal("Make ready", { "room" }, {
					part("Lay out the low tables and cushions", "do:solcushion"),
					part("Fill the water jar", "do:solfillj"),
					part("Fill the basin and lay the towel by it", "do:solbasin"),
					part("Set out the lamps", "do:sollamp"),
					part("Set the bread without leaven ready", "do:solloaves"),
				}),
				pause(1)
			),
			[6] = steps(
				show("solomon_upper", 0.2),
				cut(room(), "solupper", false, "inside", "inside"),
				message("A story picture", "You wait below in the courtyard. The upper room is lit with lamps; what happens there is shown as a picture."),
				pause(2)
			),
		},
	},

	s3_feet = {
		place = "solupper",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		show = { "solomon_upper" },
		done = { "room" },
		cast = room(),
		when = {
			["JHN 13:4"] = { go("jesus", { { UPPER[1] + 3.2, UPPER[2] + 1.6 } }, 0.5) },
			["JHN 13:6"] = { look(SO, UPPER[1] - 1.2, UPPER[2] - 1.6, 1.2, 3, 2) },
		},
		beats = {
			[9] = steps(look(SO, UPPER[1] + 3.2, UPPER[2] + 2, 0.4, 2, 3), message("The basin", "The towel and the basin are the ones you set out."), pause(3)),
		},
	},

	s4_supper = {
		place = "solupper",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		show = { "solomon_upper" },
		done = { "room" },
		cast = room(),
		when = {
			["MAT 26:21"] = { look(SO, UPPER[1], UPPER[2] - 1, 1.4, 5, 3) },
			["MAT 26:26"] = { look(SO, UPPER[1], UPPER[2] - 2, 1.2, 2.4, 3) },
		},
		before = {
			["MAT 26:25"] = steps(look(SO, UPPER[1] + 2.4, UPPER[2] - 1.6, 1.4, 3, 2)),
		},
		beats = {
			[7] = steps(message("As written", "The words over the bread and the cup are shown exactly as they are written. Churches understand and keep them in different ways, and the game does not explain them."), pause(3)),
			[9] = steps(
				cut(with(
					one(SO, "Jesus", "jesus", { 22, 30 }, { path = { { 58, 14 } }, pace = 0.6, gone = true }),
					one(SO, "Simon", "simon", { 23, 31 }, { path = { { 59, 15 } }, pace = 0.6, gone = true }),
					one(SO, "JohnApostle", "john", { 21, 31 }, { path = { { 57, 15 } }, pace = 0.6, gone = true })
				), "solmaster", true, "night", "hush"),
				message("Out into the dark", "Singing through the floor above, and then they come down and go out into the night, toward the Mount of Olives. You follow, a long way behind."),
				goal("Follow", nil, { walkTo("Follow them at a distance toward the gate", "solfollow", SO, { 54, 14 }, 6) }),
				pause(0.5)
			),
		},
	},

	s5_garden = {
		place = "betgarden",
		as = SERVANT,
		wear = "own",
		land = BT,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "bethany_moon" },
		cast = with(
			one(BT, "Jesus", "jesus", { GARDEN[1], GARDEN[2] }, { face = PRAY }),
			three({ GARDEN[1] + 1.6, GARDEN[2] + 1.6 }, false),
			one(BT, "Disciple", "d1", { GARDEN[1] + 8, GARDEN[2] + 6 }, { lies = 1, face = GARDEN }),
			one(BT, "Andrew", "d2", { GARDEN[1] + 9.4, GARDEN[2] + 4.6 }, { lies = 1, face = GARDEN })
		),
		when = {
			["MAT 26:36"] = { look(BT, GARDEN[1], GARDEN[2], 1.6, 8, 3) },
			["MAT 26:39"] = { go("jesus", { PRAY }, 0.4), look(BT, PRAY[1], PRAY[2], 1, 5, 3) },
			["MAT 26:47"] = { show("bethany_torches", 1), look(BT, GARDEN[1] + 14, GARDEN[2] + 4, 1.8, 10, 3) },
			["MAT 26:51"] = { look(BT, GARDEN[1] + 1, GARDEN[2] + 1, 1.6, 4, 2) },
		},
		before = {
			["MAT 26:40"] = steps(cue("people", { cast = with(one(BT, "Jesus", "jesus", { GARDEN[1] + 0.6, GARDEN[2] + 0.6 }, { face = { GARDEN[1] + 1.6, GARDEN[2] + 1.6 } }), three({ GARDEN[1] + 1.6, GARDEN[2] + 1.6 }, true)), afresh = true })),
			["MAT 26:47"] = steps(cue("people", { cast = with(
				one(BT, "Jesus", "jesus", { GARDEN[1], GARDEN[2] }, { face = { GARDEN[1] + 6, GARDEN[2] + 2 } }),
				three({ GARDEN[1] - 1.6, GARDEN[2] - 1 }, false),
				one(BT, "Judas", "judas", { GARDEN[1] + 12, GARDEN[2] + 4 }, { path = { { GARDEN[1] + 1.4, GARDEN[2] + 0.6 } }, pace = 0.5 }),
				one(BT, "TempleGuard", "guard1", { GARDEN[1] + 14, GARDEN[2] + 3 }, { path = { { GARDEN[1] + 4, GARDEN[2] + 1 } }, pace = 0.5 }),
				one(BT, "TempleGuard", "guard2", { GARDEN[1] + 15, GARDEN[2] + 5 }, { path = { { GARDEN[1] + 5, GARDEN[2] + 2.6 } }, pace = 0.5 }),
				one(BT, "Malchus", "malchus", { GARDEN[1] + 13, GARDEN[2] + 6 }, { path = { { GARDEN[1] + 2.6, GARDEN[2] + 2.4 } }, pace = 0.5 })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("Gethsemane", "An olive grove with an oil press, on the slope of the Mount of Olives. The Passover moon is full."), pause(3)),
			[10] = steps(
				goal("Keep watch", { "watch" }, { part("Stay awake among the olive trees", "do:betwatch") }),
				pause(1)
			),
			[15] = steps(cue("hear", { sound = "clap" }), look(BT, GARDEN[1] + 2.6, GARDEN[2] + 2.4, 1.6, 3, 2), message("One flash", "A sword flashes once in the torchlight, and the high priest's servant clutches the side of his head. Nobody fights. You do not move."), pause(3)),
			[19] = steps(
				cue("people", { cast = {}, afresh = true }),
				message("Scattered", "Everyone runs. You run with them, then stop, and turn, and follow the torches back toward the city."),
				goal("The torches", nil, { walkTo("Follow the torches back toward the city", "betback", BT, { -20, 6 }, 6) }),
				pause(0.5)
			),
		},
	},

	s6_courtyard = {
		place = "solpalace",
		as = SERVANT,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_palace" },
		done = { "room", "watch" },
		cast = with(
			one(SO, "SimonGrief", "simon", { FIRE[1] - 1.4, FIRE[2] + 1 }, { face = FIRE }),
			one(SO, "Maid", "maid", { FIRE[1] + 1.4, FIRE[2] + 1.2 }, { face = FIRE }),
			one(SO, "TempleGuard", "officer1", { FIRE[1], FIRE[2] - 1.6 }, { face = FIRE }),
			one(SO, "Malchus", "servant1", { FIRE[1] + 1.8, FIRE[2] - 1 }, { face = FIRE })
		),
		when = {
			["MAT 26:69"] = { look(SO, FIRE[1] - 1.4, FIRE[2] + 1, 1.6, 4, 2) },
			["MAT 26:74"] = { cue("hear", { sound = "wings" }) },
		},
		before = {
			["MAT 26:71"] = steps(go("simon", { { FIRE[1] - 2, FIRE[2] + 5 } }, 0.6)),
		},
		beats = {
			[1] = steps(message("The high priest's courtyard", "Night. A fire of coals, servants and officers warming themselves, a porch, and the gate."), pause(2)),
			[2] = steps(
				goal("By the fire", nil, { walkTo("Slip in among the servants and stand by the fire", "solfire2", SO, { FIRE[1] + 2.4, FIRE[2] + 2.4 }, 2.4) }),
				pause(0.5)
			),
			[10] = steps(
				go("simon", { { -30, 4 }, { -30, 12 } }, 0.6, { gone = true }),
				look(SO, -30, 2, 1.6, 3, 3),
				message("Out", "The cock crows. Peter goes out through the gate. You see his face as he passes."),
				cue("light", { light = "dim", fade = 3 }),
				pause(3)
			),
		},
	},
} :: { [string]: any }
