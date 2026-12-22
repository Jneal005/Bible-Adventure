--!strict
-- How each episode is acted out. The episode files (Episodes/) hold the verses
-- and say what happens; this says how the game does it, beat by beat. Verses are
-- shown in order by themselves, so only the other beats need a line here.
--
-- Steps: goal (wait for the player), cue (something to see or hear), message,
-- naming, pause, choice (one thing to say or do), wear (what the player has on),
-- bound (a line that cannot be crossed, or none from now on),
-- hold (the player stands still and can only look, as in a cutaway).
-- Every word has a content label. Places are metres from the garden's middle, or
-- from the field's with land = "field".

local Eden = require("./Eden")
local Field = require("./Field")
local Naming = require("./Naming")
local NewLand = require("./NewLand")
local PictureBook = require("./PictureBook")

export type Part = {
	text: string,
	label: string,
	events: { string }?, -- any of these, "need" of them
	like: string?, -- or any events that match this pattern
	need: number?,
	near: { x: number, z: number, r: number, land: string? }?, -- sends its event when the player is there
}
export type Actor = { who: string, at: { number }, face: { number }, land: string? }
export type Step = { [string]: any }
export type Scene = {
	place: string?, -- where the scene begins (Travel)
	dark: boolean?, -- begins on a black screen
	rise: boolean?, -- and it grows light before the first verse; otherwise a "wake" does it
	hold: boolean?, -- the player stands still and can only look
	stay: boolean?, -- goes on from where the player is; "place" is only for coming back later
	wear: string?, -- a Costume outfit; nothing means "unseen", through Adam's own eyes
	tool: string?, -- in the player's hand
	witness: string?, -- GEN 1: "still" or "free"; nobody is there, only a view
	world: string?, -- what has been made when the scene begins (NewLand.STATES)
	when: { [string]: any }?, -- what follows a verse: a new state of the world, or somewhere to look
	before: { [string]: { Step } }?, -- steps taken just before a verse, as when a passage moves to another place
	see: { number }?, -- where the eyes turn when it begins
	light: string?, -- the colour of the day (see Mood)
	cast: { string | Actor }?, -- who is there from the start (see Cast)
	found: { string }?, -- verses read out in the world during a goal, not in the story window
	beats: { [number]: { Step } }, -- by the beat's place in the scene
	later: { [number]: string }?, -- beats not acted out yet, and why
	-- For Genesis 4 onward (client Act, Troupe and Sets; server Works):
	as: string?, -- who the player is; nothing means Adam
	change: { [string]: any }?, -- what is different about the player's own look: unshod, hand
	small: number?, -- how tall the player stands beside the rest, for a child
	replies: { [string]: number }?, -- the word of a verse from which the player speaks
	land: string?, -- what "see" is measured in
	show: { string }?, -- scenery that is there, by land and name
	done: { string }?, -- groups of work already finished; everything else is not
	weather: string?, -- "rain" or "heavy"
	around: string?, -- what is heard all round (Sounds.AROUND)
	close: boolean?, -- a lower, nearer view
	crowds: { any }?, -- great companies (Crowd, client Crowds)
	pillar: any, -- of cloud or of fire (Pillar)
	thirst: any, -- how much water is left (Thirst)
	sea: any, -- how far open it stands (Sea)
	bound: any, -- a line the player cannot cross (Bounds)
	lurk: any, -- the dark shape of GEN 4:7
	plain: boolean?, -- no light when God speaks: the player does not hear it
	confused: boolean?, -- nobody but your own is understood (GEN 11:7)
}

local ADDED = "Gameplay addition"
local Stage = {}

-- Everything a cue can do: Story.client, then the newer ones in Act.
Stage.CUES = {}
for name in string.gmatch("wake sleep bring look offer world day days near belly sunset alone "
	.. "still walk go follow settle face bow people confuse show hide swap light weather shake crowd pillar sea thirst bite fall great around hear wither move change map ahead tally picture", "%a+") do
	Stage.CUES[name] = true
end

-- Beside the tree of knowledge, where GEN 3:1-7 is watched from.
Stage.WATCH = { 4.2, -4.2 }
local WOMAN = { 7.5, -6.6 }
local HEAD = { 6.1, -7.3 } -- about where the serpent's head hangs
local BY_TREE = {
	{ who = "Woman", at = WOMAN, face = { 5.4, -6.3 } },
	{ who = "SerpentTree", at = Eden.KNOWLEDGE, face = { 6.1, -5 } },
} :: { string | Actor }

-- The open lawn, for GEN 3:10-21.
Stage.OPEN = Naming.STAND
local OPEN = { x = Stage.OPEN[1], z = Stage.OPEN[2], r = 2 }
local SHE = { 2.4, -5 }
local BUSH = { -2.2, -5 }
local CALLED = {
	{ who = "Woman", at = SHE, face = Stage.OPEN },
	{ who = "SerpentBush", at = BUSH, face = Stage.OPEN },
} :: { string | Actor }
local BESIDE = { 9.5, -7 } -- where Eve stands by the field

-- An id used in the world can read differently until a verse has been heard.
Stage.UNTIL = {
	ep02_the_garden = { edenKnowledge = { ref = "GEN 2:17", reads = "life" } },
} :: { [string]: { [string]: { ref: string, reads: string } } }

local function finds(text: string, event: string): Part
	return { text = text, label = ADDED, events = { event } }
end

Stage.SCENES = {
	ep01_let_there_be_light = {
		s0_beginning = { place = "newland", hold = true, dark = true, witness = "still", world = "deep", beats = { [1] = { { kind = "pause", seconds = 2.5 } } } },
		s1_day1 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "deep",
			beats = {
				[2] = { { kind = "cue", cue = "world", state = "light", seconds = 5 } },
				[5] = {
					{ kind = "message", title = "You are only watching", text = "{view}. Move with {move}, rise with {rise} and go down with {sink}. {run} is faster.", label = ADDED },
					{ kind = "cue", cue = "day", seconds = 18 },
				},
			},
		},
		s2_day2 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "light",
			when = { ["GEN 1:7"] = { state = "firmament", seconds = 7 } },
			beats = {
				[4] = {
					{
						kind = "goal",
						title = "The second day",
						label = ADDED,
						parts = { { text = "Rise up through the clouds", label = ADDED, need = 1, events = { "see:above" } } },
					},
					{ kind = "cue", cue = "day", seconds = 10 },
				},
			},
		},
		s3_day3 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "firmament",
			when = { ["GEN 1:12"] = { state = "green", seconds = 9 } },
			beats = {
				[2] = { { kind = "cue", cue = "world", state = "land", seconds = 13 } },
				[7] = {
					{
						kind = "goal",
						title = "The third day",
						label = ADDED,
						parts = {
							finds("Find the grass", "see:grass"),
							finds("Find the herb yielding seed", "see:herb"),
							finds("Find the fruit tree", "see:tree"),
							finds("Look closely at a fallen fruit, to see its seed", "see:seed"),
						},
					},
				},
			},
		},
		s4_day4 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "green",
			when = { ["GEN 1:16"] = { state = "lights", seconds = 6 } },
			beats = {
				[7] = {
					{ kind = "cue", cue = "days", seconds = 0 }, -- the days go round until all is seen
					{
						kind = "goal",
						title = "The fourth day",
						label = ADDED,
						parts = {
							finds("Climb the high hill, right to the top", "see:hill"),
							finds("Look up at the greater light by day", "see:sun"),
							finds("Look up at the lesser light by night", "see:moon"),
							finds("Look up at the stars", "see:stars"),
						},
					},
				},
			},
		},
		s5_day5 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "lights",
			when = { ["GEN 1:21"] = { state = "life", seconds = 5 } },
			beats = {
				[5] = {
					{
						kind = "goal",
						title = "The fifth day",
						label = ADDED,
						parts = {
							finds("Keep close to the flock along the coast", "see:flock"),
							finds("Go down under the waves to the great whales", "see:whale"),
						},
					},
				},
			},
		},
		s6_day6 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "life",
			when = { ["GEN 1:25"] = { state = "beasts", seconds = 5 }, ["GEN 1:26"] = { look = { 52, -22 } } },
			beats = {
				[3] = {
					{
						kind = "goal",
						title = "The sixth day",
						label = ADDED,
						parts = {
							finds("Find cattle", "see:cattle"),
							finds("Find creeping things", "see:creeping"),
							finds("Find beasts of the earth", "see:beasts"),
						},
					},
				},
			},
		},
		s7_day7 = {
			place = "newland",
			hold = true,
			witness = "free",
			world = "beasts",
			beats = {
				[4] = {
					{ kind = "pause", seconds = 4 },
					{ kind = "choice", text = "Rest", label = ADDED },
					{ kind = "pause", seconds = 8 },
				},
			},
		},
	},
	ep02_the_garden = {
		s1_mist = { -- before the garden is planted (GEN 2:8): the bare land of the first days
			place = "newland",
			hold = true,
			witness = "still",
			world = "land",
			beats = { [4] = { { kind = "pause", seconds = 1 } } },
		},
		s2_breath = {
			place = "eden",
			dark = true,
			hold = true,
			beats = {
				[2] = {
					{ kind = "cue", cue = "wake", seconds = 4, sound = "breath" },
					{ kind = "message", title = "You are Adam", text = "{view}, {walk}, and {use} to use what is near you.", label = ADDED },
					{ kind = "pause", seconds = 5 },
				},
			},
		},
		s3_trees = {
			place = "eden",
			beats = {
				[3] = {
					{
						kind = "goal",
						title = "The garden",
						label = ADDED,
						parts = {
							{ text = "Eat freely: taste three kinds of fruit", label = ADDED, need = 3, events = { "use:edenFig", "use:edenPalm", "use:edenPomegranate", "use:edenAlmond", "use:edenCarob", "use:edenVine" } },
							{ text = "Find the tree of life", label = ADDED, events = { "use:edenLife" } },
							{ text = "Find the tree of knowledge of good and evil", label = ADDED, events = { "use:edenKnowledge" } },
						},
					},
				},
			},
		},
		s4_rivers = {
			place = "eden",
			found = { "GEN 2:11", "GEN 2:12", "GEN 2:13", "GEN 2:14" }, -- one stone over each head
			beats = {
				[6] = {
					{
						kind = "goal",
						title = "The river",
						label = ADDED,
						parts = {
							{ text = "Follow the river down to where it parts, and read the stone there", label = ADDED, events = { "use:edenParting" } },
							{ text = "Read the stone over each of the four heads", label = ADDED, need = 4, events = { "use:edenPison", "use:edenGihon", "use:edenHiddekel", "use:edenEuphrates" } },
						},
					},
				},
			},
		},
		s5_keep = {
			place = "eden",
			beats = {
				[2] = {
					{
						kind = "goal",
						title = "The work of the garden",
						label = ADDED,
						fresh = "water", -- dry beds, if someone has already watered them
						parts = {
							{ text = "Lead the river to the three beds of young plants", label = ADDED, events = { "puzzle:water" } },
						},
					},
				},
				[5] = {
					{ kind = "message", title = "Your journal", text = "The one command is written in your journal. {Journal} to read it again at any time.", label = ADDED },
					{ kind = "pause", seconds = 4 },
				},
			},
		},
		s6_naming = {
			place = "lawn",
			hold = true,
			beats = {
				[3] = {
					{ kind = "naming" },
				},
				[6] = {
					{ kind = "cue", cue = "alone", seconds = 6 }, -- two of every kind, and one man
				},
			},
		},
		s7_woman = {
			place = "lawn",
			hold = true,
			cast = { "pairs" },
			beats = {
				[2] = {
					{ kind = "cue", cue = "sleep", seconds = 4 },
					{ kind = "cue", cue = "bring", who = "Woman", at = { 0, -4.7 }, face = Naming.STAND, seconds = 0.5 },
					{ kind = "cue", cue = "wake", seconds = 4 },
				},
			},
		},
	},
	ep03_the_fall = {
		s1_serpent = {
			place = "tree",
			hold = true,
			cast = BY_TREE,
			beats = {
				[1] = {
					{ kind = "cue", cue = "look", at = HEAD, high = 2.1, seconds = 2.5 },
				},
			},
		},
		s2_eat = {
			place = "tree",
			hold = true,
			cast = BY_TREE,
			beats = {
				[2] = { -- her hand comes out of the leaves with the fruit, the eyes go down, and it is dark
					{ kind = "cue", cue = "offer", at = WOMAN, face = Stage.WATCH, seconds = 7 },
				},
			},
		},
		s3_aprons = {
			place = "tree",
			dark = true,
			light = "cool",
			beats = {
				[2] = {
					{ kind = "cue", cue = "wake", seconds = 4 },
				},
				[3] = {
					{
						kind = "goal",
						title = "Fig leaves",
						label = ADDED,
						parts = {
							{ text = "Gather leaves from fig trees", label = ADDED, need = 2, like = "^at:EdenFig%d+$" },
						},
						says = { edenFig = { text = "You gather an armful of broad leaves.", label = ADDED } },
					},
					{ kind = "choice", text = "Sew the leaves together", label = ADDED },
					{ kind = "cue", cue = "sleep", seconds = 2 }, -- dark while the view moves out
					{ kind = "wear", wear = "apron" },
					{ kind = "cue", cue = "wake", seconds = 2.5 },
				},
			},
		},
		s4_hiding = {
			place = "open",
			stay = true,
			wear = "apron",
			light = "evening",
			beats = {
				[2] = {
					{ kind = "cue", cue = "near", seconds = 0 },
					{
						kind = "goal",
						title = "Hide",
						label = ADDED,
						hide = true,
						parts = {
							{ text = "Stand close behind a tree", label = ADDED, like = "^hide:%d+$" },
						},
					},
					{ kind = "message", title = "The trees stir", text = "The light is coming nearer.", label = ADDED },
					{
						kind = "goal",
						title = "Hide",
						label = ADDED,
						hide = true,
						parts = {
							{ text = "Hide behind another tree", label = ADDED, need = 2, like = "^hide:%d+$" },
						},
					},
				},
				[4] = {
					{ kind = "choice", text = "Come out", label = ADDED },
					{
						kind = "goal",
						title = "Come out",
						label = ADDED,
						parts = {
							{ text = "Walk out to the open lawn by the two trees", label = ADDED, events = { "near:open" }, near = OPEN },
						},
					},
				},
			},
		},
		s5_questions = {
			place = "open",
			stay = true,
			hold = true,
			wear = "apron",
			light = "evening",
			see = { 0, -5.5 },
			cast = CALLED,
			beats = {},
		},
		s6_words = {
			place = "open",
			stay = true,
			hold = true,
			wear = "apron",
			light = "evening",
			cast = CALLED,
			beats = {
				[2] = {
					{ kind = "cue", cue = "belly", at = BUSH, to = { -9.5, -2.5 }, seconds = 7 },
				},
			},
		},
		s7_clothed = {
			place = "open",
			stay = true,
			dark = true,
			hold = true,
			wear = "apron",
			light = "evening",
			cast = { { who = "Eve", at = { 1.9, -3.2 }, face = { 0.4, 0 } } :: any },
			beats = {
				[3] = {
					{ kind = "wear", wear = "coat" },
					{ kind = "cue", cue = "look", at = { -0.4, -5 }, high = 1, seconds = 0.2 },
					{ kind = "cue", cue = "wake", seconds = 3 },
					{ kind = "pause", seconds = 4 },
				},
			},
		},
		s8_east = {
			place = "field",
			dark = true,
			wear = "coat",
			light = "evening",
			tool = "stick",
			cast = { { who = "Eve", at = BESIDE, face = Field.ROW, land = "field" } :: any },
			beats = {
				[4] = {
					{ kind = "cue", cue = "wake", seconds = 3 },
					{
						kind = "goal",
						title = "East of the garden",
						label = ADDED,
						parts = {
							{ text = "Walk out to the bare ground", label = ADDED, events = { "near:ground" }, near = { x = 2, z = 0, r = 3.5, land = "field" } },
						},
					},
					{ kind = "cue", cue = "look", at = { Field.GATE[1], -7 }, high = 2.6, land = "field", seconds = 7 },
				},
				[5] = {
					{ kind = "message", title = "Your strength", text = "{work} to work. Each stroke is tiring. When your strength is spent, stop a moment and it comes back.", label = ADDED },
					{
						kind = "goal",
						title = "Till the ground",
						label = ADDED,
						fresh = "field",
						parts = {
							{ text = "Clear the thorns and thistles", label = ADDED, need = 4, events = { "field:1", "field:2", "field:3", "field:4" } },
							{ text = "Break the hard ground with the digging stick", label = ADDED, need = 5, events = { "field:5", "field:6", "field:7", "field:8", "field:9" } },
						},
					},
					{ kind = "cue", cue = "sunset", at = Field.ROW, high = 0.4, land = "field", seconds = 8 },
				},
			},
		},
	},
	ep04_two_brothers = require("./Stages/Ep04") :: any,
	ep05_the_ark = require("./Stages/Ep05") :: any,
	ep06_the_tower = require("./Stages/Ep06") :: any,
	ep07_get_thee_out = require("./Stages/Ep07") :: any,
	ep08_stars_and_strangers = require("./Stages/Ep08") :: any,
	ep09_the_mountain_of_the_lord = require("./Stages/Ep09") :: any,
	ep10_water_for_the_camels = require("./Stages/Ep10") :: any,
	ep11_the_ladder = require("./Stages/Ep11") :: any,
	ep12_wrestling_until_dawn = require("./Stages/Ep12") :: any,
	ep13_the_coat_and_the_pit = require("./Stages/Ep13") :: any,
	ep14_bread_for_the_world = require("./Stages/Ep14") :: any,
	ep16_bricks_without_straw = require("./Stages/Ep16") :: any,
	ep17_the_burning_bush = require("./Stages/Ep17") :: any,
	ep18_let_my_people_go = require("./Stages/Ep18") :: any,
	ep19_through_the_sea = require("./Stages/Ep19") :: any,
	ep20_bread_from_heaven = require("./Stages/Ep20") :: any,
	ep21_the_mountain_of_fire = require("./Stages/Ep21") :: any,
	ep22_the_golden_calf_and_the_tabernacle = require("./Stages/Ep22") :: any,
	ep23_spies_in_the_land = require("./Stages/Ep23") :: any,
	ep24_the_donkey_that_spoke = require("./Stages/Ep24") :: any,
	ep25_choose_life = require("./Stages/Ep25") :: any,
	ep26_the_scarlet_line = require("./Stages/Ep26") :: any,
	ep27_as_for_me_and_my_house = require("./Stages/Ep27") :: any,
	ep15_job = require("./Stages/Ep15") :: any,
	ep28_under_the_palm_tree = require("./Stages/Ep28") :: any,
	ep29_three_hundred_trumpets = require("./Stages/Ep29") :: any,
	ep30_the_strong_man = require("./Stages/Ep30") :: any,
	ep31_whither_thou_goest = require("./Stages/Ep31") :: any,
	ep32_speak_lord = require("./Stages/Ep32") :: any,
	ep33_give_us_a_king = require("./Stages/Ep33") :: any,
	ep34_the_giant_of_gath = require("./Stages/Ep34") :: any,
	ep35_fugitive_in_the_wilderness = require("./Stages/Ep35") :: any,
	ep36_city_of_david = require("./Stages/Ep36") :: any,
	ep37_thou_art_the_man = require("./Stages/Ep37") :: any,
	ep38_the_wise_king = require("./Stages/Ep38") :: any,
	ep39_a_kingdom_torn = require("./Stages/Ep39") :: any,
	ep40_fire_on_the_mountain = require("./Stages/Ep40") :: any,
	ep41_double_portion = require("./Stages/Ep41") :: any,
	ep42_the_runaway_prophet = require("./Stages/Ep42") :: any,
	ep43_the_king_who_prayed = require("./Stages/Ep43") :: any,
	ep44_the_lost_book = require("./Stages/Ep44") :: any,
	ep45_weeping_prophet = require("./Stages/Ep45") :: any,
	ep46_fourth_man_in_the_fire = require("./Stages/Ep46") :: any,
	ep47_the_lions_den = require("./Stages/Ep47") :: any,
	ep48_for_such_a_time_as_this = require("./Stages/Ep48") :: any,
	ep49_rebuilding_the_walls = require("./Stages/Ep49") :: any,
	ep50_no_room_in_the_inn = require("./Stages/Ep50") :: any,
	ep51_my_fathers_business = require("./Stages/Ep51") :: any,
	ep52_fishers_of_men = require("./Stages/Ep52") :: any,
	ep53_signs_and_stories = require("./Stages/Ep53") :: any,
	ep54_who_do_you_say = require("./Stages/Ep54") :: any,
	ep55_the_upper_room = require("./Stages/Ep55") :: any,
	ep56_the_cross = require("./Stages/Ep56") :: any,
	ep57_he_is_risen = require("./Stages/Ep57") :: any,
	ep58_tongues_of_fire = require("./Stages/Ep58") :: any,
	ep59_such_as_i_have = require("./Stages/Ep59") :: any,
	ep60_road_to_damascus = require("./Stages/Ep60") :: any,
	ep61_the_open_door = require("./Stages/Ep61") :: any,
	ep62_ends_of_the_earth = require("./Stages/Ep62") :: any,
	ep63_shipwreck = require("./Stages/Ep63") :: any,
	ep64_the_letter_carrier = require("./Stages/Ep64") :: any,
	ep65_the_seven_churches = require("./Stages/Ep65") :: any,
	ep66_worthy_is_the_lamb = require("./Stages/Ep66") :: any,
	ep67_all_things_new = require("./Stages/Ep67") :: any,
} :: { [string]: { [string]: Scene } }

-- The picture book of Genesis 1-3: what is seen while each verse is read comes
-- after whatever the verse already makes happen.
local EPISODE_DATA = {
	ep01_let_there_be_light = require("./Episodes/Ep01") :: any,
	ep02_the_garden = require("./Episodes/Ep02") :: any,
	ep03_the_fall = require("./Episodes/Ep03") :: any,
}
for _, id in PictureBook.EPISODES do
	local episode = EPISODE_DATA[id]
	for _, scene in episode.scenes do
		local staged = Stage.SCENES[id][scene.id]
		for _, beat in scene.beats do
			local page = beat.ref and PictureBook.PAGES[beat.ref]
			if staged and page and #page.cues > 0 then
				local when = staged.when or {}
				staged.when = when
				local list = {}
				local old = when[beat.ref]
				if old and old[1] then
					table.move(old, 1, #old, 1, list)
				elseif old and old.state then
					table.insert(list, { kind = "cue", cue = "picture", state = old.state, seconds = old.seconds }) -- as before, without other changes
				elseif old and old.look then
					table.insert(list, { kind = "cue", cue = "picture", land = "newland", at = old.look, high = 2, turn = true })
				end
				for _, cue in page.cues do
					table.insert(list, cue)
				end
				when[beat.ref] = list
			end
		end
	end
end

return Stage
