--!strict
-- The plains of Moab "on this side Jordan by Jericho" (NUM 22:1; DEU 34:1, 8):
-- Israel's last camp before the river. The hills of Moab, with Nebo, stand in the
-- east; the river and the palms of Jericho lie in the west. The plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Plains"
Land.ORIGIN = { 2100, 6900 }
Land.GROUND = 100
Land.BLOCKS = 12
Land.WATER = true
Land.HOME = { 30, 24 }
Land.FOLD = { 42, 12 }
Land.SPEAK = { -12, -10 } -- where Moses stands
Land.DRINK = { -47, 22 } -- a quiet place at the river
Land.RISE = { 64, -22 } -- the low rise east of the camp
Land.SUMMIT = { 132, -46, 47 } -- Nebo, seen from below
Land.FORK = { -22, 34 }
Land.WATERBED = -63

Land.PLACES = {
	plainhome = { at = { 33, 17.6 }, face = { 42, 12 } },
	plainhear = { at = { -4, 3 }, face = { -12, -10 } },
	plainfar = { at = { 14, 20 }, face = { -12, -10 } },
	plainevening = { at = { 26, 16.4 }, face = { 22, 16 } },
	plaindawn = { at = { 44, -12 }, face = { 64, -22 } },
	plainrise = { at = { 62, -20 }, face = { 132, -46 } },
	plainriver = { at = { -44, -6 }, face = { -90, -8 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function river(z: number): number
	return Land.WATERBED + 2.6 * math.sin(z * 0.05)
end
Land.river = river
function Land.height(x: number, z: number): number
	local land = 2 + (0.5 * math.sin(x * 0.07 + 1) * math.cos(z * 0.08)) * smooth((math.abs(z) - 34) / 10)
	land += 5.4 * smooth((17 - apart(x, z, Land.RISE)) / 13)
	land += 5 * smooth((x - 80) / 16)
	local bed = if apart(x, z, Land.DRINK) < 9 then -0.3 else -1.4
	land += (bed - land) * smooth((11 - math.abs(x - river(z))) / 6)
	if apart(x, z, Land.DRINK) < 9 then -- a shelf to stand on and fill a jar
		land = math.min(land, 2 - 1.5 * smooth((-44 - x) / 8))
	end
	return land
end
function Land.kind(x: number, z: number, height: number): string
	local bank = math.abs(x - river(z))
	if bank < 8 then
		return "Mud"
	end
	return if bank < 22 then "LeafyGrass" elseif height > 5 then "Slate" else "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "plaingoats", group = "chores", at = { 42, 16.4 }, object = "The gate of the fold, and six hungry goats", action = "Let them out", hold = 0.6, reach = 3.2, sound = "bleat", sends = { cue = "follow", id = "goat", group = true } },
	{ id = "plaingate", group = "choreshome", at = { 39.4, 14.4 }, object = "The fold", action = "Close the gate behind them", hold = 0.6, reach = 3.6, sound = "tap", sends = { cue = "settle", at = Land.FOLD, room = 3 } },
	{ id = "plainshard", group = "shard", at = { 25.4, 20.6 }, object = "A piece of a broken jar, and a nail", action = "Scratch the words on it", hold = 0.5, strokes = 4, reach = 3, sound = "tap", says = line("The letters lean, and one of them is backward. They are yours.") },
	{ id = "plainmourn", group = "mourning", at = { 24, 16 }, object = "Your family, sitting on the ground", action = "Sit down with them", hold = 1, reach = 3.4, sound = "sigh" },
	{ id = "plainlook", group = "lastlook", at = { -46.4, -8 }, object = "The river, and the palms on the other side", action = "Take out the potsherd, and say the words", hold = 1.4, reach = 4, says = line("You do not need to look at it. You hold it anyway.") },
} :: { any }

-- The height of the mountain's head, as kit.mountain draws it here.
local HEAD = 51.7
Land.SETS = {
	-- "Moses went up ... to the top of Pisgah" (DEU 34:1): from below, a speck.
	figure = { at = { Land.SUMMIT[1], Land.SUMMIT[2] }, draw = function(kit: any)
		local y = HEAD - Land.height(Land.SUMMIT[1], Land.SUMMIT[2])
		kit.ball({ 1.1, 2.6, 1 }, { 0, y + 0.9, 0 }, "indigoLight")
		kit.ball({ 0.7, 0.8, 0.7 }, { 0, y + 2.4, 0 }, "cloth")
		kit.rod({ -0.9, y - 0.2, 0 }, { -0.9, y + 3, 0 }, 0.08, "wood", true)
	end },
	-- DEU 30:19, as somebody drew it in the dust with a stick.
	paths = { at = Land.FORK, draw = function(kit: any)
		for k = 0, 9 do
			kit.add("Cylinder", { 1.5, 0.05, 1.5 }, { 7 - k * 0.8, 0.03, 0 }, "sand")
		end
		for k = 1, 17 do
			kit.add("Cylinder", { 1.5, 0.05, 1.5 }, { -k * 0.82, 0.03 + 0.001 * k, -k * 0.5 }, "cloth")
			kit.add("Cylinder", { 1.5, 0.05, 1.5 }, { -2 + k * 0.5, 0.03 + 0.001 * k, k * 0.86 }, "clodDark")
		end
		for k = 0, 5 do
			local a = k * 1.05
			kit.ball({ 0.3, 0.2, 0.3 }, { math.cos(a) * 1.2, 0.08, math.sin(a) * 1.2 }, "stone")
		end
	end },
	shard = { at = { 25.4, 21 }, draw = function(kit: any)
		kit.add("Block", { 0.8, 0.5, 0.6 }, { 0, 0.25, 0 }, "timber")
		kit.ball({ 0.5, 0.07, 0.38 }, { 0, 0.54, 0 }, "brick")
		local first = #kit.specs + 1
		for k = 0, 3 do
			kit.add("Block", { 0.3 - 0.04 * (k % 2), 0.02, 0.03 }, { 0, 0.585, -0.12 + k * 0.08 }, "pitch")
		end
		for k = first, #kit.specs do
			kit.specs[k].name = "After_plainshard"
		end
	end },
} :: { [string]: any }

Land.TENTS = { { 30, 25 }, { 40, 26 }, { 50, 24 }, { 18, 28 }, { 8, 27 }, { -4, 30 }, { 54, 10 }, { 56, -2 }, { 34, 40 }, { 20, 42 }, { 4, 42 }, { -12, 42 }, { 48, 38 }, { 28, -16, true }, { 38, -22, true }, { 16, -28, true }, { 2, -32, true }, { -12, -34, true }, { -26, -32, true }, { 28, -36, true }, { -34, 8 }, { -32, -10 }, { 48, -36, true }, { 10, -44, true }, { -14, -48, true } } :: { any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for i, at in Land.TENTS do
		start("Tent" .. i, at[1], at[2], nil, at[3])
		Camp.tent(kit, i)
	end
	for i, at in { { 24, 18 }, { 12, 22 }, { -24, 4 }, { 44, -16 }, { 4, -24 }, { 40, 33 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	start("Fold", Land.FOLD[1], Land.FOLD[2])
	Camp.fold(kit, 4.6)
	start("SpeakRock", Land.SPEAK[1], Land.SPEAK[2], 0.2) -- a low rock to be seen on
	kit.ball({ 5, 1, 4 }, { 0, 0.1, 0 }, "rock")
	kit.ball({ 3.4, 1.1, 3 }, { -2, 0.1, 0.6 }, "stoneDark")
	start("Jars", 27, 22.4)
	Camp.jar(kit, 0, 0, 1.3)
	Camp.jar(kit, 0.8, 0.3, 1)

	for i = 0, 40 do -- the thicket of the river
		local z = -84 + i * 4.2
		if apart(river(z) + 9, z, Land.DRINK) > 9 and math.abs(z + 6) > 7 then
			start("Thicket" .. i % 4, river(z) + 9.4 + 1.6 * kit.uneven(i), z, 0.1)
			if i % 3 == 0 then
				Camp.tamarisk(kit, 0.8, i)
			else
				for k = 0, 4 do
					kit.rod({ k * 0.3 - 0.6, -0.2, 0.3 * (k % 2) }, { k * 0.36 - 0.6, 2.1 + 0.5 * kit.uneven(i + k), 0.3 * (k % 2) }, 0.035, "reed", true)
				end
			end
		end
		start(EdenPlants.SOFT, river(z) - 9.4, z)
		kit.ball({ 3, 2 + kit.uneven(i + 9), 2.6 }, { 0, 0.7, 0 }, if i % 2 == 0 then "leafDark" else "willowLeaf")
	end
	-- Over the river: "the city of palm trees" (DEU 34:3).
	start("FarJericho", -93, -8)
	for _, it in { { 0, 1.6, 0, 11, 3.2, 12 }, { 0, 3.4, 0, 9.4, 2, 10 } } do
		kit.add("Block", { it[4], it[5], it[6] }, { it[1], it[2], it[3] }, if it[5] > 3 then "brickDark" else "brick")
	end
	for k = 0, 6 do
		kit.add("Block", { 1.7, 1.4 + 0.5 * kit.uneven(k), 1.7 }, { -2.6 + k % 3 * 2.4, 4.8, -3 + k // 3 * 2.8 }, if k % 2 == 0 then "plaster" else "brick")
	end
	for k = 0, 16 do
		start("FarPalms" .. k % 3, -84 - 1.4 * (k % 4), -34 + k * 3.2, 0.1)
		kit.rod({ 0, 0, 0 }, { 0.2, 3.2, 0 }, 0.14, "bark", true)
		for j = 0, 5 do
			local a = j * 1.05 + k
			kit.ball({ 1.5, 0.22, 0.5 }, { 0.2 + math.cos(a) * 0.7, 3.2, math.sin(a) * 0.7 }, "palmLeaf")
		end
	end

	for i, at in { { -38, -24 }, { -40, 40 }, { 70, 10 }, { 72, 36 }, { -30, 52 }, { 60, 50 }, { -42, -44 }, { 74, -44 } } do
		start("Tamarisk" .. i % 3, at[1], at[2], 0.1)
		Camp.tamarisk(kit, 0.9 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 120 do
		local a, out = i * 2.4, 12 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out * 0.75
		if x > -42 and apart(x, z, Land.SPEAK) > 14 and apart(x, z, Land.FORK) > 14 then
			start(EdenPlants.SOFT, x, z)
			if i % 9 == 0 then
				kit.ball({ 0.8, 0.5, 0.7 }, { 0, 0.1, 0 }, "rock")
			else
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.28 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.022, if i % 2 == 0 then "straw" else "grass", true)
				end
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local MOAB, FAR = { "rock", "rockRed" }, { "rock", "grass" }
	kit.mountain(Land.SUMMIT[1], 0, Land.SUMMIT[2], 84, 58, 4, MOAB) -- "the mountain of Nebo"
	kit.mountain(130, 0, 50, 90, 40, 7, MOAB)
	kit.mountain(110, 0, -130, 100, 38, 10, MOAB)
	kit.mountain(0, 0, -160, 110, 14, 13, FAR)
	kit.mountain(0, 0, 160, 110, 12, 16, FAR)
	kit.mountain(-170, 0, -60, 110, 34, 19, FAR)
	kit.mountain(-175, 0, 50, 110, 38, 22, FAR)

	start("Return", 36, 8)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -53, 0, 1, 190 }, { 82, 0, 1, 190 }, { 0, 60, 190, 1 }, { 0, -60, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 70, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
