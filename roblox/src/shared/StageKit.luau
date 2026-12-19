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
		if list.who then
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

return {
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
