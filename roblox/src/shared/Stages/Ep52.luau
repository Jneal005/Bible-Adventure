--!strict
-- How episode 52 (LUK 5:1-11, MAT 5-7, MRK 4:35-41) is acted out. The player is an
-- added young hired servant in Zebedee's boat at Capernaum: "they left their
-- father Zebedee in the ship with the hired servants" (MRK 1:20), and Zebedee's
-- sons were "partners with Simon" (LUK 5:10). He washes and mends the nets, rows
-- the "other ship" (5:7) out to help haul, listens on the hillside, and in the
-- storm is in one of the "other little ships" (MRK 4:36). Jesus is an ordinary man
-- of Galilee and says only the words of the Gospels. God is not drawn.

local Kit = require("../StageKit")
local Galilee = require("../Galilee")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a hired servant of Zebedee"
local GA = "galilee"
local QUAY, SIMON, ZEBEDEE, OUT, MASTER, MOUNT = Galilee.QUAY, Galilee.SIMON, Galilee.ZEBEDEE, Galilee.OUT, Galilee.MASTER, Galilee.MOUNT
local TEACHING = { MOUNT[1] + 2, MOUNT[2] - 4 } -- where Jesus sits on the hillside

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = GA, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function zebedee(): { any }
	return with(
		one(GA, "Zebedee", "zebedee", { ZEBEDEE[1] - 2.6, ZEBEDEE[2] }, { face = ZEBEDEE }),
		one(GA, "James", "james", { ZEBEDEE[1] + 2.4, ZEBEDEE[2] + 0.3 }, { face = SIMON }),
		one(GA, "JohnApostle", "john", { ZEBEDEE[1] + 3, ZEBEDEE[2] - 0.4 }, { face = SIMON })
	)
end

return {
	s1_nets = {
		place = "galquay",
		as = SERVANT,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "dawn",
		around = "shore",
		cast = with(
			zebedee(),
			one(GA, "Simon", "simon", { SIMON[1] - 1, SIMON[2] }, { face = QUAY }),
			one(GA, "Andrew", "andrew", { SIMON[1] + 1.4, SIMON[2] + 0.3 }, { face = QUAY })
		),
		crowds = { crowd("people", { -10, -6 }, SIMON, 60, 3) },
		when = {
			["LUK 5:1"] = { look(GA, -6, -6, 1.8, 14, 3), cue("light", { light = "day", fade = 4 }) },
			["LUK 5:3"] = { look(GA, SIMON[1], SIMON[2], 1.8, 5, 2) },
			["LUK 5:8"] = { look(GA, SIMON[1], SIMON[2], 1.4, 4, 2) },
		},
		before = {
			["LUK 5:1"] = steps(cue("people", { add = true, cast = { one(GA, "Jesus", "jesus", { -4, -5 }, { face = { -10, -6 } }) } })),
			["LUK 5:3"] = steps(cue("people", { cast = with(zebedee(), one(GA, "Jesus", "jesus", { SIMON[1] + 0.6, SIMON[2] }, { face = { -10, -6 } }), one(GA, "Simon", "simon", { SIMON[1] - 2, SIMON[2] }, { face = { SIMON[1] + 0.6, SIMON[2] } })), afresh = true })),
			["LUK 5:4"] = steps(cue("people", { cast = with(one(GA, "Jesus", "jesus", { OUT[1] - 1, OUT[2] }, { face = { OUT[1] + 3, OUT[2] } }), one(GA, "Simon", "simon", { OUT[1] + 2, OUT[2] }, { face = { OUT[1] - 1, OUT[2] } }), one(GA, "Andrew", "andrew", { OUT[1] + 3.4, OUT[2] + 0.3 }, { face = OUT })), afresh = true }), look(GA, OUT[1], OUT[2], 2, 12, 2)),
		},
		beats = {
			[1] = steps(message("Capernaum", "The north shore of the Sea of Galilee: black basalt houses, a stone harbour, fishing boats about eight metres long, nets drying on the stones."), pause(3)),
			[2] = steps(
				goal("The nets", { "nets" }, {
					part("Wash the nets", "do:galwash"),
					part("Mend the tears", "do:galmend"),
					part("Spread them to dry", "do:galspread"),
				}),
				pause(1)
			),
			[7] = steps(
				cut(zebedee(), "galdeck", true, "day", "shore", { show("galilee_catch", 0.5) }),
				message("The other ship", "They are calling from Simon's boat for help. This is Zebedee's boat: the other ship."),
				goal("Partners", { "partners" }, {
					part("Row hard to reach them", "do:galrow"),
					part("Haul the net in together", "do:galhaul"),
				}),
				pause(1)
			),
			[12] = steps(
				cue("people", { cast = with(
					one(GA, "Zebedee", "zebedee", { ZEBEDEE[1] - 2.6, ZEBEDEE[2] }, { face = { -20, 10 } }),
					one(GA, "James", "james", { -2, 5 }, { path = { { -24, 14 } }, pace = 0.6, gone = true }),
					one(GA, "JohnApostle", "john", { -2, 6.4 }, { path = { { -24, 15.4 } }, pace = 0.6, gone = true })
				), afresh = true }),
				look(GA, -10, 8, 1.6, 12, 4),
				message("Left behind", "James and John step off the boat, leave their father there with you and the other hired men, and walk away up the shore."),
				pause(3)
			),
		},
	},

	s2_mount = {
		place = "galmount",
		as = SERVANT,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "bright",
		around = "mount",
		show = { "galilee_lamp" },
		cast = with(one(GA, "Jesus", "jesus", TEACHING, { face = { MOUNT[1] + 12, MOUNT[2] + 4 } })),
		crowds = { crowd("hearers", { MOUNT[1] + 12, MOUNT[2] + 4 }, TEACHING, 120, 4) },
		when = {
			["MAT 5:1"] = { look(GA, TEACHING[1], TEACHING[2], 1.6, 8, 3) },
			["MAT 7:28"] = { look(GA, MOUNT[1] + 12, MOUNT[2] + 4, 2, 16, 3) },
		},
		beats = {
			[1] = steps(message("The hillside", "A grassy slope above the lake, a natural place for a great crowd to sit and hear."), pause(2)),
			[2] = steps(
				goal("A place to sit", nil, { walkTo("Climb with the crowd and find a place where you can hear", "galsit", GA, { MOUNT[1] + 9, MOUNT[2] + 2 }, 4) }),
				pause(1)
			),
			[5] = steps(look(GA, MOUNT[1] + 14, MOUNT[2] + 6, 1.4, 10, 5), message("In the crowd", "Poor people, grieving people, hungry people: the camera passes over the faces around you as each line is spoken."), pause(2)),
			[7] = steps(look(GA, Galilee.JAIRUS[1] + 3, Galilee.JAIRUS[2] + 2, 1.4, 6, 3), message("Salt and light", "Below, a lamp burning on its stand in a house; across the valley a hill town catches the sun."), pause(2)),
			[10] = steps(
				goal("Look around", { "look" }, {
					part("Find the birds of the air", "do:galbirds"),
					part("Find the lilies of the field", "do:gallilies"),
				}),
				pause(1)
			),
			[13] = steps(
				show("galilee_houses", 1),
				cue("weather", { weather = "heavy" }),
				look(GA, MOUNT[1] + 24, MOUNT[2] + 14, 1.6, 10, 4),
				message("Two houses", "A short picture: one house on rock, one on sand. The rain comes down, the floods rise, the wind beats on both."),
				cue("weather", {}),
				hide("galilee_houses", 2),
				pause(2)
			),
		},
	},

	s3_storm = {
		place = "galout",
		as = SERVANT,
		wear = "own",
		land = GA,
		dark = true,
		rise = true,
		light = "evening",
		around = "shore",
		cast = with(
			one(GA, "Fisherman", "mate", { OUT[1] + 2.4, OUT[2] }, { face = OUT }),
			one(GA, "Jesus", "jesus", { MASTER[1] - 3, MASTER[2] }, { lies = 1, face = { MASTER[1] + 3, MASTER[2] } }),
			one(GA, "Simon", "simon", { MASTER[1] + 1, MASTER[2] }, { face = MASTER }),
			one(GA, "JohnApostle", "john", { MASTER[1] + 2.6, MASTER[2] + 0.3 }, { face = MASTER })
		),
		when = {
			["MRK 4:35"] = { look(GA, MASTER[1], MASTER[2], 1.6, 10, 3) },
			["MRK 4:37"] = { cue("weather", { weather = "heavy" }), cue("light", { light = "storm", fade = 2 }), cue("shake", { fade = 2, size = 0.5 }) },
			["MRK 4:38"] = { look(GA, MASTER[1] - 3, MASTER[2], 1, 4, 3) },
			["MRK 4:39"] = { cue("weather", {}), cue("light", { light = "evening", fade = 2 }) },
		},
		before = {
			["MRK 4:39"] = steps(cue("people", { cast = with(
				one(GA, "Fisherman", "mate", { OUT[1] + 2.4, OUT[2] }, { face = OUT }),
				one(GA, "Jesus", "jesus", { MASTER[1] - 2.4, MASTER[2] }, { face = { MASTER[1] - 2.4, MASTER[2] + 10 } }),
				one(GA, "Simon", "simon", { MASTER[1] + 1, MASTER[2] }, { face = { MASTER[1] - 2.4, MASTER[2] } }),
				one(GA, "JohnApostle", "john", { MASTER[1] + 2.6, MASTER[2] + 0.3 }, { face = { MASTER[1] - 2.4, MASTER[2] } })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("Evening on the lake", "Sudden storms come down off the hills that ring this lake."), pause(2)),
			[4] = steps(
				cue("weather", { weather = "rain" }),
				goal("The storm", { "storm" }, {
					part("Reef the sail", "do:galreef"),
					part("Bail out the water", "do:galbail"),
					part("Keep the bow into the waves", "do:galhelm"),
				}),
				pause(0.5)
			),
			[8] = steps(look(GA, OUT[1] + 10, OUT[2] + 8, 1.4, 30, 4), message("Still", "The wind stops. The water goes flat across the whole lake, under your boat too."), pause(3)),
		},
	},
} :: { [string]: any }
