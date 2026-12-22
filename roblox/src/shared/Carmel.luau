--!strict
-- "Mount Carmel" (1KI 18:19): a long ridge with the sea to the west and the Jezreel
-- valley and the brook Kishon far below to the east (18:40). On the top, the
-- altar of Baal and "the altar of the LORD that was broken down" (18:30); a spring
-- below the top for the water (18:33); and a lookout on the seaward end, where the
-- servant looked "toward the sea" seven times (18:43). The spring is a guess: the
-- text does not say where the water came from. Creative reconstruction. Pure, in
-- metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Carmel"
Land.ORIGIN = { 600, 10900 }
Land.GROUND = 112
Land.BLOCKS = 20
Land.TOP = { 0, 0 } -- the meeting place on the ridge
Land.BAAL = { -8, -6 } -- the altar of Baal
Land.ALTAR = { 8, -4 } -- the altar of the LORD, repaired with twelve stones
Land.RUBBLE = { 12, 4 } -- the stones of the broken altar
Land.SPRING = { 26, 20 }
Land.LOOK = { -50, 0 } -- the seaward end of the ridge
Land.FOOT = { 70, 30 } -- the way down toward Jezreel (18:46)

Land.PLACES = {
	cartop = { at = { 0, 12 }, face = Land.TOP },
	caraltar = { at = { 8, 4 }, face = Land.ALTAR },
	carspring = { at = { 22, 16 }, face = Land.SPRING },
	carlook = { at = { -44, 2 }, face = { -100, 0 } },
	carkishon = { at = { 40, 10 }, face = { 90, 40 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local ridge = 16 * (1 - smooth(math.abs(z) / 34)) * (1 - smooth((x - 30) / 50)) -- falls away to the east
	local west = -6 * smooth((-x - 56) / 20) -- down to the shore
	local top = -0.8 * (1 - smooth(math.sqrt(x * x + z * z) / 20)) -- a level place on top
	local rough = 0.5 * math.sin(x * 0.12) * math.cos(z * 0.1)
	return math.clamp(2 + ridge + west + top + rough, 0.6, 21)
end
function Land.kind(x: number, z: number, height: number): string
	if x < -70 then
		return "Sand"
	end
	return if height > 15 then "Limestone" elseif height > 8 then "Grass" else "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local A, R = Land.ALTAR, Land.RUBBLE
local function stone(i: number): any
	local a = i * 0.52
	return { id = "carstone" .. i, group = "stones", at = { R[1] + math.cos(a) * 4, R[2] + math.sin(a) * 3.4 }, object = "A stone of the old altar", action = "Carry it to the altar", hold = 0.5, reach = 2.4, sound = "tap" }
end
local function barrel(i: number): any
	local first = { id = "carfill" .. i, group = "barrels", at = { Land.SPRING[1] + 1.4, Land.SPRING[2] }, object = "The spring", action = "Fill a barrel", hold = 0.8, reach = 3, sound = "rustle", gives = "water" }
	if i > 1 then
		first.after = "carpour" .. (i - 1)
	end
	return first
end
local function pour(i: number): any
	return { id = "carpour" .. i, group = "barrels", after = "carfill" .. i, takes = "water", at = { A[1] + 1.6, A[2] + 1.6 }, object = "The altar", action = "Pour it on the wood", hold = 1, reach = 3, sound = "rustle", says = if i == 3 then line("Water running off the wood, filling the trench all the way round.") else nil }
end
Land.SPOTS = {
	stone(1), stone(2), stone(3), stone(4), stone(5), stone(6),
	stone(7), stone(8), stone(9), stone(10), stone(11), stone(12),
	{ id = "cartrench", group = "trench", at = { A[1] - 2, A[2] + 2.4 }, object = "Round the altar", action = "Dig the trench", strokes = 6, reach = 3, sound = "dig" },
	barrel(1), pour(1), barrel(2), pour(2), barrel(3), pour(3),
	{ id = "carsay", group = "say", at = { A[1], A[2] + 6 }, object = "All the people, falling on their faces", action = "Say it with them", hold = 1, reach = 60, sound = "shout" },
	{ id = "carsky", group = "sky", at = { Land.LOOK[1] - 2, Land.LOOK[2] }, object = "The sea", action = "Watch the western sky", strokes = 7, beat = 1.6, reach = 4, sound = "breath", says = line("Clear. Clear. Clear. Then, far out, a little cloud no bigger than a hand.") },
} :: { any }

Land.SETS = {
	-- the bullock laid out on the wood (18:23, 33): meat on the wood, no animal shown killed
	baalwood = { at = Land.BAAL, draw = function(kit: any)
		for k = 0, 4 do
			kit.add("Block", { 2.2, 0.16, 0.16 }, { 0, 1.5 + (k % 2) * 0.16, -0.8 + k * 0.4 }, "barkDark")
		end
		kit.ball({ 1, 0.4, 0.6 }, { 0, 1.9, 0 }, "redPale")
	end },
	altar = { at = A, draw = function(kit: any) -- the twelve stones (18:31), the trench (18:32), the wood and the meat
		for k = 0, 11 do
			local a = k / 12 * math.pi * 2
			kit.ball({ 0.9, 0.7, 0.8 }, { math.cos(a) * 1, 0.35 + (k % 2) * 0.5, math.sin(a) * 0.8 }, if k % 2 == 0 then "stone" else "stoneDark")
		end
		for k = 0, 4 do
			kit.add("Block", { 2, 0.16, 0.16 }, { 0, 1.2 + (k % 2) * 0.16, -0.8 + k * 0.4 }, "barkDark")
		end
		kit.ball({ 1, 0.4, 0.6 }, { 0, 1.6, 0 }, "redPale")
		kit.add("Cylinder", { 0.12, 5, 5 }, { 0, 0.02, 0 }, "clod", { axis = { 0, 1, 0 } })
	end },
	wet = { at = A, draw = function(kit: any) -- "the water ran round about the altar" (18:35)
		kit.add("Cylinder", { 0.1, 5.2, 5.2 }, { 0, 0.06, 0 }, "water", { axis = { 0, 1, 0 } })
	end },
	fire = { at = A, draw = function(kit: any) -- "the fire of the LORD fell" (18:38): flame only
		for k = 0, 8 do
			local a = k * 0.7
			kit.ball({ 1.4 - k * 0.1, 2.4, 1.4 - k * 0.1 }, { math.cos(a) * 0.5, 1.6 + k * 0.5, math.sin(a) * 0.4 }, if k % 2 == 0 then "flame" else "flameLight")
		end
	end },
	burnt = { at = A, draw = function(kit: any) -- "licked up the water that was in the trench" (18:38): scorched ground
		kit.add("Cylinder", { 0.06, 5.4, 5.4 }, { 0, 0.04, 0 }, "pitch", { axis = { 0, 1, 0 } })
		kit.ball({ 1.4, 0.4, 1.2 }, { 0, 0.2, 0 }, "smoke")
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Baal", Land.BAAL[1], Land.BAAL[2], 0.2)
	Camp.altar(kit, 4, 2)
	for k = 0, 11 do -- the stones of the broken altar
		local a = k * 0.52
		start("Rubble", R[1] + math.cos(a) * 2.6, R[2] + math.sin(a) * 2, 0.2)
		kit.ball({ 0.8, 0.5, 0.7 }, { 0, 0.2, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2], 0.3)
	kit.add("Cylinder", { 0.14, 2.6, 2.6 }, { 0, 0.07, 0 }, "water", { axis = { 0, 1, 0 } })
	start("Sea", -100, 0, 0) -- the Great Sea, to the west
	kit.add("Block", { 60, 0.4, 200 }, { 0, 0, 0 }, "water")
	for k = 0, 9 do -- the brook Kishon far below, to the east
		start("Kishon", 74 + k * 1.2, -40 + k * 10, 0.4)
		kit.add("Block", { 1.6, 0.1, 10.4 }, { 0, 0.05, 0 }, "water")
	end
	for i = 0, 29 do -- oaks and scrub on the ridge ("Carmel" is a garden land)
		local x, z = -60 + (i * 37) % 130, (if i % 2 == 0 then 1 else -1) * (18 + (i * 11) % 40)
		start("Trees" .. i % 3, x, z, 0.2)
		if i % 3 == 0 then
			Camp.greatTree(kit, 0.8, i)
		else
			Camp.tamarisk(kit, 0.8, i + 100)
		end
	end
	for i = 1, 60 do
		local x, z = -70 + i * 41 % 150, -60 + i * 29 % 120
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 2 == 0 then "straw" else "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(240, 0, 0, 150, 18, 7, { "grass", "rock" })
	kit.mountain(0, 0, 240, 160, 14, 3, { "grass", "rock" })

	start("Return", 4, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -76, 0, 1, 150 }, { 86, 0, 1, 150 }, { 0, 70, 162, 1 }, { 0, -70, 162, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
