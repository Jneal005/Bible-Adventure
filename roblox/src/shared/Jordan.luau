--!strict
-- The Jordan "by Jericho", when it "overfloweth all his banks all the time of
-- harvest" (JOS 3:15): Israel's camp on the east side, the river, and Gilgal, "in
-- the east border of Jericho" (4:19), on the west. The waters are sets, so that
-- they can be cut off and come back; "upon an heap" (3:16) is far up the river.
-- The plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Jordan"
Land.ORIGIN = { 600, 7700 }
Land.GROUND = 100
Land.BLOCKS = 12
Land.HALF = 15 -- from the middle of the bed to either brink
Land.ARK = { 0, -10 } -- where the priests stood firm
Land.PITCHED = { -50, -12 }
Land.HOME = { -62, 18 }
Land.RAHAB = { -66, 46 } -- "without the camp of Israel" (JOS 6:23)
local BED, PLAIN, LEVEL = 0.2, 2.6, 2.1

Land.PLACES = {
	jorcamp = { at = { 50, 12 }, face = { 20, 0 } },
	jorbrink = { at = { 27, 10 }, face = { 0, -4 } },
	jorfar = { at = { -24, 8 }, face = { 0, -10 } },
	jorgilgal = { at = { -46, -3 }, face = { -50, -12 } },
	jormorning = { at = { -56, 20 }, face = { -62, 34 } },
	jorevening = { at = { -57, 12 }, face = { -54, 8 } },
	jorrahab = { at = { -58, 40 }, face = { -66, 46 } },
}
-- "A space between you and it" (JOS 3:4), drawn close together.
Land.SPACE = {}
for k = 0, 15 do
	local a = k * math.pi / 8
	Land.SPACE[k + 1] = { Land.ARK[1] + math.cos(a) * 13, Land.ARK[2] + math.sin(a) * 10 }
end

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function mid(z: number): number
	return 3 * math.sin(z * 0.045)
end
Land.mid = mid
function Land.height(x: number, z: number): number
	local from = math.abs(x - mid(z))
	local land = PLAIN + 0.5 * math.sin(x * 0.07 + 1) * math.cos(z * 0.06) * smooth((from - 30) / 12)
	return BED + 0.12 * math.sin(x * 0.6) * math.cos(z * 0.5) + (land - BED) * smooth((from - 9) / 11)
end
function Land.kind(x: number, z: number, _: number): string
	local from = math.abs(x - mid(z))
	if from < 12 then
		return "Pebble"
	elseif from < 19 then
		return "Mud"
	end
	return if from < 34 then "LeafyGrass" elseif x < -56 and z > 24 then "Grass" else "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	-- episode 41: "dipped himself seven times in Jordan" (2KI 5:14)
	{ id = "jorsay", group = "plead", at = { 24, 10 }, object = "Naaman's servants, pleading with him", action = "Say it with them", hold = 1, reach = 8, sound = "breath" },
	{ id = "jordip", group = "dips", at = { 18, 6 }, object = "Naaman, in the river", action = "Count the dip", strokes = 7, beat = 1.4, reach = 6, sound = "rustle" },
	{ id = "jorears", group = "newcorn", at = { -62, 34 }, object = "Standing barley, ripe and pale", action = "Gather the ears", hold = 0.5, strokes = 3, gives = "sheaf", reach = 3.6, sound = "rustle" },
	{ id = "jorroast", group = "newcorn", at = { -59, 14.6 }, object = "The hearth, burned down to coals", action = "Roast the ears", hold = 1, takes = "sheaf", reach = 3, sound = "tap", says = line("They pop and blacken. Your sister burns her fingers and does not care. It tastes of smoke and of a field.") },
	{ id = "jorground", group = "noman", at = { -54, 21 }, object = "The ground round the tent, where it has always lain", action = "Look for it", hold = 0.8, reach = 3.4, says = line("Dew, and then dry earth. You have never in your life seen the ground bare in the morning.") },
	{ id = "jorjar", group = "newtent", at = { -54, 36 }, object = "A full jar by the path", action = "Take it up", gives = "water", reach = 2.8 },
	{ id = "jorpour", group = "newtent", at = { -63.6, 43 }, object = "Their empty water jar", action = "Fill it", hold = 0.5, takes = "water", reach = 3 },
	{ id = "jorbundle", group = "newtent", at = { -52.6, 39 }, object = "A bundle of bedding your mother has tied up", action = "Take it", gives = "cloth", reach = 2.8, sound = "rustle" },
	{ id = "jorspread", group = "newtent", at = { -67, 42.8 }, object = "The floor of the new tent", action = "Spread the bedding", hold = 0.6, takes = "cloth", reach = 3.2, sound = "rustle", says = line("The old woman touches the weave, and then your hand. She says something in her own speech, and you understand it.") },
} :: { any }

local function stones(kit: any, count: number, out: number)
	for k = 1, count do
		local a = k * math.pi * 2 / count
		kit.ball({ 1.1, 0.8 + 0.2 * kit.uneven(k), 0.9 }, { math.cos(a) * out, 0.3, math.sin(a) * out }, ({ "stone", "rock", "stoneDark" })[k % 3 + 1])
	end
end
Land.SETS = {
	water = { at = { 0, 0 }, draw = function(kit: any)
		local low = -Land.height(0, 0)
		for k = 0, 27 do
			local z = -97 + k * 7.2
			kit.add("Block", { Land.HALF * 2 + 4, 0.5, 7.4 }, { mid(z), low + LEVEL - 0.25, z }, "riverMud")
			for j = 0, 2 do
				kit.ball({ 3 + kit.uneven(k + j), 0.16, 1.1 }, { mid(z) + (j - 1) * 8 + 3 * kit.uneven(k * 3 + j), low + LEVEL, z + 2 * kit.uneven(k + j * 5) }, if j == 1 then "riverFoam" else "riverMudLight")
			end
		end
		kit.add("Block", { 24, 14, 200 }, { 0, low + 5, 0 }, "stone", { hidden = true, collide = true })
	end },
	heap = { at = { 0, 0 }, draw = function(kit: any) -- "stood and rose up upon an heap", far up the river
		local low = -Land.height(0, 0)
		for k = -4, 4 do
			local tall = 9 - math.abs(k) * 0.7
			kit.ball({ 6, tall * 1.5, 7 }, { mid(-92) + k * 3.6, low + tall * 0.3, -93 }, if k % 2 == 0 then "riverMud" else "riverMudLight")
			kit.ball({ 4, 1.4, 4 }, { mid(-92) + k * 3.6, low + tall * 0.94, -92 }, "riverFoam")
		end
		kit.add("Block", { 60, 14, 3 }, { 0, low + 7, -84 }, "stone", { hidden = true, collide = true })
	end },
	brim = { at = { 0, 0 }, draw = function(kit: any) -- what keeps people to the crossing
		kit.add("Block", { 70, 14, 1 }, { 0, 5, 62 }, "stone", { hidden = true, collide = true })
	end },
	midst = { at = Land.ARK, draw = function(kit: any) -- JOS 4:9
		stones(kit, 12, 1.7)
	end },
	pitched = { at = Land.PITCHED, draw = function(kit: any) -- JOS 4:20
		stones(kit, 12, 2.8)
	end },
	rahabtent = { at = Land.RAHAB, draw = function(kit: any)
		Camp.tent(kit, 3)
		local first = #kit.specs + 1
		for k = 0, 2 do
			kit.ball({ 0.8, 0.2, 1.8 }, { -1.6 + k * 0.9, 0.12, -2.6 }, ({ "redPale", "cloth", "indigoLight" })[k + 1])
		end
		for k = first, #kit.specs do
			kit.specs[k].name = "After_jorspread"
		end
		Camp.jar(kit, 2.6, -2.6, 1.2)
	end },
	things = { at = { -53.4, 37.4 }, draw = function(kit: any)
		Camp.jar(kit, -0.6, -1.4, 1.2)
		kit.rod({ 0.4, 0.3, 1.6 }, { 1.5, 0.3, 1.6 }, 0.3, "cloth")
	end },
} :: { [string]: any }

Land.EAST = { { 56, 8 }, { 60, 18 }, { 50, 22 }, { 66, 4 }, { 70, 14 }, { 62, 30 }, { 46, 32 }, { 74, 26 }, { 56, -12, true }, { 66, -16, true }, { 48, -22, true }, { 60, -28, true }, { 74, -8, true }, { 72, -34, true } } :: { any }
Land.WEST = { { -62, 20 }, { -72, 18 }, { -76, 8 }, { -68, 4 }, { -50, 22 }, { -62, -8, true }, { -70, -16, true }, { -58, -24, true }, { -46, -28, true }, { -74, -30, true }, { -60, -38, true } } :: { any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for side, tents in { Land.EAST, Land.WEST } do
		for i, at in tents do
			start("Tent" .. side .. i, at[1], at[2], nil, at[3])
			Camp.tent(kit, i + side)
		end
	end
	for i, at in { { -59, 13.4 }, { -66, -2 }, { -54, -18 }, { 54, 2 }, { 64, -6 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	for i = 0, 47 do -- the thicket: "all his banks"
		local side = if i % 2 == 0 then 1 else -1
		local z = -94 + i * 4
		if math.abs(z - 8) > 17 then -- open where the people go over
			start("Thicket" .. i % 4, mid(z) + side * (21 + 2 * kit.uneven(i)), z, 0.1)
			if i % 3 == 0 then
				Camp.tamarisk(kit, 0.8, i)
			elseif i % 3 == 1 then
				EdenPlants.draw.willow(kit, 0.8, i)
			else
				for k = 0, 4 do
					kit.rod({ k * 0.34 - 0.7, -0.2, 0.3 * (k % 2) }, { k * 0.4 - 0.7, 2.3 + 0.4 * kit.uneven(i + k), 0.3 * (k % 2) }, 0.035, "reed", true)
				end
			end
		end
	end
	for i = 1, 70 do -- the river's own stones
		local z = -78 + i * 2.1
		start("BedStones", mid(z) + kit.uneven(i) * 10, z)
		kit.ball({ 0.9 + 0.3 * kit.uneven(i + 3), 0.4, 0.8 }, { 0, 0.08, 0 }, ({ "stone", "rock", "stoneDark" })[i % 3 + 1])
	end
	for row = 0, 7 do -- barley, ripe
		for k = 0, 10 do
			start(EdenPlants.SOFT, -82 + k * 2, 31 + row * 1.1)
			for j = 0, 2 do
				kit.rod({ j * 0.5, 0, 0 }, { j * 0.52, 0.7, 0.05 }, 0.022, "straw", true)
				kit.ball({ 0.12, 0.3, 0.12 }, { j * 0.52, 0.82, 0.06 }, "barley")
			end
		end
	end
	start("FarJericho", -98, -44)
	kit.ball({ 22, 6, 20 }, { 0, 0, 0 }, "clod")
	kit.add("Cylinder", { 14, 4, 14 }, { 0, 4, 0 }, "brickDark")
	kit.add("Cylinder", { 11, 1.4, 11 }, { 0, 6.4, 0 }, "brick")
	for k = 0, 13 do
		local a = k * 0.45
		kit.rod({ math.cos(a) * 12, 0, math.sin(a) * 11 }, { math.cos(a) * 12, 4, math.sin(a) * 11 }, 0.16, "bark", true)
		kit.ball({ 3, 0.8, 3 }, { math.cos(a) * 12, 4.2, math.sin(a) * 11 }, "palmLeaf")
	end
	for i = 1, 110 do
		local x, z = -84 + i * 47 % 168, -72 + i * 31 % 144
		if math.abs(x - mid(z)) > 22 and not (x < -58 and z > 26) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.28 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.022, if i % 2 == 0 then "straw" else "grass", true)
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local WEST, EAST = { "rock", "grass" }, { "rockRed", "rock" }
	kit.mountain(-190, 0, 0, 120, 40, 3, WEST)
	kit.mountain(-160, 0, -130, 110, 34, 6, WEST)
	kit.mountain(-160, 0, 130, 110, 34, 9, WEST)
	kit.mountain(180, 0, -20, 120, 46, 12, EAST)
	kit.mountain(150, 0, 130, 110, 38, 15, EAST)

	start("Return", 44, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 180 }, { 82, 0, 1, 180 }, { 0, 66, 180, 1 }, { 0, -62, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 60, side[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
