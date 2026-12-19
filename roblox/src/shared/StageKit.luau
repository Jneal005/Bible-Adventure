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

return {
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
