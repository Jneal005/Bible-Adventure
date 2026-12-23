--!strict
-- How episode 58 (ACT 1:6-14, ACT 2) is acted out. The player is an added young
-- pilgrim from Crete (GUESS), one of the "devout men, out of every nation" (ACT
-- 2:5). The ascension is a story picture, because the text puts only the apostles
-- there; a cloud takes him from sight and two men in white stand by them. The
-- Spirit is never drawn as a figure: only the sound of a rushing wind, and small
-- flames over each head, as the text says. Peter's words are the text alone. The
-- days after are lived as the player: bread in a house, food to a widow, a cloak
-- sold and the money shared, prayer at the temple. God is not drawn.

local Kit = require("../StageKit")
local Solomon = require("../Solomon")
local Bethany = require("../Bethany")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local PILGRIM = "a young pilgrim from Crete"
local SO, BT = "solomon", "bethany"
local RIDGE = Bethany.RIDGE
local UPPER = { 0, 40 }
local DOOR = { 0, 44 } -- the street before the house

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = SO, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function apostles(land: string, at: { number }, face: { number }): { any }
	local cast = {}
	local names = { "Simon", "JohnApostle", "James", "Andrew", "Thomas", "Nathanael", "Disciple", "Disciple", "Disciple", "Disciple", "Disciple" }
	for i, name in names do
		local side = if i % 2 == 0 then 1 else -1
		local k = (i - 1) // 2
		table.insert(cast, one(land, name, "a" .. i, { at[1] + side * (0.8 + k * 0.8), at[2] + k * 0.5 }, { face = face }))
	end
	return cast
end
local function street(): { any }
	return with(
		one(SO, "PilgrimEast", "east", { DOOR[1] + 5, DOOR[2] + 3 }, { face = UPPER }),
		one(SO, "PilgrimAfric", "afric", { DOOR[1] - 4, DOOR[2] + 3.6 }, { face = UPPER }),
		one(SO, "Pilgrim", "mocker", { DOOR[1] + 7, DOOR[2] + 5 }, { face = UPPER })
	)
end

return {
	s1_ascension = {
		place = "betridge",
		hold = true,
		land = BT,
		dark = true,
		rise = true,
		light = "day",
		around = "far",
		cast = with(
			one(BT, "Jesus", "jesus", RIDGE, { face = { RIDGE[1] + 6, RIDGE[2] } }),
			apostles(BT, { RIDGE[1] + 3, RIDGE[2] }, RIDGE)
		),
		when = {
			["ACT 1:6"] = { look(BT, RIDGE[1] + 1.4, RIDGE[2], 1.6, 8, 3) },
			["ACT 1:9"] = { show("bethany_cloud", 3), cue("light", { light = "bright", fade = 3 }), look(BT, RIDGE[1], RIDGE[2], 6, 12, 4) },
			["ACT 1:11"] = { look(BT, RIDGE[1] + 2, RIDGE[2], 1.6, 7, 3), cue("light", { light = "day", fade = 3 }) },
			["ACT 1:12"] = { look(BT, RIDGE[1] + 16, RIDGE[2], 4, 30, 4) },
		},
		before = {
			["ACT 1:10"] = steps(cue("people", { cast = with(
				apostles(BT, { RIDGE[1] + 3, RIDGE[2] }, { RIDGE[1], RIDGE[2] }),
				one(BT, "angel", "white1", { RIDGE[1] + 1, RIDGE[2] - 2.4 }, { face = { RIDGE[1] + 3, RIDGE[2] } }),
				one(BT, "angel", "white2", { RIDGE[1] + 1, RIDGE[2] + 2.4 }, { face = { RIDGE[1] + 3, RIDGE[2] } })
			), afresh = true })),
			["ACT 1:12"] = steps(hide("bethany_cloud", 2), cue("people", { cast = apostles(BT, { RIDGE[1] + 3, RIDGE[2] }, { 40, 4 }), afresh = true })),
		},
		beats = {
			[1] = steps(message("The Mount of Olives", "Above Jerusalem: east, the desert falling away to the Jordan; west, across the Kidron valley, the temple."), pause(3)),
			[2] = steps(message("A story picture", "Only the apostles were there, so this is shown as a picture: they stand with Jesus on the hill."), pause(2)),
		},
	},

	s2_wind = {
		place = "solgate",
		as = PILGRIM,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "dawn",
		around = "city",
		crowds = { crowd("feast", { 44, 20 }, { 30, 24 }, 70, 3) },
		when = {
			["ACT 2:1"] = { cue("light", { light = "day", fade = 4 }), look(SO, UPPER[1], UPPER[2], 3, 14, 3) },
			["ACT 2:2"] = { cue("around", { around = "gale" }) },
			["ACT 2:3"] = { show("solomon_tongues", 1), show("solomon_upper", 0.2), look(SO, UPPER[1], UPPER[2], 2.6, 4, 4) },
			["ACT 2:6"] = { look(SO, DOOR[1], DOOR[2] + 6, 2, 12, 2) },
		},
		before = {
			["ACT 2:1"] = steps(cut(apostles(SO, { UPPER[1], UPPER[2] - 1 }, { UPPER[1], UPPER[2] - 1 }), "solupper", false, "day", "inside")),
			["ACT 2:5"] = cut(with(street(), apostles(SO, { DOOR[1], DOOR[2] - 1 }, { DOOR[1], DOOR[2] + 6 })), "solmaster", true, "day", "city", {
				hide("solomon_tongues", 0.4),
				hide("solomon_upper", 0.2),
				cue("crowd", { id = "feast", act = "gone" }),
				cue("crowd", crowd("gathered", { DOOR[1], DOOR[2] + 9 }, DOOR, 90, 4)),
			}),
			["ACT 2:13"] = steps(look(SO, DOOR[1] + 7, DOOR[2] + 5, 1.6, 4, 2)),
		},
		beats = {
			[1] = steps(message("The feast of weeks", "Pentecost, fifty days after Passover, and the wheat harvest just in. Pilgrims from all over the Roman and Parthian world crowd the streets, speaking more tongues than you can count."), pause(3)),
			[2] = steps(
				goal("A stranger in the city", { "lodging" }, {
					part("Find somewhere to lodge", "do:solinn"),
					part("Buy bread", "do:solbread2"),
				}),
				goal("Up to the temple", nil, { walkTo("Walk up toward the temple", "soltemple", SO, { 40, -10 }, 5) }),
				pause(0.5)
			),
			[4] = steps(message("A sound", "A sound like a rushing mighty wind fills the street, though not a leaf moves. People turn and run toward one house, and you run with them."), pause(2)),
			[6] = steps(
				goal("To the front", nil, { walkTo("Push through to the front of the crowd", "solfront", SO, { DOOR[1] + 2, DOOR[2] + 4 }, 3) }),
				message("Your own tongue", "These men are Galileans, and yet you hear them in the speech of Crete, the speech of your own home. Each pilgrim round you hears his own."),
				pause(2)
			),
		},
	},

	s3_sermon = {
		place = "solmaster",
		as = PILGRIM,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "lodging" },
		cast = with(street(), apostles(SO, { DOOR[1], DOOR[2] - 1 }, { DOOR[1], DOOR[2] + 6 })),
		crowds = { crowd("gathered", { DOOR[1], DOOR[2] + 9 }, DOOR, 90, 4) },
		when = {
			["ACT 2:14"] = { look(SO, DOOR[1] - 0.8, DOOR[2] - 1, 1.6, 6, 3) },
			["ACT 2:37"] = { look(SO, DOOR[1], DOOR[2] + 9, 1.6, 10, 2) },
			["ACT 2:41"] = { look(SO, -14, 22, 2, 20, 3) },
		},
		beats = {
			[2] = steps(message("Spoken by the prophet Joel", "Peter is quoting the prophet Joel (Joel 2:28-32). In the journal those words are marked as Joel's."), pause(3)),
			[7] = steps(
				cue("crowd", { id = "gathered", act = "gone" }),
				cue("crowd", crowd("lines", { -6, 24 }, { -14, 22 }, 80, 5, { path = { { 10, 30 }, { -14, 22 } }, pace = 0.4 })),
				goal("Down to the water", nil, { walkTo("Join the long lines going down to the pools", "solpools", SO, { -10, 22 }, 5) }),
				pause(0.5)
			),
		},
	},

	s4_together = {
		place = "solmaster",
		as = PILGRIM,
		wear = "own",
		land = SO,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "lodging" },
		cast = with(
			one(SO, "Simon", "simon", { 2, 47.6 }, { face = { 2, 44 } }),
			one(SO, "Widow", "widow", { -24, 30 }, { face = { -24, 26 } }),
			one(SO, "Householder", "host", { 18, 41.6 }, { face = { 18, 38 } })
		),
		crowds = { crowd("believers", { 10, 34 }, { 18, 40 }, 30, 6) },
		beats = {
			[2] = steps(
				message("A few days", "You stay on in the city with the new believers."),
				goal("All things common", { "common" }, {
					part("Break bread in a house", "do:solbreak"),
					part("Take up a basket of food", "do:solfood"),
					part("Carry it to a widow", "do:solwidow"),
					part("Sell your good cloak", "do:solsell"),
					part("Lay the money with the rest", "do:solshare"),
					part("Pray in the temple court when the time of prayer comes", "do:solhour"),
				}),
				pause(1)
			),
			[3] = steps(cue("light", { light = "sunset", fade = 4 }), look(SO, 58, 14, 3, 20, 4), message("Home", "A ship is leaving Joppa for Crete. You pack your bag, and the news goes with you."), pause(3)),
		},
	},
} :: { [string]: any }
