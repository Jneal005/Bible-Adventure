--!strict
-- How episode 49 (Ezra 1, 3; Nehemiah 1-2, 4, 6, 8) is acted out. Scenes 1-2 are a
-- prologue: the player is an added child among the first families to go home,
-- counting the vessels in Babylon and standing between the shouting and the
-- weeping when the foundation is laid. Scenes 3-6 are some ninety years later:
-- the player is an added young builder of that family. Nehemiah's prayer and
-- request are a cutaway in Shushan. The player walks beside Nehemiah's beast on
-- the night inspection, builds his family's section with a spear in one hand,
-- runs to the trumpet, and stands when Ezra opens the book. No fighting is shown:
-- the enemies only threaten (NEH 4). God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Babylon = require("../Babylon")
local Shushan = require("../Shushan")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local CHILD = "a child of the returning families"
local BUILDER = "a young builder of Jerusalem"
local SO, BA, SH = "solomon", "babylon", "shushan"
local HOUSE, PORCH, COURT = Solomon.HOUSE, Solomon.PORCH, Solomon.COURT
local WALL = { 58, -14 } -- the family's section, inside the east wall
local PULPIT = { 48, -2 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

return {
	s1_cyrus = {
		place = "babthrone",
		as = CHILD,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "bright",
		around = "city",
		cast = with(
			one(BA, "PersianScribe", "treasurer", { 21, 16 }, { face = { 18, 14 } }),
			one(BA, "Sheshbazzar", "sheshbazzar", { 16, 17 }, { face = { 18, 14 } })
		),
		crowds = { crowd("families", BA, { 4, 12 }, { 18, 14 }, 60, 3) },
		when = {
			["EZR 1:1"] = { look(BA, Babylon.GATE[1], Babylon.GATE[2], 6, 20, 3) },
			["EZR 1:5"] = { look(BA, 4, 12, 2, 14, 2) },
			["EZR 1:7"] = { look(BA, 18, 14, 1.2, 4, 2) },
		},
		beats = {
			[4] = steps(
				goal("The vessels", { "count" }, { part("Help count the gold and silver vessels", "do:babcount") }),
				pause(1)
			),
		},
	},

	s2_foundation = {
		place = "solcourt",
		hold = true,
		land = SO,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		cast = with(
			one(SO, "Zerubbabel", "zerubbabel", { PORCH[1] + 6, PORCH[2] + 2 }, { face = HOUSE }),
			one(SO, "Jeshua", "jeshua", { PORCH[1] + 6, PORCH[2] - 2 }, { face = HOUSE }),
			one(SO, "ReturnChild", "child", { COURT[1] + 6, COURT[2] }, { face = HOUSE })
		),
		crowds = {
			crowd("young", SO, { COURT[1] + 6, COURT[2] + 6 }, HOUSE, 70, 4),
			crowd("old", SO, { COURT[1] + 6, COURT[2] - 6 }, HOUSE, 40, 5),
		},
		when = {
			["EZR 3:8"] = { look(SO, HOUSE[1], HOUSE[2], 2, 16, 3) },
			["EZR 3:10"] = { cue("hear", { sound = "trumpetmid" }), cue("crowd", { id = "young", act = "sing" }) },
			["EZR 3:11"] = { cue("crowd", { id = "young", act = "shout" }), cue("hear", { sound = "shout" }) },
			["EZR 3:12"] = { cue("crowd", { id = "old", act = "bow" }), cue("hear", { sound = "sigh" }) },
		},
		beats = {
			[4] = steps(look(SO, COURT[1] + 6, COURT[2], 1.4, 6, 3), message("Joy and weeping", "On one side the young people shout for joy; on the other, old men who saw the first house weep aloud. Between them, the two sounds become one noise, heard far off."), pause(4)),
		},
	},

	s3_shushan = {
		place = "shucourt",
		hold = true,
		land = SH,
		dark = true,
		rise = true,
		light = "inside",
		around = "inside",
		cast = with(one(SH, "Nehemiah", "nehemiah", { Shushan.COURT[1] - 4, Shushan.COURT[2] + 2 }, { face = Shushan.THRONE })),
		when = {
			["NEH 1:4"] = { look(SH, Shushan.COURT[1] - 4, Shushan.COURT[2] + 2, 1.4, 4, 3) },
			["NEH 2:1"] = { look(SH, Shushan.THRONE[1], Shushan.THRONE[2] + 2, 1.6, 5, 2) },
		},
		before = {
			["NEH 2:1"] = steps(cue("people", { cast = with(
				one(SH, "Artaxerxes", "king", { Shushan.THRONE[1], Shushan.THRONE[2] - 0.6 }, { face = { Shushan.THRONE[1], Shushan.THRONE[2] + 6 } }),
				one(SH, "Nehemiah", "nehemiah", { Shushan.THRONE[1] + 1, Shushan.THRONE[2] + 2.6 }, { face = Shushan.THRONE })
			), afresh = true })),
		},
		beats = {
			[1] = steps(message("Ninety years later", "Shushan the palace, the same palace as before. The king's cupbearer has had news from Jerusalem."), pause(3)),
		},
	},

	s4_night = {
		place = "solgate",
		as = BUILDER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "solomon_ruins" },
		cast = with(
			one(SO, "Nehemiah", "nehemiah", { 54, 16 }, { follow = 1 }),
			one(SO, "asssaddle", "beast", { 55, 17 }, { follow = 1 })
		),
		when = {
			["NEH 2:11"] = { look(SO, 62, 0, 2, 20, 3) },
			["NEH 2:17"] = { cue("light", { light = "day", fade = 3 }), look(SO, 50, 20, 1.8, 10, 2) },
		},
		before = {
			["NEH 2:17"] = steps(cue("people", { cast = with(one(SO, "Nehemiah", "nehemiah", { 50, 20 }, { face = { 50, 26 } })), afresh = true }), cue("crowd", crowd("rulers", SO, { 50, 26 }, { 50, 20 }, 30, 6))),
			["NEH 2:19"] = steps(cue("people", { add = true, cast = { one(SO, "Sanballat", "sanballat", { 58, 30 }, { face = { 50, 20 } }) } })),
		},
		beats = {
			[1] = steps(message("Broken walls", "Heaps of rubble down the slopes, gates burned black, few people living in the city. Only the rebuilt house of the LORD stands whole on its hill."), pause(3)),
			[3] = steps(
				goal("By night", nil, {
					walkTo("Walk beside Nehemiah's beast out through the valley gate", "solvalley", SO, { -20, 50 }, 5),
					walkTo("Past the old well toward the rubbish gate", "soldung", SO, { 20, 54 }, 5),
					walkTo("On toward the spring gate", "solfountain", SO, { 56, 44 }, 5),
				}),
				message("No room to pass", "Here the rubble is so thick that the beast cannot get through. You go on by foot, quietly."),
				pause(1)
			),
		},
	},

	s5_wall = {
		place = "solwall",
		as = BUILDER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "work",
		show = { "solomon_ruins" },
		cast = with(
			one(SO, "BuilderGuard", "brother", { WALL[1] - 2, WALL[2] - 4 }, { face = { 70, WALL[2] } }),
			one(SO, "Nehemiah", "nehemiah", { WALL[1] - 6, WALL[2] + 6 }, { face = { 62, WALL[2] } })
		),
		when = {
			["NEH 4:1"] = { look(SO, 70, -30, 1.8, 12, 2) },
			["NEH 4:15"] = { look(SO, WALL[1], WALL[2], 1.6, 6, 2) },
			["NEH 6:15"] = { hide("solomon_ruins", 2), show("solomon_rebuilt", 3), look(SO, 62, 0, 4, 30, 4) },
		},
		before = {
			["NEH 4:1"] = cut(with(one(SO, "Sanballat", "sanballat", { 72, -30 }, { face = { 62, -14 } })), "solfar", false, "day", "far"),
			["NEH 4:4"] = cut(with( -- back on the wall, free to work again
				one(SO, "BuilderGuard", "brother", { WALL[1] - 2, WALL[2] - 4 }, { face = { 70, WALL[2] } }),
				one(SO, "Nehemiah", "nehemiah", { WALL[1] - 6, WALL[2] + 6 }, { face = { 62, WALL[2] } })
			), "solwall", true, "day", "work"),
			["NEH 4:13"] = steps(cue("crowd", crowd("guards", SO, { WALL[1] - 6, WALL[2] }, { 62, WALL[2] }, 24, 7))),
		},
		beats = {
			[3] = steps(
				message("Your family's section", "Every family builds the stretch of wall nearest its own house."),
				goal("The wall rising", { "section" }, {
					part("Sort the rubble for good stones", "do:solrubble"),
					part("Set the stones", "do:solsetstone"),
					part("Fill the core", "do:solcore"),
				}),
				pause(1)
			),
			[8] = steps(
				goal("Build and watch", { "guard" }, {
					part("Take up a stone, spear in the other hand", "do:solheap"),
					part("Set it on your section", "do:solwallset"),
				}),
				cue("hear", { sound = "trumpetloud" }),
				message("The trumpet", "A trumpet, somewhere along the wall! Everyone runs toward the sound."),
				goal("To the trumpet", nil, { walkTo("Run to where the trumpet sounded", "soltrumpet", SO, { 56, 30 }, 5) }),
				pause(1)
			),
			[12] = steps(message("Fifty and two days", "Day after day, the gaps close, until the wall goes all the way round."), pause(3)),
		},
	},

	s6_reading = {
		place = "solwall",
		as = BUILDER,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "solomon_rebuilt", "solomon_pulpit" },
		done = { "section", "guard" },
		cast = with(one(SO, "Ezra", "ezra", { PULPIT[1], PULPIT[2] - 0.4 }, { face = { PULPIT[1] - 6, PULPIT[2] + 6 } })),
		crowds = { crowd("people", SO, { PULPIT[1] - 8, PULPIT[2] + 8 }, PULPIT, 140, 8) },
		when = {
			["NEH 8:1"] = { look(SO, PULPIT[1], PULPIT[2], 2.4, 8, 3) },
			["NEH 8:6"] = { cue("crowd", { id = "people", act = "bow" }) },
			["NEH 8:12"] = { cue("crowd", { id = "people", act = "dance" }) },
		},
		beats = {
			[3] = steps(
				goal("The book opened", { "reading" }, { part("Stand up with all the people", "do:solstandup") }),
				message("Amen", "Ezra opens the book, and everyone stands. You lift your hands with the crowd and answer with them."),
				pause(2)
			),
			[7] = steps(
				goal("Portions", { "portions" }, {
					part("Take up a share of the feast", "do:solportion"),
					part("Carry it to a family with nothing prepared", "do:solfamily"),
				}),
				message("Along the wall", "That evening there is feasting all along the finished wall."),
				pause(2)
			),
		},
	},
} :: { [string]: any }
