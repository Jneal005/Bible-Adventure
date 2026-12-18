--!strict
-- Scrolls the player can find and read: a title, and which verses are on it.
-- The words come from the verse data. A scroll lying in the test area is a
-- Gameplay addition; what is written on it is Scripture.

export type Scroll = { title: string, from: string, to: string }

local Scrolls: { [string]: Scroll } = {
	beginning = { title = "In the beginning", from = "GEN 1:1", to = "GEN 1:5" },
}

return Scrolls
