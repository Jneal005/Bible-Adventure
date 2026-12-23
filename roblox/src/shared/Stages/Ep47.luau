--!strict
-- How episode 47 (Daniel 5-6) is acted out. The player is an added young scribe in
-- the palace, years after episode 46. He serves at Belshazzar's feast and fetches
-- the golden vessels; the writing appears on the plaster as marks, and the hand
-- is not drawn. 5:30 is text only, over the dark hall as the lamps go out. Under
-- Darius he copies the decree and cannot change a word. He sees Daniel kneeling at
-- his open window. At dawn he goes with the king to the den and helps pull Daniel
-- up; the lions are seen lying still. God is not drawn.

local Kit = require("../StageKit")
local Babylon = require("../Babylon")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SCRIBE = "a young scribe of the palace"
local BA = "babylon"
local HALL, THRONE, DANIEL, DEN, SCRIBES, PALACE = Babylon.HALL, Babylon.THRONE, Babylon.DANIEL, Babylon.DEN, Babylon.SCRIBES, Babylon.PALACE
local HEAD = { HALL[1], HALL[2] - 1 } -- the king's place at the head of the hall

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = BA, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function lions(): { any }
	return {
		one(BA, "lion", "lion1", { DEN[1] - 1.4, DEN[2] + 0.6 }, { lies = 1, face = DEN }),
		one(BA, "lion", "lion2", { DEN[1] + 1.4, DEN[2] - 0.4 }, { lies = 1, face = DEN }),
	}
end

return {
	s1_feast = {
		place = "babhall",
		as = SCRIBE,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "evening",
		around = "song",
		cast = with(one(BA, "Belshazzar", "king", HEAD, { face = { HALL[1], HALL[2] + 6 } })),
		crowds = { crowd("lords", { HALL[1], HALL[2] + 9 }, HEAD, 70, 3) },
		when = {
			["DAN 5:1"] = { look(BA, HALL[1], HALL[2] + 4, 2, 14, 3) },
			["DAN 5:5"] = { show("babylon_writing", 3), look(BA, HALL[1], HALL[2] - 2.6, 3.4, 5, 3), cue("crowd", { id = "lords", act = "halt" }) },
			["DAN 5:10"] = { look(BA, HALL[1] + 4, HALL[2] + 2, 1.6, 5, 2) },
			["DAN 5:13"] = { look(BA, HALL[1] + 1, HALL[2] + 2, 1.6, 5, 2) },
			["DAN 5:25"] = { look(BA, HALL[1], HALL[2] - 2.6, 3.4, 5, 3) },
		},
		before = {
			["DAN 5:10"] = steps(cue("people", { add = true, cast = { one(BA, "QueenMother", "queen", { HALL[1] + 4, HALL[2] + 2 }, { face = HEAD }) } })),
			["DAN 5:13"] = steps(cue("people", { add = true, cast = { one(BA, "DanielOld", "daniel", { HALL[1] + 1, HALL[2] + 2 }, { face = HEAD }) } })),
			["DAN 5:30"] = steps(cue("light", { light = "night", fade = 4 }), cue("crowd", { id = "lords", act = "gone" }), cue("hear", { sound = "shut" })),
		},
		beats = {
			[1] = steps(message("The banquet", "A thousand lords at long tables, lamps on stands, tall plastered walls. Outside, an enemy army is near, and nobody talks about it."), pause(2)),
			[2] = steps(
				goal("Serve the feast", { "feast" }, {
					part("Fill a jug from the wine jars", "do:babwine"),
					part("Pour for the lords", "do:babpour"),
					part("Show a late guest to his place", "do:babseat"),
				}),
				pause(1)
			),
			[4] = steps(
				goal("The golden vessels", { "vessels" }, {
					part("Bring them out of the treasury", "do:babvessels"),
					part("Set them on the king's table", "do:babtable"),
				}),
				message("From Jerusalem", "Gold cups from the house of the LORD, the house you saw built long ago in episode 38, carried here as plunder."),
				pause(1)
			),
			[8] = steps(
				goal("The old man", nil, { walkTo("Run through the dark palace to fetch Daniel", "babfetch", BA, { DANIEL[1] + 6, DANIEL[2] + 2 }, 4) }),
				pause(0.5)
			),
			[15] = steps(message("Dark", "The lamps go out, one by one. Nothing is shown."), pause(3)),
		},
	},

	s2_decree = {
		place = "babscribes",
		as = SCRIBE,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "feast", "vessels" },
		cast = with(
			one(BA, "Darius", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } }),
			one(BA, "President", "president1", { THRONE[1] - 1.4, THRONE[2] + 4 }, { face = THRONE }),
			one(BA, "President", "president2", { THRONE[1] + 1.4, THRONE[2] + 4 }, { face = THRONE })
		),
		when = {
			["DAN 6:1"] = { look(BA, THRONE[1], THRONE[2], 1.8, 8, 2) },
			["DAN 6:10"] = { look(BA, DANIEL[1] - 2.6, DANIEL[2], 2.2, 4, 3) },
			["DAN 6:14"] = { look(BA, THRONE[1], THRONE[2] - 1, 1.8, 4, 2) },
		},
		before = {
			["DAN 6:10"] = cut(with(one(BA, "DanielOld", "daniel", { DANIEL[1] - 3.4, DANIEL[2] }, { lies = 1, face = { DANIEL[1] - 10, DANIEL[2] } })), "babdaniel", true, "day", "hush"),
		},
		beats = {
			[4] = steps(
				goal("A law that cannot change", { "decree" }, {
					part("Copy out the decree", "do:babcopy"),
					part("Press the king's seal", "do:babsealing"),
				}),
				pause(1)
			),
			[7] = steps(message("Three times a day", "Walking home, you pass Daniel's house. Through the open window that faces toward Jerusalem: an old man kneeling."), pause(3)),
		},
	},

	s3_den = {
		place = "babthrone",
		as = SCRIBE,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		done = { "feast", "vessels", "decree" },
		cast = with(one(BA, "Darius", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } })),
		when = {
			["DAN 6:16"] = { look(BA, DEN[1], DEN[2], 1, 6, 2) },
			["DAN 6:18"] = { cue("light", { light = "night", fade = 3 }) },
			["DAN 6:19"] = { cue("light", { light = "dawn", fade = 3 }), look(BA, DEN[1], DEN[2], 1.2, 6, 2) },
			["DAN 6:23"] = { look(BA, DEN[1] - 2, DEN[2] - 3.6, 1.6, 4, 2) },
		},
		before = {
			["DAN 6:16"] = cut(with(lions(), one(BA, "DanielOld", "daniel", { DEN[1] - 2, DEN[2] - 5 }, { path = { DEN }, pace = 0.6, gone = true }), one(BA, "Darius", "king", { DEN[1] + 2, DEN[2] - 5 }, { face = DEN })), "babden", false, "evening", "hush"),
			["DAN 6:18"] = cut(with(one(BA, "Darius", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } })), "babthrone", true, "evening", "hush"),
			["DAN 6:19"] = cut(with(lions(), one(BA, "Darius", "king", { DEN[1] + 2, DEN[2] - 5 }, { face = DEN })), "babden", true, "dawn", "hush"),
			["DAN 6:23"] = steps(cue("people", { add = true, cast = { one(BA, "DanielOld", "daniel", { DEN[1] - 1, DEN[2] - 4.2 }, { face = { DEN[1] + 2, DEN[2] - 5 } }) } })),
		},
		beats = {
			[3] = steps(
				goal("A long night", { "night" }, { part("Keep the lamps lit", "do:bablamps") }),
				pause(1)
			),
			[7] = steps(
				goal("Up out of the den", { "rope" }, { part("Pull on the ropes with the others", "do:babrope") }),
				message("No hurt", "Not a scratch on him. Below, the lions lie still."),
				pause(2)
			),
			[10] = steps(
				cut(with(one(BA, "Darius", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } })), "babscribes", true, "day", "city"),
				goal("To every land", { "newdecree" }, { part("Write out the new decree", "do:babnew") }),
				message("Gladly", "This time you are glad to write every word."),
				pause(2)
			),
		},
	},
} :: { [string]: any }
