--!strict
-- How episode 56 (MAT 27, LUK 23, JHN 19, JHN 3:16) is acted out. The player is an
-- added onlooker, one of "all the people that came together to that sight" (LUK
-- 23:48). There is no puzzle and no fight; it is a quiet, witnessed walk through
-- the day. The scourging and the mocking inside the hall are text only behind a
-- closed gate. On the hill the camera stays far back: three crosses against the
-- sky, seen from the crowd, and nothing shown close. There is no blood and no
-- wound anywhere. The darkness, the earthquake and the veil are shown as the text
-- says and not explained. Jesus says only the words of the Gospels. God is not
-- drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local ONLOOKER = "an onlooker in the crowd"
local SO = "solomon"
local SEAT, PORCH = Solomon.SEAT, Solomon.PORCH
local HILL = { -68, 0 }
local NEAR = { -61, 3 } -- the women and the disciple, near the cross
local TOMB = { -56, -14 }

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = SO, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function women(): { any }
	return with(
		one(SO, "MaryMother", "mary", NEAR, { face = HILL }),
		one(SO, "JohnApostle", "john", { NEAR[1] + 1.2, NEAR[2] + 0.4 }, { face = HILL }),
		one(SO, "MaryMagdalene", "magdalene", { NEAR[1] + 0.6, NEAR[2] + 1.6 }, { face = HILL }),
		one(SO, "OtherMary", "othermary", { NEAR[1] - 0.8, NEAR[2] + 1.4 }, { face = HILL })
	)
end
local function hill(): { any }
	return with(
		women(),
		one(SO, "Roman", "soldier1", { HILL[1] + 3, HILL[2] + 3 }, { face = HILL }),
		one(SO, "Roman", "soldier2", { HILL[1] - 3, HILL[2] + 3 }, { face = HILL }),
		one(SO, "Centurion", "centurion", { HILL[1] + 1, HILL[2] + 4.4 }, { face = HILL })
	)
end

return {
	s1_pilate = {
		place = "solpraetorium",
		as = ONLOOKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "city",
		cast = with(
			one(SO, "Pilate", "pilate", { SEAT[1], SEAT[2] - 0.6 }, { face = { SEAT[1], SEAT[2] + 6 } }),
			one(SO, "JesusBound", "jesus", { SEAT[1] + 1.4, SEAT[2] + 3 }, { face = SEAT }),
			one(SO, "Roman", "soldier1", { SEAT[1] + 3, SEAT[2] + 3.4 }, { face = SEAT }),
			one(SO, "Roman", "soldier2", { SEAT[1] - 3, SEAT[2] + 2 }, { face = { SEAT[1], SEAT[2] + 8 } })
		),
		crowds = { crowd("people", { SEAT[1], SEAT[2] + 9 }, SEAT, 90, 3) },
		when = {
			["MAT 27:11"] = { look(SO, SEAT[1] + 0.6, SEAT[2] + 1, 1.6, 8, 3), cue("light", { light = "day", fade = 6 }) },
			["MAT 27:20"] = { look(SO, SEAT[1], SEAT[2] + 9, 1.6, 10, 2) },
			["MAT 27:24"] = { look(SO, SEAT[1], SEAT[2] - 0.6, 1.4, 5, 2) },
		},
		before = {
			["MAT 27:24"] = steps(cue("people", { add = true, cast = { one(SO, "Malchus", "servant", { SEAT[1] - 1.2, SEAT[2] + 0.6 }, { face = SEAT }) } })),
		},
		beats = {
			[1] = steps(message("Early morning", "Outside the governor's residence: a paved court, a raised judgment seat, Roman soldiers, and a crowd that keeps growing."), pause(3)),
			[16] = steps(message("That morning", "The crowd is shown as the people in that court on that morning, as the text describes, and no further. The game adds no comment on the words."), pause(3)),
			[18] = steps(
				cue("people", { cast = with(one(SO, "Roman", "soldier1", { SEAT[1] + 2, SEAT[2] + 3 }, { face = { SEAT[1], SEAT[2] + 8 } })), afresh = true }),
				cue("hear", { sound = "shut" }),
				message("Behind the gate", "The gate closes. What happens inside is given only in the words of the text. You wait outside with the crowd."),
				pause(3)
			),
		},
	},

	s2_road = {
		place = "solpraetorium",
		as = ONLOOKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		cast = with(
			one(SO, "Roman", "soldier1", { 20, 28 }, { path = { { -36, 4 } }, pace = 0.45 }),
			one(SO, "JesusBound", "jesus", { 22, 28.6 }, { path = { { -34, 4.6 } }, pace = 0.45 }),
			one(SO, "Roman", "soldier2", { 24, 28 }, { path = { { -32, 4 } }, pace = 0.45 })
		),
		crowds = { crowd("company", { 30, 30 }, { -40, 4 }, 60, 4, { path = { { 30, 30 }, { -30, 8 } }, pace = 0.45 }) },
		when = {
			["LUK 23:26"] = { look(SO, 10, 22, 1.6, 8, 3) },
			["LUK 23:27"] = { look(SO, 4, 20, 1.6, 10, 2) },
		},
		before = {
			["LUK 23:26"] = steps(cue("people", { add = true, cast = { one(SO, "CyrenianBeam", "simon", { 8, 22 }, { path = { { -36, 5.4 } }, pace = 0.45 }) } })),
			["LUK 23:27"] = steps(cue("people", { add = true, cast = { one(SO, "Townswoman", "woman1", { 6, 24 }, { path = { { -34, 7 } }, pace = 0.45 }), one(SO, "Mary", "woman2", { 7, 25 }, { path = { { -33, 8 } }, pace = 0.45 }) } })),
		},
		beats = {
			[1] = steps(message("The road out", "Out through the gate on a narrow, crowded road, to a place outside the walls beside the road."), pause(3)),
			[3] = steps(message("From the country", "A man coming in from the fields is stopped by soldiers and made to carry the beam. You walk behind him."), pause(2)),
			[7] = steps(
				goal("With the company", nil, { walkTo("Walk with the great company of people", "solcompany", SO, { -36, 6 }, 6) }),
				pause(0.5)
			),
		},
	},

	s3_calvary = {
		place = "solhill",
		as = ONLOOKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "solomon_crosses" },
		cast = hill(),
		crowds = { crowd("sight", { -42, 6 }, HILL, 80, 5) },
		when = {
			["LUK 23:33"] = { look(SO, HILL[1], HILL[2], 3, 30, 4) },
			["JHN 19:25"] = { look(SO, NEAR[1], NEAR[2], 1.6, 24, 3) },
		},
		beats = {
			[2] = steps(message("Far back", "The camera stays far back on the hill. Three crosses stand against the sky, seen from the crowd. Nothing is shown close."), pause(3)),
			[13] = steps(
				go("john", { { -44, -2 } }, 0.4, { gone = true }),
				go("mary", { { -44.6, -1 } }, 0.4, { gone = true }),
				look(SO, NEAR[1] + 6, NEAR[2] - 2, 1.6, 20, 4),
				message("His mother", "The women and the disciple whom Jesus loved stand near. Then you watch John lead Mary away."),
				pause(3)
			),
		},
	},

	s4_darkness = {
		place = "solhill",
		as = ONLOOKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "hush",
		show = { "solomon_crosses" },
		cast = hill(),
		crowds = { crowd("sight", { -42, 6 }, HILL, 70, 5) },
		when = {
			["MAT 27:45"] = { cue("light", { light = "night", fade = 8 }), look(SO, HILL[1], HILL[2], 3, 30, 4) },
			["JHN 19:30"] = { look(SO, HILL[1], HILL[2], 3, 34, 6) },
			["MAT 27:51"] = { hide("solomon_veil", 0.2), show("solomon_torn", 0.2), cue("shake", { fade = 3, size = 1 }), cue("hear", { sound = "quake" }) },
			["LUK 23:48"] = { cue("light", { light = "evening", fade = 6 }) },
		},
		before = {
			["MAT 27:51"] = cut(with(one(SO, "Teacher", "priest", { PORCH[1] + 3, PORCH[2] + 2 }, { face = PORCH })), "solcourt", false, "dim", "hush", { show("solomon_veil", 0.2), look(SO, PORCH[1] - 1, PORCH[2], 3, 8, 3) }),
			["MAT 27:54"] = cut(hill(), "solhill", true, "dim", "hush", { hide("solomon_torn", 0.2), cue("crowd", crowd("sight", { -42, 6 }, HILL, 70, 5)) }),
		},
		beats = {
			[2] = steps(message("Dark at noon", "The daylight fades at midday and stays dark. The whole crowd goes quiet."), pause(4)),
			[8] = steps(message("Silence", "Only the words, over the dark hill seen from far off. Then a long silence."), pause(6)),
			[10] = steps(message("As the text says", "The ground shakes and rocks split. In the city, the great curtain in the temple tears in two, top to bottom. The game shows these as the text says and does not explain them."), pause(3)),
			[13] = steps(
				cue("crowd", { id = "sight", act = "bow" }),
				goal("Back to the city", nil, { walkTo("Walk back toward the city with the others", "solreturn", SO, { -10, 10 }, 6) }),
				pause(0.5)
			),
		},
	},

	s5_tomb = {
		place = "soltomb",
		as = ONLOOKER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "solomon_tomb" },
		cast = with(
			one(SO, "JosephArimathaea", "joseph", { TOMB[1] + 2, TOMB[2] + 1.6 }, { face = TOMB }),
			one(SO, "Disciple", "helper", { TOMB[1] + 1, TOMB[2] + 2.4 }, { face = TOMB })
		),
		when = {
			["MAT 27:57"] = { look(SO, TOMB[1], TOMB[2], 1.6, 10, 3) },
			["MAT 27:60"] = { show("solomon_stone", 1), cue("hear", { sound = "groan" }) },
		},
		before = {
			["MAT 27:61"] = steps(cue("people", { cast = with(
				one(SO, "MaryMagdalene", "magdalene", { TOMB[1] + 4, TOMB[2] + 5 }, { lies = 1, face = TOMB }),
				one(SO, "OtherMary", "othermary", { TOMB[1] + 5.4, TOMB[2] + 5 }, { lies = 1, face = TOMB })
			), afresh = true })),
		},
		beats = {
			[2] = steps(message("A new tomb", "Evening. A clean linen cloth, a new tomb in a garden, and from a distance you see the great stone rolled across the door."), pause(3)),
			[4] = steps(cue("light", { light = "sunset", fade = 4 }), look(SO, TOMB[1] + 4.6, TOMB[2] + 5, 1.2, 8, 4), message("Sitting over against it", "The two Marys sit facing the tomb as the light goes. You sit a little way off."), pause(3)),
		},
	},

	s6_reflection = {
		place = "soltomb",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "sunset",
		around = "hush",
		show = { "solomon_tomb", "solomon_stone" },
		when = {
			["JHN 3:16"] = { look(SO, TOMB[1], TOMB[2], 1.6, 10, 8) },
		},
		beats = {
			[1] = steps(message("Earlier, to Nicodemus", "The closed tomb at dusk, and words Jesus had spoken earlier, by night, to Nicodemus."), pause(3)),
		},
	},
} :: { [string]: any }
