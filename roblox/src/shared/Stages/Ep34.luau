--!strict
-- How episode 34 (1SA 16-17:50) is acted out. The player is David, a named figure,
-- from the sheepfold on, as Joseph was in episode 13; David's words are only the
-- KJV's. The choosing of Jesse's sons is watched as a cutaway while David is with
-- the sheep. The lion (17:34-36) is a short memory: the lamb is pulled away and
-- the screen goes to the KJV words before any blow. The duel's outcome is fixed
-- to 17:49-50: the player swings the sling, and the stone strikes as written.
-- Goliath falls on his face; no blood is shown, and the episode ends at 17:50.
-- God is not drawn.

local Kit = require("../StageKit")
local Bethlehem = require("../Bethlehem")
local Benjamin = require("../Benjamin")
local Elah = require("../Elah")

local says, one, with, flock, goal, part, walkTo, message, all = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message, Kit.all
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local DAVID = "David"
local BE, BN, E = "bethlehem", "benjamin", "elah"
local HOME, GATE = Bethlehem.HOME, Bethlehem.GATE
local FARM = Benjamin.FARM
local ISRAEL, PHILISTINES, SAUL, MEET, LINES = Elah.ISRAEL, Elah.PHILISTINES, Elah.SAUL, Elah.MEET, Elah.LINES
local PASTURE = { 40, 34 } -- the hills beyond the field, where David keeps the sheep

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local SONS = { "Eliab", "Abinadab", "Shammah", "JesseSon4", "JesseSon5", "JesseSon6", "JesseSon7" }
-- Jesse's sons in a line before Samuel, tallest first (1SA 16:6-10).
local function sons(): { any }
	local list = {}
	for i, who in SONS do
		list[i] = one(BE, who, "son" .. i, { HOME[1] + 4 + i * 1.2, HOME[2] + 4 }, { face = { HOME[1] + 6, HOME[2] + 1 } })
	end
	return list
end
local AT_HOME = with(
	one(BE, "SamuelHorn", "samuel", { HOME[1] + 6, HOME[2] + 1 }, { face = { HOME[1] + 8, HOME[2] + 4 } }),
	one(BE, "Jesse", "jesse", { HOME[1] + 3, HOME[2] + 2 }, { face = { HOME[1] + 6, HOME[2] + 1 } }),
	sons()
)
local BROTHERS = with(
	one(E, "Eliab", "eliab", LINES, { face = MEET }),
	one(E, "Abinadab", "abinadab", { LINES[1] + 1.6, LINES[2] + 0.4 }, { face = MEET }),
	one(E, "Shammah", "shammah", { LINES[1] - 1.6, LINES[2] + 0.6 }, { face = MEET })
)
local GIANT = with(
	one(E, "Goliath", "goliath", { MEET[1], MEET[2] - 4 }, { face = ISRAEL }),
	one(E, "ShieldBearer", "bearer", { MEET[1], MEET[2] - 1.4 }, { face = ISRAEL })
)

return {
	s1_anointed = {
		place = "bethfar",
		hold = true,
		land = BE,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = AT_HOME,
		when = {
			["1SA 16:4"] = { look(BE, HOME[1] + 6, HOME[2] + 1, 1.4, 10, 2) },
			["1SA 16:6"] = { look(BE, HOME[1] + 5.2, HOME[2] + 4, 1.6, 5, 2) },
			["1SA 16:8"] = { look(BE, HOME[1] + 6.4, HOME[2] + 4, 1.5, 5, 2) },
			["1SA 16:10"] = { look(BE, HOME[1] + 10, HOME[2] + 4, 1.5, 8, 2) },
			["1SA 16:11"] = { look(BE, HOME[1] + 6, HOME[2] + 1, 1.4, 5, 2) },
			["1SA 16:13"] = { look(BE, HOME[1] + 6, HOME[2] + 2, 1.3, 4, 2) },
		},
		before = {
			["1SA 16:12"] = cut(with(
				AT_HOME,
				one(BE, "David", "david", { HOME[1] + 8, HOME[2] + 2 }, { face = { HOME[1] + 6, HOME[2] + 1 } })
			), "bethfar", false, "day", "city"),
		},
		beats = {
			[4] = steps(message("While you are with the sheep", "In Bethlehem, Samuel has come to Jesse's house. One by one the sons pass before him, the tallest first. You are out on the hills."), pause(2)),
			[7] = steps(
				cut(flock(BE, "sheep", "sheep", PASTURE, 12, 0), "bethfield", true, "day", "flock"),
				message("David", "From now on you are David, the youngest, keeping your father's sheep."),
				goal("The flock", nil, { walkTo("Lead the sheep to fresh grass beyond the field", "bethpasture", BE, { PASTURE[1] + 10, PASTURE[2] + 6 }, 5) }),
				cue("people", { add = true, cast = { one(BE, "JesseSon7", "runner", { 0, 20 }, { path = { { PASTURE[1] + 6, PASTURE[2] + 4 } }, pace = 3, says = says("They're waiting for you. All of them. Nobody will sit down till you come.") }) } }),
				goal("Fetched home", nil, { walkTo("Go home with your brother", "bethhomeagain", BE, { HOME[1] + 8, HOME[2] + 2 }, 4) }),
				pause(1)
			),
		},
	},

	s2_harp = {
		place = "bethhome",
		as = DAVID,
		wear = "own",
		land = BE,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		cast = with(one(BE, "Jesse", "jesse", { HOME[1] + 3, HOME[2] + 2 }, { face = { HOME[1] + 6, HOME[2] + 4 } })),
		when = {
			["1SA 16:14"] = { look(BN, FARM[1], FARM[2], 1.5, 10, 2) },
			["1SA 16:21"] = { look(BN, FARM[1] + 2, FARM[2] - 3, 1.4, 5, 2) },
		},
		before = {
			["1SA 16:14"] = cut(with(
				one(BN, "SaulKing", "saul", { FARM[1] + 2, FARM[2] - 3 }, { face = { FARM[1] + 5, FARM[2] - 5 } }),
				one(BN, "HebMan2", "servant1", { FARM[1] + 5, FARM[2] - 5 }, { face = { FARM[1] + 2, FARM[2] - 3 } }),
				one(BN, "HebMan3", "servant2", { FARM[1] + 6, FARM[2] - 3 }, { face = { FARM[1] + 2, FARM[2] - 3 } })
			), "benfarm", false, "dim", "inside"),
			["1SA 16:19"] = cut(with(
				one(BE, "Jesse", "jesse", { HOME[1] + 3, HOME[2] + 2 }, { face = { HOME[1] + 6, HOME[2] + 4 } }),
				one(BE, "donkeyload", "ass", { HOME[1] + 7, HOME[2] + 6 }, { face = { 30, 0 } })
			), "bethhome", true, "day", "city"),
			["1SA 16:21"] = cut(with(
				one(BN, "SaulKing", "saul", { FARM[1] + 2, FARM[2] - 3 }, { face = { FARM[1] + 5, FARM[2] - 3 } }),
				one(BN, "DavidHarp", "david", { FARM[1] + 5, FARM[2] - 3 }, { face = { FARM[1] + 2, FARM[2] - 3 } })
			), "benfarm", false, "dim", "inside"),
		},
		beats = {
			[4] = steps(
				goal("To Gibeah", nil, { walkTo("Lead the loaded ass out of the gate", "bethgo", BE, { GATE[1] - 6, GATE[2] }, 4) }),
				message("Bread, wine and a kid", "Your father has loaded the ass with what he is sending to the king."),
				pause(1)
			),
			[7] = steps(
				goal("The harp", { "harp" }, { part("Play for Saul", "do:benharp") }),
				cue("light", { light = "day", fade = 6 }),
				message("Lighter", "As you play, the room seems lighter. His hands unclench on his knees."),
				pause(3)
			),
		},
	},

	s3_elah = {
		place = "elahfar",
		hold = true,
		land = E,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "elah_israel", "elah_philistines" },
		crowds = {
			crowd("israel", E, { ISRAEL[1], ISRAEL[2] - 4 }, MEET, 120, 3),
			crowd("philistines", E, { PHILISTINES[1], PHILISTINES[2] + 4 }, MEET, 120, 6),
		},
		cast = GIANT,
		when = {
			["1SA 17:3"] = { look(E, 0, 0, 1, 40, 4) },
			["1SA 17:4"] = { look(E, MEET[1], MEET[2] - 4, 2.6, 8, 3) },
			["1SA 17:8"] = { look(E, MEET[1], MEET[2] - 4, 2.8, 6, 2) },
			["1SA 17:11"] = { look(E, ISRAEL[1], ISRAEL[2] - 4, 1.2, 16, 3) },
		},
		beats = {
			[1] = steps(message("The valley of Elah", "Two ridges facing each other, an army on each, and a valley between with a dry brook bed full of smooth stones."), pause(2)),
			[4] = steps(message("The champion", "Bronze helmet, coat of mail, a spear like a weaver's beam, and a man with a shield walking in front of him. About three metres tall, by the Bible's measure."), pause(3)),
		},
	},

	s4_cheeses = {
		place = "bethhome",
		as = DAVID,
		wear = "own",
		land = BE,
		dark = true,
		rise = true,
		light = "dawn",
		around = "city",
		done = { "harp" },
		cast = with(one(BE, "Jesse", "jesse", { HOME[1] + 3, HOME[2] + 2 }, { face = { HOME[1] + 6, HOME[2] + 4 } })),
		when = {
			["1SA 17:17"] = { look(BE, HOME[1] + 3, HOME[2] + 2, 1.4, 4, 2) },
			["1SA 17:23"] = { look(E, MEET[1], MEET[2] - 4, 2.6, 10, 2) },
			["1SA 17:24"] = { cue("crowd", { id = "israel", path = { { ISRAEL[1], ISRAEL[2] - 4 }, { ISRAEL[1], ISRAEL[2] + 10 } }, pace = 2 }) },
			["1SA 17:28"] = { look(E, LINES[1], LINES[2], 1.5, 4, 2) },
		},
		before = {
			["1SA 17:20"] = steps(cue("crowd", { id = "israel", act = "shout" })),
			["1SA 17:23"] = steps(cue("people", { add = true, cast = GIANT })),
		},
		beats = {
			[3] = steps(
				message("Ten loaves, ten cheeses", "A sack of parched corn, ten loaves, and ten cheeses for the captain. Someone else will keep the sheep."),
				cut(with(BROTHERS, one(E, "Keeper", "keeper", { 26, 50 }, { face = { 20, 46 } })), "elahisrael", true, "day", "camp", {
					show("elah_israel", 0),
					show("elah_philistines", 0),
					cue("crowd", crowd("israel", E, { ISRAEL[1], ISRAEL[2] - 4 }, MEET, 120, 3)),
					cue("crowd", crowd("philistines", E, { PHILISTINES[1], PHILISTINES[2] + 4 }, MEET, 120, 6)),
				}),
				goal("The camp at Elah", { "brothers" }, {
					part("Leave the food with the keeper", "do:elahkeeper"),
					part("Find your brothers in the lines", "do:elahfind"),
				}),
				pause(1)
			),
		},
	},

	s5_before_saul = {
		place = "elahsaul",
		as = DAVID,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		light = "day",
		around = "camp",
		show = { "elah_israel", "elah_philistines" },
		done = { "harp", "brothers" },
		cast = with(one(E, "SaulKing", "saul", { SAUL[1] + 1, SAUL[2] - 2.6 }, { face = { SAUL[1] + 3, SAUL[2] - 4 } })),
		when = {
			["1SA 17:32"] = { look(E, SAUL[1] + 1, SAUL[2] - 2.6, 1.5, 4, 2) },
		},
		before = {
			["1SA 17:37"] = steps(cue("sleep", { seconds = 1 }), cue("light", { light = "day", fade = 0.5 }), { kind = "travel", place = "elahsaul" } :: any, cue("people", { cast = with(one(E, "SaulKing", "saul", { SAUL[1] + 1, SAUL[2] - 2.6 }, { face = { SAUL[1] + 3, SAUL[2] - 4 } })), afresh = true }), cue("wake", { seconds = 1.5 })),
		},
		beats = {
			[3] = steps(
				cut(with(
					flock(BE, "sheep", "sheep", PASTURE, 10, 0),
					{ one(BE, "lion", "lion", { PASTURE[1] + 14, PASTURE[2] + 8 }, { path = { { PASTURE[1] + 26, PASTURE[2] + 14 } }, pace = 1.4 }) }
				), "bethfield", true, "night", "hush"),
				message("A memory", "A night on the hills, years ago. Something has taken a lamb."),
				goal("The lamb", nil, { walkTo("Run after it with your staff", "bethlion", BE, { PASTURE[1] + 22, PASTURE[2] + 12 }, 5) }),
				message("The lamb is safe", "You pull the lamb free. The lion turns."),
				cue("sleep", { seconds = 0.8 }),
				pause(1)
			),
			[6] = steps(
				goal("Saul's armour", { "armour" }, { part("Take off the armour", "do:elaharmour") }),
				cut(with(one(E, "SaulKing", "saul", { SAUL[1] + 1, SAUL[2] - 2.6 }, { face = { 0, 0 } })), "elahbrook", true, "day", "camp"),
				goal("Five smooth stones", { "stones" }, {
					all("Choose five smooth stones from the brook", { "do:elahstone1", "do:elahstone2", "do:elahstone3", "do:elahstone4", "do:elahstone5" }),
				}),
				pause(1)
			),
		},
	},

	s6_duel = {
		place = "elahvalley",
		as = DAVID,
		wear = "own",
		land = E,
		dark = true,
		rise = true,
		light = "bright",
		around = "camp",
		show = { "elah_israel", "elah_philistines" },
		done = { "harp", "brothers", "armour", "stones" },
		cast = GIANT,
		crowds = {
			crowd("israel", E, { ISRAEL[1], ISRAEL[2] - 4 }, MEET, 120, 3),
			crowd("philistines", E, { PHILISTINES[1], PHILISTINES[2] + 4 }, MEET, 120, 6),
		},
		when = {
			["1SA 17:41"] = { go("goliath", { { MEET[1], MEET[2] + 2 } }, 0.8), go("bearer", { { MEET[1], MEET[2] + 4 } }, 0.8) },
			["1SA 17:42"] = { look(E, MEET[1], MEET[2] + 2, 2.8, 5, 2) },
			["1SA 17:45"] = { look(E, MEET[1], MEET[2] + 8, 1.2, 4, 2) },
		},
		before = {
			["1SA 17:49"] = steps(
				cue("hear", { sound = "groan" }),
				cue("fall", { id = "goliath" }),
				cue("shake", { fade = 1, size = 0.4 }),
				look(E, MEET[1], MEET[2] + 2, 0.8, 8, 2)
			),
		},
		beats = {
			[3] = steps(message("The battle is the LORD's", "Saved to your journal."), pause(2)),
			[5] = steps(
				goal("Toward the army", { "sling" }, { part("Run, and swing the sling", "do:elahsling") }),
				pause(0.5)
			),
			[7] = steps(
				cue("crowd", { id = "israel", act = "shout" }),
				cue("crowd", { id = "philistines", path = { { PHILISTINES[1], PHILISTINES[2] + 4 }, { 0, -80 } }, pace = 3 }),
				cue("hear", { sound = "shout" }),
				look(E, 0, 30, 1, 30, 4),
				message("Alone in the valley", "Shouting on the far ridge. You stand in the valley with the sling still in your hand. The rest of the chapter is in your journal."),
				pause(4)
			),
		},
	},
} :: { [string]: any }
