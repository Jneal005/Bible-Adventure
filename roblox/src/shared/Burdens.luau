--!strict
-- What is carried in the arms during a story's work (WorkRules.BURDENS). Drawn
-- round its own middle, in metres; +X is across the body.

local Burdens = {}

local function jar(kit: any, color: string, inside: string)
	kit.ball({ 0.3, 0.36, 0.3 }, { 0, 0, 0 }, color)
	kit.add("Cylinder", { 0.15, 0.12, 0.15 }, { 0, 0.2, 0 }, color)
	kit.add("Cylinder", { 0.13, 0.02, 0.13 }, { 0, 0.265, 0 }, inside)
end
local function bundle(kit: any, color: string, light: string)
	for k = -3, 3 do
		kit.rod({ -0.42, k % 2 * 0.07, k * 0.045 }, { 0.42, k % 2 * 0.07 + 0.02, k * 0.045 }, 0.045, if k % 2 == 0 then color else light, true)
	end
	kit.add("Block", { 0.05, 0.22, 0.38 }, { 0, 0.04, 0 }, "leather")
end

Burdens.draw = {
	roll = function(kit)
		for k = 0, 2 do
			kit.rod({ -0.24, 0.07 * (k // 2), (k % 2 - 0.5) * 0.12 }, { 0.24, 0.07 * (k // 2), (k % 2 - 0.5) * 0.12 }, 0.05, if k == 1 then "straw" else "cloth", true)
		end
	end,
	money = function(kit)
		kit.ball({ 0.26, 0.24, 0.24 }, { 0, 0, 0 }, "leather")
		kit.ball({ 0.1, 0.1, 0.1 }, { 0, 0.15, 0 }, "leather")
		for k = 0, 2 do
			kit.add("Cylinder", { 0.13, 0.03, 0.13 }, { -0.12 + k * 0.12, 0.1, 0.1 }, "silver")
		end
	end,
	meat = function(kit)
		kit.add("Cylinder", { 0.42, 0.16, 0.42 }, { 0, 0, 0 }, "straw")
		for k = 0, 4 do
			kit.ball({ 0.16, 0.1, 0.12 }, { 0.12 * math.cos(k * 1.26), 0.1, 0.12 * math.sin(k * 1.26) }, "fox")
		end
	end,
	beam = function(kit)
		kit.add("Block", { 1.9, 0.2, 0.22 }, { 0, 0, 0 }, "timber")
	end,
	peg = function(kit)
		for k = -2, 2 do
			kit.rod({ k * 0.06, -0.14, 0 }, { k * 0.065, 0.16, 0 }, 0.022, "timber", true)
		end
	end,
	pitch = function(kit)
		jar(kit, "brickWet", "pitch")
	end,
	grain = function(kit)
		kit.ball({ 0.5, 0.36, 0.34 }, { 0, 0, 0 }, "woolTan")
		kit.ball({ 0.14, 0.14, 0.14 }, { 0.26, 0.05, 0 }, "woolTan")
	end,
	fruit = function(kit)
		jar(kit, "brick", "figFruit")
	end,
	fodder = function(kit)
		bundle(kit, "barley", "grassLight")
	end,
	water = function(kit)
		jar(kit, "brick", "water")
	end,
	clay = function(kit)
		kit.ball({ 0.42, 0.3, 0.34 }, { 0, 0, 0 }, "brickWet")
	end,
	straw = function(kit)
		bundle(kit, "straw", "barley")
	end,
	brick = function(kit)
		for k = 0, 2 do
			kit.add("Block", { 0.34, 0.09, 0.34 }, { 0.01 * k, -0.1 + k * 0.1, 0 }, "brickFired")
		end
	end,
	pole = function(kit)
		for k = -1, 1 do
			kit.rod({ -1.15, k * 0.07, k % 2 * 0.08 }, { 1.15, k * 0.07, k % 2 * 0.08 }, 0.045, "wood", true)
		end
	end,
	tent = function(kit)
		kit.rod({ -0.7, 0, 0 }, { 0.7, 0, 0 }, 0.21, "tent")
		for _, side in { -1, 1 } do
			kit.add("Cylinder", { 0.46, 0.06, 0.46 }, { side * 0.4, 0, 0 }, "straw", { axis = { 1, 0, 0 } })
		end
	end,
	bread = function(kit)
		kit.add("Cylinder", { 0.5, 0.14, 0.5 }, { 0, -0.05, 0 }, "straw")
		for k = 0, 2 do
			kit.ball({ 0.38, 0.07, 0.38 }, { 0.03 * k, 0.05 + k * 0.05, 0 }, "barley")
		end
	end,
	grapes = function(kit)
		for k = 0, 6 do
			kit.ball({ 0.14, 0.14, 0.14 }, { ({ 0, -0.1, 0.1, 0, -0.06, 0.06, 0 })[k + 1], 0.1 - k // 3 * 0.1, 0.04 * (k % 2) }, "grapeFruit")
		end
		kit.ball({ 0.26, 0.05, 0.2 }, { 0, 0.2, 0 }, "vineLeaf")
	end,
	sheaf = function(kit)
		for k = -2, 2 do
			kit.rod({ -0.5, 0.05 * k, 0.03 * (k % 2) }, { 0.5, 0.07 * k, 0.03 * (k % 2) }, 0.05, if k % 2 == 0 then "barley" else "straw", true)
		end
	end,
	milk = function(kit)
		jar(kit, "brick", "white")
	end,
	skin = function(kit)
		kit.ball({ 0.6, 0.28, 0.3 }, { 0, 0, 0 }, "leather")
		kit.ball({ 0.16, 0.13, 0.13 }, { 0.34, 0.06, 0 }, "leather")
	end,
	bags = function(kit)
		for _, side in { -1, 1 } do
			kit.ball({ 0.4, 0.46, 0.3 }, { side * 0.3, -0.04, 0 }, if side > 0 then "indigo" else "woolTan")
		end
		kit.add("Block", { 0.4, 0.06, 0.26 }, { 0, 0.16, 0 }, "redPale")
	end,
	cloth = function(kit)
		for k = 0, 3 do
			kit.add("Block", { 0.62, 0.08, 0.4 }, { 0, k * 0.085 - 0.12, 0 }, ({ "red", "bluePale", "yellow", "white" })[k + 1])
		end
	end,
	bracelets = function(kit)
		kit.ball({ 0.34, 0.1, 0.3 }, { 0, 0, 0 }, "redPale")
		for k = 0, 4 do
			kit.add("Cylinder", { 0.14, 0.04, 0.14 }, { 0.09 * math.cos(k * 1.26), 0.07 + 0.02 * (k % 2), 0.09 * math.sin(k * 1.26) }, "gold")
		end
	end,
	ramskin = function(kit)
		for k = 0, 2 do
			kit.ball({ 0.66, 0.12, 0.42 }, { 0.02 * k, k * 0.09 - 0.06, 0 }, if k == 1 then "redPale" else "red")
		end
	end,
	pitcher = function(kit) -- the lamp is inside it, and does not show
		jar(kit, "brickFired", "abyss")
		kit.add("Cylinder", { 0.07, 0.56, 0.07 }, { 0.26, 0.04, 0 }, "horn", { axis = { 0.3, 0.95, 0 } })
		kit.ball({ 0.13, 0.13, 0.13 }, { 0.33, 0.3, 0 }, "horn")
	end,
	chest = function(kit)
		kit.add("Block", { 0.5, 0.28, 0.32 }, { 0, 0, 0 }, "timberDark")
		kit.add("Block", { 0.54, 0.07, 0.36 }, { 0, 0.16, 0 }, "timber")
		kit.add("Block", { 0.08, 0.12, 0.37 }, { 0, 0.07, 0 }, "gold")
	end,
	oil = function(kit)
		kit.ball({ 0.2, 0.26, 0.2 }, { 0, 0, 0 }, "brick")
		kit.add("Cylinder", { 0.08, 0.14, 0.08 }, { 0, 0.17, 0 }, "brickDark")
	end,
	torch = function(kit)
		kit.rod({ 0.1, -0.4, 0 }, { 0, 0.3, 0.1 }, 0.035, "barkDark", true)
		kit.add("Ball", { 0.2, 0.34, 0.2 }, { 0, 0.44, 0.1 }, "flame", { name = "Fire" })
	end,
	branches = function(kit)
		for k = 0, 4 do
			kit.rod({ -0.6, 0, k * 0.1 - 0.2 }, { 0.5, 0.06 * (k % 2), k * 0.1 - 0.2 }, 0.025, "barkDark", true)
			kit.ball({ 0.5, 0.2, 0.3 }, { 0.2 + 0.1 * (k % 3), 0.08, k * 0.1 - 0.2 }, if k % 2 == 0 then "leaf" else "leafDark")
		end
	end,
	-- "And they bare it between two upon a staff" (NUM 13:23). The staff runs along
	-- Z, from one shoulder to the other; Works holds it there.
	cluster = function(kit)
		kit.rod({ 0, 0, -1.6 }, { 0, 0, 1.6 }, 0.035, "wood", true)
		kit.rod({ 0, 0, 0 }, { 0.03, -0.2, 0.02 }, 0.03, "bark", true)
		kit.ball({ 0.5, 0.1, 0.44 }, { 0.06, -0.14, 0.05 }, "vineLeaf")
		for k, it in { { 0, -0.34, 0, 0.5 }, { 0.17, -0.44, 0.06, 0.36 }, { -0.17, -0.46, -0.04, 0.36 }, { 0.02, -0.58, 0.14, 0.36 }, { 0, -0.62, -0.13, 0.36 }, { 0.04, -0.8, 0.02, 0.3 }, { 0, -0.98, 0, 0.18 } } do
			kit.ball({ it[4], it[4], it[4] }, { it[1], it[2], it[3] }, if k % 3 == 2 then "indigo" else "grapeFruit")
		end
	end,
	wood = function(kit)
		for k = 0, 5 do
			kit.rod({ -0.45, k // 3 * 0.12, (k % 3 - 1) * 0.12 }, { 0.45, k // 3 * 0.12, (k % 3 - 1) * 0.12 }, 0.06, if k % 2 == 0 then "timber" else "bark", true)
		end
	end,
	stone = function(kit)
		kit.ball({ 0.46, 0.34, 0.38 }, { 0, 0, 0 }, "rock")
		kit.ball({ 0.3, 0.24, 0.3 }, { 0.1, 0.08, 0.03 }, "rockDark")
	end,
	slime = function(kit)
		jar(kit, "woolDark", "pitch")
	end,
} :: { [string]: (any) -> () }

return Burdens
