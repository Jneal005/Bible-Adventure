--!strict
-- "Beside the well of Harod: so that the host of the Midianites were on the north
-- side of them, by the hill of Moreh, in the valley" (JDG 7:1). Gideon's camp on
-- the slope by the spring, the stream below it where the men drank (7:5-6), and
-- the valley with the tents and camels of Midian, "like grasshoppers for
-- multitude" (7:12). The three hundred stand round the camp on the slopes
-- (7:16, 21). The plan is Creative reconstruction. Pure, in metres; +X is east,
-- +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Harod"
Land.ORIGIN = { 600, 9300 }
Land.GROUND = 96
Land.BLOCKS = 14
Land.SPRING = { -30, 30 }
Land.CAMP = { -40, 40 } -- Gideon's camp, up the slope from the spring
Land.MIDIAN = { 10, -20 } -- the middle of their camp in the valley
Land.WATCH = { -6, 6 } -- the edge of their camp, where the dream is overheard
-- Where a company of a hundred stands, round the camp (JDG 7:16).
Land.PLACE = { -22, 0 }

Land.PLACES = {
	harspring = { at = { -24, 34 }, face = { -30, 30 } },
	harcamp = { at = { -34, 44 }, face = { -40, 40 } },
	harhill = { at = { -30, 12 }, face = { 10, -20 } },
	harwatch = { at = { -14, 14 }, face = { -6, 6 } },
	harplace = { at = { -24, 3 }, face = { 10, -20 } },
	harnorth = { at = { -40, -30 }, face = { 10, -20 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.stream(x: number): number -- where the stream from the spring runs
	return Land.SPRING[2] - 2 + 3 * math.sin(x * 0.06)
end
function Land.height(x: number, z: number): number
	local d = math.sqrt((x - Land.MIDIAN[1]) ^ 2 / 2.2 + (z - Land.MIDIAN[2]) ^ 2)
	local bowl = 9 * smooth((d - 22) / 30) -- the valley floor is level; slopes rise round it
	local moreh = 8 * (1 - smooth(math.sqrt((x - 30) ^ 2 + (z + 70) ^ 2) / 30)) -- the hill of Moreh, north
	local bed = math.abs(z - Land.stream(x))
	local channel = if x < 0 then -1.1 * (1 - smooth((bed - 1.4) / 3)) else 0
	local rough = 0.4 * math.sin(x * 0.09 + 1) * math.cos(z * 0.08)
	return math.clamp(1.6 + bowl + moreh + channel + rough, 0.6, 15)
end
function Land.kind(x: number, z: number, height: number): string
	if x < 0 and math.abs(z - Land.stream(x)) < 1.6 then
		return "Mud"
	elseif height < 3 then
		return "Ground"
	end
	return if height > 9 then "Rock" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "harlap", group = "drink", at = { -22, Land.stream(-22) + 1.4 }, object = "The water", action = "Scoop it up in your hand, and lap it", hold = 1.2, reach = 3, sound = "rustle", says = line("You drink from your hand, standing, watching the hills. You did not think about it.") },
	{ id = "hargear", group = "gear", at = { Land.CAMP[1] + 12, Land.CAMP[2] - 9 }, object = "A trumpet, an empty pitcher, and a lamp", action = "Take them, the lamp inside the pitcher", hold = 1, reach = 3, sound = "tap", gives = "pitcher" },
	{ id = "harstand", group = "gear", takes = "pitcher", at = Land.PLACE, object = "Your place on the hill", action = "Kneel here, and keep the lamp hidden", hold = 1.4, reach = 3.4, sound = "breath", says = line("Below, the whole valley is tents. Somebody is snoring.") },
	{ id = "harbreak", group = "signal", at = { Land.PLACE[1] + 1, Land.PLACE[2] - 1 }, object = "Your pitcher", action = "Break it, hold up the lamp, blow the trumpet", strokes = 3, reach = 30, sound = "trumpetmid" },
} :: { any }

local function tents(kit: any, count: number, wide: number)
	for k = 0, count - 1 do
		local x, z = (k % 8 - 3.5) * wide + 2 * kit.uneven(k), (k // 8 - 2) * 9 + 2 * kit.uneven(k + 7)
		local y = Land.height(Land.MIDIAN[1] + x, Land.MIDIAN[2] + z) - Land.height(Land.MIDIAN[1], Land.MIDIAN[2])
		kit.add("Block", { 5, 0.2, 3.6 }, { x, y + 1.7, z }, if k % 3 == 0 then "pitch" else "tent")
		for _, c in { { -2.2, -1.6 }, { 2.2, -1.6 }, { -2.2, 1.6 }, { 2.2, 1.6 } } do
			kit.rod({ x + c[1], y, z + c[2] }, { x + c[1], y + 1.7, z + c[2] }, 0.05, "timberDark")
		end
	end
end
Land.SETS = {
	-- "As grasshoppers for multitude; and their camels were without number" (7:12).
	camp = { at = Land.MIDIAN, draw = function(kit: any)
		tents(kit, 40, 9)
	end },
	-- The three hundred's broken pitchers on the slope, after (7:20).
	sherds = { at = Land.PLACE, draw = function(kit: any)
		for k = 0, 8 do
			kit.ball({ 0.4, 0.12, 0.3 }, { (k % 3) * 0.7 - 0.7 + 0.2 * kit.uneven(k), 0.06, (k // 3) * 0.6 - 0.6 }, if k % 2 == 0 then "brickFired" else "roofTan")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("Spring", Land.SPRING[1], Land.SPRING[2], 0.3) -- the spring comes out under a rock
	kit.ball({ 4, 2, 3 }, { -1.6, 0.8, 0 }, "rock")
	kit.add("Cylinder", { 0.16, 2.6, 2.6 }, { 0.6, 0.05, 0 }, "water", { axis = { 0, 1, 0 } })
	for k = 0, 15 do -- the stream
		local x = Land.SPRING[1] + 1 + k * 2.6
		start("Stream", x, Land.stream(x), 0.6)
		kit.add("Block", { 2.8, 0.14, 1.8 }, { 0, 0.07, 0 }, "water")
	end
	for i = 1, 8 do -- the camp of Gideon's men
		local a = i * 0.8
		start("Tents" .. i % 3, Land.CAMP[1] + math.cos(a) * 7, Land.CAMP[2] + math.sin(a) * 6, 0, i % 2 == 0)
		Camp.tent(kit, i + 50, true)
	end
	start("Hearth", Land.CAMP[1], Land.CAMP[2])
	Camp.hearth(kit, true)
	for i = 0, 40 do -- oaks and terebinths on the slopes
		local a = i * 2.39
		local r = 44 + (i * 11) % 24
		local x, z = Land.MIDIAN[1] + math.cos(a) * r * 1.3, Land.MIDIAN[2] + math.sin(a) * r
		if (x - Land.PLACE[1]) ^ 2 + (z - Land.PLACE[2]) ^ 2 > 50 and math.abs(x) < 90 and math.abs(z) < 80 then
			start("Oaks" .. i % 3, x, z, 0.2)
			Camp.tamarisk(kit, 0.9 + 0.3 * math.abs(kit.uneven(i)), i)
		end
	end
	for i = 1, 70 do
		local x, z = -80 + i * 47 % 160, -70 + i * 31 % 140
		start(EdenPlants.SOFT, x, z)
		for k = 1, 3 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(40, 0, -230, 140, 26, 3, { "grass", "rock" })
	kit.mountain(-230, 0, 40, 140, 30, 7, { "rock", "grass" }) -- toward Gilboa
	kit.mountain(240, 0, 0, 140, 18, 10, { "grass", "rock" })

	start("Return", -36, 48)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -90, 0, 1, 180 }, { 90, 0, 1, 180 }, { 0, 80, 180, 1 }, { 0, -85, 180, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
