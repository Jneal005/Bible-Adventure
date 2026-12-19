--!strict
-- "The land of Moriah" (GEN 22:2): a path north through stony hills, two resting
-- places, and one mountain seen "afar off" (GEN 22:4). The text does not say which
-- mountain it was, and neither does the game. Nothing of the altar is drawn: the
-- player stays below (GEN 22:5). Creative reconstruction. Pure, in metres; +X is
-- east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Moriah"
Land.ORIGIN = { 2900, 2900 }
Land.GROUND = 92
Land.BLOCKS = 26 -- terrain blocks above height 0, for the mountain (FillGround)
Land.PATH = { { -62, 76 }, { -56, 60 }, { -42, 47 }, { -20, 52 }, { 4, 46 }, { 26, 38 }, { 36, 22 }, { 24, 10 }, { 6, 8 } }
Land.CAMP1 = { -42, 47 }
Land.CAMP2 = { 27, 37 }
Land.WAIT = { 6, 8 }
Land.SPRING = { -72, 50 }
Land.TOP = { 4, -56 }
Land.HEIGHT = 25
Land.UP = { { 5, 0 }, { -3, -12 }, { 8, -22 }, { -4, -33 }, { 6, -43 }, { 3, -54 }, { 3, -66 } } -- the way the two go up

Land.PLACES = {
	moriahroad = { at = { -61, 73 }, face = { -56, 60 } },
	moriahcamp1 = { at = { -38, 49 }, face = { -20, 52 } },
	moriahcamp2 = { at = { 30, 33 }, face = { 36, 22 } },
	moriahwait = { at = { 10, 12 }, face = { 4, -10 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function along(x: number, z: number, a: { number }, b: { number }): number
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - a[1] - dx * t) ^ 2 + (z - a[2] - dz * t) ^ 2)
end
-- How far a point is from the way between the hills.
function Land.off(x: number, z: number): number
	local far = math.min(along(x, z, Land.PATH[2], Land.SPRING), along(x, z, Land.WAIT, { 4, -20 }) - 9)
	for i = 1, #Land.PATH - 1 do
		far = math.min(far, along(x, z, Land.PATH[i], Land.PATH[i + 1]))
	end
	return math.max(0, math.min(far, apart(x, z, Land.CAMP1) - 5, apart(x, z, Land.CAMP2) - 5))
end

function Land.height(x: number, z: number): number
	local land = 2 + 0.15 * math.sin(x * 0.3 + z * 0.2)
	local hill = 5.5 + 2.2 * math.sin(x * 0.09 + 1) * math.cos(z * 0.08) + 0.6 * math.sin(x * 0.31 - z * 0.23)
	land += hill * smooth((Land.off(x, z) - 4) / 13)
	local far = apart(x, z, Land.TOP)
	local slope = smooth((44 - far) / 41)
	land = math.max(land, 2 + (Land.HEIGHT - 2) * slope + 0.7 * math.sin(x * 0.4) * math.cos(z * 0.35) * smooth(slope * 3) * smooth((1 - slope) * 4))
	return land + smooth((math.sqrt(x * x + z * z) - 74) / 18) * 3
end
function Land.kind(x: number, z: number, height: number): string
	local far = apart(x, z, Land.SPRING)
	if far < 9 + 1.5 * math.sin(x) then
		return "LeafyGrass"
	elseif Land.off(x, z) < 2.4 + 0.5 * math.sin(x * 0.5 + z * 0.4) then
		return "Mud"
	end
	local patch = math.sin(x * 0.13 + 2) * math.sin(z * 0.11) + 0.3 * math.sin(x * 0.4 + z * 0.3)
	return if patch > -0.1 and height < 20 then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local ROCKS = { { 12, 44.4 }, { 14.4, 42 }, { 15, 45.4 } }
Land.SPOTS = {
	{ id = "spring", group = "day1", at = { -71, 51 }, object = "Spring", action = "Fill the water skins", hold = 1.2, reach = 3.2, says = { text = "Cold, and it tastes of stone.", label = ADDED } },
	{ id = "fire1", group = "dusk1", at = { -45, 45 }, object = "Hearth", action = "Light the fire", hold = 1, sends = { cue = "show", set = "moriah_fire1", fade = 1 } },
	{ id = "givewater", group = "day2", at = { 30.4, 39 }, object = "Donkey", action = "Give it water", hold = 1, reach = 3.4 },
	-- While the two are away (GEN 22:5, "Abide ye here with the ass").
	{ id = "tether", group = "wait", at = { 14.2, 8.8 }, object = "Donkey's rope", action = "Tie it to the tree", hold = 0.8, reach = 3.2, sound = "rustle" },
	{ id = "grasspile", group = "wait", at = { 16, 14 }, object = "Dry grass", action = "Gather an armful", hold = 0.6, gives = "fodder" },
	{ id = "fodderlay", group = "wait", at = { 11.4, 6 }, after = "tether", object = "Donkey", action = "Give it the grass", takes = "fodder", reach = 3.2, sound = "rustle" },
} :: { any }
for n, at in { { -48, 52 }, { -36, 43.6 }, { -38, 53.6 } } do
	table.insert(Land.SPOTS, { id = "brush" .. n, group = "dusk1", at = at, object = "Dry brush", action = "Gather it", hold = 0.6, sound = "rustle" })
end
for n, at in ROCKS do
	table.insert(Land.SPOTS, { id = "fallen" .. n, group = "day2", at = at, object = "Fallen stone", action = "Roll it aside", hold = 0.6, strokes = 2, reach = 3.2, sound = "dig" })
end

local function fire(kit: any)
	Camp.hearth(kit, true)
end
Land.SETS = {
	fire1 = { at = { -45, 44.4 }, draw = fire },
	fire2 = { at = { 24, 35 }, draw = fire },
	smoke = { at = { 3, -62, Land.HEIGHT - 1.5 }, draw = function(kit: any) -- one thin line, from behind the top
		for k = 0, 22 do
			kit.add("Ball", { 1.1 + k * 0.13, 2 + k * 0.1, 1.1 + k * 0.13 }, { 0.012 * k * k + 0.35 * kit.uneven(k), k * 1.25, 0.3 * kit.uneven(k + 5) }, "smoke", { name = "HazeSmoke" })
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	-- Piles of stones that mark the way, at each turning.
	for i = 2, #Land.PATH - 1 do
		local a, b = Land.PATH[i], Land.PATH[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local long = math.sqrt(dx * dx + dz * dz)
		for step = 1, 2 do
			local t = step / 2.4
			local side = if (i + step) % 2 == 0 then 3 else -3
			start("Markers" .. i % 3, a[1] + dx * t - dz / long * side, a[2] + dz * t + dx / long * side, 0.1)
			for k = 0, 3 do
				kit.ball({ 0.9 - k * 0.17, 0.44, 0.8 - k * 0.15 }, { 0.04 * kit.uneven(k + i), 0.2 + k * 0.36, 0 }, if (i + k) % 2 == 0 then "stone" else "stoneDark")
			end
		end
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2])
	kit.add("Cylinder", { 3.4, 0.06, 2.6 }, { 0, 0.05, 0 }, "river")
	for k = 0, 10 do
		local a = k * 0.571
		kit.ball({ 0.7 + 0.2 * kit.uneven(k), 0.5, 0.6 }, { math.cos(a) * 1.9, 0.1, math.sin(a) * 1.5 }, if k % 3 == 0 then "rockDark" else "rock")
	end
	for k = 0, 4 do
		kit.ball({ 1.7, 1.2, 1.5 }, { -2.4 + 0.5 * kit.uneven(k), 0.5 + k * 0.4, -1.6 + k * 0.8 }, if k % 2 == 0 then "rock" else "rockDark")
	end
	start("Cold1", -45, 44.4)
	Camp.hearth(kit, false)
	start("Cold2", 24, 35)
	Camp.hearth(kit, false)
	for n, at in { { -48, 52 }, { -36, 43.6 }, { -38, 53.6 } } do
		start("Brush", at[1], at[2])
		local first = #kit.specs + 1
		for k = 0, 8 do
			local a = k * 0.8
			kit.rod({ math.cos(a) * 0.1, 0.05, math.sin(a) * 0.1 }, { math.cos(a) * 0.6, 0.4 + 0.2 * kit.uneven(k), math.sin(a) * 0.6 }, 0.028, if k % 2 == 0 then "straw" else "bark", true)
		end
		for k = first, #kit.specs do
			kit.specs[k].name = "Before_brush" .. n
		end
	end
	for n, at in ROCKS do
		start("Fallen", at[1], at[2], 0.1)
		kit.add("Ball", { 1.7, 1.35, 1.5 }, { 0, 0.5, 0 }, if n == 2 then "rockDark" else "rock", { name = "Before_fallen" .. n, collide = true })
		kit.add("Ball", { 0.9, 0.7, 0.8 }, { 0.9, 0.25, 0.4 }, "rockDark", { name = "Before_fallen" .. n })
	end
	start("Fodder", 16, 14)
	for k = 0, 9 do
		kit.rod({ 0.1 * k - 0.5, 0, 0.2 * kit.uneven(k) }, { 0.1 * k - 0.45, 0.75 + 0.15 * kit.uneven(k + 3), 0.2 * kit.uneven(k) }, 0.03, if k % 2 == 0 then "straw" else "grassLight", true)
	end

	start("WaitTree", 15, 7, 0.1)
	EdenPlants.draw.olive(kit, 1.35, 3)
	for i, at in { { -64, 60 }, { -30, 57 }, { -10, 46 }, { 16, 32 }, { 42, 32 }, { 32, 4 }, { -14, 14 }, { -22, 30 }, { -2, 30 }, { 50, 10 }, { -40, 20 }, { 48, 48 } } do
		start("HillTrees" .. i % 4, at[1], at[2], 0.2)
		EdenPlants.draw[({ "olive", "carob", "almond" })[i % 3 + 1]](kit, 1 + 0.12 * kit.uneven(i), i)
	end
	for i = 0, 25 do -- dark trees and bushes over the mountain, small with distance
		local a, r = i * 2.4, 9 + 32 * ((i * 0.618) % 1)
		local x, z = Land.TOP[1] + math.cos(a) * r, Land.TOP[2] + math.sin(a) * r
		local clear = 99
		for k = 1, #Land.UP - 1 do
			clear = math.min(clear, along(x, z, Land.UP[k], Land.UP[k + 1]))
		end
		if clear > 3.4 then
			start("Slope" .. i % 3, x, z, 0.2)
			local s = 1 + 0.25 * kit.uneven(i)
			kit.rod({ 0, 0, 0 }, { 0.1, 1.5 * s, 0 }, 0.16, "barkDark", true)
			kit.ball({ 2.5 * s, 1.9 * s, 2.5 * s }, { 0, 2.1 * s, 0 }, if i % 2 == 0 then "leafDark" else "carobLeaf")
			kit.ball({ 1.8 * s, 1.3 * s, 1.8 * s }, { 0.5, 2.7 * s, 0.2 }, "leaf")
		end
	end
	for i = 1, 260 do
		local a, out = i * 2.4, 4 + 78 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local off = Land.off(x, z)
		if off > 2.6 then
			if i % 5 == 0 then
				start("Rocks" .. i % 5, x, z, 0.2)
				local w = 0.8 + 1.3 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.7, w * 0.8 }, { 0, 0.15, 0 }, if i % 10 == 0 then "rock" else "rockDark", { collide = w > 1.2 })
			elseif z > -20 then
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.32 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.021, if i % 3 == 0 then "thornLight" else "grass", true)
				end
			end
		end
	end

	start("Return", -64, 77)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	-- The player goes no nearer the mountain than its foot (GEN 22:5).
	for i, wall in { { -82, 0, 1, 184 }, { 72, 0, 1, 184 }, { 0, 82, 170, 1 }, { 0, -12, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 80, wall[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
