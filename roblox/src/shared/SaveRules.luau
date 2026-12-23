--!strict
-- Turns progress into a save and back. Pure, so it can be tested outside Studio.
-- Saves are checked when loaded: old, damaged or unknown parts are left out
-- rather than breaking the game.

local NoteRules = require("./NoteRules")
local Naming = require("./Naming")

local Rules = {}

Rules.VERSION = 1

export type Known = {
	goals: any, -- the Goals module
	items: { [string]: any },
	used: { [string]: boolean }, -- ids of things that can be used
	checkpoints: { any },
	look: ((any) -> any)?, -- checks a saved look, or gives nil
	voice: ((any) -> any)?, -- checks the saved reading-aloud choice
	verse: ((any) -> any)?, -- gives something when this reference is real
	animals: { [string]: boolean }?, -- kinds that can be named
	scene: ((any, any) -> any)?, -- gives something when this episode has this scene
	episode: ((any) -> any)?, -- gives something when there is such an episode
}

function Rules.fresh(): any
	return { goals = {}, used = {}, items = {}, equipped = {}, checkpoint = nil, look = nil, verses = {}, notes = {}, names = {}, story = nil, finished = {}, voice = nil }
end

function Rules.encode(data: any): any
	return {
		version = Rules.VERSION,
		goals = table.clone(data.goals),
		used = table.clone(data.used),
		items = table.clone(data.items),
		equipped = table.clone(data.equipped),
		checkpoint = data.checkpoint,
		look = if data.look then table.clone(data.look) else nil,
		verses = table.clone(data.verses),
		notes = table.clone(data.notes),
		names = table.clone(data.names),
		story = if data.story then table.clone(data.story) else nil,
		finished = table.clone(data.finished),
		voice = if data.voice then table.clone(data.voice) else nil,
	}
end

local function asTable(value: any): any
	return if type(value) == "table" then value else {}
end

-- A whole number from 1 to max, or nil.
local function count(value: any, max: number): number?
	if type(value) ~= "number" or value ~= value or value < 1 then
		return nil
	end
	return math.floor(math.min(value, max))
end

-- Returns the progress, or nil and a reason when this save must not be touched.
function Rules.decode(raw: any, known: Known): (any, string?)
	local data = Rules.fresh()
	if raw == nil then
		return data, nil -- a new player
	end
	if type(raw) ~= "table" or type(raw.version) ~= "number" then
		return nil, "the save is damaged"
	end
	if raw.version > Rules.VERSION then
		return nil, "the save is from a newer version of the game"
	end
	local goals, used, items = asTable(raw.goals), asTable(raw.used), asTable(raw.items)
	for _, step in known.goals.steps do
		if goals[step.id] == true then
			data.goals[step.id] = true
		end
	end
	for id in known.used do
		data.used[id] = count(used[id], 1000000)
	end
	for id, item in known.items do
		data.items[id] = count(items[id], item.max)
	end
	-- Only what is really carried, and fits its slot, can be in use.
	for slot, id in asTable(raw.equipped) do
		if type(id) == "string" and known.items[id] and known.items[id].slot == slot and data.items[id] then
			data.equipped[slot] = id
		end
	end
	for _, checkpoint in known.checkpoints do
		if checkpoint.id == raw.checkpoint then
			data.checkpoint = checkpoint.id
		end
	end
	for ref, found in asTable(raw.verses) do
		if found == true and known.verse and known.verse(ref) then
			data.verses[ref] = true
		end
	end
	for ref, text in asTable(raw.notes) do
		local note = NoteRules.clean(text)
		if data.verses[ref] and note and note ~= "" then
			data.notes[ref] = note
		end
	end
	for kind in known.animals or {} do
		data.names[kind] = Naming.clean(asTable(raw.names)[kind])
	end
	local story = asTable(raw.story)
	if known.scene and known.scene(story.episode, story.scene) then
		data.story = { episode = story.episode, scene = story.scene }
	end
	for id, done in asTable(raw.finished) do
		if done == true and known.episode and known.episode(id) then
			data.finished[id] = true
		end
	end
	if known.look then
		data.look = known.look(raw.look)
	end
	if known.voice and raw.voice ~= nil then
		data.voice = known.voice(raw.voice)
	end
	return data, nil
end

-- Runs an action that may fail, up to a number of times, pausing in between.
-- Raises the last error when every try fails.
function Rules.retry(times: number, action: () -> any, pause: () -> ()): any
	local problem: any
	for try = 1, times do
		local ok, result = pcall(action)
		if ok then
			return result
		end
		problem = result
		if try < times then
			pause()
		end
	end
	error(problem, 0)
end

-- Loads a player's progress. canSave is false when loading went wrong, so the
-- game never writes an empty save over good progress.
function Rules.load(store: any, key: string, known: Known): (any, boolean, string?)
	local ok, raw = pcall(store.load, key)
	if not ok then
		return Rules.fresh(), false, "could not load: " .. tostring(raw)
	end
	local data, problem = Rules.decode(raw, known)
	if not data then
		return Rules.fresh(), false, problem
	end
	return data, true, nil
end

function Rules.save(store: any, key: string, data: any): (boolean, string?)
	local ok, problem = pcall(store.save, key, Rules.encode(data))
	return ok, if ok then nil else "could not save: " .. tostring(problem)
end

return Rules
