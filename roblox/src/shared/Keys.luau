--!strict
-- Which key, gamepad button or touch button does what, and how each is named on
-- the screen. Pure, so tests can check that nothing is used twice.

local Keys = {}

export type Kind = "keys" | "pad" | "touch"
export type Key = { keys: { string }, pad: string, name: string, padName: string }
Keys.ACTIONS = {
	use = { keys = { "E" }, pad = "ButtonX", name = "E", padName = "X" },
	run = { keys = { "LeftShift", "RightShift" }, pad = "ButtonL2", name = "Shift", padName = "L2" },
	journal = { keys = { "J" }, pad = "ButtonY", name = "J", padName = "Y" },
	look = { keys = { "C" }, pad = "DPadLeft", name = "C", padName = "D-pad left" },
	help = { keys = { "H" }, pad = "DPadUp", name = "H", padName = "D-pad up" },
	hold = { keys = { "R" }, pad = "DPadRight", name = "R", padName = "D-pad right" },
} :: { [string]: Key }
-- Only in GEN 1, where nothing can be used or picked up.
Keys.WITNESS = {
	rise = { keys = { "Space" }, pad = "ButtonA", name = "Space", padName = "A" },
	sink = { keys = { "Q" }, pad = "ButtonB", name = "Q", padName = "B" },
} :: { [string]: Key }
Keys.BACK = "ButtonB" -- shuts the journal and the character maker

-- The rows of the help panel.
Keys.HELP = {
	{ "Move", "W A S D", "Left stick", "Left thumb" },
	{ "Run", "Hold Shift", "Hold L2", "Run button" },
	{ "Jump", "Space", "A", "Jump button" },
	{ "Camera", "Right-drag / left, right", "Right stick", "Drag with right thumb" },
	{ "Zoom", "Mouse wheel", "Press right stick", "Pinch" },
	{ "Use / talk", "E", "X", "Tap the sign" },
	{ "Hold / put away", "R", "D-pad right", "Hold button" },
	{ "Change your look", "C", "D-pad left", "Tap it" },
	{ "Journal", "J", "Y", "Tap it" },
	{ "Hide help", "H", "D-pad up", "Tap here" },
}
local COLUMN = { keys = 2, pad = 3, touch = 4 }
function Keys.help(kind: Kind): { { string } }
	local rows = {}
	for i, row in Keys.HELP do
		rows[i] = { row[1], row[COLUMN[kind]] }
	end
	return rows
end

-- "E   Go on" with keys, "X   Go on" with a gamepad, "Go on" by touch.
function Keys.label(action: string, words: string, kind: Kind): string
	local key = Keys.ACTIONS[action] or Keys.WITNESS[action]
	if kind == "touch" then
		return words
	end
	return (if kind == "pad" then key.padName else key.name) .. "   " .. words
end

-- Added text names what to press in braces, such as "{journal}", and each player
-- reads what their own device has.
Keys.WORDS = {
	view = { keys = "Look round with the mouse", pad = "Look round with the right stick", touch = "Look round with your right thumb" },
	walk = { keys = "walk with W, A, S and D", pad = "walk with the left stick", touch = "walk with your left thumb" },
	use = { keys = "press E", pad = "press X", touch = "tap the sign" },
	Journal = { keys = "Press J", pad = "Press Y", touch = "Tap Journal" },
	Hold = { keys = "Press R", pad = "Press D-pad right", touch = "Tap Hold" },
	rise = { keys = "Space", pad = "A", touch = "Rise" },
	sink = { keys = "Q", pad = "B", touch = "Sink" },
	move = { keys = "W, A, S and D", pad = "the left stick", touch = "your left thumb" },
	run = { keys = "Shift", pad = "L2", touch = "Run" },
} :: { [string]: { [string]: string } }
function Keys.words(text: string, kind: Kind): string
	return (string.gsub(text, "{(%a+)}", function(name)
		return Keys.WORDS[name] and Keys.WORDS[name][kind]
	end))
end

return Keys
