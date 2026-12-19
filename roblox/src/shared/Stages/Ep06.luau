--!strict
-- How episode 6 (GEN 11:1-9) is acted out. The player and everyone they meet are
-- added people: none is named, none is told anything by God, and nothing they do
-- changes what the text records. The builders never hear GEN 11:6-7. Confused
-- speech is drawn as plain shapes, never as a real language.

local Shinar = require("../Shinar")

local ADDED = "Gameplay addition"
local PERIOD = "Creative reconstruction"
local LAND = "shinar"
local GROUND, FIRST, SECOND = Shinar.FLAT, Shinar.TERRACES[1], Shinar.TERRACES[2]
local ME = "the brick-maker"

local function near(at: { number }, r: number): any
	return { x = at[1], z = at[2], y = at[3], r = r, land = LAND }
end
local function says(...: string): { any }
	local lines = {}
	for _, text in { ... } do
		table.insert(lines, { text = text, label = PERIOD })
	end
	return lines
end
local function one(who: string, id: string, at: { number }, more: any?): any
	local made = { who = who, id = id, land = LAND, at = at }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end

local PARENT = one("Parent", "parent", { -11, 37.6 }, { face = { -6, 30 }, tongue = 0, says = says("There is bread by the oven. Come back before dark.", "Your hands are all clay again!") })
local SIBLING = one("Sibling", "sibling", { -13.4, 37.4 }, { face = { -6, 30 }, tongue = 0, says = says("Can I come to the yard with you?", "I counted the goats. All four!") })
-- The same two when everyone else has become strange to them (GEN 11:7).
local CALLING = {
	one("Parent", "parent", { -11, 37.6 }, { face = { -6, 30 }, tongue = 0, says = says("Over here! Over here!") }),
	one("Sibling", "sibling", { -13.4, 37.4 }, { face = { -6, 30 }, tongue = 0, says = says("Why does everyone talk so strangely?") }),
}
local function goats(follow: boolean): { any }
	local list = {}
	for i = 1, 4 do
		list[i] = one("goat", "goat" .. i, { -22 + i % 2 * 2.2, 42 + i * 1.6 }, { graze = true, follow = if follow then i + 2 else nil })
	end
	return list
end
local function with(...: any): { any }
	local all = {}
	for _, list in { ... } do
		if list.who then
			table.insert(all, list)
		else
			for _, it in list do
				table.insert(all, it)
			end
		end
	end
	return all
end

local TOWN = {
	one("Trader", "trader", { 3, 34 }, { face = { -2, 32 }, tongue = 1, says = says("Barley for a jar of oil! A fair trade, neighbour!", "Dates! Sweet dates from the river!") }),
	one("Weaver", "weaver", { -3, 24 }, { face = { -3, 28 }, tongue = 2, says = says("This blue will stay blue for ten summers.", "Hold this thread a moment, would you?") }),
	one("Potter", "potter", { 10, 27 }, { face = { 6, 30 }, tongue = 3, says = says("Careful, those pots are still wet.", "A good jar keeps water cool all day.") }),
	one("Child1", "child1", { -14, 28 }, { path = { { -8, 26 }, { -5, 31 }, { -14, 31 } }, loop = true, pace = 2.4, tongue = 4, says = says("Catch me if you can!") }),
	one("Child2", "child2", { -16, 30 }, { path = { { -14, 28 }, { -8, 27 }, { -6, 32 } }, loop = true, pace = 2.3, tongue = 4, says = says("You run like an old goat!") }),
}
local YARD = {
	one("Builder1", "yard1", { -42, 9 }, { path = { { -39, 12 }, { -33, 4 }, { -42, 9 } }, loop = true, pace = 1, tongue = 1, says = says("More straw, or they will crack as they dry.") }),
	one("Builder2", "yard2", { -25, -1 }, { face = { -22, -4 }, tongue = 2, says = says("Fired brick is as good as stone. Who needs stone?") }),
	one("Builder5", "yard3", { -13, -10 }, { face = { -9, -11 }, tongue = 3, says = says("Slime on the hands never washes off. Believe me.") }),
}
-- The builders' talk keeps to what GEN 11:4 tells of their hearts.
local TOWERMEN = {
	one("Builder1", "tower1", { -16, -14 }, { path = { { -6, -16.7, 1.6 }, { 15, -16.7, FIRST }, { 17, -19.5, FIRST }, { -2, -19.6, FIRST }, { 17, -19.5, FIRST }, { 15, -16.7, FIRST }, { -6, -16.7, 1.6 }, { -16, -14 } }, loop = true, pace = 1.3, tongue = 1, says = says("They will talk of us in every land there is!") }),
	one("Builder2", "tower2", { 0, -20.6, FIRST }, { face = { 4, -20, FIRST }, tongue = 2, says = says("Straight, now. Nobody will ever forget who built this.") }),
	one("Builder3", "tower3", { 29, -21, FIRST }, { face = { 20, -22 }, tongue = 3, says = says("One city, with all of us in it. Why would anyone leave?") }),
	one("Builder4", "tower4", { -6, -10 }, { face = { -9, -14 }, tongue = 4, says = says("Bricks! More bricks for the top!") }),
}
local HIGH = {
	one("Builder5", "high1", { 15.4, -25, SECOND }, { face = { 18, -22 }, tongue = 5, says = says("Hand me the next brick. No, the flat one.", "Look how small the houses are from here!") }),
	one("Builder3", "high2", { 22, -27, SECOND }, { face = { 18, -26 }, tongue = 6, says = says("Higher! Mark the next course.") }),
}
local STANDING = { "shinar_city", "shinar_tower1", "shinar_tower2", "shinar_tower3", "shinar_ladder" }
local COURSES = { "yard", "kiln", "tar", "course1", "course2", "course3" }

local function course(n: number, title: string, text: string): any
	return {
		kind = "goal",
		title = title,
		label = ADDED,
		work = { "course" .. n },
		parts = {
			{ text = "Spread slime along the marked course" .. text, label = ADDED, events = { "do:c" .. n .. "a" } },
			{ text = "Set burned bricks into it", label = ADDED, events = { "do:c" .. n .. "b" } },
		},
	}
end
-- Groups going off every way (GEN 11:8).
local LEAVING = {
	one("Builder1", "west1", { -30, 20 }, { path = { { -46, 60 } }, gone = true, pace = 1, tongue = 1, says = says("This way! Bring the jars!") }),
	one("Weaver", "west2", { -28, 22 }, { path = { { -44, 62 } }, gone = true, pace = 1, tongue = 1 }),
	one("Builder3", "north1", { -30, -10 }, { path = { { -40, -70 } }, gone = true, pace = 1.1, tongue = 3, says = says("Keep together. Do not look back.") }),
	one("Potter", "north2", { -28, -8 }, { path = { { -38, -70 } }, gone = true, pace = 1.1, tongue = 3 }),
	one("Trader", "east1", { 40, 0 }, { path = { { 76, -30 } }, gone = true, pace = 1, tongue = 2, says = says("Come, come, before the heat.") }),
	one("Builder5", "east2", { 41, 3 }, { path = { { 76, -27 } }, gone = true, pace = 1, tongue = 2 }),
	one("Builder2", "south1", { 10, 48 }, { path = { { 20, 76 } }, gone = true, pace = 1.1, tongue = 5, says = says("Is everyone here? Count again.") }),
	one("Child1", "south2", { 12, 48 }, { path = { { 22, 76 } }, gone = true, pace = 1.1, tongue = 5 }),
}
-- The same groups gathered, before they set out.
local GATHERED = {}
for i, it in LEAVING do
	GATHERED[i] = one(it.who, it.id, it.at, { tongue = it.tongue, says = it.says })
end
local FAMILY = with(
	one("Parent", "parent", { -11, 37.6 }, { follow = 1, tongue = 0, says = says("Stay close. We still have each other.") }),
	one("Sibling", "sibling", { -13.4, 37.4 }, { follow = 2, tongue = 0, says = says("Where is everyone going?", "Will we come back?") }),
	goats(true)
)

return {
	s1_plain = {
		place = "shinar",
		as = ME,
		wear = "own",
		land = LAND,
		dark = true,
		around = "work",
		done = {},
		cast = with(PARENT, SIBLING, TOWN, goats(false)),
		beats = {
			[3] = {
				{ kind = "cue", cue = "wake", seconds = 3 },
				{ kind = "message", title = "The plain", text = "You make bricks here by the river, with your family. There is clay everywhere, and hardly a stone.", label = PERIOD },
			},
			[4] = {
				{
					kind = "goal",
					title = "Neighbours",
					label = ADDED,
					parts = {
						{ text = "Go near your neighbours and listen", label = ADDED, events = { "near:trader" }, near = near({ 3, 34 }, 3.5) },
						{ text = "Stop by the weaver", label = ADDED, events = { "near:weaver" }, near = near({ -3, 24 }, 3.5) },
						{ text = "See the potter's jars", label = ADDED, events = { "near:potter" }, near = near({ 10, 27 }, 3.5) },
					},
				},
			},
		},
	},

	s2_brick = {
		place = "yard",
		as = ME,
		wear = "own",
		land = LAND,
		around = "work",
		done = {},
		cast = with(PARENT, SIBLING, TOWN, YARD, goats(false)),
		beats = {
			[2] = {
				{
					kind = "goal",
					title = "The brick yard",
					label = ADDED,
					work = { "yard" },
					parts = {
						{ text = "Bring clay from the pit to the mixing pit", label = ADDED, events = { "do:mixclay" } },
						{ text = "Bring water from the river bank", label = ADDED, events = { "do:mixwater" } },
						{ text = "Bring chopped straw", label = ADDED, events = { "do:mixstraw" } },
					},
				},
				{
					kind = "goal",
					title = "Make and burn",
					label = ADDED,
					work = { "kiln" },
					parts = {
						{ text = "Press the clay into the wooden mould", label = ADDED, events = { "do:mould" } },
						{ text = "Stack dry bricks in the kiln", label = ADDED, events = { "do:stack" } },
						{ text = "Feed the fire until it roars", label = ADDED, events = { "do:fire" } },
						{ text = "Test the finished bricks", label = ADDED, events = { "do:knock" } },
					},
				},
				{
					kind = "goal",
					title = "Slime for the walls",
					label = ADDED,
					work = { "tar" },
					parts = {
						{ text = "Fill a jar at the black pit in the east", label = ADDED, events = { "near:tar" }, near = near(Shinar.TAR, 5) },
						{ text = "Pour it into the great jar by the kiln", label = ADDED, events = { "do:tarvat" } },
					},
				},
			},
		},
	},

	s3_tower = {
		place = "towerfoot",
		as = ME,
		wear = "own",
		land = LAND,
		dark = true,
		rise = true,
		around = "city",
		done = { "yard", "kiln", "tar" },
		show = { "shinar_city" },
		cast = with(PARENT, SIBLING, TOWN, YARD),
		beats = {
			[2] = {
				-- It rises only after GEN 11:4 is read.
				{ kind = "cue", cue = "show", set = "shinar_tower1", seconds = 0 },
				{ kind = "cue", cue = "people", cast = with(PARENT, SIBLING, TOWN, TOWERMEN), seconds = 0 },
				{ kind = "cue", cue = "wake", seconds = 3 },
				course(1, "The first step", ", up the ramp"),
				{ kind = "cue", cue = "show", set = "shinar_tower2", seconds = 0 },
				{ kind = "cue", cue = "show", set = "shinar_ladder", seconds = 0 },
				{ kind = "travel", place = "terrace" },
				{ kind = "message", title = "Higher", text = "Time has passed, and the second step is up. A ladder leans on its south side.", label = ADDED },
				course(2, "The second step", ", up the ladder"),
				{ kind = "cue", cue = "show", set = "shinar_tower3", seconds = 0 },
				{ kind = "cue", cue = "people", cast = with(PARENT, SIBLING, TOWN, TOWERMEN, HIGH), seconds = 0 },
				{ kind = "travel", place = "towerledge" },
				{ kind = "message", title = "Higher still", text = "The third step is not finished. Great blocks climb its east side. Jump from one to the next.", label = ADDED },
				course(3, "The top", ", at the very top"),
			},
		},
	},

	s4_came_down = {
		place = "towerledge",
		dark = true,
		rise = true,
		as = ME,
		wear = "own",
		land = LAND,
		around = "city",
		done = COURSES,
		show = STANDING,
		plain = true, -- the player, a builder, does not hear GEN 11:6-7: no light comes with it
		cast = with(PARENT, SIBLING, TOWN, TOWERMEN, HIGH),
		beats = {
			[2] = {
				{ kind = "cue", cue = "still", on = true, seconds = 0 },
				{ kind = "cue", cue = "around", around = "none", seconds = 0 },
				{ kind = "cue", cue = "light", light = "shadow", fade = 3, seconds = 7 },
				{ kind = "cue", cue = "light", fade = 3, seconds = 2 },
				{ kind = "cue", cue = "around", around = "city", seconds = 0 },
				{ kind = "cue", cue = "still", seconds = 2 },
			},
		},
	},

	s5_confounded = {
		place = "towerledge",
		stay = true,
		as = ME,
		wear = "own",
		land = LAND,
		around = "city",
		confused = true,
		done = COURSES,
		show = { "shinar_city", "shinar_tower1", "shinar_tower2", "shinar_tower3", "shinar_ladder", "shinar_muddle", "shinar_cloth" },
		cast = with(CALLING, TOWN, TOWERMEN, HIGH, goats(false)),
		beats = {
			[1] = {
				{ kind = "message", title = "What did they say?", text = "The builder beside you is still talking, but not one word of it means anything.", label = ADDED },
				{ kind = "pause", seconds = 6 },
				{ kind = "cue", cue = "hide", set = "shinar_ladder", fade = 0.6, sound = "groan", seconds = 1 },
				{ kind = "message", title = "The ladder", text = "Somebody has pulled the ladder away. You call down, and they only stare.", label = ADDED },
				{ kind = "pause", seconds = 5 },
			},
			[3] = {
				{
					kind = "goal",
					title = "Find your family",
					label = ADDED,
					parts = {
						{ text = "Go down the scaffold on the west side", label = ADDED, events = { "near:scaffold" }, near = near({ 0.5, -45.5, FIRST }, 3.5) },
						{ text = "Follow the ramp to the ground", label = ADDED, events = { "near:ground" }, near = near({ -10, -15, GROUND }, 6) },
					},
				},
				{ kind = "message", title = "No one can tell you the way", text = "Look for what you know: the blue and yellow cloth your family wove.", label = ADDED },
				{
					kind = "goal",
					title = "Find your family",
					label = ADDED,
					parts = {
						{ text = "Find the blue and yellow cloth, south of the tower", label = ADDED, events = { "near:cloth" }, near = near({ 2, 30 }, 5) },
					},
				},
				{ kind = "cue", cue = "hear", sound = "bleat", seconds = 0.5 },
				{ kind = "message", title = "Goats", text = "You know that bleating. It comes from the south-west, near a blue doorway.", label = ADDED },
				{
					kind = "goal",
					title = "Find your family",
					label = ADDED,
					parts = {
						{ text = "Come to the blue doorway", label = ADDED, events = { "near:family" }, near = near({ -12, 37 }, 6) },
					},
				},
				{ kind = "cue", cue = "walk", seconds = 5, who = "Parent", id = "parent", land = LAND, at = { -11, 37.6 }, tongue = 0, says = says("There you are! I can understand you. Oh, I can understand you!") },
			},
		},
	},

	s6_scattered = {
		place = "city",
		stay = true,
		as = ME,
		wear = "own",
		land = LAND,
		light = "evening",
		around = "hush",
		confused = true,
		done = COURSES,
		show = { "shinar_city", "shinar_tower1", "shinar_tower2", "shinar_tower3", "shinar_muddle", "shinar_cloth" },
		cast = with(GATHERED, FAMILY),
		beats = {
			[3] = {
				{ kind = "cue", cue = "people", cast = with(LEAVING, FAMILY), seconds = 0 },
				{
					kind = "goal",
					title = "Away from the city",
					label = ADDED,
					parts = {
						{ text = "Lead your family and the goats to the ridge, south-east", label = ADDED, events = { "near:ridge" }, near = near(Shinar.RIDGE, 7) },
					},
				},
				{ kind = "cue", cue = "look", at = Shinar.TOWER, high = 8, land = LAND, seconds = 3 },
				{ kind = "message", title = "The tower", text = "No one is working on it now.", label = ADDED },
				{ kind = "cue", cue = "light", light = "sunset", fade = 5, seconds = 6 },
				{ kind = "cue", cue = "sleep", seconds = 4 },
			},
		},
	},
} :: { [string]: any }
