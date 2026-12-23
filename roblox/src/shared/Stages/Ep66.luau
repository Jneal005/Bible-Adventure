--!strict
-- How episode 66 (REV 4, REV 5, REV 7:9-17) is acted out. John's view: the player
-- sees what he describes and nothing more, and never speaks. The one who sits on
-- the throne is never drawn: there is the throne, a light on it too bright to look
-- at, and the rainbow. The Lamb (REV 5:6) is shown only as a light in the midst of
-- the throne (Simplified for now, marked for J). The four beasts are shown as four
-- figures of light round the throne, without their faces or wings drawn
-- (Simplified for now, marked for J). The elders, the angels and the multitude are
-- drawn in white. Each thing the player finds in the throne room is a Gameplay
-- addition that points to its verse. God is not drawn.

local Kit = require("../StageKit")
local Vision = require("../Vision")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local VIEW = "John's view: you see what John saw"
local VI, JO = "vision", "joppa"
local T = Vision.THRONE

local THRONE_ROOM = { "vision_throne", "vision_seats", "vision_lamps", "vision_sea" }

local function elders(lying: boolean): { any }
	local cast = {}
	for k = 0, 23 do
		local a = math.pi * (0.1 + 0.8 * k / 23)
		local x, z = T[1] - math.cos(a) * 9, T[2] + math.sin(a) * 6
		table.insert(cast, one(VI, "ElderWhite", "elder" .. k, { x, z - 0.2 }, if lying then { lies = 1, face = T } else { face = T }))
	end
	return cast
end
local function beasts(): { any }
	return with(
		one(VI, "angel", "beast1", { T[1] - 3.4, T[2] + 1 }, { face = { T[1], T[2] + 8 } }),
		one(VI, "angel", "beast2", { T[1] + 3.4, T[2] + 1 }, { face = { T[1], T[2] + 8 } }),
		one(VI, "angel", "beast3", { T[1] - 3, T[2] - 2.4 }, { face = { T[1], T[2] + 8 } }),
		one(VI, "angel", "beast4", { T[1] + 3, T[2] - 2.4 }, { face = { T[1], T[2] + 8 } })
	)
end
local function angels(): { any }
	local cast = {}
	for k = 0, 15 do
		local a = math.pi * 2 * k / 16
		table.insert(cast, one(VI, "angel", "angel" .. k, { T[1] + math.cos(a) * 14, T[2] + 6 + math.sin(a) * 8 }, { face = T }))
	end
	return cast
end

return {
	s1_door = {
		place = "jophill",
		hold = true,
		land = JO,
		dark = true,
		rise = true,
		light = "day",
		around = "shore",
		cast = with(one(JO, "JohnOld", "john", { -14, -17.6 }, { face = { -14, -30 } })),
		when = {
			["REV 4:1"] = { cue("hear", { sound = "trumpetmid" }), look(JO, -14, -24, 14, 10, 4) },
		},
		beats = {
			[2] = steps(
				cut({}, "visdoor", false, "bright", "far", { show("vision_door", 1) }),
				look(VI, 0, 0, 16, 6, 3),
				message("A door", "A door standing open in heaven. The view rises up through it."),
				pause(2),
				hide("vision_door", 1),
				cut(with(elders(false), beasts()), "visthrone", false, "bright", "far", {
					show("vision_throne", 1), show("vision_seats", 0.5), show("vision_lamps", 0.5), show("vision_sea", 0.5),
				}),
				look(VI, T[1], T[2], 4, 20, 4)
			),
		},
	},

	s2_throne = {
		place = "visthrone",
		as = VIEW,
		wear = "own",
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = THRONE_ROOM,
		cast = with(elders(false), beasts()),
		when = {
			["REV 4:5"] = { cue("hear", { sound = "thunder" }) },
			["REV 4:10"] = { look(VI, T[1], T[2] + 4, 2, 14, 4) },
		},
		before = {
			["REV 4:10"] = steps(cue("people", { cast = with(elders(true), beasts()), afresh = true })),
			["REV 4:11"] = steps(cue("people", { cast = with(elders(false), beasts()), afresh = true })),
		},
		beats = {
			[2] = steps(
				message("As described", "You may walk anywhere in the throne room. Each thing John describes is here to find."),
				goal("What John saw", { "throne" }, {
					part("The seats round about the throne", "do:visseats"),
					part("The lamps of fire", "do:vislamps"),
					part("The sea of glass", "do:visglass"),
					part("The four beasts", "do:visbeasts"),
				}),
				message("Simplified", "The four beasts are shown here only as figures of light round the throne."),
				pause(1)
			),
		},
	},

	s3_book = {
		place = "visthrone",
		as = VIEW,
		wear = "own",
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = THRONE_ROOM,
		done = { "throne" },
		cast = with(elders(false), beasts()),
		when = {
			["REV 5:1"] = { show("vision_book", 1), look(VI, T[1] + 1.4, T[2], 3, 4, 3) },
			["REV 5:2"] = { cue("hear", { sound = "trumpetmid" }) },
			["REV 5:6"] = { show("vision_lamb", 2), look(VI, T[1], T[2] + 2, 1.6, 6, 4) },
			["REV 5:9"] = { cue("around", { around = "song" }) },
			["REV 5:13"] = { cue("hear", { sound = "shout" }), look(VI, T[1], T[2] + 10, 8, 40, 5) },
		},
		before = {
			["REV 5:2"] = steps(cue("people", { add = true, cast = { one(VI, "angel", "strong", { T[1] + 6, T[2] + 8 }, { face = { T[1], T[2] + 20 } }) } })),
			["REV 5:8"] = steps(cue("people", { cast = with(elders(true), beasts()), afresh = true })),
			["REV 5:11"] = steps(cue("people", { cast = with(elders(false), beasts(), angels()), afresh = true })),
			["REV 5:14"] = steps(cue("people", { cast = with(elders(true), beasts(), angels()), afresh = true })),
		},
		beats = {
			[4] = steps(look(VI, T[1], T[2] + 10, 2, 14, 4), message("Silence", "No one comes forward. John weeps."), pause(4)),
		},
	},

	s4_multitude = {
		place = "viswide",
		as = VIEW,
		wear = "own",
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = THRONE_ROOM,
		done = { "throne" },
		cast = with(elders(false), beasts()),
		crowds = {
			{ id = "multitude", land = VI, at = { 0, 8 }, face = T, count = 160, herds = 0, loose = 1.2, long = 1.4, seed = 7, act = "sing" },
		},
		when = {
			["REV 7:9"] = { show("vision_multitude", 1), look(VI, 0, 8, 6, 30, 5) },
			["REV 7:11"] = { look(VI, T[1], T[2] + 6, 3, 16, 3) },
			["REV 7:13"] = { look(VI, T[1] + 8, T[2] + 4, 1.6, 4, 3) },
		},
		before = {
			["REV 7:11"] = steps(cue("people", { cast = with(elders(true), beasts(), angels()), afresh = true })),
		},
		beats = {
			[2] = steps(message("No man could number", "The view widens: people of every nation, kindred, people and tongue, in white robes with palms in their hands, far beyond counting."), pause(3)),
		},
	},
} :: { [string]: any }
