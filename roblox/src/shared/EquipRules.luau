--!strict
-- Rules for what the player has in use, one item per slot (so far only "hand").
-- Pure, so it can be tested outside Studio.

local Rules = {}

-- The next thing for a slot: each carried item that fits, in order, then
-- nothing. Changes "equipped" and returns the new item id, or nil for none.
function Rules.cycle(items: { [string]: any }, carried: { [string]: number }, equipped: { [string]: string }, slot: string): string?
	local fits = {}
	for id, count in carried do
		if items[id] and items[id].slot == slot and count > 0 then
			table.insert(fits, id)
		end
	end
	table.sort(fits, function(a, b)
		return items[a].order < items[b].order
	end)
	local now = equipped[slot]
	local index = if now then table.find(fits, now) else 0
	-- Something no longer carried counts as nothing in use.
	equipped[slot] = fits[(index or 0) + 1]
	return equipped[slot]
end

return Rules
