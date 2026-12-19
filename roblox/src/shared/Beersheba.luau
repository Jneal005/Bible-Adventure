--!strict
-- Beer-sheba, where Abraham dwelt (GEN 22:19) and Isaac after him (GEN 26:23,
-- 28:10): tents on a dry plain by a well, with the grove of GEN 21:33. What it
-- looked like is Creative reconstruction from the period guide. Pure, in metres;
-- +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Beersheba"
Land.ORIGIN = { 2100, 2900 }
Land.GROUND = 92
Land.CAMP = { -8, -6 }
Land.HEARTH = { -8, 0 }
Land.WELL = { 26, 14 }
Land.FOLD = { 24, -20 }
Land.ALONE = { -34, 22 } -- where Abraham stands by himself at night
Land.YARD = { 6, 8 } -- where the donkey is loaded

Land.PLACES = {
	beerfeast = { at = { -2, 6 }, face = { -8, -1 } },
	beernight = { at = { -16, 12 }, face = { -34, 22 } },
	beerfield = { at = { 58, -44 }, face = { 48, -18 } },
	beertent = { at = { -2, -2 }, face = { -8, -6 } },
	beereast = { at = { 40, 34 }, face = { 28, 16 } },
	beerhome = { at = { 30, 4 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local land = 2 + 0.5 * math.sin(x * 0.06 + 2) * math.cos(z * 0.08) + 0.12 * math.sin(x * 0.27 + z * 0.22)
	for _, flat in { { Land.CAMP, 20 }, { Land.WELL, 9 }, { Land.FOLD, 8 } } do
		local at, r = flat[1] :: any, flat[2] :: any
		land += (2 - land) * smooth((r + 6 - apart(x, z, at)) / 6)
	end
	land += (3.4 - land) * smooth((10 - apart(x, z, Land.ALONE)) / 8)
	-- A dry valley to the south, and low bare hills all round.
	land -= 1.6 * smooth((5 - math.abs(z - 44 - 5 * math.sin(x * 0.05))) / 5)
	return math.min(land + smooth((math.sqrt(x * x + z * z) - 62) / 26) * (5 + 2 * math.sin(x * 0.07 + z * 0.05)), 12)
end
function Land.kind(x: number, z: number, _: number): string
	if apart(x, z, { 47, -16 }) < 17 + 2 * math.sin(x * 0.4) then -- the field of GEN 24:63
		return "LeafyGrass"
	end
	local patch = math.sin(x * 0.11 + 1) * math.sin(z * 0.09 + 2)
	return if apart(x, z, Land.WELL) > 8 and apart(x, z, Land.WELL) < 17 + 2 * math.sin(x * 0.6) or patch > 0.62 then "LeafyGrass" else "Mud"
end

local ADDED = "Gameplay addition"
local PERIOD = "Historical context"
Land.SPOTS = {
	-- The feast (added): bread, milk and fruit, carried to the mats.
	{ id = "takebread", group = "feast", at = { -13, 3.4 }, object = "Flat bread", action = "Take the basket", gives = "bread" },
	{ id = "takemilk", group = "feast", at = { -1.4, -3.4 }, object = "Goats' milk", action = "Take the jar", gives = "milk", says = { text = "Goats' milk, shaken in a skin until it thickens.", label = PERIOD } },
	{ id = "takefruit", group = "feast", at = { -15.6, -3 }, object = "Dried figs", action = "Take the jar", gives = "fruit" },
	{ id = "laybread", group = "feast", at = { -10.6, 4.6 }, object = "Feast mat", action = "Set down the bread", takes = "bread", reach = 3, sound = "rustle" },
	{ id = "laymilk", group = "feast", at = { -8, 5.4 }, object = "Feast mat", action = "Set down the milk", takes = "milk", reach = 3 },
	{ id = "layfruit", group = "feast", at = { -5.4, 4.6 }, object = "Feast mat", action = "Set down the figs", takes = "fruit", reach = 3 },
	{ id = "newlamb", group = "lambs", at = { 20, -11.6 }, object = "New lamb", action = "Show him the lamb", hold = 1, reach = 3.6, sound = "bleat", says = { text = "He puts out one finger. The lamb sneezes.", label = ADDED } },
	{ id = "beerdraw", group = "beerwell", at = { 26, 16.2 }, object = "Well", action = "Draw water", hold = 1, gives = "water", reach = 3 },
	{ id = "beerpour", group = "beerwell", at = { 30.4, 15.4 }, object = "Trough", action = "Pour it in", takes = "water", reach = 3, says = { text = "He carried half of it himself this time.", label = ADDED } },
	-- Early in the morning (GEN 22:3).
	{ id = "takeskin", group = "leave", at = { 26, 16.4 }, object = "Well", action = "Fill a water skin", hold = 1, gives = "skin", reach = 3 },
	{ id = "loadskin", group = "leave", at = { 5, 9 }, object = "Donkey", action = "Hang it on the saddle", takes = "skin", reach = 3 },
	{ id = "takewood", group = "leave", at = { 9.6, 4 }, object = "Split wood", action = "Take it up", gives = "wood", after = "loadskin" },
	{ id = "loadwood", group = "leave", at = { 5, 9.2 }, object = "Donkey", action = "Tie on the wood", takes = "wood", hold = 0.8, reach = 3, after = "loadskin", sound = "rustle", sends = { cue = "change", id = "donkey1", who = "donkeywood" } },
	-- Ten camels and their loads (GEN 24:10). Four are the player's to load.
	{ id = "kneel1", group = "camels", at = { 7, 11.6 }, object = "Old grey camel", action = "Make it kneel", hold = 0.6, reach = 3.2, sends = { cue = "change", id = "camel01", who = "camelkneel" }, says = { text = "Down it goes, front knees first. It has done this all its life.", label = ADDED } },
	{ id = "kneel2", group = "camels", at = { 11, 11.6 }, object = "Noisy camel", action = "Make it kneel", hold = 0.6, strokes = 2, reach = 3.2, sends = { cue = "change", id = "camel02", who = "camelkneel" }, says = { text = "It complains the whole way down, loudly.", label = ADDED } },
	{ id = "kneel3", group = "camels", at = { 15, 11.6 }, object = "Stubborn camel", action = "Make it kneel", hold = 0.6, strokes = 4, reach = 3.2, sends = { cue = "change", id = "camel03", who = "camelkneel" }, says = { text = "It looked away as if it had thought of it by itself.", label = ADDED } },
	{ id = "kneel4", group = "camels", at = { 19, 11.6 }, object = "Young camel", action = "Make it kneel", hold = 0.6, reach = 3.2, sends = { cue = "change", id = "camel04", who = "camelkneel" }, says = { text = "It tries to eat your scarf.", label = ADDED } },
	{ id = "takebags", group = "camels", at = { 4, 4.6 }, object = "Saddle bags", action = "Take them up", gives = "bags" },
	{ id = "takeskins", group = "camels", at = { 6, 4.2 }, object = "Water skins", action = "Take one up", gives = "skin" },
	{ id = "takecloths", group = "camels", at = { 8, 4.6 }, object = "Fine cloth", action = "Take a bundle", gives = "cloth" },
	{ id = "takechest", group = "camels", at = { 10, 4.2 }, object = "Small chest", action = "Take it up", gives = "chest" },
	{ id = "pack1", group = "camels", at = { 7, 11.7 }, object = "Old grey camel", action = "Tie on the saddle bags", takes = "bags", hold = 0.6, reach = 3.2, after = "kneel1", sound = "rustle", sends = { cue = "change", id = "camel01", who = "camelkneelload" } },
	{ id = "pack2", group = "camels", at = { 11, 11.7 }, object = "Noisy camel", action = "Tie on the water skins", takes = "skin", hold = 0.6, reach = 3.2, after = "kneel2", sound = "rustle", sends = { cue = "change", id = "camel02", who = "camelkneelload" } },
	{ id = "pack3", group = "camels", at = { 15, 11.7 }, object = "Stubborn camel", action = "Tie on the cloth", takes = "cloth", hold = 0.6, reach = 3.2, after = "kneel3", sound = "rustle", sends = { cue = "change", id = "camel03", who = "camelkneelload" } },
	{ id = "pack4", group = "camels", at = { 19, 11.7 }, object = "Young camel", action = "Tie on the chest", takes = "chest", hold = 0.6, reach = 3.2, after = "kneel4", sound = "rustle", sends = { cue = "change", id = "camel04", who = "camelkneelload" } },
	{ id = "unload1", group = "unload", at = { 2.4, 4 }, object = "Camel", action = "Take off its load", hold = 0.8, reach = 3.2, sound = "rustle", sends = { cue = "change", id = "camel02", who = "camelkneel" } },
	{ id = "unload2", group = "unload", at = { 7, 5 }, object = "Camel", action = "Take off its load", hold = 0.8, reach = 3.2, sound = "rustle", sends = { cue = "change", id = "camel03", who = "camelkneel" } },
	-- Isaac's camp (GEN 25 and 27).
	{ id = "flockdraw", group = "beerflock", at = { 26, 16.2 }, object = "Well", action = "Draw water", hold = 1, gives = "water", reach = 3 },
	{ id = "flockpour", group = "beerflock", at = { 30.4, 15.4 }, object = "Trough", action = "Pour it in", takes = "water", strokes = 1, reach = 3, says = { text = "Ten noses in the water at once.", label = ADDED } },
	{ id = "firewood", group = "firewood", at = { 9.6, 4 }, object = "Split wood", action = "Take an armful", gives = "wood" },
	{ id = "feedfire", group = "firewood", at = { -7, 1.2 }, object = "Cooking fire", action = "Feed the fire", takes = "wood", hold = 0.6, reach = 3, says = { text = "Red lentils, onions and cumin. It has been on the fire since noon.", label = ADDED } },
	{ id = "countgoats", group = "counting", at = { 46, -15 }, object = "Goats", action = "Count them", hold = 1, reach = 5, says = { text = "There should be four. You count again. Two young goats are gone.", label = ADDED } },
	{ id = "covercoals", group = "quiet", at = { -8, 1 }, object = "Fire", action = "Cover the coals", hold = 1, reach = 3, sound = "dig" },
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
local TENTS = { { -8, -8, 1 }, { -17, -9, 4 }, { 1, -9, 5 }, { -22, 0, 2 }, { 12, -4, 6 } }

Land.SETS = {
	tents = { at = { 0, 0 }, draw = function(kit: any)
		for _, at in TENTS do
			moved(kit, at[1], at[2], false, function()
				Camp.tent(kit, at[3])
			end)
		end
	end },
	fire = { at = Land.HEARTH, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
	feast = { at = { -8, 5 }, draw = function(kit: any)
		for k = -1, 1 do
			kit.add("Block", { 2.4, 0.04, 1.5 }, { k * 2.6, 0.04, -0.1 * math.abs(k) }, ({ "redPale", "indigo", "yellow" })[k + 2])
			kit.add("Block", { 2.1, 0.05, 0.16 }, { k * 2.6, 0.045, 0.4 }, "cloth")
		end
	end },
	loads = { at = { 7, 3.6 }, draw = function(kit: any) -- "all the goods of his master were in his hand" (GEN 24:10)
		for k = 0, 2 do
			kit.ball({ 0.6, 0.6, 0.5 }, { -3.2 + k * 0.5, 0.26, 0.5 - k % 2 * 0.4 }, if k % 2 == 0 then "indigo" else "woolTan")
			kit.ball({ 0.6, 0.3, 0.34 }, { -1.4 + k * 0.4, 0.16 + k % 2 * 0.2, 0.1 }, "leather")
		end
		for k = 0, 4 do
			kit.add("Block", { 0.8, 0.1, 0.5 }, { 1, 0.08 + k * 0.1, 0.5 }, ({ "red", "bluePale", "yellow", "white", "indigo" })[k + 1])
		end
		kit.add("Block", { 0.6, 0.36, 0.4 }, { 3, 0.18, 0.2 }, "timberDark")
		kit.add("Block", { 0.64, 0.08, 0.44 }, { 3, 0.4, 0.2 }, "timber")
		kit.add("Block", { 0.1, 0.16, 0.46 }, { 3, 0.3, 0.2 }, "gold")
	end },
	pottage = { at = Land.HEARTH, draw = function(kit: any)
		kit.ball({ 0.8, 0.62, 0.8 }, { 0, 0.72, 0 }, "brickDark")
		kit.add("Cylinder", { 0.7, 0.16, 0.7 }, { 0, 0.98, 0 }, "brickDark")
		kit.add("Cylinder", { 0.6, 0.02, 0.6 }, { 0, 1.07, 0 }, "red")
	end }, -- "that same red pottage" (GEN 25:30)
	cooking = { at = Land.HEARTH, draw = function(kit: any)
		Camp.hearth(kit, true)
		kit.ball({ 0.8, 0.62, 0.8 }, { 0, 0.72, 0 }, "brickDark")
		kit.add("Cylinder", { 0.7, 0.16, 0.7 }, { 0, 0.98, 0 }, "brickDark")
		kit.add("Cylinder", { 0.6, 0.02, 0.6 }, { 0, 1.07, 0 }, "red")
	end },
	wood = { at = { 10, 3.4 }, draw = function(kit: any) -- "and clave the wood" (GEN 22:3)
		for k = 0, 11 do
			local row = k // 4
			kit.rod({ -0.55, 0.1 + row * 0.17, (k % 4) * 0.2 - 0.3 }, { 0.55, 0.1 + row * 0.17, (k % 4) * 0.2 - 0.3 + 0.03 * kit.uneven(k) }, 0.085, if k % 3 == 0 then "timber" elseif k % 3 == 1 then "bark" else "barkDark", true)
		end
		kit.add("Cylinder", { 0.62, 0.5, 0.62 }, { 1.5, 0.25, 0.3 }, "bark")
		kit.add("Cylinder", { 0.52, 0.02, 0.52 }, { 1.5, 0.51, 0.3 }, "timber")
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	Camp.trough(kit, 4.4, 0, 2.8)
	start("Cold", Land.HEARTH[1], Land.HEARTH[2])
	Camp.hearth(kit, false)
	Camp.quern(kit, 2.6, 0.6)
	start("Fold", Land.FOLD[1], Land.FOLD[2])
	Camp.fold(kit, 5)
	start("Stores", -13, 2.6)
	for k = 0, 3 do -- an oven of clay, and baskets of bread
		kit.ball({ 1.1 - k * 0.14, 0.5, 1.1 - k * 0.14 }, { -0.9, 0.16 + k * 0.2, 0 }, if k % 2 == 0 then "brick" else "brickDark")
	end
	kit.add("Cylinder", { 0.7, 0.18, 0.7 }, { 0.2, 0.1, 0.3 }, "straw")
	kit.ball({ 0.5, 0.16, 0.5 }, { 0.2, 0.2, 0.3 }, "barley")
	start("Jars", -1.4, -4.2)
	Camp.jar(kit, 0, 0, 1)
	Camp.jar(kit, 0.6, 0.2, 0.8)
	start("Figs", -15.6, -3.8)
	Camp.jar(kit, 0, 0, 0.9)
	Camp.sack(kit, -0.7, 0.1, "woolTan")
	for _, spot in Land.SPOTS do -- what the player sets out
		if string.find(spot.id, "^lay") then
			start("Feast", spot.at[1], spot.at[2] + 0.2)
			local first = #kit.specs + 1
			kit.add("Cylinder", { 0.6, 0.1, 0.6 }, { 0, 0.12, 0 }, "straw")
			for k = 0, 3 do
				if spot.id == "laymilk" then
					kit.ball({ 0.2, 0.16, 0.2 }, { k * 0.22 - 0.33, 0.2, 0 }, "brick")
					kit.add("Cylinder", { 0.14, 0.02, 0.14 }, { k * 0.22 - 0.33, 0.275, 0 }, "white")
				else
					local a = k * 1.6
					kit.ball(if spot.id == "laybread" then { 0.36, 0.08, 0.36 } else { 0.14, 0.13, 0.14 }, { math.cos(a) * 0.14, 0.2 + k * 0.03, math.sin(a) * 0.14 }, if spot.id == "laybread" then "barley" else "figFruit")
				end
			end
			for k = first, #kit.specs do
				kit.specs[k].name = "After_" .. spot.id
			end
		end
	end

	for i, at in { { -30, -24 }, { -38, -18 }, { -34, -32 }, { -44, -27 }, { -26, -36 }, { -46, -38 } } do -- the grove
		start("Grove" .. i % 3, at[1], at[2], 0.1)
		Camp.tamarisk(kit, 1 + 0.12 * kit.uneven(i), i)
	end
	for i, at in { { 40, 30 }, { 50, -34 }, { -14, 40 }, { 18, 50 }, { -50, 8 } } do
		start("Trees" .. i % 2, at[1], at[2], 0.1)
		if i % 2 == 0 then
			Camp.tamarisk(kit, 0.9, i + 9)
		else
			EdenPlants.draw.carob(kit, 1.05, i)
		end
	end
	for i = 1, 190 do
		local a, out = i * 2.4, 9 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if apart(x, z, Land.CAMP) > 18 and apart(x, z, Land.WELL) > 7 and apart(x, z, Land.FOLD) > 8 and apart(x, z, Land.YARD) > 6 then
			if i % 8 == 0 then
				start("Rocks" .. i % 5, x, z, 0.15)
				local w = 0.7 + 0.8 * math.abs(kit.uneven(i))
				kit.add("Ball", { w, w * 0.6, w * 0.8 }, { 0, 0.12, 0 }, if i % 16 == 0 then "stone" else "stoneDark", { collide = w > 1.2 })
			else
				start(EdenPlants.SOFT, x, z)
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.22, 0.28 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.22 }, 0.021, if i % 3 == 0 then "thornLight" elseif i % 3 == 1 then "straw" else "grass", true)
				end
			end
		end
	end

	start("Return", 4, 12)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -72, 0, 1, 184 }, { 72, 0, 1, 184 }, { 0, 72, 160, 1 }, { 0, -72, 160, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
