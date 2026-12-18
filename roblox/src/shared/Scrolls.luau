--!strict
-- Scrolls the player can find and read: a title, and which verses are on it.
-- The words come from the verse data. A scroll lying in the test area is a
-- Gameplay addition; what is written on it is Scripture.

export type Scroll = { title: string, from: string, to: string }

local Scrolls: { [string]: Scroll } = {
	beginning = { title = "In the beginning", from = "GEN 1:1", to = "GEN 1:5" },
	garden = { title = "The garden", from = "GEN 2:8", to = "GEN 2:8" },
	life = { title = "The trees in the midst", from = "GEN 2:9", to = "GEN 2:9" },
	command = { title = "The one command", from = "GEN 2:16", to = "GEN 2:17" },
	keep = { title = "To dress it and to keep it", from = "GEN 2:15", to = "GEN 2:15" },
	parting = { title = "One river, four heads", from = "GEN 2:10", to = "GEN 2:10" },
	pison = { title = "Pison", from = "GEN 2:11", to = "GEN 2:12" },
	gihon = { title = "Gihon", from = "GEN 2:13", to = "GEN 2:13" },
	hiddekel = { title = "Hiddekel", from = "GEN 2:14", to = "GEN 2:14" },
	euphrates = { title = "Euphrates", from = "GEN 2:14", to = "GEN 2:14" },
}

return Scrolls
