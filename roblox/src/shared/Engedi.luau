--!strict
-- The wilderness of Judah in David's fugitive years, drawn close together: the
-- cave of Adullam in the west (1SA 22:1), the strongholds and the green gorge of
-- En-gedi with its spring, its caves and "the rocks of the wild goats" (24:2), and
-- to the south "the hill of Hachilah", where Saul lay in the trench (26:3, 5). The
-- distances are shortened: Creative reconstruction. Pure, in metres; +X is east,
-- +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Engedi"
Land.ORIGIN = { 1300, 10100 }
Land.GROUND = 100
Land.BLOCKS = 16
Land.ADULLAM = { -60, -20 } -- the mouth of the cave
Land.SPRING = { 6, -30 } -- the spring of En-gedi, in the gorge
Land.CAVE = { 24, -40 } -- the cave Saul goes into (24:3)
Land.INSIDE = { 26, -44 } -- the dark sides of the cave
Land.RIDGE = { -20, 26 } -- where the band looks down on Saul's camp
Land.CAMP = { 20, 48 } -- Saul's camp, in the trench
Land.SAUL = { 22, 50 }
Land.FAR = { 60, 30 } -- "the top of an hill afar off" (26:13)

Land.PLACES = {
	engadullam = { at = { -50, -14 }, face = Land.ADULLAM },
	engway = { at = { -76, 10 }, face = Land.ADULLAM },
	engband = { at = { -46, -22 }, face = { -40, -10 } },
	enggorge = { at = { 0, -20 }, face = Land.SPRING },
	engcave = { at = { 30, -46 }, face = { 24, -40 } },
	engridge = { at = { -26, 30 }, face = Land.CAMP },
	engcamp = { at = { 4, 40 }, face = Land.CAMP },
	engfar = { at = Land.FAR, face = Land.CAMP },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function bump(x: number, z: number, at: { number }, r: number, h: number): number
	return h * (1 - smooth(math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / r))
end
function Land.height(x: number, z: number): number
	local cliffs = 13 * smooth((-z - 34) / 14) -- the cliffs above the gorge
	local adullam = bump(x, z, { -68, -28 }, 18, 9)
	local ridge = bump(x, z, Land.RIDGE, 20, 6)
	local hachilah = bump(x, z, { 34, 60 }, 22, 6)
	local far = bump(x, z, Land.FAR, 14, 7)
	local gorge = -1.4 * (1 - smooth(math.abs(x - Land.SPRING[1]) / 8)) * smooth((-z - 6) / 10)
	local rough = 0.6 * math.sin(x * 0.13) * math.cos(z * 0.11)
	return math.clamp(1.6 + cliffs + adullam + ridge + hachilah + far + gorge + rough, 0.6, 17)
end
function Land.kind(x: number, z: number, height: number): string
	if (x - Land.SPRING[1]) ^ 2 + (z - Land.SPRING[2]) ^ 2 < 120 then
		return "LeafyGrass" -- green round the spring
	end
	return if height > 9 then "Rock" elseif height > 5 then "Sandstone" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "engwatch", group = "band", at = { -40, -10 }, object = "The lookout rock", action = "Keep watch", hold = 2, reach = 3, sound = "breath", says = line("Nothing on the hills but heat. You keep watching anyway.") },
	{ id = "engfill", group = "band", at = { -48, -4 }, object = "A pool in the rocks", action = "Fill a water skin", hold = 0.8, reach = 3, sound = "rustle", gives = "skin" },
	{ id = "engshare", group = "band", takes = "skin", at = { -54, -16 }, object = "The men at the cave mouth", action = "Share the water and bread", hold = 1, reach = 3.4, sound = "rustle", says = line("Men in debt, men in trouble, men who had nowhere else. Now they share one loaf.") },
	{ id = "engstill", group = "still", at = Land.INSIDE, object = "The dark side of the cave", action = "Keep still", hold = 4, reach = 4, sound = "breath", says = line("You want to move. David's hand is up. Nobody moves.") },
	{ id = "engspy", group = "scout", at = { Land.RIDGE[1] + 2, Land.RIDGE[2] + 4 }, object = "The edge of the ridge", action = "Look down at the camp", hold = 1.4, reach = 3, sound = "breath", says = line("Down below: the camp, the fires low, the king asleep at the centre, a spear upright beside him.") },
	{ id = "engspear", group = "take", at = { Land.SAUL[1] + 1.2, Land.SAUL[2] - 0.6 }, object = "The spear stuck in the ground", action = "Take it", hold = 1.2, reach = 2.4, sound = "rustle" },
	{ id = "engcruse", group = "take", at = { Land.SAUL[1] - 0.6, Land.SAUL[2] - 1.2 }, object = "The cruse of water by his head", action = "Take it", hold = 1, reach = 2.4, sound = "rustle" },
} :: { any }

Land.SETS = {
	-- The spear and cruse, while they are still by Saul (26:7, 11).
	spear = { at = Land.SAUL, draw = function(kit: any)
		kit.rod({ 1.2, 0, -0.6 }, { 1.3, 2.4, -0.6 }, 0.04, "timberDark")
		kit.ball({ 0.08, 0.3, 0.08 }, { 1.3, 2.5, -0.6 }, "silver")
		kit.ball({ 0.24, 0.3, 0.24 }, { -0.6, 0.15, -1.2 }, "brickFired")
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Adullam", Land.ADULLAM[1], Land.ADULLAM[2], 0.4) -- the cave mouth
	kit.ball({ 5, 4, 2 }, { -1.4, 1.6, 0 }, "abyss")
	start("Cave", Land.CAVE[1], Land.CAVE[2], 0.4) -- the cave in the cliff, with a roof over its dark sides
	kit.ball({ 4.4, 3.6, 1.6 }, { 0, 1.4, -1.2 }, "abyss")
	kit.add("Block", { 12, 0.8, 10 }, { 2, 4.2, -4 }, "rockDark", { collide = true })
	for _, s in { -1, 1 } do
		kit.add("Block", { 1.4, 4, 10 }, { 2 + s * 5.4, 2, -4 }, "rockDark", { collide = true })
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2], 0.4)
	kit.add("Cylinder", { 0.16, 3, 3 }, { 0, 0.08, 0 }, "water", { axis = { 0, 1, 0 } })
	for k = 0, 9 do -- the stream down the gorge
		start("Stream", Land.SPRING[1] + 0.6 * math.sin(k), Land.SPRING[2] + 2 + k * 2.6, 0.5)
		kit.add("Block", { 1.4, 0.1, 2.8 }, { 0, 0.05, 0 }, "water")
	end
	for i = 0, 17 do -- palms and reeds by the spring
		local a = i * 2.39
		local x, z = Land.SPRING[1] + math.cos(a) * (4 + i % 5), Land.SPRING[2] + 6 + math.sin(a) * (6 + i % 7)
		start("Green" .. i % 3, x, z, 0.1)
		if i % 3 == 0 then
			EdenPlants.draw.palm(kit, 1, i)
		else
			kit.rod({ 0, 0, 0 }, { 0.1, 1.2, 0 }, 0.03, "reed", true)
			kit.rod({ 0.2, 0, 0.1 }, { 0.3, 1, 0.1 }, 0.03, "reed", true)
		end
	end
	start("Trench", Land.CAMP[1], Land.CAMP[2] - 6, 0.3) -- "the trench" (26:5)
	kit.add("Block", { 26, 0.6, 1.2 }, { 0, 0.3, 0 }, "clod")
	for i = 0, 5 do -- a few acacias in the dry land
		local x, z = -30 + i * 19, 4 + (i % 2) * 12
		start("Acacia" .. i % 2, x, z, 0.2)
		Camp.tamarisk(kit, 0.7, i + 40)
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -230, 160, 30, 6, { "rockRed", "rock" })
	kit.mountain(-230, 0, 0, 140, 22, 11, { "rock", "rockRed" })
	kit.mountain(240, 0, 20, 140, 16, 3, { "rockRed", "rock" }) -- toward the Dead Sea

	start("Return", -46, -10)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 170 }, { 82, 0, 1, 170 }, { 0, 76, 176, 1 }, { 0, -76, 176, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
