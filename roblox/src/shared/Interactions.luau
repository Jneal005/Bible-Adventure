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
	goes: string?, -- a place it takes the player to (Travel)
	starts: boolean?, -- begins the story, or goes on with it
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
	{
		id = "story",
		part = "^StoryStone$",
		object = "The story",
		action = "Begin the story",
		range = 3,
		starts = true,
		lines = {
			{ text = "The story begins.", label = "Gameplay addition" },
		},
	},
	{
		id = "toEden",
		part = "^EdenWay$",
		object = "Garden of Eden",
		action = "Go there",
		range = 3,
		goes = "eden",
		lines = {
			{ text = "You set out for the garden.", label = "Gameplay addition" },
		},
	},
	{
		id = "fromEden",
		part = "^EdenReturn$",
		object = "Test area",
		action = "Go back",
		range = 3,
		goes = "home",
		lines = {
			{ text = "You go back.", label = "Gameplay addition" },
		},
	},
	-- The garden. Eating freely of its trees is GEN 2:16; which fruits grew there,
	-- and how they taste, are ours.
	{
		id = "fromField",
		part = "^FieldReturn$",
		object = "Test area",
		action = "Leave the story for now",
		range = 2.5,
		goes = "home",
		lines = {
			{ text = "You can come back to this place in the story.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenFig",
		part = "^EdenFig%d+$",
		object = "Fig tree",
		action = "Pick a fig",
		range = 3,
		lines = {
			{ text = "The fig is soft and warm from the sun, and sweet all through.", label = "Creative reconstruction" },
			{ text = "The leaves are broad and rough, as wide as your hand.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenPalm",
		part = "^EdenPalm%d+$",
		object = "Date palm",
		action = "Gather dates",
		range = 3,
		lines = {
			{ text = "Ripe dates have dropped at the foot of the palm. They are as sweet as honey.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenPomegranate",
		part = "^EdenPomegranate%d+$",
		object = "Pomegranate tree",
		action = "Pick a pomegranate",
		range = 3,
		lines = {
			{ text = "You break the rind. Inside, the seeds shine like small red stones.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenOlive",
		part = "^EdenOlive%d+$",
		object = "Olive tree",
		action = "Look",
		range = 3,
		lines = {
			{ text = "The leaves turn over in the breeze, green above and silver beneath.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenAlmond",
		part = "^EdenAlmond%d+$",
		object = "Almond tree",
		action = "Gather almonds",
		range = 3,
		lines = {
			{ text = "You crack the shell. The almond inside is pale and crisp.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenCarob",
		part = "^EdenCarob%d+$",
		object = "Carob tree",
		action = "Pick a pod",
		range = 3,
		lines = {
			{ text = "The long brown pod is chewy and sweet. Its seeds are as hard as pebbles.", label = "Creative reconstruction" },
		},
	},
	{
		id = "edenVine",
		part = "^EdenVine%d+$",
		object = "Grapevine",
		action = "Pick grapes",
		range = 3,
		lines = {
			{ text = "The grapes are heavy and dark. They burst with juice.", label = "Creative reconstruction" },
		},
	},
	-- Each of these opens the verse itself.
	{
		id = "edenGarden",
		part = "^EdenGate$",
		object = "The garden",
		action = "Read",
		range = 3,
		reads = "garden",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenLife",
		part = "^EdenTreeOfLife$",
		object = "The tree of life",
		action = "Read",
		range = 3.5,
		reads = "life",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenKnowledge",
		part = "^EdenTreeOfKnowledge$",
		object = "The tree of knowledge of good and evil",
		action = "Read",
		range = 3.5,
		reads = "command",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenParting",
		part = "^EdenParting$",
		object = "The river",
		action = "Read",
		range = 3,
		reads = "parting",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenPison",
		part = "^EdenLookoutPison$",
		object = "Pison",
		action = "Read",
		range = 3,
		reads = "pison",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenGihon",
		part = "^EdenLookoutGihon$",
		object = "Gihon",
		action = "Read",
		range = 3,
		reads = "gihon",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenHiddekel",
		part = "^EdenLookoutHiddekel$",
		object = "Hiddekel",
		action = "Read",
		range = 3,
		reads = "hiddekel",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenEuphrates",
		part = "^EdenLookoutEuphrates$",
		object = "Euphrates",
		action = "Read",
		range = 3,
		reads = "euphrates",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
	{
		id = "edenKeep",
		part = "^EdenKeep$",
		object = "The work of the garden",
		action = "Read",
		range = 3,
		reads = "keep",
		lines = {
			{ text = "The words are set before you.", label = "Gameplay addition" },
		},
	},
}

return Interactions
