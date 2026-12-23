--!strict
-- How episode 12 (GEN 29:1-33:17) is acted out. The player is an added shepherd
-- of Haran, who works beside Jacob for twenty years and goes with him when he
-- leaves. Nobody but Jacob hears God here, and the player is across the brook when
-- "there wrestled a man with him" (GEN 32:24).

local Kit = require("../StageKit")
local Jabbok = require("../Jabbok")

local ADDED = Kit.ADDED
local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local cue, pause, steps, scene, drove = Kit.cue, Kit.pause, Kit.steps, Kit.scene, Kit.drove
local ME = "the shepherd"
local N, J = "haran", "jabbok"

local function look(land: string, x: number, z: number, high: number?, aside: number?): any
	return cue("look", { aside = aside or 12, at = { x, z }, high = high or 1.2, land = land, seconds = 2 })
end
local function go(id: string, path: { { number } }, pace: number?, more: any?): any
	local made = cue("go", { id = id, path = path, pace = pace or 1.4 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end

-- One: the well with the great stone (GEN 29:2).
local FIELD = with(
	flock(N, "sheep", "sheepa", { -15, -45 }, 5, 0),
	flock(N, "sheep", "sheepb", { -45, -25 }, 5),
	flock(N, "sheep", "sheepc", { -38, -41 }, 5),
	one(N, "HerdL2", "herd2", { -40, -27 }, { face = { -36, -30 }, says = says("Too heavy for one. We wait for the others, as always.", "Sit down. It is early yet.") }),
	one(N, "HerdL3", "herd3", { -35, -35 }, { face = { -36, -30 }, says = says("Three flocks, one well, and a stone like a threshing floor.") }),
	one(N, "HerdA1", "herd1", { -41, -33 }, { face = { -36, -30 }, says = says("You are late. Did one of them lead you the long way round?") })
)
-- Two: at Laban's tents, and three of the seven years.
local TALK = with(
	one(N, "Laban", "laban", { -15.6, 3 }, { face = { -14, 5 } }),
	one(N, "Jacob", "jacob", { -13.8, 5 }, { face = { -15.6, 3 } }),
	one(N, "Leah", "leah", { -23, -4.6 }, { face = { -18, 1 } }),
	one(N, "Rachel", "rachel", { -20.6, -4.4 }, { face = { -18, 1 } })
)
local LAMBING = with(
	one(N, "Jacob", "jacob", { 15, -17 }, { face = { 10, -24 } }),
	one(N, "HerdA1", "herd1", { 4, -19 }, { face = { 10, -24 }, says = says("That ewe has called since morning. Her lamb is off among the rocks, to the north.") }),
	one(N, "sheep", "mother", { 11, -25 }),
	one(N, "sheep", "lostlamb", { 24, -38 }, { scale = 0.5 }),
	flock(N, "sheep", "sheepa", { 18, -25 }, 6),
	one(N, "sheep", "littleone", { 17, -23 }, { scale = 0.5, graze = true })
)
local SHEARING = with(
	one(N, "Jacob", "jacob", { 10, -18.6 }, { face = { 11, -22 } }),
	one(N, "HerdA1", "herd1", { 17, -17.6 }, { face = { 15, -20 }, says = says("Hold its head against your knee, and it will lie still.", "Mind the skin. He notices everything, that one.") }),
	one(N, "sheep", "woolly1", { 7, -21 }, { face = { 4, -20 } }),
	one(N, "sheep", "woolly2", { 11, -23.4 }, { face = { 14, -24 } }),
	one(N, "sheep", "woolly3", { 15, -21 }, { face = { 12, -20 } }),
	flock(N, "sheepshorn", "shorn", { 20, -27 }, 5)
)
local WOLVES = with(
	one(N, "Jacob", "jacob", { 12, -14.6 }, { face = { 24, -30 } }),
	one(N, "HerdA1", "herd1", { 5, -18 }, { face = { -3, -32 }, says = says("There. Two of them. Do you see the eyes?", "He has not slept for three nights. Frost, heat, wolves, it is all one to him.") }),
	one(N, "wolf", "wolfa", { 21, -28.6 }, { face = { 12, -22 } }),
	one(N, "wolf", "wolfb", { -3, -33.6 }, { face = { 6, -24 } }),
	flock(N, "sheep", "sheepa", { 11, -24 }, 7)
)
local WEDDING = with(
	one(N, "Laban", "laban", { -18, 2.6 }, { face = { -18, 6 } }),
	one(N, "Jacob", "jacob", { -15.6, 2.8 }, { face = { -18, 6 } }),
	one(N, "HerdA1", "herd1", { -21, 7 }, { face = { -18, 4 }, says = says("Everyone has come. Eat! When did we last see so much bread?") }),
	one(N, "HerdL2", "herd2", { -18, 7.4 }, { face = { -18, 4 } }),
	one(N, "HerdL3", "herd3", { -14.6, 7 }, { face = { -18, 4 }, says = says("Seven years he waited. Seven!") }),
	one(N, "Trader", "guest1", { -23, 3 }, { face = { -18, 4 } }),
	one(N, "Builder5", "guest2", { -12.4, 4 }, { face = { -18, 4 } })
)
local ARGUING = with(
	one(N, "Laban", "laban", { -15.6, 3 }, { face = { -14, 5 } }),
	one(N, "Jacob", "jacob", { -13.8, 5 }, { face = { -15.6, 3 } }),
	one(N, "HerdA1", "herd1", { -11, 12.6 }, { face = { -14, 5 }, says = says("Keep your eyes on your bread. We are not hearing this.") })
)
-- Three: Laban's flock and Jacob's (GEN 30:32-42).
local HIRE = with(
	one(N, "JacobMan", "jacob", { 13, 17 }, { face = { 15.6, 18 } }),
	one(N, "Laban", "laban", { 15.6, 18 }, { face = { 13, 17 } }),
	one(N, "LabanSon1", "son1", { 20, 14 }, { face = { 15, 18 } }),
	one(N, "LabanSon2", "son2", { 23, 16 }, { face = { 15, 18 } }),
	flock(N, "sheep", "sheepa", { 5, 23 }, 5),
	flock(N, "goat", "goata", { 11, 24 }, 3),
	flock(N, "goatspeck", "markgoat", { 20, 20 }, 3),
	flock(N, "sheepbrown", "marksheep", { 24.6, 21 }, 3)
)
local NEWBORN = with(
	one(N, "JacobMan", "jacob", { 14, -16 }, { face = { 12, -26 } }),
	one(N, "HerdA1", "herd1", { 7, -18 }, { face = { 12, -26 }, says = says("White mothers, dark mothers. And look what they are dropping.", "Spotted goats and brown lambs are Jacob's. All the rest are Laban's. That was the bargain.") }),
	one(N, "goatspeck", "newa", { 1, -30 }, { scale = 0.55 }),
	one(N, "sheepbrown", "newb", { 20, -31 }, { scale = 0.55 }),
	one(N, "goatspeck", "newc", { 25, -17 }, { scale = 0.55 }),
	one(N, "sheepbrown", "newd", { 7, -39 }, { scale = 0.55 }),
	one(N, "sheep", "newe", { 13, -35 }, { scale = 0.55 }),
	one(N, "goat", "newf", { -3, -22 }, { scale = 0.55 }),
	flock(N, "sheep", "sheepa", { 14, -27 }, 6),
	flock(N, "goat", "goata", { 3, -25 }, 4)
)
local RODS = with(
	one(N, "JacobMan", "jacob", { -31.6, -27 }, { face = { -32.6, -29.6 } }),
	one(N, "HerdA1", "herd1", { -28, -31 }, { face = { -32.6, -29.6 } }),
	drove(N, "sheep", "sheepa", { -16, -44 }, 5, { { -27.6, -35 } }, { wait = 3 }),
	flock(N, "goatspeck", "markgoat", { -42, -22 }, 4),
	flock(N, "sheepbrown", "marksheep", { -46, -27 }, 4)
)
-- Four: leaving, and the mount of Gilead.
local MURMUR = with(
	one(N, "JacobMan", "jacob", { 14, -19 }, { face = { 18, -26 } }),
	one(N, "LabanSon1", "son1", { 0, -18 }, { face = { 2, -20 } }),
	one(N, "LabanSon2", "son2", { 2, -20 }, { face = { 0, -18 } }),
	flock(N, "goatspeck", "markgoat", { 20, -27 }, 5),
	flock(N, "sheepbrown", "marksheep", { 12, -31 }, 5)
)
local LEAVING = with(
	one(N, "JacobMan", "jacob", { -12.6, 6.4 }, { face = { -8, 8 } }),
	one(N, "Rachel", "rachel", { -15.4, 3.4 }, { face = { -8, 8 } }),
	one(N, "Leah", "leah", { -20, -4 }, { face = { -12, 4 } }),
	one(N, "Handmaid1", "maid1", { -21.6, -2.4 }, { face = { -12, 4 } }),
	one(N, "Son1", "boy1", { -5, 5 }, { face = { -8, 8 }, says = says("Are we really going? All of us?") }),
	one(N, "Son2", "boy2", { -6.4, 4 }, { face = { -5, 5 } }),
	one(N, "HerdA1", "herd1", { -1, 6 }, { face = { -6, 8 }, says = says("Softly. Laban is three days off, with his shearers.", "No shouting, and keep the bells quiet.") }),
	one(N, "camelkneel", "pack1", { -8, 7 }, { face = { -8, 14 } }),
	one(N, "camelkneel", "pack2", { -2, 9 }, { face = { -2, 14 } }),
	flock(N, "sheepbrown", "sheepa", { 14, 12 }, 5),
	flock(N, "goatspeck", "goata", { 5, -6 }, 4)
)
local ACROSS = with( -- "set his sons and his wives upon camels" (GEN 31:17)
	one(N, "JacobMan", "jacob", { 61.4, 5.4 }, { path = { { 84, 8 } }, pace = 0.7 }),
	one(N, "camelrachel", "ride1", { 62.6, 1.6 }, { path = { { 84, 2 } }, pace = 0.7 }),
	one(N, "camelleah", "ride2", { 58, 7.6 }, { path = { { 82, 10 } }, pace = 0.7 }),
	one(N, "cameldamsel", "ride3", { 66.4, 4.4 }, { path = { { 85, 5 } }, pace = 0.7 }),
	one(N, "camelload", "pack1", { 67, 9 }, { path = { { 85, 12 } }, pace = 0.7 }),
	one(N, "HerdA1", "herd1", { 57, -2.6 }, { face = { 66, 3 } }),
	flock(N, "sheepbrown", "sheepa", { 60, -5 }, 5),
	flock(N, "goatspeck", "goata", { 56, 12 }, 4)
)
local GILEAD = with(
	one(J, "JacobMan", "jacob", { -7.4, -52.6 }, { face = { 4, -52 } }),
	one(J, "Leah", "leah", { 7, -57 }, { face = { 0, -52 } }),
	one(J, "Rachel", "rachel", { 1, -63.4 }, { face = { -2, -54 } }),
	one(J, "Handmaid1", "maid1", { -9, -62.6 }, { face = { -4, -52 } }),
	one(J, "Handmaid2", "maid2", { -10.6, -62 }, { face = { -4, -52 } }),
	one(J, "HerdA1", "herd1", { -13, -54 }, { face = { -4, -52 }, says = says("Seven days he has hunted us. Say nothing.") }),
	one(J, "camelkneel", "pack1", { 12, -66 }),
	flock(J, "sheepbrown", "sheepa", { -22, -50 }, 5)
)
-- Five: the camp by Mahanaim, the two bands and the droves.
local PEOPLE = with(
	one(J, "JacobMan", "jacob", { 12.6, -15.6 }, { face = { 16, -12 } }),
	one(J, "Rachel", "rachel", { 10, -26 }, { face = { 12, -18 } }),
	one(J, "Leah", "leah", { 2, -24.6 }, { face = { 10, -18 } }),
	one(J, "Son1", "boy1", { 5, -23 }, { face = { 8, -21 } }),
	one(J, "Son3", "boy3", { 6.4, -24 }, { face = { 8, -21 } }),
	one(J, "HerdA1", "herd1", { 6, -17 }, { face = { 10, -14 }, says = says("Four hundred men. Nobody brings four hundred men to a feast.", "Two bands. If one is struck, the other may get away.") })
)
local CAMP = with(
	PEOPLE,
	flock(J, "goat", "goata", { 2, -15 }, 4),
	flock(J, "ox", "cow", { -7, -20 }, 3),
	flock(J, "sheep", "sheepa", { 18, -13 }, 5),
	flock(J, "camel", "camel", { 25, -22 }, 3)
)
local PARTED = with( -- "into two bands" (GEN 32:7)
	PEOPLE,
	flock(J, "goat", "goata", { 33, -4 }, 4),
	flock(J, "ox", "cow", { 39, -9 }, 3),
	flock(J, "sheep", "sheepa", { -27, -12 }, 5),
	flock(J, "camel", "camel", { -33, -17 }, 3)
)
local MEETING = with(CAMP)
for i = 1, 14 do -- "the angels of God met him" (GEN 32:1)
	local a = i * 2.4
	table.insert(MEETING, one(J, "angel", "host" .. i, { Jabbok.RIDGE[1] + math.cos(a) * 2.3 * math.sqrt(i), Jabbok.RIDGE[2] + math.sin(a) * 1.6 * math.sqrt(i) }, { face = { 10, -14 } }))
end
local D = Jabbok.DROVES
local function inHand(n: number, who: string, ...: string): any
	return one(J, who, "drove" .. n .. "man", { D[n][1] - 2.6, D[n][2] + 2 }, { face = { D[n][1], D[n][2] + 8 }, says = says(...) })
end
local PRESENT = with(
	one(J, "JacobMan", "jacob", { 4, -1 }, { face = { 4, 6 } }),
	inHand(1, "Driver", "We go first. I would rather go last."),
	flock(J, "goat", "drove1", D[1], 5),
	inHand(2, "HerdA2", "Leave a space behind them. A wide one."),
	flock(J, "sheep", "drove2", D[2], 5),
	inHand(3, "Driver2", "Their milk is worth more than their tempers."),
	flock(J, "camel", "drove3", { D[3][1], D[3][2] - 2 }, 2),
	one(J, "camel", "drove3c", { D[3][1] + 2.6, D[3][2] + 1 }, { scale = 0.55 }),
	inHand(4, "YoungMan", "Easy, easy. Keep them together."),
	flock(J, "ox", "drove4", D[4], 4),
	flock(J, "donkey", "drove5", D[5], 3),
	one(J, "donkey", "drove5f", { D[5][1] + 2, D[5][2] + 2 }, { scale = 0.55 })
)
-- Six and seven: the family, "his two wives, and his two womenservants, and his
-- eleven sons" (GEN 32:22).
local FAMILY = { -- who, id, and a place round the middle
	{ "Handmaid1", "maid1", -3, 1 }, { "Son1", "boy1", -4, 2 }, { "Son3", "boy2", -3.6, -0.2 },
	{ "Handmaid2", "maid2", 3, 1 }, { "Son2", "boy3", 4, 2 }, { "Son4", "boy4", 3.6, -0.2 },
	{ "Leah", "leah", -0.4, 4.4 }, { "Son1", "boy5", -2, 5.4 }, { "Son2", "boy6", -1.4, 3.4 }, { "Son3", "boy7", 0.8, 5.4 }, { "Son4", "boy8", 0.9, 3.8 }, { "Son3", "boy9", -1.2, 6 }, { "Son4", "boy10", -2.6, 4 },
	{ "Rachel", "rachel", 0.4, 8 }, { "JosephSmall", "joseph", 1.3, 7.6 },
} :: { any }
local function family(at: { number }, south: boolean, follow: boolean?): { any }
	local list, side = {}, if south then -1 else 1
	for i, it in FAMILY do
		list[i] = one(J, it[1], it[2], { at[1] + it[3], at[2] + side * it[4] }, { face = { at[1], at[2] - side * 20 }, follow = if follow then i else nil })
	end
	return list
end
local function near(from: number, to: number, by: number): { any } -- "came near, they and their children" (GEN 33:6)
	local list = {}
	for i = from, to do
		local it = FAMILY[i]
		table.insert(list, go(it[2], { { 4 + it[3], 38 - it[4] + by } }, 1.2))
	end
	return list
end
local NIGHTFALL = with(
	one(J, "JacobMan", "jacob", { 8.6, 1 }, { face = { 4, 8 } }),
	family({ 2, -8 }, false, true),
	flock(J, "goat", "goatn", { -8, -4 }, 4)
)
local FARSIDE = with(
	family({ 8, 35 }, false),
	flock(J, "goat", "goatn", { 18, 32 }, 4)
)
for _, it in FARSIDE do
	it.face = { 4, 10 }
end
local function shade(id: string, from: number): any
	local round = { { 4.5, 7.4 }, { 4, 7.9 }, { 3.5, 7.4 }, { 4, 6.9 } }
	local path = {}
	for k = 1, 4 do
		path[k] = round[(from + k - 1) % 4 + 1]
	end
	return one(J, "NightShape", id, round[from], { path = path, loop = true, pace = 0.8 })
end
local WATCH = with(FARSIDE, shade("shade1", 1), shade("shade2", 3))
local SUNRISE = with(FARSIDE, one(J, "JacobLimp", "jacob", { 4, 0 }, { face = { 4, 10 } }))
local ESAU = with(
	one(J, "JacobLimp", "jacob", { 4, 42 }, { face = { 4, 60 } }),
	family({ 4, 38 }, true),
	one(J, "Esau", "esau", { 5, 69 }, { face = { 4, 50 } })
)
for i = 1, 8 do
	table.insert(ESAU, one(J, if i % 2 == 0 then "EsauMan1" else "EsauMan2", "esauman" .. i, { -4 + i * 2, 70.6 + i % 2 }, { face = { 4, 50 } }))
end
local SUCCOTH = with(
	one(J, "JacobLimp", "jacob", { -55, 38.6 }, { face = { -54, 43 } }),
	one(J, "HerdA1", "herd1", { -46, 33 }, { face = { -43, 27 }, says = says("Three roofs to cover, before the sun is high.", "Twenty years, and tonight the cows sleep better than we did.") }),
	one(J, "Son1", "boy1", { -50, 46 }, { face = { -54, 43 } }),
	one(J, "Son3", "boy3", { -51, 47.4 }, { face = { -54, 43 } }),
	one(J, "Leah", "leah", { -60, 38 }, { face = { -54, 43 } }),
	flock(J, "ox", "cow", { -50, 53 }, 4),
	flock(J, "sheep", "sheepa", { -38, 44 }, 5)
)

return {
	s1_well = {
		place = "haranfield",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "haran_bigstone" },
		cast = FIELD,
		when = {
			["GEN 29:1"] = {
				one(N, "JacobGoing", "jacob", { -10, -8 }, { cue = "walk", path = { { -24, -19 }, { -32.6, -25.4 } }, pace = 2 }),
				look(N, -20, -16),
			},
			["GEN 29:2"] = { look(N, -36, -30, 0.8) },
			["GEN 29:4"] = { look(N, -32.6, -25.4) },
			["GEN 29:6"] = {
				one(N, "Rachel", "rachel", { -8, -50 }, { cue = "walk", path = { { -26.6, -33 } }, pace = 1.2 }),
				look(N, -14, -46),
			},
			["GEN 29:9"] = { look(N, -26.6, -33) },
			["GEN 29:10"] = {
				go("jacob", { { -35, -27 }, { -37.6, -27.2 } }, 2.6),
				cue("swap", { from = "haran_bigstone", set = "haran_stoneoff", sound = "dig" }),
				look(N, -36.4, -29),
			},
			["GEN 29:11"] = { go("jacob", { { -32, -27 }, { -28, -31.6 } }, 1.6), look(N, -27.4, -32) },
			["GEN 29:12"] = { go("rachel", { { -36, -24 }, { -60, -18 } }, 3.6, { gone = true }) },
			["GEN 29:13"] = {
				one(N, "Laban", "laban", { -60, -18 }, { cue = "walk", path = { { -38, -22 }, { -28.8, -30.4 } }, pace = 3 }),
				look(N, -42, -20),
			},
			["GEN 29:14"] = {
				go("laban", { { -38, -22 }, { -60, -18 } }, 1.4, { gone = true, wait = 3 }),
				go("jacob", { { -38, -23 }, { -60, -19 } }, 1.4, { gone = true, wait = 3.5 }),
			},
		},
		beats = {
			[1] = steps(
				message("A shepherd of Haran", "You keep sheep in the fields outside Haran. Every day ends at the same well, and at the same stone.", ADDED),
				goal("To the well", nil, { walkTo("Lead your flock west, to the well", "fieldwell", N, { -31, -33.6 }, 4.4) }),
				cue("settle", { at = { -29.4, -37 }, room = 3 })
			),
			[6] = steps(
				message("One man", "It takes all of you together to move that stone. He did it alone.", ADDED),
				goal("Your turn at the trough", { "wellwork" }, {
					part("Draw water, and fill the trough for your flock", "do:wellpour"),
					part("Help the others roll the great stone back", "do:wellshut"),
				})
			),
		},
	},

	s2_service = {
		place = "harantalk",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "camp",
		plain = true,
		show = { "haran_camp" },
		cast = TALK,
		when = {
			["GEN 29:15"] = { look(N, -14.8, 4) },
			["GEN 29:16"] = { look(N, -21.8, -4.6) },
			["GEN 29:18"] = { look(N, -14.8, 4) },
			["GEN 29:23"] = { cue("light", { light = "night", fade = 3 }), cue("around", { around = "hush" }) },
			["GEN 29:25"] = { look(N, -14.8, 4) },
		},
		before = {
			["GEN 29:21"] = scene(TALK, "harantalk", nil, "camp"),
			["GEN 29:22"] = steps(
				cue("sleep", { seconds = 2 }),
				cue("show", { set = "haran_wedding" }),
				cue("people", { cast = WEDDING, afresh = true }),
				{ kind = "travel", place = "harantalk" },
				cue("light", { light = "evening", fade = 0.5 }),
				cue("around", { around = "city" }),
				cue("wake", { seconds = 3 })
			),
			["GEN 29:25"] = steps(
				cue("sleep", { seconds = 3 }),
				cue("hide", { set = "haran_wedding" }),
				cue("people", { cast = ARGUING, afresh = true }),
				{ kind = "travel", place = "harantalk" },
				cue("light", { light = "dawn", fade = 0.5 }),
				cue("around", { around = "camp" }),
				cue("wake", { seconds = 3 })
			),
		},
		beats = {
			[2] = steps(
				scene(LAMBING, "haranpasture", nil, "flock"),
				message("The first year: lambs", "You work under Jacob now. A ewe is calling, and nothing answers her.", ADDED),
				goal("Lambing", { "lambing" }, {
					part("Find the lost lamb among the rocks, north of the pasture", "do:farlamb"),
					walkTo("Bring it back to the ewe in the pasture", "mother", N, { 11, -23 }, 4),
				}),
				cue("settle", { at = { 11.6, -24 }, room = 0.6 }),
				pause(2),
				scene(SHEARING, "haranpasture", nil, "flock"),
				message("The fourth year: wool", "Shearing time. Jacob keeps the count.", ADDED),
				goal("Shearing", { "shearing" }, { Kit.all("Shear three sheep", { "do:shear1", "do:shear2", "do:shear3" }) }),
				pause(1),
				cue("show", { set = "haran_watch" }),
				scene(WOLVES, "haranpasture", "night", "hush"),
				message("The seventh year: the night watch", "Wolves. A lost sheep is counted against Jacob, not against Laban (GEN 31:39).", ADDED),
				goal("Keep the flock", { "beasts" }, { Kit.all("Take fire from the watch fire, and drive off both wolves", { "do:wolf1", "do:wolf2" }) }),
				cue("light", { light = "dawn", fade = 5, seconds = 2 }),
				pause(3),
				cue("hide", { set = "haran_watch" })
			),
		},
	},

	s3_flocks = {
		place = "haranfold",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "haran_camp", "haran_folds" },
		cast = HIRE,
		when = {
			["GEN 30:25"] = { look(N, 14.3, 17.5) },
			["GEN 30:32"] = { look(N, 21, 20) },
			["GEN 30:35"] = {
				go("markgoat", { { 14, 6 }, { -6, -26 }, { -14, -64 } }, 1.6, { group = true, gone = true }),
				go("marksheep", { { 14, 6 }, { -6, -26 }, { -14, -64 } }, 1.6, { group = true, gone = true, wait = 2.6 }),
				go("son1", { { 12, 6 }, { -8, -26 }, { -16, -64 } }, 1.6, { gone = true }),
				go("son2", { { 14, 6 }, { -6, -26 }, { -14, -64 } }, 1.6, { gone = true, wait = 6 }),
				look(N, 18, 14),
			},
			["GEN 30:38"] = { cue("show", { set = "haran_rods", fade = 1 }), look(N, -32.6, -29.6, 0.6) },
			["GEN 30:40"] = { look(N, -43, -24) },
			["GEN 30:43"] = {
				one(N, "camel", "camel1", { -22, -8 }, { cue = "walk", path = { { -33, -22 } }, pace = 1.4 }),
				one(N, "camel", "camel2", { -18, -7 }, { cue = "walk", path = { { -29.6, -20.6 } }, pace = 1.4 }),
				one(N, "donkey", "donkey1", { -20, -4 }, { cue = "walk", path = { { -36, -20 } }, pace = 1.4 }),
				one(N, "CampWoman2", "woman2", { -16, -10 }, { cue = "walk", path = { { -26, -20 } }, pace = 1.4 }),
				look(N, -28, -16),
			},
		},
		before = {
			["GEN 30:37"] = scene(RODS, "haranwell", nil, "flock"),
		},
		beats = {
			[2] = steps(
				scene(NEWBORN, "haranpasture", nil, "flock"),
				message("Whose is it?", "Now the plain flock brings forth young. Spotted or speckled goats, and brown lambs, are Jacob's hire (GEN 30:32). Look at each one.", ADDED),
				goal("The newborn", { "newborn" }, { Kit.all("Find the four that are Jacob's, and call them", { "do:mark1", "do:mark2", "do:mark3", "do:mark4" }) }),
				goal("Jacob's own flock", nil, { walkTo("Lead them south, to Jacob's fold by the river", "jacobfold", N, { 26, 23 }, 5) }),
				cue("settle", { at = { 26, 27 }, room = 2 }),
				pause(4)
			),
		},
	},

	s4_leave = {
		place = "haranpasture",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "haran_camp" },
		cast = MURMUR,
		when = {
			["GEN 31:1"] = { look(N, 1, -19) },
			["GEN 31:3"] = { look(N, 14, -19) },
			["GEN 31:4"] = {
				one(N, "Rachel", "rachel", { -10, -6 }, { cue = "walk", path = { { 12, -17.4 } }, pace = 2.4 }),
				one(N, "Leah", "leah", { -12, -5 }, { cue = "walk", path = { { 15.6, -17.2 } }, pace = 2.4 }),
				go("son1", { { -20, -14 }, { -44, -22 } }, 1.5, { gone = true }),
				go("son2", { { -19, -15 }, { -44, -23 } }, 1.5, { gone = true }),
			},
			["GEN 31:5"] = { look(N, 14, -18.4) },
			["GEN 31:25"] = {
				cue("show", { set = "jabbok_laban", fade = 1 }),
				one(J, "Laban", "laban", { 26, -51 }, { cue = "walk", path = { { -10.4, -50.4 } }, pace = 2.6 }),
				one(J, "LabanSon1", "son1", { 28, -50 }, { cue = "walk", path = { { -0.6, -51 } }, pace = 2.6 }),
				one(J, "LabanSon2", "son2", { 30, -51 }, { cue = "walk", path = { { 1, -52.4 } }, pace = 2.6 }),
				one(J, "HerdL3", "herd3", { 30, -49 }, { cue = "walk", path = { { 2.4, -50.6 } }, pace = 2.6 }),
				look(J, 18, -52),
			},
			["GEN 31:26"] = { look(J, -8.8, -51.6) },
			["GEN 31:33"] = {
				go("laban", { { -18, -57.4 }, { -9, -62 }, { 8, -56.4 }, { 0, -62.6 } }, 2.2),
				look(J, -14, -58),
			},
			["GEN 31:34"] = { look(J, 1, -63.4) },
			["GEN 31:36"] = { go("laban", { { -10.4, -50.4 } }, 2.4), look(J, -8.8, -51.6) },
			["GEN 31:45"] = {
				go("jacob", { { -8.2, -54.6 } }, 1.4),
				cue("show", { set = "jabbok_pillar", fade = 1.5, sound = "dig" }),
				look(J, -9, -55.4),
			},
			["GEN 31:54"] = { cue("show", { set = "jabbok_galeedfire", fade = 1 }), cue("light", { light = "night", fade = 4 }) },
			["GEN 31:55"] = {
				go("laban", { { 26, -50 }, { 44, -54 } }, 1.5, { gone = true, wait = 3 }),
				go("son1", { { 26, -50 }, { 44, -54 } }, 1.5, { gone = true, wait = 4 }),
				go("son2", { { 26, -52 }, { 44, -56 } }, 1.5, { gone = true, wait = 3 }),
				go("herd3", { { 26, -49 }, { 44, -52 } }, 1.5, { gone = true, wait = 3 }),
			},
		},
		before = {
			["GEN 31:17"] = scene(ACROSS, "haranacross", nil, "flock"),
			["GEN 31:22"] = steps(
				cue("show", { set = "jabbok_galeed" }),
				scene(GILEAD, "galeedcamp", nil, "hush")
			),
			["GEN 31:55"] = steps(
				cue("sleep", { seconds = 3 }),
				cue("hide", { set = "jabbok_galeedfire" }),
				cue("light", { light = "dawn", fade = 0.5 }),
				cue("wake", { seconds = 3 })
			),
		},
		beats = {
			[3] = steps(
				scene(LEAVING, "harancamp", "dawn", "hush"),
				message("Before it is light", "The whole household is leaving, and Laban has not been told (GEN 31:20).", ADDED),
				goal("Quietly", { "leaving" }, {
					Kit.all("Tie saddle bags on the two camels", { "do:leaveload1", "do:leaveload2" }),
					part("Call the brown sheep, south of the pasture", "do:leavesheep"),
					part("Call the spotted goats, east of the tents", "do:leavegoats"),
				}),
				cue("change", { id = "pack1", who = "camelload" }),
				cue("change", { id = "pack2", who = "camelload" }),
				go("pack1", { { 10, 4 }, { 42, 0 }, { 64, 5 } }, 2.1),
				go("pack2", { { 14, 5 }, { 42, 1 }, { 61, 8 } }, 2.1, { wait = 2 }),
				go("jacob", { { 12, 2 }, { 42, -1 }, { 62, 2 } }, 2.1),
				go("rachel", { { 8, 2 }, { 42, 0 }, { 65, 1.6 } }, 2.1, { wait = 1 }),
				go("leah", { { 6, 3 }, { 42, 1 }, { 67, 3 } }, 2.1, { wait = 1 }),
				go("maid1", { { 6, 1 }, { 42, -1 }, { 68, 5 } }, 2.1, { wait = 2 }),
				go("boy1", { { 8, 4 }, { 42, 1 }, { 66, 6 } }, 2.1),
				go("boy2", { { 7, 5 }, { 42, 1 }, { 65, 7 } }, 2.1),
				goal("Over the river", nil, { walkTo("Lead the flocks east, over the ford", "overford", N, { 57, 1 }, 5) }),
				cue("settle", { at = { 60, -6 }, room = 4 }),
				cue("light", { fade = 6, seconds = 1 })
			),
			[8] = steps(
				cue("show", { set = "jabbok_heaped", fade = 2 }),
				goal("The heap", { "heap" }, { Kit.all("Carry four stones to the heap", { "do:witness1", "do:witness2", "do:witness3", "do:witness4" }) }),
				cue("light", { light = "evening", fade = 4, seconds = 1 })
			),
		},
	},

	s5_esau = {
		place = "mahanaim",
		as = ME,
		wear = "own",
		land = J,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		plain = true,
		show = { "jabbok_camp", "jabbok_campfire" },
		cast = MEETING,
		when = {
			["GEN 32:1"] = { look(J, 50, -36, 3, 10) },
			["GEN 32:3"] = {
				one(J, "YoungMan", "messenger1", { 11, -13 }, { cue = "walk", path = { { 4, 6 }, { 4, 24 }, { 6, 60 } }, pace = 2.6, gone = true }),
				one(J, "HerdA2", "messenger2", { 12, -12.4 }, { cue = "walk", path = { { 5, 6 }, { 5, 24 }, { 7, 60 } }, pace = 2.6, gone = true }),
				look(J, 8, -4),
			},
			["GEN 32:6"] = {
				one(J, "YoungMan", "messenger3", { 4, 24 }, { cue = "walk", path = { { 4, 6 }, { 11, -14 } }, pace = 3.4 }),
				one(J, "HerdA2", "messenger4", { 5, 25 }, { cue = "walk", path = { { 5, 6 }, { 13.4, -13.4 } }, pace = 3.4 }),
				look(J, 5, 6),
			},
			["GEN 32:7"] = { look(J, 12.6, -15.6) },
			["GEN 32:9"] = {
				cue("light", { light = "evening", fade = 4 }),
				go("jacob", { { 4, -2 } }, 1.4),
				look(J, 4, -2),
			},
		},
		before = {
			["GEN 32:3"] = scene(CAMP, "mahanaim", nil, "camp"),
		},
		beats = {
			[3] = steps(
				goal("The first band", { "bandone" }, {
					part("Call the goats", "do:bandgoats"),
					part("Call the cows", "do:bandherd"),
				}),
				goal("The first band", nil, { walkTo("Lead them east, along the brook", "bandone", J, Jabbok.BANDS[1], 6) }),
				cue("settle", { at = Jabbok.BANDS[1], room = 5 }),
				goal("The second band", { "bandtwo" }, {
					part("Call the sheep", "do:bandsheep"),
					part("Take the camels by their ropes", "do:bandcamels"),
				}),
				goal("The second band", nil, { walkTo("Lead them west, far from the first", "bandtwo", J, Jabbok.BANDS[2], 6) }),
				cue("settle", { at = Jabbok.BANDS[2], room = 5 }),
				pause(2),
				scene(PARTED, "mahanaim", nil, "hush")
			),
			[6] = steps(
				scene(PRESENT, "droves", "evening", "flock"),
				message("A present", "Five droves stand ready along the brook. Each must go over by itself, with a space before the next.", ADDED),
				goal("Five droves", { "droves" }, {
					part("Count the goats, the sheep, the camels and the cows, and send each on", "do:count4"),
					part("Count the asses, and take them yourself", "do:count5"),
				}),
				goal("The last drove", nil, { walkTo("Lead the asses to the ford, between the stone piles", "lastdrove", J, { 4, 4 }, 3.4) }),
				message("What to say", "If Esau asks whose these are, you are to say: They be thy servant Jacob's; it is a present sent unto my lord Esau (GEN 32:18).", ADDED),
				pause(5),
				cue("settle", { at = { 4, 9 }, room = 2 }),
				go("drove5", { { 4, 25 }, { 5, 84 } }, 1.8, { group = true, gone = true, apart = 0.8, wait = 1 }),
				look(J, 4, 24, 1.4, 6),
				message("Into the dusk", "Another servant takes the rope and goes on. You turn back to the camp for the night.", ADDED),
				pause(6)
			),
		},
	},

	s6_peniel = {
		place = "jabboknight",
		as = ME,
		wear = "own",
		land = J,
		dark = true,
		rise = true,
		light = "night",
		around = "hush",
		plain = true,
		show = { "jabbok_far" },
		cast = NIGHTFALL,
		when = {
			["GEN 32:22"] = { look(J, 4, 14, 0.5) },
			["GEN 32:24"] = { cue("look", { aside = 8, at = { 4, 7.4 }, high = 1.2, land = J, seconds = 4 }) },
			["GEN 32:26"] = { cue("light", { light = "dim", fade = 8 }) },
			["GEN 32:31"] = { go("jacob", { { 4, 21 } }, 0.9), look(J, 4, 8) },
		},
		before = {
			["GEN 32:24"] = scene(WATCH, "jabbokbank", "night", "hush"),
			["GEN 32:31"] = scene(SUNRISE, "jabbokbank", "dawn", "hush"),
		},
		beats = {
			[2] = steps(
				goal("Over the Jabbok", nil, { walkTo("Walk ahead through the ford, and let the family follow you", "farbank", J, { 6, 27 }, 5) }),
				cue("settle", { at = { 8, 36 }, room = 4 }),
				goal("The last of them", { "crossing" }, {
					part("Go back for the goats", "do:lastgoats"),
					part("Bring them over, and light a fire on the far side", "do:farfire"),
				}),
				cue("settle", { at = { 18, 32 }, room = 3 }),
				pause(2)
			),
			[6] = steps(
				look(J, 4, 18, 1.2, 10),
				message("He is limping", "He stayed behind alone, walking like any other man. He comes back halting upon his thigh (GEN 32:31).", ADDED),
				pause(7)
			),
		},
	},

	s7_meet = {
		place = "jabbokmeet",
		as = ME,
		wear = "own",
		land = J,
		dark = true,
		rise = true,
		around = "hush",
		plain = true,
		show = { "jabbok_far", "jabbok_host" },
		cast = ESAU,
		when = {
			["GEN 33:1"] = { look(J, 5, 72, 2), go("esau", { { 5, 64 } }, 1.2) },
			["GEN 33:2"] = { look(J, 4, 34) },
			["GEN 33:3"] = { go("jacob", { { 4, 55 } }, 0.8), cue("bow", { id = "jacob", times = 7 }), cue("look", { aside = 26, at = { 4, 54 }, high = 1, land = J, seconds = 3 }) },
			["GEN 33:4"] = { go("esau", { { 4.3, 55.7 } }, 4.5), cue("look", { aside = 26, at = { 4, 55 }, high = 1, land = J, seconds = 3 }) },
			["GEN 33:6"] = steps(near(1, 6, 12), look(J, 4, 46)),
			["GEN 33:7"] = steps(near(7, 15, 12), cue("bow", { id = "maid", times = 1 })),
			["GEN 33:8"] = { cue("bow", { id = "leah", times = 1 }), cue("bow", { id = "rachel", times = 1 }), look(J, 4.2, 55.4) },
			["GEN 33:16"] = {
				go("esau", { { 5, 66 }, { 5, 84 } }, 1.5, { group = true, gone = true, apart = 0.3 }),
				cue("hide", { set = "jabbok_host", fade = 6 }),
				look(J, 5, 66, 2),
			},
		},
		before = {
			["GEN 33:17"] = steps(cue("show", { set = "jabbok_house" }), scene(SUCCOTH, "succoth", nil, "flock")),
		},
		beats = {
			[4] = steps(
				goal("Booths for the cattle", { "booths" }, { Kit.all("Cut branches from the willow, and cover three booths", { "do:booth1", "do:booth2", "do:booth3" }) }),
				look(J, -54, 43, 1.5),
				pause(4)
			),
		},
	},
} :: { [string]: any }
