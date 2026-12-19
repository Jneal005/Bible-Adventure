--!strict
-- Inside the ark (GEN 6:14, 16): rooms on "lower, second, and third stories", a
-- door in the side and a window. Only the middle 60 metres are built; the stores
-- beyond stay behind closed walls. How it was laid out is Creative
-- reconstruction. Pure, in metres; the length runs along X, +Z is the south side.

local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Hold"
Land.ORIGIN = { 1300, 1700 }
Land.DECKS = { 0, 4.4, 8.8 }
Land.TOP = 13.2
Land.DOOR = { -18, 11 } -- its hinge is along the sill
local LOW, MIDDLE, HIGH, TOP = 0, 4.4, 8.8, 13.2
local LONG, SIDE = 30, 11 -- half sizes

Land.PLACES = {
	holddoor = { at = { -18, 2, LOW }, face = { -18, 12 } },
	holdround = { at = { -10, 0, LOW }, face = { 10, 0 } },
	window = { at = { 0.6, 7.2, HIGH }, face = { 0.6, 14 } },
}

-- Followers and walkers given no height keep to the lowest deck.
function Land.height(_: number, _: number): number
	return LOW
end
function Land.kind(_: number, _: number, _: number): string
	return "Mud"
end

local MADE = "Creative reconstruction"
Land.SPOTS = {
	-- The daily round of GEN 7:24.
	{ id = "hay", group = "round", at = { 9, 3.2, LOW }, object = "Hay", action = "Take an armful", gives = "fodder" },
	{ id = "cistern", group = "round", at = { -3, 3.2, LOW }, object = "Water jar", action = "Fill a jar", gives = "water" },
	{ id = "feedox", group = "round", at = { 15, 3.4, LOW }, object = "Manger", action = "Feed the oxen", takes = "fodder", sound = "rustle" },
	{ id = "feedgoat", group = "round", at = { -9, 3.4, LOW }, object = "Manger", action = "Feed the goats", takes = "fodder", sound = "rustle" },
	{ id = "waterlion", group = "round", at = { 21, -3.4, LOW }, object = "Trough", action = "Water the lions", takes = "water" },
	{ id = "waterfox", group = "round", at = { 15, 3.4, MIDDLE }, object = "Trough", action = "Water the foxes", takes = "water" },
	{ id = "stall", group = "round", at = { 21, 3.4, LOW }, object = "Empty stall", action = "Clear the old straw", hold = 0.8, strokes = 3, sound = "rustle" },
	{ id = "calm", group = "round", at = { -21, -3.4, LOW }, object = "Frightened sheep", action = "Speak softly to them", hold = 1.5, says = { text = "They press against your hand, and slowly they grow quiet.", label = MADE } },
	{ id = "pitchjar", group = "round", at = { -9, 3.2, MIDDLE }, object = "Pot of pitch", action = "Take it up", gives = "pitch" },
	{ id = "leak", group = "round", at = { 27, -3.6, MIDDLE }, object = "A thin leak", action = "Press pitch into the crack", hold = 0.8, strokes = 2, takes = "pitch", sound = "tap" },
	-- While the dove is out (GEN 8:9-10).
	{ id = "seed", group = "again", at = { -9, 3.2, HIGH }, object = "Sack of seed", action = "Take some seed", gives = "grain" },
	{ id = "feeddove", group = "again", at = { -15, 3.4, HIGH }, object = "Dove loft", action = "Scatter seed", takes = "grain", sound = "wings" },
	{ id = "feedstork", group = "again", at = { 15, -3.4, HIGH }, object = "Stork loft", action = "Scatter seed", takes = "grain", sound = "wings" },
} :: { any }

local function from(kit: any, first: number, name: string)
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end
-- A block from one corner to the other.
local function box(kit: any, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, color: string, soft: boolean?)
	kit.add("Block", { x1 - x0, y1 - y0, z1 - z0 }, { (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2 }, color, { collide = not soft })
end

-- Water under a grey or a clearing sky, seen only from the window.
local function sea(color: string, swell: string): (any) -> ()
	return function(kit: any)
		kit.add("Block", { 520, 1, 420 }, { 0, 0.4, 224 }, color)
		for k = 0, 33 do
			local x, z = -120 + (k * 47) % 240, 16 + k * 5.5
			kit.add("Ball", { 22 + 8 * kit.uneven(k), 0.9, 4 }, { x, 0.95, z }, if k % 4 == 0 then "white" else swell)
		end
	end
end

Land.SETS = {
	shore = { at = { 0, 0, 0 }, draw = function(kit: any) -- what the open door looks out on
		kit.add("Block", { 160, 1, 90 }, { -18, -2.9, 60 }, "soil")
		kit.add("Block", { 160, 1, 90 }, { -18, -2.8, 110 }, "lawnDeep")
		for k = 0, 8 do
			kit.ball({ 26, 14 + 4 * kit.uneven(k), 12 }, { -100 + k * 22, -1, 140 }, "lawnDeep")
		end
	end },
	door = { at = { Land.DOOR[1], Land.DOOR[2], LOW }, draw = function(kit: any) -- let down outward
		kit.add("Block", { 4.2, 0.3, 4.2 }, { 0, -0.15, 2.1 }, "timber", { collide = true })
		for _, z in { 0.8, 3.3 } do
			kit.add("Block", { 4.2, 0.12, 0.4 }, { 0, 0.02, z }, "timberDark")
		end
	end },
	shut = { at = { Land.DOOR[1], Land.DOOR[2], LOW }, draw = function(kit: any)
		kit.add("Block", { 4.2, 4.2, 0.3 }, { 0, 2.1, 0.05 }, "timber", { collide = true })
		for _, y in { 0.8, 3.3 } do
			kit.add("Block", { 4.2, 0.4, 0.12 }, { 0, y, -0.15 }, "timberDark")
		end
	end },
	cover = { at = { 0, 0, TOP }, draw = function(kit: any) -- "the covering of the ark" (GEN 8:13)
		kit.add("Block", { LONG * 2 + 0.6, 0.3, SIDE * 2 + 0.6 }, { 0, 0.3, 0 }, "timberDark", { collide = true })
	end },
	sea = { at = { 0, 0, 0 }, draw = sea("storm", "doveDark") },
	calm = { at = { 0, 0, 0 }, draw = sea("sea", "river") },
	peaks = { at = { 0, 0, 0 }, draw = function(kit: any) -- GEN 8:5
		for i, p in { { -70, 150, 22 }, { -34, 190, 34 }, { 14, 170, 26 }, { 60, 200, 40 }, { 104, 160, 24 }, { -120, 200, 30 } } do
			kit.mountain(p[1], -1, p[2], p[3] * 1.35, p[3], i)
		end
	end },
	loose = { at = { -4, 0.4, LOW }, draw = function(kit: any) -- slides when the ark comes to rest
		for k = 0, 2 do
			kit.ball({ 0.45, 0.45, 0.45 }, { k * 0.8, 0.22, 0.5 * kit.uneven(k) }, if k == 1 then "brick" else "brickDark")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	kit.start("Hull", ox, oz, false, 0)
	-- Floors: the upper two leave room above the ramps.
	box(kit, -LONG, LONG, -0.3, LOW, -SIDE, SIDE, "timber")
	for _, hole in { { -3, 7, -10.3, -7.7, MIDDLE }, { -7, 3, -7.3, -4.7, HIGH } } do
		local x0, x1, z0, z1, y = hole[1], hole[2], hole[3], hole[4], hole[5]
		box(kit, -LONG, x0, y - 0.3, y, -SIDE, SIDE, "timber")
		box(kit, x1, LONG, y - 0.3, y, -SIDE, SIDE, "timber")
		box(kit, x0, x1, y - 0.3, y, -SIDE, z0, "timber")
		box(kit, x0, x1, y - 0.3, y, z1, SIDE, "timber")
		box(kit, x0, x1, y, y + 0.9, z1, z1 + 0.15, "timberDark") -- a rail beside it
	end
	for _, way in { { -7, 7, LOW, MIDDLE, -9 }, { 7, -7, MIDDLE, HIGH, -6 } } do
		local dx, rise = way[2] - way[1], way[4] - way[3]
		local long = math.sqrt(dx * dx + rise * rise)
		local turned = if dx > 0 then 1 else -1
		kit.add("Block", { long + 0.2, 0.25, 2.4 }, { 0, (way[3] + way[4]) / 2 - 0.13, way[5] }, "timberDark", { axis = { -rise / long * turned, math.abs(dx) / long, 0 }, collide = true })
		for k = 1, 9 do
			local t = k / 10
			kit.add("Block", { 0.12, 0.08, 2.3 }, { way[1] + dx * t, way[3] + rise * t + 0.02, way[5] }, "timber")
		end
	end
	-- Walls, in planks. South: the door below, the window above.
	local function wall(x0: number, x1: number, y0: number, y1: number, z: number)
		local rows = math.max(1, math.round((y1 - y0) / 1.1))
		for r = 1, rows do
			box(kit, x0, x1, y0 + (y1 - y0) * (r - 1) / rows, y0 + (y1 - y0) * r / rows, z - 0.15, z + 0.15, if r % 2 == 0 then "timber" else "timberDark")
		end
	end
	wall(-LONG, LONG, LOW - 0.3, TOP, -SIDE - 0.15)
	local dx = Land.DOOR[1]
	wall(-LONG, dx - 2, LOW - 0.3, MIDDLE - 0.3, SIDE + 0.15)
	wall(dx + 2, LONG, LOW - 0.3, MIDDLE - 0.3, SIDE + 0.15)
	box(kit, dx - 2.2, dx + 2.2, 4, MIDDLE - 0.3, SIDE, SIDE + 0.3, "timber")
	wall(-LONG, LONG, MIDDLE - 0.3, HIGH + 0.95, SIDE + 0.15)
	wall(-LONG, -1.4, HIGH + 0.95, HIGH + 2.5, SIDE + 0.15)
	wall(2.6, LONG, HIGH + 0.95, HIGH + 2.5, SIDE + 0.15)
	wall(-LONG, LONG, HIGH + 2.5, TOP, SIDE + 0.15)
	box(kit, -1.6, 2.8, HIGH + 0.85, HIGH + 0.97, SIDE - 0.5, SIDE + 0.4, "timber")
	for _, side in { -1, 1 } do
		for r = 0, 11 do
			local x = side * (LONG + 0.15)
			box(kit, x - 0.15, x + 0.15, -0.3 + r * 1.125, -0.3 + (r + 1) * 1.125, -SIDE, SIDE, if r % 2 == 0 then "timberDark" else "timber")
		end
	end
	kit.start("Beams", ox, oz, false, 0)
	for k = 0, 10 do
		local x = -LONG + k * 6
		box(kit, x - 0.2, x + 0.2, TOP - 0.4, TOP, -SIDE, SIDE, "timberDark", true)
		for _, z in { -3.6, 3.6 } do
			if math.abs(x) > 8 or z > 0 then
				local byDoor = x == Land.DOOR[1] and z > 0
				box(kit, x - 0.18, x + 0.18, if byDoor then MIDDLE else LOW, TOP, z - 0.18, z + 0.18, "timberDark")
			end
		end
	end

	-- Rooms on both sides of each deck.
	for d, y in Land.DECKS do
		kit.start("Rooms" .. d, ox, oz, false, y)
		for k = 0, 10 do
			local x = -LONG + k * 6
			for _, side in { -1, 1 } do
				local byRamp = side < 0 and math.abs(x) < 10
				local byWindow = d == 3 and side > 0 and x > -4 and x < 5
				local byDoor = d == 1 and side > 0 and x == Land.DOOR[1]
				if not byRamp and not byWindow and not byDoor then
					box(kit, x - 0.08, x + 0.08, 0, 1.5, if side > 0 then 3.8 else -SIDE, if side > 0 then SIDE else -3.8, "bark")
				end
				local mid = x + 3
				local openHere = k == 10 or (side < 0 and math.abs(mid) < 9) or (side > 0 and ((d == 1 and mid == -15) or (d == 1 and mid == -21) or (d == 3 and math.abs(mid) < 5)))
				if not openHere then
					box(kit, x + 0.1, x + 5.9, 0.85, 1, side * 3.9 - 0.06, side * 3.9 + 0.06, "timber")
					box(kit, x + 0.1, x + 5.9, 0.35, 0.5, side * 3.9 - 0.06, side * 3.9 + 0.06, "timberDark")
					kit.ball({ 3.6, 0.24, 4 }, { mid, 0.02, side * 7.6 }, "straw")
					box(kit, mid - 0.9, mid + 0.9, 0, 0.4, side * 4.4 - 0.3, side * 4.4 + 0.3, "bark", true) -- a manger
				end
			end
		end
		for _, x in { -24, -8, 8, 24 } do -- oil lamps
			kit.start("Lamps" .. d .. x, ox + x, oz + 3.6, false, y)
			kit.rod({ 0, 3.5, 0 }, { 0, 3.9, 0 }, 0.02, "bark", true)
			kit.ball({ 0.34, 0.2, 0.34 }, { 0, 3.4, 0 }, "brickDark")
			kit.add("Ball", { 0.14, 0.22, 0.14 }, { 0, 3.58, 0 }, "flameLight", { name = "Lamp" })
		end
	end
	-- Stores and tools where the round begins.
	kit.start("Hay", ox + 9, oz + 4.6, false, LOW)
	kit.ball({ 2.4, 1.8, 1.6 }, { 0, 0.5, 0.4 }, "barley")
	kit.start("Cistern", ox - 3, oz + 4.4, false, LOW)
	Houses.pot(kit, 0, 0, 0, "water", 1.8)
	Houses.pot(kit, 1.2, 0.4, 0, "water", 1.4)
	kit.start("PitchJar", ox - 9, oz + 4.2, false, MIDDLE)
	Houses.pot(kit, 0, 0, 0, "pitch", 1.1)
	kit.start("Seed", ox - 9, oz + 4.2, false, HIGH)
	kit.ball({ 0.9, 0.6, 0.7 }, { 0, 0.3, 0 }, "woolTan")
	kit.ball({ 0.6, 0.2, 0.5 }, { 0, 0.58, 0 }, "barley")
	-- Where the family sleep and eat, near the window.
	kit.start("Family", ox + 15, oz + 7, false, HIGH)
	for k = 0, 3 do
		kit.add("Block", { 1.1, 0.12, 2 }, { -2 + k * 1.4, 0.06, 0.8 }, ({ "red", "bluePale", "yellow", "indigoLight" })[k + 1])
	end
	Houses.pot(kit, 2.2, -2, 0, "lurk", 0.7)
	local function mark(id: string, kind: string, x: number, z: number, y: number, draw: () -> ())
		kit.start("Marks", ox + x, oz + z, false, y)
		local first = #kit.specs + 1
		draw()
		from(kit, first, kind .. "_" .. id)
	end
	for id, at in { feedox = { 15, 4.4, LOW }, feedgoat = { -9, 4.4, LOW } } do
		mark(id, "After", at[1], at[2], at[3], function()
			kit.ball({ 1.5, 0.35, 0.5 }, { 0, 0.45, 0 }, "barley")
		end)
	end
	for id, at in { waterlion = { 21, -4.4, LOW }, waterfox = { 15, 4.4, MIDDLE } } do
		mark(id, "After", at[1], at[2], at[3], function()
			kit.add("Block", { 1.6, 0.04, 0.45 }, { 0, 0.42, 0 }, "water")
		end)
	end
	mark("stall", "Before", 21, 7, LOW, function()
		for k = 0, 4 do
			kit.ball({ 1.4, 0.5, 1.1 }, { -1.6 + k * 0.8, 0.18, kit.uneven(k) }, "withered")
		end
	end)
	mark("leak", "Before", 27, -10.8, MIDDLE, function()
		kit.add("Block", { 0.06, 2.4, 0.05 }, { 0, 1.2, 0 }, "water")
		kit.ball({ 1.2, 0.05, 0.7 }, { 0, 0.03, 0.4 }, "water")
	end)
	mark("leak", "After", 27, -10.8, MIDDLE, function()
		kit.add("Block", { 0.4, 1.5, 0.06 }, { 0, 1.6, 0 }, "pitch")
	end)
	for id, at in { feeddove = { -15, 5, HIGH }, feedstork = { 15, -5, HIGH } } do
		mark(id, "After", at[1], at[2], at[3], function()
			for k = 0, 9 do
				kit.ball({ 0.08, 0.05, 0.08 }, { kit.uneven(k) * 1.2, 0.05, kit.uneven(k + 20) * 0.7 }, "barley")
			end
		end)
	end
	return kit.specs
end

return Land
