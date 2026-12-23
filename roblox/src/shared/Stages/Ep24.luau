--!strict
-- How episode 24 (NUM 22-24) is acted out. The player is one of Balaam's two
-- servants (22:22): looks after the animals, walks behind on the road, and sets
-- stones on the altars. Nobody but the ass sees the angel of the LORD before
-- 22:31; the player sees only a glint in the air. She speaks with her own mouth,
-- and nobody laughs. The offerings are smoke, and no animal is hurt on the screen.

local Kit = require("../StageKit")
local Highplaces = require("../Highplaces")
local Moabroad = require("../Moabroad")

local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps = Kit.cue, Kit.pause, Kit.steps
local look, go, show, hide, hold, cut, change = Kit.look, Kit.go, Kit.show, Kit.hide, Kit.hold, Kit.cut, Kit.change
local SERVANT = "the servant of Balaam"
local P, R, H = "pethor", "moabroad", "highplaces"

-- Pethor ---------------------------------------------------------------------------------
local function guests(second: boolean): { any }
	return with(
		one(P, if second then "MoabPrince2" else "MoabPrince1", "prince1", { -1.6, 21 }, { face = { 0, 0 } }),
		one(P, if second then "MoabPrince1" else "MidianElder", "prince2", { 0.4, 22 }, { face = { 0, 0 } }),
		one(P, if second then "MoabPrince1" else "MoabPrince2", "prince3", { 2.4, 21.4 }, { face = { 0, 0 } }),
		one(P, "donkey", "guestass1", { 23.8, 16.6 }, { face = { 24, 15 } }),
		one(P, "donkey", "guestass2", { 25.6, 17 }, { face = { 25.6, 15 } }),
		one(P, "donkeyload", "guestass3", { 27.6, 16.8 }, { face = { 27, 15 } }),
		if second then { one(P, "camelkneelload", "guestcamel", { 12, 25 }, { face = { 4, 22 } }), one(P, "MoabPrince2", "prince4", { 4, 22.6 }, { face = { 0, 0 } }) } else {}
	)
end
local function house(at: { number }): { any }
	return with(
		one(P, "Balaam", "balaam", at, { face = { 0, 20 } }),
		one(P, "asssaddle", "ass", { 29, 3 }, { face = { 24, 8 } }),
		one(P, "BalaamMan", "mate", { 20, 13 }, { face = { 2, 20 }, says = says("Look at their rings. Somebody wants something badly.", "You take the animals. I will see to the bread.") })
	)
end
local IN = {}
for i = 1, 3 do
	IN[i] = go("prince" .. i, { { (i - 2) * 1.2, 15.6 }, { (i - 2) * 1.8, 3 + (i % 2) * 0.8 } }, 1.5, { face = { 0, -6 }, wait = i * 0.4 })
end
local OUT = cue("go", { id = "prince", group = true, path = { { 0, 12 }, { 2, 20 }, { 24, 21 }, { 60, 20 } }, pace = 1.8, apart = 0.7, gone = true })

-- The road -------------------------------------------------------------------------------
local S1, S2, S3 = Moabroad.STOPS[1][1], Moabroad.STOPS[2][1], Moabroad.STOPS[3][1]
local function party(x: number, ridden: string?): { any }
	return with(
		one(R, ridden or "assridden", "ass", { x, 0 }, { face = { 80, 0 } }),
		one(R, "MoabPrince2", "prince1", { x + 22, -0.6 }, { face = { 80, 0 } }),
		one(R, "MoabPrince1", "prince2", { x + 24, 0.8 }, { face = { 80, 0 } }),
		one(R, "BalaamMan", "mate", { x - 4.4, 1.2 }, { face = { 80, 0 }, says = says("Keep the pack asses close. I do not like this road.") })
	)
end
local function packs(x: number, follow: boolean?): { any }
	return with(
		one(R, "donkeyload", "pack1", { x, 1.6 }, { face = { 80, 0 }, follow = if follow then 1 else nil, file = follow }),
		one(R, "donkeyload", "pack2", { x - 2.6, -1.4 }, { face = { 80, 0 }, follow = if follow then 2 else nil, file = follow })
	)
end

-- The high places --------------------------------------------------------------------------
local function top(i: number, dx: number, dz: number): { number }
	return { Highplaces.TOPS[i][1] + dx, Highplaces.TOPS[i][2] + dz }
end
local function onTop(i: number, more: any?): { any }
	local north = top(i, 0, -40)
	return with(
		one(H, "Balaam", "balaam", top(i, 0, -2), { face = north }),
		one(H, "Balak", "balak", top(i, -2.2, 0.6), { face = north }),
		one(H, "MoabPrince1", "prince1", top(i, -3.8, 1.4), { face = north }),
		one(H, "MoabPrince2", "prince2", top(i, -3, 2.4), { face = north }),
		one(H, "BalaamMan", "mate", top(i, if i == 3 then -5 else 5.2, -1), { face = north, says = says("I have never seen so many tents. Have you?") }),
		more or {}
	)
end
local ISRAEL = { land = H, at = { Highplaces.CAMP[1] - 2, Highplaces.CAMP[2] }, by = "cloud" }
local function seven(i: number, hill: string): any
	local parts = {}
	for n, words in { "Set a stone on the first unfinished altar", "And on the second", "And on the third" } do
		parts[n] = part(words, "do:highalt" .. hill .. n)
	end
	return goal("Seven altars", { "high" .. hill }, parts)
end
local function smoke(i: number, hill: string): { any }
	return { show("highplaces_smoke" .. hill, 2), look(H, Highplaces.TOPS[i][1], Highplaces.TOPS[i][2] + 6, 2, 10, 2) }
end
local function camp(high: number?): any
	return look(H, Highplaces.CAMP[1], Highplaces.CAMP[2], high or 2, 10, 4)
end

return {
	s1_balak = {
		place = "moabwall",
		as = SERVANT,
		land = H,
		dark = true,
		rise = true,
		hold = true,
		plain = true,
		around = "wayside",
		cast = with(
			one(H, "Balak", "balak", { -31.4, 0.6 }, { face = { -10, -60 } }),
			one(H, "MoabPrince1", "prince1", { -33.2, 0.8 }, { face = { -10, -60 } }),
			one(H, "MidianElder", "elder1", { -26.4, 0.6 }, { face = { -10, -60 } }),
			one(H, "MoabPrince2", "prince2", { -24.6, 0.9 }, { face = { -10, -60 } })
		),
		pillar = ISRAEL,
		see = { -10, -60 },
		when = {
			["NUM 22:2"] = { look(H, -31.4, 0.6, 1.5, 8, 2) },
			["NUM 22:3"] = { camp(1) },
			["NUM 22:4"] = { look(H, -26.4, 0.6, 1.5, 8, 2) },
			["NUM 22:8"] = { look(P, 0, -4, 1.5, 10, 2) },
			["NUM 22:14"] = { OUT },
			["NUM 22:21"] = { look(P, 25, 6, 1.4, 10, 2) },
		},
		before = {
			["NUM 22:7"] = cut(with(guests(false), house({ 0, -5.4 })), "pethyard", true, nil, "hush", {
				cue("pillar", {}),
				show("pethor_beds"),
			}),
			["NUM 22:9"] = cut(with(house({ 0, -6 })), "pethnight", true, "night", "hush"),
			["NUM 22:13"] = cut(with(guests(false), house({ 0, -5.4 })), "pethmorning", true, "dawn", "hush"),
			["NUM 22:15"] = cut(with(guests(true), house({ 0, -5.4 })), "pethmorning", true, "cool", "hush", {
				cue("crowd", { id = "guests", land = P, at = { 12, 24 }, face = { 0, 10 }, count = 14, herds = 0, seed = 3 }),
			}),
			["NUM 22:20"] = cut(with(house({ 0, -6 })), "pethnight", true, "night", "hush", { cue("crowd", { id = "guests", act = "gone" }) }),
			["NUM 22:21"] = cut(with(
				one(P, "Balaam", "balaam", { 23.4, 8.6 }, { face = { 25, 6 } }),
				one(P, "asssaddle", "ass", { 25, 6.6 }, { face = { 20, 14 } }),
				one(P, "BalaamMan", "mate", { 20, 12 }, { face = { 24, 7 } }),
				one(P, "MoabPrince2", "prince1", { 6, 20 }, { face = { 20, 14 } }),
				one(P, "MoabPrince1", "prince2", { 8, 21 }, { face = { 20, 14 } }),
				one(P, "donkeyload", "pack1", { 25.4, 9.4 }, { face = { 20, 14 } }),
				one(P, "donkeyload", "pack2", { 28, 9.6 }, { face = { 20, 14 } })
			), "pethmorning", true, "dawn", "hush"),
		},
		beats = {
			[2] = steps(
				message("The wall of a town in Moab", "Tents, as far as the river, in straight rows. Nobody on the wall has said anything for a long time."),
				pause(5)
			),
			[4] = steps(
				message("Pethor, by the river", "A long way off, in another country, there is a house that kings send to. You are one of Balaam's servants, and you look after his animals."),
				pause(2)
			),
			[5] = steps(
				show("pethor_rewards", 0.5),
				{ kind = "cue", cue = "go", id = "prince", group = true, path = { { 0, 15.6 }, { 0, 4 } }, pace = 1.5, apart = 0.9, seconds = 0 },
				goal("Guests from far away", { "pethguests" }, {
					part("Draw water, and pour it out for their animals", "do:pethtrough"),
					part("Spread bedding in the first of the guests' rooms", "do:pethbedone"),
					part("And in the second", "do:pethbedtwo"),
				}),
				message("They did not come for the bread", "They have brought money, wrapped in a red cloth. They want words for it. You have seen that before, but never so much."),
				pause(2)
			),
		},
	},

	s2_road = {
		place = "pethmorning",
		as = SERVANT,
		wear = "own",
		land = P,
		dark = true,
		rise = true,
		plain = true,
		light = "dawn",
		around = "wayside",
		cast = with(
			one(P, "assridden", "ass", { 10, 18.6 }, { face = { 50, 20 } }),
			one(P, "BalaamMan", "mate", { 12, 22 }, { face = { 50, 20 }, says = says("His own beast, and his own two servants. He means to be gone a while.") }),
			one(P, "MoabPrince2", "prince1", { 34, 20 }, { face = { 60, 20 } }),
			one(P, "donkeyload", "pack1", { 24.4, 8.4 }, { face = { 20, 14 } }),
			one(P, "donkeyload", "pack2", { 26.6, 8.8 }, { face = { 20, 14 } })
		),
		when = {
			["NUM 22:23"] = {
				show("moabroad_glintone", 0.3), pause(0.8),
				go("ass", { { S1 + 1, 1 }, { S1 + 2, 5 }, { S1 + 5, 8.4 } }, 3.4), cue("hear", { sound = "bleat" }), look(R, S1 + 3, 6, 1.2, 12, 2),
			},
			["NUM 22:25"] = { show("moabroad_glinttwo", 0.3), pause(0.6), go("ass", { { S2 + 1, 0.9 }, { S2 + 2, 1.15 } }, 2.4), cue("hear", { sound = "groan" }), look(R, S2 + 2, 1, 1.3, 6, 2) },
			["NUM 22:27"] = { show("moabroad_glintthree", 0.3), pause(0.8), cue("people", { add = true, cast = { one(R, "Balaam", "balaam", { S3 - 1.4, 0.7 }, { face = { S3, 0 } }) } }), change("ass", "assdown"), cue("hear", { sound = "groan" }), look(R, S3, 0, 0.8, 6, 2) },
			["NUM 22:28"] = { cue("still", { on = true }), cue("around", { around = "hush" }), look(R, S3 + 0.6, 0, 0.9, 5, 2) },
			["NUM 22:29"] = { look(R, S3 - 1.4, 0.7, 1.5, 6, 2) },
			["NUM 22:30"] = { look(R, S3 + 0.6, 0, 0.9, 5, 2) },
			["NUM 22:31"] = { cue("light", { light = "bright", fade = 2 }), pause(1), cue("fall", { id = "balaam", way = 1 }), look(R, S3 - 1, 0.6, 0.5, 6, 2) },
			["NUM 22:34"] = { cue("fall", { id = "balaam", way = 0 }) },
			["NUM 22:35"] = { hide("moabroad_glintthree", 2), cue("light", { fade = 3 }), cue("still", { on = false }), change("ass", "asssaddle"), go("ass", { { S3 + 14, 0 }, { S3 + 30, 0 } }, 1.4, { wait = 3 }), go("balaam", { { S3 + 12.4, 0.4 }, { S3 + 28, 0.4 } }, 1.4, { wait = 3 }), go("mate", { { S3 + 8, -0.6 }, { S3 + 20, 0 } }, 1.4, { wait = 3 }) },
		},
		before = {
			["NUM 22:24"] = steps(
				hide("moabroad_glintone", 1),
				go("ass", { { S1 + 8, 3 }, { S1 + 12, 0 }, { 4, 0 }, { S2, 0 } }, 2.6),
				go("mate", { { S1 + 6, 1 }, { -2, 1 } }, 2.4, { wait = 1 }),
				cue("around", { around = "wayside" })
			),
			["NUM 22:26"] = steps(
				cut(with(party(S3 - 8), packs(34, true)), "roadnarrow", true, nil, "hush"),
				go("ass", { { S3, 0 } }, 1.5),
				look(R, S3, 0, 1.6, 10, 2)
			),
		},
		beats = {
			[1] = steps(
				goal("The road to Moab", { "pethready" }, {
					part("Take the lead rope of the two baggage asses, by the stable", "do:pethlead"),
					walkTo("Follow Balaam out to the road, east of the yard", "pethleave", P, { 40, 20 }, 6),
				}),
				cut(with(party(-58), packs(-68, true)), "roadstart", true, nil, "wayside"),
				message("Open fields", "The harvest is half in. The princes of Moab ride ahead and do not look back. Balaam does not speak, and you do not ask."),
				go("ass", { { S1, 0 } }, 1.7),
				go("mate", { { S1 - 4.4, 1.2 } }, 1.7),
				cue("go", { id = "prince", group = true, path = { { 10, 0 }, { 40, 0 }, { 80, 0 } }, pace = 1.9, apart = 0.8, gone = true }),
				goal("The road to Moab", nil, { walkTo("Follow Balaam along the road, to the east", "roadwalk", R, { S1 - 6, 0 }, 4) }),
				pause(1)
			),
			[3] = steps(
				message("Into the corn", "She has carried him all your life, and she has never once done that. He strikes her, and turns her back to the road. You look where she was looking. Something caught the light there, or nothing did."),
				pause(3)
			),
			[5] = steps(
				goal("Between two walls", { "roadlead" }, {
					part("The baggage asses will not go in. Take the halter of the first", "do:roadpackone"),
					part("Tie the second behind it", "do:roadpacktwo"),
					walkTo("Lead them in single file between the walls, and out at the far end", "roadthrough", R, { 31, 0 }, 3),
				}),
				hide("moabroad_glinttwo", 0.5),
				pause(1)
			),
			[8] = steps(
				message("Nobody moves", "It was her own mouth, and a quiet voice. Beside you the other servant has stopped breathing. So have you."),
				pause(3)
			),
		},
	},

	s3_altars = {
		place = "moabgate",
		as = SERVANT,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		show = { "highplaces_altarsa", "highplaces_altarsb", "highplaces_altarsc" },
		pillar = ISRAEL,
		cast = with(
			one(H, "Balaam", "balaam", { -41.6, 21.6 }, { face = { -44.6, 20.6 } }),
			one(H, "asssaddle", "ass", { -39.6, 20 }, { face = { -44, 20 } }),
			one(H, "Balak", "balak", { -44.4, 20.6 }, { face = { -41.6, 21.6 } }),
			one(H, "MoabPrince1", "prince1", { -46, 21.6 }, { face = { -41.6, 21.6 } }),
			one(H, "MoabPrince2", "prince2", { -45.6, 19.4 }, { face = { -41.6, 21.6 } }),
			one(H, "BalaamMan", "mate", { -37, 22 }, { face = { -44, 20 }, says = says("So that is a king. He looks as if he has not slept.") }),
			flock(H, "ox", "oxen", { -32, 22 }, 3)
		),
		when = {
			["NUM 23:2"] = { look(H, Highplaces.TOPS[1][1], Highplaces.TOPS[1][2] + 4, 1, 10, 2) },
			["NUM 23:3"] = { go("balaam", { top(1, 6, -5), top(1, 13, -8) }, 1.3) },
			["NUM 23:6"] = { go("balaam", { top(1, 6, -5), top(1, 0, -2) }, 1.5, { face = top(1, -2, 2) }) },
			["NUM 23:8"] = { camp() },
			["NUM 23:11"] = { look(H, top(1, -2.2, 0.6)[1], top(1, 0, 0.6)[2], 1.5, 8, 2) },
		},
		before = {
			["NUM 22:41"] = cut(onTop(1), "highbaal", true, "dawn", "wayside"),
		},
		beats = {
			[3] = steps(
				message("The high place", "Seven altars, he said. The king's men have finished four. From up here you can see the edge of the camp, down on the plain."),
				seven(1, "a"),
				smoke(1, "a"),
				pause(3),
				camp(),
				pause(4)
			),
		},
	},

	s4_pisgah = {
		place = "highbaal",
		as = SERVANT,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		show = { "highplaces_altarsa", "highplaces_altarsb", "highplaces_altarsc", "highplaces_smokea" },
		pillar = ISRAEL,
		cast = with(onTop(1), one(H, "donkeyload", "pack1", top(1, 6, 1), {})),
		done = { "higha" },
		when = {
			["NUM 23:14"] = { cue("go", { id = "bala", group = true, path = { top(1, 8, 6), { -36, 22 }, { -14, 18 }, top(2, 0, -1) }, pace = 2.2, apart = 0.6 }), cue("go", { id = "prince", group = true, path = { top(1, 8, 6), { -36, 22 }, { -14, 18 }, top(2, -3.4, 2) }, pace = 2.2, apart = 0.6, wait = 1 }) },
			["NUM 23:18"] = { look(H, top(2, 0, 0)[1], top(2, 0, -2)[2], 1.5, 8, 2) },
			["NUM 23:21"] = { camp() },
			["NUM 23:24"] = { camp(4) },
			["NUM 23:25"] = { look(H, top(2, -2.2, 0)[1], top(2, 0, 0.6)[2], 1.5, 8, 2) },
		},
		beats = {
			[2] = steps(
				cue("follow", { id = "pack1" }),
				cue("follow", { id = "mate" }),
				goal("Another hill", nil, { walkTo("Lead the pack ass along the ridge, past the town, up to the top of Pisgah", "highwalk", H, top(2, -1, 2), 4) }),
				cut(onTop(2), "highpisgah", true, nil, "wayside"),
				seven(2, "b"),
				smoke(2, "b"),
				message("Nobody speaks", "The king has put himself where he can watch Balaam's mouth."),
				pause(3)
			),
		},
	},

	s5_tents = {
		place = "highpeor",
		as = SERVANT,
		wear = "own",
		land = H,
		dark = true,
		rise = true,
		plain = true,
		around = "wayside",
		show = { "highplaces_altarsa", "highplaces_altarsb", "highplaces_altarsc" },
		pillar = ISRAEL,
		cast = onTop(3),
		done = { "higha", "highb" },
		when = {
			["NUM 24:1"] = { go("balaam", { top(3, 0, -7) }, 1.2, { face = { 2, -66 } }) },
			["NUM 24:2"] = { camp(3) },
			["NUM 24:5"] = { camp(1) },
			["NUM 24:10"] = { go("balaam", { top(3, 0, -3.4) }, 1.4, { face = top(3, -2.2, 0.6) }), cue("hear", { sound = "clap" }), look(H, top(3, -2.2, 0)[1], top(3, 0, 0.6)[2], 1.5, 8, 2) },
			["NUM 24:15"] = { go("balaam", { top(3, 0, -7) }, 1.2, { face = { 2, -66 } }), cue("light", { light = "evening", fade = 8 }) },
			["NUM 24:17"] = { camp(8) },
			["NUM 24:20"] = { look(H, 84, -10, 3, 10, 3) },
			["NUM 24:21"] = { look(H, -84, -4, 5, 10, 3) },
			["NUM 24:25"] = { cue("go", { id = "balak", path = { top(3, -6, 8), { 24, 24 }, { -10, 24 } }, pace = 2, gone = true }), cue("go", { id = "prince", group = true, path = { top(3, -6, 8), { 24, 24 }, { -10, 24 } }, pace = 2, gone = true, wait = 1 }) },
		},
		beats = {
			[1] = steps(
				message("The top of Peor", "A third hill, and seven more altars. From here nothing hides them. Every tribe is in its place, and in the middle stands the tent they all face."),
				seven(3, "c"),
				smoke(3, "c"),
				pause(3)
			),
			[6] = steps(message("A star to remember", "You do not know what it means. You say it over to yourself so as not to lose it. It is kept in your journal, as NUM 24:17."), pause(3)),
			[9] = steps(
				cut(with(
					one(H, "assridden", "ass", { 30, 26 }, { face = { -60, 24 } }),
					one(H, "BalaamMan", "mate", { 34, 27.6 }, { face = { -60, 24 }, says = says("No silver, then. No gold. And the bread is gone.") }),
					one(H, "donkeyload", "pack1", { 41.6, 27 }, { follow = 1 })
				), "highhome", true, "sunset", "wayside"),
				go("ass", { { 8, 25 }, { -6, 25 } }, 1.2),
				go("mate", { { 12, 26.6 }, { -2, 26.6 } }, 1.2),
				goal("Home, with nothing", nil, { walkTo("Walk home behind Balaam, along the ridge to the west", "highgoing", H, { 18, 26 }, 5) }),
				{ kind = "cue", cue = "look", at = Highplaces.CAMP, high = 1, aside = 12, land = H, seconds = 4 },
				message("You look back once", "The smoke goes straight up from their fires. They are cooking supper. They do not know that anybody was on the hills today."),
				pause(6)
			),
		},
	},
} :: { [string]: any }
