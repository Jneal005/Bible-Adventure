--!strict
-- The goals shown on screen, as plain data. Each step waits for one event,
-- "kind:id", sent by the server when something happens in the world.

export type Step = { id: string, text: string, event: string }
export type Goals = { title: string, label: string, steps: { Step } }

local Goals: Goals = {
	title = "First steps",
	label = "Gameplay addition",
	steps = {
		{ id = "talk", text = "Talk to the villager", event = "talk:villager" },
		{ id = "water", text = "Draw water at the well", event = "use:well" },
		{ id = "give", text = "Bring water to the villager", event = "gave:water" },
		{ id = "olive", text = "Look at an olive tree", event = "use:olive" },
		{ id = "jars", text = "Set each jar on the stone that fits", event = "puzzle:jars" },
	},
}

return Goals
