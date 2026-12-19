--!strict
-- Rules for checkpoints. Pure, so it can be tested outside Studio.

local Rules = {}

-- The checkpoint someone is standing at, or nil. Position is in metres.
-- Height counts too, so walking under a platform does not count as being on it.
function Rules.reached(checkpoints: { any }, x: number, y: number, z: number): any
	for _, c in checkpoints do
		local dx, dy, dz = x - c.at[1], y - c.at[2], z - c.at[3]
		if dx * dx + dz * dz <= c.radius * c.radius and dy > -0.5 and dy < 2 then
			return c
		end
	end
	return nil
end

function Rules.find(checkpoints: { any }, id: string?): any
	for _, c in checkpoints do
		if c.id == id then
			return c
		end
	end
	return nil
end

return Rules
