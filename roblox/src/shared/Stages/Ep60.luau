--!strict
-- How episode 60 (ACT 9:1-31) is acted out. The player is one of "the men which
-- journeyed with him" (ACT 9:7), unnamed in the text: they hear the voice but see
-- no man, so no one is drawn speaking; there is only the light, and then it fades.
-- The player leads blind Saul by the hand into Damascus and stays on as an added
-- worker in the house of Judas in the street called Straight; what Saul's
-- companions did afterwards is not in the text (Gameplay addition). Damascus is
-- the new Roman city land. Ananias at prayer, and Barnabas in Jerusalem, are story
-- pictures. The Lord's words are the text alone. God is not drawn.

local Kit = require("../StageKit")
local Colony = require("../Colony")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local COMPANION = "one of the men who travelled with Saul"
local SO, DA, CO = "solomon", "damascus", "colony"
local J, A = Colony.JUDAS, Colony.ANANIAS
local DOOR = { J[1], J[2] + 4.6 }
local WIN = Colony.WINDOW

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

return {
	s1_letters = {
		place = "solseat",
		as = COMPANION,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "city",
		cast = with(
			one(SO, "HighPriest", "highpriest", { 30, 20.6 }, { face = { 33, 24 } }),
			one(SO, "Saul", "saul", { 32, 23 }, { face = { 30, 20.6 } })
		),
		when = {
			["ACT 9:1"] = { look(SO, 31, 22, 1.6, 6, 3) },
			["ACT 9:3"] = { cue("light", { light = "bright", fade = 0.4 }), look(DA, 20, 8, 3, 12, 3) },
			["ACT 9:7"] = { look(DA, 22, 9, 1.6, 6, 3) },
		},
		before = {
			["ACT 9:3"] = steps(cue("people", { cast = with(
				one(DA, "Saul", "saul", { 22, 8 }, { face = { -10, 8 } }),
				one(DA, "Traveller", "man1", { 24, 6.6 }, { face = { -10, 8 } }),
				one(DA, "Pilgrim", "man2", { 24.6, 9.6 }, { face = { -10, 8 } }),
				one(DA, "donkeyload", "mule", { 26, 8 }, { face = { -10, 8 } })
			), afresh = true })),
			["ACT 9:4"] = steps(cue("people", { cast = with(
				one(DA, "Saul", "saul", { 22, 8 }, { lies = 1, face = { -10, 8 } }),
				one(DA, "Traveller", "man1", { 24, 6.6 }, { face = { 22, 8 } }),
				one(DA, "Pilgrim", "man2", { 24.6, 9.6 }, { face = { 22, 8 } }),
				one(DA, "donkeyload", "mule", { 26, 8 }, { face = { -10, 8 } })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("To Damascus", "From Jerusalem north and east to Damascus, about a week on the road, through Galilee and over the hills to a green city among rivers."), pause(3)),
			[3] = steps(
				goal("Ready for the road", { "letters" }, {
					part("Take the case of sealed letters", "do:solletters"),
					part("Pack it on the mules", "do:solmules"),
				}),
				cut(with(one(DA, "Saul", "saul", { 40, 8 }, { path = { { 22, 8 } }, pace = 0.7 })), "damgate", true, "day", "wayside"),
				message("Near Damascus", "Days later. The city is in sight, green among its rivers."),
				goal("Keep up", nil, { walkTo("Keep up with Saul on the road", "damkeep", DA, { 26, 9 }, 4) }),
				pause(0.5)
			),
			[9] = steps(message("No one", "You hear the words, but you see no one. Only the light, and then it fades."), cue("light", { light = "day", fade = 5 }), pause(3)),
		},
	},

	s2_straight = {
		place = "colroad",
		as = COMPANION,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "letters" },
		cast = with(
			one(CO, "Saul", "saul", { 62, 1.4 }, { follow = 1 }),
			one(CO, "Traveller", "man1", { 64, -1 }, { follow = 2 })
		),
		crowds = { crowd("street", CO, { 20, 0 }, { 0, 0 }, 50, 3, { loose = 2.6, long = 3 }) },
		when = {
			["ACT 9:8"] = { look(CO, 60, 1, 1.6, 5, 3) },
		},
		beats = {
			[2] = steps(
				message("By the hand", "Saul cannot see. He holds your arm. Lead him in through the gate and along the street called Straight to the house of Judas, past the carts, the steps and the crowds."),
				goal("Through the gate", nil, { walkTo("Lead him in through the east gate", "colin", CO, { 46, 0 }, 3) }),
				goal("The street called Straight", nil, { walkTo("Lead him along the street, past the stalls", "colalong", CO, { 20, 0.6 }, 3) }),
				goal("The house of Judas", nil, { walkTo("Bring him to the door of Judas's house", "coldoor", CO, { DOOR[1], DOOR[2] + 1.6 }, 2.4) }),
				cue("people", { cast = with(one(CO, "Saul", "saul", { J[1] - 1, J[2] + 3.6 }, { lies = 1, face = { J[1], J[2] + 6 } }), one(CO, "Householder", "judas", { J[1] + 3, J[2] + 4.4 }, { face = DOOR })), afresh = true }),
				pause(0.5)
			),
			[3] = steps(
				message("Three days", "He neither eats nor drinks."),
				goal("In the house of Judas", { "fast" }, {
					part("Draw a cup of water", "do:colwater"),
					part("Set it in his room", "do:colroom"),
					part("Leave a little bread by him", "do:colbread"),
				}),
				pause(1)
			),
		},
	},

	s3_ananias = {
		place = "coljudas",
		as = COMPANION,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "letters", "fast" },
		cast = with(one(CO, "Saul", "saul", { J[1] - 1, J[2] + 3.6 }, { lies = 1, face = { J[1], J[2] + 6 } })),
		when = {
			["ACT 9:10"] = { look(CO, A[1], A[2] + 4, 1.4, 4, 3) },
			["ACT 9:17"] = { look(CO, J[1], J[2] + 3.8, 1.5, 3, 3) },
			["ACT 9:18"] = { cue("light", { light = "bright", fade = 0.6 }) },
		},
		before = {
			["ACT 9:18"] = steps(cue("people", { cast = with(
				one(CO, "Saul", "saul", { J[1] - 1, J[2] + 4 }, { face = { J[1] + 1, J[2] + 4.6 } }),
				one(CO, "Ananias", "ananias", { J[1] + 1, J[2] + 4.6 }, { face = { J[1] - 1, J[2] + 4 } })
			), afresh = true })),
			["ACT 9:19"] = steps(cue("light", { light = "day", fade = 3 })),
		},
		beats = {
			[1] = steps(
				cut(with(one(CO, "Ananias", "ananias", { A[1], A[2] + 4 }, { face = { A[1], A[2] + 8 } })), "colananias", false, "day", "city", { cue("bow", { id = "ananias", times = 2 }) }),
				message("A story picture", "Across the city, a disciple named Ananias is at prayer."),
				pause(2)
			),
			[6] = steps(
				cut(with(
					one(CO, "Saul", "saul", { J[1] - 1, J[2] + 3.6 }, { lies = 1, face = { J[1], J[2] + 6 } }),
					one(CO, "Ananias", "ananias", { J[1] + 0.6, J[2] + 8.6 }, { face = DOOR })
				), "coljudas", true, "day", "city"),
				goal("A knock", { "knock" }, { part("Open the street door", "do:colknock") }),
				message("A nervous man", "A man on the step asks, low, for Saul of Tarsus."),
				go("ananias", { { J[1] + 1, J[2] + 4.6 } }, 0.6),
				goal("Lead him in", nil, { walkTo("Take him to Saul's room", "colin2", CO, { J[1] + 1.4, J[2] + 6 }, 2.4) }),
				pause(0.5)
			),
		},
	},

	s4_basket = {
		place = "coljudas",
		as = COMPANION,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "letters", "fast", "knock" },
		cast = with(one(CO, "Saul", "saul", { 0, 1 }, { face = { 0, 6 } })),
		crowds = { crowd("hearers", CO, { 0, 6 }, { 0, 1 }, 40, 4) },
		when = {
			["ACT 9:20"] = { look(CO, 0, 1, 1.6, 6, 3) },
			["ACT 9:25"] = { cue("light", { light = "night", fade = 3 }) },
		},
		before = {
			["ACT 9:23"] = steps(cue("crowd", { id = "hearers", act = "gone" }), cue("light", { light = "evening", fade = 3 })),
		},
		beats = {
			[4] = steps(show("colony_watchers", 0.5), look(CO, Colony.GATE[1] - 2, 0, 1.6, 8, 3), message("Day and night", "Men are watching the gates, day and night."), pause(3)),
			[6] = steps(
				cue("light", { light = "night", fade = 2 }),
				cue("people", { cast = with(
					one(CO, "Saul", "saul", { -36, -4 }, { follow = 1 }),
					one(CO, "TempleGuard", "watch1", { 30, 2 }, { path = { { 30, 2 }, { 0, -2 } }, loop = true, pace = 0.4 }),
					one(CO, "TempleGuard", "watch2", { -10, 2 }, { path = { { -10, 2 }, { -30, -2 } }, loop = true, pace = 0.4 })
				), afresh = true }),
				message("By night", "Through the dark lanes, away from the watchers at the gates, to a house built on the city wall."),
				goal("The basket", { "basket" }, {
					part("Take one side of the great rope basket", "do:colrope"),
					part("Carry it up into the house on the wall", "do:colup"),
				}),
				show("colony_basket", 0.5),
				goal("Let him down", { "lower" }, { part("Let the rope out, hand over hand", "do:collower") }),
				look(CO, Colony.WALL - 2, WIN[2], 2.6, 6, 3),
				pause(1)
			),
			[8] = steps(
				hide("colony_basket", 0.2),
				cut(with(
					one(SO, "Saul", "saul", { 42, -20 }, { face = { 38, -20 } }),
					one(SO, "Barnabas", "barnabas", { 41, -18.6 }, { face = { 38, -20 } }),
					one(SO, "Simon", "peter", { 37, -20.6 }, { face = { 42, -20 } }),
					one(SO, "James", "james", { 36.6, -19 }, { face = { 42, -20 } })
				), "solcourt", false, "day", "city"),
				message("A story picture", "Jerusalem: the disciples are afraid of him, until Barnabas brings him to the apostles."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
