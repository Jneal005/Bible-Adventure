--!strict
-- Plays an episode one step at a time. Pure, so it can be tested outside Studio.
-- An episode (Episodes/) gives the verses in order; StoryStage says how the
-- beats between them are acted out.

local Stage = require("./StoryStage")

local Rules = {}

Rules.EPISODES = {
	require("./Episodes/Ep01") :: any,
	require("./Episodes/Ep02") :: any,
	require("./Episodes/Ep03") :: any,
	require("./Episodes/Ep04") :: any,
	require("./Episodes/Ep05") :: any,
	require("./Episodes/Ep06") :: any,
	require("./Episodes/Ep07") :: any,
	require("./Episodes/Ep08") :: any,
	require("./Episodes/Ep09") :: any,
	require("./Episodes/Ep10") :: any,
	require("./Episodes/Ep11") :: any,
	require("./Episodes/Ep12") :: any,
	require("./Episodes/Ep13") :: any,
	require("./Episodes/Ep14") :: any,
	require("./Episodes/Ep15") :: any,
	require("./Episodes/Ep16") :: any, -- 15, the book of Job, is not written yet
	require("./Episodes/Ep17") :: any,
	require("./Episodes/Ep18") :: any,
	require("./Episodes/Ep19") :: any,
	require("./Episodes/Ep20") :: any,
	require("./Episodes/Ep21") :: any,
	require("./Episodes/Ep22") :: any,
	require("./Episodes/Ep23") :: any,
	require("./Episodes/Ep24") :: any,
	require("./Episodes/Ep25") :: any,
	require("./Episodes/Ep26") :: any,
	require("./Episodes/Ep27") :: any,
	require("./Episodes/Ep28") :: any,
	require("./Episodes/Ep29") :: any,
	require("./Episodes/Ep30") :: any,
	require("./Episodes/Ep31") :: any,
	require("./Episodes/Ep32") :: any,
	require("./Episodes/Ep33") :: any,
	require("./Episodes/Ep34") :: any,
	require("./Episodes/Ep35") :: any,
	require("./Episodes/Ep36") :: any,
	require("./Episodes/Ep37") :: any,
	require("./Episodes/Ep38") :: any,
	require("./Episodes/Ep39") :: any,
	require("./Episodes/Ep40") :: any,
	require("./Episodes/Ep41") :: any,
	require("./Episodes/Ep42") :: any,
	require("./Episodes/Ep43") :: any,
	require("./Episodes/Ep44") :: any,
	require("./Episodes/Ep45") :: any,
	require("./Episodes/Ep46") :: any,
	require("./Episodes/Ep47") :: any,
	require("./Episodes/Ep48") :: any,
	require("./Episodes/Ep49") :: any,
	require("./Episodes/Ep50") :: any,
	require("./Episodes/Ep51") :: any,
	require("./Episodes/Ep52") :: any,
	require("./Episodes/Ep53") :: any,
	require("./Episodes/Ep54") :: any,
	require("./Episodes/Ep55") :: any,
	require("./Episodes/Ep56") :: any,
	require("./Episodes/Ep57") :: any,
	require("./Episodes/Ep58") :: any,
	require("./Episodes/Ep59") :: any,
	require("./Episodes/Ep60") :: any,
	require("./Episodes/Ep61") :: any,
	require("./Episodes/Ep62") :: any,
	require("./Episodes/Ep63") :: any,
	require("./Episodes/Ep64") :: any,
	require("./Episodes/Ep65") :: any,
	require("./Episodes/Ep66") :: any,
	require("./Episodes/Ep67") :: any,
}
Rules.KINDS = { verse = true, goal = true, cue = true, message = true, pause = true, naming = true, choice = true, order = true, wear = true, travel = true, hold = true, raid = true, bound = true, reflection = true }

export type Run = { episode: any, steps: { any }, at: number, seen: { [string]: boolean } }

function Rules.episode(id: any): any
	for _, episode in Rules.EPISODES do
		if episode.id == id then
			return episode
		end
	end
	return nil
end

-- Only episodes that have been staged can be played.
function Rules.playable(): { any }
	local ready = {}
	for _, episode in Rules.EPISODES do
		if Stage.SCENES[episode.id] then
			table.insert(ready, episode)
		end
	end
	return ready
end

function Rules.scene(episodeId: any, sceneId: any): any
	local scenes = if type(episodeId) == "string" then Stage.SCENES[episodeId] else nil
	return if scenes and type(sceneId) == "string" then scenes[sceneId] else nil
end

-- The verses of a scripture beat: one, or a passage read one verse at a time.
function Rules.verses(beat: any): { string }
	return beat.verses or { beat.ref }
end
local function holds(scene: any, ref: string): boolean
	for _, beat in scene.beats do
		if beat.type == "scripture" and table.find(Rules.verses(beat), ref) then
			return true
		end
	end
	return false
end

function Rules.steps(episode: any): { any }
	local steps = {}
	local function act(scene: any, list: { any }?)
		for _, step in list or {} do
			local copy = table.clone(step)
			copy.scene = scene.id
			table.insert(steps, copy)
		end
	end
	for _, scene in episode.scenes do
		local staged = Stage.SCENES[episode.id][scene.id]
		for i, beat in scene.beats do
			if beat.type == "scripture" then
				local speaker = if type(beat.speaker) == "table" then table.concat(beat.speaker, " / ") else beat.speaker
				for _, ref in Rules.verses(beat) do
					act(scene, staged.before and staged.before[ref])
					if not (staged.found and table.find(staged.found, ref)) then
						table.insert(steps, { kind = "verse", scene = scene.id, title = scene.title, ref = ref, speaker = speaker })
					end
				end
			else
				act(scene, staged.beats[i])
			end
		end
	end
	table.insert(steps, { kind = "reflection", scene = episode.scenes[#episode.scenes].id })
	return steps
end

-- Starts an episode, or goes on from the beginning of a scene.
function Rules.start(episode: any, sceneId: string?): Run
	local steps = Rules.steps(episode)
	local at = 1
	for i, step in steps do
		if step.scene == sceneId then
			at = i
			break
		end
	end
	return { episode = episode, steps = steps, at = at, seen = {} }
end

-- Where a chapter of the Bible begins in the story: the first scene, in a
-- playable episode, that reads a verse of it. Nil when no episode reads it.
function Rules.chapterStart(book: string, chapter: number): (string?, string?)
	local prefix = book .. " " .. chapter .. ":"
	for _, episode in Rules.playable() do
		for _, step in Rules.steps(episode) do
			if step.kind == "verse" and string.sub(step.ref, 1, #prefix) == prefix then
				return episode.id, step.scene
			end
		end
	end
	return nil, nil
end

function Rules.current(run: Run): any
	return run.steps[run.at]
end

-- What the player has done counts even before it is asked for, so nobody has to
-- do the same thing twice.
function Rules.saw(run: Run, event: string): boolean
	if run.seen[event] then
		return false
	end
	run.seen[event] = true
	return true
end

local function progress(run: Run, part: any): (number, number)
	local done = 0
	if part.like then
		for event in run.seen do
			done += if string.find(event, part.like) then 1 else 0
		end
	else
		for _, event in part.events do
			done += if run.seen[event] then 1 else 0
		end
	end
	local need = part.need or 1
	return math.min(done, need), need
end

function Rules.goalDone(run: Run, goal: any): boolean
	for _, part in goal.parts do
		local done, need = progress(run, part)
		if done < need then
			return false
		end
	end
	return true
end

-- The same shape the goals panel already draws.
function Rules.goalView(run: Run, goal: any): any
	local steps, all = {}, true
	for i, part in goal.parts do
		local done, need = progress(run, part)
		steps[i] = { text = part.text .. (if need > 1 then " (" .. done .. " of " .. need .. ")" else ""), done = done >= need }
		all = all and done >= need
	end
	return { title = goal.title, steps = steps, allDone = all }
end

-- Which scroll a thing opens for this player now.
function Rules.reads(run: Run?, id: string, usual: string): string
	local changes = run and Stage.UNTIL[run.episode.id]
	local change = changes and changes[id]
	if run and change then
		for i, step in run.steps do
			if step.ref == change.ref and i >= run.at then
				return change.reads -- that verse is still to come
			end
		end
	end
	return usual
end

-- What follows the verse being shown now (StoryStage "when").
function Rules.after(run: Run): any
	local step = Rules.current(run)
	local scene = Rules.scene(run.episode.id, step.scene)
	return scene.when and scene.when[step.ref]
end

-- Words that are the player's own to say: all of a verse spoken by the person
-- they are, or the part of it from where that person begins (a scene's
-- "replies"). The words themselves always come from the verse.
function Rules.own(run: Run): any
	local step = Rules.current(run)
	local scene = Rules.scene(run.episode.id, step.scene)
	local from = scene.replies and scene.replies[step.ref]
	if from then
		return { from = from }
	end
	return if step.speaker and step.speaker == (scene.as or "Adam") then { from = 1 } else nil
end

-- What a thing says in place of its usual words, while a goal asks for it.
function Rules.says(run: Run?, id: string): any
	local step = run and Rules.current(run)
	return step and step.says and step.says[id]
end

-- Where to begin: the scene left off at, or the first episode not yet finished,
-- or the first of all.
function Rules.next(story: { episode: string, scene: string }?, finished: { [string]: boolean }): (any, string?)
	if story and Rules.scene(story.episode, story.scene) then
		return Rules.episode(story.episode), story.scene
	end
	local ready = Rules.playable()
	for _, episode in ready do
		if not finished[episode.id] then
			return episode, nil
		end
	end
	return ready[1], nil
end

-- What can be done next, outside the story: what the corner of the screen says
-- when the first tasks are over, and what is offered. Never empty, so that nobody
-- is left with nothing to do. "go": "story", or a place to walk to.
export type Ahead = { title: string, text: string, steps: { string }, offers: { { text: string, go: string? } } }
function Rules.ahead(story: { episode: string, scene: string }?, finished: { [string]: boolean }): Ahead
	local over = true
	for _, episode in Rules.playable() do
		over = over and finished[episode.id] == true
	end
	if over and not story then
		return {
			title = "The end of the story so far",
			text = "You have finished every part that is ready. More of the story is being made.",
			steps = { "Hear the story again, at the story stone", "Walk in the garden, from the standing stone", "Read your verses in the journal" },
			offers = { { text = "Walk in the garden", go = "eden" }, { text = "Hear the story again from the beginning", go = "story" }, { text = "Stay here in the village" } },
		}
	end
	local episode = Rules.next(story, finished)
	local name = (if story then 'Go on with "' else 'Begin "') .. episode.title .. '"'
	return {
		title = "The story",
		text = if story then "Your place in the story is kept." else "The story is ready when you are.",
		steps = { "At the story stone: " .. string.lower(string.sub(name, 1, 1)) .. string.sub(name, 2) },
		offers = { { text = name, go = "story" }, { text = "Not yet. I will look around first" } },
	}
end

-- What is said when a part ends.
function Rules.farewell(finished: { [string]: boolean }): string
	for _, episode in Rules.playable() do
		if not finished[episode.id] then
			return 'You have come to the end of this part. The story stone will take you on to "' .. episode.title .. '".'
		end
	end
	return "You have come to the end of the story so far. Your verses are kept in your journal."
end

-- Returns a list of problems; empty means the staging fits its episode.
function Rules.validate(episode: any, places: { [string]: any }, events: { [string]: boolean }): { string }
	local problems = {}
	local scenes = Stage.SCENES[episode.id]
	local real = {}
	for _, scene in episode.scenes do
		real[scene.id] = true
		local staged = scenes[scene.id]
		local function problem(what: string)
			table.insert(problems, episode.id .. " " .. scene.id .. ": " .. what)
		end
		if not staged then
			problem("not staged")
			continue
		end
		if staged.place and not places[staged.place] then
			problem("no such place " .. staged.place)
		end
		for i, beat in scene.beats do
			local acted = staged.beats[i] ~= nil or (staged.later ~= nil and staged.later[i] ~= nil)
			if beat.type == "scripture" then
				if acted then
					problem("beat " .. i .. " is a scripture and needs no staging")
				end
			elseif not acted and beat.type ~= "note" then -- a note says how to show things, and may need a step
				problem("beat " .. i .. " is not acted out")
			end
		end
		local acted = {}
		for i, steps in staged.beats do
			if not scene.beats[i] then
				problem("there is no beat " .. i)
			end
			table.insert(acted, steps)
		end
		for ref, steps in staged.before or {} do
			if not holds(scene, ref) then
				problem(ref .. " has something before it but is not in this scene")
			end
			table.insert(acted, steps)
		end
		local edges = {} -- a boundary tells when the player comes up to it
		if staged.bound then
			edges["edge:" .. staged.bound.id] = true
		end
		for _, steps in acted do
			for _, step in steps do
				if step.kind == "raid" and step.part == "line" then
					edges["line:held"] = true
				elseif step.kind == "bound" and step.bound then
					edges["edge:" .. step.bound.id] = true
				elseif step.cue == "bite" and step.event then -- NUM 21:9, "when he beheld"
					edges[step.event] = true
				end
			end
		end
		for _, steps in acted do
			for _, step in steps do
				if not Rules.KINDS[step.kind] then
					problem("unknown step " .. tostring(step.kind))
				end
				for _, part in step.parts or {} do
					local possible = part.events or {}
					if part.like then
						possible = {}
						for event in events do
							if string.find(event, part.like) then
								table.insert(possible, event)
							end
						end
					end
					if #possible < (part.need or 1) then
						problem("cannot be done: " .. part.text)
					end
					for _, event in possible do
						if not events[event] and not edges[event] and not (part.near and string.find(event, "^near:")) then
							problem("nothing sends " .. event)
						end
					end
				end
			end
		end
		for ref in staged.when or {} do
			if not holds(scene, ref) then
				problem(ref .. " has something after it but is not in this scene")
			end
		end
		for _, ref in staged.found or {} do
			if not holds(scene, ref) then
				problem(ref .. " is not in this scene")
			end
		end
	end
	for id in scenes do
		if not real[id] then
			table.insert(problems, episode.id .. ": no scene " .. id)
		end
	end
	return problems
end

return Rules
