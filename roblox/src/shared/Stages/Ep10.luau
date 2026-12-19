--!strict
-- How episode 10 (GEN 24) is acted out. The player is an added camel driver, one
-- of "the men that were with him" (GEN 24:32). Rebekah draws all the water
-- herself (GEN 24:20): the player can only count her trips and hold the camels.

local Kit = require("../StageKit")
local Nahor = require("../Nahor")

local ADDED, PERIOD = Kit.ADDED, Kit.PERIOD
local says, one, with, flock, goal, part, walkTo, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.message
local ME = "the camel driver"
local B, N = "beersheba", "nahor"

local function cue(name: string, more: any?): any
	local made = { kind = "cue", cue = name, seconds = 0 }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end
local function name(i: number): string
	return string.format("camel%02d", i)
end
-- Ten camels (GEN 24:10), each where the list puts it.
local function camels(land: string, who: string, at: { { number } }, more: any?): { any }
	local list = {}
	for i, place in at do
		local extra = table.clone(more or {})
		if extra.file then
			extra.follow = i
		end
		list[i] = one(land, who, name(i), place, extra)
	end
	return list
end
local function row(x: number, z: number, dx: number, dz: number): { { number } }
	local at = {}
	for i = 1, 10 do
		at[i] = { x + i * dx, z + i * dz }
	end
	return at
end

-- Loading at Beer-sheba. The other drivers have done six already.
local YARD = { { 7, 13 }, { 11, 13 }, { 15, 13 }, { 19, 13 }, { 5, 19 }, { 9, 20 }, { 13, 19 }, { 17, 20 }, { 1, 17 }, { 1, 22 } }
local OATH = with(
	one(B, "Abraham", "abraham", { -7.4, -3.4 }, { face = { -4, 0 } }),
	one(B, "Servant", "servant", { -5.6, -2.4 }, { face = { -7.4, -3.4 } }),
	one(B, "Driver", "driver1", { 11.4, 17 }, { face = { 11, 13 }, says = says("These six are done. Those four are yours, and I wish you luck with the third.", "Ten camels! I have never been on a journey with ten.") }),
	one(B, "Driver2", "driver2", { 3.4, 14 }, { face = { 7, 13 }, says = says("Front knees first. Press on the rope, and be patient.", "Bags even on both sides, or it will walk like a drunk man.") }),
	one(B, "CampWoman", "woman1", { 8.4, 2 }, { face = { 8, 5 }, says = says("That cloth is the best we have. Keep it dry.") }),
	flock(B, "sheep", "sheepa", { 24, -20 }, 4)
)
for i, at in YARD do
	table.insert(OATH, one(B, if i <= 4 then "camel" else "camelkneelload", name(i), at, { face = { at[1] + (if i % 2 == 0 then 0.6 else -0.5), at[2] - 5 } }))
end

-- The road. The servant goes in front, the camels behind in a string.
local function road(from: { number }, path: { { number } }, behind: { { number } }, ...: string): { any }
	return with(
		one(N, "Servant", "servant", from, { path = path, pace = 1.9 }),
		one(N, "Driver", "driver1", { behind[2][1] + 1.6, behind[2][2] + 1 }, { follow = 2, pace = 1.7, says = says(...) }),
		camels(N, "camelload", behind, { file = true, pace = 1.7, face = path[1] })
	)
end
local SHADE, NIGHT = Nahor.SHADE, Nahor.NIGHT
local DAY = road({ -72, 42 }, { { -62, 36 }, { -54, 30 }, { SHADE[1] + 4, SHADE[2] + 5 } }, row(-77, 46, 0, 2.5), "My mouth is full of sand.", "They can go for days without drinking. I cannot.")
local STARS = road({ -48, 4 }, { { -46, -8 }, { NIGHT[1] + 2.4, NIGHT[2] - 1 } }, row(-53, 10, -1, 2.3), "Cooler now. This is the way to travel.", "Keep the bright one over your right hand. That is what my father taught me.")

-- By the well, at evening (GEN 24:11).
local WELLSIDE = { { 2, 17 }, { -1.4, 13 }, { -5, 18 }, { -7, 28 }, { -2, 22 }, { -7, 23 }, { -12, 19 }, { -15, 13 }, { -12, 25 }, { -17, 22 } }
local GATE, TROUGH, WELL = { 43, 3 }, { 7.6, 10.8 }, { 11.6, 8.6 }
local function wellside(who: string): { any }
	local list = with(
		one(N, "Servant", "servant", { 1, 9 }, { face = { 14, 8 } }),
		one(N, "Driver", "driver1", { -7, 10.6 }, { face = { 4, 12 }, says = says("Kneel, kneel, you old tent pole.", "Is there a trough? There is. But who will fill it for ten camels?") }),
		one(N, "Driver2", "driver2", { -9.6, 21 }, { face = { -5, 18 }, says = says("Look at them, staring at the water.") })
	)
	for i, at in WELLSIDE do
		table.insert(list, one(N, if i <= 3 then who else "camelkneelload", name(i), at, { face = { 7, 12 } }))
	end
	return list
end
local COMING = with(
	wellside("camelload"),
	one(N, "Damsel2", "draw1", { 40, 5 }, { path = { { 22, 7 }, { 17, 10.4 } }, pace = 1.3, face = { 14, 8 } }),
	one(N, "Damsel", "draw2", { 43, 6 }, { path = { { 24, 5 }, { 16.8, 5.4 } }, pace = 1.3, face = { 14, 8 } })
)
local KNELT = wellside("camelkneelload")
table.insert(KNELT, one(N, "Damsel2", "draw1", { 17, 10.4 }, { face = { 14, 8 } }))
table.insert(KNELT, one(N, "Damsel", "draw2", { 16.8, 5.4 }, { face = { 14, 8 } }))

-- In Bethuel's yard, and the morning after.
local Y = Nahor.YARD
local HOUSEHOLD = {
	one(N, "Servant", "servant", { Y[1] - 1.6, Y[2] - 5.4 }, { face = { Y[1], Y[2] - 8 } }),
	one(N, "Laban", "laban", { Y[1] + 1.8, Y[2] - 6.4 }, { face = { Y[1] - 1.4, Y[2] - 5 } }),
	one(N, "Bethuel", "bethuel", { Y[1] + 0.2, Y[2] - 8 }, { face = { Y[1] - 1, Y[2] - 5 } }),
	one(N, "HerMother", "mother", { Y[1] - 3.6, Y[2] - 7.6 }, { face = { Y[1], Y[2] - 5 } }),
	one(N, "Rebekah", "rebekah", { Y[1] - 4.6, Y[2] - 6.4 }, { face = { Y[1], Y[2] - 5 } }),
}
local BYRE = { { 27, -56 }, { 25, -61 }, { 24.4, -65.4 }, { 28.4, -63 } }
local YARDFUL = with(
	HOUSEHOLD,
	one(N, "Driver", "driver1", { 30.6, -59.6 }, { face = { 27, -57 }, says = says("Straw, water, a roof. I could live here.", "Did you count her trips? I lost count.") }),
	one(N, "Damsel2", "draw1", { 41.6, -59.4 }, { face = { 43, -57 }, says = says("Take what you need. There is more.") })
)
for i, at in BYRE do
	table.insert(YARDFUL, one(N, "camelkneelload", name(i), at, { face = { at[1] + 4, at[2] + 1 } }))
end
local LEAVING = with(
	HOUSEHOLD,
	one(N, "Nurse", "nurse", { Y[1] - 5.8, Y[2] - 5.4 }, { face = { Y[1], Y[2] } }),
	one(N, "Damsel", "draw2", { Y[1] - 6.8, Y[2] - 6.6 }, { face = { Y[1], Y[2] } }),
	one(N, "Driver", "driver1", { 30.6, -56 }, { face = { 34, -50 }, says = says("One night! I had only just got warm.") })
)
for i, at in BYRE do
	table.insert(LEAVING, one(N, if i == 1 then "camelkneel" else "camelkneelload", name(i), at, { face = { at[1] + 4, at[2] + 1 } }))
end

-- The way back: Rebekah on the first camel, then her nurse and her damsels.
local function riding(land: string, at: { { number } }, face: { number }, follow: boolean): { any }
	local list = camels(land, "camelload", at, { file = if follow then true else nil, pace = 1.7, face = face })
	list[1].who, list[2].who, list[3].who = "camelrebekah", "cameldamsel", "cameldamsel"
	return list
end
local HOMEWARD = with(
	one(N, "Servant", "servant", { -54, 12 }, { path = { { -60, 22 }, { -64, 31 }, { -67, 39 } }, pace = 1.9 }),
	one(N, "Driver", "driver1", { -46, 10 }, { follow = 2, pace = 1.7, says = says("She has not asked to turn back. Not once.", "How will we tell them about the well? Nobody will believe it.") }),
	riding(N, row(-50, 6, 1.2, -2.5), { -55, 16 }, true)
)
local FIELD = with(
	one(B, "Servant", "servant", { 55, -41 }, { path = { { 50.6, -34 } }, pace = 1.8 }),
	one(B, "IsaacMan", "isaac", { 40, -10 }, { path = { { 47, -8 }, { 50, -14 }, { 43, -17 }, { 39, -11 } }, loop = true, pace = 0.8 }),
	riding(B, row(60, -46, 1.2, -2.6), { 54, -38 }, true)
)
local TENT = with(
	one(B, "Servant", "servant", { 0, -5 }, { face = { -8, -5 } }),
	one(B, "IsaacMan", "isaac", { -4.6, -3 }, { path = { { -7.4, -5 } }, pace = 0.9 }),
	one(B, "RebekahVail", "rebekah", { -3.6, -1.8 }, { path = { { -6.6, -3.8 } }, pace = 0.9 }),
	one(B, "Nurse", "nurse", { -2, 4 }, { face = { -8, -3 }, says = says("I have known her since she was born. Look how straight she stands.") }),
	one(B, "Driver", "driver1", { 10, 8 }, { face = { 7, 5 }, says = says("Home. And nothing lost, not even the stubborn one.") }),
	camels(B, "camelkneelload", { { 12, 10 }, { 2.4, 5 }, { 7, 6 }, { 11, 14 }, { 7, 15 }, { 3, 13 }, { 15, 11 }, { 16, 16 }, { 12, 19 }, { 7, 20 } }, { face = { -8, -2 } })
)

local function steps(...: { any }): { any }
	local list = {}
	for _, some in { ... } do
		for _, step in if some.kind then { some } else some do
			table.insert(list, step)
		end
	end
	return list
end
-- The screen goes dark, and it is another place or another hour.
local function scene(cast: { any }, place: string, light: string?, around: string): { any }
	return {
		cue("sleep", { seconds = 2.5 }),
		cue("people", { cast = cast, afresh = true }),
		{ kind = "travel", place = place },
		cue("light", { light = light, fade = 0.5, seconds = 0.6 }),
		cue("around", { around = around }),
		cue("wake", { seconds = 2.5 }),
	}
end

return {
	s1_oath = {
		place = "beerfeast",
		as = ME,
		wear = "own",
		land = B,
		dark = true,
		rise = true,
		around = "flock",
		plain = true,
		show = { "beersheba_tents", "beersheba_loads" },
		cast = OATH,
		when = {
			["GEN 24:1"] = { { cue = "look", aside = 14, at = { -6.6, -3 }, high = 1.3, land = B, seconds = 2.5 } },
		},
		beats = {
			[2] = steps(
				goal("Ten camels", { "camels" }, {
					Kit.all("Make the last four camels kneel", { "do:kneel1", "do:kneel2", "do:kneel3", "do:kneel4" }),
					Kit.all("Carry each load across and tie it on", { "do:pack1", "do:pack2", "do:pack3", "do:pack4" }),
				}),
				{ kind = "pause", seconds = 4 },
				cue("sleep", { seconds = 3 })
			),
		},
	},

	s2_well = {
		place = "desertroad",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "hush",
		plain = true,
		cast = DAY,
		when = {
			["GEN 24:12"] = { { cue = "look", aside = 12, at = { 1, 9 }, high = 1.4, land = N, seconds = 2 } },
			["GEN 24:15"] = {
				one(N, "RebekahPitcher", "rebekah", { 40, 4 }, { cue = "walk", path = { { 26, 6 }, { 8.6, 5.6 } }, pace = 2.6 }),
				{ cue = "look", aside = 10, at = { 30, 5 }, high = 1.2, land = N, seconds = 3 },
			},
			["GEN 24:16"] = { { cue = "go", id = "rebekah", path = { WELL, { 8, 7 } }, pace = 1.6 } },
			["GEN 24:17"] = { { cue = "go", id = "servant", path = { { 6.4, 8 } }, pace = 2.8 } },
			["GEN 24:18"] = { { cue = "look", aside = 12, at = { 7.2, 7.6 }, high = 1.3, land = N, seconds = 2 } },
			["GEN 24:20"] = {
				{ cue = "go", id = "rebekah", path = { TROUGH, WELL }, loop = true, pace = 2.4 },
				{ cue = "go", id = "servant", path = { { 3.4, 7.4 } }, pace = 1.4, wait = 1 },
			},
			["GEN 24:22"] = {
				{ cue = "change", id = "rebekah", who = "Rebekah" },
				{ cue = "go", id = "rebekah", path = { { 6.4, 9 } }, pace = 1.6 },
				{ cue = "go", id = "servant", path = { { 5, 8.6 } }, pace = 1.4 },
				{ cue = "look", aside = 12, at = { 5.8, 8.8 }, high = 1.3, land = N, seconds = 2 },
			},
		},
		beats = {
			[2] = steps(
				message("The long road", "The camels come after you in a string, one behind another, over the same ground you walk.", ADDED),
				goal("Through the heat", { "shade" }, {
					walkTo("Lead the string to the shade of the tall rocks", "shade", N, SHADE, 6),
					part("Share out the water", "do:waterskin"),
					part("Tie the loose saddle rope", "do:tighten"),
				}),
				{ kind = "pause", seconds = 3 },
				scene(STARS, "desertnight", "night", "camp"),
				message("By night", "When it is cool you go on. Stones stand along the way, and the stars do the rest.", PERIOD),
				goal("By the stars", nil, { walkTo("Follow the standing stones to the resting place", "nightrest", N, NIGHT, 5) }),
				cue("show", { set = "nahor_nightfire", fade = 1, seconds = 1 }),
				{ kind = "pause", seconds = 5 },
				scene(COMING, "nahorwell", "evening", "flock"),
				cue("hide", { set = "nahor_nightfire" })
			),
			[4] = steps(
				goal("Without the city", { "kneel" }, {
					Kit.all("Make the last three camels kneel", { "do:kneela", "do:kneelb", "do:kneelc" }),
				}),
				cue("people", { cast = KNELT }),
				{ kind = "pause", seconds = 2 }
			),
			[7] = steps(
				(function()
					local trips = {}
					for n = 1, 10 do
						trips[n] = "turn:" .. n
					end
					local made = goal("Ten thirsty camels", { "steady" }, {
						Kit.all("Hold the camels back from the trough", { "do:steady1", "do:steady2" }),
						Kit.all("Count her trips to the well", trips),
					})
					made.turn = { land = N, x = 2, z = 13, r = 16, need = 10, every = 4.1, event = "turn:" }
					return made
				end)(),
				message("And again", "You stop counting, but she does not stop. Back and forth she runs, until every camel has had enough.", ADDED),
				{ kind = "pause", seconds = 6 }
			),
		},
	},

	s3_house = {
		place = "nahorwell",
		stay = true,
		as = ME,
		wear = "own",
		land = N,
		light = "evening",
		around = "flock",
		plain = true,
		cast = with(KNELT, one(N, "Rebekah", "rebekah", { 6.4, 9 }, { face = { 5, 8.6 } })),
		when = {
			["GEN 24:28"] = {
				{ cue = "go", id = "rebekah", path = { { 24, 6 }, { 42, 3 } }, pace = 3, gone = true },
				{ cue = "look", aside = 10, at = { 26, 5 }, high = 1.2, land = N, seconds = 3 },
			},
			["GEN 24:29"] = { one(N, "Laban", "laban", { 40, 3 }, { cue = "walk", path = { { 24, 6 }, { 7, 8 } }, pace = 3 }) },
			["GEN 24:31"] = { { cue = "look", aside = 12, at = { 6, 8.2 }, high = 1.4, land = N, seconds = 2 } },
			["GEN 24:34"] = { { cue = "look", aside = 10, at = { Y[1], Y[2] - 6 }, high = 1.3, land = N, seconds = 2 } },
			["GEN 24:53"] = { { cue = "show", set = "nahor_gifts", fade = 1 } },
			["GEN 24:58"] = { { cue = "look", aside = 12, at = { Y[1] - 4.6, Y[2] - 6.4 }, high = 1.3, land = N, seconds = 2 } },
			["GEN 24:61"] = {
				{ cue = "change", id = "camel01", who = "camelrebekah" },
				{ cue = "go", id = "rebekah", path = { { Y[1] - 6, Y[2] + 1 } }, pace = 2, gone = true },
			},
		},
		before = {
			["GEN 24:32"] = steps(scene(YARDFUL, "labanyard", "evening", "camp"), cue("show", { set = "nahor_lamps" })),
			["GEN 24:54"] = steps({ kind = "pause", seconds = 2 }),
			["GEN 24:55"] = steps(scene(LEAVING, "labanmorning", nil, "flock"), cue("hide", { set = "nahor_lamps" })),
		},
		beats = {
			[2] = steps(
				goal("Room for the camels", { "yard" }, {
					Kit.all("Take the loads off two camels", { "do:ungird1", "do:ungird2" }),
					Kit.all("Fill both mangers with straw", { "do:manger1", "do:manger2" }),
					part("Fetch water for the men's feet", "do:basin"),
				}),
				cue("light", { light = "night", fade = 4, seconds = 2 })
			),
		},
	},

	s4_isaac = {
		place = "desertback",
		as = ME,
		wear = "own",
		land = N,
		dark = true,
		rise = true,
		around = "hush",
		plain = true,
		show = { "beersheba_tents" },
		cast = HOMEWARD,
		when = {
			["GEN 24:63"] = { { cue = "look", aside = 10, at = { 46, -12 }, high = 1.3, land = B, seconds = 3 } },
			["GEN 24:64"] = {
				{ cue = "change", id = "camel01", who = "camel" },
				one(B, "Rebekah", "rebekah", { 58, -40 }, { cue = "walk", path = { { 56.4, -34.6 } }, pace = 1.4 }),
			},
			["GEN 24:65"] = { { cue = "change", id = "rebekah", who = "RebekahVail" } },
			["GEN 24:66"] = {
				{ cue = "go", id = "isaac", path = { { 51.4, -31 } }, pace = 1.6 },
				{ cue = "go", id = "servant", path = { { 49.8, -32 } }, pace = 1.4 },
				{ cue = "look", aside = 12, at = { 52, -32 }, high = 1.3, land = B, seconds = 3 },
			},
		},
		before = {
			["GEN 24:67"] = scene(TENT, "beertent", "evening", "camp"),
		},
		beats = {
			[1] = steps(
				message("Rebekah's camel", "You are given its rope. Behind it ride her nurse and the young women who serve her.", ADDED),
				goal("The way back", nil, { walkTo("Lead Rebekah's camel back along the desert road", "wayback", N, { -66, 38 }, 6) }),
				scene(FIELD, "beerfield", "evening", "flock"),
				goal("The south country", nil, { walkTo("Lead her camel down to the edge of the field", "fieldside", B, { 54, -37 }, 5) })
			),
			[3] = steps(
				goal("Journey's end", { "unload" }, { Kit.all("Take the last loads off the camels", { "do:unload1", "do:unload2" }) }),
				cue("show", { set = "beersheba_fire", fade = 1, seconds = 1 }),
				{ kind = "pause", seconds = 6 },
				cue("sleep", { seconds = 4 })
			),
		},
	},
} :: { [string]: any }
