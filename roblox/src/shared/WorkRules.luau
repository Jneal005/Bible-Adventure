--!strict
-- Work done by hand in a story: digging, carrying, pegging, feeding. Each land
-- lists its spots (SPOTS); a goal opens some groups of them at a time. Pure, so
-- it can be tested outside Studio. All of it is Gameplay addition.

local Rules = {}

export type Line = { text: string, label: string }
export type Spot = {
	id: string, -- finishing it sends "do:<id>"
	group: string,
	at: { number }, -- metres in its land; a third number is a height
	object: string,
	action: string,
	hold: number?, -- seconds to hold E
	strokes: number?,
	beat: number?, -- seconds from one beat of a song to the next
	tires: boolean?, -- costs strength (Effort)
	gives: string?, -- puts this in the player's arms, again and again
	takes: string?, -- needs this in the player's arms; "any" is whatever they hold
	after: string?, -- only once that spot is done
	needs: string?, -- can be tried at any time, but only works once that spot is done
	early: Line?, -- what is said when it is tried too soon
	says: Line?,
	sound: string?,
	sends: { [string]: any }?, -- something their screen shows when it is done (a Story cue)
	reach: number?,
}
export type State = { groups: { [string]: boolean }, strokes: { [string]: number }, done: { [string]: boolean }, carry: string? }

-- What can be carried, and how it is named.
Rules.BURDENS = {
	beam = "a beam",
	cluster = "a cluster of grapes, on a staff between two", -- NUM 13:23
	peg = "wooden pegs",
	pitch = "a pot of pitch",
	grain = "a sack of grain",
	fruit = "a jar of dried fruit",
	fodder = "a bundle of fodder",
	water = "a jar of water",
	clay = "a load of clay",
	straw = "an armful of straw",
	brick = "a stack of bricks",
	slime = "a jar of slime",
	pole = "the tent poles",
	tent = "a rolled tent",
	stone = "a stone",
	bread = "a basket of bread",
	milk = "a jar of milk",
	skin = "a full water skin",
	wood = "split wood",
	bags = "a pair of saddle bags",
	cloth = "a bundle of fine cloth",
	chest = "a small chest",
	oil = "a small flask of oil",
	torch = "a burning branch",
	branches = "an armful of green branches",
	grapes = "a bunch of ripe grapes",
	sheaf = "an armful of cut barley",
	roll = "a papyrus roll",
	money = "a bundle of silver",
	meat = "a basket of dried meat",
	bracelets = "gold bracelets",
	ramskin = "rams' skins dyed red",
	pitcher = "a trumpet, and a lamp inside an empty pitcher", -- JDG 7:16
} :: { [string]: string }

function Rules.new(groups: { string }): State
	local open = {}
	for _, group in groups do
		open[group] = true
	end
	return { groups = open, strokes = {}, done = {}, carry = nil }
end

function Rules.ready(state: State, spot: Spot): boolean
	return spot.takes == nil or state.carry == spot.takes or (spot.takes == "any" and state.carry ~= nil)
end
function Rules.open(state: State?, spot: Spot): boolean
	return state ~= nil and state.groups[spot.group] == true and not state.done[spot.id] and (spot.after == nil or state.done[spot.after] == true)
end

-- What comes of using a spot: "closed", "early" (something else comes first), "empty" (it needs something else in the
-- arms), "full" (the arms already hold something), "took", "stroke" or "done".
function Rules.use(state: State, spot: Spot): string
	if not Rules.open(state, spot) then
		return "closed"
	elseif spot.needs and not state.done[spot.needs] then
		return "early"
	elseif spot.gives then
		if state.carry == spot.gives then
			return "full"
		end
		if spot.strokes then -- gathering takes a few strokes before there is anything to carry
			state.strokes[spot.id] = (state.strokes[spot.id] or 0) + 1
			if state.strokes[spot.id] < spot.strokes then
				return "stroke"
			end
			state.strokes[spot.id] = 0
		end
		state.carry = spot.gives -- what was held is set down where it came from
		return "took"
	elseif not Rules.ready(state, spot) then
		return "empty"
	end
	state.strokes[spot.id] = (state.strokes[spot.id] or 0) + 1
	if state.strokes[spot.id] < (spot.strokes or 1) then
		return "stroke"
	end
	state.done[spot.id] = true
	if spot.takes then
		state.carry = nil
	end
	return "done"
end

-- Returns a list of problems with a land's spots; empty means they are good.
function Rules.validate(spots: { Spot }): { string }
	local problems, seen, given = {}, {}, {}
	for _, spot in spots do
		if seen[spot.id] then
			table.insert(problems, spot.id .. " is there twice")
		end
		seen[spot.id] = spot
		if spot.gives then
			given[spot.group .. "/" .. spot.gives] = true
		end
	end
	for _, spot in spots do
		if spot.after and not seen[spot.after] then
			table.insert(problems, spot.id .. " waits for " .. spot.after .. ", which is not there")
		end
		for _, other in spots do -- a spot that gives is never finished, so nothing can wait for it
			if spot.after == other.id and other.gives then
				table.insert(problems, spot.id .. " waits for " .. other.id .. ", which gives and so is never done")
			end
		end
		if spot.needs and not (seen[spot.needs] and spot.early) then
			table.insert(problems, spot.id .. " comes after " .. spot.needs .. ", and must say so")
		end
		for _, item in { spot.gives or spot.takes } do
			if item ~= "any" and not Rules.BURDENS[item] then
				table.insert(problems, spot.id .. ": no such thing as " .. item)
			end
		end
		if spot.takes and spot.takes ~= "any" and not given[spot.group .. "/" .. spot.takes] then
			table.insert(problems, spot.id .. " needs " .. spot.takes .. ", which nothing in its group gives")
		end
	end
	return problems
end

return Rules
