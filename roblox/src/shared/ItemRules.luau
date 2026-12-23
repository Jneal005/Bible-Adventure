--!strict
-- Rules for carrying things. Pure, so it can be tested outside Studio.

local Rules = {}

-- Adds one. False when the item is unknown or the player has enough already.
function Rules.add(items: { [string]: any }, carried: { [string]: number }, id: string): boolean
	local item = items[id]
	local count = carried[id] or 0
	if not item or count >= item.max then
		return false
	end
	carried[id] = count + 1
	return true
end

-- Takes one away. False when there is none.
function Rules.remove(carried: { [string]: number }, id: string): boolean
	local count = carried[id] or 0
	if count < 1 then
		return false
	end
	carried[id] = if count > 1 then count - 1 else nil
	return true
end

-- What to show, always in the same order.
function Rules.view(items: { [string]: any }, carried: { [string]: number }, equipped: { [string]: string }?): { any }
	local list = {}
	for id, count in carried do
		if items[id] then
			table.insert(list, {
				name = items[id].name,
				count = count,
				order = items[id].order,
				slot = items[id].slot,
				inUse = equipped ~= nil and items[id].slot ~= nil and equipped[items[id].slot] == id,
			})
		end
	end
	table.sort(list, function(a, b)
		return a.order < b.order
	end)
	return list
end

return Rules
