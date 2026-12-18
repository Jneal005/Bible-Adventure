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

-- The choices this player can see now. Handing something over needs the item,
-- and nobody is offered a thing they already have.
function Rules.choices(dialogue: any, nodeId: string, has: ((string) -> boolean)?): { any }
	local open = {}
	for _, choice in dialogue.nodes[nodeId].choices do
		local canGive = not choice.takes or (has ~= nil and has(choice.takes))
		local canGet = not choice.gives or not (has and has(choice.gives))
		if canGive and canGet then
			table.insert(open, choice)
		end
	end
	return open
end

-- The choice the player picked, or nil when it is not a real one. Numbers arrive
-- from the player's computer, so anything at all may be passed in.
function Rules.choose(dialogue: any, nodeId: string, number: any, has: ((string) -> boolean)?): any
	if not dialogue.nodes[nodeId] or type(number) ~= "number" then
		return nil
	end
	return Rules.choices(dialogue, nodeId, has)[number]
end

-- What the player sees. "verses" (the Verses module) turns a ref into words, and
-- into the reference shown under them.
function Rules.view(dialogue: any, nodeId: string, has: ((string) -> boolean)?, verses: any): any
	local node = dialogue.nodes[nodeId]
	local text = node.text
	if node.ref then
		text = verses and verses.find(node.ref)
		assert(text, "no verse text for " .. node.ref)
	end
	local choices = {}
	for i, choice in Rules.choices(dialogue, nodeId, has) do
		choices[i] = choice.text
	end
	return { speaker = dialogue.speaker, text = text, citation = if node.ref then verses.cite(node.ref) else nil, choices = choices }
end

-- Returns a list of problems; empty means the data is good.
function Rules.validate(dialogue: any, items: { [string]: any }?): { string }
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
		local always = false
		for _, choice in node.choices do
			always = always or not (choice.takes or choice.gives)
			if choice.gives and not (items and items[choice.gives]) then
				problem(id, "gives unknown item " .. choice.gives)
			end
			if choice.takes and not (items and items[choice.takes]) then
				problem(id, "takes unknown item " .. choice.takes)
			end
			if choice.next and not dialogue.nodes[choice.next] then
				problem(id, "leads to missing node " .. choice.next)
			end
		end
		if #node.choices > 0 and not always then
			problem(id, "every choice needs an item, so a player could be stuck")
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
