--!strict
-- The hill country the twelve men searched (NUM 13:17-25): vines, figs, corn and
-- oaks, the brook of Eshcol in the east, and walled Hebron on its height in the
-- west. Forty days of walking are drawn as one land; the plan is Creative
-- reconstruction, the terraces, walls and crops Historical context. Pure, in
-- metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Eshcol"
Land.ORIGIN = { 1300, 6100 }
Land.GROUND = 100
Land.BLOCKS = 16
Land.WATER = true
Land.HEBRON = { -60, -30 }
Land.GATE = { -55, -30 }
Land.WATCH = { -27, -10 } -- the great rock the town can be watched from
Land.CLUSTER = { 70, -10 }
Land.MEET = { 2, 47 }
Land.FORD = -10 -- where the brook is shallow
local KNOLL = { 12, -40 }

-- Tall grass on the way to the town, and the men who watch its fields.
local GRASS = { { 2, 4, 4 }, { -7, 1, 3.6 }, { -14, 5, 3.8 }, { -20, 0, 3.4 }, { -25, -6, 4 } }
Land.RAID = {
	who = "CanaanMan",
	cover = GRASS,
	walls = { { -29, -11.6, 2 } },
	safe = { { 10, 8 }, { 2, 4 }, { -7, 1 }, { -14, 5 }, { -20, 0 }, { -25, -6 } },
	creep = {
		{ at = { -4, -10 }, path = { { -4, -10 }, { -4, 12 } } },
		{ at = { -18, 12 }, path = { { -18, 12 }, { -18, -9 } } },
		{ at = { -38, -24 }, path = { { -38, -24 }, { -37, -14 } } },
	},
	free = {},
	toward = { -55, -30 },
} :: any

Land.PLACES = {
	eshsouth = { at = { 4, 56 }, face = { 4, 30 } },
	eshedge = { at = { 11, 9 }, face = { -20, -4 } },
	eshvine = { at = { 64, -5 }, face = { 70, -10 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function brook(z: number): number
	return 50 + 3 * math.sin(z * 0.06)
end
Land.brook = brook

function Land.height(x: number, z: number): number
	local land = 2.4 + 0.6 * math.sin(x * 0.06 + 1) * math.cos(z * 0.07) + 0.2 * math.sin(x * 0.2 + z * 0.15)
	land += 4.4 * smooth((34 - apart(x, z, Land.HEBRON)) / 13) -- Hebron stands high
	land += 3.4 * smooth((15 - apart(x, z, KNOLL)) / 11)
	land += 2.6 * smooth((z - 24) / 16) * smooth((46 - x) / 10) -- the hills they came down from
	local terraces = smooth((x - 60) / 4) * 0.9 + smooth((x - 73) / 2) * 1.1 + smooth((x - 80) / 2) * 1.3
	land += terraces + 2 * smooth((x - 88) / 10)
	if apart(x, z, Land.HEBRON) < 22 then -- level under the walls
		land = land + (6.8 - land) * smooth((22 - apart(x, z, Land.HEBRON)) / 3)
	end
	local bed = if math.abs(z - Land.FORD) < 9 then -0.22 else -0.6
	land += (bed - land) * smooth((6 - math.abs(x - brook(z))) / 3.4)
	return math.min(land, 14)
end
function Land.kind(x: number, z: number, _: number): string
	if math.abs(x - brook(z)) < 4.4 then
		return "Sand"
	elseif math.abs(x - 27) < 11 and math.abs(z - 12) < 10 then
		return "Ground"
	elseif x > 60 then
		return "Ground"
	end
	return if apart(x, z, Land.HEBRON) < 23 then "Ground" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "eshland", group = "esheasy", at = { 20, 4.4 }, object = "A field of barley", action = "Run the ears through your hand", hold = 0.8, reach = 3.4, sound = "rustle", says = line("The ears are full and heavy. This is a good land.") },
	{ id = "eshsoil", group = "esheasy", at = { 33, 19 }, object = "Dug earth, between the rows", action = "Take up a handful", hold = 0.8, reach = 3, sound = "dig", says = line("Dark and damp, and it holds together in your fist. Fat, not lean.") },
	{ id = "eshwood", group = "esheasy", at = { -16, 35 }, object = "An old oak", action = "Put your hand on the trunk", hold = 0.8, reach = 3.6, sound = "tap", says = line("Three men could not reach round it. There is wood here.") },
	{ id = "eshmany", group = "esheasy", at = { KNOLL[1], KNOLL[2] - 2 }, object = "The land to the north, from the top of a hill", action = "Count the smoke of the villages", hold = 1.4, reach = 3.6, says = line("You count smoke until you lose your place. They are many, not few.") },
	{ id = "eshwalls", group = "eshhard", at = { -26.6, -13.4 }, object = "The town on the height", action = "Look at its walls", hold = 1.2, reach = 2.6, says = line("No tents. Stone below, brick above, and towers. It is a strong hold.") },
	{ id = "eshanak", group = "eshhard", at = { -26.4, -8.4 }, object = "Three men, before the gate", action = "Watch them", hold = 1.6, reach = 2.6, says = line("The guards beside them come up to their ribs. You look twice, to be sure.") },
	{ id = "eshpomegranate", group = "eshfruit", at = { 66, 3.4 }, object = "Pomegranates, split with ripeness", action = "Pick some", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "eshfig", group = "eshfruit", at = { 65, 12.4 }, object = "Figs, soft and dark", action = "Pick some", hold = 0.6, reach = 3, sound = "rustle" },
	{ id = "eshcluster", group = "eshbearing", at = { Land.CLUSTER[1] - 1.4, Land.CLUSTER[2] }, object = "One cluster of grapes, as long as your arm", action = "Cut the branch, and take one end of the staff", hold = 0.8, gives = "cluster", reach = 3.2, sound = "groan", sends = { cue = "hide", set = "eshcol_cluster" } },
	{ id = "eshset", group = "eshbearing", at = Land.MEET, object = "The others, waiting with the fruit", action = "Set the staff down, gently", hold = 0.6, takes = "cluster", reach = 4, sound = "rustle" },
} :: { any }

-- A vine trained up two props, as they are still grown on those hills.
local function vine(kit: any, seed: number, s: number)
	kit.chain({ { 0, 0, 0 }, { 0.12, 0.5, 0.1 }, { -0.05, 1.1, 0 } }, 0.07, { "barkDark" })
	for _, side in { -1, 1 } do
		kit.rod({ side * 0.9, 0, 0.1 }, { side * 0.8, 1.35, 0 }, 0.035, "wood", true)
	end
	for k = 0, 5 do
		local u = kit.uneven(seed * 7 + k)
		kit.ball({ 0.85 * s, 0.4, 0.8 }, { (k - 2.5) * 0.36, 1.25 + 0.12 * u, 0.2 * kit.uneven(k + seed) }, if k % 2 == 0 then "vineLeaf" else "leaf")
	end
	for k = 0, 1 do
		local x = (k - 0.5) * 0.9
		kit.ball({ 0.26, 0.28, 0.24 }, { x, 0.95, 0.24 }, "grapeFruit")
		kit.ball({ 0.18, 0.24, 0.17 }, { x, 0.78, 0.24 }, if seed % 2 == 0 then "indigo" else "grapeFruit")
	end
end
local function house(kit: any, x: number, y: number, z: number, w: number, color: string)
	kit.add("Block", { w, 2.6, w * 0.8 }, { x, y + 1.3, z }, color)
	kit.add("Block", { w + 0.3, 0.3, w * 0.8 + 0.3 }, { x, y + 2.7, z }, "roofTan")
	kit.add("Block", { 0.9, 1.5, 0.1 }, { x, y + 0.75, z + w * 0.4 + 0.02 }, "timberDark")
end

-- The cluster on its staff, the ends laid in two forked props.
function Land.hung(kit: any, z: number)
	for _, side in { -1, 1 } do
		kit.rod({ side * 1.2 - 0.25, 0, z }, { side * 1.2 + 0.08, 1.7, z }, 0.05, "wood", true)
		kit.rod({ side * 1.2 + 0.25, 0, z }, { side * 1.2 - 0.08, 1.7, z }, 0.05, "wood", true)
	end
	kit.rod({ -1.6, 1.58, z }, { 1.6, 1.58, z }, 0.045, "bark", true)
	kit.ball({ 0.9, 0.24, 0.6 }, { 0, 1.46, z }, "vineLeaf")
	for row = 0, 4 do
		local n, r = ({ 7, 8, 6, 4, 1 })[row + 1], ({ 0.32, 0.36, 0.28, 0.16, 0 })[row + 1]
		for k = 1, n do
			local a = k * math.pi * 2 / n + row
			kit.ball({ 0.28, 0.28, 0.28 }, { math.cos(a) * r, 1.24 - row * 0.2, z + math.sin(a) * r }, if (k + row) % 3 == 0 then "indigo" else "grapeFruit")
		end
	end
end

Land.SETS = {
	-- The one cluster, still on its branch, then cut and hung on a staff.
	cluster = { at = Land.CLUSTER, draw = function(kit: any)
		for _, side in { -1, 1 } do
			kit.rod({ side * 1.5, 0, 0 }, { side * 1.35, 1.7, 0 }, 0.06, "wood", true)
		end
		kit.rod({ -1.7, 1.66, 0 }, { 1.7, 1.66, 0 }, 0.05, "barkDark", true)
		for k = 0, 8 do
			kit.ball({ 0.8, 0.36, 0.8 }, { (k - 4) * 0.4, 1.86 + 0.1 * kit.uneven(k), 0.2 * kit.uneven(k + 4) }, if k % 2 == 0 then "vineLeaf" else "leafLight")
		end
		for row = 0, 5 do
			local n = ({ 7, 8, 7, 5, 3, 1 })[row + 1]
			local r = ({ 0.34, 0.4, 0.34, 0.24, 0.12, 0 })[row + 1]
			for k = 1, n do
				local a = k * math.pi * 2 / n + row
				kit.ball({ 0.3, 0.3, 0.3 }, { math.cos(a) * r, 1.42 - row * 0.21, math.sin(a) * r }, if (k + row) % 3 == 0 then "indigo" else "grapeFruit")
			end
		end
	end },
	-- What the twelve bring together at the meeting place.
	gathered = { at = { Land.MEET[1] + 2.6, Land.MEET[2] + 0.6 }, draw = function(kit: any)
		kit.add("Block", { 2.4, 0.04, 1.6 }, { 0, 0.04, 0 }, "redPale")
		for k = 0, 13 do
			local a, out = k * 2.4, 0.16 * math.sqrt(k)
			kit.ball({ 0.22, 0.22, 0.22 }, { -0.5 + math.cos(a) * out, 0.15, math.sin(a) * out }, if k % 4 == 0 then "red" else "pomegranateFruit")
			kit.ball({ 0.16, 0.19, 0.16 }, { 0.6 + math.cos(a) * out, 0.14, math.sin(a) * out }, "figFruit")
		end
		local first = #kit.specs + 1
		Land.hung(kit, -1.4)
		for k = first, #kit.specs do
			kit.specs[k].name = "After_eshset"
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end

	start("Hebron", Land.HEBRON[1], Land.HEBRON[2])
	Camp.town(kit, 36, 7.4, 4)
	for k = -4, 4 do -- great field stones under the brick
		for j = 0, 1 do
			if math.abs(k * 3.9) > 2.4 then
				kit.ball({ 1.4, 1.5, 3.9 }, { 0.9, 0.5 + j * 1.1, k * 3.9 + j * 0.8 }, if (k + j) % 2 == 0 then "stone" else "stoneDark")
			end
		end
	end
	start("WatchRock", -29, -11.6, 0.3)
	for i, it in { { 0, 1.2, 0, 3.6, 3, 3 }, { 1.2, 0.7, 2, 2.2, 1.8, 2 }, { -0.6, 0.6, -2, 2.4, 1.7, 2 } } do
		kit.ball({ it[4], it[5], it[6] }, { it[1], it[2], it[3] }, if i % 2 == 0 then "rock" else "rockDark", { collide = true })
	end

	for i, patch in GRASS do -- tall enough to hide in
		local count = math.floor(patch[3] * 8)
		for k = 1, count do
			local a, out = k * 2.4, patch[3] * math.sqrt(k / count) * 0.96
			start(EdenPlants.SOFT, patch[1] + math.cos(a) * out, patch[2] + math.sin(a) * out)
			for j = 1, 4 do
				local b = j * 1.6 + k + i
				local tall = 1.25 + 0.2 * kit.uneven(k * 7 + j + i * 31)
				kit.add("Ball", { 0.15, tall, 0.15 }, { math.cos(b) * 0.24, tall * 0.46, math.sin(b) * 0.24 }, if j % 3 == 0 then "grass" elseif j % 3 == 1 then "barleyGreen" else "grassLight")
			end
		end
	end

	for row = 0, 9 do -- barley
		for k = 0, 11 do
			start(EdenPlants.SOFT, 17.6 + row * 1.7, 5.6 + k * 1.05 + 0.2 * kit.uneven(row + k * 3))
			for j = 0, 2 do
				kit.rod({ j * 0.24 - 0.24, 0, 0 }, { j * 0.26 - 0.2, 0.75, 0.06 }, 0.02, "straw", true)
				kit.ball({ 0.09, 0.3, 0.09 }, { j * 0.26 - 0.2, 0.88, 0.07 }, "barley")
			end
		end
	end
	for k = 0, 6 do -- and earth just dug
		start("Furrow", 35.4 + k % 2 * 0.2, 14 + k * 1.5)
		kit.ball({ 4.4, 0.36, 0.8 }, { 0, 0.02, 0 }, if k % 2 == 0 then "soilWet" else "soil")
	end

	-- The vineyards of Eshcol, terrace over terrace.
	for _, it in { { 60.4, 0.8 }, { 72.6, 0.9 }, { 79.6, 1 } } do
		for k = 0, 22 do
			local z = -52 + k * 4.6
			if not (it[1] < 62 and math.abs(z + 8) < 4.6) then -- the way up from the ford
				start("Terrace", it[1], z, 0.2)
				kit.ball({ 0.9, it[2] + 0.5, 2.6 }, { 0, 0.3, -1.1 }, if k % 2 == 0 then "stone" else "rock", { collide = it[1] < 70 })
				kit.ball({ 0.8, it[2] + 0.3, 2.5 }, { 0.1, 0.26, 1.2 }, if k % 2 == 0 then "stoneDark" else "stone", { collide = it[1] < 70 })
			end
		end
	end
	for row, x in { 68, 76.4, 83 } do
		for k = 0, 17 do
			local z = -50 + k * 5
			if not (row == 1 and (math.abs(z + 10) < 4 or (z > 0 and z < 18))) then
				start("Vines" .. k % 4, x, z)
				vine(kit, k + row * 5, 1)
			end
		end
	end
	for i, it in { { 67.6, 3.4, "pomegranate" }, { 69.6, 6.4, "pomegranate" }, { 66.8, 13.6, "fig" }, { 70, 16, "fig" }, { 40, -30, "olive" }, { 34, -40, "olive" }, { 42, -44, "olive" }, { 28, -26, "olive" }, { 40, 32, "almond" }, { -6, -24, "olive" }, { -12, -34, "olive" }, { 30, 36, "carob" }, { -42, 12, "olive" }, { -50, 4, "almond" }, { 16, 26, "fig" } } :: { any } do
		start("Trees" .. i % 4, it[1], it[2], 0.1)
		EdenPlants.draw[it[3]](kit, 1.15 + 0.15 * kit.uneven(i), i)
	end
	for i, at in { { -19, 36.6 }, { -28, 30 }, { -30, 42 }, { -40, 34 }, { -46, 46 }, { -10, 52 }, { -24, 54 }, { -56, 38 } } do -- an oak wood
		start("Oaks" .. i % 3, at[1], at[2], 0.1)
		Camp.greatTree(kit, 0.95 + 0.2 * kit.uneven(i), i)
	end
	for i = 0, 24 do
		local z = -66 + i * 5.6
		if math.abs(z - Land.FORD) > 6 then
			start(EdenPlants.SOFT, brook(z) + (if i % 2 == 0 then 4 else -4), z)
			for k = 0, 3 do
				kit.rod({ k * 0.2, -0.3, 0 }, { k * 0.26, 1.5 + 0.3 * kit.uneven(i + k), 0 }, 0.03, "reed", true)
			end
		end
	end
	for k = 0, 8 do -- stones of the ford
		start("Ford", brook(Land.FORD) - 4.4 + k * 1.1, Land.FORD + 2.6 + 0.5 * kit.uneven(k), 0.1)
		kit.ball({ 0.9, 0.5, 0.8 }, { 0, 0.14, 0 }, if k % 2 == 0 then "rock" else "stoneDark")
	end

	-- Villages to the north, each with its smoke.
	for i, at in { { -22, -82 }, { 4, -90 }, { 22, -80 }, { 46, -88 }, { 70, -80 }, { -4, -74 } } do
		start("Village" .. i, at[1], at[2], 0.2)
		for k = 0, 5 do
			house(kit, (k % 3 - 1) * 4.6 + kit.uneven(i + k), 0, (k // 3) * 4.4, 3 + 0.6 * kit.uneven(k + i * 3), ({ "plaster", "brick", "brickDark" })[(k + i) % 3 + 1])
		end
		for k = 0, 4 do
			local size = 0.7 + k * 0.5
			kit.add("Ball", { size, size, size }, { 1 + k * 0.4, 4 + k * 1.3, 1 }, "smoke", { name = "HazeSmoke" })
		end
	end

	for i = 1, 150 do
		local a, out = i * 2.4, 8 + 76 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if math.abs(x - brook(z)) > 6 and x < 60 and not (math.abs(x - 27) < 12 and math.abs(z - 12) < 11) and apart(x, z, Land.HEBRON) > 22 then
			start(EdenPlants.SOFT, x, z)
			if i % 9 == 0 then
				kit.ball({ 0.8, 0.5, 0.7 }, { 0, 0.1, 0 }, "stone")
			else
				for k = 1, 3 do
					local b = k * 2 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.16, 0.26, math.sin(b) * 0.16 }, 0.021, if i % 3 == 0 then "grassLight" else "grass", true)
				end
				if i % 4 == 0 then
					kit.ball({ 0.13, 0.1, 0.13 }, { 0.1, 0.3, 0.08 }, ({ "red", "yellow", "white" })[i % 3 + 1])
				end
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local GREEN = { "leafDark", "grass" }
	kit.mountain(-40, 0, -160, 120, 30, 3, GREEN)
	kit.mountain(60, 0, -165, 130, 36, 6, GREEN)
	kit.mountain(160, 0, -20, 90, 34, 9, GREEN)
	kit.mountain(155, 0, 80, 90, 26, 12, GREEN)
	kit.mountain(0, 0, 150, 130, 34, 15, GREEN)
	kit.mountain(-160, 0, 10, 100, 34, 18, GREEN)

	start("Return", 14, 58)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 88, 0, 1, 190 }, { 0, 66, 190, 1 }, { 0, -62, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
