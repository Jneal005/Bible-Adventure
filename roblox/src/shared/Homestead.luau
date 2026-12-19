--!strict
-- Where the first family lives after GEN 3, and the ground of GEN 4:1-15: a
-- shelter, a tilled field, a fold and rocky pasture with a spring. GEN 4:2 names
-- the flock and the tilled ground; the rest is Creative reconstruction. Pure, in
-- metres from the shelter's yard; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Homestead"
Land.ORIGIN = { 1300, 600 }
Land.GROUND = 78
Land.WATER = true
Land.HUT = { -6, 0 } -- its doorway looks east, over the field to the pasture
Land.DOOR = { -3.1, 0 }
Land.FIRE = { 1, 5 }
Land.FIELD = { 16, 10 }
Land.FOLD = { -12, 20 }
Land.SPRING = { 10, -34 }
Land.PASTURE = { 30, -26 }
Land.ROCKS = { 46, -38 }
Land.ABELS = { 40, -4 } -- where each brings his offering (GEN 4:3-4)
Land.CAINS = { 40, 14 }

Land.PLACES = {
	homewatch = { at = { 7, 9 }, face = { -2, 2 }, own = true },
	homestead = { at = { 2, 0 }, face = { 14, -8 } },
	cainsfield = { at = { 10, 10 }, face = { 18, 8 } },
	farview = { at = { -2, 8 }, face = { 40, 12 }, own = true },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

function Land.height(x: number, z: number): number
	local land = 1.6 + 0.3 * math.sin(x * 0.13 + 1) * math.cos(z * 0.11) + 0.12 * math.sin(x * 0.37 - z * 0.29)
	land += smooth((-z - 12) / 30) * 1.4 -- the pasture is a little higher
	for _, flat in { { Land.HUT, 9 }, { Land.FIELD, 13 }, { Land.FOLD, 8 }, { Land.ABELS, 4 }, { Land.CAINS, 4 } } do
		local at, r = flat[1] :: any, flat[2] :: any
		land += (1.6 - land) * smooth((r + 4 - apart(x, z, at)) / 4)
	end
	land += smooth((9 - apart(x, z, Land.ROCKS)) / 8) * 3.2 -- a stony knoll
	land += (-0.9 - land) * smooth((4.4 - apart(x, z, Land.SPRING)) / 3.2) -- water stands in here
	-- Green hills to the west, where the garden lies; bare ones elsewhere. The
	-- east is open.
	land += smooth((-x - 40) / 26) * 9
	land += smooth((math.abs(z) - 52) / 22) * (5 + 1.5 * math.sin(x * 0.12))
	return math.min(land, 12)
end

function Land.kind(x: number, z: number, _: number): string
	if x < -50 + 3 * math.sin(z * 0.2) or apart(x, z, Land.SPRING) < 8 + math.sin(x) or apart(x, z, Land.PASTURE) < 15 + 2 * math.sin(z * 0.6) then
		return "LeafyGrass"
	end
	return "Mud"
end

-- The work of GEN 4:2, and what a player may choose or touch.
local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "lamb", group = "lamb", at = { Land.ROCKS[1] - 1, Land.ROCKS[2] + 1 }, object = "Stray lamb", action = "Call it", says = { text = "The lamb looks up, bleats, and comes to you over the stones.", label = ADDED }, sends = { cue = "follow", id = "stray" } },
	{ id = "firstling1", group = "firstling", at = { -15.5, 16.5 }, object = "First-born lamb", action = "Choose this one", sends = { cue = "follow", id = "first1" } },
	{ id = "firstling2", group = "firstling", at = { -13, 15.6 }, object = "First-born lamb", action = "Choose this one", sends = { cue = "follow", id = "first2" } },
	{ id = "firstling3", group = "firstling", at = { -10.5, 16.4 }, object = "First-born lamb", action = "Choose this one", sends = { cue = "follow", id = "first3" } },
} :: { any }
for row = 1, 6 do
	table.insert(Land.SPOTS, { id = "row" .. row, group = "rows", at = { 11 + (row - 1) % 3 * 4.5, if row <= 3 then 7 else 13 }, object = "Hard ground", action = "Hold to dig", hold = 0.8, strokes = 2, tires = true, sound = "dig" })
end
for k = 1, 4 do
	table.insert(Land.SPOTS, { id = "wither" .. k, group = "wither", at = { 8.5 + k * 3, 16.8 }, object = "Barley", action = "Touch", sends = { cue = "wither" }, says = { text = "The stalks turn grey and bend to the ground under your hand.", label = ADDED } })
end

local function skins(kit: any, a: { number }, b: { number }, wide: number, seed: number)
	for k = 0, 2 do -- hides laid over the poles, one over the other
		local t = (k + 0.5) / 3
		kit.ball({ 0.16, wide * 0.5, wide * 0.62 }, { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t + 0.1 * kit.uneven(seed + k) }, if (k + seed) % 2 == 0 then "coat" else "coatLight")
	end
end

-- Named "Before"/"After" and a spot's id: shown until that work is done, or once
-- it is (Works.client).
local function call(kit: any, first: number, name: string)
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end

local function barley(kit: any, seed: number, color: string, tall: number)
	for k = 1, 6 do
		local a = k * 2.4 + seed
		local x, z, h = math.cos(a) * 0.17, math.sin(a) * 0.17, tall + 0.1 * kit.uneven(seed * 7 + k)
		kit.rod({ x * 0.4, 0, z * 0.4 }, { x, h, z }, 0.014, color, true)
		kit.ball({ 0.05, 0.16, 0.05 }, { x, h + 0.06, z }, color)
	end
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end

	-- The shelter: branches and skins, open to the east.
	start("Hut", Land.HUT[1], Land.HUT[2])
	for _, x in { -2.2, 2.6 } do
		for _, side in { -1, 1 } do
			kit.rod({ x, 0, side * 2.1 }, { x, 2.75, side * 0.1 }, 0.07, "bark")
		end
	end
	kit.rod({ -2.5, 2.7, 0 }, { 3, 2.7, 0 }, 0.08, "bark")
	for k = 0, 4 do
		for _, side in { -1, 1 } do
			local x = -2 + k * 1.1
			kit.rod({ x, 0.05, side * 2.15 }, { x, 2.65, side * 0.1 }, 0.04, "barkDark", true)
			kit.add("Block", { 1.16, 3.1, 0.09 }, { x, 1.4, side * 1.14 }, if (k + side) % 3 == 0 then "coatLight" else "coat", { axis = { 0, 0.785, side * -0.62 }, collide = true })
		end
	end
	for side = -1, 1 do -- the back wall, woven from branches
		kit.add("Block", { 0.14, 2.5 - math.abs(side) * 0.95, 1.1 }, { -2.3, 1.15 - math.abs(side) * 0.45, side * 1.05 }, "straw", { collide = true })
	end
	skins(kit, { -1.6, 0.12, -0.8 }, { -1.6, 0.12, 0.9 }, 1.1, 2) -- beds

	start("Hearth", Land.FIRE[1], Land.FIRE[2])
	for k = 0, 7 do
		local a = k * math.pi / 4
		kit.ball({ 0.32, 0.24, 0.3 }, { math.cos(a) * 0.62, 0.06, math.sin(a) * 0.62 }, if k % 2 == 0 then "rock" else "rockDark")
	end
	for k = 0, 2 do
		kit.rod({ math.cos(k * 2.1) * 0.45, 0.05, math.sin(k * 2.1) * 0.45 }, { -math.cos(k * 2.1) * 0.1, 0.35, 0 }, 0.05, "barkDark", true)
	end
	for k = 0, 2 do
		kit.add("Ball", { 0.34 - k * 0.09, 0.5 - k * 0.08, 0.34 - k * 0.09 }, { 0, 0.32 + k * 0.17, 0 }, if k == 0 then "flame" else "flameLight", { name = "Fire" })
	end

	-- The tilled ground. Each spot lies bare and hard until it is broken.
	for i, spot in Land.SPOTS do
		local x, z = spot.at[1], spot.at[2]
		if spot.group == "rows" then
			start(EdenPlants.SOFT, x, z)
			local first = #kit.specs + 1
			for k = 0, 8 do
				kit.add("Block", { 0.5 + 0.1 * kit.uneven(i + k), 0.1, 0.5 + 0.1 * kit.uneven(i * 3 + k) }, { (k % 3 - 1) * 0.55, 0.01, (k // 3 - 1) * 0.6 }, if k % 2 == 0 then "clod" else "clodDark", { axis = { 0.08 * kit.uneven(k + i), 1, 0.08 * kit.uneven(k * 2 + i) } })
			end
			call(kit, first, "Before_" .. spot.id)
			first = #kit.specs + 1
			for k = -1, 1 do
				kit.ball({ 0.5, 0.34, 2.3 }, { k * 0.52, 0.03, 0 }, if k == 0 then "soilWet" else "soil")
			end
			call(kit, first, "After_" .. spot.id)
		elseif spot.group == "wither" then
			start(EdenPlants.SOFT, x, z)
			local first = #kit.specs + 1
			for k = 0, 3 do
				barley(kit, i + k, "barley", 0.8)
			end
			call(kit, first, "Before_" .. spot.id)
			first = #kit.specs + 1
			for k = 0, 7 do
				local a = k * 2.4
				kit.rod({ math.cos(a) * 0.08, 0, math.sin(a) * 0.08 }, { math.cos(a) * 0.42, 0.22 + 0.08 * kit.uneven(k), math.sin(a) * 0.42 }, 0.014, "withered", true)
			end
			call(kit, first, "After_" .. spot.id)
		end
	end
	-- Ridges already sown, in two ages of growth.
	for row = 0, 3 do
		for k = 0, 7 do
			local x, z = 9 + k * 1.9, 3.2 - row * 1.7
			start(EdenPlants.SOFT, x, z)
			kit.ball({ 1.9, 0.22, 0.55 }, { 0, 0, 0 }, "soil")
			barley(kit, row * 8 + k, if row < 2 then "barley" else "barleyGreen", if row < 2 then 0.75 else 0.45)
		end
	end

	-- The fold: thorn branches piled in a ring, open to the north.
	for k = 0, 21 do
		local a = -math.pi / 2 + math.rad(20) + k / 21 * math.rad(320) -- leaves a gap at the north
		local x, z = Land.FOLD[1] + math.cos(a) * 6.4, Land.FOLD[2] + math.sin(a) * 6.4
		start("Fold" .. k // 8, x, z, 0.05)
		for j = 0, 3 do -- heaped brush, not one smooth bush
			kit.ball({ 1.0, 0.6 + 0.12 * kit.uneven(k + j), 0.9 }, { (j % 2 - 0.5) * 0.95, 0.26 + j // 2 * 0.36, (j // 2 - 0.5) * 0.5 }, if (j + k) % 3 == 0 then "thornLight" elseif (j + k) % 3 == 1 then "thorn" else "straw")
		end
		for j = 0, 5 do
			local b = j * 1.05 + k
			kit.rod({ math.cos(b + 2.6) * 0.5, 0.2 + j % 3 * 0.15, math.sin(b + 2.6) * 0.5 }, { math.cos(b) * 0.95, 0.75 + 0.2 * kit.uneven(k + j), math.sin(b) * 0.85 }, 0.028, if j % 2 == 0 then "barkDark" else "bark", true)
		end
		kit.add("Cylinder", { 1.7, 1.6, 1.7 }, { 0, 0.8, 0 }, "wood", { name = "FoldWall", hidden = true, collide = true })
	end

	-- The pasture: tufts, stones, bushes, and the knoll.
	for i = 1, 90 do
		local a, out = i * 2.4, 4 + 16 * ((i * 0.618) % 1)
		local x, z = Land.PASTURE[1] + math.cos(a) * out, Land.PASTURE[2] + math.sin(a) * out
		if apart(x, z, Land.SPRING) > 5 and apart(x, z, Land.ROCKS) > 8 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 2.4 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.36 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.2 }, 0.022, if k % 2 == 0 then "grass" else "grassLight", true)
			end
		end
	end
	for i = 1, 15 do
		local a = i * 2.4
		local x, z = Land.ROCKS[1] + math.cos(a) * (2.5 + i * 0.38), Land.ROCKS[2] + math.sin(a) * (2.5 + i * 0.38)
		start("Knoll" .. i % 3, x, z, 0.2)
		local w = 1.1 + 0.6 * math.abs(kit.uneven(i))
		kit.add("Ball", { w, w * 0.75, w * 0.9 }, { 0, 0.15, 0 }, if i % 2 == 0 then "rock" else "rockDark", { collide = true })
	end
	for i = 0, 12 do -- reeds and stones round the spring
		local a = i * math.pi * 2 / 13
		start(EdenPlants.SOFT, Land.SPRING[1] + math.cos(a) * 3.9, Land.SPRING[2] + math.sin(a) * 3.9)
		if i % 3 == 0 then
			kit.ball({ 0.7, 0.4, 0.6 }, { 0, 0.05, 0 }, "rock")
		else
			for k = 1, 5 do
				kit.rod({ k * 0.09 - 0.27, 0, 0.05 * k }, { k * 0.13 - 0.39, 0.9 + 0.12 * kit.uneven(i + k), 0.08 * k }, 0.018, "reed", true)
			end
		end
	end
	for i = 1, 60 do -- dry ground everywhere else
		local a, out = i * 2.4, 14 + 46 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out + 6, math.sin(a) * out
		if apart(x, z, Land.FIELD) > 13 and apart(x, z, Land.FOLD) > 9 and apart(x, z, Land.SPRING) > 6 and apart(x, z, Land.ABELS) > 5 and apart(x, z, Land.CAINS) > 5 then
			start(EdenPlants.SOFT, x, z)
			if i % 4 == 0 then
				kit.ball({ 0.7, 0.42, 0.55 }, { 0, 0.04, 0 }, if i % 8 == 0 then "rock" else "rockDark")
			else
				for k = 1, 4 do
					kit.rod({ 0, 0, 0 }, { math.cos(k * 1.6 + i) * 0.2, 0.3, math.sin(k * 1.6 + i) * 0.2 }, 0.02, if i % 3 == 0 then "thornLight" else "straw", true)
				end
			end
		end
	end
	for i, at in { { -20, -14 }, { -24, 6 }, { 24, 30 }, { 58, -16 }, { -16, -26 }, { 20, -50 } } do
		start("HomeTrees", at[1], at[2], 0.1)
		EdenPlants.draw[({ "olive", "fig", "almond" })[i % 3 + 1]](kit, 1.1 + 0.1 * kit.uneven(i), i)
	end

	-- Two open places, each with a low flat stone. No altar is named here, so
	-- none is drawn.
	for i, at in { Land.ABELS, Land.CAINS } do
		start("Open" .. i, at[1], at[2])
		kit.ball({ 2.1, 0.22, 1.5 }, { 0, 0.02, 0 }, "rock")
	end
	start("Return", -8, -9)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })

	for i, wall in { { -56, 0, 1, 140 }, { 68, 0, 1, 140 }, { 6, 62, 130, 1 }, { 6, -62, 130, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

-- Things that are only there for part of the story. Each is drawn round a point
-- of the land, and named in a scene's "show".
Land.SETS = {
	-- "sin lieth at the door" (GEN 4:7): darkness lying low by the doorway. Not a
	-- creature: no face, no limbs.
	lurk = { at = Land.DOOR, draw = function(kit: any)
		for k = 0, 8 do
			local a = k * 0.7
			kit.ball({ 1.5 - k * 0.07, 0.8 + 0.12 * kit.uneven(k), 1.25 }, { math.cos(a) * 0.45, 0.24 + k * 0.1, math.sin(a) * 0.8 }, "lurk")
			kit.specs[#kit.specs].name = "HazeLurk"
		end
	end },
	produce = { at = Land.CAINS, draw = function(kit: any) -- "the fruit of the ground"
		for k = 0, 8 do
			kit.ball({ 0.24, 0.22, 0.24 }, { math.cos(k * 2.4) * 0.45, 0.22, math.sin(k * 2.4) * 0.35 }, ({ "pomegranateFruit", "figFruit", "dateFruit" })[k % 3 + 1])
		end
		for k = 0, 4 do
			kit.rod({ -0.7 + k * 0.06, 0.2, 0.3 }, { 0.5, 0.3, 0.45 - k * 0.05 }, 0.03, "barley", true)
		end
	end },
	withered = { at = Land.FIELD, draw = function(kit: any) -- the field after GEN 4:12
		for k = 0, 54 do -- dead tufts, flat to the ground
			local a, out = k * 2.4, 12 * math.sqrt((k + 1) / 55)
			local x, z = math.cos(a) * out, math.sin(a) * out - 3
			for j = 0, 3 do
				local b = j * 1.6 + k
				kit.rod({ x, 0, z }, { x + 0.4 * math.cos(b), 0.16 + 0.1 * kit.uneven(k + j), z + 0.4 * math.sin(b) }, 0.014, "withered", true)
			end
		end
	end },
} :: { [string]: any }

return Land
