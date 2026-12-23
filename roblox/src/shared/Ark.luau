--!strict
-- The ark of GEN 6:14-16, at the size the text gives: 300 by 50 by 30 cubits,
-- with a cubit of about 0.45 m. A plain long box with a low roof: the text
-- describes no bow, stern or sail. Planks, ribs and colours are Creative
-- reconstruction. Pure, in metres, drawn round the middle of its floor; its
-- length runs along X and its door is in the south side (+Z).

local Ark = {}

Ark.CUBIT = 0.45
Ark.LONG = 300 * Ark.CUBIT
Ark.WIDE = 50 * Ark.CUBIT
Ark.TALL = 30 * Ark.CUBIT
Ark.BED = 0.9 -- it stands on timbers while it is built
Ark.DOOR = { x = 10, wide = 4, low = 1.5, high = 5.6 } -- from the middle, above the keel
Ark.STAGES = { "keel", "ribs", "hull", "pitched" }

local LONG, WIDE, TALL, BED, DOOR = Ark.LONG, Ark.WIDE, Ark.TALL, Ark.BED, Ark.DOOR
local HALF, SIDE = LONG / 2, WIDE / 2
local ROWS = 9

-- One course of planks along a side, leaving the doorway open.
local function course(kit: any, z: number, low: number, high: number, color: string, open: boolean)
	local function piece(from: number, to: number, a: number, b: number)
		if to - from > 0.01 and b - a > 0.01 then
			kit.add("Block", { to - from, b - a, 0.5 }, { (from + to) / 2, BED + (a + b) / 2, z }, color, { collide = true })
		end
	end
	if not open or high <= DOOR.low or low >= DOOR.high then
		piece(-HALF, HALF, low, high)
		return
	end
	local left, right = DOOR.x - DOOR.wide / 2, DOOR.x + DOOR.wide / 2
	piece(-HALF, left, low, high)
	piece(right, HALF, low, high)
	piece(left, right, low, math.min(high, DOOR.low))
	piece(left, right, math.max(low, DOOR.high), high)
end

function Ark.draw(kit: any, stage: string, resting: boolean?)
	local at = table.find(Ark.STAGES, stage) :: number
	if not resting then
		for k = 0, 14 do
			kit.add("Block", { 0.8, BED, WIDE - 3 }, { -HALF + 4.5 + k * 9, BED / 2, 0 }, "barkDark", { collide = true })
		end
	end
	if at <= 2 then -- the keel and the floor timbers
		for _, z in { -SIDE + 0.4, 0, SIDE - 0.4 } do
			kit.add("Block", { LONG, 0.7, if z == 0 then 1 else 0.6 }, { 0, BED + 0.35, z }, "timber", { collide = true })
		end
		for k = 0, 30 do
			kit.add("Block", { 0.5, 0.4, WIDE }, { -HALF + 0.25 + k * (LONG - 0.5) / 30, BED + 0.85, 0 }, "timberDark", { collide = k % 2 == 0 })
		end
	end
	if at == 2 then
		for k = 0, 22 do
			local x = -HALF + 0.3 + k * (LONG - 0.6) / 22
			for _, side in { -1, 1 } do
				kit.add("Block", { 0.5, TALL, 0.5 }, { x, BED + TALL / 2, side * (SIDE - 0.3) }, if k % 2 == 0 then "timber" else "timberDark", { collide = true })
			end
			kit.add("Block", { 0.45, 0.45, WIDE }, { x, BED + TALL - 0.2, 0 }, "timber")
		end
		for _, y in { 4.4, 8.8 } do
			for _, side in { -1, 1 } do
				kit.add("Block", { LONG, 0.4, 0.4 }, { 0, BED + y, side * (SIDE - 0.7) }, "timberDark")
			end
		end
		course(kit, -SIDE, 0, 3, "timber", false) -- the first planks, on the far side
	end
	if at >= 3 then
		local pitched = at == 4
		for row = 1, ROWS do
			local low, high = (row - 1) * TALL / ROWS, row * TALL / ROWS
			local color = if pitched then (if row % 3 == 0 then "timberDark" else "hull") elseif row % 2 == 0 then "timber" else "timberDark"
			course(kit, SIDE - 0.25, low, high, color, true)
			course(kit, -SIDE + 0.25, low, high, color, false)
			for _, side in { -1, 1 } do
				kit.add("Block", { 0.5, high - low, WIDE }, { side * (HALF - 0.25), BED + (low + high) / 2, 0 }, color, { collide = true })
			end
		end
		for k = 0, 15 do -- posts up the outside
			local x = -HALF + 0.4 + k * (LONG - 0.8) / 15
			for _, side in { -1, 1 } do
				if side < 0 or math.abs(x - DOOR.x) > DOOR.wide / 2 + 0.4 then
					kit.add("Block", { 0.6, TALL, 0.35 }, { x, BED + TALL / 2, side * (SIDE + 0.1) }, "timberDark")
				end
			end
		end
		kit.add("Block", { LONG - 1, 0.3, WIDE - 1 }, { 0, BED + DOOR.low - 0.15, 0 }, "timber", { collide = true })
		-- Darkness within the doorway.
		kit.add("Block", { DOOR.wide + 3, DOOR.high - DOOR.low + 1, 0.3 }, { DOOR.x, BED + (DOOR.low + DOOR.high) / 2, SIDE - 4.5 }, "lurk", { collide = true })
		for _, side in { -1, 1 } do
			kit.add("Block", { 0.3, DOOR.high - DOOR.low + 1, 4 }, { DOOR.x + side * (DOOR.wide / 2 + 0.6), BED + (DOOR.low + DOOR.high) / 2, SIDE - 2.5 }, "lurk")
			kit.add("Block", { 0.35, DOOR.high - DOOR.low + 0.6, 0.6 }, { DOOR.x + side * (DOOR.wide / 2 + 0.15), BED + (DOOR.low + DOOR.high) / 2, SIDE - 0.1 }, "timber")
		end
		kit.add("Block", { DOOR.wide + 0.9, 0.4, 0.6 }, { DOOR.x, BED + DOOR.high + 0.2, SIDE - 0.1 }, "timber")
		if pitched then
			-- A window a cubit high runs under the roof (GEN 6:16).
			local top = BED + TALL
			for k = 0, 44 do
				kit.add("Block", { 0.5, Ark.CUBIT, WIDE - 0.8 }, { -HALF + 0.5 + k * (LONG - 1) / 44, top + Ark.CUBIT / 2, 0 }, "timber")
			end
			kit.add("Block", { LONG - 2, Ark.CUBIT, WIDE - 2 }, { 0, top + Ark.CUBIT / 2, 0 }, "lurk")
			for _, side in { -1, 1 } do -- two low slopes of roof
				local run, rise = SIDE + 0.7, 1.5
				local long = math.sqrt(run * run + rise * rise)
				kit.add("Block", { LONG + 1.4, 0.35, long }, { 0, top + Ark.CUBIT + rise / 2, side * run / 2 }, "timberDark", { axis = { 0, run / long, side * rise / long }, collide = true })
			end
			kit.add("Block", { LONG + 1.4, 0.4, 0.7 }, { 0, top + Ark.CUBIT + 1.6, 0 }, "timber")
		end
	end
end

-- The way up to the door, from ground "down" metres below the keel's timbers.
-- It ends at the doorway; "foot" is how far out it begins.
Ark.FOOT = 12
function Ark.ramp(kit: any)
	local rise, run = BED + DOOR.low, Ark.FOOT
	local long = math.sqrt(rise * rise + run * run)
	kit.add("Block", { DOOR.wide, 0.3, long + 0.3 }, { DOOR.x, rise / 2 - 0.15, SIDE + run / 2 - 0.05 }, "timber", { axis = { 0, run / long, rise / long }, collide = true })
	for k = 1, 8 do -- battens, so hooves do not slip
		local t = k / 9
		kit.add("Block", { DOOR.wide - 0.2, 0.08, 0.16 }, { DOOR.x, rise * (1 - t) + 0.03, SIDE + run * t }, "timberDark")
	end
	for k = 1, 3 do
		local t = k / 4
		for _, side in { -1, 1 } do
			kit.add("Block", { 0.4, rise * (1 - t), 0.4 }, { DOOR.x + side * 1.6, rise * (1 - t) / 2 - 0.15, SIDE + run * t }, "barkDark")
		end
	end
end

-- The door, swung outward and standing open.
function Ark.door(kit: any)
	local tall = DOOR.high - DOOR.low
	kit.add("Block", { 0.3, tall, DOOR.wide }, { DOOR.x - DOOR.wide / 2 - 0.3, BED + DOOR.low + tall / 2, SIDE + DOOR.wide / 2 + 0.2 }, "timber")
	for _, y in { 0.7, tall - 0.7 } do
		kit.add("Block", { 0.4, 0.3, DOOR.wide }, { DOOR.x - DOOR.wide / 2 - 0.3, BED + DOOR.low + y, SIDE + DOOR.wide / 2 + 0.2 }, "timberDark")
	end
end

return Ark
