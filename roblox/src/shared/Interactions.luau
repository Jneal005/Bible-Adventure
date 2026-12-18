--!strict
-- What the player can look at or use, as plain data. Text lives here and the
-- rules live in InteractionRules, so words can change without touching logic.
-- Every line carries a content label (see BIBLICAL_ACCURACY.md).

export type Line = { text: string, label: string }
export type Interaction = {
	id: string,
	part: string, -- Lua pattern matched against layout part names
	object: string, -- name shown on the prompt
	action: string, -- what pressing E does
	range: number, -- metres
	lines: { Line }, -- shown in order; the last one repeats
	gives: string?, -- item id the player receives
	reads: string?, -- scroll id, opened to read
}

local Interactions: { Interaction } = {
	{
		id = "well",
		part = "^Well$",
		object = "Well",
		action = "Draw water",
		range = 3,
		gives = "water",
		lines = {
			{ text = "You let the skin down on its rope and draw it up full. The water is cold and clear.", label = "Creative reconstruction" },
			{ text = "The rope has worn smooth grooves in the rim. Many hands have drawn water here.", label = "Creative reconstruction" },
		},
	},
	{
		id = "olive",
		part = "^Trunk%d+$",
		object = "Olive tree",
		action = "Look",
		range = 2.5,
		lines = {
			{ text = "An olive tree. Its shade is a welcome rest from the sun.", label = "Creative reconstruction" },
			{ text = "Small green olives hang among the leaves. They are not ripe yet.", label = "Creative reconstruction" },
		},
	},
	{
		id = "scroll",
		part = "^ScrollStone$",
		object = "Scroll",
		action = "Read",
		range = 2.5,
		reads = "beginning",
		lines = {
			{ text = "A scroll lies open on the stone.", label = "Gameplay addition" },
		},
	},
}

return Interactions
