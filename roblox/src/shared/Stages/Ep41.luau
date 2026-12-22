--!strict
-- How episode 41 (2KI 2, 4, 5) is acted out. Elijah's going up is watched from
-- among the fifty sons of the prophets "afar off" (2:7): wind, storm and light, and
-- the chariot of fire as KJV text only. The player is an added girl of the
-- prophets' village who lends her family's jars (4:3); the oil is glimpsed through a
-- closing door. The Shunammite's story is a tale she hears later, and the child's
-- death is text only: his mother is seen carrying him upstairs. As the little maid
-- (5:2), the raid is a burning field far off; she serves in Naaman's house. The text
-- does not say she is the same girl, and the game does not claim it. Last, the
-- player is one of Naaman's servants. God is not drawn.

local Kit = require("../StageKit")
local Samaria = require("../Samaria")
local Damascus = require("../Damascus")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local GIRL = "a girl of the prophets' village"
local MAID = "the little maid"
local MAN = "one of Naaman's servants"
local SA, DA, JO = "samaria", "damascus", "jordan"
local VILLAGE, ELISHA, WIDOW, GATE, WELL = Samaria.VILLAGE, Samaria.ELISHA, Samaria.WIDOW, Samaria.GATE, Samaria.WELL
local HOUSE, COURT, CART, DGATE = Damascus.HOUSE, Damascus.COURT, Damascus.CART, Damascus.GATE
local DOOR = { VILLAGE[1] + 7, VILLAGE[2] - 3 } -- the widow's door
local BRINK = { 20, 8 } -- the east brink of the Jordan

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local NAAMAN = with(
	one(SA, "Naaman", "naaman", { ELISHA[1] + 6, ELISHA[2] + 4 }, { face = ELISHA }),
	one(SA, "SyrianServant1", "servant1", { ELISHA[1] + 8, ELISHA[2] + 5 }, { face = ELISHA }),
	one(SA, "chariot", "chariot", { ELISHA[1] + 12, ELISHA[2] + 6 }, { face = { 0, 0 } })
)

return {
	s1_whirlwind = {
		place = "jorfar",
		hold = true,
		land = JO,
		dark = true,
		rise = true,
		light = "day",
		around = "far",
		show = { "jordan_water" },
		cast = with(
			one(JO, "Elijah", "elijah", { -14, 4 }, { face = { 0, 0 } }),
			one(JO, "Elisha", "elisha", { -14, 6 }, { face = { 0, 0 } })
		),
		crowds = { crowd("fifty", JO, { -30, 14 }, { 0, 0 }, 50, 2) },
		when = {
			["2KI 2:1"] = { look(JO, -14, 5, 1.6, 8, 2) },
			["2KI 2:7"] = { look(JO, -14, 5, 1.4, 20, 3) },
			["2KI 2:8"] = { hide("jordan_water", 2), go("elijah", { { 0, 4 }, { 18, 4 } }, 1), go("elisha", { { 0, 6 }, { 18, 6 } }, 1) },
			["2KI 2:11"] = { cue("weather", { weather = "heavy" }), cue("light", { light = "storm", fade = 1 }), cue("hear", { sound = "thunder" }), go("elijah", { { 40, -10 } }, 5, { gone = true }) },
			["2KI 2:12"] = { cue("weather", {}), cue("light", { light = "day", fade = 4 }), look(JO, 18, 6, 1.4, 6, 2) },
			["2KI 2:13"] = { show("jordan_water", 1) },
			["2KI 2:14"] = { hide("jordan_water", 2), go("elisha", { { 0, 6 }, { -14, 6 } }, 1) },
		},
		before = {
			["2KI 2:13"] = steps(message("Only one", "Wind, and a blaze of light you cannot look at. When you can see again, only one man is on the far bank."), pause(2)),
		},
		beats = {
			[1] = steps(message("From the hill", "Elijah called Elisha from the plough, and Elisha has followed him since. Saved to your journal. You watch with the fifty sons of the prophets, from far off."), pause(3)),
		},
	},

	s2_oil = {
		place = "samvillage",
		as = GIRL,
		wear = "own",
		land = SA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(
			one(SA, "ProphetWidow", "widow", { DOOR[1], DOOR[2] }, { face = { ELISHA[1], ELISHA[2] } }),
			one(SA, "Elisha", "elisha", { DOOR[1] - 4, DOOR[2] - 3 }, { face = DOOR }),
			one(SA, "WidowBoy1", "boy1", { DOOR[1] + 1.4, DOOR[2] + 1 }, { face = DOOR }),
			one(SA, "WidowBoy2", "boy2", { DOOR[1] + 2.4, DOOR[2] + 0.4 }, { face = DOOR })
		),
		when = {
			["2KI 4:1"] = { look(SA, DOOR[1] - 2, DOOR[2] - 1.4, 1.6, 6, 2) },
			["2KI 4:5"] = { look(SA, DOOR[1], DOOR[2], 1.2, 4, 2), cue("hear", { sound = "shut" }) },
		},
		beats = {
			[3] = steps(
				goal("Borrow not a few", { "jars" }, {
					part("Carry out your mother's big jar", "do:samjar1"),
					part("Set it at the widow's door", "do:samlend1"),
					part("Bring the bowls from the shelf", "do:samjar2"),
					part("Add them to the line", "do:samlend2"),
				}),
				show("samaria_jars", 1),
				pause(1)
			),
			[5] = steps(message("Through the doorway", "As the door closes you glimpse it: the little pot pouring into jar after jar, until the last one, and then it stops."), pause(3)),
		},
	},

	s3_shunem = {
		place = "samwidow",
		hold = true,
		land = SA,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		done = { "jars" },
		cast = with(
			one(SA, "Shunammite", "woman", { WIDOW[1] - 1, WIDOW[2] - 3.4 }, { face = { WIDOW[1] - 5, WIDOW[2] - 5 } }),
			one(SA, "Elisha", "elisha", { WIDOW[1] - 5, WIDOW[2] - 5 }, { face = WIDOW }),
			one(SA, "Gehazi", "gehazi", { WIDOW[1] - 6.4, WIDOW[2] - 4 }, { face = WIDOW })
		),
		when = {
			["2KI 4:8"] = { look(SA, WIDOW[1], WIDOW[2], 2.4, 8, 2) },
			["2KI 4:32"] = { look(SA, WIDOW[1], WIDOW[2], 3.4, 6, 2) },
		},
		before = {
			["2KI 4:18"] = steps(cue("people", { cast = with(
				one(SA, "Shunammite", "woman", { WIDOW[1] - 2.6, WIDOW[2] - 1.4 }, { path = { { WIDOW[1] - 2.6, WIDOW[2] + 1.4 } }, pace = 0.5, gone = true })
			), afresh = true })),
			["2KI 4:36"] = steps(cue("people", { cast = with(
				one(SA, "Shunammite", "woman", { WIDOW[1] - 1, WIDOW[2] - 3.4 }, { face = { WIDOW[1] - 5, WIDOW[2] - 5 } }),
				one(SA, "WidowSon", "son", { WIDOW[1] - 1.8, WIDOW[2] - 2.6 }, { face = { WIDOW[1] - 1, WIDOW[2] - 3.4 } }),
				one(SA, "Elisha", "elisha", { WIDOW[1] - 5, WIDOW[2] - 5 }, { face = WIDOW })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("A story from travellers", "Later, travellers tell it at the well: a great woman of Shunem, a little room built on the wall, and a son."), pause(3)),
			[5] = steps(message("Up the stair", "His mother carries him up the stair to the little room."), pause(2)),
		},
	},

	s4_maid = {
		place = "samvillage",
		as = MAID,
		wear = "own",
		land = SA,
		dark = true,
		rise = true,
		light = "evening",
		around = "far",
		show = { "samaria_raid" },
		done = { "jars" },
		when = {
			["2KI 5:1"] = { look(SA, -40, 56, 2, 30, 3) },
		},
		beats = {
			[3] = steps(
				message("Far off", "A field burning, far off. Then a long road north, walking behind a Syrian cart."),
				cut(with(one(DA, "NaamanWife", "wife", { COURT[1] - 2, COURT[2] - 1 }, { face = COURT })), "damcourt", true, "day", "flock"),
				pause(1)
			),
			[4] = steps(message("Damascus", "Green gardens, two rivers, and a great house round a court, where you wait on the captain's wife."), pause(2)),
			[5] = steps(
				goal("In Naaman's house", { "maid", "notice" }, {
					part("Fill a jar at the river", "do:damfill"),
					part("Pour it into your mistress's basin", "do:damwife"),
					part("Grind the grain", "do:damgrind"),
					part("Notice the master", "do:damnotice"),
				}),
				cue("people", { add = true, cast = { one(DA, "Naaman", "naaman", { COURT[1], COURT[2] - 4.6 }, { face = COURT }) } }),
				pause(1)
			),
		},
	},

	s5_jordan = {
		place = "damcourt",
		as = MAN,
		wear = "own",
		land = DA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "jars", "maid", "notice" },
		cast = with(one(DA, "Naaman", "naaman", { CART[1] + 2, CART[2] - 2 }, { face = CART }), one(DA, "LittleMaid", "maid", { COURT[1] - 2, COURT[2] }, { face = COURT })),
		when = {
			["2KI 5:9"] = { look(SA, ELISHA[1] + 6, ELISHA[2] + 4, 1.6, 8, 2) },
			["2KI 5:14"] = { look(JO, 14, 6, 1, 6, 2) },
			["2KI 5:15"] = { look(SA, ELISHA[1] + 4, ELISHA[2] + 3, 1.6, 5, 2) },
		},
		before = {
			["2KI 5:6"] = cut(with(one(SA, "KingOfIsrael", "king", { GATE[1] + 4, GATE[2] - 3 }, { face = { GATE[1] - 2, GATE[2] } })), "samgate", false, "day", "city"),
			["2KI 5:9"] = cut(NAAMAN, "samgate", true, "day", "city"),
			["2KI 5:11"] = steps(go("naaman", { { 30, 30 } }, 1.4)),
			["2KI 5:13"] = cut(with(
				one(JO, "Naaman", "naaman", { BRINK[1] + 3, BRINK[2] }, { face = { 0, 6 } }),
				one(JO, "SyrianServant1", "servant1", { BRINK[1] + 5, BRINK[2] + 2 }, { face = { BRINK[1] + 3, BRINK[2] } })
			), "jorbrink", true, "day", "stream", { cue("weather", {}) }),
			["2KI 5:15"] = cut(with(
				one(SA, "Naaman", "naaman", { ELISHA[1] + 2, ELISHA[2] + 3 }, { face = ELISHA }),
				one(SA, "Elisha", "elisha", { ELISHA[1], ELISHA[2] + 2.4 }, { face = { ELISHA[1] + 2, ELISHA[2] + 3 } }),
				one(SA, "SyrianServant1", "servant1", { ELISHA[1] + 4, ELISHA[2] + 4 }, { face = ELISHA })
			), "samelisha", true, "day", "city"),
		},
		beats = {
			[1] = steps(message("On the road", "Now you are one of Naaman's servants, going with him to Israel."), pause(2)),
			[2] = steps(
				goal("Gifts for the road", { "gifts" }, {
					part("Carry out the silver", "do:damsilver"),
					part("Load it on the cart", "do:damload1"),
					part("Bring the changes of raiment", "do:damcloth"),
					part("Load them", "do:damload2"),
				}),
				goal("The road to Samaria", nil, { walkTo("Go out by the gate on the road to Israel", "damout", DA, DGATE, 4) }),
				pause(1)
			),
			[5] = steps(
				goal("The man of God", { "ask" }, {
					part("Ask a woman at the well", "do:samask1"),
					part("Ask the men at the gate", "do:samask2"),
				}),
				goal("His door", nil, { walkTo("Go to the prophet's house", "samfound", SA, { ELISHA[1] + 4, ELISHA[2] + 4 }, 4) }),
				pause(1)
			),
			[9] = steps(
				goal("My father", { "plead" }, { part("Say it with the other servants", "do:jorsay") }),
				pause(0.5)
			),
			[11] = steps(
				go("naaman", { { 12, 6 } }, 1),
				goal("Seven times", { "dips" }, { part("Count each dip", "do:jordip") }),
				go("naaman", { { BRINK[1] + 2, BRINK[2] } }, 1),
				message("Like a little child's", "He comes up the seventh time and stares at his own arms."),
				pause(2)
			),
			[14] = steps(
				goal("Earth of Israel", { "earth" }, {
					part("Dig a load for the first mule", "do:samearth1"),
					part("Fill the second mule's baskets", "do:samearth2"),
				}),
				message("Home", "The caravan turns north for Damascus, where the little maid is waiting."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
