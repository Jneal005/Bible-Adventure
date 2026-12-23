--!strict
-- How episode 48 (Esther) is acted out. The player is an added young servant, one
-- of "Esther's maids and her chamberlains" (EST 4:4). He carries water and bread in
-- the house of the women, runs the clothes and the copy of the decree between the
-- queen's house and the king's gate with Hatach, fasts three days with the queen's
-- house, lays the banquet, and copies and packs the new letters. He watches from
-- the doorway of the inner court as Esther goes in. The plotters' end (2:23) and
-- Haman's (7:10) are text only; the camera stays in the empty banquet room. The
-- fighting of 9:1-19 is a journal card. The book never names God, and the game
-- does not add his name to anyone's lines.

local Kit = require("../StageKit")
local Shushan = require("../Shushan")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local SERVANT = "a young servant of the queen's house"
local SH = "shushan"
local THRONE, COURT, DOOR, GATE, WOMEN, QUEEN, STREET, SCRIBES = Shushan.THRONE, Shushan.COURT, Shushan.DOOR, Shushan.GATE, Shushan.WOMEN, Shushan.QUEEN, Shushan.STREET, Shushan.SCRIBES
local KING = { THRONE[1], THRONE[2] - 0.6 }
local TABLE = { QUEEN[1], QUEEN[2] + 10 } -- the queen's banquet, before her house

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = SH, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function king(more: any?): any
	return one(SH, "Ahasuerus", "king", KING, more or { face = { THRONE[1], THRONE[2] + 6 } })
end
local function banquet(): { any }
	return with(
		one(SH, "Ahasuerus", "king", { TABLE[1] - 2, TABLE[2] }, { face = TABLE }),
		one(SH, "EstherQueen", "esther", { TABLE[1], TABLE[2] - 1.4 }, { face = TABLE }),
		one(SH, "Haman", "haman", { TABLE[1] + 2, TABLE[2] }, { face = TABLE })
	)
end

return {
	s1_queen = {
		place = "shugate",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "bright",
		around = "city",
		cast = with(one(SH, "Mordecai", "mordecai", { GATE[1] - 5, GATE[2] + 3.6 }, { face = { GATE[1] + 4, GATE[2] + 4 } })),
		when = {
			["EST 2:5"] = { look(SH, GATE[1] - 5, GATE[2] + 3.6, 1.6, 6, 2) },
			["EST 2:8"] = { look(SH, WOMEN[1], WOMEN[2] + 6, 1.8, 8, 2) },
			["EST 2:17"] = { look(SH, KING[1], KING[2] + 3, 1.8, 6, 2) },
			["EST 2:21"] = { look(SH, GATE[1], GATE[2], 2, 8, 2) },
		},
		before = {
			["EST 2:8"] = cut(with(
				one(SH, "Esther", "esther", { WOMEN[1], WOMEN[2] + 6 }, { face = { WOMEN[1] + 3, WOMEN[2] + 7 } }),
				one(SH, "Hatach", "hegai", { WOMEN[1] + 3, WOMEN[2] + 7 }, { face = { WOMEN[1], WOMEN[2] + 6 } })
			), "shuwomen", true, "day", "inside"),
			["EST 2:15"] = cut(with(king(), one(SH, "EstherQueen", "esther", { KING[1], KING[2] + 4 }, { face = KING })), "shudoor", false, "bright", "song", {
				cue("crowd", crowd("court", { COURT[1], COURT[2] + 2 }, THRONE, 40, 3)),
			}),
			["EST 2:19"] = cut(with(one(SH, "Mordecai", "mordecai", { GATE[1] - 5, GATE[2] + 3.6 }, { face = { GATE[1] + 4, GATE[2] + 4 } })), "shugate", true, "day", "city", {
				cue("crowd", { id = "court", act = "gone" }),
			}),
		},
		beats = {
			[1] = steps(message("A new queen", "King Ahasuerus put away Queen Vashti, and a search was made through the kingdom for a new queen. Saved to your journal."), pause(3)),
			[2] = steps(message("Shushan the palace", "Tall columns crowned with double bull heads, walls of glazed brick in blue and gold, gardens, and the king's gate, where the officials sit."), pause(3)),
			[5] = steps(
				cut(with(one(SH, "Mordecai", "mordecai", { WOMEN[1] + 10, WOMEN[2] + 10 }, { path = { { WOMEN[1] - 10, WOMEN[2] + 10 } }, pace = 0.5 })), "shuwomen", true, "day", "inside"),
				goal("The house of the women", { "women" }, {
					part("Fill a jug of water", "do:shuwell"),
					part("Pour it into the basins", "do:shubath"),
					part("Bring bread from the kitchens", "do:shubread"),
					part("Set it on the maidens' table", "do:shumaids"),
				}),
				pause(1)
			),
			[9] = steps(
				cut(with(king(), one(SH, "PersianScribe", "scribe", { KING[1] + 1.6, KING[2] + 3 }, { face = KING })), "shucourt", true, "day", "inside"),
				message("Written down", "What happened to the two men is told only in the words of the text. You watch a scribe write it all down before the king."),
				pause(3)
			),
		},
	},

	s2_haman = {
		place = "shugate",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "women" },
		cast = with(
			one(SH, "Mordecai", "mordecai", { GATE[1] + 3, GATE[2] + 4 }, { face = GATE }),
			one(SH, "Haman", "haman", { GATE[1], GATE[2] - 4 }, { path = { { GATE[1], GATE[2] + 6 } }, pace = 0.5 })
		),
		crowds = { crowd("servants", { GATE[1] - 4, GATE[2] + 6 }, GATE, 14, 2) },
		when = {
			["EST 3:1"] = { look(SH, GATE[1], GATE[2] + 2, 1.8, 8, 2) },
			["EST 3:2"] = { cue("crowd", { id = "servants", act = "bow" }) },
			["EST 3:8"] = { look(SH, KING[1], KING[2] + 3, 1.8, 6, 2) },
		},
		before = {
			["EST 3:8"] = cut(with(king(), one(SH, "Haman", "haman", { KING[1], KING[2] + 4 }, { face = KING })), "shucourt", false, "day", "inside", { cue("crowd", { id = "servants", act = "gone" }) }),
		},
		beats = {
			[4] = steps(message("Pur", "Before Haman, small clay lots are cast, month after month, until the lot falls on Adar."), cue("hear", { sound = "tap" }), pause(3)),
			[7] = steps(
				cut(with(one(SH, "Rider", "rider1", { GATE[1], GATE[2] + 6 }, { path = { { GATE[1], GATE[2] + 40 } }, pace = 3, gone = true }), one(SH, "Rider", "rider2", { GATE[1] + 2, GATE[2] + 5 }, { path = { { GATE[1] + 10, GATE[2] + 40 } }, pace = 3, gone = true })), "shustreet", true, "day", "city", {
					cue("crowd", crowd("readers", { STREET[1] + 6, STREET[2] + 4 }, STREET, 30, 5)),
				}),
				goal("The decree", { "decree" }, { part("Read the decree posted in the street", "do:shuread") }),
				pause(1)
			),
		},
	},

	s3_messages = {
		place = "shuqueen",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "cool",
		around = "hush",
		show = { "shushan_sackcloth" },
		done = { "women", "decree" },
		cast = with(
			one(SH, "MordecaiSack", "mordecai", { GATE[1] + 2, GATE[2] + 1.6 }, { face = { GATE[1] + 2, GATE[2] + 6 } }),
			one(SH, "Hatach", "hatach", { QUEEN[1] - 3, QUEEN[2] + 6 }, { follow = 1 })
		),
		when = {
			["EST 4:1"] = { look(SH, GATE[1] + 2, GATE[2] + 1.6, 1.4, 6, 3) },
			["EST 4:15"] = { look(SH, QUEEN[1], QUEEN[2] + 4, 1.8, 5, 2) },
		},
		before = {
			["EST 4:15"] = steps(cue("people", { add = true, cast = { one(SH, "EstherQueen", "esther", { QUEEN[1], QUEEN[2] + 3.4 }, { face = { QUEEN[1], QUEEN[2] + 8 } }) } })),
		},
		beats = {
			[3] = steps(
				goal("Messages", { "clothes", "copy" }, {
					part("Take up the clothes the queen sends", "do:shuclothes"),
					part("Offer them to Mordecai at the gate", "do:shumordecai"),
					part("Bring them back to the queen's door", "do:shureturn"),
					part("Take the copy of the decree from Mordecai", "do:shucopy"),
					part("Give it to Hatach for the queen", "do:shugive"),
				}),
				pause(1)
			),
			[7] = steps(message("Such a time", "Saved to your journal."), pause(3)),
			[10] = steps(
				goal("Three days", { "fast" }, { part("Fast with the queen's maidens", "do:shufast") }),
				pause(1)
			),
		},
	},

	s4_sceptre = {
		place = "shudoor",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "bright",
		around = "hush",
		done = { "women", "decree", "clothes", "copy", "fast" },
		cast = with(king(), one(SH, "EstherQueen", "esther", { DOOR[1], DOOR[2] + 1 }, { face = KING })),
		when = {
			["EST 5:1"] = { look(SH, DOOR[1], DOOR[2], 1.6, 4, 2) },
			["EST 5:2"] = { look(SH, KING[1], KING[2], 1.8, 5, 2) },
			["EST 5:9"] = { look(SH, GATE[1], GATE[2] + 2, 1.8, 8, 2) },
		},
		before = {
			["EST 5:9"] = cut(with(one(SH, "Mordecai", "mordecai", { GATE[1] + 3, GATE[2] + 4 }, { face = GATE }), one(SH, "Haman", "haman", { GATE[1], GATE[2] - 2 }, { path = { { GATE[1], GATE[2] + 8 } }, pace = 0.6 })), "shugate", true, "evening", "city"),
		},
		beats = {
			[2] = steps(
				go("esther", { { COURT[1], COURT[2] + 4 } }, 0.35),
				message("Uninvited", "From the doorway of the inner court you watch her walk in, alone. Nobody moves. A long pause before the king does."),
				pause(4)
			),
			[4] = steps(
				cut(banquet(), "shuqueen", true, "evening", "inside", { cue("people", { cast = {}, afresh = true }) }),
				goal("The queen's banquet", { "banquet" }, {
					part("Set out the low couches", "do:shucouch"),
					part("Set out the cups", "do:shucups"),
					part("Lay the dishes ready", "do:shudishes"),
				}),
				cue("people", { cast = banquet(), afresh = true }),
				pause(1)
			),
		},
	},

	s5_night = {
		place = "shucourt",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		done = { "women", "decree", "clothes", "copy", "fast", "banquet" },
		cast = with(king(), one(SH, "PersianScribe", "scribe", { KING[1] + 1.6, KING[2] + 3 }, { face = KING })),
		when = {
			["EST 6:1"] = { look(SH, KING[1], KING[2] + 1.5, 1.6, 4, 2) },
			["EST 6:10"] = { cue("light", { light = "day", fade = 3 }) },
			["EST 6:12"] = { look(SH, GATE[1], GATE[2] + 2, 1.8, 8, 2) },
		},
		before = {
			["EST 6:4"] = steps(cue("people", { add = true, cast = { one(SH, "Haman", "haman", { COURT[1], COURT[2] + 6 }, { path = { { KING[1], KING[2] + 4 } }, pace = 0.6 }) } })),
		},
		beats = {
			[4] = steps(
				cut(with(
					one(SH, "horse", "horse", { STREET[1] + 20, STREET[2] }, { path = { { STREET[1] - 16, STREET[2] } }, pace = 0.5 }),
					one(SH, "MordecaiRobed", "mordecai", { STREET[1] + 20, STREET[2] + 1 }, { path = { { STREET[1] - 16, STREET[2] + 1 } }, pace = 0.5 }),
					one(SH, "Haman", "haman", { STREET[1] + 21.6, STREET[2] }, { path = { { STREET[1] - 14.4, STREET[2] } }, pace = 0.5 })
				), "shustreet", true, "day", "city", { cue("crowd", crowd("street", { STREET[1], STREET[2] + 5 }, STREET, 40, 6)) }),
				message("In the street", "Haman leads the king's horse through the street. On it sits Mordecai, in the king's own robe, and Haman calls out the king's words before him."),
				pause(4)
			),
		},
	},

	s6_banquet = {
		place = "shuqueen",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "evening",
		around = "inside",
		done = { "women", "decree", "clothes", "copy", "fast", "banquet" },
		cast = banquet(),
		when = {
			["EST 7:1"] = { look(SH, TABLE[1], TABLE[2], 1.4, 5, 2) },
			["EST 7:6"] = { look(SH, TABLE[1] + 2, TABLE[2], 1.6, 3, 2) },
			["EST 7:7"] = { go("king", { { Shushan.GARDEN[1] - 10, Shushan.GARDEN[2] } }, 1, { gone = true }) },
		},
		beats = {
			[5] = steps(cue("people", { cast = {}, afresh = true }), look(SH, TABLE[1], TABLE[2], 1.2, 5, 3), message("The empty room", "What became of Haman is told only in the words of the text. The banquet room is empty now; the cups are still on the table."), pause(4)),
		},
	},

	s7_purim = {
		place = "shuscribes",
		as = SERVANT,
		wear = "own",
		land = SH,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		done = { "women", "decree", "clothes", "copy", "fast", "banquet" },
		cast = with(king(), one(SH, "EstherQueen", "esther", { KING[1] - 1.6, KING[2] + 3 }, { face = KING }), one(SH, "Mordecai", "mordecai", { KING[1] + 1.6, KING[2] + 3 }, { face = KING })),
		when = {
			["EST 8:1"] = { look(SH, KING[1], KING[2] + 2, 1.8, 6, 2) },
			["EST 8:9"] = { look(SH, SCRIBES[1], SCRIBES[2] + 3, 1.6, 6, 2) },
			["EST 8:15"] = { look(SH, GATE[1], GATE[2] + 4, 1.8, 8, 2) },
			["EST 9:20"] = { show("shushan_feast", 2) },
		},
		before = {
			["EST 8:9"] = cut(with(one(SH, "PersianScribe", "scribe1", { SCRIBES[1] - 3, SCRIBES[2] + 3 }, { face = SCRIBES }), one(SH, "PersianScribe", "scribe2", { SCRIBES[1] + 3, SCRIBES[2] + 3 }, { face = SCRIBES })), "shuscribes", true, "day", "city"),
			["EST 8:15"] = cut(with(one(SH, "MordecaiRobed", "mordecai", { GATE[1], GATE[2] - 2 }, { path = { { GATE[1], GATE[2] + 8 } }, pace = 0.5 })), "shugate", true, "bright", "song", {
				cue("crowd", crowd("glad", { GATE[1], GATE[2] + 12 }, GATE, 60, 8, { act = "shout" })),
			}),
			["EST 9:20"] = cut(with(one(SH, "Mordecai", "mordecai", { STREET[1], STREET[2] - 2 }, { face = STREET })), "shustreet", true, "bright", "song", {
				cue("crowd", crowd("feast", { STREET[1] + 4, STREET[2] + 4 }, STREET, 40, 9, { act = "dance" })),
			}),
		},
		beats = {
			[5] = steps(
				goal("The new letter", { "letters" }, {
					part("Copy the letter in another language", "do:shuletters"),
					part("Pack the sealed letters", "do:shupack"),
					part("Hand them to a rider at the gate", "do:shurider"),
				}),
				pause(1)
			),
			[7] = steps(message("The thirteenth of Adar", "On the day that was meant for their destruction, the Jews stood together and defended themselves against those who attacked them. Saved to your journal."), pause(3)),
			[10] = steps(
				goal("Purim", { "purim" }, {
					part("Take up a basket of food", "do:shugift1"),
					part("Leave it at a neighbour's door", "do:shugift2"),
					part("Give a share to a poor widow", "do:shugift3"),
				}),
				pause(1)
			),
		},
	},
} :: { [string]: any }
