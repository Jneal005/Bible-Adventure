--!strict
-- The hills of Moab over the plain where Israel was camped: the high places of
-- Baal, the top of Pisgah and the top of Peor (NUM 22:41; 23:14, 28), each with
-- room for seven altars, and a Moabite town between. They are drawn along one
-- ridge so that each looks down on the same camp; the plan is Creative
-- reconstruction. Israel's camp lies to the north, small with distance, tribe by
-- tribe round the tabernacle (24:2). Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Highplaces"
Land.ORIGIN = { 1300, 6900 }
Land.GROUND = 100
Land.BLOCKS = 16
Land.TOPS = { { -56, 14 }, { 2, 10 }, { 56, 14 } }
Land.CAMP = { 2, -66 } -- the tabernacle, in the middle of the tribes
local RIDGE, TOP, PLAIN = 7, 11, 1.8

local function facing(i: number, dx: number, dz: number): any
	local at = Land.TOPS[i]
	return { at = { at[1] + dx, at[2] + dz }, face = { at[1], at[2] - 12 } }
end
Land.PLACES = {
	moabwall = { at = { -29, 3 }, face = { -20, -40 } },
	moabgate = { at = { -38, 24 }, face = { -52, 18 } },
	highbaal = facing(1, 4, 0.6),
	highpisgah = facing(2, 4, 0.6),
	highpeor = facing(3, -4, 0.6),
	highhome = { at = { 40, 25 }, face = { 30, -40 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local rough = 0.5 * math.sin(x * 0.09 + 1) * math.cos(z * 0.1) + 0.2 * math.sin(x * 0.23 + z * 0.2)
	local ridge = smooth((z + 24) / 20)
	local land = PLAIN + (RIDGE - PLAIN + rough) * ridge
	for _, at in Land.TOPS do
		local far = math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
		land += (TOP - land) * smooth((21 - far) / 10.5)
	end
	if math.abs(x + 29) < 14 and z > -2 and z < 12 then -- level under the town
		land = RIDGE + (land - RIDGE) * smooth((math.abs(x + 29) - 11) / 3)
	end
	return land
end
function Land.kind(_: number, z: number, height: number): string
	return if height > 10 then "Slate" elseif z < -14 then "Grass" else "Sand"
end

local ADDED = "Gameplay addition"
-- Where the seven altars stand about a hilltop: an arc, open toward the plain.
local function altar(k: number): (number, number)
	local a = (k - 1) * math.pi / 6
	return math.cos(a) * 7.4, 1.4 + math.sin(a) * 6
end
local YOURS = { 2, 4, 6 } -- the player's; the king's servants build the rest
Land.SPOTS = {} :: { any }
for i, at in Land.TOPS do
	local hill = ({ "a", "b", "c" })[i]
	table.insert(Land.SPOTS, { id = "highpile" .. hill, group = "high" .. hill, at = { at[1], at[2] - 4 }, object = "Loose stones, none of them cut", action = "Take one up", gives = "stone", reach = 3, sound = "groan" })
	for n, k in YOURS do
		local x, z = altar(k)
		table.insert(Land.SPOTS, { id = "highalt" .. hill .. n, group = "high" .. hill, at = { at[1] + x * 0.72, at[2] + 1.4 + (z - 1.4) * 0.72 }, object = "An altar, half built", action = "Set the stone on it", hold = 0.5, takes = "stone", reach = 2.8, sound = "tap" })
	end
end

Land.SETS = {} :: { [string]: any }
for i, at in Land.TOPS do
	local hill = ({ "a", "b", "c" })[i]
	Land.SETS["altars" .. hill] = { at = at, draw = function(kit: any)
		for k = 1, 7 do
			local x, z = altar(k)
			local first = #kit.specs + 1
			Camp.altar(kit, 3, k + i * 7)
			local n = table.find(YOURS, k)
			for j = first, #kit.specs do
				local spec = kit.specs[j]
				spec.position[1] += x
				spec.position[3] += z
				if n and j - first >= 12 and j < #kit.specs then -- all but the lowest course, and the unseen block
					spec.name = "After_highalt" .. hill .. n
				end
			end
		end
		for k = 0, 9 do
			kit.ball({ 0.6 + 0.2 * kit.uneven(k), 0.4, 0.5 }, { math.cos(k * 2.4) * 0.3 * math.sqrt(k), 0.16 + 0.24 * (k // 5), -4.4 + math.sin(k * 2.4) * 0.3 * math.sqrt(k) }, if k % 2 == 0 then "stone" else "rock")
		end
	end }
	-- The offerings: only their smoke.
	Land.SETS["smoke" .. hill] = { at = at, draw = function(kit: any)
		for k = 1, 7 do
			local x, z = altar(k)
			kit.add("Ball", { 0.6, 0.8, 0.6 }, { x, 1.5, z }, if k % 2 == 0 then "flame" else "flameLight", { name = "Fire" })
			for j = 0, 5 do
				local size = 0.6 + j * 0.42
				kit.add("Ball", { size, size, size }, { x + 0.2 * j, 2.2 + j * 1, z + 0.14 * j }, "smoke", { name = "HazeSmoke" })
			end
		end
	end }
end

-- A tent seen from a great way off.
local function far(kit: any, x: number, z: number, n: number)
	local y = Land.height(x, z) - PLAIN
	local wide = n % 2 == 0
	kit.add("Block", if wide then { 2.6, 1, 1.5 } else { 1.5, 1, 2.6 }, { x, y + 0.5, z }, ({ "tent", "woolDark", "tentLight" })[n % 3 + 1])
	kit.add("Block", if wide then { 2.9, 0.14, 1.9 } else { 1.9, 0.14, 2.9 }, { x, y + 1.05, z }, ({ "tentLight", "tent", "wool" })[n % 3 + 1])
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	-- "Israel abiding in his tents according to their tribes" (NUM 24:2): three
	-- tribes on each side (NUM 2), straight rows, the tabernacle in the middle.
	kit.start("FarCamp", ox, oz, false, PLAIN)
	local cx, cz = Land.CAMP[1], Land.CAMP[2]
	local n = 0
	for side = 0, 3 do
		local a = side * math.pi / 2
		local dx, dz = math.round(math.cos(a)), math.round(math.sin(a))
		for tribe = -1, 1 do
			for row = 0, 3 do
				for k = 0, 4 do
					local out, along = 13 + row * 3.4, tribe * 14 + (k - 2) * 2.7
					local x, z = cx + dx * out * (if dx ~= 0 then 1.5 else 1) - dz * along, cz + dz * out * 0.8 + dx * along * 0.66
					n += 1
					if z < -33 and z > -97 and math.abs(x) < 96 then
						far(kit, x, z, n + tribe)
					end
				end
			end
			local out = 10
			local x, z = cx + dx * out * 1.5 - dz * tribe * 14, cz + dz * out * 0.8 + dx * tribe * 9.2
			kit.rod({ x, 0, z }, { x, 3.4, z }, 0.07, "wood", true) -- the ensign of each (NUM 2:2)
			kit.add("Block", { 1.3, 0.9, 0.06 }, { x + 0.65, 2.9, z }, ({ "red", "indigo", "yellow", "doorBlue", "grapeFruit", "leafDark" })[(side * 3 + tribe) % 6 + 1])
		end
	end
	for _, side in { -1, 1 } do
		kit.add("Block", { 13, 1.1, 0.14 }, { cx, 0.6, cz + side * 3.4 }, "linen")
		kit.add("Block", { 0.14, 1.1, 6.8 }, { cx + side * 6.5, 0.6, cz }, if side > 0 then "indigo" else "linen")
	end
	kit.add("Block", { 4.4, 1.9, 1.7 }, { cx - 2.6, 0.95, cz }, "red")
	kit.add("Block", { 4.6, 0.16, 1.9 }, { cx - 2.6, 1.95, cz }, "wool")
	kit.add("Block", { 0.9, 0.5, 0.9 }, { cx + 2.6, 0.3, cz }, "brickFired")

	-- The Moabite town: a wall to look over, towers, and roofs behind it.
	start("MoabTown", -29, 4)
	kit.add("Block", { 24, 2.2, 1.2 }, { 0, -0.1, -4.6 }, "brickDark", { collide = true })
	for k = 0, 11 do
		kit.add("Block", { 1, 0.5, 0.5 }, { -11 + k * 2, 1.2, -5 }, "brick")
	end
	kit.add("Block", { 24, 6, 1 }, { 0, -3.4, -5.4 }, "brickDark")
	for _, side in { -1, 1 } do
		kit.add("Block", { 3.4, 5, 3.4 }, { side * 12.4, 2, -4 }, "brick", { collide = true })
		kit.add("Block", { 3.8, 0.3, 3.8 }, { side * 12.4, 4.6, -4 }, "roofTan")
	end
	for k = 0, 3 do
		kit.add("Block", { 4.6, 3 + k % 2, 4 }, { -8.6 + k * 5.8, 1.5 + k % 2 * 0.5, 4.4 }, ({ "plaster", "brick", "plaster", "brickDark" })[k + 1], { collide = true })
		kit.add("Block", { 5, 0.26, 4.4 }, { -8.6 + k * 5.8, 3.1 + k % 2, 4.4 }, "roofTan")
		kit.add("Block", { 1, 1.8, 0.1 }, { -8.6 + k * 5.8, 0.9, 2.36 }, "timberDark")
	end

	for i, at in { { -76, 26 }, { -72, 36 }, { -36, 40 }, { -14, 34 }, { 18, 32 }, { 30, 38 }, { 76, 30 }, { 72, 40 }, { -80, 0 }, { 80, 2 }, { 28, 2 }, { 2, 40 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		if i % 3 == 0 then
			Camp.tamarisk(kit, 0.9, i)
		else
			EdenPlants.draw.olive(kit, 1.1 + 0.15 * kit.uneven(i), i)
		end
	end
	local function clear(x: number, z: number): boolean
		for _, at in Land.TOPS do
			if (x - at[1]) ^ 2 + (z - at[2]) ^ 2 < 144 then
				return false
			end
		end
		return not (math.abs(x + 29) < 16 and z > -4 and z < 13)
	end
	for i = 1, 110 do
		local x, z = -84 + i * 53 % 168, -20 + i * 29 % 62
		if clear(x, z) then
			start("Rocks" .. i % 4, x, z)
			local s = 0.4 + 0.9 * kit.uneven(i) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "stoneDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rockDark")
		end
	end
	for i = 1, 120 do
		local x, z = -84 + i * 41 % 168, -24 + i * 37 % 66
		if clear(x, z) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 3 == 0 then "grass" elseif i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	for i = 0, 26 do -- the Jordan, a green line beyond the camp
		local x = -96 + i * 7.4
		kit.start("Jordan", ox + x, oz - 99, false, PLAIN)
		kit.ball({ 8, 2.4 + kit.uneven(i), 4 }, { 0, 0.6, 0 }, if i % 2 == 0 then "leafDark" else "willowLeaf")
	end
	kit.start("Hills", ox, oz, false, 0)
	local HILLS, BARE = { "rock", "grass" }, { "rock", "rockDark" }
	kit.mountain(-90, 0, -190, 130, 30, 2, HILLS) -- the land beyond the river
	kit.mountain(30, 0, -200, 150, 36, 5, HILLS)
	kit.mountain(130, 0, -180, 110, 28, 8, HILLS)
	kit.mountain(0, 0, 140, 150, 34, 11, BARE)
	kit.mountain(165, 0, 30, 100, 32, 14, BARE)
	kit.mountain(-165, 0, 30, 100, 32, 17, BARE)

	start("Return", -36, 30)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -86, 10, 1, 130 }, { 86, 10, 1, 130 }, { 0, 48, 190, 1 }, { 0, -22, 190, 1 } } do -- down to Israel's camp nobody goes
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
