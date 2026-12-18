--!strict
-- Leading water from the river to three beds of young plants: a Gameplay
-- addition for GEN 2:15 (the man is put in the garden to dress it and keep it)
-- and GEN 2:10 (the river waters the garden). Nothing here can be failed, and
-- nothing dies: the plants are young, and they grow when water reaches them.
-- Places are in metres from the garden's middle; rules are pure.

export type Line = { text: string, label: string }
export type At = { number }
export type Channel = { id: string, path: { At } }
export type State = { mouth: boolean, fork1: string, fork2: string, dug: boolean, watered: { [string]: boolean } }

local Puzzle = {}

Puzzle.WIDTH = 0.7
Puzzle.GROUND = 0.25 -- the plot lies low, just above the river
Puzzle.SIGN = { -14, 19 }

-- The water's way: in at the mouth, then two forks.
Puzzle.CHANNELS = {
	{ id = "in", path = { { -10, 17.5 }, { -10, 21 } } },
	{ id = "toFirst", path = { { -10, 21 }, { -15, 21 }, { -15, 24.2 } } },
	{ id = "on", path = { { -10, 21 }, { -10, 25 } } },
	{ id = "toSecond", path = { { -10, 25 }, { -10, 27.6 } } },
	{ id = "side", path = { { -10, 25 }, { -7, 25 } } },
	{ id = "toThird", path = { { -7, 25 }, { -5, 25 }, { -5, 27.6 } } },
} :: { Channel }

Puzzle.BED = { 3.4, 2.6 } -- width, depth
Puzzle.BEDS = {
	{ id = "first", at = { -15, 25.5 }, by = "toFirst" },
	{ id = "second", at = { -10, 28.9 }, by = "toSecond" },
	{ id = "third", at = { -5, 28.9 }, by = "toThird" },
}

-- Stones that can be moved. Each rests in one of two places.
Puzzle.STONES = {
	{ id = "mouth", shut = { -10, 18.7 }, open = { -8.6, 18.9 } },
	{ id = "fork1", on = { -10, 22.1 }, side = { -11.2, 21 } },
	{ id = "fork2", on = { -10, 26.1 }, side = { -8.9, 25 } },
} :: { any }
Puzzle.PLUG = { -6.4, 25 } -- earth that still has to be dug away

Puzzle.LINES = {
	mouth = { text = "You roll the stone aside, and the river runs in.", label = "Gameplay addition" },
	close = { text = "You roll the stone back. The water stops.", label = "Gameplay addition" },
	fork = { text = "You move the stone, and the water takes the other way.", label = "Gameplay addition" },
	dry = { text = "You move the stone. No water comes this way yet.", label = "Gameplay addition" },
	dig = { text = "You scoop the soft earth away with your hands. The channel is open.", label = "Gameplay addition" },
	grown = { text = "Water reaches the bed, and the young plants drink and grow.", label = "Creative reconstruction" },
	solved = { text = "All three beds are watered. The garden is green from end to end.", label = "Creative reconstruction" },
} :: { [string]: Line }

function Puzzle.new(): State
	return { mouth = false, fork1 = "on", fork2 = "on", dug = false, watered = {} }
end

-- Which channels have water now. A fork's stone shuts the way it rests in.
function Puzzle.flow(state: State): { [string]: boolean }
	local wet: { [string]: boolean } = {}
	if not state.mouth then
		return wet
	end
	wet["in"] = true
	if state.fork1 == "on" then
		wet.toFirst = true
		return wet
	end
	wet.on = true
	if state.fork2 == "side" then
		wet.toSecond = true
		return wet
	end
	wet.side = true
	if state.dug then
		wet.toThird = true
	end
	return wet
end

-- Does one thing: moves a stone, or digs. Returns the line to show and any bed
-- that has just been watered, or nil when there is nothing to do.
function Puzzle.act(state: State, id: string): (string?, string?)
	local before = Puzzle.flow(state)
	local line
	if id == "mouth" then
		state.mouth = not state.mouth
		line = if state.mouth then "mouth" else "close"
	elseif id == "fork1" or id == "fork2" then
		local s = state :: any
		s[id] = if s[id] == "on" then "side" else "on"
		local reaches = if id == "fork1" then "in" else "on"
		line = if before[reaches] then "fork" else "dry"
	elseif id == "dig" and not state.dug then
		state.dug = true
		line = "dig"
	else
		return nil, nil
	end
	local wet = Puzzle.flow(state)
	for _, bed in Puzzle.BEDS do
		if wet[bed.by] and not state.watered[bed.id] then
			state.watered[bed.id] = true
			return line, bed.id
		end
	end
	return line, nil
end

function Puzzle.solved(state: State): boolean
	for _, bed in Puzzle.BEDS do
		if not state.watered[bed.id] then
			return false
		end
	end
	return true
end

return Puzzle
