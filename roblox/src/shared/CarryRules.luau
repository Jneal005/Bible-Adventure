--!strict
-- Rules for things that are carried from spot to spot. Pure, so it can be
-- tested outside Studio. A spot holds one thing, and a person holds one thing.

local Rules = {}

export type State = {
	at: { [string]: string }, -- thing id to spot id; nil while carried
	held: { [any]: string }, -- who carries which thing
	from: { [string]: string }, -- the spot a carried thing was taken from
	spots: { string },
}

-- "homes" says where each thing starts; "spots" lists every place to put one.
function Rules.new(homes: { [string]: string }, spots: { string }): State
	return { at = table.clone(homes), held = {}, from = {}, spots = spots }
end

function Rules.thingAt(state: State, spot: string): string?
	for thing, place in state.at do
		if place == spot then
			return thing
		end
	end
	return nil
end

-- Lifts a thing. Someone already carrying one swaps: theirs goes in its place,
-- and is returned second. Nothing can get stuck, because a swap always works.
function Rules.lift(state: State, who: any, thing: string): (boolean, string?)
	local spot = state.at[thing]
	if not spot then
		return false, nil
	end
	local other = state.held[who]
	if other then
		state.at[other] = spot
		state.from[other] = nil
	end
	state.at[thing] = nil
	state.from[thing] = spot
	state.held[who] = thing
	return true, other
end

-- Sets down what someone carries on an empty spot. Returns the thing, or nil.
function Rules.place(state: State, who: any, spot: string): string?
	local thing = state.held[who]
	if not thing or not table.find(state.spots, spot) or Rules.thingAt(state, spot) then
		return nil
	end
	state.at[thing] = spot
	state.from[thing] = nil
	state.held[who] = nil
	return thing
end

-- Puts back what someone carries when they fall or leave: where it came from,
-- or the first empty spot when that has been taken.
function Rules.putBack(state: State, who: any): string?
	local thing = state.held[who]
	if not thing then
		return nil
	end
	local old = state.from[thing]
	if old and Rules.place(state, who, old) then
		return thing
	end
	for _, spot in state.spots do
		if Rules.place(state, who, spot) then
			return thing
		end
	end
	return nil
end

-- True when every thing is on the spot it belongs on.
function Rules.solved(state: State, wanted: { [string]: string }): boolean
	for thing, spot in wanted do
		if state.at[thing] ~= spot then
			return false
		end
	end
	return true
end

return Rules
