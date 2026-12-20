--!strict
-- How episode 27 (JOS 10:1-15; 14:6-15; 24) is acted out. The player is the young
-- Israelite of Judah, grown. The battle ends as 10:10 tells it; the men only
-- stumble and run, and the hail falls far down the slope. How the sun stood still
-- is not explained. At Shechem the player says only what the people said. Joshua's
-- death, and the burials, are read over the hills.

local Kit = require("../StageKit")
local Gibeon = require("../Gibeon")
local Shechem = require("../Shechem")

local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, cut, bound = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.cut, Kit.bound
local GROWN = "the Israelite of Judah"
local R, G, E, C, H = "jordan", "gibeon", "eshcol", "shechem", "inheritance"

local function people(land: string, id: string, at: { number }, face: { number }, count: number, seed: number): any
	return { id = id, land = land, at = at, face = face, count = count, herds = 0, loose = 1.5, long = 1.5, seed = seed }
end

-- Gibeon ---------------------------------------------------------------------------------
local ROAD = {}
for k = 0, 12 do
	local x = -84 + k * 6
	ROAD[k + 1] = { x, Gibeon.road(x) }
end
local DOWN = {}
for k = 0, 9 do
	local x = 34 + k * 7
	DOWN[k + 1] = { x, Gibeon.road(x) }
end
local OURS = { id = "linewest", land = G, at = { 13, 0 }, face = { 40, 0 }, count = 30, ranks = 3, gap = 9, who = "israel", seed = 3, act = "fight" }
local THEIRS = { id = "lineeast", land = G, at = { 25.5, 0 }, face = { 0, 0 }, count = 33, ranks = 3, gap = 9, who = "amalek", seed = 5, act = "fight" }
local FIELD = { id = "gibline", land = G, ring = Gibeon.FIELD, keep = "in", title = "The field", text = "Stay with the others. Nobody goes after them alone.", label = Kit.ADDED }

-- Shechem --------------------------------------------------------------------------------
local OAK = Shechem.SPEAK
local TRIBES = { people(C, "tribes", { -4, 16 }, OAK, 80, 4), people(C, "tribeswest", { -22, 2 }, OAK, 50, 7), people(C, "tribeseast", { 20, 2 }, OAK, 50, 9) }
local function home(land: string, at: { number }, face: { number }, words: any?): { any }
	return with(
		one(land, "HebWoman1", "wife", { at[1], at[2] }, { face = face, says = words }),
		one(land, "HebBoy", "son", { at[1] + 1.3, at[2] + 0.7 }, { face = face }),
		one(land, "HebGirl", "daughter", { at[1] - 1.2, at[2] + 0.8 }, { face = face })
	)
end
local GATHERED = with(
	one(C, "JoshuaOld", "joshua", OAK, { face = { -3, 8 } }),
	one(C, "CalebAged", "caleb", { -6.4, -5 }, { face = { -1, -8 } }),
	home(C, { -5.4, 6.4 }, OAK, says("I can hear him from here. Can you? A hundred and ten, and I can hear him from here."))
)
local function picture(place: string, around: string, words: string): { any }
	return steps(cut({}, place, false, "dream", around), message("What he is telling", words), pause(2.5))
end
local function answer(group: string, spot: string): any
	return goal("The people answer", { group }, { part("Say it, with all the people", "do:" .. spot) })
end

return {
	s1_gibeon = {
		place = "jorevening",
		as = GROWN,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		light = "evening",
		around = "camp",
		show = { "jordan_water", "jordan_pitched", "jordan_brim" },
		cast = with(
			one(R, "JoshuaAged", "joshua", { -54, 8 }, { face = { -50, 4 } }),
			one(R, "HebMan3", "neighbour", { -58.6, 10.6 }, { face = { -54, 8 }, says = says("Somebody is coming up the road, running. Two of them.") })
		),
		when = {
			["JOS 10:1"] = { look(R, -98, -44, 6, 8, 2.5) },
			["JOS 10:6"] = { look(R, -51, 5.4, 1.4, 8, 2) },
			["JOS 10:7"] = { cue("crowd", people(R, "muster", { -44, 14 }, { -54, 8 }, 70, 4)), look(R, -54, 8, 1.5, 8, 2) },
			["JOS 10:9"] = { look(G, Gibeon.CITY[1], Gibeon.CITY[2], 8, 10, 3) },
		},
		before = {
			["JOS 10:6"] = steps(cue("people", { add = true, cast = {
				one(R, "GibeonMan1", "gibman1", { -36, -2 }, { path = { { -36, -2 }, { -50.6, 5.6 } }, pace = 3 }),
				one(R, "GibeonMan2", "gibman2", { -35, 0 }, { path = { { -35, 0 }, { -50, 7.4 } }, pace = 2.8 }),
			} }), pause(4)),
		},
		beats = {
			[2] = steps(message("While you were growing up", "Much has happened that is not shown here: the trouble over Achan, and the city of Ai (JOS 7-8), and the men of Gibeon, who came in old shoes with mouldy bread and were given peace (JOS 9)."), pause(1)),
			[5] = steps(
				cut(with(
					one(G, "JoshuaAged", "joshua", { -78, 0.4 }, { path = ROAD, pace = 1.6 }),
					one(G, "HebMan1", "mate", { -89, 3.6 }, { follow = 1, says = says("Do not look up. Look at the heels in front of you.") }),
					one(G, "HebMan3", "oldman", { -45, 2.4 }, { face = { -50, 0 } })
				), "gibclimb", true, "night", "wayside", {
					cue("crowd", { id = "muster", act = "gone" }),
					cue("crowd", { id = "column", land = G, path = ROAD, pace = 1.6, count = 70, herds = 0, wide = 4, torches = 14, seed = 6 }),
				}),
				message("All night", "Up, out of the valley, by torchlight. Nobody sings. A whole army, and what you hear is breathing, and stones turning over."),
				goal("Up to Gibeon, all night", { "gibnight" }, {
					part("Fill a water skin at the spring, where the road bends", "do:gibspring"),
					part("Give water to the man who has sat down by the road", "do:gibgive"),
					walkTo("Climb on, to the top of the road", "gibtop", G, { -24, 0 }, 5),
				}),
				cue("light", { light = "dawn", fade = 5 }),
				message("Near morning", "The sky goes grey behind you. In front of you there are more fires than you can count."),
				pause(3)
			),
		},
	},

	s2_bethhoron = {
		place = "gibdawn",
		as = GROWN,
		wear = "own",
		land = G,
		dark = true,
		rise = true,
		light = "dawn",
		around = "hush",
		done = { "gibnight" },
		cast = with(
			one(G, "JoshuaAged", "joshua", { -10, -2 }, { face = { 30, 0 } }),
			one(G, "HebMan1", "mate", { -16, 4 }, { face = { 30, 0 }, says = says("They have not seen us. They are still asleep. They are still asleep!") })
		),
		crowds = { people(G, "host", { -18, -5 }, { 30, 0 }, 60, 4) },
		when = {
			["JOS 10:10"] = { cue("hear", { sound = "shout" }), look(G, 30, 0, 1, 8, 2) },
			["JOS 10:11"] = { cue("light", { light = "storm", fade = 2 }), show("gibeon_hail", 1.5), cue("around", { around = "hail" }), look(G, 82, 0, 2, 4, 2) },
			["JOS 10:12"] = { look(G, 30, 4, 1.5, 8, 2), cue("light", { light = "evening", fade = 4 }) },
			["JOS 10:13"] = { show("gibeon_moon", 3), look(G, 150, 20, 46, 4, 2.5) },
		},
		before = {
			["JOS 10:12"] = steps(hide("gibeon_hail", 3), show("gibeon_fallen", 1), cue("around", { around = "wayside" }), cue("people", { add = true, cast = { one(G, "JoshuaAged", "joshua", { 30, 4 }, { face = { 70, 0 } }) } })),
			["JOS 10:15"] = cut(with(
				one(R, "JoshuaAged", "joshua", { -54, 8 }, { face = { -57, 12 } }),
				one(R, "HebMan1", "mate", { -58.6, 13 }, { face = { -54, 8 }, says = says("How long was that day? Can anybody tell me how long that day was?") })
			), "jorevening", true, "night", "camp", { show("jordan_water", 0), show("jordan_pitched", 0), cue("crowd", { id = "chase", act = "gone" }) }),
		},
		beats = {
			[2] = steps(
				{ kind = "wear", wear = "own", tool = "staff" },
				{
					kind = "choice",
					title = "How hard should the battle be?",
					text = "It ends as the verses tell it, whatever you choose. You can also leave the line and carry water to the men, behind it.",
					label = Kit.ADDED,
					sets = "RaidLevel",
					options = {
						{ text = "Story: nothing can hurt me", label = Kit.ADDED, value = "story" },
						{ text = "Gentle: slower men, lighter blows", label = Kit.ADDED, value = "gentle" },
						{ text = "Steady: watch their timing", label = Kit.ADDED, value = "steady" },
					},
				},
				cut(with(
					one(G, "JoshuaAged", "joshua", { 14, -6 }, { face = { 40, -4 } }),
					one(G, "HebMan2", "weary1", { -8, 7.4 }, { face = { -14, 10 } }),
					one(G, "HebMan4", "weary2", { -6.6, 6.2 }, { face = { -14, 10 } })
				), "gibfield", true, "day", "battle", { cue("crowd", { id = "host", act = "gone" }), cue("crowd", OURS), cue("crowd", THEIRS), bound(FIELD) }),
				{ kind = "raid", part = "line", land = G },
				message("At Gibeon", "They are up, and shouting, and running into each other. Push them back with your staff, and cover yourself with your shield. The water carriers are behind you, if you would rather help there."),
				goal("Before Gibeon", { "gibcarry" }, {
					{ text = "Stay with the line until they break, or carry water to the tired men behind it", events = { "line:held", "do:gibrelief" } },
				}),
				{ kind = "raid", part = "rout", land = G },
				message("They break", "All at once, like a wall going. They throw down whatever is heavy, and they run for the road to Beth-horon."),
				cue("crowd", { id = "lineeast", land = G, path = DOWN, pace = 4, count = 33, herds = 0, wide = 5, who = "amalek", seed = 5 }),
				cue("crowd", { id = "linewest", act = "shout" }),
				pause(6),
				{ kind = "raid" },
				{ kind = "wear", wear = "own", tool = "none" },
				bound(nil)
			),
			[4] = steps(
				message("Ahead, on the slope", "It falls on the road down there, and not on you. You feel it through your feet. Nobody near you says a word."),
				pause(4),
				cue("crowd", { id = "lineeast", act = "gone" })
			),
			[7] = steps(
				cue("crowd", { id = "linewest", act = "gone" }),
				cue("crowd", { id = "chase", land = G, path = DOWN, pace = 2.4, count = 40, herds = 0, wide = 5, seed = 8 }),
				goal("The going down to Beth-horon", nil, {
					walkTo("Follow the road over the edge of the hills, and down", "gibover", G, { 56, Gibeon.road(56) }, 6),
					walkTo("On down, toward the valley of Ajalon", "gibdown", G, { 84, Gibeon.road(84) }, 6),
				}),
				look(G, -60, 0, 24, 4, 2.5),
				message("It has not moved", "You have run until you cannot run. Your shadow is exactly as long as it was when you began."),
				pause(4)
			),
		},
	},

	s3_caleb = {
		place = "jorevening",
		as = GROWN,
		wear = "own",
		land = R,
		dark = true,
		rise = true,
		around = "camp",
		show = { "jordan_water", "jordan_pitched", "jordan_brim" },
		cast = with(
			one(R, "JoshuaOld", "joshua", { -54, 8 }, { face = { -58, 10 } }),
			one(R, "CalebAged", "caleb", { -57.6, 9 }, { face = { -54, 8 } }),
			one(R, "HebMan1", "mate", { -59.6, 13.6 }, { face = { -55, 8 }, says = says("Eighty-five. He carried my tent pole on the way here. I did not ask him to.") })
		),
		crowds = { people(R, "judah", { -64, 14 }, { -55, 8 }, 40, 4) },
		when = {
			["JOS 14:6"] = { look(R, -57.6, 9, 1.5, 8, 2) },
			["JOS 14:13"] = { go("joshua", { { -56.4, 8.6 } }, 1, { face = { -57.6, 9 } }), look(R, -56, 8.6, 1.5, 8, 2) },
		},
		beats = {
			[1] = steps(message("Gilgal, years later", "There is grey in your own beard, or there would be. The men of Judah have come to see Joshua, and you have come with them.", Kit.PERIOD), pause(1)),
			[4] = steps(message("You know that face", "Your father told you about him: how he stood up in front of everyone, when he was young, and said that they could go in. His hair has gone white. Nothing else has changed."), pause(3)),
			[6] = steps(
				cut(with(
					one(E, "CalebAged", "caleb", { 2, 54 }, { path = { { 2, 54 }, { 0, 44 }, { -11, 37 } }, pace = 1.5 }),
					one(E, "HebWoman2", "household1", { 4.6, 57 }, { path = { { 4.6, 57 }, { 2, 46 }, { -8, 38.6 } }, pace = 1.4 }),
					one(E, "HebBoy", "household2", { 6, 57.4 }, { path = { { 6, 57.4 }, { 3, 47 }, { -7, 40 } }, pace = 1.4 })
				), "eshsouth", true, "day", "oasis", { cue("crowd", { id = "judah", act = "gone" }) }),
				goal("The mountain he asked for", nil, {
					walkTo("Walk with Caleb's people to the old oaks", "caleboak", E, { -11, 36 }, 5),
				}),
				message("Hebron", "He stands with one hand on the trunk and looks up at the town on the height. Then he laughs, out loud, like a boy."),
				pause(3)
			),
		},
	},

	s4_shechem = {
		place = "sheroad",
		as = GROWN,
		wear = "own",
		land = C,
		dark = true,
		rise = true,
		around = "camp",
		cast = with(GATHERED, flock(C, "sheep", "sheep", { 42, 22 }, 5)),
		crowds = TRIBES,
		when = {
			["JOS 24:1"] = { look(C, OAK[1], OAK[2], 1.8, 8, 2) },
			["JOS 24:14"] = { look(C, OAK[1], OAK[2], 1.6, 6, 2) },
			["JOS 24:15"] = { cue("around", { around = "hush" }), pause(1) },
			["JOS 24:26"] = { show("shechem_stone", 1.5), cue("hear", { sound = "quake" }), look(C, Shechem.STONE[1], Shechem.STONE[2], 1.6, 8, 2) },
			["JOS 24:28"] = { cue("crowd", { id = "tribeswest", act = "gone" }), cue("crowd", { id = "tribeseast", act = "gone" }) },
		},
		before = {
			["JOS 24:2"] = cut(GATHERED, "sheear", true, "day", "hush"),
			["JOS 24:8"] = cut(GATHERED, "sheear", true, "day", "hush"),
			["JOS 24:16"] = steps(answer("answerone", "sheone"), cue("crowd", { id = "tribes", act = "shout" }), cue("hear", { sound = "shout" })),
			["JOS 24:21"] = steps(answer("answertwo", "shetwo"), cue("crowd", { id = "tribes", act = "shout" }), cue("hear", { sound = "shout" })),
			["JOS 24:24"] = steps(answer("answerthree", "shethree"), cue("crowd", { id = "tribes", act = "shout" }), cue("hear", { sound = "shout" })),
		},
		beats = {
			[1] = steps(
				message("Shechem", "Two mountains, and a green valley between them. Every road into it has been full for three days.", "Historical context"),
				goal("All the tribes", nil, { walkTo("Walk in among the people, toward the great oak", "shewalk", C, { 14, 8 }, 6) })
			),
			[4] = steps(
				picture("moreh", "oasis", "Abraham, in this very valley, when there was nobody else."),
				picture("farshore", "shore", "The sea, and the road that was not there in the morning."),
				picture("highpisgah", "wayside", "A man sent for to say one thing, who could not say it."),
				picture("jerroad", "wayside", "A town with a wall round it.")
			),
			[13] = steps(cue("crowd", { id = "tribes", act = "stand" }), message("You said it", "So did everyone. Your own voice is still in your ears. Your son is looking up at you."), pause(2)),
			[15] = steps(
				goal("A witness", { "witness" }, { part("Walk up to the great stone under the oak", "do:shestone") }),
				pause(2)
			),
		},
	},

	s5_rest = {
		place = "inhroad",
		as = GROWN,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		light = "evening",
		around = "oasis",
		cast = with(
			home(H, { 9, 2.6 }, { 30, 26 }, says("You took your time. The wheat will not throw itself.")),
			flock(H, "sheep", "sheep", { 20, -16 }, 4),
			one(H, "donkey", "donkey", { 15, 3 }, { graze = true })
		),
		when = {
			["JOS 24:29"] = { look(H, -30, -108, 14, 6, 3) },
			["JOS 24:33"] = { look(H, -30, -108, 14, 6, 3) },
			["JOS 24:32"] = { look(C, Shechem.FIELD[1], Shechem.FIELD[2], 0.6, 8, 2) },
		},
		before = {
			["JOS 24:29"] = cut(home(H, { -16, -20 }, { -34, -60 }), "inhhill", true, "sunset", "hush"),
			["JOS 24:32"] = cut({}, "shefield", false, "evening", "hush"),
			["JOS 24:33"] = cut(home(H, { -16, -20 }, { -34, -60 }), "inhhill", true, "evening", "hush"),
		},
		beats = {
			[1] = steps(
				goal("Home", { "athome" }, {
					part("Tie up the young vine, on the first terrace", "do:inhvine"),
					part("Throw up the wheat on the threshing floor", "do:inhfloor"),
					part("Go to the door of your own house", "do:inhdoor"),
				}),
				message("Your own door", "Nobody will blow a trumpet in the morning. Nobody will say that it is time to move."),
				pause(2)
			),
			[3] = steps(pause(5)),
		},
	},
} :: { [string]: any }
