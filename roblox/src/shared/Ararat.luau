--!strict
-- "The mountains of Ararat" (GEN 8:4): a high slope with the ark at rest, snow
-- on the peaks round about, and the drying land below. The text names no single
-- peak. Creative reconstruction. Pure, in metres; +X east, +Z south, downhill.

local Ark = require("./Ark")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Ararat"
Land.ORIGIN = { 2100, 1700 }
Land.GROUND = 102
Land.WATER = true
Land.HIGH = 8
Land.ARK = { 0, -42 }
Land.ALTAR = { -30, 4 }
Land.SEAT = { 12, 22 } -- where the family sit and look out
local HIGH = Land.HIGH
local DOOR_X = Land.ARK[1] + Ark.DOOR.x
local SIDE = Land.ARK[2] + Ark.WIDE / 2
local SILL = HIGH + Ark.BED + Ark.DOOR.low

Land.PLACES = {
	arkdoor = { at = { 4, -10 }, face = { 10, -28 } },
	altarwatch = { at = { -18, 10 }, face = { -30, 4 } },
	ararat = { at = { 4, 8 }, face = { 0, 90 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local land = HIGH + (0.35 * math.sin(x * 0.13) * math.cos(z * 0.17) + 0.2 * math.sin(x * 0.31 + z * 0.2)) * smooth((z + 18) / 14)
	land += (2 - land) * smooth((z - 26) / 50)
	for _, flat in { { Land.ALTAR, 6 }, { Land.SEAT, 5 } } do
		local at, r = flat[1] :: any, flat[2] :: any
		land += (HIGH - land) * smooth((r + 4 - apart(x, z, at)) / 4)
	end
	land += smooth((-z - 60) / 26) * 4
	land += smooth((math.abs(x) - 74) / 20) * 4 * smooth((50 - z) / 40)
	return math.min(land, 12)
end
function Land.kind(x: number, z: number, height: number): string
	if height > 11 then
		return "Snow"
	elseif z < -14 + 2 * math.sin(x * 0.2) and math.abs(x) < 80 then
		return "Mud" -- washed bare round the ark
	end
	return if math.sin(x * 0.19 + 2) + math.sin(z * 0.23) > 1.1 then "Rock" else "LeafyGrass"
end

-- Every kind goes out again (GEN 8:17-19).
local OUT = { { DOOR_X, SIDE, SILL }, { DOOR_X, SIDE + Ark.FOOT + 1.5, HIGH } }
Land.OUT = {
	{ id = "outherd", spot = { 4.5, -20 }, name = "Stalls of the herds", kinds = { "sheep", "goat", "ox" }, to = { { -14, 16 }, { -46, 34 } } },
	{ id = "outbeast", spot = { 15.5, -20 }, name = "Stalls of the beasts", kinds = { "lion", "leopard", "fox" }, to = { { 34, 10 }, { 62, 34 } } },
	{ id = "outsmall", spot = { 15.5, -24 }, name = "Rooms of the small ones", kinds = { "hare", "tortoise" }, to = { { 18, 6 }, { 24, 30 } } },
	{ id = "outbird", spot = { 4.5, -24 }, name = "Lofts of the birds", kinds = { "dovewing", "flying" }, to = { { 4, 4, 18 }, { 0, 70, 30 } } },
}
Land.SPOTS = {} :: { any }
for _, it in Land.OUT do
	local path = { OUT[1], OUT[2] }
	if it.id == "outbird" then -- "every fowl", out of the door and up
		path = { { DOOR_X, SIDE + 1, SILL + 1 } }
	end
	for _, at in it.to do
		table.insert(path, at)
	end
	table.insert(Land.SPOTS, {
		id = it.id,
		group = "out",
		at = it.spot,
		object = it.name,
		action = "Open them",
		sound = if it.id == "outbird" then "wings" else "tap",
		sends = { cue = "go", id = it.id .. "_", group = true, apart = 0.9, path = path, pace = if it.id == "outbird" then 6 elseif it.id == "outsmall" then 1.2 else 2, gone = true, fly = if it.id == "outbird" then true else nil },
	})
end

Land.BOW = { radius = 74, band = 1.7, at = { 0, 118, -4 } }
Land.SETS = {
	altar = { at = { Land.ALTAR[1], Land.ALTAR[2] }, draw = function(kit: any) -- of field stones
		for k = 0, 15 do
			local row = k // 6
			kit.ball({ 0.95, 0.7, 0.85 }, { -1 + k % 6 % 3 * 0.95, 0.3 + row * 0.5, -0.4 + k % 6 // 3 * 0.8 }, if k % 3 == 0 then "stoneDark" else "stone")
		end
		kit.add("Block", { 2.5, 0.25, 1.6 }, { 0, 1.55, 0 }, "stone", { collide = true })
		for k = 0, 4 do
			kit.rod({ -0.9 + k * 0.4, 1.72, -0.5 }, { -0.8 + k * 0.4, 1.76, 0.5 }, 0.08, "bark", true)
		end
	end },
	smoke = { at = { Land.ALTAR[1], Land.ALTAR[2] }, draw = function(kit: any)
		kit.add("Ball", { 1.2, 0.7, 0.8 }, { 0, 2, 0 }, "flame", { name = "Fire" })
		for k = 0, 19 do
			kit.add("Ball", { 0.7 + k * 0.2, 1.3 + k * 0.2, 0.7 + k * 0.2 }, { k * 0.14 + 0.3 * kit.uneven(k), 2.6 + k * 0.85, -k * 0.07 + 0.2 * kit.uneven(k + 7) }, "smoke", { name = "HazeSmoke" })
		end
	end },
	cloud = { at = { 0, 120, 30 }, draw = function(kit: any)
		for k = 0, 35 do
			local wide = 30 + 12 * kit.uneven(k)
			kit.add("Ball", { wide, wide * 0.62, 24 }, { -110 + k % 12 * 20 + 6 * kit.uneven(k + 30), 8 + k // 12 * 8 + 4 * kit.uneven(k + 4), 12 + 6 * kit.uneven(k) }, if k % 2 == 0 then "dove" else "doveDark", { name = "HazeCloud" })
		end
	end },
	bow = { at = Land.BOW.at, draw = function(kit: any) -- GEN 9:13
		for band = 1, 6 do
			local r = Land.BOW.radius - band * Land.BOW.band
			for k = 0, 35 do
				local a = math.pi * (k + 0.5) / 36
				kit.add("Block", { Land.BOW.band, r * math.pi / 36 * 1.03, 0.3 }, { math.cos(a) * r, math.sin(a) * r, 0 }, "bow" .. band, { axis = { -math.sin(a), math.cos(a), 0 }, name = "Bow" .. band })
			end
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(group, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	kit.start("Ark", ox + Land.ARK[1], oz + Land.ARK[2], false, HIGH)
	Ark.draw(kit, "pitched", true)
	-- Earth heaped along it where it came to rest.
	for k = 0, 22 do
		for _, side in { -1, 1 } do
			local x = -66 + k * 6
			if side < 0 or math.abs(x - Ark.DOOR.x) > 4 then
				kit.ball({ 7.5, 2.4 + kit.uneven(k), 3.4 }, { x, 0.2, side * Ark.WIDE / 2 }, if k % 2 == 0 then "soil" else "clodDark")
			end
		end
	end
	kit.start("Ramp", ox + Land.ARK[1], oz + Land.ARK[2], false, HIGH)
	Ark.ramp(kit)
	Ark.door(kit)
	-- Snow peaks round about, beyond the ground itself.
	for i, p in { { -150, -90, 70 }, { -80, -150, 84 }, { 10, -170, 96 }, { 95, -150, 76 }, { 160, -80, 66 }, { 175, 30, 52 }, { -175, 20, 58 }, { -120, 190, 40 }, { 130, 200, 44 }, { 40, 250, 36 }, { -40, 240, 30 } } do
		kit.start("Peak" .. i, ox + p[1], oz + p[2], false, 0)
		kit.mountain(0, -4, 0, p[3] * 1.4, p[3], i)
	end
	for i = 1, 40 do
		local a, out = i * 2.4, 22 + 70 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if z > -8 and apart(x, z, Land.ALTAR) > 8 and apart(x, z, Land.SEAT) > 6 then
			start("Rocks" .. i % 4, x, z, 0.1)
			kit.ball({ 1.4 + kit.uneven(i) * 0.5, 0.9, 1.1 }, { 0, 0.2, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.6, 0.45, 0.6 }, { 0.9, 0.12, 0.3 }, "rock")
		end
	end
	for i = 1, 90 do -- young green, and a few flowers
		local a, out = i * 2.4 + 1, 8 + 82 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if z > -6 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				kit.rod({ 0, 0, 0 }, { math.cos(k * 1.6 + i) * 0.18, 0.28, math.sin(k * 1.6 + i) * 0.18 }, 0.02, if k % 2 == 0 then "grass" else "grassLight", true)
			end
			if i % 4 == 0 then
				kit.ball({ 0.12, 0.1, 0.12 }, { 0, 0.32, 0 }, ({ "white", "yellow", "redPale" })[i % 3 + 1])
			end
		end
	end
	for i, at in { { -56, 22 }, { 50, 16 }, { -10, 44 }, { 30, 50 } } do -- saplings
		start("Saplings", at[1], at[2], 0.05)
		EdenPlants.draw.olive(kit, 0.5, i)
	end
	start("Seat", Land.SEAT[1], Land.SEAT[2])
	for k = 0, 4 do
		local a = math.pi * (0.05 + 0.225 * k)
		kit.ball({ 1.3, 0.6, 0.9 }, { math.cos(a) * 3, 0.18, -math.sin(a) * 2.2 }, if k % 2 == 0 then "stone" else "stoneDark")
	end
	start("Return", -4, 4)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -94, 0, 1, 200 }, { 94, 0, 1, 200 }, { 0, 92, 200, 1 }, { 0, -90, 200, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 70, wall[4] }, { 0, 25, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
