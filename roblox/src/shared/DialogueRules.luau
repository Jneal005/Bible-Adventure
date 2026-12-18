--!strict
-- Runs a conversation. Pure, so it can be tested outside Studio.

local Rules = {}

Rules.MAX_CHOICES = 4
Rules.LABELS = {
	["Scripture"] = true,
	["Historical context"] = true,
	["Creative reconstruction"] = true,
	["Gameplay addition"] = true,
}

-- The node a choice leads to, or nil when the talk ends.
-- The second value is false when the choice is not a real one. Choices arrive
-- from the player's computer, so anything at all may be passed in.
function Rules.choose(dialogue: any, nodeId: string, choice: any): (string?, boolean)
	local node = dialogue.nodes[nodeId]
	if not node or type(choice) ~= "number" or not node.choices[choice] then
		return nodeId, false
	end
	return node.choices[choice].next, true
end

-- What the player sees. findVerse turns a ref into words.
function Rules.view(dialogue: any, nodeId: string, findVerse: ((string) -> string?)?): any
	local node = dialogue.nodes[nodeId]
	local text = node.text
	if node.ref then
		text = findVerse and findVerse(node.ref)
		assert(text, "no verse text for " .. node.ref)
	end
	local choices = {}
	for i, choice in node.choices do
		choices[i] = choice.text
	end
	return { speaker = dialogue.speaker, text = text, ref = node.ref, choices = choices }
end

-- Returns a list of problems; empty means the data is good.
function Rules.validate(dialogue: any): { string }
	local problems = {}
	local function problem(id: string, what: string)
		table.insert(problems, id .. ": " .. what)
	end
	if not dialogue.nodes[dialogue.start] then
		problem("start", "missing node " .. tostring(dialogue.start))
		return problems
	end
	for id, node in dialogue.nodes do
		if not Rules.LABELS[node.label] then
			problem(id, "unknown label")
		end
		if node.label == "Scripture" then
			if not node.ref or node.text then
				problem(id, "scripture needs a ref and no typed text")
			end
		elseif node.ref or not node.text or node.text == "" then
			problem(id, "needs text and no ref")
		end
		if #node.choices == 0 or #node.choices > Rules.MAX_CHOICES then
			problem(id, "needs 1 to " .. Rules.MAX_CHOICES .. " choices")
		end
		for _, choice in node.choices do
			if choice.next and not dialogue.nodes[choice.next] then
				problem(id, "leads to missing node " .. choice.next)
			end
		end
	end
	-- Walk from the start: every node must be reachable, and some choice must end the talk.
	local seen, queue, canEnd = { [dialogue.start] = true }, { dialogue.start }, false
	while #queue > 0 do
		local node = dialogue.nodes[table.remove(queue) :: string]
		for _, choice in node.choices do
			if not choice.next then
				canEnd = true
			elseif dialogue.nodes[choice.next] and not seen[choice.next] then
				seen[choice.next] = true
				table.insert(queue, choice.next)
			end
		end
	end
	if not canEnd then
		problem("start", "the talk can never end")
	end
	for id in dialogue.nodes do
		if not seen[id] then
			problem(id, "can never be reached")
		end
	end
	return problems
end

return Rules
