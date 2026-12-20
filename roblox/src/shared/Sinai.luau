--!strict
-- The plain before the mount, where Israel camped (EXO 19:1-2), with its stream,
-- the bounds round the mount (19:12), and the altar under the hill with twelve
-- pillars (24:4). Which mountain it was is debated: this one is like no real one,
-- and the plan is Creative reconstruction. Nothing is drawn on the top but cloud,
-- smoke and fire (19:18). Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Sinai"
Land.ORIGIN = { 3700, 5300 }
Land.GROUND = 100
Land.BLOCKS = 16
local LEVEL = 1.8
Land.HOME = { -14, 20 }
Land.STREAM = -50 -- how far west it runs
Land.ALTAR = { 28, -12 }
Land.MOUNT = { 0, -128 }
Land.CALF = { 30, 4 }
Land.BROKEN = { 7, -18 }
Land.PAVEMENT = { 58, -44 }
-- "Thou shalt set bounds unto the people round about" (EXO 19:12).
Land.LINE = { { -86, -18 }, { -44, -23 }, { 0, -26 }, { 44, -23 }, { 86, -18 }, { 86, 66 }, { -86, 66 } }

Land.PLACES = {
	mntcamp = { at = { -6, 26 }, face = { 0, -40 } },
	mntready = { at = { -8, 15 }, face = { -14, 20 } },
	mntdawn = { at = { -7, 13 }, face = { 0, -60 } },
	mntfoot = { at = { -3, -20 }, face = { 0, -60 } },
	mntaltar = { at = { 22, -1 }, face = { 28, -12 } },
	mntpave = { at = { 58, -37 }, face = { 58, -60 } },
	mntedge = { at = { 11, 10 }, face = { 32, 4 } },
	mntbroken = { at = { 5, -10 }, face = { 8, -50 } },
	mntgate = { at = { -24, 14 }, face = { -32, 2 } },
	mntnight = { at = { -8, 9 }, face = { 0, -60 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function stream(z: number): number
	return Land.STREAM + 3 * math.sin(z * 0.09)
end

function Land.height(x: number, z: number): number
	local dunes = 0.7 * math.sin(x * 0.07 + 2) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.2 + z * 0.14)
	local land = LEVEL + (dunes + 0.5) * smooth((math.abs(x) - 34) / 16) * smooth((math.abs(x - stream(z)) - 4) / 8)
	land += 9 * smooth((-z - 30) / 34) + 4 * smooth((z - 50) / 18) -- up to the foot of the mount
	local flat = smooth((20 - apart(x, z, Land.PAVEMENT)) / 8)
	land += (8 - land) * flat
	return land - 1.1 * smooth((3.4 - math.abs(x - stream(z))) / 2)
end
function Land.kind(x: number, z: number, _: number): string
	if math.abs(x - stream(z)) < 2.6 then
		return "Mud"
	elseif math.abs(x - stream(z)) < 6 + 1.6 * math.sin(z * 0.4) and z > -34 then
		return "LeafyGrass"
	end
	return if z < -34 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
local WASH = { { -46.4, 6 }, { -45.6, 10 } }
Land.MARKS = { { -13, -23.6 }, { -5, -24.2 }, { 4, -24.2 }, { 12, -23.6 } }
Land.STRAYS = { { -26, -20 }, { -1, -21.6 }, { 20, -20.6 } }
Land.SPOTS = {
	{ id = "mntpegone", group = "pitching", at = { -17.4, 16.6 }, object = "A tent rope, and a peg", action = "Drive the peg in", hold = 0.4, strokes = 3, reach = 3, sound = "dig" },
	{ id = "mntpegtwo", after = "mntpegone", group = "pitching", at = { -10.6, 16.6 }, object = "A tent rope, and a peg", action = "Drive the peg in", hold = 0.4, strokes = 3, reach = 3, sound = "dig" },
	{ id = "mntpole", group = "pitching", at = { -14, 18 }, object = "The tent pole", action = "Lift it, all of you together", hold = 1.2, reach = 3, sound = "groan", after = "mntpegtwo" },
	{ id = "mntstream", group = "pitching", at = { -46.2, 8 }, object = "A stream, coming down from the mountain", action = "Drink, and fill the skins", hold = 0.6, reach = 3.4, sound = "rustle" },
	{ id = "mntflock", group = "pitching", at = { -38, 22 }, object = "Good grazing, near the water", action = "Call the flock here", hold = 0.4, reach = 3.6, sound = "bleat" },
	{ id = "mntanswer", group = "answering", at = { -6, 22 }, object = "All the people are answering", action = "Answer with them", hold = 0.4, reach = 9, sound = "shout" },
	{ id = "mntwashone", group = "washing", at = WASH[1], object = "Your father's coat, stiff with dust", action = "Wash it in the stream", hold = 0.4, strokes = 3, reach = 3, sound = "rustle" },
	{ id = "mntwashtwo", after = "mntwashone", group = "washing", at = WASH[2], object = "Your own clothes", action = "Wash them in the stream", hold = 0.4, strokes = 3, reach = 3, sound = "rustle" },
	{ id = "mntdry", group = "washing", at = { -40, 8 }, object = "A rope between two poles", action = "Hang them up to dry", hold = 0.8, reach = 3, sound = "rustle", after = "mntwashtwo" },
} :: { any }
for i, at in Land.MARKS do
	table.insert(Land.SPOTS, { id = "mntmark" .. i, group = "bounding", at = { at[1], at[2] + 0.8 }, object = "A gap in the line of stones", action = "Set up a marker", hold = 0.4, strokes = 2, reach = 3, sound = "dig" })
end
for i, at in Land.STRAYS do
	table.insert(Land.SPOTS, { id = "mntstray" .. i, group = "bounding", at = at, object = "A lamb, going toward the mountain", action = "Turn it back", hold = 0.5, reach = 3.4, sound = "bleat", sends = { kind = "cue", cue = "follow", id = "stray" .. i } })
end

local function marker(kit: any, x: number, y: number, z: number, n: number)
	for k = 0, 3 do
		kit.ball({ 0.7 - k * 0.1, 0.4, 0.62 - k * 0.08 }, { x + 0.07 * math.sin(k * 2 + n), y + 0.16 + k * 0.3, z }, if (k + n) % 2 == 0 then "stone" else "stoneDark")
	end
	kit.rod({ x, y, z }, { x + 0.05, y + 1.9, z }, 0.045, "bark", true)
	kit.add("Block", { 0.5, 0.3, 0.04 }, { x + 0.28, y + 1.7, z }, "red")
end

-- The top of the mount, in metres above the ground where a set is begun.
local PEAK = Land.MOUNT
local FOOT = Land.height(PEAK[1], PEAK[2])
Land.SETS = {
	tent = { at = { -14, 21 }, draw = function(kit: any)
		Camp.tent(kit, 2)
	end },
	bundle = { at = { -14, 21 }, draw = function(kit: any) -- the same tent, rolled up
		kit.rod({ -1.8, 0.3, 0 }, { 1.8, 0.3, 0 }, 0.28, "doveDark", true)
		for k = 0, 2 do
			kit.rod({ -1.6, 0.1 + k * 0.1, 1 + k * 0.2 }, { 1.7, 0.1, 1.1 + k * 0.16 }, 0.05, "bark", true)
		end
	end },
	washing = { at = { -40, 8 }, draw = function(kit: any)
		for _, z in { -2, 2 } do
			kit.rod({ 0, 0, z }, { 0, 1.8, z }, 0.05, "bark", true)
		end
		kit.rod({ 0, 1.7, -2 }, { 0, 1.7, 2 }, 0.015, "straw", true)
		for i, color in { "bluePale", "woolTan", "white" } do
			kit.add("Block", { 0.05, 0.95, 0.9 }, { 0, 1.22, (i - 2) * 1.15 }, color, { name = "After_mntdry" })
		end
	end },
	markers = { at = { 0, 0 }, draw = function(kit: any)
		local base = Land.height(0, 0)
		for i = 0, 22 do
			local x = -84 + i * 7.6
			if math.abs(x) > 17 then
				local z = -25.4 + 7 * (math.abs(x) / 86) ^ 1.3
				marker(kit, x, Land.height(x, z) - base, z, i)
			end
		end
		for i, at in Land.MARKS do
			local first = #kit.specs + 1
			marker(kit, at[1], Land.height(at[1], at[2]) - base, at[2], i)
			for k = first, #kit.specs do
				kit.specs[k].name = "After_mntmark" .. i
			end
		end
	end },
	cloud = { at = PEAK, draw = function(kit: any) -- "a thick cloud upon the mount" (EXO 19:16)
		for k = 0, 59 do -- dark beneath and light above, in one bank round the top
			local a, out = k * 2.4, 5.2 * math.sqrt(k)
			local rise = 22 * (1 - out / 42) * (k % 3) / 2
			local size = 21 + 5 * math.abs(kit.uneven(k)) - out * 0.16
			kit.ball({ size * 1.15, size * 0.82, size }, { math.cos(a) * out * 1.25, 64 - FOOT + rise, math.sin(a) * out * 0.6 + 14 }, if k % 3 == 0 then "storm" elseif k % 3 == 1 then "doveDark" else "smoke", { name = "Cloud" })
		end
	end },
	fire = { at = PEAK, draw = function(kit: any) -- 19:18: "the LORD descended upon it in fire: and the smoke thereof ascended"
		for k = 0, 29 do
			local a, out = k * 2.4, 4.6 * math.sqrt(k)
			local tall = 34 + 16 * math.abs(kit.uneven(k)) - out * 0.9
			kit.ball({ 6 + 3 * math.abs(kit.uneven(k + 2)), tall, 6 }, { math.cos(a) * out * 1.4 - 4, 67 - FOOT + tall * 0.36 - out * 0.5, math.sin(a) * out * 0.3 + 1 }, if k % 3 == 0 then "flameGlow" else "flameDeep", { name = "Flame" .. k })
		end
		for k = 0, 43 do -- as of a furnace: one great column, wider as it goes up
			local up = k // 2
			local size = 17 + up * 1.7
			kit.ball({ size * 1.1, size * 0.85, size }, { (if k % 2 == 0 then -1 else 1) * size * 0.34 + up * 1.3 + 3 * math.sin(k * 1.7), 92 - FOOT + up * 7, 8 + 4 * math.cos(k * 2.3) }, if up < 5 then "storm" elseif up < 12 then "doveDark" else "smoke", { name = "Cloud" })
		end
	end },
	bolt = { at = PEAK, draw = function(kit: any)
		local x, y = 14, 150
		for k = 0, 8 do
			local nx, ny = x + (if k % 2 == 0 then -9 else 6) - 2 * kit.uneven(k), y - 10
			kit.rod({ x, y - FOOT, 22 }, { nx, ny - FOOT, 22 }, 0.7 - k * 0.05, "snow", true)
			kit.specs[#kit.specs].name = "Flame" .. k
			x, y = nx, ny
		end
	end },
	calf = { at = Land.CALF, draw = function(kit: any) -- "a molten calf", and Aaron "built an altar before it" (EXO 32:4-5)
		Camp.altar(kit, 3, 5)
		kit.add("Block", { 3.4, 1.1, 2.2 }, { 2.6, 0.55, 0 }, "stoneDark", { collide = true })
		kit.add("Block", { 2.8, 0.8, 1.7 }, { 2.6, 1.5, 0 }, "stone", { collide = true })
		local x, y, b = 2.6, 1.9, 1.5
		kit.ball({ 1.5 * b, 0.66 * b, 0.6 * b }, { x, y + 0.95 * b, 0 }, "gold")
		kit.ball({ 0.6 * b, 0.62 * b, 0.56 * b }, { x - 0.55 * b, y + 1.02 * b, 0 }, "gold")
		kit.ball({ 0.56 * b, 0.36 * b, 0.34 * b }, { x - 1.05 * b, y + 1.4 * b, 0 }, "gold")
		kit.ball({ 0.24 * b, 0.22 * b, 0.26 * b }, { x - 1.3 * b, y + 1.34 * b, 0 }, "yellow")
		kit.rod({ x - 0.65 * b, y + 1.15 * b, 0 }, { x - 0.95 * b, y + 1.36 * b, 0 }, 0.16 * b, "gold")
		for _, side in { -1, 1 } do
			kit.rod({ x - 0.5 * b, y + 0.8 * b, side * 0.18 * b }, { x - 0.54 * b, y, side * 0.2 * b }, 0.075 * b, "gold")
			kit.rod({ x + 0.5 * b, y + 0.8 * b, side * 0.18 * b }, { x + 0.54 * b, y, side * 0.2 * b }, 0.075 * b, "gold")
			kit.rod({ x - 0.98 * b, y + 1.54 * b, side * 0.1 * b }, { x - 1.04 * b, y + 1.72 * b, side * 0.18 * b }, 0.03 * b, "yellow")
			kit.ball({ 0.1 * b, 0.1 * b, 0.24 * b }, { x - 0.92 * b, y + 1.42 * b, side * 0.24 * b }, "gold")
		end
		kit.chain({ { x + 0.72 * b, y + 1.1 * b, 0 }, { x + 0.86 * b, y + 0.8 * b, 0 }, { x + 0.84 * b, y + 0.45 * b, 0 } }, 0.035 * b, { "yellow" })
	end },
	earrings = { at = { 25, 8 }, draw = function(kit: any) -- 32:3
		kit.add("Block", { 1.5, 0.04, 1.1 }, { 0, 0.03, 0 }, "redPale")
		for k = 0, 17 do
			local a, out = k * 2.4, 0.12 * math.sqrt(k)
			kit.add("Cylinder", { 0.15, 0.05, 0.15 }, { math.cos(a) * out, 0.08 + 0.05 * (k % 3), math.sin(a) * out }, "gold")
		end
	end },
	calffire = { at = { Land.CALF[1] + 2.4, Land.CALF[2] }, draw = function(kit: any) -- "burnt it in the fire" (32:20)
		for k = 0, 15 do
			local a, out = k * 2.4, 0.36 * math.sqrt(k)
			kit.ball({ 0.7, 4.4 + 1.2 * kit.uneven(k) - out * 0.5, 0.9 }, { math.cos(a) * out, 2.4, math.sin(a) * out }, if k % 3 == 0 then "flameGlow" else "flameDeep")
			kit.specs[#kit.specs].name = "Flame" .. k
		end
		for k = 0, 6 do
			kit.ball({ 1 + k * 0.4, 1 + k * 0.4, 1 + k * 0.4 }, { 0.3 * math.sin(k) + k * 0.2, 5.2 + k * 1.1, 0 }, "smoke")
			kit.specs[#kit.specs].name = "HazeSmoke"
		end
	end },
	broken = { at = Land.BROKEN, draw = function(kit: any) -- "and brake them beneath the mount" (32:19)
		for k = 0, 10 do
			local a, out = k * 2.4, 0.34 * math.sqrt(k)
			local size = 0.3 + 0.14 * kit.uneven(k)
			kit.add("Block", { size, 0.09, size * 1.2 }, { math.cos(a) * out, 0.06 + 0.05 * (k % 2), math.sin(a) * out }, "stoneDark", { axis = { 0.18 * kit.uneven(k + 4), 1, 0.16 * kit.uneven(k + 9) } })
			kit.add("Block", { size * 0.6, 0.02, 0.03 }, { math.cos(a) * out, 0.13 + 0.05 * (k % 2), math.sin(a) * out }, "rockDark")
		end
	end },
	gate = { at = { -32, 2 }, draw = function(kit: any) -- "the gate of the camp" (32:26); how it was made is not told
		for _, side in { -1, 1 } do
			kit.rod({ side * 2.2, 0, side * 0.9 }, { side * 2.2, 3.6, side * 0.9 }, 0.09, "wood", true)
			kit.add("Block", { 0.06, 1.5, 0.8 }, { side * 2.2, 2.7, side * 0.9 + 0.5 }, if side > 0 then "red" else "indigo")
			for k = 1, 4 do
				kit.rod({ side * (2.2 + k * 1.1), 0, side * (0.9 + k * 0.45) }, { side * (2.2 + k * 1.1), 1.3, side * (0.9 + k * 0.45) }, 0.06, "bark", true)
			end
			kit.rod({ side * 2.2, 1.1, side * 0.9 }, { side * 6.6, 1.1, side * 2.7 }, 0.03, "straw", true)
		end
	end },
	altar = { at = Land.ALTAR, draw = function(kit: any) -- "an altar under the hill, and twelve pillars" (EXO 24:4)
		for row = 0, 3 do -- unhewn, and with no steps (EXO 20:25-26)
			for k = 0, 5 - row % 2 do
				for d = 0, 2 do
					kit.ball({ 0.66, 0.46, 0.62 }, { (k - 2.5 + row % 2 * 0.5) * 0.52, 0.2 + row * 0.34, (d - 1) * 0.54 }, ({ "stone", "rock", "stoneDark" })[(k + row + d) % 3 + 1], { collide = true })
				end
			end
		end
		for k = 0, 7 do -- the offerings are only smoke (24:5)
			kit.ball({ 0.9 + k * 0.4, 0.9 + k * 0.4, 0.9 + k * 0.4 }, { 0.3 * math.sin(k * 1.4) + k * 0.14, 1.9 + k * 1.1, 0.2 * math.cos(k) }, "smoke", { name = "HazeSmoke" })
		end
		for k = 0, 11 do
			local a = math.pi + (k - 5.5) * 0.36 -- an arc beyond it, so that all can be counted
			local x, z = math.sin(a) * 6.4, math.cos(a) * 6.4
			local tall = 2 + 0.5 * kit.uneven(k)
			kit.add("Block", { 0.62, tall, 0.5 }, { x, tall / 2 - 0.1, z }, if k % 2 == 0 then "stone" else "rock", { collide = true })
			kit.ball({ 0.64, 0.4, 0.52 }, { x, tall - 0.1, z }, if k % 2 == 0 then "stone" else "rock")
		end
	end },
	pavement = { at = Land.PAVEMENT, draw = function(kit: any) -- 24:10, "as it were a paved work of a sapphire stone"
		for x = -7, 7 do
			for z = -7, 7 do
				kit.add("Block", { 1.94, 0.12, 1.94 }, { x * 2, 0.16, z * 2 }, ({ "indigo", "doorBlue", "indigoLight" })[(x * 2 + z * 5) % 3 + 1])
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	for i, at in { { -25, 22 }, { -22, 33 }, { -10, 34 }, { 4, 32 }, { 14, 27 }, { 18, 37 }, { 28, 31 }, { 34, 21 }, { 40, 34 }, { 48, 24 }, { 54, 36 }, { -34, 36 }, { 0, 43 }, { 62, 22 } } do
		start("Tent" .. i, at[1], at[2])
		Camp.tent(kit, i)
	end
	for i, at in { { -5, 21 }, { 24, 23 }, { 44, 15 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	for z = -34, 62, 2 do -- the stream
		start("Stream", stream(z), z, LEVEL - 0.42)
		kit.add("Cylinder", { 5.8, 0.06, 5.8 }, { 0, 0.002 * (z // 2 % 4), 0 }, "water")
		if z % 6 == 2 then
			kit.ball({ 0.8, 0.5, 0.7 }, { 2.4, 0.1, 0.4 }, "rock")
			kit.ball({ 0.6, 0.4, 0.6 }, { -2.5, 0.1, -0.8 }, "rockDark")
		end
	end
	for i, at in { { -60, 14 }, { -62, -6 }, { -42, 30 }, { -43, -8 }, { 66, 4 }, { 72, 38 }, { 56, -8 }, { -72, 34 }, { 30, 50 }, { -28, 52 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Midian.acacia(kit, 1 + 0.35 * kit.uneven(i), i)
	end
	for i = 1, 90 do -- fallen rock, beyond the line
		local x, z = -80 + i * 37 % 160, -35 - 25 * math.abs(kit.uneven(i))
		if apart(x, z, Land.PAVEMENT) > 17 and math.abs(x) > 4 then
			start("Rocks" .. i % 4, x, z)
			local s = 0.7 + 1.5 * kit.uneven(i + 3) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rockRed" else "rockRedDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rockRed")
		end
	end
	for i = 1, 150 do
		local a, out = i * 2.4 + 1, 4 + 78 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local bank = math.abs(x - stream(z))
		if bank > 3 and z > -30 and (bank < 10 or math.abs(x) > 30) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if bank < 10 then "leaf" elseif i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	kit.start("Mount", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(PEAK[1], 0, PEAK[2], 112, 88, 7, BARE)
	kit.mountain(-120, 0, -110, 110, 40, 4, BARE)
	kit.mountain(122, 0, -120, 110, 44, 9, BARE)
	kit.mountain(160, 0, 30, 90, 26, 12, BARE)
	kit.mountain(0, 0, 165, 120, 24, 15, BARE)
	kit.mountain(-160, 0, 20, 90, 28, 18, BARE)

	start("Return", -10, 46)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 88, 0, 1, 190 }, { 0, 66, 190, 1 }, { 0, -66, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
