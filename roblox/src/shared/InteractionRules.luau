--!strict
-- Rules for using things in the world. Pure, so it can be tested outside Studio.

local Rules = {}

Rules.COOLDOWN = 0.5 -- seconds between uses
Rules.LABELS = {
	["Scripture"] = true,
	["Historical context"] = true,
	["Creative reconstruction"] = true,
	["Gameplay addition"] = true,
}

Rules.PLACES = { eden = true, home = true } -- where a "goes" can lead (Travel)

-- Which line to show, given how many times this was used before.
function Rules.lineFor(interaction: any, timesUsed: number): any
	return interaction.lines[math.min(timesUsed + 1, #interaction.lines)]
end

function Rules.ready(lastUsed: number?, now: number): boolean
	return lastUsed == nil or now - lastUsed >= Rules.COOLDOWN
end

-- Returns a list of problems; empty means the data is good.
function Rules.validate(interactions: { any }, partNames: { string }, items: { [string]: any }?, scrolls: { [string]: any }?): { string }
	local problems, seen = {}, {}
	for _, it in interactions do
		if seen[it.id] then
			table.insert(problems, "duplicate id " .. it.id)
		end
		seen[it.id] = true
		if it.range <= 0 then
			table.insert(problems, it.id .. ": range must be positive")
		end
		if #it.lines == 0 then
			table.insert(problems, it.id .. ": no lines")
		end
		for _, line in it.lines do
			if line.text == "" or not Rules.LABELS[line.label] then
				table.insert(problems, it.id .. ": empty text or unknown label")
			elseif line.label == "Scripture" then
				table.insert(problems, it.id .. ": scripture must come from the verse data, not be typed here")
			end
		end
		if it.gives and not (items and items[it.gives]) then
			table.insert(problems, it.id .. ": gives unknown item " .. it.gives)
		end
		if it.reads and not (scrolls and scrolls[it.reads]) then
			table.insert(problems, it.id .. ": reads unknown scroll " .. it.reads)
		end
		if it.goes and not Rules.PLACES[it.goes] then
			table.insert(problems, it.id .. ": goes to unknown place " .. it.goes)
		end
		local found = false
		for _, name in partNames do
			found = found or string.find(name, it.part) ~= nil
		end
		if not found then
			table.insert(problems, it.id .. ": no part matches " .. it.part)
		end
	end
	return problems
end

return Rules
