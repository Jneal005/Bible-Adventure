--!strict
-- How each episode is acted out. The episode files (Episodes/) hold the verses
-- and say what happens; this says how the game does it, beat by beat. Verses are
-- shown in order by themselves, so only the other beats need a line here.
--
-- Steps: goal (wait for the player), cue (something to see or hear), message,
-- place (move the player), naming, pause. Every word has a content label.

export type Part = { text: string, label: string, events: { string }?, need: number?, near: { number }? }
export type Step = { [string]: any }
export type Scene = {
	place: string?, -- where the scene begins (Travel)
	dark: boolean?, -- begins on a black screen
	hold: boolean?, -- the player stands still and can only look
	cast: { string }?, -- who is there from the start (see Cast)
	found: { string }?, -- verses read out in the world during a goal, not in the story window
	beats: { [number]: { Step } }, -- by the beat's place in the scene
	later: { [number]: string }?, -- beats not acted out yet, and why
}

local ADDED = "Gameplay addition"
local Stage = {}

-- An id used in the world can read differently until a verse has been heard.
Stage.UNTIL = {
	ep02_the_garden = { edenKnowledge = { ref = "GEN 2:17", reads = "life" } },
} :: { [string]: { [string]: { ref: string, reads: string } } }

Stage.SCENES = {
	ep02_the_garden = {
		s1_mist = {
			place = "eden",
			dark = true,
			hold = true,
			beats = {},
			later = { [4] = "The bare, misty ground is built with the lands of episode 1. Until then these verses are read on a black screen." },
		},
		s2_breath = {
			place = "eden",
			dark = true,
			hold = true,
			beats = {
				[2] = {
					{ kind = "cue", cue = "wake", seconds = 4 },
					{ kind = "message", title = "You are Adam", text = "Look round with the mouse, walk with W, A, S and D, and press E to use what is near you.", label = ADDED },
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
							{ text = "Follow the river down to where it parts", label = ADDED, events = { "use:edenParting" } },
							{ text = "Stand over each of the four heads", label = ADDED, need = 4, events = { "use:edenPison", "use:edenGihon", "use:edenHiddekel", "use:edenEuphrates" } },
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
					{ kind = "message", title = "Your journal", text = "The one command is written in your journal. Press J to read it again at any time.", label = ADDED },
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
					{ kind = "cue", cue = "woman", seconds = 0.5 },
					{ kind = "cue", cue = "wake", seconds = 4 },
				},
			},
		},
	},
} :: { [string]: { [string]: Scene } }

return Stage
