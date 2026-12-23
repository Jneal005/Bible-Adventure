--!strict
-- "Mesopotamia, unto the city of Nahor" (GEN 24:10): the desert road, a well
-- "without the city", and the yard of Bethuel's house. The woman "went down to
-- the well ... and came up" (GEN 24:16), so it lies at the foot of steps. The
-- rest is Creative reconstruction from the period guide. Pure, in metres; +X is
-- east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Nahor"
Land.ORIGIN = { 3700, 2900 }
Land.GROUND = 92
Land.WELL = { 14, 8 }
Land.TROUGH = { 7, 12 }
Land.GATE = { 46, 2 }
Land.SHADE = { -50, 26 }
Land.NIGHT = { -40, -24 }
Land.YARD = { 34, -58 }

Land.PLACES = {
	desertroad = { at = { -76, 46 }, face = { -60, 36 } },
	desertnight = { at = { -51, 8 }, face = { -43, -14 } },
	desertback = { at = { -51, 8 }, face = { -62, 30 } },
	nahorwell = { at = { -10, 14 }, face = { 10, 10 } },
	labanyard = { at = { 34, -51 }, face = { 34, -62 } },
	labanmorning = { at = { 35, -55 }, face = { 31, -64 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local dunes = smooth((-8 - x) / 22)
	local land = 2 + dunes * (1 + 1.1 * math.sin(x * 0.1 + z * 0.05) + 0.6 * math.sin(z * 0.13 - x * 0.04))
	land += 6.5 * smooth((11 - math.abs(x + 23)) / 11) -- a long ridge: the city is not seen until you come to it
	for _, flat in { { Land.SHADE, 8 }, { Land.NIGHT, 7 } } do
		local at, r = flat[1] :: any, flat[2] :: any
		land += (2.2 - land) * smooth((r + 6 - apart(x, z, at)) / 6)
	end
	land += smooth((math.abs(z - 4) - 64) / 20) * (4 + 1.5 * math.sin(x * 0.08))
	land += smooth((-x - 72) / 14) * 4
	return math.min(land - 1.5 * smooth((4.6 - apart(x, z, Land.WELL)) / 2.6), 12)
end
function Land.kind(x: number, z: number, _: number): string
	local far = apart(x, z, Land.WELL)
	if z < -47 and x > 19 and x < 49 then -- the trodden yard
		return "Mud"
	end
	if far < 4.4 or math.abs(z - 6) < 2.2 + 0.4 * math.sin(x) and x > 14 and x < 48 then
		return "Mud"
	end
	return if x > -4 + 4 * math.sin(z * 0.12) and (far < 19 + 2 * math.sin(x * 0.6) or math.sin(x * 0.15) * math.sin(z * 0.13) > 0.2) then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
Land.SPOTS = {
	{ id = "waterskin", group = "shade", at = { -52, 24 }, object = "Water skins", action = "Share out the water", hold = 1, reach = 3, says = { text = "One cup each, and one for the old camel. The rest must last.", label = ADDED } },
	{ id = "tighten", group = "shade", at = { -47, 28 }, object = "Loose saddle rope", action = "Tie it again", hold = 0.8, reach = 3.2, sound = "rustle" },
	{ id = "kneela", group = "kneel", at = { 2, 17 }, object = "First camel", action = "Make it kneel", hold = 0.8, reach = 3.4, sends = { cue = "change", id = "camel01", who = "camelkneelload" } },
	{ id = "kneelb", group = "kneel", at = { -1.4, 13 }, object = "Second camel", action = "Make it kneel", hold = 0.8, reach = 3.4, sends = { cue = "change", id = "camel02", who = "camelkneelload" } },
	{ id = "kneelc", group = "kneel", at = { -5, 18 }, object = "The stubborn one", action = "Make it kneel", hold = 0.8, strokes = 3, reach = 3.4, sends = { cue = "change", id = "camel03", who = "camelkneelload" }, says = { text = "It groans like an old door, and then it kneels.", label = ADDED } },
	{ id = "steady1", group = "steady", at = { 2, 17 }, object = "Thirsty camel", action = "Hold it back", hold = 0.8, reach = 3.4 },
	{ id = "steady2", group = "steady", at = { -1.4, 13 }, object = "Thirsty camel", action = "Hold it back", hold = 0.8, reach = 3.4 },
	-- In the yard (GEN 24:32).
	{ id = "ungird1", group = "yard", at = { 28.4, -56.4 }, object = "Camel", action = "Take off its load", hold = 0.8, reach = 3.2, sound = "rustle", sends = { cue = "change", id = "camel01", who = "camelkneel" } },
	{ id = "ungird2", group = "yard", at = { 26.6, -61.6 }, object = "Camel", action = "Take off its load", hold = 0.8, reach = 3.2, sound = "rustle", sends = { cue = "change", id = "camel02", who = "camelkneel" } },
	{ id = "takestraw", group = "yard", at = { 43.4, -50.6 }, object = "Straw and provender", action = "Take an armful", gives = "straw" },
	{ id = "manger1", group = "yard", at = { 27.6, -53.4 }, object = "Manger", action = "Fill it", takes = "straw", reach = 3, sound = "rustle" },
	{ id = "manger2", group = "yard", at = { 25.4, -58.4 }, object = "Manger", action = "Fill it", takes = "straw", reach = 3, sound = "rustle", after = "manger1" },
	{ id = "takebasin", group = "yard", at = { 43.6, -57 }, object = "Water jars", action = "Take one up", gives = "water" },
	{ id = "basin", group = "yard", at = { 36, -60.4 }, object = "Basin", action = "Pour water for the men's feet", takes = "water", reach = 3, says = { text = "The first thing a guest was given: water for feet that had walked all day.", label = PERIOD } },
} :: { any }

Land.SETS = {
	gifts = { at = { 34, -61.4 }, draw = function(kit: any) -- "jewels of silver, and jewels of gold, and raiment" (GEN 24:53)
		kit.add("Block", { 2.6, 0.04, 1.3 }, { 0, 0.04, 0 }, "indigo")
		for k = 0, 2 do
			kit.add("Block", { 0.55, 0.1, 0.42 }, { -0.8, 0.1 + k * 0.1, 0 }, ({ "red", "bluePale", "yellow" })[k + 1])
		end
		for k = 0, 4 do
			kit.add("Cylinder", { 0.2, 0.03, 0.2 }, { 0.1 + k % 3 * 0.26, 0.08, (k // 3) * 0.3 - 0.15 }, if k % 2 == 0 then "gold" else "white")
		end
		kit.ball({ 0.3, 0.16, 0.2 }, { 1, 0.13, 0.1 }, "gold")
	end },
	lamps = { at = { 34, -63 }, draw = function(kit: any)
		for _, x in { -3.6, 3.6 } do
			kit.add("Block", { 0.3, 0.9, 0.3 }, { x, 0.45, 0 }, "brick")
			kit.ball({ 0.3, 0.12, 0.22 }, { x, 0.95, 0 }, "brickDark")
			kit.ball({ 0.09, 0.16, 0.09 }, { x, 1.06, 0.08 }, "flameLight")
			kit.specs[#kit.specs].name = "Fire"
		end
	end },
	nightfire = { at = Land.NIGHT, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("City", Land.GATE[1] + 4, Land.GATE[2] + 8, 0.1, true)
	Camp.town(kit, 64, 6, 5)

	-- The well at the foot of steps, and the trough above it.
	start("Well", Land.WELL[1], Land.WELL[2])
	kit.add("Cylinder", { 2.6, 0.06, 2.6 }, { 0, 0.24, 0 }, "river")
	for k = 0, 13 do
		local a = k * math.pi * 2 / 14
		kit.ball({ 0.6, 0.44, 0.5 }, { math.cos(a) * 1.45, 0.22, math.sin(a) * 1.45 }, if k % 3 == 0 then "stoneDark" else "stone")
	end
	for k = 0, 4 do -- down from the side of the trough
		kit.add("Block", { 0.62, 0.3, 2.2 }, { -2.0 - k * 0.56, 0.1 + k * 0.3, 0.6 }, if k % 2 == 0 then "stone" else "stoneDark", { collide = true })
	end
	start("Trough", Land.TROUGH[1], Land.TROUGH[2])
	Camp.trough(kit, 0, 0, 5)
	kit.add("Block", { 4.6, 0.04, 0.62 }, { 0, 0.4, 0 }, "river")

	-- The desert road: tall rocks for shade at noon, and standing stones.
	for k, at in { { -55, 22, 2.6 }, { -52.6, 19.4, 3.4 }, { -49, 18.6, 2.4 }, { -57, 26, 1.9 } } do
		start("Tall", at[1], at[2], 0.4)
		local h = at[3] :: any
		kit.add("Ball", { 3.4, h * 2.2, 2.8 }, { 0, h * 0.8, 0 }, if k % 2 == 0 then "rock" else "rockDark", { collide = true })
		kit.add("Ball", { 2.2, h * 1.3, 2.4 }, { 1.1, h * 0.4, 0.8 }, "rock", { collide = true })
	end
	start("Skins", -52, 24)
	for k = 0, 2 do
		kit.ball({ 0.6, 0.3, 0.34 }, { k * 0.5 - 0.5, 0.16, k % 2 * 0.3 }, "leather")
	end
	for i, at in { { -66, 40 }, { -48, -2 }, { -45, -13 }, { -8, 2 }, { -12, 8 } } do
		start("Stones" .. i % 2, at[1], at[2], 0.15)
		kit.add("Ball", { 0.9, 2.2, 0.7 }, { 0, 0.8, 0 }, if i % 2 == 0 then "stone" else "stoneDark", { collide = true })
	end
	start("Cold", Land.NIGHT[1], Land.NIGHT[2])
	Camp.hearth(kit, false)

	-- Bethuel's house and its yard: "room for the camels" (GEN 24:31).
	local yx, yz = Land.YARD[1], Land.YARD[2]
	start("Yard", yx, yz)
	for _, wall in { { 0, -12.6, 26, 0.6 }, { -13, -2, 0.6, 21.6 }, { 13, -2, 0.6, 21.6 }, { -7.6, 8.6, 11.2, 0.6 }, { 7.6, 8.6, 11.2, 0.6 } } do
		kit.add("Block", { wall[3], 2.6, wall[4] }, { wall[1], 1.3, wall[2] }, "brick", { collide = true })
		kit.add("Block", { wall[3] + 0.16, 0.16, wall[4] + 0.16 }, { wall[1], 2.66, wall[2] }, "roofTan")
	end
	start("House", yx, yz - 8.4)
	-- A hall open to the yard, with rooms on both sides.
	kit.add("Block", { 22, 0.3, 6.8 }, { 0, 3.3, 0 }, "roofTan", { collide = true })
	kit.add("Block", { 22, 3.2, 0.5 }, { 0, 1.6, -3.1 }, "plaster", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { 6, 3.2, 6.2 }, { side * 8, 1.6, 0 }, "plaster", { collide = true })
		kit.add("Block", { 1.2, 2, 0.12 }, { side * 8, 1, 3.14 }, "bark")
		kit.add("Block", { 1.6, 0.22, 0.18 }, { side * 8, 2.1, 3.16 }, "doorBlue")
		kit.add("Cylinder", { 0.36, 3.2, 0.36 }, { side * 2.4, 1.6, 2.9 }, "wood", { collide = true })
		kit.add("Block", { 2.6, 0.08, 1.2 }, { side * 2.8, 0.06, -0.6 }, if side > 0 then "red" else "yellow")
		kit.ball({ 0.9, 0.36, 0.5 }, { side * 3.4, 0.24, -1 }, if side > 0 then "yellow" else "redPale")
	end
	kit.add("Block", { 2.4, 0.06, 2.4 }, { 0, 0.05, 0 }, "redPale")
	start("Byre", 43.6, -50.4)
	for k = 0, 8 do
		kit.ball({ 1.3, 0.8, 1.1 }, { k % 3 * 0.8 - 0.8, 0.3 + k // 3 * 0.4, k // 3 * 0.2 + 0.2 }, if k % 2 == 0 then "straw" else "barley")
	end
	start("Jars", 43.8, -57.6)
	for k = 0, 2 do
		Houses.pot(kit, k * 0.7 - 0.7, k % 2 * 0.3, 0, "water", 1)
	end
	start("Basin", 36, -61)
	kit.add("Cylinder", { 1.1, 0.26, 1.1 }, { 0, 0.13, 0 }, "brickDark")
	kit.add("Cylinder", { 0.9, 0.02, 0.9 }, { 0, 0.27, 0 }, "water", { name = "After_basin" })
	for n, at in { { 27.8, -52.6 }, { 25, -57.6 } } do
		start("Manger", at[1], at[2])
		kit.add("Block", { 2, 0.5, 0.8 }, { 0, 0.25, 0 }, "timberDark")
		for k = 0, 3 do
			kit.ball({ 0.7, 0.4, 0.6 }, { k * 0.44 - 0.66, 0.52, 0 }, if k % 2 == 0 then "straw" else "barley")
			kit.specs[#kit.specs].name = "After_manger" .. n
		end
	end

	for i, at in { { 24, 20 }, { 2, -8 }, { 30, 26 }, { 22, -14 }, { 38, 30 }, { 6, 30 }, { 10, -26 }, { -2, -34 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "palm", "olive", "fig", "palm" })[i % 4 + 1]](kit, 1.05 + 0.1 * kit.uneven(i), i)
	end
	for i = 1, 200 do
		local a, out = i * 2.4, 6 + 76 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x < 44 and z > -44 and apart(x, z, Land.WELL) > 6 and apart(x, z, Land.TROUGH) > 4 and apart(x, z, Land.SHADE) > 4 and apart(x, z, Land.NIGHT) > 3 then
			if i % 6 == 0 then
				start("Rocks" .. i % 4, x, z, 0.2)
				local w = 0.6 + 0.9 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.6, w * 0.8 }, { 0, 0.12, 0 }, if i % 12 == 0 then "rock" else "rockDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.2 }, 0.021, if x > 0 then "grass" elseif i % 2 == 0 then "thornLight" else "straw", true)
				end
			end
		end
	end

	start("Return", 4, 24)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -84, 0, 1, 184 }, { 60, 0, 1, 184 }, { 0, 74, 170, 1 }, { 0, -76, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
