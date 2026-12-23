--!strict
-- How episode 46 (Daniel 1-3) is acted out. The player is an added young captive
-- from Judah at the king's school, learning beside Daniel, Hananiah, Mishael and
-- Azariah, and eating pulse with them for ten days. The dream's image stands in
-- the air of the throne room while Daniel speaks, and the stone strikes its feet.
-- The plain of Dura is seen from the wall: the crowd bows like a wave and three
-- stand. The soldiers' deaths (3:22) are text only. In the fire there are four
-- figures; the fourth is only a white shape with no face, as with the captain of
-- the host in episode 27, and the game does not say who he is. God is not drawn.

local Kit = require("../StageKit")
local Babylon = require("../Babylon")

local one, with, goal, part, walkTo, message = Kit.one, Kit.with, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut
local YOUTH = "a young captive from Judah"
local BA = "babylon"
local GATE, THRONE, SCHOOL, DANIEL, IMAGE, FURNACE = Babylon.GATE, Babylon.THRONE, Babylon.SCHOOL, Babylon.DANIEL, Babylon.IMAGE, Babylon.FURNACE
local MOUTH = { FURNACE[1], FURNACE[2] + 4 } -- before the furnace door

local function crowd(id: string, at: { number }, face: { number }, count: number, seed: number, more: any?): any
	local made = { id = id, land = BA, at = at, face = face, count = count, herds = 0, loose = 1.4, long = 1.5, seed = seed }
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function four(at: { number }, face: { number }, coats: boolean?): { any }
	return with(
		one(BA, "Daniel", "daniel", at, { face = face }),
		one(BA, if coats then "HananiahCoat" else "Hananiah", "hananiah", { at[1] + 1.2, at[2] + 0.4 }, { face = face }),
		one(BA, if coats then "MishaelCoat" else "Mishael", "mishael", { at[1] - 1.2, at[2] + 0.4 }, { face = face }),
		one(BA, if coats then "AzariahCoat" else "Azariah", "azariah", { at[1], at[2] + 1.4 }, { face = face })
	)
end
local CLASS = { SCHOOL[1], SCHOOL[2] + 5 }

return {
	s1_school = {
		place = "babgate",
		as = YOUTH,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "bright",
		around = "city",
		cast = with(four({ GATE[1] + 2, GATE[2] + 6 }, { 0, 0 }), one(BA, "Ashpenaz", "ashpenaz", { GATE[1] - 2, GATE[2] + 8 }, { face = { GATE[1] + 2, GATE[2] + 6 } })),
		when = {
			["DAN 1:1"] = { look(BA, GATE[1], GATE[2], 6, 20, 3) },
			["DAN 1:3"] = { look(BA, GATE[1] + 1, GATE[2] + 7, 1.6, 6, 2) },
			["DAN 1:8"] = { look(BA, CLASS[1], CLASS[2], 1.6, 5, 2) },
			["DAN 1:15"] = { look(BA, CLASS[1], CLASS[2], 1.6, 5, 2) },
		},
		before = {
			["DAN 1:8"] = cut(with(four({ CLASS[1] - 2, CLASS[2] + 1 }, CLASS), one(BA, "Melzar", "melzar", { CLASS[1] + 2, CLASS[2] }, { face = { CLASS[1] - 2, CLASS[2] + 1 } })), "babschool", true, "day", "city"),
		},
		beats = {
			[2] = steps(message("Babylon", "Walls of baked brick, a gate glazed blue with beasts in gold, a wide processional way, the great river, palaces and a stepped tower."), pause(3)),
			[4] = steps(
				cut(four({ CLASS[1] - 2, CLASS[2] + 1 }, CLASS), "babschool", true, "day", "city"),
				goal("The king's school", { "school" }, {
					part("Press signs into the clay", "do:babclay"),
					part("Learn the names of the stars", "do:babstars"),
				}),
				pause(1)
			),
			[7] = steps(
				goal("Ten days", { "pulse" }, { part("Eat pulse and drink water with Daniel and his friends", "do:babpulse") }),
				pause(1)
			),
		},
	},

	s2_dream = {
		place = "babschool",
		as = YOUTH,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "day",
		around = "city",
		done = { "school", "pulse" },
		cast = with(one(BA, "Nebuchadnezzar", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } }), one(BA, "WiseMan", "wise1", { THRONE[1] - 1.6, THRONE[2] + 4 }, { face = THRONE }), one(BA, "WiseMan", "wise2", { THRONE[1] + 1.6, THRONE[2] + 4 }, { face = THRONE })),
		when = {
			["DAN 2:1"] = { look(BA, THRONE[1], THRONE[2], 1.8, 8, 2) },
			["DAN 2:31"] = { show("babylon_vision", 2), look(BA, THRONE[1], THRONE[2] - 6, 5, 10, 3) },
			["DAN 2:34"] = { show("babylon_stone", 0.5), cue("shake", { fade = 1, size = 0.4 }), hide("babylon_vision", 1.5) },
			["DAN 2:46"] = { cue("bow", { id = "king", times = 1 }) },
		},
		before = {
			["DAN 2:14"] = cut(with(four({ DANIEL[1] + 4, DANIEL[2] + 2 }, { DANIEL[1] + 8, DANIEL[2] + 2 }), one(BA, "Arioch", "arioch", { DANIEL[1] + 8, DANIEL[2] + 2 }, { face = DANIEL })), "babdaniel", true, "day", "city"),
			["DAN 2:19"] = steps(cue("light", { light = "night", fade = 3 })),
			["DAN 2:24"] = cut(with(
				one(BA, "Nebuchadnezzar", "king", { THRONE[1], THRONE[2] - 1 }, { face = { THRONE[1], THRONE[2] + 4 } }),
				one(BA, "Daniel", "daniel", { THRONE[1], THRONE[2] + 4 }, { face = THRONE }),
				one(BA, "Arioch", "arioch", { THRONE[1] + 2, THRONE[2] + 5 }, { face = THRONE })
			), "babthrone", true, "day", "inside"),
		},
		beats = {
			[4] = steps(
				cue("people", { add = true, cast = { one(BA, "Arioch", "arioch", { SCHOOL[1] + 10, SCHOOL[2] + 8 }, { path = { { SCHOOL[1] + 4, SCHOOL[2] + 6 } }, pace = 1.6 }) } }),
				goal("Soldiers", { "hide" }, { part("Hide the students' tablets", "do:babtablets") }),
				goal("Find Daniel", nil, { walkTo("Run to Daniel's house", "babrun", BA, { DANIEL[1] + 6, DANIEL[2] + 2 }, 4) }),
				pause(1)
			),
			[7] = steps(
				cut(four({ DANIEL[1] + 3.6, DANIEL[2] + 4.4 }, DANIEL), "babdaniel", true, "evening", "hush"),
				goal("That night", { "pray" }, { part("Pray with Daniel and his friends", "do:babpray") }),
				pause(1)
			),
			[15] = steps(message("A kingdom that stands for ever", "Saved to your journal."), pause(2)),
		},
	},

	s3_image = {
		place = "babwall",
		as = YOUTH,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "bright",
		around = "song",
		show = { "babylon_image" },
		done = { "school", "pulse", "hide", "pray" },
		cast = with(four({ IMAGE[1] - 10, IMAGE[2] + 10 }, IMAGE, true)),
		crowds = { crowd("officials", { IMAGE[1] - 6, IMAGE[2] + 12 }, IMAGE, 160, 4) },
		when = {
			["DAN 3:1"] = { look(BA, IMAGE[1], IMAGE[2], 12, 30, 3) },
			["DAN 3:13"] = { look(BA, IMAGE[1] - 10, IMAGE[2] + 10, 1.6, 10, 2) },
		},
		before = {
			["DAN 3:13"] = steps(cue("people", { add = true, cast = { one(BA, "Nebuchadnezzar", "king", { IMAGE[1] - 4, IMAGE[2] + 6 }, { face = { IMAGE[1] - 10, IMAGE[2] + 10 } }) } })),
		},
		beats = {
			[2] = steps(message("From the wall", "Far out on the plain, a tall golden image catching the sun, and a sea of officials before it. You are not one of them; you watch from the wall."), pause(3)),
			[4] = steps(
				cue("hear", { sound = "trumpetmid" }),
				cue("crowd", { id = "officials", act = "bow" }),
				message("Like a wave", "The music sounds and the whole crowd goes down like a wave. Three tiny figures are still standing."),
				pause(3)
			),
			[8] = steps(message("But if not", "Saved to your journal."), pause(2)),
		},
	},

	s4_furnace = {
		place = "babplain",
		as = YOUTH,
		wear = "own",
		land = BA,
		dark = true,
		rise = true,
		light = "bright",
		around = "battle",
		show = { "babylon_image", "babylon_fire" },
		done = { "school", "pulse", "hide", "pray" },
		cast = with(one(BA, "Nebuchadnezzar", "king", { MOUTH[1] + 6, MOUTH[2] + 4 }, { face = MOUTH })),
		crowds = { crowd("officials", { MOUTH[1] + 10, MOUTH[2] + 10 }, FURNACE, 100, 5) },
		when = {
			["DAN 3:19"] = { look(BA, FURNACE[1], FURNACE[2], 3, 12, 2) },
			["DAN 3:24"] = { look(BA, MOUTH[1] + 6, MOUTH[2] + 4, 1.6, 4, 2) },
			["DAN 3:27"] = { look(BA, MOUTH[1], MOUTH[2] + 1.6, 1.5, 4, 3) },
		},
		before = {
			["DAN 3:26"] = steps(cue("people", { cast = with(
				one(BA, "Nebuchadnezzar", "king", { MOUTH[1] + 3, MOUTH[2] + 3 }, { face = MOUTH }),
				one(BA, "HananiahCoat", "hananiah", { FURNACE[1] - 0.8, FURNACE[2] + 2.4 }, { path = { { MOUTH[1] - 1, MOUTH[2] + 1 } }, pace = 0.6 }),
				one(BA, "MishaelCoat", "mishael", { FURNACE[1], FURNACE[2] + 2.4 }, { path = { { MOUTH[1], MOUTH[2] + 1.4 } }, pace = 0.6 }),
				one(BA, "AzariahCoat", "azariah", { FURNACE[1] + 0.8, FURNACE[2] + 2.4 }, { path = { { MOUTH[1] + 1, MOUTH[2] + 1 } }, pace = 0.6 })
			), afresh = true })),
		},
		beats = {
			[3] = steps(message("The furnace", "A great brick kiln, a mouth at the top and a door in the side, roaring. What happens to the soldiers is told only in the words of the text."), pause(3)),
			[5] = steps(
				goal("Get close", nil, { walkTo("Push through the crowd at the edge of the plain", "babclose", BA, { MOUTH[1] + 4, MOUTH[2] + 6 }, 4) }),
				cue("people", { add = true, cast = {
					one(BA, "HananiahCoat", "hananiah", { FURNACE[1] - 1, FURNACE[2] + 2.2 }, { path = { { FURNACE[1] - 1, FURNACE[2] + 2.2 }, { FURNACE[1] + 1, FURNACE[2] + 2.2 }, { FURNACE[1] - 1, FURNACE[2] + 2.2 } }, pace = 0.3, loop = true }),
					one(BA, "MishaelCoat", "mishael", { FURNACE[1], FURNACE[2] + 2.2 }, { path = { { FURNACE[1], FURNACE[2] + 2.2 }, { FURNACE[1] + 1.4, FURNACE[2] + 2.2 }, { FURNACE[1], FURNACE[2] + 2.2 } }, pace = 0.3, loop = true }),
					one(BA, "AzariahCoat", "azariah", { FURNACE[1] + 1, FURNACE[2] + 2.2 }, { path = { { FURNACE[1] + 1, FURNACE[2] + 2.2 }, { FURNACE[1] - 1.4, FURNACE[2] + 2.2 }, { FURNACE[1] + 1, FURNACE[2] + 2.2 } }, pace = 0.3, loop = true }),
					one(BA, "Fourth", "fourth", { FURNACE[1] + 0.4, FURNACE[2] + 1.8 }, { path = { { FURNACE[1] + 0.4, FURNACE[2] + 1.8 }, { FURNACE[1] - 0.6, FURNACE[2] + 1.8 }, { FURNACE[1] + 0.4, FURNACE[2] + 1.8 } }, pace = 0.3, loop = true }),
				} }),
				look(BA, FURNACE[1], FURNACE[2] + 2, 1.4, 5, 3),
				message("Four", "Inside the flames: four figures, walking."),
				pause(3)
			),
			[8] = steps(message("Not even the smell", "Their hair, their coats, their skin: untouched. Not even the smell of fire on them."), pause(3)),
		},
	},
} :: { [string]: any }
