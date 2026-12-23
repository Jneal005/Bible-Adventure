--!strict
-- The jar puzzle: three clay jars, and three flat stones that each fit one.
-- Words only; places and sizes are in TestAreaLayout.
-- The puzzle is a Gameplay addition. Jars and their stands were everyday things.

export type Line = { text: string, label: string }

local JarPuzzle = {
	id = "jars",
	label = "Gameplay addition",
	lines = {
		lift = { text = "You lift the jar in both arms. It is empty, but heavy.", label = "Creative reconstruction" },
		look = { text = "A flat stone, set level for a jar to stand on.", label = "Creative reconstruction" },
		wrong = { text = "The jar does not sit well here. It needs a stone of another size.", label = "Gameplay addition" },
		right = { text = "The jar stands firm. This stone is just its size.", label = "Gameplay addition" },
		solved = { text = "All three jars stand firm, ready to be filled.", label = "Gameplay addition" },
	} :: { [string]: Line },
}

return JarPuzzle
