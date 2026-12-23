--!strict
-- Balaam's house at Pethor, "which is by the river" (NUM 22:5): rooms round a
-- yard, a stable, a well, palms and a mud brick town behind. The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Pethor"
Land.ORIGIN = { 3700, 6100 }
Land.GROUND = 80
Land.BLOCKS = 12
Land.WATER = true
Land.GATE = { 0, 13 }
Land.DOOR = { 0, -8.6 } -- Balaam's own room
Land.STABLE = { 27, 2 }

Land.PLACES = {
	pethyard = { at = { 17, 12 }, face = { 2, 18 } },
	pethnight = { at = { 12, 5 }, face = { 0, -8 } },
	pethmorning = { at = { 14, 18 }, face = { 2, 16 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function river(z: number): number
	return -48 + 4 * math.sin(z * 0.05)
end
function Land.height(x: number, z: number): number
	local land = 2 + 0.35 * math.sin(x * 0.08) * math.cos(z * 0.07) * smooth((math.max(math.abs(x - 6) - 30, math.abs(z - 4) - 24)) / 8)
	land += (-1.3 - land) * smooth((15 - math.abs(x - river(z))) / 8)
	return land
end
function Land.kind(x: number, z: number, _: number): string
	local bank = math.abs(x - river(z))
	if bank < 12 then
		return "Mud"
	end
	return if math.abs(x - 6) < 32 and math.abs(z - 6) < 22 then "Ground" elseif bank < 24 then "LeafyGrass" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "pethwell", group = "pethguests", at = { 19, 17 }, object = "The well in the yard", action = "Draw water", hold = 0.5, gives = "water", reach = 3 },
	{ id = "pethtrough", group = "pethguests", at = { 25.4, 13.4 }, object = "The trough, and the princes' asses", action = "Pour it in", hold = 0.5, strokes = 2, takes = "water", reach = 3.4, says = line("They drink in a row, ears back. They have come a long way, over dry country.") },
	{ id = "pethbedding", group = "pethguests", at = { 15.4, -3 }, object = "Rolled bedding, by the store", action = "Take up a roll", gives = "cloth", reach = 2.8, sound = "rustle" },
	{ id = "pethbedone", group = "pethguests", at = { -14, 3 }, object = "The guests' room, with nothing on its floor", action = "Spread the bedding", hold = 0.6, takes = "cloth", reach = 3, sound = "rustle" },
	{ id = "pethbedtwo", group = "pethguests", at = { -14, 8 }, object = "The second guests' room", action = "Spread the bedding", hold = 0.6, takes = "cloth", reach = 3, sound = "rustle", says = line("There are still too many of them. Somebody will sleep in the yard, and it will be you.") },
	{ id = "pethlead", group = "pethready", at = { 24.6, 7 }, object = "The two baggage asses, loaded", action = "Take the lead rope", hold = 0.8, reach = 3.2, sound = "rustle", sends = { cue = "follow", id = "pack", group = true } },
} :: { any }

local function room(kit: any, x: number, z: number, wide: number, deep: number, door: string?, color: string)
	kit.add("Block", { wide, 3, deep }, { x, 1.5, z }, color, { collide = true })
	kit.add("Block", { wide + 0.4, 0.26, deep + 0.4 }, { x, 3.1, z }, "roofTan")
	for k = -2, 2 do -- beam ends
		kit.rod({ x + k * wide / 5, 2.8, z - deep / 2 - 0.3 }, { x + k * wide / 5, 2.8, z + deep / 2 + 0.3 }, 0.08, "timber", true)
	end
	if door == "south" then
		kit.add("Block", { 1.2, 2, 0.1 }, { x, 1, z + deep / 2 + 0.02 }, "timberDark")
		kit.add("Block", { 1.5, 0.16, 0.16 }, { x, 2.08, z + deep / 2 + 0.04 }, "timber")
	elseif door == "east" then
		kit.add("Block", { 0.1, 2, 1.2 }, { x + wide / 2 + 0.02, 1, z }, "timberDark")
		kit.add("Block", { 0.16, 0.16, 1.5 }, { x + wide / 2 + 0.04, 2.08, z }, "timber")
	end
end

Land.SETS = {
	-- "The rewards of divination in their hand" (NUM 22:7).
	rewards = { at = { 1, 15.6 }, draw = function(kit: any)
		kit.add("Block", { 2.2, 0.04, 1.2 }, { 0, 0.03, 0 }, "red")
		kit.add("Block", { 0.7, 0.4, 0.4 }, { -0.5, 0.24, 0 }, "timberDark")
		kit.add("Block", { 0.74, 0.08, 0.44 }, { -0.5, 0.46, 0 }, "gold")
		for k = 0, 6 do
			kit.ball({ 0.16, 0.1, 0.16 }, { 0.5 + 0.2 * math.cos(k * 2.4), 0.1 + 0.05 * (k % 2), 0.2 * math.sin(k * 2.4) }, if k % 2 == 0 then "gold" else "silver")
		end
	end },
	beds = { at = { -14.6, 5.5 }, draw = function(kit: any)
		for i, id in { "pethbedone", "pethbedtwo" } do
			local first = #kit.specs + 1
			for k = 0, 2 do
				kit.ball({ 1.9, 0.24, 0.7 }, { 0.2, 0.14, (i - 1.5) * 5 - 0.9 + k * 0.9 }, ({ "redPale", "cloth", "indigoLight" })[k + 1])
			end
			for k = first, #kit.specs do
				kit.specs[k].name = "After_" .. id
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	start("House", 0, 0)
	room(kit, 0, -12, 14, 6.4, "south", "plaster")
	room(kit, 12, -10, 8, 7, "south", "brick")
	room(kit, -13, -9, 8, 8, nil, "brick")
	kit.add("Block", { 6, 2.4, 5 }, { 1, 4.4, -12 }, "plaster") -- an upper room
	kit.add("Block", { 6.4, 0.26, 5.4 }, { 1, 5.7, -12 }, "roofTan")
	kit.add("Block", { 0.9, 0.8, 0.1 }, { 1, 4.5, -9.46 }, "shade")
	-- The guests' rooms: open on the side of the yard.
	kit.add("Block", { 0.5, 2.8, 12 }, { -17.4, 1.4, 5.5 }, "brick", { collide = true })
	for k = 0, 2 do
		kit.add("Block", { 6, 2.8, 0.4 }, { -14.6, 1.4, -0.4 + k * 5.9 }, "brick", { collide = true })
		kit.rod({ -11.6, 0, -0.2 + k * 5.7 }, { -11.6, 2.8, -0.2 + k * 5.7 }, 0.13, "timber")
	end
	kit.add("Block", { 6.8, 0.26, 12.6 }, { -14.5, 2.95, 5.5 }, "roofTan")
	for _, it in { { -10, 13, 12 }, { 10, 13, 12 } } do -- the yard's low wall, and its gate
		kit.add("Block", { it[3], 1.5, 0.5 }, { it[1] + (if it[1] < 0 then -0 else 0), 0.75, it[2] }, "brickDark", { collide = true })
		kit.add("Block", { it[3] + 0.1, 0.16, 0.7 }, { it[1], 1.56, it[2] }, "brick")
	end
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.9, 2.2, 0.9 }, { side * 4, 1.1, 13 }, "brick", { collide = true })
	end
	for k = 0, 2 do
		Camp.jar(kit, 7 + k * 0.9, -5.6 + 0.2 * k, 1.2 - k * 0.2)
	end
	for k = 0, 5 do -- rolled bedding
		kit.rod({ 14.6, 0.24 + k // 3 * 0.4, -4.6 + k % 3 * 0.45 }, { 16.2, 0.24 + k // 3 * 0.4, -4.6 + k % 3 * 0.45 }, 0.2, ({ "redPale", "cloth", "indigoLight" })[k % 3 + 1])
	end
	kit.add("Block", { 4.4, 0.4, 0.9 }, { 0, 0.4, -8.2 }, "brick", { collide = true }) -- the bench before his door

	start("Stable", Land.STABLE[1], Land.STABLE[2])
	for _, x in { -5, 0, 5 } do
		for _, z in { -3, 3 } do
			kit.rod({ x, 0, z }, { x, 2.6, z }, 0.14, "timber")
		end
	end
	kit.add("Block", { 11, 0.2, 7 }, { 0, 2.7, 0 }, "straw")
	kit.add("Block", { 11, 2.4, 0.4 }, { 0, 1.2, -3.2 }, "brickDark", { collide = true })
	for k = 0, 7 do
		kit.ball({ 1.1, 0.5, 0.9 }, { -4 + k * 1.1, 0.1, -2 + 0.4 * kit.uneven(k) }, if k % 2 == 0 then "straw" else "dry")
	end
	start("Well", 19, 18.4)
	Camp.well(kit)
	start("Trough", 25.4, 14.8)
	Camp.trough(kit, 0, 0, 4)

	for i, at in { { -36, -40 }, { -24, -46 }, { -10, -44 }, { 6, -48 }, { 22, -44 }, { 38, -42 }, { 50, -30 }, { 54, -14 }, { 52, 4 }, { 56, 22 }, { -30, -56 }, { 14, -60 }, { 34, -58 } } do -- the town
		start("Town" .. i, at[1], at[2])
		room(kit, 0, 0, 8 + 2 * kit.uneven(i), 7, if i % 2 == 0 then "south" else nil, ({ "brick", "plaster", "brickDark" })[i % 3 + 1])
		if i % 3 == 0 then
			kit.add("Block", { 4, 2.2, 4 }, { 1, 4.2, 0 }, "brick")
			kit.add("Block", { 4.4, 0.24, 4.4 }, { 1, 5.4, 0 }, "roofTan")
		end
	end
	for i, at in { { -30, 14 }, { -34, 24 }, { -31, -12 }, { -33, -26 }, { -28, 36 }, { -16, 26 }, { 12, 30 }, { 34, 28 }, { 40, -20 }, { -30, 48 }, { 4, 44 }, { -22, -24 } } do
		start("Palms" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw.palm(kit, 1.2 + 0.2 * kit.uneven(i), i)
	end
	for i = 0, 34 do
		local z = -76 + i * 4.5
		start(EdenPlants.SOFT, river(z) + (if i % 2 == 0 then 10.5 else -10.5), z)
		for k = 0, 4 do
			kit.rod({ k * 0.22, -0.3, 0 }, { k * 0.28, 1.9 + 0.4 * kit.uneven(i + k), 0 }, 0.032, "reed", true)
		end
	end
	for i = 1, 80 do
		local a, out = i * 2.4, 30 + 44 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x > -30 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.18, 0.28, math.sin(b) * 0.18 }, 0.021, if i % 3 == 0 then "straw" else "grass", true)
			end
		end
	end
	start("Road", 0, 0)
	for k = 0, 12 do
		kit.add("Cylinder", { 5, 0.05, 5 }, { 2 + k * 5, 0.02 + 0.002 * k, 20 + 1.4 * math.sin(k * 0.5) }, "sand")
	end
	kit.start("Hills", ox, oz, false, 0)
	local BARE = { "rock", "sand" }
	kit.mountain(0, 0, -150, 120, 20, 2, BARE)
	kit.mountain(140, 0, 10, 90, 26, 6, BARE)
	kit.mountain(20, 0, 150, 120, 18, 9, BARE)
	kit.mountain(-150, 0, 0, 90, 16, 12, BARE)

	start("Return", 30, 20)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -38, 0, 1, 160 }, { 68, 0, 1, 160 }, { 0, 56, 160, 1 }, { 0, -38, 160, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 60, side[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
