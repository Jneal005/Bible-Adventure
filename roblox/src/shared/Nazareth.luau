--!strict
-- Nazareth, "a city of Galilee" (LUK 1:26): a small hill village of stone houses
-- with flat roofs, a spring, terraces and olive trees. Mary's house (the doorway
-- the scene is framed through), Joseph's workshop, and the spring below. The
-- layout is Creative reconstruction; houses, terraces and the spring follow the
-- period guide for Roman Galilee. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Nazareth"
Land.ORIGIN = { 2900, 11700 }
Land.GROUND = 118
Land.BLOCKS = 10
Land.MARY = { 0, 0 } -- Mary's house, its door on the east side
Land.JOSEPH = { 14, 12 } -- Joseph's house and workshop
Land.SPRING = { -16, 16 }
Land.STREET = { 8, 0 }

Land.PLACES = {
	nazdoor = { at = { 6, 0.6 }, face = Land.MARY },
	nazjoseph = { at = { 14, 17 }, face = Land.JOSEPH },
	nazspring = { at = { -12, 18 }, face = Land.SPRING },
	nazstreet = { at = { 10, -6 }, face = { 10, 10 } },
}

function Land.height(x: number, z: number): number
	local hill = 6 * math.clamp((-z + 20) / 60, 0, 1) -- the village climbs the hill to the north
	local terraces = math.floor(hill / 1.2) * 1.2 * 0.4 + hill * 0.6
	local rough = 0.2 * math.sin(x * 0.1) * math.cos(z * 0.12)
	return math.clamp(1.6 + terraces + rough, 0.6, 9)
end
function Land.kind(x: number, z: number, height: number): string
	if (x - Land.SPRING[1]) ^ 2 + (z - Land.SPRING[2]) ^ 2 < 10 then
		return "Mud"
	end
	return if math.abs(z) < 2 and x > 3 then "Ground" elseif height > 5 then "Rock" else "Grass"
end

Land.SPOTS = {} :: { any }

Land.SETS = {
	dream = { at = Land.JOSEPH, draw = function(kit: any) -- the dream (MAT 1:20): a soft light in the dark room, no figure
		kit.ball({ 2.2, 2.2, 2.2 }, { 0, 2.4, 3 }, "glory")
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Mary", Land.MARY[1], Land.MARY[2], 0.2, true)
	Houses.house(kit, 5, 4.4, 2.8, "bark", 201)
	start("Joseph", Land.JOSEPH[1], Land.JOSEPH[2], 0.2)
	Houses.house(kit, 6, 4.4, 2.8, "timber", 202)
	start("Bench", Land.JOSEPH[1] + 3.6, Land.JOSEPH[2] + 3.6, 0.1) -- the carpenter's bench, with a beam on it
	kit.add("Block", { 2.4, 0.8, 0.8 }, { 0, 0.4, 0 }, "timberDark", { collide = true })
	kit.add("Block", { 2.8, 0.2, 0.24 }, { 0, 0.9, 0 }, "timber")
	start("Spring", Land.SPRING[1], Land.SPRING[2], 0.3)
	kit.add("Cylinder", { 0.3, 3, 3 }, { 0, 0.1, 0 }, "water", { axis = { 0, 1, 0 } })
	for k = 0, 9 do -- houses of the village
		local x, z = -30 + (k % 5) * 11, -18 - (k // 5) * 10
		start("Homes" .. k % 3, x, z, 0.2, k % 2 == 0)
		Houses.house(kit, 4.6, 4, 2.6, if k % 2 == 0 then "plaster" else "bark", 210 + k)
	end
	for i = 0, 17 do -- olives on the terraces
		start("Olives" .. i % 3, -40 + (i % 6) * 14, 26 + (i // 6) * 9, 0.2)
		Camp.tamarisk(kit, 0.7, i + 120)
	end
	for i = 0, 5 do
		start("Palms" .. i % 3, -22 + i * 2.6, 22 + (i % 2) * 2, 0.2)
		EdenPlants.draw.palm(kit, 0.8, i + 60)
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -200, 140, 24, 6, { "grass", "rock" })

	start("Return", 12, -4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -60, 0, 1, 120 }, { 60, 0, 1, 120 }, { 0, 56, 120, 1 }, { 0, -56, 120, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
