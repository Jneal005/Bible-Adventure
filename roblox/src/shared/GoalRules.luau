--!strict
-- Rules for goals. Pure, so it can be tested outside Studio.

local Rules = {}

-- Marks steps waiting for this event as done. Returns true if anything changed.
function Rules.record(goals: any, done: { [string]: boolean }, event: string): boolean
	local changed = false
	for _, step in goals.steps do
		if step.event == event and not done[step.id] then
			done[step.id] = true
			changed = true
		end
	end
	return changed
end

function Rules.view(goals: any, done: { [string]: boolean }): any
	local steps, all = {}, true
	for i, step in goals.steps do
		local isDone = done[step.id] == true
		steps[i] = { text = step.text, done = isDone }
		all = all and isDone
	end
	return { title = goals.title, steps = steps, allDone = all }
end

-- Returns a list of problems; empty means the data is good.
function Rules.validate(goals: any, knownEvents: { [string]: boolean }): { string }
	local problems, seen = {}, {}
	if #goals.steps == 0 then
		table.insert(problems, "no steps")
	end
	for _, step in goals.steps do
		if seen[step.id] then
			table.insert(problems, "duplicate id " .. step.id)
		end
		seen[step.id] = true
		if step.text == "" then
			table.insert(problems, step.id .. ": no text")
		end
		if not knownEvents[step.event] then
			table.insert(problems, step.id .. ": nothing sends " .. step.event)
		end
	end
	return problems
end

return Rules
