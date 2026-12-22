--!strict
-- How episode 67 (REV 19:11-16, REV 20:11-15, REV 21, REV 22) is acted out. John's
-- view, as in episode 66; the player never speaks. The episode sets out no order
-- of end-times events: the passages follow one another as John wrote them, with
-- no timeline. The rider on the white horse is shown only as light above the
-- horse, with the armies of heaven in white behind; no battle is shown, and REV
-- 19:17-21 is left to the journal. The great white throne is text over white
-- light and open books, and nothing of the lake of fire is drawn. The holy city
-- is drawn small, and its measures are given only as the text's numbers. The
-- gates and foundations to find, and the walk by the river, are Gameplay
-- additions that point to their verses. God is not drawn.

local Kit = require("../StageKit")
local Vision = require("../Vision")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local VIEW = "John's view: you see what John saw"
local VI = "vision"
local T = Vision.THRONE
local HORSE = { 10, 4 }
local CITY = { "vision_city", "vision_throne", "vision_trees" }

local function armies(): { any }
	local cast = with(one(VI, "horse", "white", HORSE, { face = { HORSE[1], HORSE[2] + 10 } }))
	for k = 0, 11 do
		local x, z = HORSE[1] - 6 + (k % 4) * 4, HORSE[2] - 4 - (k // 4) * 3
		table.insert(cast, one(VI, "angel", "army" .. k, { x, z }, { face = { x, z + 10 } }))
	end
	return cast
end

return {
	s1_rider = {
		place = "viswide",
		hold = true,
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = { "vision_rider" },
		cast = armies(),
		when = {
			["REV 19:11"] = { look(VI, HORSE[1], HORSE[2], 3, 12, 4) },
		},
		beats = {
			[2] = steps(look(VI, HORSE[1], HORSE[2] - 4, 3, 18, 4), message("No battle", "The rider is shown only as light above the white horse, with the armies of heaven behind him in white linen. No battle is shown; REV 19:17-21 is in the journal."), pause(4)),
		},
	},

	s2_throne = {
		place = "visthrone",
		hold = true,
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = { "vision_throne", "vision_books" },
		when = {
			["REV 20:11"] = { look(VI, T[1], T[2] + 3, 3, 12, 5) },
			["REV 20:12"] = { look(VI, T[1], T[2] + 5, 1.4, 5, 4) },
		},
		beats = {
			[2] = steps(message("Text only", "Shown as words over white light and open books. Nothing of the lake of fire is drawn."), pause(3)),
		},
	},

	s3_new = {
		place = "visgate",
		hold = true,
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		when = {
			["REV 21:2"] = { show("vision_descending", 3), look(VI, 0, -10, 30, 50, 5) },
			["REV 21:3"] = { hide("vision_descending", 3), show("vision_city", 2), show("vision_throne", 2), look(VI, 0, 0, 10, 50, 5) },
		},
		beats = {
			[2] = steps(look(VI, 0, 0, 6, 60, 4), message("No more sea", "Heaven and earth made new, and the sea gone. The holy city coming down, made ready like a bride."), pause(3)),
		},
	},

	s4_city = {
		place = "visgate",
		as = VIEW,
		wear = "own",
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "far",
		show = CITY,
		cast = with(one(VI, "angel", "measurer", { 10, 30 }, { face = { 10, 40 } })),
		when = {
			["REV 21:15"] = { look(VI, 10, 30, 2, 5, 3) },
			["REV 21:18"] = { look(VI, 30, 42, 3, 10, 3) },
		},
		beats = {
			[2] = steps(
				message("As measured", "Walk the city as the text describes it."),
				goal("The gates", { "gates" }, {
					part("The three gates on the east", "do:visgateeast"),
					part("The three on the north", "do:visgatenorth"),
					part("The three on the south", "do:visgatesouth"),
					part("The three on the west", "do:visgatewest"),
				}),
				goal("The foundations", { "found" }, { part("Trace the twelve foundations, first to last", "do:visfound") }),
				pause(0.5)
			),
			[4] = steps(look(VI, 10, 30, 1.8, 4, 3), message("The numbers", "The angel measures with a golden reed. The city's size is given only as the text's own numbers (REV 21:16-17), with nothing converted, because what they mean is understood in different ways."), pause(4)),
		},
	},

	s5_river = {
		place = "visriver",
		as = VIEW,
		wear = "own",
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "stream",
		show = CITY,
		done = { "gates", "found" },
		when = {
			["REV 22:1"] = { look(VI, 0, -8, 2, 12, 4) },
		},
		beats = {
			[2] = steps(
				goal("The river", nil, {
					walkTo("Walk beside the river from the throne, down the middle of the street", "visdown", VI, { 4, 20 }, 4),
				}),
				look(VI, 3.4, 18, 3, 4, 3),
				message("The tree of life", "Both banks are lined with it: the tree of life, bearing its twelve kinds of fruit."),
				pause(2)
			),
		},
	},

	s6_quickly = {
		place = "viswide",
		hold = true,
		land = VI,
		dark = true,
		rise = true,
		light = "bright",
		around = "stream",
		show = CITY,
		when = {
			["REV 22:12"] = { look(VI, 0, 10, 3, 20, 5) },
			["REV 22:21"] = { look(VI, 0, 14, 6, 50, 8) },
		},
		beats = {
			[7] = steps(message("The end of the book", "The last verse of the Bible stays on the screen. From Creation to Revelation: thank you for walking through it."), pause(8)),
		},
	},
} :: { [string]: any }
