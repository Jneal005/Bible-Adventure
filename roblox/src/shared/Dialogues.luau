--!strict
-- Conversations as plain data. DialogueRules runs them, so words can change
-- without touching logic. Every spoken line carries a content label.
-- Scripture is never typed here: such a line has a ref (for example "GEN 1:1")
-- and no text, and the words come from the verse data (Phase 4).

export type Choice = {
	text: string,
	next: string?, -- no next: the talk ends
	takes: string?, -- item id handed over; the choice only shows if the player has it
	gives: string?, -- item id received; the choice hides once the player has it
	event: string?, -- tells the goals that this happened
}
export type Node = { text: string?, ref: string?, label: string, choices: { Choice } }
export type Dialogue = { speaker: string, part: string, range: number, start: string, nodes: { [string]: Node } }

local Dialogues: { [string]: Dialogue } = {
	-- An unnamed placeholder person, not anyone from scripture.
	villager = {
		speaker = "Villager",
		part = "^VillagerRobe$",
		range = 3,
		start = "greeting",
		nodes = {
			greeting = {
				text = "Peace to you, traveller. You look as though you have walked far.",
				label = "Creative reconstruction",
				choices = {
					{ text = "I have brought you water.", next = "thanks", takes = "water", event = "gave:water" },
					{ text = "Where can I find water?", next = "water" },
					{ text = "What is this place?", next = "place" },
					{ text = "I must be on my way." },
				},
			},
			water = {
				text = "There is a well, back past the place where you came in. Let the skin down on its rope, and drink all you need. If you would bring me some, I would be glad of it.",
				label = "Creative reconstruction",
				choices = {
					{ text = "What is this place?", next = "place" },
					{ text = "Thank you. Peace to you." },
				},
			},
			thanks = {
				text = "You are kind to a stranger. I have been thirsty since morning.",
				label = "Creative reconstruction",
				choices = {
					{ text = "Have you a staff I could use on the road?", next = "staff", gives = "staff" },
					{ text = "What is this place?", next = "place" },
					{ text = "Peace to you." },
				},
			},
			staff = {
				text = "Take this one. It has steadied me over many a stony hill. Press R to hold it or put it away.",
				label = "Gameplay addition",
				choices = {
					{ text = "What is this place?", next = "place" },
					{ text = "Thank you. Peace to you." },
				},
			},
			place = {
				text = "A quiet yard, good for practising your steps. Try the stairs and the ramp, and the ledges if your legs are strong.",
				label = "Gameplay addition",
				choices = {
					{ text = "Where can I find water?", next = "water" },
					{ text = "Thank you. Peace to you." },
				},
			},
		},
	},
}

return Dialogues
