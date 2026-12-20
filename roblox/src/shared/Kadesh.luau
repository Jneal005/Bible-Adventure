--!strict
-- The camp at Kadesh, in the wilderness (NUM 13:26-14:45 and 20:1-13), with the
-- tabernacle standing in the middle of it, the hill country to the north, and
-- the rock the people strove beside. Where Kadesh was is not agreed; the plan is
-- Creative reconstruction. The tabernacle is the one built in episode 22
-- (Dwelling). Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local Dwelling = require("./Dwelling")
local EdenPlants = require("./EdenPlants")
local Eshcol = require("./Eshcol")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Kadesh"
Land.ORIGIN = { 2100, 6100 }
Land.GROUND = 100
Land.BLOCKS = 16
local LEVEL = 1.8
Land.GATE = { 22.5, 0 }
Land.HOME = { 42, 34 }
Land.ROCK = { -56, 34 }
Land.PASS = { 44, -56 } -- the way up into the hills
Land.TENT = Dwelling.TENT

Land.PLACES = {
	kadroll = { at = { 39, -5.6 }, face = { 30, -2 } },
	kadgate = { at = { 43, 9 }, face = { 31, 0 } },
	kadnight = { at = { 41, 8 }, face = { 27, 0 } },
	kadhome = { at = { 43, 26 }, face = { 34, 4 } },
	kadrock = { at = { -42, 46 }, face = { -54, 36 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local dunes = 0.7 * math.sin(x * 0.07 + 2) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.2 + z * 0.14)
	local open = smooth((math.max(math.abs(x) - 56, math.abs(z) - 44)) / 14)
	local land = LEVEL + (dunes + 0.5) * open
	return land + 10 * smooth((-z - 34) / 40) * (0.75 + 0.25 * math.sin(x * 0.05 + 1))
end
function Land.kind(_: number, z: number, _: number): string
	return if z < -44 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "kadlisten", group = "kadnight", at = { 37.4, 5 }, object = "The whole camp, shouting", action = "Stand still, and only listen", hold = 2, reach = 4, says = line("They shout it again, and look at you to see whether you are shouting. You are not.") },
	{ id = "kadjar", group = "kadreturn", at = { 40, 29.6 }, object = "Your family's water jar", action = "Dip out a bowl", gives = "water", reach = 3 },
	{ id = "kadgiveone", group = "kadreturn", at = { 46, -20 }, object = "A man back from the hills, out of breath", action = "Give him the water", hold = 0.6, takes = "water", reach = 3, sound = "rustle", says = line("He drinks, and will not look toward the hills. 'He told us not to,' he says. 'He told us.'") },
	{ id = "kadgivetwo", group = "kadreturn", at = { 37, -22 }, object = "Another, sitting in the sand", action = "Give him the water", hold = 0.6, takes = "water", reach = 3, sound = "rustle", says = line("He holds the bowl in both hands until they stop shaking.") },
	{ id = "kaddrink", group = "kadwater", at = { -50.6, 39.6 }, object = "Water, pouring out of the rock", action = "Drink", hold = 0.6, reach = 3.2 },
	{ id = "kadskinone", group = "kadwater", at = { -47, 41.4 }, object = "An empty water skin", action = "Fill it", hold = 0.6, reach = 2.6 },
	{ id = "kadskintwo", group = "kadwater", at = { -51.4, 44.6 }, object = "An empty water skin", action = "Fill it", hold = 0.6, reach = 2.6 },
	{ id = "kadstream", group = "kadwater", at = { -46, 37 }, object = "The stream", action = "Dip out water for the animals", gives = "water", reach = 2.8 },
	{ id = "kadtrough", group = "kadwater", at = { -36, 36.4 }, object = "A trough, and thirsty sheep", action = "Pour it in", hold = 0.6, takes = "water", reach = 3.4 },
} :: { any }

-- One of the tabernacle's sets, standing finished.
local function stand(kit: any, name: string)
	local set = Dwelling.SETS[name]
	local first = #kit.specs + 1
	set.draw(kit)
	for k = first, #kit.specs do
		if string.sub(kit.specs[k].name, 1, 6) == "After_" then
			kit.specs[k].name = "Tabernacle"
		end
	end
end
local TOP = Land.TENT.high
local MID = Dwelling.MID

Land.SETS = {
	-- "And they shewed them the fruit of the land" (NUM 13:26).
	fruit = { at = { 33, 3.4 }, draw = function(kit: any)
		kit.add("Block", { 3.4, 0.04, 1.8 }, { 0, 0.03, 0.6 }, "redPale")
		Eshcol.hung(kit, -0.5)
		for k = 0, 11 do
			local a, out = k * 2.4, 0.17 * math.sqrt(k)
			kit.ball({ 0.22, 0.22, 0.22 }, { -0.9 + math.cos(a) * out, 0.15, 0.7 + math.sin(a) * out }, if k % 4 == 0 then "red" else "pomegranateFruit")
			kit.ball({ 0.16, 0.19, 0.16 }, { 0.8 + math.cos(a) * out, 0.14, 0.7 + math.sin(a) * out }, "figFruit")
		end
	end },
	-- The cloud that rested on the tabernacle (NUM 9:15-16), and the same when "the
	-- glory of the LORD appeared" there (14:10; 20:6): only light.
	cloud = { at = { MID, 0 }, draw = Dwelling.SETS.covering.draw },
	glory = { at = { MID, 0 }, draw = function(kit: any)
		for k = 0, 8 do
			local a = k * 2.4
			kit.add("Ball", { 6.4, 4.6, 5 }, { math.cos(a) * 1.3 * math.sqrt(k), TOP + 3.4 + (k % 3) * 1.1, math.sin(a) * 0.8 * math.sqrt(k) }, "glory", { name = "Glory" })
		end
		for k = 1, 4 do
			kit.add("Ball", { 12 + k * 5, 8 + k * 5, 10 + k * 5 }, { 0, TOP + 4, 0 }, "glory", { name = "Halo" })
		end
	end },
	-- "And the water came out abundantly" (NUM 20:11).
	water = { at = { Land.ROCK[1], Land.ROCK[2] }, draw = function(kit: any)
		for k = -3, 3 do -- out of the face toward the people, and down
			local at = { 2.2 + k * 0.12, 3.4 - 0.12 * math.abs(k), 2.4 - k * 0.12 }
			for j = 1, 6 do
				local t = j / 6
				local to = { at[1] + 0.34, at[2] - 0.12 - 0.11 * j, at[3] + 0.3 }
				kit.rod(at, to, 0.2 + 0.12 * t, if k % 2 == 0 then "water" else "white", true)
				at = to
			end
		end
		for k = 0, 13 do
			kit.ball({ 0.8 + 0.3 * kit.uneven(k), 0.5, 0.7 }, { 3.7 + (k % 5) * 0.4, 0.2, 5.4 - (k % 5) * 0.5 + k // 5 * 0.4 }, "white")
		end
		for k = 0, 22 do -- a stream between the people and their beasts
			kit.add("Cylinder", { 3.2 + 0.5 * (k % 3), 0.06, 3 }, { 4.4 + k * 0.8, 0.05 + 0.002 * k, 4.6 + 1.1 * math.sin(k * 0.34) }, "water")
		end
	end },
} :: { [string]: any }

Land.TENTS = { { 42, 34 }, { 52, 33 }, { 62, 28 }, { 32, 36 }, { 22, 32 }, { 12, 34 }, { 2, 31 }, { -8, 34 }, { -18, 32 }, { 56, 44 }, { 44, 46 }, { 30, 48 }, { 8, 46 }, { -4, 46 }, { 64, 12 }, { 66, -4 }, { 62, -20 }, { -34, 8 }, { -36, -6 }, { -46, -14 }, { -44, 14 }, { -60, 4 }, { -26, -26 }, { -14, -24 }, { -2, -26 }, { 12, -24 }, { 22, -27 } }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, y or Land.height(x, z))
	end
	for i, name in { "frame", "cover", "door", "altar", "laver", "court", "gate" } do
		local at = Dwelling.SETS[name].at
		start("Tabernacle" .. i, at[1], at[2])
		stand(kit, name)
	end
	for i, at in Land.TENTS do
		start("Tent" .. i, at[1], at[2], nil, at[2] < -20)
		Camp.tent(kit, i)
	end
	for i, at in { { 47, 27 }, { 27, 28 }, { 4, 25 }, { -40, 2 }, { 58, 4 }, { 4, -19 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	start("Jars", 40, 30.6)
	Camp.jar(kit, 0, 0, 1.5)
	Camp.jar(kit, 0.9, 0.3, 1.1)

	-- The rock: pale and cracked, not the red crag in Horeb.
	start("KadeshRock", Land.ROCK[1], Land.ROCK[2], LEVEL)
	for i, it in { { 0, 2.6, 0, 7, 7, 6 }, { -3.6, 1.8, 1.6, 5, 4.8, 5 }, { 1.6, 1.8, -3, 5.4, 5, 4.6 }, { -0.8, 5.4, -0.8, 4.4, 3.6, 4 }, { -4, 1, -3.4, 4, 3, 4 } } do
		kit.ball({ it[4], it[5], it[6] }, { it[1], it[2], it[3] }, if i % 2 == 0 then "rock" else "stoneDark", { collide = true })
	end
	kit.rod({ 2.3, 4.6, 2.2 }, { 2.9, 1.2, 2.9 }, 0.16, "rockDark")
	for k = 0, 7 do
		kit.ball({ 1.1 + kit.uneven(k), 0.8, 1 }, { -2 + k * 0.9, 0.2, 5 - k * 1.2 }, if k % 2 == 0 then "stoneDark" else "rock")
	end
	start("Trough", -36, 34.6)
	Camp.trough(kit, 0, 0, 3)
	for k = 0, 1 do
		start("Skins" .. k, ({ -47, -51.4 })[k + 1], ({ 42, 45.2 })[k + 1])
		kit.ball({ 0.6, 0.18, 0.34 }, { 0, 0.08, 0 }, "leather")
		kit.ball({ 0.18, 0.12, 0.14 }, { 0.34, 0.07, 0 }, "leather")
	end

	for i, at in { { 76, 36 }, { 78, -14 }, { -74, 44 }, { -76, -8 }, { 70, 56 }, { -30, 56 }, { 16, 58 }, { -68, -30 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Midian.acacia(kit, 0.9 + 0.35 * kit.uneven(i), i)
	end
	for i = 1, 70 do
		local x, z = -80 + i * 37 % 160, -42 - 17 * math.abs(kit.uneven(i))
		if apart(x, z, Land.PASS) > 8 and not (math.abs(x - 44) < 6) then
			start("Rocks" .. i % 4, x, z)
			local s = 0.7 + 1.3 * kit.uneven(i + 3) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "stoneDark")
		end
	end
	for i = 1, 90 do
		local a, out = i * 2.4, 40 + 44 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out * 0.7
		if math.abs(z) > 14 and not (apart(x, z, Land.ROCK) < 24) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 2 == 0 then "straw" else "thorn", true)
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local HILLS, BARE = { "rock", "grass" }, { "rockRed", "rock" }
	kit.mountain(-60, 0, -140, 110, 44, 4, HILLS)
	kit.mountain(40, 0, -150, 130, 54, 7, HILLS) -- "the top of the mountain" (NUM 14:40)
	kit.mountain(130, 0, -110, 90, 36, 10, HILLS)
	kit.mountain(165, 0, 50, 90, 22, 13, BARE)
	kit.mountain(0, 0, 160, 130, 24, 16, BARE)
	kit.mountain(-160, 0, 30, 90, 28, 19, BARE)

	start("Return", 52, 22)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 88, 0, 1, 190 }, { 0, 66, 190, 1 }, { 0, -62, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
