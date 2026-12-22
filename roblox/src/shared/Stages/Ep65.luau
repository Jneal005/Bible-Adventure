--!strict
-- How episode 65 (REV 1:9-20, REV 2-3) is acted out. Scene 1 is John's view on
-- Patmos: the player sees only what John says he saw, and the one he saw is never
-- drawn as a figure: there is a light growing from behind John, too bright to
-- look at, and the seven golden candlesticks. Patmos is the hillside above the sea
-- on the Joppa land. Then the player is an added young attendant who carries the
-- book to the seven churches (GUESS: the text says only "send it"), visited in
-- the order the text names them; all seven are drawn on the Roman city land
-- (Creative reconstruction), and in each the letter is read aloud and nothing in
-- it is acted out. The door at the end is a Gameplay addition linked to REV 3:20.
-- God is not drawn.

local Kit = require("../StageKit")
local Colony = require("../Colony")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local ATTENDANT = "a young attendant carrying the book"
local JO, CO = "joppa", "colony"
local STANDS = { -14, -21 }
local JOHN = { -14, -17.6 }

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number): any
	return { id = id, land = CO, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
end
local function church(place: string, title: string, text: string, at: { number }, seed: number): any
	return {
		place = place,
		as = ATTENDANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "landing" },
		cast = with(one(CO, "Elder", "reader", at, { face = { at[1], at[2] + 4 } })),
		crowds = { crowd("church", { at[1], at[2] + 3 }, at, 22, seed) },
		beats = {
			[1] = steps(message(title, text), look(CO, at[1], at[2] + 1, 1.6, 6, 3), pause(2)),
		},
	}
end

local scenes: { [string]: any } = {
	s1_patmos = {
		place = "jophill",
		hold = true,
		land = JO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		cast = with(one(JO, "JohnOld", "john", JOHN, { face = { JOHN[1] + 6, JOHN[2] + 2 } })),
		when = {
			["REV 1:9"] = { look(JO, JOHN[1], JOHN[2], 1.6, 6, 3) },
			["REV 1:12"] = { show("joppa_lampstands", 1.5), look(JO, STANDS[1], STANDS[2], 1.4, 7, 3) },
			["REV 1:16"] = { show("joppa_glory", 2), cue("light", { light = "bright", fade = 2 }) },
			["REV 1:19"] = { look(JO, STANDS[1], STANDS[2], 1.4, 9, 4) },
		},
		before = {
			["REV 1:11"] = steps(cue("hear", { sound = "trumpetmid" })),
			["REV 1:12"] = steps(cue("people", { cast = with(one(JO, "JohnOld", "john", JOHN, { face = STANDS })), afresh = true })),
			["REV 1:17"] = steps(cue("people", { cast = with(one(JO, "JohnOld", "john", JOHN, { lies = 1, face = STANDS })), afresh = true })),
		},
		beats = {
			[1] = steps(message("Patmos", "A small rocky island in the Aegean: a few fishing villages and terraced slopes. (Later tradition names a cave here; the game shows only a hillside.)"), pause(3)),
			[5] = steps(look(JO, JOHN[1], JOHN[2] - 1, 2, 5, 4), message("John's view", "Only what John says he saw: a light growing behind him, too bright to look at, and seven golden candlesticks in a half circle."), pause(3)),
		},
	},

	s2_ephesus = {
		place = "colquay",
		as = ATTENDANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		crowds = { crowd("church", { -30, -1 }, { -30, -6 }, 22, 3) },
		cast = with(one(CO, "Elder", "reader", { -30, -6 }, { face = { -30, -1 } })),
		beats = {
			[1] = steps(message("Ephesus", "A great harbour city: a theatre, marble streets, and the temple of Artemis."), pause(3)),
			[2] = steps(
				message("Landed", "Off the ship, with the book in its case. Find the believers."),
				goal("The believers", { "landing" }, { walkTo("Find the house where the church meets", "colfind", CO, { -30, -2.4 }, 3) }),
				pause(0.5)
			),
		},
	},

	s8_laodicea = {
		place = "coljudas",
		as = ATTENDANT,
		wear = "own",
		land = CO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "landing" },
		cast = with(one(CO, "Elder", "reader", { 4, -4 }, { face = { 4, 0 } })),
		crowds = { crowd("church", { 4, 0 }, { 4, -4 }, 22, 9) },
		beats = {
			[1] = steps(message("Laodicea", "A rich town of bankers and wool traders, with water brought in by an aqueduct from springs far off."), look(CO, 4, -3, 1.6, 6, 3), pause(2)),
			[3] = steps(
				message("A closed door", "After the reading, out in the town: a door, shut. (A Gameplay addition.)"),
				goal("The door", { "door" }, { part("Knock at the closed door", "do:colknock3") }),
				pause(1)
			),
		},
	},
}
scenes.s3_smyrna = church("colgate", "Smyrna", "A port city on a hill, fifty miles north.", { 44, -6 }, 4)
scenes.s4_pergamos = church("colcornelius", "Pergamos", "A city on a steep hill, with temples, a great altar and a library. The text does not say what the seat it names was, and the game does not pick one.", { 34, -15 }, 5)
scenes.s5_thyatira = church("coltanner", "Thyatira", "A trade town of dyers, potters and bronze workers. (Lydia was from here; see ACT 16:14 in the journal.)", { -16, 18 }, 6)
scenes.s5_thyatira.beats[3] = steps(message("Read, not acted", "The letter is read in a house. Nothing in it is acted out."), pause(2))
scenes.s6_sardis = church("colwall", "Sardis", "An old royal city on a high hill above the valley.", { -44, -14 }, 7)
scenes.s7_philadelphia = church("collydia", "Philadelphia", "A small town on the road east, among vineyards.", { 16, 7.6 }, 8)

return scenes :: { [string]: any }
