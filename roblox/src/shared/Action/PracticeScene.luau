--!strict
-- What stands in the practice ground (Gameplay addition), as shapes in metres
-- from its own middle. Plain country: stone, tall grass, a pool and a spring.
-- Pure. The server turns it into Parts.

local EdenPlants = require("../EdenPlants")
local Ground = require("./PracticeGround")
local Shapes = require("../Shapes")

local Scene = {}

local HIGH = 14 -- the unseen wall

-- "ox, oz": where the ground's own middle stands in the world.
function Scene.build(ox: number, oz: number): { any }
	local kit = Shapes()
	local function start(group: string, x: number, z: number)
		kit.start(group, ox + x, oz + z, false, Ground.height(x, z))
	end
	local function block(size: { number }, at: { number }, color: string, name: string?)
		kit.add("Block", size, at, color, { collide = true, name = name })
	end

	local half = Ground.HALF
	for i, wall in { { 0, half, half * 2, 1 }, { 0, -half, half * 2, 1 }, { half, 0, 1, half * 2 }, { -half, 0, 1, half * 2 } } do
		start("Edge", wall[1], wall[2])
		kit.add("Block", { wall[3], HIGH, wall[4] }, { 0, HIGH / 2, 0 }, "stone", { collide = true, hidden = true, name = "Edge" .. i })
	end
	for i = 1, 44 do -- stones and trees along it, so it looks like an edge
		local a = i / 44 * math.pi * 2
		local far = (half + 1.5) / math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		local x, z = math.cos(a) * far, math.sin(a) * far
		if i % 4 == 0 then
			start("EdgeTrees", x, z)
			EdenPlants.draw.olive(kit, 1.2 + 0.2 * kit.uneven(i), i)
		else
			start(EdenPlants.SOFT, x, z)
			local w = 1.6 + 0.7 * kit.uneven(i)
			kit.ball({ w, w * 0.8, w }, { 0, 0.2, 0 }, if i % 2 == 0 then "stone" else "stoneDark")
		end
	end

	-- The spring, and shade beside it.
	start("Spring", Ground.SPAWN[1] + 3.4, Ground.SPAWN[2] + 1.6)
	for k = 0, 8 do
		local a = k / 9 * math.pi * 2
		kit.ball({ 0.6, 0.45, 0.6 }, { math.cos(a), 0.1, math.sin(a) }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	kit.add("Cylinder", { 1.7, 0.1, 1.7 }, { 0, 0.16, 0 }, "water")
	kit.add("Cylinder", { 1.7, 1.2, 1.7 }, { 0, 0.6, 0 }, "stone", { collide = true, hidden = true, name = "SpringPrompt" })
	start("Shade", Ground.SPAWN[1] - 4.5, Ground.SPAWN[2] + 3)
	EdenPlants.draw.olive(kit, 1.5, 3)

	-- Tall grass, thick enough to hide in.
	for i, patch in Ground.COVER do
		for k = 1, 20 do
			local a, out = k * 2.4, patch[3] * math.sqrt(k / 20) * 0.94
			local x, z = patch[1] + math.cos(a) * out, patch[2] + math.sin(a) * out
			start(EdenPlants.SOFT, x, z)
			kit.move, kit.pivot = "grass", { ox + x, Ground.height(x, z), oz + z }
			for j = 1, 4 do
				local b = j * 1.6 + k + i
				local lean, tall = 0.16, 1.15 + 0.2 * kit.uneven(k * 7 + j + i * 31)
				local long = math.sqrt(lean * lean + tall * tall)
				kit.add("Ball", { 0.12, tall, 0.12 }, { math.cos(b) * 0.22, tall * 0.46, math.sin(b) * 0.22 }, if j % 2 == 0 then "grass" else "grassLight", { axis = { math.cos(b) * lean / long, tall / long, math.sin(b) * lean / long } })
			end
			kit.move, kit.pivot = nil, nil
		end
	end

	-- Two ledges, and the rock face with its resting places.
	for i, ledge in Ground.LEDGES do
		start("Ledges", ledge.at[1], ledge.at[2])
		block({ 2.6, ledge.high, 2.6 }, { 0, ledge.high / 2, 0 }, "stone", "Ledge" .. i)
	end
	local wall = Ground.WALL
	start("RockFace", (wall.x1 + wall.x2) / 2, wall.z - wall.depth / 2)
	local wide = wall.x2 - wall.x1
	block({ wide, wall.high, wall.depth }, { 0, wall.high / 2, 0 }, "stoneDark", "RockFace")
	for i, rest in wall.rests do
		block({ wide * 0.8, 0.18, 0.5 }, { 0, rest - 0.1, wall.depth / 2 }, "stone", "Rest" .. i)
	end
	for k = 1, 22 do -- holds for the hands
		kit.ball({ 0.3, 0.18, 0.2 }, { kit.uneven(k) * wide * 0.44, 0.3 + k / 22 * (wall.high - 0.5), wall.depth / 2 + 0.03 }, "stone")
	end

	-- Dangers: each looks like what it is, and has its way through.
	for _, zone in Ground.ZONES do
		local x1, z1, x2, z2 = zone.box[1], zone.box[2], zone.box[3], zone.box[4]
		local midX, midZ, w, d = (x1 + x2) / 2, (z1 + z2) / 2, x2 - x1, z2 - z1
		if zone.kind == "thorns" then
			for k = 1, 26 do
				local x, z = midX + kit.uneven(k) * w * 0.48, midZ + kit.uneven(k + 60) * d * 0.48
				start(EdenPlants.SOFT, x, z)
				local a, tall = k * 2.4, 0.5 + 0.2 * kit.uneven(k + 9)
				kit.rod({ 0, 0, 0 }, { math.cos(a) * 0.4, tall, math.sin(a) * 0.4 }, 0.025, "thorn", true)
				kit.rod({ 0, 0, 0 }, { -math.cos(a) * 0.35, tall * 0.8, math.sin(a) * 0.3 }, 0.02, "thornLight", true)
			end
		elseif zone.kind == "mud" then
			start(EdenPlants.SOFT, midX, midZ)
			kit.add("Block", { w, 0.04, d }, { 0, 0.03, 0 }, "soilWet")
		elseif zone.kind == "rocks" then
			start("Overhang", midX, z1 - 1.6)
			block({ w, 3.4, 2 }, { 0, 1.7, 0 }, "stoneDark", "Overhang")
			for place = 1, Ground.ROCK_PLACES do
				local x = x1 + (place - 0.5) * w / Ground.ROCK_PLACES
				start(EdenPlants.SOFT, x, midZ)
				for k = 1, 7 do
					local s = 0.16 + 0.07 * kit.uneven(k + place * 9)
					kit.ball({ s, s * 0.7, s }, { kit.uneven(k * 3 + place) * 1.6, 0.04, kit.uneven(k * 5 + place) * 1.6 }, "stone")
				end
			end
		elseif zone.kind == "heat" then
			start(EdenPlants.SOFT, midX, midZ)
			kit.add("Block", { w, 0.04, d }, { 0, 0.03, 0 }, "clod")
		end
	end
	return kit.specs
end

return Scene
