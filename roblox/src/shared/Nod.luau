--!strict
-- The way east from the family's home, to the edge of "the land of Nod, on the
-- east of Eden" (GEN 4:16). The text tells nothing of how it looked, so it is
-- only a long empty plain, and unknown hills. Metres; +X is east.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Nod"
Land.ORIGIN = { 1900, 600 }
Land.GROUND = 92
Land.EDGE = { 70, 0 }
Land.PLACES = { nodway = { at = { -72, 0 }, face = { 0, 0 } } }
Land.SPOTS = {}
Land.SETS = {}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

function Land.height(x: number, z: number): number
	local land = 2 + 0.5 * math.sin(x * 0.07) * math.cos(z * 0.09) + 0.15 * math.sin(x * 0.31 + z * 0.23)
	land += smooth((math.abs(z) - 26) / 40) * (5 + 2 * math.sin(x * 0.09))
	land += smooth((x - 74) / 16) * 8 * smooth((math.abs(z) - 5) / 10) -- hills, with a way between
	return math.min(land, 12)
end

function Land.kind(x: number, z: number, _: number): string
	return if x > 72 + 3 * math.sin(z * 0.3) then "Sand" else "Mud"
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	for i = 1, 110 do
		local x, z = -84 + 168 * ((i * 0.618) % 1), -34 + 68 * ((i * 0.382 + 0.2) % 1)
		if math.abs(z) > 1.5 then
			if i % 5 == 0 then
				start("Stones" .. i % 4, x, z, 0.1)
				local w = 0.7 + 1.1 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.6, w * 0.8 }, { 0, 0.1, 0 }, if i % 2 == 0 then "rock" else "rockDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 5 do
					local b = k * 1.3 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.26 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.018, if i % 3 == 0 then "thornLight" else "withered", true)
				end
			end
		end
	end
	for i, at in { { -40, 18 }, { 8, -20 }, { 46, 16 } } do -- a few bare thorn trees
		start("BareTrees", at[1], at[2], 0.1)
		kit.rod({ 0, 0, 0 }, { 0.3, 1.7, 0.1 }, 0.1, "barkDark")
		for k = 0, 5 do
			local a = k * 1.05 + i
			kit.rod({ 0.3, 1.6, 0.1 }, { 0.3 + math.cos(a) * 1.3, 2.4 + 0.3 * kit.uneven(k + i), 0.1 + math.sin(a) * 1.3 }, 0.04, "barkDark")
		end
	end
	start("Return", -74, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -78, 0, 1, 90 }, { 82, 0, 1, 90 }, { 0, 36, 170, 1 }, { 0, -36, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
