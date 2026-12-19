--!strict
-- Where dreams are seen (GEN 37:7, 37:9, 40:9-11, 40:16-17, 41:1-7): one empty plain
-- under a night sky, with a place on it for each dream. Only what a verse names
-- stands there. Creative reconstruction. Pure, in metres.

local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Dream"
Land.ORIGIN = { 1300, 3700 }
Land.SHEAVES = { 0, 0 }
Land.STARS = { 110, -34 }
Land.VINE = { -110, -6 }
Land.BASKETS = { -110, 92 }
Land.RIVER = { 0, -110 } -- the middle of the near bank, with the water beyond it
Land.EARS = { 110, 92 }
local HIGH = 1

Land.PLACES = {
	sheaffield = { at = { 0, 12 }, face = { 0, 0 } },
	starplain = { at = { 110, 8 }, face = { 110, -34 } },
	vineplain = { at = { -110, 6 }, face = { -110, -6 } },
	riverplain = { at = { 0, -94 }, face = { 0, -112 } },
	earplain = { at = { 110, 106 }, face = { 110, 92 } },
	basketplain = { at = { -110, 102 }, face = { -110, 92 } },
}

function Land.height(_: number, _: number): number
	return HIGH
end

-- Sheaves stand round about Joseph's (GEN 37:7).
function Land.round(n: number, count: number, far: number): { number }
	local a = math.pi * 2 * (n - 0.5) / count + math.pi / 2
	return { Land.SHEAVES[1] + math.cos(a) * far, Land.SHEAVES[2] + math.sin(a) * far }
end

local V = Land.VINE
Land.SPOTS = {
	{ id = "cutbarley", group = "binding", at = { 7, 10 }, object = "Cut barley", action = "Gather an armful", gives = "sheaf", hold = 0.5, reach = 3, sound = "rustle" },
	{ id = "bindone", group = "binding", at = { 3, 7 }, object = "A sheaf", action = "Bind it", takes = "sheaf", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "bindtwo", group = "binding", at = { 0, 5.4 }, object = "Your sheaf", action = "Bind it", takes = "sheaf", after = "bindone", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "pickgrapes", group = "vinecup", at = { V[1] + 0.6, V[2] + 1 }, object = "Ripe grapes", action = "Take them", gives = "grapes", hold = 0.5, reach = 3.4, sound = "rustle" },
	{ id = "presscup", group = "vinecup", at = { V[1] + 4, V[2] + 4 }, object = "Pharaoh's cup", action = "Press them into it", takes = "grapes", hold = 1, reach = 3 },
} :: { any }

-- One vine with three branches, at each stage GEN 40:10 names.
local function vine(kit: any, stage: number)
	kit.chain({ { 0, 0, 0 }, { 0.15, 0.7, 0 }, { -0.05, 1.5, 0 } }, 0.16, { "bark", "barkDark" })
	for b = -1, 1 do
		local path = { { -0.05, 1.45, 0 }, { b * 0.9, 2.1 + (if b == 0 then 0.5 else 0), 0.1 }, { b * 1.9, 2.5 + (if b == 0 then 0.7 else 0), 0.25 }, { b * 2.7 + (if b == 0 then 0.3 else 0), 2.3 + (if b == 0 then 1.5 else 0), 0.35 } }
		kit.chain(path, 0.085, { "bark" })
		for k = 2, 4 do
			local p = path[k]
			for j = 0, 2 do
				local x, y, z = p[1] + 0.34 * math.cos(j * 2.1 + k), p[2] + 0.2 * math.sin(j * 2.1 + k), p[3] + 0.16
				if stage == 1 then
					kit.ball({ 0.16, 0.22, 0.16 }, { x, y, z }, "leafLight")
				else
					kit.ball({ 0.6, 0.4, 0.22 }, { x, y, z - 0.1 }, if (j + k) % 2 == 0 then "vineLeaf" else "leafLight")
					if stage == 2 then
						kit.ball({ 0.2, 0.2, 0.16 }, { x * 1.02, y - 0.2, z + 0.1 }, "white")
					end
				end
			end
			if stage == 3 then
				for j = 0, 7 do
					local row = j // 3
					kit.ball({ 0.2, 0.2, 0.2 }, { p[1] + (j % 3 - 1) * (0.16 - row * 0.05), p[2] - 0.35 - row * 0.17, p[3] + 0.3 + 0.05 * (j % 2) }, "grapeFruit")
				end
			end
		end
	end
end
local function staged(stage: number): any
	return { at = V, draw = function(kit: any)
		vine(kit, stage)
	end }
end

-- One stalk that parts into seven, as tall as a man and more: it is a dream.
function Land.stalk(kit: any, x: number, good: boolean)
	local stem, thick = if good then "barleyGreen" else "straw", if good then 0.1 else 0.045
	kit.chain({ { x, 0, 0 }, { x + 0.05, 0.9, 0 }, { x, 1.7, 0 } }, thick, { stem })
	for k = -3, 3 do
		local lean = k * 0.46
		local high = 3.5 - 0.1 * k * k
		local tip = if good then { x + lean * 1.15, high, 0.1 * (k % 2) } else { x + lean * 1.1 + 0.5, high - 0.7, 0.1 * (k % 2) }
		kit.chain({ { x, 1.65, 0 }, { x + lean * 0.7, 2.4, 0 }, tip }, thick * 0.6, { stem })
		if good then
			for row = 0, 5 do
				for _, side in { -1, 1 } do
					kit.ball({ 0.2, 0.26, 0.2 }, { tip[1] + side * 0.09, tip[2] + row * 0.15, tip[3] }, if row % 2 == 0 then "barley" else "yellow")
				end
			end
			for j = -1, 1 do
				kit.rod({ tip[1], tip[2] + 0.8, tip[3] }, { tip[1] + j * 0.16, tip[2] + 1.35, tip[3] }, 0.014, "barley", true)
			end
		else -- withered, and bent the way the wind went
			kit.rod(tip, { tip[1] + 0.4, tip[2] - 0.34, tip[3] }, 0.055, "wool")
			for j = 0, 2 do
				kit.rod({ tip[1] + 0.3, tip[2] - 0.26, tip[3] }, { tip[1] + 0.75, tip[2] - 0.5 + j * 0.14, tip[3] }, 0.012, "bark", true)
			end
		end
	end
	if good then
		for k = 0, 3 do
			local side = if k % 2 == 0 then 1 else -1
			kit.chain({ { x, 0.4 + k * 0.3, 0 }, { x + side * 0.5, 0.9 + k * 0.3, 0.1 }, { x + side * 0.95, 0.6 + k * 0.3, 0.15 } }, 0.05, { "leafLight" })
		end
	end
end

Land.SETS = {
	vinebare = { at = V, draw = function(kit: any)
		vine(kit, 1)
	end },
	vineblossom = staged(2),
	vineripe = staged(3),
	cup = { at = { V[1] + 4, V[2] + 4 }, draw = function(kit: any)
		kit.add("Cylinder", { 0.7, 0.9, 0.7 }, { 0, 0.45, 0 }, "stone", { collide = true })
		kit.turned({ { 0.9, 0.16 }, { 0.96, 0.05 }, { 1.12, 0.05 }, { 1.2, 0.13 }, { 1.46, 0.2 } }, "gold", 0.04)
		kit.add("Cylinder", { 0.36, 0.02, 0.36 }, { 0, 1.46, 0 }, "lurk")
	end },
	cupfull = { at = { V[1] + 4, V[2] + 4 }, draw = function(kit: any)
		kit.add("Cylinder", { 0.36, 0.04, 0.36 }, { 0, 1.47, 0 }, "grapeFruit")
	end },
	-- "three white baskets on my head" (GEN 40:16), over the baker's head.
	baskets = { at = Land.BASKETS, draw = function(kit: any)
		for k = 0, 2 do
			kit.add("Cylinder", { 0.66, 0.26, 0.66 }, { 0, 1.98 + k * 0.32, 0 }, "linen")
			kit.add("Cylinder", { 0.72, 0.06, 0.72 }, { 0, 2.11 + k * 0.32, 0 }, "linenShade")
			kit.add("Cylinder", { 0.6, 0.05, 0.6 }, { 0, 1.87 + k * 0.32, 0 }, "straw")
		end
		for k = 0, 6 do -- "all manner of bakemeats"
			local out = if k == 0 then 0 else 0.2
			kit.ball({ 0.2, 0.14, 0.2 }, { math.sin(k * 1.05) * out, 2.82 + (if k == 0 then 0.06 else 0), math.cos(k * 1.05) * out }, ({ "barley", "brick", "fox" })[k % 3 + 1])
		end
	end },
	-- "by the river" (GEN 41:1-3), with the meadow on this side of it.
	river = { at = Land.RIVER, draw = function(kit: any)
		for k = -4, 4 do
			kit.add("Block", { 12, 0.1, 22 }, { k * 12, 0.02, -19 + 1.5 * kit.uneven(k) }, "river")
			kit.add("Block", { 12.4, 0.16, 4 }, { k * 12, 0.02, -7.2 + 1.5 * kit.uneven(k) }, "clod")
			kit.add("Block", { 9, 0.03, 0.2 }, { k * 12 + 2, 0.09, -15 - 2 * (k % 3) }, "sea")
		end
		kit.add("Cylinder", { 58, 0.06, 24 }, { 0, 0.03, 2.6 }, "lawn")
		for i = 0, 70 do -- the meadow
			local x, z = (i * 0.618 % 1 - 0.5) * 50, -4.6 + (i * 0.382 % 1) * 17
			for k = 0, 3 do
				local a = k * 1.6 + i
				kit.rod({ x, 0, z }, { x + math.cos(a) * 0.26, 0.5, z + math.sin(a) * 0.26 }, 0.03, if i % 2 == 0 then "leafLight" else "grassLight", true)
			end
		end
		for i = 0, 26 do
			local x = -39 + i * 3 + kit.uneven(i)
			if math.abs(x) > 12 then
				for k = 0, 3 do
					kit.rod({ x + k * 0.3, 0, -8 }, { x + k * 0.42, 2.2 + 0.4 * kit.uneven(i + k), -8 }, 0.035, "reed", true)
					kit.ball({ 0.5, 0.3, 0.5 }, { x + k * 0.42, 2.3 + 0.4 * kit.uneven(i + k), -8 }, "grassLight")
				end
			end
		end
	end },
	-- "seven ears of corn came up upon one stalk, rank and good", then seven thin
	-- ones, "blasted with the east wind" (GEN 41:5-7).
	earsgood = { at = Land.EARS, draw = function(kit: any)
		Land.stalk(kit, 0, true)
	end },
	earsthin = { at = Land.EARS, draw = function(kit: any)
		Land.stalk(kit, 2.6, false)
	end },
	earsgone = { at = Land.EARS, draw = function(kit: any) -- the good stalk, with nothing left on it
		kit.chain({ { 0, 0, 0 }, { 0.06, 1.2, 0 }, { 0.2, 1.9, 0.1 }, { 0.7, 1.6, 0.2 } }, 0.07, { "straw" })
	end },
	mine = { at = { 0, 0 }, draw = function(kit: any) -- a soft light on Joseph's sheaf
		for k = 0, 3 do
			kit.add("Cylinder", { 4.4 - k, 0.03, 4.4 - k }, { 0, 0.04 + k * 0.03, 0 }, "flameLight", { name = "Halo" })
		end
		for k = 0, 11 do
			local a, out = k * 2.4, 0.8 + 0.8 * math.abs(kit.uneven(k + 3))
			local size = 0.06 + 0.04 * math.abs(kit.uneven(k))
			kit.add("Ball", { size, size, size }, { math.cos(a) * out, 0.4 + 1.8 * math.abs(kit.uneven(k * 7)), math.sin(a) * out }, "glory", { name = "Glory" })
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number)
		kit.start(name, ox + x, oz + z, false, HIGH)
	end
	start("Plain", 0, 0)
	kit.add("Cylinder", { 440, 2, 440 }, { 0, -1, 0 }, "dry", { collide = true })
	for i = 0, 15 do -- low hills where the plain ends
		local a = i * math.pi / 8
		kit.ball({ 110, 20 + 6 * kit.uneven(i), 60 }, { math.cos(a) * 218, -2, math.sin(a) * 218 }, if i % 2 == 0 then "clodDark" else "clod")
	end
	-- The harvest field: rows of stubble, and barley still standing round it.
	for row = -9, 9 do
		for k = -9, 9 do
			local x, z = k * 1.9 + 0.5 * kit.uneven(row * 20 + k), row * 1.9
			if math.sqrt(x * x + z * z) < 17 and (math.abs(x) > 1 or z < 9) then
				start("Grass", x, z)
				kit.rod({ 0, 0, 0 }, { 0.04, 0.2, 0.02 }, 0.03, "straw", true)
				kit.rod({ 0.16, 0, 0.06 }, { 0.14, 0.17, 0.08 }, 0.03, "barley", true)
			end
		end
	end
	for i = 0, 119 do
		local a = i * math.pi * 2 / 120
		local out = 19 + 1.6 * (i % 3)
		start("Standing" .. i % 6, math.cos(a) * out, math.sin(a) * out)
		for k = 0, 3 do
			local x, z = 0.4 * math.cos(k * 1.7 + i), 0.4 * math.sin(k * 1.7 + i)
			kit.rod({ x, 0, z }, { x * 1.2, 1.1, z * 1.2 }, 0.035, "straw", true)
			kit.ball({ 0.13, 0.36, 0.13 }, { x * 1.2, 1.22, z * 1.2 }, "barley")
		end
	end
	start("CutBarley", 7, 10)
	for k = 0, 8 do
		kit.rod({ -0.8, 0.08 + k // 3 * 0.12, (k % 3 - 1) * 0.3 }, { 0.8, 0.1 + k // 3 * 0.12, (k % 3 - 1) * 0.34 }, 0.09, if k % 2 == 0 then "barley" else "straw", true)
	end
	for _, id in { "bindone", "bindtwo" } do
		for _, spot in Land.SPOTS do
			if spot.id == id then
				start("Bound", spot.at[1], spot.at[2])
				for k = -2, 2 do
					kit.add("Cylinder", { 0.16, 1.4, 0.16 }, { 0, 0.14 + 0.05 * (k % 2), k * 0.09 }, if k % 2 == 0 then "barley" else "straw", { axis = { 1, 0, 0 }, name = "After_" .. id })
				end
				kit.add("Cylinder", { 0.5, 0.1, 0.5 }, { 0, 0.17, 0 }, "bark", { axis = { 1, 0, 0 }, name = "After_" .. id })
			end
		end
	end
	start("Return", 4, 15)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -205, 0, 1, 410 }, { 205, 0, 1, 410 }, { 0, 205, 410, 1 }, { 0, -205, 410, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
