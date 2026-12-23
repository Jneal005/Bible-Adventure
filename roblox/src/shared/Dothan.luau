--!strict
-- The plain of Dothan, for GEN 37:17-36: the pasture where Joseph found his
-- brethren, the pit, and the road the caravan takes. What it looked like is
-- Creative reconstruction; ringed, bottle-shaped cisterns cut to hold rain are
-- Historical context. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Dothan"
Land.ORIGIN = { 2100, 3700 }
Land.GROUND = 92
Land.BLOCKS = 14
Land.CAMP = { -6, -8 } -- where the brethren sit
Land.PIT = { 9, -15 }
Land.WITHIN = { -58, -58 } -- the inside of the pit, out of sight behind a hill
Land.RIM = 6 -- how deep it is, in metres
local FLOOR = 3

Land.PLACES = {
	dothanroad = { at = { 4, 60 }, face = { -4, 0 } },
	dothancamp = { at = { 0, 3 }, face = { -6, -8 } },
	pitfloor = { at = { Land.WITHIN[1], Land.WITHIN[2] + 0.8 }, face = { Land.WITHIN[1], Land.WITHIN[2] - 2 }, own = true },
	caravan = { at = { 25, -3 }, face = { 26, 20 } },
	dothandusk = { at = { 18, 56 }, face = { 2, 20 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function road(z: number): number -- how far east the road is
	return 26 + 3 * math.sin(z * 0.05)
end
Land.road = road

function Land.height(x: number, z: number): number
	local land = 1.8 + 0.25 * math.sin(x * 0.09 + 1) * math.cos(z * 0.08) + 0.08 * math.sin(x * 0.31 + z * 0.23)
	land += 2.6 * smooth((z - 40) / 24) -- Joseph comes down from the south
	land += 8 * smooth((math.abs(x + 4) - 46) / 20) + 5 * smooth((-z - 62) / 16)
	land += (FLOOR - land) * smooth((11 - apart(x, z, Land.WITHIN)) / 4)
	return math.min(land, 15)
end
function Land.kind(x: number, z: number, _: number): string
	if math.abs(x - road(z)) < 2.4 + 0.4 * math.sin(z * 0.6) then
		return "Sand"
	end
	return if math.sin(x * 0.11 + 2) * math.sin(z * 0.09 + 1) + 0.3 * math.sin(x * 0.37 + z * 0.3) > -0.25 then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local W = Land.WITHIN
local SLIDES = {
	{ "The wall", "Your fingers find a crack, and then another. The edge crumbles, and you slide back down." },
	{ "The far side", "The stones lean inward the higher they go. There is nothing to hold on to, and you slide back down." },
	{ "A loose stone", "You stand on it and reach as high as you can. The sky is no nearer." },
}
-- Set high, because a sign off the screen cannot be used and the view here looks up.
Land.SPOTS = {
	{ id = "callout", group = "pit", at = { W[1] - 0.8, W[2] - 1.7, 4.2 }, object = "The circle of sky", action = "Call up to them", hold = 0.5, reach = 3.8, after = "climb3", says = { text = "Your voice goes round and round the stones. Above, somebody is talking, and somebody is eating.", label = ADDED } },
	{ id = "takerope", group = "rope", at = { W[1] + 0.3, W[2] - 1.4, 4.2 }, object = "A rope", action = "Take hold of it", hold = 0.8, reach = 3.8 },
} :: { any }
for n, it in SLIDES do
	local a = n * 2.1 + 2.24 -- the first straight ahead
	table.insert(Land.SPOTS, {
		id = "climb" .. n, group = "pit", at = { W[1] + math.cos(a) * 1.9, W[2] + math.sin(a) * 1.9, 4.2 }, object = it[1], action = "Climb", hold = 0.9, reach = 3.8, sound = "dig",
		after = if n > 1 then "climb" .. n - 1 else nil, says = { text = it[2], label = ADDED }, sends = { cue = "shake", fade = 0.5, size = 0.4 },
	})
end

local STRIPES = { "red", "yellow", "indigo", "cloth", "redPale", "turquoise" }
Land.SETS = {
	-- Seen from its floor: a wall that closes in toward a round mouth.
	pit = { at = W, draw = function(kit: any)
		kit.add("Cylinder", { 7.4, 0.3, 7.4 }, { 0, -0.1, 0 }, "soil", { collide = true })
		for i = 0, 17 do
			local a = i * math.pi * 2 / 18
			local x, z = math.cos(a), math.sin(a)
			kit.add("Cylinder", { 1.5, Land.RIM, 1.5 }, { x * 3.4, Land.RIM / 2, z * 3.4 }, "soil", { collide = true })
			for row = 0, 7 do
				local b = a + (row % 2) * 0.17
				local out = 2.95 - 0.8 * smooth((row - 2) / 4)
				local w = 1.2 + 0.16 * kit.uneven(i * 7 + row)
				kit.ball({ w, 0.92, w }, { math.cos(b) * out, 0.3 + row * 0.76, math.sin(b) * out }, if (i * 5 + row * 3) % 7 == 0 then "stoneDark" elseif (i * 3 + row) % 3 == 0 then "rock" else "rockDark")
			end
		end
		for k = 0, 5 do -- "there was no water in it"
			kit.ball({ 0.3 + 0.12 * kit.uneven(k), 0.16, 0.3 }, { math.cos(k * 2.4) * 1.5, 0.1, math.sin(k * 2.4) * 1.4 }, if k % 2 == 0 then "stoneDark" else "rock")
		end
		for k = 0, 4 do
			local a = k * 1.3
			kit.rod({ math.cos(a) * 0.3, 0.065, math.sin(a) * 0.3 }, { math.cos(a + 0.3) * 1.7, 0.065, math.sin(a + 0.3) * 1.7 }, 0.015, "leather", true)
		end
	end },
	rope = { at = W, draw = function(kit: any)
		kit.chain({ { 0.1, Land.RIM + 1, -2.2 }, { 0.3, Land.RIM - 0.4, -1.5 }, { 0.5, 2.6, -0.8 }, { 0.55, 0.9, -0.65 } }, 0.035, { "straw" })
		kit.ball({ 0.14, 0.2, 0.14 }, { 0.55, 0.8, -0.65 }, "straw")
	end },
	fire = { at = Land.CAMP, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
	coat = { at = { -2.5, -5 }, draw = function(kit: any) -- lying where it was dropped
		for k, color in STRIPES do
			kit.ball({ 0.22, 0.1, 0.9 - 0.08 * (k % 3) }, { k * 0.17 - 0.6, 0.06, 0.08 * (k % 2) }, color)
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end

	start("Hearth", Land.CAMP[1], Land.CAMP[2])
	Camp.hearth(kit, false)
	for k = 0, 3 do
		local a = k * 1.5 + 0.4
		kit.rod({ math.cos(a) * 2.4 - 0.7, 0.2, math.sin(a) * 2.4 }, { math.cos(a) * 2.4 + 0.7, 0.2, math.sin(a) * 2.4 }, 0.2, "bark")
	end
	Camp.sack(kit, -3.4, -1.6, "woolTan")
	Camp.jar(kit, -3.9, -0.8, 0.8)

	-- The pit from outside: a ring of stones round a dark mouth.
	start("Pit", Land.PIT[1], Land.PIT[2])
	for row = 0, 1 do
		for i = 0, 12 do
			local a = (i + row * 0.5) * math.pi * 2 / 13
			kit.ball({ 0.72, 0.42, 0.62 }, { math.cos(a) * 1.45, 0.14 + row * 0.28, math.sin(a) * 1.45 }, if (i + row) % 3 == 0 then "rock" else "stoneDark")
		end
	end
	kit.add("Cylinder", { 2.5, 0.03, 2.5 }, { 0, 0.3, 0 }, "lurk")
	kit.add("Cylinder", { 3.3, 1.2, 3.3 }, { 0, 0.3, 0 }, "stone", { hidden = true, collide = true })

	-- The town of Dothan on its hill, far to the north.
	kit.start("Town", ox - 6, oz - 130, false, 4)
	kit.ball({ 110, 22, 50 }, { 0, -2, 0 }, "grassLight")
	for i = 0, 8 do
		local w = 7 + 2 * kit.uneven(i)
		kit.add("Block", { w, 5 + 1.5 * math.abs(kit.uneven(i * 3)), 6 }, { -24 + i * 6.8, 9 + 1.6 * kit.uneven(i * 5), 8 - i % 3 * 4 }, if i % 3 == 0 then "plaster" else "brickDark")
		kit.add("Block", { w + 0.4, 0.5, 6.4 }, { -24 + i * 6.8, 9 + 1.6 * kit.uneven(i * 5) + (5 + 1.5 * math.abs(kit.uneven(i * 3))) / 2, 8 - i % 3 * 4 }, "roofTan")
	end
	kit.start("Hills", ox, oz, false, 0)
	for i, hill in { { -120, -20, 70, 26 }, { -126, 70, 80, 30 }, { 122, -50, 78, 30 }, { 126, 50, 70, 24 }, { 60, -140, 90, 24 }, { -84, -130, 80, 26 }, { 30, 140, 110, 24 }, { -70, 140, 90, 28 } } do
		kit.ball({ hill[3], hill[4], hill[3] * 0.8 }, { hill[1], 2, hill[2] }, if i % 2 == 0 then "grassLight" else "grass")
	end

	for i, at in { { -34, 12 }, { -28, -34 }, { 44, 22 }, { 42, -30 }, { -40, -12 }, { -22, 40 }, { 46, -4 }, { 12, 30 }, { -50, 34 }, { 14, -46 }, { -12, -44 }, { 54, 50 }, { -30, 66 } } do
		start("DothanTrees" .. i % 4, at[1], at[2], 0.15)
		EdenPlants.draw[({ "olive", "carob", "almond", "olive" })[i % 4 + 1]](kit, 1.1 + 0.12 * kit.uneven(i), i)
	end
	for i = 1, 230 do
		local a, out = i * 2.4, 7 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if math.abs(x - road(z)) > 3.6 and apart(x, z, Land.CAMP) > 5 and apart(x, z, Land.PIT) > 3.5 and apart(x, z, W) > 9 and (math.abs(x - 2) > 2.5 or z < 8) then
			if i % 7 == 0 then
				start("Rocks" .. i % 4, x, z, 0.15)
				local w = 0.8 + 0.9 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.62, w * 0.8 }, { 0, 0.12, 0 }, if i % 2 == 0 then "stone" else "stoneDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.21, 0.32 + 0.09 * kit.uneven(i + k), math.sin(b) * 0.21 }, 0.021, if i % 3 == 0 then "grassLight" else "grass", true)
				end
				if i % 6 == 0 then
					kit.ball({ 0.14, 0.12, 0.14 }, { 0.1, 0.32, 0.1 }, if i % 4 == 0 then "red" else "white")
				end
			end
		end
	end

	start("Return", 10, 63)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -73, 0, 1, 184 }, { 73, 0, 1, 184 }, { 0, 86, 170, 1 }, { 0, -82, 170, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 80, wall[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
