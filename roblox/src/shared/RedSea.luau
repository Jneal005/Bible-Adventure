--!strict
-- The shore where they "encamped by the sea", between Migdol and the sea (EXO
-- 14:2, 14:9), the bed of the sea, and the far shore of EXO 15:20. The text does
-- not say where this was, so the plan is Creative reconstruction: rock to the
-- north and south, and the only open ground behind them. The water itself is
-- shared/Sea. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Sea = require("./Sea")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Red Sea"
Land.ORIGIN = { 1300, 5300 }
Land.GROUND = 100
Land.BLOCKS = 16
Land.CROSS = { { -60, 0 }, { -40, 0 } } -- the way from the camp and through the sea
for _, at in Sea.path(-30, 66) do
	table.insert(Land.CROSS, at)
end
table.insert(Land.CROSS, { 80, 0 })
table.insert(Land.CROSS, { 92, 4 })
Land.CAMP = { { -80, -32 }, { -34, -32 }, { -34, 32 }, { -80, 32 } } -- shut in (EXO 14:3)

Land.PLACES = {
	seacamp = { at = { -46, 5 }, face = { -20, 0 } },
	seacampback = { at = { -50, 4 }, face = { -80, 0 } },
	searank = { at = { -38, 4 }, face = { -20, 0 } },
	seamiddle = { at = { 48, Sea.mid(48) }, face = { 10, 4 } },
	farshore = { at = { 75, 4 }, face = { 50, 0 } },
	songshore = { at = { 75, 9 }, face = { 83, 2 } },
}

local LEVEL = 1.5
function Land.height(x: number, z: number): number
	local west, east = Sea.smooth((x + 32) / 12), Sea.smooth((70 - x) / 13)
	local shore = LEVEL + 0.5 * math.sin(x * 0.11) * math.cos(z * 0.09) + (if x > 60 then 2.2 * Sea.smooth((x - 76) / 22) else 0)
	local rock = 13 * Sea.smooth((math.abs(z) - 36 - 3 * math.sin(x * 0.2)) / 13) * (1 - Sea.smooth((x + 33) / 14))
	local bed = Sea.BED + 0.22 * math.sin(x * 0.5) * math.cos(z * 0.6)
	local land = shore + rock
	return land + (bed - land) * math.min(west, east)
end
function Land.kind(x: number, z: number, height: number): string
	return if x < -20 and math.abs(z) > 35 and height > 3.4 then "Slate" elseif height < -1 and math.sin(x * 0.4) * math.cos(z * 0.7) > 0.72 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
local function at(x: number, off: number): { number }
	return { x, Sea.mid(x) + off }
end
Land.SPOTS = {
	{ id = "seaoldman", sends = { kind = "cue", cue = "follow", id = "oldman" }, group = "helping", at = at(-12, 3.4), object = "The old man from the camp", action = "Give him your arm", hold = 0.5, reach = 3.2, says = { text = "\"Slowly,\" he says. Then he looks up at the water, and goes faster than you.", label = ADDED } },
	{ id = "sealamb", sends = { kind = "cue", cue = "follow", id = "lostlamb" }, group = "helping", at = at(18, -4.6), object = "A lost lamb, by the wall of water", action = "Call it away", hold = 0.5, reach = 3.2, sound = "bleat" },
	{ id = "seawall", group = "helping", at = at(4, 6.6), object = "The wall of water", action = "Put your hand to it", hold = 0.5, reach = 3, sound = "rustle", says = { text = "Cold, and wet, and it does not fall.", label = ADDED } },
	{ id = "seafish", group = "helping", at = at(30, 6.6), object = "A fish, as high as your head", action = "Look at it", reach = 3, says = { text = "It looks at you with one round eye, and swims on.", label = ADDED } },
	{ id = "seashell", group = "helping", at = at(38, -3), object = "A great shell", action = "Pick it up", reach = 2.8, says = { text = "Dry sand runs out of it.", label = ADDED } },
	{ id = "seaclap", group = "singing", at = { 76.5, 8 }, object = "The song", action = "Clap with them", strokes = 8, beat = 0.9, reach = 30, sound = "clap" },
	{ id = "seatimbrel", group = "dancing", at = { 77.5, 7 }, object = "A timbrel", action = "Strike it", strokes = 16, beat = 0.9, reach = 30, sound = "timbrel" },
} :: { any }

local function moved(kit: any, x: number, z: number, turned: boolean, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	local flip = if turned then -1 else 1
	for i = first, #kit.specs do
		local spec = kit.specs[i]
		spec.position[1] = spec.position[1] * flip + x
		spec.position[3] = spec.position[3] * flip + z
		if spec.axis and turned then
			spec.axis[1], spec.axis[3] = -spec.axis[1], -spec.axis[3]
		end
	end
end

Land.SETS = {
	tents = { at = { -56, 0 }, draw = function(kit: any) -- a night's camp
		for i, p in { { -9, 18 }, { 5, 20 }, { -12, -18 }, { 4, -20 } } do
			moved(kit, p[1], p[2], p[2] > 0, function()
				Camp.tent(kit, i)
			end)
		end
	end },
	fires = { at = { -56, 0 }, draw = function(kit: any)
		for _, p in { { -6, 12 }, { 4, 12.6 }, { -8, -12 }, { 5, -13 } } do
			for k = 0, 6 do
				local a = k * 0.9
				kit.ball({ 0.28, 0.22, 0.28 }, { p[1] + math.cos(a) * 0.5, 0.08, p[2] + math.sin(a) * 0.5 }, "stoneDark")
			end
			for k = 0, 5 do
				local tall = 0.8 - 0.08 * k
				kit.add("Ball", { 0.2, tall, 0.2 }, { p[1] + math.cos(k * 2.4) * 0.16, 0.2 + tall / 2, p[2] + math.sin(k * 2.4) * 0.16 }, if k % 3 == 1 then "flameGlow" else "flameDeep", { name = "Flame" })
			end
		end
	end },
	dust = { at = { -90, 0 }, draw = function(kit: any) -- EXO 14:10, "the Egyptians marched after them"
		for k = 0, 4 do
			kit.add("Block", { 6, 2, 13 }, { 0, 2, -26 + k * 13 }, "sand", { name = "Dust" })
		end
	end },
	wind = { at = { 18, 0 }, draw = function(kit: any) -- EXO 14:21, "a strong east wind"
		for k = 0, 2 do
			kit.add("Block", { 60, 8, 10 }, { 0, 5, -14 + k * 14 }, "white", { name = "Spray" })
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	-- The bed of the sea: rocks, shells, weed and coral, with the way kept clear.
	for i = 1, 120 do
		local x = -22 + (i * 5.37) % 82
		local off = (i * 0.618 % 1 * 2 - 1) * 7.4
		if math.abs(off) > 2.4 then
			start("Bed" .. i % 6, x, Sea.mid(x) + off)
			local kind = i % 5
			local s = 0.6 + 0.5 * kit.uneven(i) ^ 2
			if kind == 0 then
				kit.ball({ 1.3 * s, 0.9 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, "rockDark")
				kit.ball({ 0.7 * s, 0.5 * s, 0.7 * s }, { 0.6 * s, 0.12 * s, 0.3 * s }, "stoneDark")
			elseif kind == 1 then -- a fan of coral
				for k = -2, 2 do
					kit.rod({ 0, 0, 0 }, { k * 0.22 * s, (1 - math.abs(k) * 0.16) * s, 0.04 * k }, 0.06 * s, if i % 2 == 0 then "redPale" else "flameGlow", true)
					kit.ball({ 0.2 * s, 0.2 * s, 0.16 * s }, { k * 0.22 * s, (1 - math.abs(k) * 0.16) * s, 0.04 * k }, if i % 2 == 0 then "red" else "yellow")
				end
			elseif kind == 2 then -- weed, lying flat without its water
				for k = 0, 3 do
					kit.rod({ 0, 0.04, 0 }, { math.cos(k * 1.3 + i) * 0.9 * s, 0.07, math.sin(k * 1.3 + i) * 0.9 * s }, 0.05, if k % 2 == 0 then "leafDark" else "reed", true)
				end
			elseif kind == 3 then -- a shell
				for k = 0, 3 do
					kit.ball({ (0.46 - k * 0.1) * s, (0.34 - k * 0.06) * s, (0.4 - k * 0.08) * s }, { k * 0.17 * s, 0.14 * s, 0 }, if k % 2 == 0 then "linen" else "redPale")
				end
			else
				kit.ball({ 0.5 * s, 0.22, 0.4 * s }, { 0, 0.06, 0 }, "stone")
			end
		end
	end
	-- The great shell by the way.
	start("GreatShell", at(38, -3)[1], at(38, -3)[2])
	for k = 0, 4 do
		kit.ball({ 0.8 - k * 0.14, 0.62 - k * 0.1, 0.7 - k * 0.12 }, { k * 0.26, 0.26, 0 }, if k % 2 == 0 then "linen" else "redPale")
	end
	-- Stones and dry bushes on both shores.
	for i = 1, 90 do
		local a, out = i * 2.4, 4 + 30 * ((i * 0.618) % 1)
		local far = i % 3 == 0
		local x, z = (if far then 84 else -58) + math.cos(a) * out * (if far then 0.4 else 0.8), math.sin(a) * out * (if far then 1.7 else 1)
		if math.abs(z) > 5 and (x - 80) ^ 2 + (z - 7) ^ 2 > 64 then -- none where they dance
			start(if i % 2 == 0 then "Stones" .. i % 4 else EdenPlants.SOFT, x, z)
			if i % 2 == 0 then
				local s = 0.4 + 0.5 * kit.uneven(i) ^ 2
				kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 4 == 0 then "rock" else "rockDark")
			else
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.32, math.sin(b) * 0.24 }, 0.022, if i % 3 == 0 then "thorn" else "straw", true)
				end
			end
		end
	end
	for i, p in { { 84, -26 }, { 88, 24 }, { 80, 34 }, { -74, 24 }, { -70, -27 } } do
		start("Acacia" .. i, p[1], p[2])
		Midian.acacia(kit, 1.1, i)
	end
	for i, p in { { 82, -17 }, { 86, -20 }, { 80, 22 } } do
		start("Palm" .. i, p[1], p[2])
		EdenPlants.draw.palm(kit, 1.1, i)
	end
	-- A rock to stand on, where Moses lifts up his rod.
	start("Stand", -33.5, -8)
	kit.ball({ 4, 1.6, 3.4 }, { 0, 0.1, 0 }, "rock")
	kit.ball({ 2.4, 1.2, 2.2 }, { -1.8, 0, 0.8 }, "rockDark")

	local BARE = { "rockRed", "rockRedDark" }
	kit.start("Hills", ox, oz, false, 0)
	kit.mountain(-70, 0, -96, 74, 46, 3, BARE)
	kit.mountain(-72, 0, 98, 76, 42, 6, BARE)
	kit.mountain(-132, 0, -60, 60, 26, 14, BARE)
	kit.mountain(-134, 0, 66, 60, 24, 16, BARE)
	kit.mountain(150, 0, -70, 90, 40, 9, BARE)
	kit.mountain(156, 0, 60, 100, 34, 12, BARE)

	start("Return", -76, 14)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 96, 0, 1, 190 }, { 0, 46, 190, 1 }, { 0, -46, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
