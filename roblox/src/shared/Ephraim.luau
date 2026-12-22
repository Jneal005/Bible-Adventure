--!strict
-- Mount Ephraim "between Ramah and Beth-el", where Deborah "dwelt under the palm
-- tree" and "the children of Israel came up to her for judgment" (JDG 4:5): a
-- terraced hillside, a small village, and one tall palm. The back path north is
-- the runner's way to Kedesh (JDG 4:6), "through byways" as JDG 5:6 says people
-- went then. The plan is Creative reconstruction. Pure, in metres; +X is east,
-- +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Ephraim"
Land.ORIGIN = { 2100, 8500 }
Land.GROUND = 92
Land.BLOCKS = 16
Land.PALM = { 0, -4 }
Land.SEAT = { 1.6, -2.4 } -- where Deborah sits, in its shade
Land.SPRING = { 18, 14 }
Land.LOST = { -26, 10 } -- a traveller who has lost the path
-- The byway north: along the slope, through the olives, and over the ridge.
Land.BYWAY = { { 6, -14 }, { 14, -30 }, { 4, -44 }, { -10, -56 }, { -4, -70 } }

Land.PLACES = {
	ephpalm = { at = { 6, 8 }, face = { 0, -4 } },
	ephspring = { at = { 14, 18 }, face = { 18, 14 } },
	ephnorth = { at = { 4, -10 }, face = { 14, -30 } },
	ephhome = { at = { -12, 16 }, face = { 0, -4 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local slope = 0.11 * (-z + 40) -- rising toward the north ridge
	local steps = math.floor(math.max(0, slope) / 1.2) * 1.2 -- terraces
	local level = 1.5 + 0.6 * slope + 0.4 * steps
	local hollow = 2.4 * math.exp(-((x - Land.PALM[1]) ^ 2 + (z - Land.PALM[2]) ^ 2) / 300) -- the palm stands in a level place
	local rough = 0.5 * math.sin(x * 0.13) * math.cos(z * 0.09)
	return math.clamp(level - hollow + rough, 0.5, 17)
end
function Land.kind(x: number, z: number, height: number): string
	local onPath = false
	for k = 1, #Land.BYWAY - 1 do
		local a, b = Land.BYWAY[k], Land.BYWAY[k + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		onPath = onPath or (x - a[1] - t * dx) ^ 2 + (z - a[2] - t * dz) ^ 2 < 2.2
	end
	if onPath then
		return "Ground"
	elseif (x - Land.PALM[1]) ^ 2 + (z - Land.PALM[2]) ^ 2 < 140 then
		return "Ground"
	end
	return if height > 12 then "Slate" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "ephfill", group = "palm", at = { Land.SPRING[1], Land.SPRING[2] - 1.4 }, object = "The spring", action = "Fill a jar", hold = 0.8, reach = 3, sound = "rustle", gives = "water" },
	{ id = "ephgive", group = "palm", takes = "water", at = { -3.4, 3 }, object = "An old woman who has walked since dawn to be heard", action = "Give her water", hold = 0.8, reach = 3, sound = "tap", says = line("She drinks it all, and gives you the jar back, and goes on waiting.") },
	{ id = "ephlost", group = "palm", at = Land.LOST, object = "A traveller, looking the wrong way", action = "Show him the path that keeps off the high road", hold = 1, reach = 3.2, sound = "rustle", says = line("\"Not the main road?\" No. Nobody uses the main road now. You point him along the terraces instead.") },
	{ id = "ephdrum", group = "song", at = { 10, 8 }, object = "A hand drum", action = "Strike it", strokes = 12, beat = 0.9, reach = 30, sound = "timbrel" },
	{ id = "ephpack", group = "message", at = { -10.6, 14.6 }, object = "Bread and a water skin, for the way", action = "Take them", hold = 0.6, reach = 3, sound = "rustle" },
} :: { any }

Land.SETS = {}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Palm", Land.PALM[1], Land.PALM[2]) -- "the palm tree of Deborah" (JDG 4:5)
	EdenPlants.draw.palm(kit, 1.5, 4)
	start("Seat", Land.SEAT[1], Land.SEAT[2])
	kit.ball({ 1.4, 0.5, 0.9 }, { 0, 0.2, 0 }, "stone")
	start("Spring", Land.SPRING[1], Land.SPRING[2])
	Camp.well(kit)
	for i, at in { { -14, 18 }, { -20, 12 }, { -8, 24 }, { 22, 26 }, { 28, 20 }, { -26, 24 } } do
		start("House" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4 + (i % 3) * 0.6, 3.6, 2.6, if i % 2 == 0 then "doorBlue" else "bark", i * 5)
	end
	for row = 0, 7 do -- terrace walls, up the slope to the north
		local z = -8 - row * 8
		for k = 0, 21 do
			local x = -60 + k * 5.6
			if math.abs(x - 8) > 6 then -- a gap where the path climbs
				start("Terrace" .. row % 3, x, z, 0.4)
				kit.ball({ 5.6, 0.9, 1 }, { 0, 0.25, 0 }, if (k + row) % 3 == 0 then "stoneDark" else "stone")
			end
		end
	end
	for i = 0, 47 do -- olives and vines on the terraces
		local x, z = -60 + (i * 43) % 118, -14 - (i * 29) % 58
		start("Olives" .. i % 4, x, z, 0.1)
		EdenPlants.draw[({ "olive", "olive", "fig", "almond" })[i % 4 + 1]](kit, 0.9 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 90 do
		local x, z = -70 + i * 53 % 140, 4 + i * 17 % 50
		if (x - Land.PALM[1]) ^ 2 + (z - Land.PALM[2]) ^ 2 > 150 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 4 == 0 then "straw" else "grass", true)
			end
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(0, 0, -200, 160, 40, 5, { "grass", "rock" })
	kit.mountain(-210, 0, 0, 120, 26, 9, { "grass", "rock" })
	kit.mountain(210, 0, 20, 120, 18, 2, { "rock", "grass" })

	start("Return", 12, 10)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 170 }, { 84, 0, 1, 170 }, { 0, 66, 170, 1 }, { 0, -76, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
