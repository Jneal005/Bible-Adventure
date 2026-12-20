--!strict
-- Jericho, "the city of palm trees" (DEU 34:3), shut in by its wall (JOS 6:1):
-- a town on a mound by a spring, with Rahab's house "upon the town wall" (2:15)
-- on the side of the mountain, flax on her roof (2:6), and caves in the hills
-- westward (2:22). The plan is Creative reconstruction, and nothing here says
-- that any wall found by digging is the one in Joshua. Pure, in metres; +X is
-- east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Jericho"
Land.ORIGIN = { 3700, 6900 }
Land.GROUND = 100
Land.BLOCKS = 12
Land.GATE = { 22, 0 }
Land.HOUSE = { -19.6, 4 } -- Rahab's
Land.CAVE = { -79, 10 }
Land.ROAD = -54 -- the road under the mountain runs north and south here
Land.SPRING = { 30, -24 }
Land.LAP = 33 -- how far from the middle the march goes round
local WALL, HIGH, PLAIN, ROOF = 22, 8, 2, 3.2

Land.PLACES = {
	jerroad = { at = { 46, 3 }, face = { 22, 0 } },
	jerroof = { at = { -19, 2 }, face = { -19, 12 }, high = ROOF + 0.14 },
	jerfoot = { at = { -32.4, 4 }, face = { -60, 6 } },
	jercave = { at = { -77, 11 }, face = { -50, 8 } },
	jercaptain = { at = { 52, -33 }, face = { 44, -30 } },
	jermarch = { at = { 33, 7 }, face = { 33, -12 } },
	jerlast = { at = { -24, 24 }, face = { -22, 4 } },
	jerdust = { at = { 60, 8 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local out = math.sqrt(x * x + z * z)
	local land = PLAIN + 0.4 * math.sin(x * 0.07 + 2) * math.cos(z * 0.08) * smooth((out - 42) / 10)
	local ramp = smooth((4.6 - math.abs(z)) / 1.6) * (if x > 0 then 1 else 0)
	local side = smooth((30.5 - out) / 6) -- the side of the mound
	local road = math.clamp((39 - x) / 16, 0, 1)
	land += (HIGH - PLAIN) * (side + (math.max(side, road) - side) * ramp)
	local rise = smooth((-58 - x) / 17) -- the mountain
	land += (8.4 + 1.1 * math.sin(z * 0.16) + 0.6 * math.sin(x * 0.4 + z * 0.23)) * rise
	local cave = math.sqrt((x - Land.CAVE[1]) ^ 2 + (z - Land.CAVE[2]) ^ 2)
	land += (PLAIN + 8 - land) * smooth((8 - cave) / 4)
	return land
end
function Land.kind(x: number, z: number, height: number): string
	local out = math.sqrt(x * x + z * z)
	if x < -60 then
		return "Slate"
	elseif math.abs(z) < 2.4 and x > 20 or math.abs(x - Land.ROAD) < 2 or math.abs(out - Land.LAP) < 2.2 then
		return "Sand"
	elseif math.sqrt((x - Land.SPRING[1]) ^ 2 + (z - Land.SPRING[2]) ^ 2) < 20 and height < 4 then
		return "LeafyGrass"
	end
	return if out > 31 and x > -50 then "Grass" else "Ground"
end

-- The march, "going about it once" (JOS 6:11), from the gate side northward.
function Land.lap(from: number, to: number, out: number?): { { number } }
	local list, count = {}, math.max(2, math.ceil(math.abs(to - from) * 24))
	for k = 0, count do
		local a = -(from + (to - from) * k / count) * math.pi * 2
		list[k + 1] = { math.cos(a) * (out or Land.LAP), math.sin(a) * (out or Land.LAP) }
	end
	return list
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "jerflax", group = "flaxhide", at = { -18.6, 5.4 }, high = ROOF, object = "Stalks of flax, laid in rows", action = "Lie under them, and keep still", hold = 3, reach = 5, sound = "rustle", says = line("Dry stalks, and the smell of the field. A voice in the street says Rahab's name. You do not breathe.") },
	{ id = "jercord", group = "cordwork", at = { -21.6, 4 }, high = ROOF, object = "The window, and a cord of scarlet thread", action = "Climb down, hand under hand", strokes = 5, hold = 0.4, reach = 5.4, sound = "groan" },
	{ id = "jerstill", group = "cavehide", at = { -77.4, 10 }, object = "The mouth of the cave, and torches on the road below", action = "Lie flat and keep still", hold = 3, reach = 3.6, sound = "breath" },
	{ id = "jerstilltwo", group = "cavehide", after = "jerstill", at = { -77.4, 10 }, object = "The second night", action = "Lie still again", hold = 2.4, reach = 3.6, sound = "breath", says = line("Fewer torches. They walk more slowly, and they have stopped calling to each other.") },
	{ id = "jershout", group = "shouting", at = { -24, 24 }, object = "The whole people, all together", action = "Shout", hold = 1.2, reach = 60, sound = "shout" },
} :: { any }

local function house(kit: any, x: number, z: number, wide: number, deep: number, tall: number, k: number)
	kit.add("Block", { wide, tall, deep }, { x, tall / 2, z }, ({ "brick", "plaster", "brickDark", "plaster" })[k % 4 + 1], { collide = true })
	kit.add("Block", { wide + 0.4, 0.26, deep + 0.4 }, { x, tall + 0.1, z }, "roofTan")
end
-- One length of the town wall, at an angle.
local function turnAt(i: number): (number, number)
	local a = (i + 0.5) / 28 * math.pi * 2
	return math.cos(a), math.sin(a)
end

Land.SETS = {
	-- The wall as it stood, with the gate, and the houses on it.
	wall = { at = { 0, 0 }, draw = function(kit: any)
		for i = 0, 27 do
			local c, s = turnAt(i)
			if not (c > 0.96) and not (c < 0 and math.abs(s * WALL - Land.HOUSE[2]) < 3.4) then -- the gate, and Rahab's house
				for k = -1, 1 do
					local x, z = c * WALL - s * k * 1.66, s * WALL + c * k * 1.66
					kit.add("Cylinder", { 2.5, 6.6, 2.5 }, { x, 1.3, z }, if (i + k) % 2 == 0 then "brick" else "brickDark", { collide = true })
					kit.add("Cylinder", { 2.8, 0.3, 2.8 }, { x, 4.6, z }, "roofTan")
					if k ~= 0 then
						kit.add("Block", { 0.9, 0.8, 0.9 }, { x + c * 0.7, 5.1, z + s * 0.7 }, "brick")
					end
				end
				kit.add("Cylinder", { 3.6, 2.6, 3.6 }, { c * (WALL + 1.2), -1.6, s * (WALL + 1.2) }, "stone")
			end
		end
		for _, side in { -1, 1 } do
			kit.add("Block", { 5, 7.4, 3.4 }, { 21.6, 3.2, side * 4.1 }, "brickDark", { collide = true })
			kit.add("Block", { 5.4, 0.4, 3.8 }, { 21.6, 7, side * 4.1 }, "roofTan")
		end
		kit.add("Block", { 3, 1.6, 5 }, { 21.6, 5.4, 0 }, "brick")
		-- Rahab's house: its back is the wall, with a window outward. The roof is
		-- walked on.
		local hx, hz = Land.HOUSE[1], Land.HOUSE[2]
		kit.add("Block", { 8, ROOF, 8 }, { hx, ROOF / 2, hz }, "plaster", { collide = true })
		kit.add("Block", { 8.2, 0.16, 8.2 }, { hx, ROOF + 0.04, hz }, "roofTan", { collide = true })
		for _, it in { { 0, -4, 8.2, 0.3 }, { 0, 4, 8.2, 0.3 }, { 4, 0, 0.3, 8.2 }, { -4, 0, 0.3, 8.2 } } do
			kit.add("Block", { it[3], 1, it[4] }, { hx + it[1], ROOF + 0.6, hz + it[2] }, "plaster")
			kit.add("Block", { it[3], 5, it[4] }, { hx + it[1], ROOF + 2.6, hz + it[2] }, "plaster", { hidden = true, collide = true })
		end
		kit.add("Block", { 1.6, 5.4, 6 }, { hx - 4.4, 0.4, hz }, "brick", { collide = true })
		kit.add("Block", { 0.12, 1.1, 1 }, { hx - 5.24, 1.9, hz }, "shade")
		kit.add("Block", { 0.14, 0.14, 1.4 }, { hx - 5.26, 2.5, hz }, "timber")
		kit.add("Block", { 0.12, 2, 1.2 }, { hx + 4.02, 1, hz }, "timberDark")
	end },
	flax = { at = Land.HOUSE, draw = function(kit: any) -- "which she had laid in order upon the roof"
		for row = 0, 4 do
			for k = 0, 9 do
				local z = -2.8 + k * 0.6
				kit.rod({ -1.6 + row * 0.34, ROOF + 0.24 + 0.1 * (row % 2), z }, { 0.5 + row * 0.34, ROOF + 0.26 + 0.1 * (row % 2), z + 0.16 * kit.uneven(k + row) }, 0.11, if (k + row) % 3 == 0 then "dry" else "straw", true)
			end
		end
		for k = 0, 2 do
			kit.rod({ 2.8, ROOF + 0.2, -2.6 + k * 1.1 }, { 2.9, ROOF + 1.2, -2.5 + k * 1.1 }, 0.3, "straw")
		end
	end },
	-- "This line of scarlet thread in the window" (JOS 2:18).
	line = { at = { Land.HOUSE[1] - 5.4, Land.HOUSE[2] }, draw = function(kit: any)
		local y = HIGH - Land.height(Land.HOUSE[1] - 5.4, Land.HOUSE[2])
		kit.chain({ { -0.05, y + 1.5, -0.1 }, { -0.24, y + 1.3, 0 }, { -0.2, y + 0.2, 0.1 }, { -0.28, y - 1, 0 }, { -0.22, y - 2.2, 0.12 } }, 0.07, { "red" })
	end },
	-- "The wall fell down flat" (JOS 6:20): heaps, and nobody in them. How her part
	-- of it fared is not told, so dust hangs there.
	fallen = { at = { 0, 0 }, draw = function(kit: any)
		for i = 0, 27 do
			local c, s = turnAt(i)
			for k = 0, 4 do
				local out = WALL - 1 + k * 1.7
				local across = kit.uneven(i * 5 + k) * 2.2
				local x, z = c * out - s * across, s * out + c * across
				local y = Land.height(x, z) - HIGH
				kit.ball({ 2.6 - k * 0.2, 1.1 - 0.12 * k, 2.2 }, { x, y + 0.1, z }, ({ "brick", "brickDark", "stone", "brick", "brickDark" })[(i + k) % 5 + 1])
				kit.add("Block", { 0.9, 0.5, 0.7 }, { x + 0.8, y + 0.5 - 0.06 * k, z - 0.5 }, if k % 2 == 0 then "brick" else "stone", { axis = { 0.2 * kit.uneven(i + k), 1, 0.3 * kit.uneven(i - k) } })
			end
		end
		for k = 0, 9 do
			local size = 5 + k % 3 * 1.4
			kit.add("Ball", { size, size * 0.8, size }, { Land.HOUSE[1] - 3 + (k % 4 - 1.5) * 3, 1 + k % 3 * 2.2, Land.HOUSE[2] + (k // 4 - 1) * 4.4 }, "sand", { name = "HazeSmoke" })
		end
	end },
	dust = { at = { 0, 0 }, draw = function(kit: any)
		for i = 0, 27 do
			local c, s = turnAt(i)
			for k = 0, 3 do
				local size = 6 + 2 * math.abs(kit.uneven(i + k * 9))
				local out = WALL - 1 + k * 1.6
				kit.add("Ball", { size, size * 0.8, size }, { c * out, -2 + k * 2.4 + kit.uneven(i * 3 + k), s * out }, if (i + k) % 2 == 0 then "sand" else "cloth", { name = "HazeSmoke" })
			end
		end
	end },
	-- JOS 6:24 is read over this: smoke from a great way off, and nothing else.
	smoke = { at = { -2, 0 }, draw = function(kit: any)
		for i = 0, 4 do
			for k = 0, 8 do
				local size = 3 + k * 1.1
				kit.add("Ball", { size, size, size }, { -12 + i * 6 + k * 0.8, 1 + k * 3, (i % 3 - 1) * 8 + k * 0.6 }, if k < 3 then "smoke" else "dove", { name = "HazeSmoke" })
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	-- The houses inside: a street from the gate across to Rahab's door.
	for i, at in { { 13, -8, 6, 5, 3 }, { 13, 8, 6, 5, 3.4 }, { 6, -13, 6, 5, 3.6 }, { 6, 13.4, 6, 5, 3 }, { -2, -8, 6, 6, 4.2 }, { 3, 6.4, 5, 4, 2.8 }, { -3.6, 11, 6, 6, 3.2 }, { -10, -12.4, 7, 5, 3 }, { -11, -5.4, 5, 5, 3.4 }, { -10, 14, 6, 5, 3.6 }, { -17, -8.4, 4, 5, 3 } } do
		start("House" .. i, at[1], at[2])
		house(kit, 0, 0, at[3], at[4], at[5], i)
		local toward = if at[2] > 0 then -1 else 1
		kit.add("Block", { 1.1, 2, 0.1 }, { 0.6, 1, toward * (at[4] / 2 + 0.03) }, "timberDark")
		if i % 3 == 0 then
			kit.add("Block", { 2.6, 1.8, 2.6 }, { -1, at[5] + 1, 0 }, "plaster")
			kit.add("Block", { 3, 0.2, 3 }, { -1, at[5] + 1.9, 0 }, "roofTan")
		end
	end
	for i, at in { { 9, 2.4 }, { 1, -3.6 }, { -8, 2.6 } } do
		start("Jars" .. i, at[1], at[2])
		Camp.jar(kit, 0, 0, 1.2)
		Camp.jar(kit, 0.8, 0.2, 0.9)
	end

	start("Spring", Land.SPRING[1], Land.SPRING[2])
	kit.ball({ 8, 0.16, 6 }, { 0, 0.02, 0 }, "water")
	for k = 0, 13 do
		local a = k * 0.45
		kit.ball({ 1.2, 0.6, 1 }, { math.cos(a) * 4.2, 0.1, math.sin(a) * 3.2 }, if k % 2 == 0 then "stone" else "rock")
	end
	for i = 0, 43 do -- "the city of palm trees"
		local a, out = i * 2.4, 41 + 22 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if math.abs(z) > 5 and x > -46 and not (x > 38 and x < 56 and z < -22 and z > -40) then
			start("Palms" .. i % 4, x, z, 0.1)
			if i % 3 == 0 then
				EdenPlants.draw.palm(kit, 1.1 + 0.2 * kit.uneven(i), i)
			else -- farther off, and plainer
				kit.rod({ 0, 0, 0 }, { 0.3, 5, 0 }, 0.2, "bark")
				for j = 0, 6 do
					local b = j * 0.9 + i
					kit.ball({ 2.2, 0.24, 0.6 }, { 0.3 + math.cos(b) * 1, 5 - 0.1 * (j % 2), math.sin(b) * 1 }, "palmLeaf")
				end
			end
		end
	end
	for row = 0, 6 do -- the flax fields by the road
		for k = 0, 11 do
			start(EdenPlants.SOFT, 46 + k * 1.9, 8 + row * 1.8)
			for j = 0, 2 do
				kit.rod({ j * 0.4, 0, 0 }, { j * 0.42, 0.8, 0.04 }, 0.02, "grass", true)
			end
			kit.ball({ 0.3, 0.14, 0.2 }, { 0.4, 0.82, 0 }, "bluePale")
		end
	end
	-- The mountain: caves in a broken face.
	start("Cave", Land.CAVE[1], Land.CAVE[2])
	kit.ball({ 7, 6.4, 9 }, { -4.6, 2, 0 }, "shade")
	for k = 0, 8 do
		local a = math.pi * k / 8
		kit.ball({ 4, 3, 3.4 }, { -1.8 - 0.6 * math.sin(a), math.sin(a) * 4.2 + 0.2, math.cos(a) * 5 }, if k % 2 == 0 then "rock" else "rockDark", { collide = k < 2 or k > 6 })
	end
	for i = 0, 25 do
		local x, z = -66 - i % 4 * 5, -60 + i * 4.8
		if math.abs(z - Land.CAVE[2]) > 9 then
			start("Crags" .. i % 4, x, z)
			local s = 1 + 0.5 * kit.uneven(i)
			kit.ball({ 4 * s, 3.4 * s, 3.6 * s }, { 0, 0.8, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 2.6 * s, 2.2 * s, 2.8 * s }, { 2 * s, 0.4, 1 }, "stoneDark")
		end
	end
	for i, at in { { -70, 4 }, { -72, 17 }, { -66, 12 }, { -62, 2 }, { -60, 18 } } do
		start("Brush" .. i, at[1], at[2], 0.1)
		Camp.tamarisk(kit, 0.5, i)
	end
	for i = 1, 130 do
		local a, out = i * 2.4, 36 + 46 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x > -60 and math.abs(z) > 3 and math.abs(x - Land.ROAD) > 2.6 then
			start(EdenPlants.SOFT, x, z)
			if i % 7 == 0 then
				kit.ball({ 0.8, 0.5, 0.7 }, { 0, 0.1, 0 }, "rock")
			else
				for k = 1, 3 do
					local b = k * 2 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 2 == 0 then "grass" else "straw", true)
				end
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local WEST, EAST = { "rock", "rockDark" }, { "rockRed", "rock" }
	kit.mountain(-140, 0, 10, 110, 52, 3, WEST)
	kit.mountain(-120, 0, -110, 100, 42, 6, WEST)
	kit.mountain(-120, 0, 120, 100, 40, 9, WEST)
	kit.mountain(190, 0, 0, 120, 34, 12, EAST)
	kit.mountain(150, 0, -130, 110, 28, 15, EAST)
	kit.mountain(140, 0, 140, 110, 28, 18, EAST)

	start("Return", 52, -5)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 180 }, { 80, 0, 1, 180 }, { 0, 72, 180, 1 }, { 0, -72, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
