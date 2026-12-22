--!strict
-- How episode 37 (2SA 11-12, PSA 51) is acted out. The player is an added young
-- servant in David's house. David's sin is never shown: one journal card says what
-- he did (2 Samuel 11). Nathan's story plays as a simple picture while he tells it.
-- The sick child is only heard of, behind a curtain; the player stays with the
-- servants in the court. Psalm 51 is placed here for its KJV title, and that
-- placement is marked. God is not drawn.

local Kit = require("../StageKit")
local Zion = require("../Zion")

local one, with, goal, part, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, cut = Kit.look, Kit.go, Kit.show, Kit.cut
local SERVANT = "a servant in David's house"
local Z = "zion"
local PALACE, GATE = Zion.PALACE, Zion.GATE
local HALL = { PALACE[1], PALACE[2] - 5.4 } -- before the door of the hall
local HUT = { -40, 26 }

local function king(who: string, more: any?): any
	return one(Z, who, "david", { HALL[1] - 1.2, HALL[2] }, more or { face = { HALL[1] + 2, HALL[2] - 1 } })
end
local SERVANTS = with(
	one(Z, "PalaceServant", "servant1", { HALL[1] + 4, HALL[2] - 3 }, { face = HALL }),
	one(Z, "Elder3", "elder", { HALL[1] - 4, HALL[2] - 2 }, { face = HALL })
)

return {
	s1_palace = {
		place = "zionpalace",
		as = SERVANT,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "zion_tent" },
		cast = SERVANTS,
		when = {
			["2SA 11:1"] = { look(Z, PALACE[1], PALACE[2], 3, 14, 3) },
		},
		beats = {
			[1] = steps(message("David's house", "Stone walls, cedar beams from Tyre, a flat roof over the city. Most of the army is away at the war."), pause(2)),
			[3] = steps(
				goal("Palace chores", { "chores" }, {
					part("Draw water at the cistern", "do:zionwater"),
					part("Pour it into the palace jars", "do:zionjar"),
					part("Sweep the court", "do:zionsweep"),
					part("Take a message to the gate", "do:ziongatemsg"),
				}),
				pause(1)
			),
			[4] = steps(message("2 Samuel 11", "David did a great wrong. He took Bathsheba, the wife of Uriah, one of his soldiers, and had Uriah put where he would be killed in battle. Saved to your journal."), pause(4)),
		},
	},

	s2_lamb = {
		place = "ziongate",
		as = SERVANT,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "zion_tent", "zion_parable" },
		done = { "chores" },
		cast = with(
			one(Z, "Nathan", "nathan", { GATE[1] + 3, GATE[2] + 1 }, { face = PALACE }),
			king("DavidCrowned"),
			SERVANTS
		),
		when = {
			["2SA 12:5"] = { look(Z, HALL[1] - 1.2, HALL[2], 1.6, 4, 2) },
			["2SA 12:7"] = { cue("hear", { sound = "sigh" }), look(Z, HALL[1] - 1.2, HALL[2], 1.6, 2.6, 3) },
			["2SA 12:13"] = { look(Z, HALL[1] - 1.2, HALL[2], 1.5, 4, 2) },
		},
		beats = {
			[1] = steps(
				goal("A visitor", { "nathan" }, { part("Show Nathan the prophet in", "do:ziondoor") }),
				go("nathan", { { HALL[1] + 2, HALL[2] - 1 } }, 1),
				pause(1)
			),
			[3] = steps(
				cut(with(
					one(Z, "RichMan", "rich", { HUT[1] - 14, HUT[2] - 4 }, { face = { HUT[1] - 20, HUT[2] - 8 } }),
					{ one(Z, "sheep", "flock1", { HUT[1] - 20, HUT[2] - 8 }), one(Z, "sheepbrown", "flock2", { HUT[1] - 22, HUT[2] - 6 }), one(Z, "sheep", "flock3", { HUT[1] - 19, HUT[2] - 11 }), one(Z, "oxfat", "herd1", { HUT[1] - 25, HUT[2] - 9 }) },
					one(Z, "PoorMan", "poor", { HUT[1] + 1, HUT[2] - 2.4 }, { face = { HUT[1] + 2.6, HUT[2] - 3 } }),
					{ one(Z, "sheepbrown", "ewelamb", { HUT[1] + 2.6, HUT[2] - 3 }) }
				), "zionfar", false, "day", "flock"),
				message("Nathan's story", "A rich man with flocks and herds past counting. A poor man with one little lamb that ate from his cup and slept in his arms."),
				pause(3),
				cut(with(king("DavidCrowned"), one(Z, "Nathan", "nathan", { HALL[1] + 2, HALL[2] - 1 }, { face = HALL }), SERVANTS), "zionpalace", true, "day", "hush")
			),
			[6] = steps(message("Silence", "Nobody in the hall moves."), pause(3)),
		},
	},

	s3_seven_days = {
		place = "zionpalace",
		as = SERVANT,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "dim",
		around = "hush",
		show = { "zion_tent" },
		done = { "chores", "nathan" },
		cast = with(king("DavidMourning", { lies = 1, face = { HALL[1] + 2, HALL[2] } }), SERVANTS),
		when = {
			["2SA 12:16"] = { look(Z, HALL[1] - 1.2, HALL[2], 0.8, 4, 2) },
			["2SA 12:19"] = { look(Z, HALL[1] + 3, HALL[2] - 2.4, 1.4, 4, 2) },
			["2SA 12:20"] = { cue("people", { cast = with(king("DavidCrowned"), SERVANTS), afresh = true }), cue("light", { light = "day", fade = 3 }) },
		},
		beats = {
			[2] = steps(
				message("Behind the curtain", "From the inner rooms, now and then, a small child crying. The king lies on the floor of the hall."),
				goal("Seven days", { "tray" }, { part("Bring the tray each day", "do:ziontray") }),
				pause(1)
			),
			[7] = steps(
				goal("He asks for bread", { "bread" }, { part("Set bread before him", "do:zionbread") }),
				pause(1)
			),
		},
	},

	s4_psalm = {
		place = "zionpalace",
		as = SERVANT,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		show = { "zion_tent" },
		done = { "chores", "nathan", "tray", "bread" },
		cast = with(one(Z, "DavidMourning", "david", { PALACE[1] + 3, PALACE[2] - 4.6 }, { face = PALACE })),
		when = {
			["PSA 51:1"] = { look(Z, PALACE[1] + 3, PALACE[2] - 4.6, 1.2, 6, 3) },
			["PSA 51:10"] = { look(Z, PALACE[1] + 3, PALACE[2] - 4.6, 1.4, 3, 3) },
		},
		beats = {
			[1] = steps(message("Psalm 51", "In the KJV this psalm has a title tying it to the time Nathan came to David. The game places it here for that reason; the placement is added. You hear it from the stairs."), pause(3)),
			[5] = steps(message("A clean heart", "Saved to your journal."), pause(2)),
		},
	},

	s5_jedidiah = {
		place = "zionpalace",
		as = SERVANT,
		wear = "own",
		land = Z,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		show = { "zion_tent" },
		done = { "chores", "nathan", "tray", "bread" },
		cast = with(king("DavidCrowned"), SERVANTS),
		when = {
			["2SA 12:25"] = { look(Z, GATE[1] + 3, GATE[2] + 1, 1.6, 6, 2) },
		},
		beats = {
			[2] = steps(
				goal("A happy cry", { "gifts" }, { part("Carry the gifts to the new mother", "do:ziongifts") }),
				cue("people", { add = true, cast = { one(Z, "NathanOld", "nathan", { GATE[1] + 3, GATE[2] + 1 }, { path = { { HALL[1] + 2, HALL[2] - 1 } }, pace = 1 }) } }),
				message("A name", "Nathan is at the gate again, with a name for the child."),
				pause(3)
			),
		},
	},
} :: { [string]: any }
