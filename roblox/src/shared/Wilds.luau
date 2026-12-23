--!strict
-- Places for the questions of JOB 38-39: a foundation in bare rock with a line
-- stretched over it, the sea between its cliffs, snow on the heights, a waste
-- where rain falls on nobody, and the wild creatures, each where it lives. One
-- land stands for the whole earth, so nothing here is a real place (Creative
-- reconstruction). The questions are never answered, and nobody is seen who
-- laid or stretched anything. Pure, in metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Wilds"
Land.ORIGIN = { 600, 8500 }
Land.GROUND = 100
Land.BLOCKS = 26 -- the snow heights rise to about 26 m
Land.WATER = true
Land.STONE = { -66, -44 }

-- Where each creature lives. The player goes and finds them (Ep15).
Land.HOMES = {
	lion = { 58, 22 },
	raven = { 34, -34 },
	goat = { 6, -42 },
	ass = { -62, 22 },
	ox = { -6, -14 },
	ostrich = { -38, 34 },
	horse = { 20, 12 },
	eagle = { 60, -14 },
}
Land.PLACES = {
	wilstone = { at = { -53, -34 }, face = { -66, -44 } },
	wilnight = { at = { -20, 0 }, face = { -20, -60 } },
	wilsea = { at = { 0, 45 }, face = { 0, 80 } },
	wilsnow = { at = { 18, -36 }, face = { 22, -70 } },
	wilwaste = { at = { -48, 8 }, face = { -66, 4 } },
	wilmiddle = { at = { 0, 12 }, face = { 0, -20 } },
	willion = { at = { 45, 18 }, face = { 58, 22 } },
	wilraven = { at = { 27, -24 }, face = { 34, -34 } },
	wilgoat = { at = { 4, -31 }, face = { 6, -42 } },
	wilass = { at = { -50, 17 }, face = { -62, 22 } },
	wilox = { at = { 2, -5 }, face = { -6, -14 } },
	wilostrich = { at = { -29, 27 }, face = { -38, 34 } },
	wilhorse = { at = { 13, 4 }, face = { 20, 12 } },
	wileagle = { at = { 47, -8 }, face = { 60, -14 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function off(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local land = 2.6 + 0.8 * math.sin(x * 0.07 + 1) * math.cos(z * 0.08) + 0.3 * math.sin(x * 0.2 + z * 0.17)
	land += 22 * smooth((-z - 40) / 34) * smooth((x + 44) / 20) -- the northern heights
	land += 9 * smooth((15 - off(x, z, { 66, -18 })) / 7) -- the eagle's crag
	land += 5 * smooth((12 - off(x, z, { 68, 24 })) / 6) -- and the lions'
	if z > 42 then
		land += 14 * smooth((math.abs(x) - 15) / 5) * smooth((z - 42) / 5) * smooth((68 - z) / 5) -- the doors of the sea
		land -= 12 * smooth((z - 49) / 14) -- and the sea
	end
	return math.max(land, -3.8) -- the ground is drawn no deeper than about 4.5 m
end
function Land.kind(x: number, z: number, height: number): string
	if height > 17 and z < 0 then
		return "Snow"
	elseif height > 6 then
		return "Slate"
	elseif z > 44 then
		return "Sand"
	elseif x < -26 then
		return if off(x, z, Land.STONE) < 20 then "Slate" else "Sand"
	end
	return "Grass"
end

Land.SPOTS = {} :: { any }
local LISTEN = {
	{ "wlstone", "wilstone", "A corner stone, longer than a house" },
	{ "wlstars", "wilnight", "The first light there is, and so much of it" },
	{ "wlsea", "wilsea", "The sea, stopped where it was told to stop" },
	{ "wlsnow", "wilsnow", "More snow than anyone will ever walk on" },
	{ "wlwaste", "wilwaste", "Rain, where there is no man" },
	{ "wlorion", "wilnight", "Seven small stars close together, and the great hunter beyond them" },
	{ "wlcloud", "wilmiddle", "The clouds, and what is inside them" },
}
for _, it in LISTEN do -- "the only button is Listen"
	table.insert(Land.SPOTS, { id = it[1], group = it[1] .. "ing", at = Land.PLACES[it[2]].at, object = it[3], action = "Listen", hold = 1.4, reach = 12 })
end

local function star(kit: any, x: number, y: number, z: number, s: number, color: string?)
	kit.ball({ s, s, s }, { x, y, z }, color or "snow", { name = "Glory" })
end
Land.SETS = {
	-- "When the morning stars sang together" (JOB 38:7).
	stars = { at = { -20, 0 }, draw = function(kit: any)
		for k = 1, 130 do
			local a = k * 2.39996
			local up = 0.12 + 0.85 * (k % 97) / 97
			local r = 150 * math.sqrt(1 - up * up)
			star(kit, math.cos(a) * r, 150 * up, math.sin(a) * r, 0.7 + 0.9 * (k * 7 % 10) / 10, ({ "snow", "flameLight", "bluePale" })[k % 3 + 1])
		end
		for k = 0, 6 do -- those that go before the morning, low in the north
			star(kit, -42 + k * 14, 34 + 12 * math.sin(k * 1.9), -132, 3.4, "flameLight")
			for j = 0, 3 do
				local a = j * math.pi / 2
				kit.ball({ if j % 2 == 0 then 9 else 0.7, if j % 2 == 0 then 0.7 else 9, 0.5 }, { -42 + k * 14 + math.cos(a), 34 + 12 * math.sin(k * 1.9) + math.sin(a), -132 }, "snow", { name = "Halo" })
			end
		end
	end },
	-- "The sweet influences of Pleiades, or ... the bands of Orion" (JOB 38:31),
	-- in the shapes anyone can still go out and see.
	orion = { at = { -20, 0 }, draw = function(kit: any)
		for k = 1, 110 do
			local a = k * 2.39996
			local up = 0.12 + 0.85 * (k % 89) / 89
			local r = 150 * math.sqrt(1 - up * up)
			star(kit, math.cos(a) * r, 150 * up, math.sin(a) * r, 0.4 + 0.5 * (k * 7 % 10) / 10, if k % 2 == 0 then "snow" else "bluePale")
		end
		for i, at in { { -13, 78, 3.4 }, { 12, 74, 2.8 }, { -4, 56, 2.4 }, { 0, 58, 2.4 }, { 4, 60, 2.4 }, { -10, 38, 2.6 }, { 14, 40, 3.6 }, { 0, 50, 1 }, { 1, 47, 1.2 }, { 0, 86, 1.2 } } do
			star(kit, at[1], at[2], -128, at[3], if i == 1 then "flame" elseif i == 7 then "bluePale" else "snow")
		end
		for _, at in { { 0, 0, 1.7 }, { 4, 1, 1.4 }, { 3, 4, 1.3 }, { 7, 4, 1.5 }, { 7.6, 7, 1.1 }, { 11, 3, 1.3 }, { 12, 5.4, 1 } } do
			star(kit, -62 + at[1], 78 + at[2], -112, at[3], "bluePale")
		end
	end },
	-- "I made the cloud the garment thereof" (JOB 38:9).
	garment = { at = { 0, 74 }, draw = function(kit: any)
		for k = 0, 17 do
			kit.ball({ 26, 8, 14 }, { -76 + k * 9, 9 + 3 * kit.uneven(k), 8 + 8 * kit.uneven(k + 40) }, if k % 3 == 0 then "nightCloud" else "snow", { name = "HazeSmoke" })
		end
	end },
	rain = { at = { -60, 6 }, draw = function(kit: any) -- "to cause the bud ... to spring forth" (JOB 38:27)
		for k = 0, 70 do
			local a, r = k * 2.4, 1.7 * math.sqrt(k)
			local x, z = math.cos(a) * r, math.sin(a) * r
			local y = Land.height(-60 + x, 6 + z) - Land.height(-60, 6)
			kit.rod({ x, y, z }, { x + 0.1, y + 0.4, z }, 0.05, "leafLight")
			kit.ball({ 0.3, 0.2, 0.3 }, { x + 0.1, y + 0.44, z }, ({ "red", "yellow", "white", "leafLight" })[k % 4 + 1])
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	-- "The corner stone thereof" (JOB 38:6), and the line.
	start("Foundation", Land.STONE[1], Land.STONE[2], 0.4)
	kit.add("Block", { 12, 5, 9 }, { 0, 2.5, 0 }, "stone", { collide = true })
	for _, way in { -1, 1 } do
		for k = 1, 3 do
			kit.add("Block", { 8, 3, 8 }, { way * (4 + k * 8.2), 1.5 - k * 0.3, -k * 0.3 }, if k % 2 == 0 then "stoneDark" else "rock", { collide = true })
		end
		kit.rod({ way * 12, 0, 9 }, { way * 12, 4.4, 9 }, 0.12, "timber")
	end
	kit.rod({ -12, 3.8, 9 }, { 12, 3.8, 9 }, 0.04, "red", true)
	for k = 0, 11 do
		kit.ball({ 0.16, 0.16, 0.16 }, { -11 + k * 2, 3.8, 9 }, "yellow")
	end
	for k = 0, 8 do
		kit.ball({ 9, 1.4, 6 }, { -26 + k * 6.6, 0.4, 5 + 2 * kit.uneven(k) }, "snow", { name = "HazeSmoke" })
	end

	start("Den", 60, 25)
	kit.ball({ 8, 5, 5 }, { 3, 1.4, 2 }, "rock", { collide = true })
	kit.ball({ 6, 4, 5 }, { -4, 1, 3 }, "rockDark", { collide = true })
	kit.ball({ 9, 2, 5 }, { 0, 4, 2.4 }, "stoneDark", { collide = true })
	kit.ball({ 3.4, 2.4, 1 }, { -0.4, 1.2, 0.8 }, "hoof")
	start("RavenTree", 35, -36)
	EdenPlants.draw.almond(kit, 2, 5)
	kit.ball({ 1.2, 0.5, 1.2 }, { 0, 4.6, 0 }, "barkDark")
	for k = 0, 2 do -- "his young ones cry" (JOB 38:41)
		kit.ball({ 0.3, 0.34, 0.3 }, { -0.3 + k * 0.3, 4.95, 0.1 }, "hoof")
		kit.ball({ 0.1, 0.1, 0.2 }, { -0.3 + k * 0.3, 5.08, 0.26 }, "red")
	end
	start("EagleCrag", 62, -15)
	for k = 0, 6 do
		kit.ball({ 5.4 - k * 0.4, 3.4, 4.6 - k * 0.3 }, { 1 + kit.uneven(k), k * 1.5 - 1, kit.uneven(k + 9) }, if k % 2 == 0 then "stoneDark" else "rock", { collide = true })
	end
	kit.ball({ 2.6, 0.7, 2.6 }, { 1, 9.7, 0 }, "barkDark")
	kit.ball({ 1.9, 0.5, 1.9 }, { 1, 9.95, 0 }, "straw")
	start("Eggs", -39, 37)
	for k = 0, 5 do -- "leaveth her eggs in the earth" (JOB 39:14)
		kit.ball({ 0.36, 0.42, 0.36 }, { math.cos(k * 1.1) * 0.4, 0.1, math.sin(k * 1.1) * 0.4 }, "cloth")
	end
	for k = 0, 21 do -- the two doors of the sea
		for _, side in { -1, 1 } do
			local x, z = side * (17 + k % 11 * 6), 46 + k % 3 * 6
			start("SeaCliffs" .. k % 4, x, z)
			local s = 1.4 + 0.6 * kit.uneven(k + side)
			kit.ball({ 5 * s, 6 * s, 4 * s }, { 0, 0.4, 0 }, if k % 2 == 0 then "stoneDark" else "rock")
		end
	end
	for k = 0, 30 do -- snow and ice
		local x, z = -36 + k * 4, -58 - 9 * math.abs(kit.uneven(k))
		start("SnowRocks" .. k % 4, x, z)
		kit.ball({ 5, 2.6, 4 }, { 0, 0.5, 0 }, if k % 3 == 0 then "rock" else "snow")
		if k % 2 == 0 then
			kit.rod({ 1, 0.4, 1 }, { 1.2, 3.4, 1 }, 0.3, "bluePale", true)
		end
	end
	for i, at in { { -14, 8 }, { 10, -22 }, { 30, 2 }, { 38, 32 }, { 24, 30 }, { -12, 28 }, { 44, -24 }, { 14, 26 }, { -18, -26 }, { 70, 4 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "carob", "olive", "palm", "willow" })[i % 4 + 1]](kit, 1.2 + 0.2 * kit.uneven(i), i)
	end
	for i = 1, 190 do
		local x, z = -84 + i * 47 % 168, -56 + i * 31 % 102
		if Land.kind(x, z, Land.height(x, z)) == "Grass" then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.3, 0.6, math.sin(b) * 0.3 }, 0.03, if i % 3 == 0 then "straw" else "grass", true)
			end
			if i % 5 == 0 then
				kit.ball({ 0.18, 0.14, 0.18 }, { 0.1, 0.5, 0.08 }, ({ "red", "yellow", "white", "indigoLight" })[i % 4 + 1])
			end
		end
	end
	kit.start("Heights", ox, oz, false, 0)
	kit.mountain(30, 0, -150, 130, 72, 4, { "snow", "snowShade" })
	kit.mountain(-70, 0, -160, 120, 54, 8, { "snow", "rock" })
	kit.mountain(130, 0, -110, 110, 50, 11, { "rock", "snow" })
	kit.mountain(-190, 0, 20, 120, 22, 14, { "sand", "rock" })
	kit.mountain(190, 0, 10, 120, 26, 17, { "grass", "rock" })

	start("Return", -6, 20)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -84, 0, 1, 170 }, { 84, 0, 1, 170 }, { 0, 62, 180, 1 }, { 0, -66, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
