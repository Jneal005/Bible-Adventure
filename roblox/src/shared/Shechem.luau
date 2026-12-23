--!strict
-- Shechem, between two mountains (JOS 8:33), with "an oak, that was by the
-- sanctuary of the LORD" (24:26). What the sanctuary was the text does not say,
-- so nothing is drawn for it. The great stone is a set, for it is set up in the
-- story. The plan is Creative reconstruction. Pure, in metres; +X is east, +Z
-- south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Shechem"
Land.ORIGIN = { 2100, 7700 }
Land.GROUND = 90
Land.BLOCKS = 20 -- the ridge rises to about 20 m
Land.OAK = { 0, -18 }
Land.STONE = { 7, -10 } -- under the oak's outer boughs
Land.SPEAK = { -1, -8 }
Land.FIELD = { 34, 26 } -- "a parcel of ground" (JOS 24:32)

Land.PLACES = {
	sheroad = { at = { 46, 14 }, face = { 0, -18 } },
	sheear = { at = { -3, 7 }, face = { -1, -8 } },
	sheleave = { at = { 16, 5 }, face = { 7, -10 } },
	shefield = { at = { 24, 18 }, face = { 34, 26 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local rough = 0.6 * math.sin(x * 0.08 + 1) * math.cos(z * 0.1)
	local side = smooth((math.abs(z) - 34) / 34)
	return 2 + rough * smooth((math.max(math.abs(x), math.abs(z + 2)) - 26) / 10) + 16 * side + 1.4 * math.sin(x * 0.12 + z * 0.1) * side
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - 12 - 3 * math.sin(x * 0.05)) < 2 and math.abs(x) > 18 then
		return "Sand"
	end
	return if height > 9 then "Slate" elseif (x + 3) ^ 2 + (z - 4) ^ 2 < 260 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
local function voice(id: string, group: string): any -- the people's own words are in the verse that follows
	return { id = id, group = group, at = { -3, 4 }, object = "All the people, answering", action = "Say it with them", hold = 1, reach = 60, sound = "shout" }
end
local function talk(id: string, at: { number }, object: string, text: string): any -- episode 39
	return { id = id, group = "talk", at = at, object = object, action = "Listen", hold = 1, reach = 3.4, sound = "breath", says = { text = text, label = ADDED } }
end
Land.SPOTS = {
	talk("shetalk1", { 30, 10 }, "Two men from Ephraim", "Every third month at the king's works, and the harvest rotting at home."),
	talk("shetalk2", { 22, 22 }, "A woman with a basket", "They took my two sons for the levy. One came back."),
	talk("shetalk3", { 38, 20 }, "An old farmer", "Taxes in grain, taxes in oil, taxes in men. We will see what the son says."),
	voice("sheone", "answerone"),
	voice("shetwo", "answertwo"),
	voice("shethree", "answerthree"),
	{ id = "shestone", group = "witness", at = { 7, -7.8 }, object = "The great stone, under the oak", action = "Lay your hand on it", hold = 1.2, reach = 3.4, says = { text = "Cold, and rough, and much taller than you are. It was here when you said it. It will be here tomorrow.", label = ADDED } },
} :: { any }

Land.SETS = {
	stone = { at = Land.STONE, draw = function(kit: any)
		kit.ball({ 1.9, 3.6, 1.2 }, { 0, 1.5, 0 }, "stone", { collide = true })
		kit.ball({ 1.5, 2.2, 1 }, { 0.2, 2.2, 0.1 }, "rock")
		for k = 0, 8 do
			local a = k * 0.7
			kit.ball({ 0.7, 0.5, 0.6 }, { math.cos(a) * 1.2, 0.1, math.sin(a) * 0.9 }, if k % 2 == 0 then "stoneDark" else "rock")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Oak", Land.OAK[1], Land.OAK[2], 0.2)
	Camp.greatTree(kit, 2, 5)
	for i, at in { { 44, 30 }, { 54, 24 }, { 58, 4 }, { 50, -8 }, { 40, -20 }, { -34, 22 }, { -44, 14 }, { -40, -14 }, { -52, -4 }, { -28, 30 }, { -58, 24 }, { 66, 14 } } do -- people who have come a long way
		start("Tent" .. i, at[1], at[2], nil, i % 2 == 0)
		Camp.tent(kit, i)
	end
	start("Town", -74, -6)
	Camp.town(kit, 22, 5, 4)
	for i = 0, 25 do
		local x = -78 + i * 6.3
		local z = (if i % 2 == 0 then 1 else -1) * (38 + 8 * math.abs(kit.uneven(i)))
		start("Trees" .. i % 5, x, z, 0.1)
		EdenPlants.draw[({ "olive", "olive", "almond", "fig", "carob" })[i % 5 + 1]](kit, 1.1 + 0.2 * kit.uneven(i), i)
	end
	for i = 0, 33 do -- crags on the two mountains
		local x = -84 + i * 5.1
		local z = (if i % 2 == 0 then 1 else -1) * (56 + 9 * kit.uneven(i + 5))
		start("Crags" .. i % 4, x, z)
		local s = 1.3 + 0.6 * kit.uneven(i)
		kit.ball({ 4 * s, 2.6 * s, 3 * s }, { 0, 0.4, 0 }, if i % 3 == 0 then "stone" else "rock")
		kit.ball({ 2.4 * s, 1.8 * s, 2.4 * s }, { 2 * s, 0.2, 0.6 }, "rockDark")
	end
	start("Parcel", Land.FIELD[1], Land.FIELD[2]) -- a field with a low wall
	for k = 0, 27 do
		local a = k * math.pi * 2 / 28
		local x = math.clamp(math.cos(a) * 9, -6.4, 6.4)
		local z = math.clamp(math.sin(a) * 7, -5, 5)
		kit.ball({ 1.5, 0.8, 0.9 }, { x, 0.3, z }, if k % 2 == 0 then "stone" else "rock")
	end
	for i = 1, 170 do
		local x, z = -84 + i * 47 % 168, -46 + i * 31 % 92
		if (x + 3) ^ 2 + (z - 4) ^ 2 > 250 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 4 == 0 then "straw" else "grass", true)
			end
			if i % 5 == 0 then
				kit.ball({ 0.14, 0.1, 0.14 }, { 0.1, 0.32, 0.08 }, ({ "red", "yellow", "white", "indigoLight" })[i % 4 + 1])
			end
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -150, 150, 74, 4, { "rock", "rockDark" }) -- Ebal, the barer of the two
	kit.mountain(0, 0, 150, 150, 68, 7, { "rock", "grass" }) -- Gerizim
	kit.mountain(-200, 0, 0, 100, 26, 10, { "grass", "rock" })
	kit.mountain(200, 0, 0, 100, 24, 13, { "grass", "rock" })

	start("Return", 40, 8)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 160 }, { 84, 0, 1, 160 }, { 0, 60, 180, 1 }, { 0, -60, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
