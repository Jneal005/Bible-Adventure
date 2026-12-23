--!strict
-- How episode 64 (COL 4:7-9, PHM, COL 3:12-17, 4:16, and passages from ROM 8,
-- 1CO 13, EPH 2 and GAL 3) is acted out. The player is an added young travelling
-- companion of Tychicus and Onesimus, who carry Paul's letter to Colossae (GUESS:
-- one way to bring the letters into play). The roads of Asia are the Benjamin land
-- and Colossae is the Roman city land (Creative reconstruction). Bandits are seen
-- only far off on the hill road; they never come near, and the only answer is to
-- keep to the low road by daylight. The player never speaks Paul's words: the
-- letters are the text, read out. What Philemon did next is not shown. The four
-- scrolls on the way home are a Gameplay addition. God is not drawn.

local Kit = require("../StageKit")
local Benjamin = require("../Benjamin")
local Colony = require("../Colony")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local COMPANION = "a young travelling companion of Tychicus"
local BN, CO = "benjamin", "colony"
local HIGH = Benjamin.HIGH
local C = Colony.CORNELIUS
local COURT = { C[1], C[2] + 7 }
local GATE = { C[1], C[2] + 12 }

local function crowd(id: string, land: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function travellers(land: string, at: { number }): { any }
	return with(
		one(land, "Tychicus", "tychicus", at, { follow = 1 }),
		one(land, "Onesimus", "onesimus", { at[1] + 1, at[2] + 1 }, { follow = 2 })
	)
end

return {
	s1_road = {
		place = "benroad",
		as = COMPANION,
		wear = "own",
		land = BN,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		cast = travellers(BN, { 8, -6 }),
		beats = {
			[1] = steps(message("The roads of Asia", "Paved Roman roads across Asia, milestones and inns, and at the end of them the Lycus valley: Laodicea, the white terraces of Hierapolis on the hillside opposite, and small Colossae under the mountain. (This land stands in for them.)"), pause(3)),
			[3] = steps(
				goal("On the road", { "road" }, {
					part("Wrap the letter case against the weather", "do:bencase"),
					part("Draw water at a well", "do:benfill"),
					part("Find an inn for the night", "do:beninn"),
				}),
				cue("people", { add = true, cast = {
					one(BN, "Bandit", "bandit1", { HIGH[1] + 4, HIGH[2] + 2 }, { face = { 0, 0 } }),
					one(BN, "Bandit", "bandit2", { HIGH[1] + 6, HIGH[2] + 3.6 }, { face = { 0, 0 } }),
				} }),
				look(BN, HIGH[1] + 5, HIGH[2] + 3, 2, 14, 3),
				message("The hill road", "Men on the hill road, watching it. Nobody fights them. You keep to the low road, and travel only by daylight."),
				goal("The low road", nil, { walkTo("Keep to the low road through the valley", "benlow", BN, { 40, -20 }, 5) }),
				pause(0.5)
			),
			[4] = steps(message("Going back", "Onesimus grows quiet as you get closer. He ran away from Philemon's house, and he is going back."), pause(3)),
		},
	},

	s2_philemon = {
		place = "colcornelius",
		as = COMPANION,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "road" },
		cast = with(
			one(CO, "Philemon", "philemon", { COURT[1] + 2, COURT[2] - 0.6 }, { face = { COURT[1] + 2, COURT[2] + 4 } }),
			one(CO, "Apphia", "apphia", { COURT[1] + 3.4, COURT[2] - 1 }, { face = { COURT[1] + 2, COURT[2] + 4 } }),
			one(CO, "Tychicus", "tychicus", { COURT[1] - 1, COURT[2] + 1 }, { face = { COURT[1] + 2, COURT[2] - 0.6 } }),
			one(CO, "Onesimus", "onesimus", GATE, { face = COURT })
		),
		when = {
			["PHM 1:10"] = { look(CO, GATE[1], GATE[2], 1.5, 4, 3) },
		},
		beats = {
			[1] = steps(message("Colossae", "Philemon's house: a courtyard house, big enough for the church to meet in it."), pause(2)),
			[3] = steps(
				goal("The small letter", { "letter" }, { part("Hand the letter to Philemon", "do:colletter") }),
				message("At the gate", "He reads it in the courtyard. Onesimus waits at the gate."),
				look(CO, COURT[1] + 2, COURT[2] - 0.6, 1.5, 3, 3),
				pause(1)
			),
			[8] = steps(
				go("philemon", { { GATE[1] + 0.6, GATE[2] - 1.4 } }, 0.5),
				look(CO, COURT[1], COURT[2] + 3, 1.6, 6, 4),
				message("Not shown", "The letter does not say what Philemon did next, and the game does not show it. He walks towards the gate."),
				pause(3)
			),
		},
	},

	s3_church = {
		place = "colcornelius",
		as = COMPANION,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "evening",
		around = "city",
		done = { "road", "letter" },
		cast = with(one(CO, "Tychicus", "tychicus", { COURT[1], COURT[2] - 1 }, { face = { COURT[1], COURT[2] + 4 } })),
		crowds = { crowd("church", CO, { COURT[1], COURT[2] + 2 }, { COURT[1], COURT[2] - 1 }, 26, 5) },
		beats = {
			[1] = steps(
				goal("This evening", { "church" }, {
					part("Light the lamps", "do:colchurch1"),
					part("Set out the benches", "do:colchurch2"),
					part("Set the bread and water ready", "do:colchurch3"),
				}),
				pause(0.5)
			),
			[2] = steps(cue("light", { light = "night", fade = 3 }), look(CO, COURT[1], COURT[2] - 1, 1.6, 5, 3), message("Read aloud", "Tychicus reads the letter to the Colossians to everyone. One passage plays here; the whole letter is in the journal."), pause(2)),
			[5] = steps(
				cue("light", { light = "day", fade = 2 }),
				goal("For Laodicea", { "copy" }, { part("Make a careful copy at the scribe's table", "do:colcopy") }),
				pause(0.5)
			),
		},
	},

	s4_scrolls = {
		place = "benroad",
		as = COMPANION,
		wear = "own",
		land = BN,
		dark = true,
		rise = true,
		light = "day",
		around = "wayside",
		done = { "road", "letter", "church", "copy" },
		beats = {
			[1] = steps(message("Scrolls", "On the way home, passages from Paul's letters to other churches open in your journal, each in a place that fits its words. (A Gameplay addition.)"), pause(3)),
			[2] = steps(
				goal("Four places", { "scrolls" }, {
					part("A hilltop at night", "do:benscroll1"),
					part("A family meal", "do:benscroll2"),
					part("A quiet inn", "do:benscroll3"),
					part("A crowded market", "do:benscroll4"),
				}),
				pause(0.5)
			),
		},
	},
} :: { [string]: any }
