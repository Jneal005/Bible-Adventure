--!strict
-- Short ways to write a scene down, shared by the newer stages: people, flocks,
-- goals and messages, each line with its content label.

local ADDED = "Gameplay addition"
local PERIOD = "Creative reconstruction"

local function says(...: string): { any }
	local lines = {}
	for _, text in { ... } do
		table.insert(lines, { text = text, label = PERIOD })
	end
	return lines
end
local function one(land: string, who: string, id: string, at: { number }, more: any?): any
	local made = { who = who, id = id, land = land, at = at }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end
local function near(land: string, at: { number }, r: number): any
	return { x = at[1], z = at[2], r = r, land = land }
end
local function with(...: any): { any }
	local all = {}
	for _, list in { ... } do
		if list[1] == nil and next(list) ~= nil then -- one thing, not a list
			table.insert(all, list)
		else
			for _, it in list do
				table.insert(all, it)
			end
		end
	end
	return all
end
-- Sheep or goats standing about a place.
local function flock(land: string, who: string, id: string, at: { number }, count: number, follow: number?): { any }
	local list = {}
	for i = 1, count do
		local a = i * 2.4
		list[i] = one(land, who, id .. i, { at[1] + math.cos(a) * 1.1 * math.sqrt(i), at[2] + math.sin(a) * 1.1 * math.sqrt(i) }, { graze = true, follow = if follow then follow + i else nil })
	end
	return list
end
local function goal(title: string, work: { string }?, parts: { any }): any
	for _, part in parts do
		part.label = ADDED
	end
	return { kind = "goal", title = title, label = ADDED, work = work, parts = parts }
end
local function part(text: string, ...: string): any
	return { text = text, events = { ... } }
end
local function walkTo(text: string, event: string, land: string, at: { number }, r: number): any
	return { text = text, events = { "near:" .. event }, near = near(land, at, r) }
end
local function all(text: string, events: { string }): any
	return { text = text, events = events, need = #events }
end
local function message(title: string, text: string, label: string?): any
	return { kind = "message", title = title, text = text, label = label or ADDED }
end

local function cue(name: string, more: any?): any
	local made = { kind = "cue", cue = name, seconds = 0 }
	for key, value in more or {} do
		(made :: any)[key] = value
	end
	return made
end
local function pause(seconds: number): any
	return { kind = "pause", seconds = seconds }
end
local function steps(...: { any }): { any }
	local list = {}
	for _, some in { ... } do
		for _, step in if some.kind then { some } else some do
			table.insert(list, step)
		end
	end
	return list
end
local function scene(cast: { any }, place: string, light: string?, around: string): { any }
	return {
		cue("sleep", { seconds = 2.5 }),
		cue("people", { cast = cast, afresh = true }),
		{ kind = "travel", place = place },
		cue("light", { light = light, fade = 0.5, seconds = 0.6 }),
		cue("around", { around = around }),
		cue("wake", { seconds = 2.5 }),
	}
end
-- A company that walks together, each keeping its own place in it.
local function drove(land: string, who: string, id: string, at: { number }, count: number, path: { { number } }, more: any?): { any }
	local list = flock(land, who, id, at, count)
	for i, it in list do
		local dx, dz = it.at[1] - at[1], it.at[2] - at[2]
		it.path = {}
		for k, to in path do
			it.path[k] = { to[1] + dx, to[2] + dz }
		end
		for key, value in more or {} do
			it[key] = value
		end
	end
	return list
end

-- Where the eyes turn, who goes where, and what changes.
local function look(land: string, x: number, z: number, high: number?, aside: number?, seconds: number?): any
	return cue("look", { aside = aside or 12, at = { x, z }, high = high or 1.2, land = land, seconds = seconds or 2 })
end
local function go(id: string, path: { { number } }, pace: number?, more: any?): any
	local made = cue("go", { id = id, path = path, pace = pace or 1.4 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function walks(land: string, who: string, id: string, from: { number }, path: { { number } }, pace: number?, more: any?): any
	local made = one(land, who, id, from, { path = path, pace = pace or 1.2 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
local function change(id: string, who: string): any
	return cue("change", { id = id, who = who })
end
local function show(set: string, fade: number?): any
	return cue("show", { set = set, fade = fade or 0.4 })
end
local function hide(set: string, fade: number?): any
	return cue("hide", { set = set, fade = fade })
end
local function hold(on: boolean): any
	return { kind = "hold", on = on }
end
local function bound(it: any?): any
	return { kind = "bound", bound = it }
end
-- To another time or place behind a moment of darkness. With "own" the player is
-- there, in their own clothes; without it they only watch. "more" is whatever
-- else changes in the dark.
local function cut(cast: { any }, place: string, own: boolean, light: string?, around: string, more: { any }?): { any }
	return steps(
		cue("sleep", { seconds = 1.6 }),
		{ kind = "wear", wear = if own then "own" else nil },
		hold(false),
		cue("people", { cast = cast, afresh = true }),
		more or {},
		{ kind = "travel", place = place },
		cue("light", { light = light, fade = 0.5, seconds = 0.6 }),
		cue("around", { around = around }),
		hold(not own),
		cue("wake", { seconds = 2 })
	)
end

return {
	look = look,
	go = go,
	walks = walks,
	change = change,
	show = show,
	hide = hide,
	hold = hold,
	bound = bound,
	cut = cut,
	cue = cue,
	pause = pause,
	steps = steps,
	scene = scene,
	drove = drove,
	ADDED = ADDED,
	PERIOD = PERIOD,
	says = says,
	one = one,
	near = near,
	with = with,
	flock = flock,
	goal = goal,
	part = part,
	walkTo = walkTo,
	all = all,
	message = message,
}
