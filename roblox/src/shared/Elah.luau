--!strict
-- "The valley of Elah" (1SA 17:2): "the Philistines stood on a mountain on the one
-- side, and Israel stood on a mountain on the other side: and there was a valley
-- between them" (17:3), with a brook full of smooth stones (17:40). Israel's camp
-- and its trench (17:20) on the south ridge, the Philistine camp on the north.
-- The plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Elah"
Land.ORIGIN = { 600, 10100 }
Land.GROUND = 96
Land.BLOCKS = 14
Land.ISRAEL = { 0, 40 } -- Israel's lines, on the south ridge
Land.PHILISTINES = { 0, -42 }
Land.SAUL = { -14, 50 } -- the king's tent
Land.BROOK = 2 -- the brook runs along about z = 2
Land.MEET = { 0, -12 } -- where Goliath comes down to
Land.LINES = { 6, 34 } -- where David's brothers stand (17:22)

Land.PLACES = {
	elahisrael = { at = { 10, 46 }, face = { 0, 0 } },
	elahsaul = { at = { -8, 54 }, face = Land.SAUL },
	elahbrook = { at = { 6, 8 }, face = { 0, Land.BROOK } },
	elahvalley = { at = { 0, 12 }, face = Land.MEET },
	elahfar = { at = { 40, 10 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.brook(x: number): number
	return Land.BROOK + 2.5 * math.sin(x * 0.05)
end
function Land.height(x: number, z: number): number
	local south = 10 * smooth((z - 14) / 26)
	local north = 11 * smooth((-z - 14) / 26)
	local bed = math.abs(z - Land.brook(x))
	local channel = -0.8 * (1 - smooth((bed - 1) / 3))
	local rough = 0.4 * math.sin(x * 0.1) * math.cos(z * 0.08)
	return math.clamp(1.6 + south + north + channel + rough, 0.6, 14)
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z - Land.brook(x)) < 2 then
		return "Pebble"
	end
	return if height > 8 then "Rock" elseif height < 4 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local function stone(i: number, x: number): any
	return { id = "elahstone" .. i, group = "stones", at = { x, Land.brook(x) + 0.6 }, object = "A smooth stone", action = "Pick it up", hold = 0.6, reach = 2.4, sound = "tap" }
end
Land.SPOTS = {
	{ id = "elahfind", group = "brothers", at = { Land.LINES[1] + 1, Land.LINES[2] - 1 }, object = "Your brothers, in the lines", action = "Give them the bread and cheese", hold = 1, reach = 3.4, sound = "rustle" },
	{ id = "elahkeeper", group = "brothers", at = { 24, 50 }, object = "The keeper of the carriage", action = "Leave the food with him", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "elaharmour", group = "armour", at = { Land.SAUL[1] + 3, Land.SAUL[2] - 2 }, object = "Saul's armour, too heavy", action = "Take it off", strokes = 3, reach = 3, sound = "hammer", says = line("You can hardly lift your feet in it. Off it comes, piece by piece.") },
	stone(1, -6),
	stone(2, -2),
	stone(3, 2.4),
	stone(4, 6),
	stone(5, 10),
	{ id = "elahsling", group = "sling", at = { Land.MEET[1], Land.MEET[2] + 9 }, object = "The sling", action = "Run, and sling the stone", strokes = 1, reach = 30, sound = "breath" },
} :: { any }

local function tents(kit: any, at: { number }, count: number, seed: number)
	for k = 0, count - 1 do
		local x, z = at[1] + (k % 6) * 6 - 15, at[2] + (k // 6) * 6
		local y = Land.height(x, z) - Land.height(at[1], at[2])
		kit.add("Block", { 4, 0.2, 3 }, { x - at[1], y + 1.5, z - at[2] }, if (k + seed) % 3 == 0 then "pitch" else "tent")
		for _, c in { { -1.8, -1.3 }, { 1.8, -1.3 }, { -1.8, 1.3 }, { 1.8, 1.3 } } do
			kit.rod({ x - at[1] + c[1], y, z - at[2] + c[2] }, { x - at[1] + c[1], y + 1.5, z - at[2] + c[2] }, 0.05, "timberDark")
		end
	end
end
Land.SETS = {
	israel = { at = { 0, 56 }, draw = function(kit: any)
		tents(kit, { 0, 56 }, 12, 0)
	end },
	philistines = { at = { 0, -60 }, draw = function(kit: any)
		tents(kit, { 0, -60 }, 12, 1)
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for k = 0, 27 do -- the brook bed and its stones
		local x = -70 + k * 5.2
		start("Brook", x, Land.brook(x), 0.5)
		kit.add("Block", { 5.4, 0.1, 1.4 }, { 0, 0.05, 0 }, "water")
		for j = 0, 3 do
			kit.ball({ 0.3, 0.16, 0.24 }, { (j - 1.5) * 1.2 + 0.4 * kit.uneven(k + j), 0.08, (if j % 2 == 0 then 1 else -1) * (1 + 0.3 * kit.uneven(k * 2 + j)) }, if j % 2 == 0 then "stone" else "stoneDark")
		end
	end
	start("Trench", Land.ISRAEL[1], Land.ISRAEL[2] - 6, 0.3) -- "the trench" (17:20)
	kit.add("Block", { 60, 0.6, 1.2 }, { 0, 0.3, 0 }, "clod")
	start("SaulsTent", Land.SAUL[1], Land.SAUL[2])
	Camp.tent(kit, 91)
	for i = 0, 40 do -- terebinths ("Elah") on the slopes
		local x, z = -80 + (i * 41) % 160, (if i % 2 == 0 then 1 else -1) * (20 + (i * 13) % 50)
		if math.abs(x) > 12 then
			start("Terebinths" .. i % 3, x, z, 0.2)
			Camp.tamarisk(kit, 0.9 + 0.3 * math.abs(kit.uneven(i)), i)
		end
	end
	for i = 1, 70 do
		local x, z = -80 + i * 47 % 160, -70 + i * 31 % 140
		if math.abs(z - Land.brook(x)) > 3 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
			end
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-230, 0, 0, 140, 24, 5, { "grass", "rock" })
	kit.mountain(230, 0, 0, 140, 22, 10, { "grass", "rock" })

	start("Return", 14, 46)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -85, 0, 1, 170 }, { 85, 0, 1, 170 }, { 0, 76, 170, 1 }, { 0, -80, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
