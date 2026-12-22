--!strict
-- Which key, gamepad button or touch button does what, and how each is named on
-- the screen. Pure, so tests can check that nothing is used twice.

local Keys = {}

export type Kind = "keys" | "pad" | "touch"
export type Key = { keys: { string }, pad: string, name: string, padName: string }
Keys.ACTIONS = {
	use = { keys = { "E" }, pad = "ButtonX", name = "E", padName = "X" },
	run = { keys = { "LeftShift", "RightShift" }, pad = "ButtonL2", name = "Shift", padName = "LT" },
	journal = { keys = { "J" }, pad = "ButtonY", name = "J", padName = "Y" },
	look = { keys = { "C" }, pad = "DPadLeft", name = "C", padName = "D-pad left" },
	help = { keys = { "H" }, pad = "DPadUp", name = "H", padName = "D-pad up" },
	hold = { keys = { "R" }, pad = "DPadRight", name = "R", padName = "D-pad right" },
	voice = { keys = { "N" }, pad = "ButtonL3", name = "N", padName = "Left stick press" }, -- reading aloud: off, each voice, off
} :: { [string]: Key }
-- Only in GEN 1, where nothing can be used or picked up.
Keys.WITNESS = {
	rise = { keys = { "Space" }, pad = "ButtonA", name = "Space", padName = "A" },
	sink = { keys = { "Q" }, pad = "ButtonB", name = "Q", padName = "B" },
} :: { [string]: Key }
-- Only during the night raid of GEN 14:15 (Raid.client). "creep": also before the
-- fight begins.
Keys.RAID = {
	{ act = "crouch", words = "Crouch", keys = { "V" }, pad = "DPadDown", name = "V", padName = "D-pad down", creep = true },
	{ act = "strike", words = "Strike", keys = {}, mouse = true, pad = "ButtonR2", name = "Click", padName = "RT" },
	{ act = "sweep", words = "Sweep", keys = { "Q" }, pad = "ButtonR1", name = "Q", padName = "RB" },
	{ act = "guard", words = "Guard", keys = { "F" }, pad = "ButtonL1", name = "F", padName = "LB" },
	{ act = "roll", words = "Roll", keys = { "X" }, pad = "ButtonB", name = "X", padName = "B" },
} :: { { act: string, words: string, keys: { string }, mouse: boolean?, pad: string, name: string, padName: string, creep: boolean? } }
Keys.BACK = "ButtonB" -- shuts the journal and the character maker

-- Gamepad buttons are named as on an Xbox controller. On a PlayStation the same
-- buttons have other names; Device sets this when it finds one.
Keys.sony = false
local SONY = { A = "Cross", B = "Circle", X = "Square", Y = "Triangle", LT = "L2" }
local function pad(words: string): string
	return if Keys.sony then (string.gsub(words, "%f[%w]%u+%f[%W]", SONY)) else words
end

-- The rows of the help panel.
Keys.HELP = {
	{ "Move", "W A S D", "Left stick", "Left thumb" },
	{ "Run", "Hold Shift", "Hold LT", "Run button" },
	{ "Jump", "Space", "A", "Jump button" },
	{ "Camera", "Right-drag / left, right", "Right stick", "Drag with right thumb" },
	{ "Zoom", "Mouse wheel", "Press right stick", "Pinch" },
	{ "Use / talk", "E", "X", "Tap the sign" },
	{ "Hold / put away", "R", "D-pad right", "Hold button" },
	{ "Change your look", "C", "D-pad left", "Tap it" },
	{ "Journal", "J", "Y", "Tap it" },
	{ "Narration menu", "N", "Press left stick", "Narration button" },
	{ "Hide help", "H", "D-pad up", "Tap here" },
}
local COLUMN = { keys = 2, pad = 3, touch = 4 }
function Keys.help(kind: Kind): { { string } }
	local rows = {}
	for i, row in Keys.HELP do
		rows[i] = { row[1], if kind == "pad" then pad(row[3]) else row[COLUMN[kind]] }
	end
	return rows
end

-- "E   Go on" with keys, "X   Go on" with a gamepad, "Go on" by touch.
function Keys.label(action: string, words: string, kind: Kind): string
	local key = Keys.ACTIONS[action] or Keys.WITNESS[action]
	if kind == "touch" then
		return words
	end
	return (if kind == "pad" then pad(key.padName) else key.name) .. "   " .. words
end

-- Added text names what to press in braces, such as "{journal}", and each player
-- reads what their own device has.
Keys.WORDS = {
	crouch = { keys = "press V", pad = "press D-pad down", touch = "tap Crouch" },
	view = { keys = "Look round with the mouse", pad = "Look round with the right stick", touch = "Look round with your right thumb" },
	walk = { keys = "walk with W, A, S and D", pad = "walk with the left stick", touch = "walk with your left thumb" },
	use = { keys = "press E", pad = "press X", touch = "tap the sign" },
	Journal = { keys = "Press J", pad = "Press Y", touch = "Tap Journal" },
	Hold = { keys = "Press R", pad = "Press D-pad right", touch = "Tap Hold" },
	rise = { keys = "Space", pad = "A", touch = "Rise" },
	sink = { keys = "Q", pad = "B", touch = "Sink" },
	move = { keys = "W, A, S and D", pad = "the left stick", touch = "your left thumb" },
	run = { keys = "Shift", pad = "LT", touch = "Run" },
	work = { keys = "Hold E", pad = "Hold X", touch = "Hold the sign" },
} :: { [string]: { [string]: string } }
function Keys.words(text: string, kind: Kind): string
	return (string.gsub(text, "{(%a+)}", function(name)
		local word = Keys.WORDS[name] and Keys.WORDS[name][kind]
		return if word and kind == "pad" then pad(word) else word
	end))
end

return Keys
