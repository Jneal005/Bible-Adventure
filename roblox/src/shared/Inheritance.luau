--!strict
-- "Every man unto his inheritance" (JOS 24:28): the family's own plot in the hills
-- of Judah, with a small pillared house, a threshing floor and young vines. The
-- house follows those known from Israelite hill villages, as a look only; the
-- plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Inheritance"
Land.ORIGIN = { 2900, 7700 }
Land.GROUND = 90
Land.BLOCKS = 12
Land.HOUSE = { 8, -6 }
Land.FLOOR = { -16, -4 }
Land.VIEW = { -34, -44 } -- a village on a far hill

Land.PLACES = {
	inhroad = { at = { 40, 34 }, face = { 8, -6 } },
	inhdoor = { at = { 4, 5 }, face = { -20, -30 } },
	inhhill = { at = { -18, -22 }, face = { -34, -60 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
-- Terraces down the south side, each as wide as a man and his oxen can plough.
function Land.height(x: number, z: number): number
	local slope = (14 - z) / 9
	local step = math.floor(slope)
	local land = 8 + 1.3 * math.clamp(step + smooth((slope - step) * 4 - 3), -5, 0)
	land += 3 * smooth((-z - 16) / 14) - 7 * smooth((-z - 34) / 22)
	land += 0.5 * math.sin(x * 0.1) * math.cos(z * 0.09) * smooth((math.max(math.abs(x + 2) - 24, math.abs(z) - 12)) / 8)
	return land
end
function Land.kind(x: number, z: number, _: number): string
	if math.sqrt((x - Land.FLOOR[1]) ^ 2 + (z - Land.FLOOR[2]) ^ 2) < 6 or math.abs(x - 24) < 1.6 and z > 4 then
		return "Sand"
	end
	return if z > 12 then "Ground" else "Grass"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "inhvine", group = "athome", at = { 12, 18 }, object = "A young vine, fallen from its stake", action = "Tie it up", strokes = 3, hold = 0.5, reach = 3, sound = "rustle" },
	{ id = "inhfloor", group = "athome", at = { -16, -0.6 }, object = "The threshing floor, and a heap of wheat", action = "Throw it up into the wind", strokes = 4, hold = 0.4, reach = 4, sound = "rustle" },
	{ id = "inhdoor", group = "athome", after = "inhvine", at = { 6, 0.8 }, object = "The door of your own house", action = "Put your hand on the post", hold = 1, reach = 3, sound = "tap", says = { text = "Stone, and cedar, and clay. You have slept in tents your whole life. The potsherd is on the shelf inside, and your children can read it.", label = ADDED } },
} :: { any }
Land.SETS = {} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	start("House", Land.HOUSE[1], Land.HOUSE[2])
	kit.add("Block", { 11, 2.8, 4 }, { 0, 1.4, -3 }, "stone", { collide = true }) -- the long room at the back
	kit.add("Block", { 11.4, 0.28, 4.4 }, { 0, 2.94, -3 }, "roofTan")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.6, 2.8, 7 }, { side * 5.2, 1.4, 2.2 }, "stone", { collide = true })
		kit.add("Block", { 3, 0.28, 7.2 }, { side * 4, 2.94, 2.4 }, "roofTan")
		for k = 0, 2 do
			kit.add("Block", { 0.5, 2.8, 0.5 }, { side * 2.4, 1.4, 0.4 + k * 2.4 }, if k % 2 == 0 then "stoneDark" else "rock", { collide = true })
		end
		kit.add("Block", { 2.8, 2.8, 0.5 }, { side * 3.9, 1.4, 5.8 }, "plaster", { collide = true })
	end
	for _, side in { -1, 1 } do
		kit.rod({ side * 1.3, 0, 5.9 }, { side * 1.3, 2.5, 5.9 }, 0.14, "timber")
	end
	kit.rod({ -1.5, 2.5, 5.9 }, { 1.5, 2.5, 5.9 }, 0.14, "timber", true)
	Camp.jar(kit, -4, 0.6, 1.2)
	Camp.jar(kit, -3.9, 1.6, 1)
	Camp.quern(kit, 3.9, 1)
	for k = 0, 8 do -- the stairs to the roof
		kit.add("Block", { 1.2, 0.3 + k * 0.32, 0.5 }, { 6.2, 0.15 + k * 0.16, 4 - k * 0.5 }, "stone", { collide = true })
	end
	start("Floor", Land.FLOOR[1], Land.FLOOR[2])
	kit.add("Cylinder", { 10, 0.1, 10 }, { 0, 0.05, 0 }, "sand")
	for k = 0, 23 do
		local a = k * math.pi / 12
		kit.ball({ 1.2, 0.5, 0.8 }, { math.cos(a) * 5.2, 0.16, math.sin(a) * 5.2 }, if k % 2 == 0 then "stone" else "rock")
	end
	for k = 0, 9 do
		kit.ball({ 1.4, 0.8 - 0.05 * k, 1.2 }, { math.cos(k * 2.4) * 0.4 * math.sqrt(k), 0.3, 1 + math.sin(k * 2.4) * 0.4 * math.sqrt(k) }, if k % 2 == 0 then "barley" else "straw")
	end

	for row = 0, 3 do -- the terraces, with their walls
		local z = 14.6 + row * 9
		for k = 0, 21 do
			local x = -38 + k * 3.5
			if math.abs(x - 24) > 2.4 then
				start("Terrace", x, z - 1.4)
				kit.ball({ 3.4, 1, 1 }, { 0, -0.1, 0.8 }, ({ "stone", "rock", "stoneDark" })[(k + row) % 3 + 1])
				kit.ball({ 2, 0.7, 0.9 }, { 1.2, 0.3, 0.7 }, "rock")
			end
		end
		for k = 0, 12 do
			local x = -34 + k * 4.4
			if math.abs(x - 24) > 2.4 and math.abs(x - 12) > 2 then
				start("YoungVines", x, z + 2.6)
				kit.rod({ 0, 0, 0 }, { 0, 1.3, 0 }, 0.04, "wood", true)
				kit.chain({ { 0.1, 0, 0 }, { 0.16, 0.5, 0.06 }, { 0, 1, 0 } }, 0.04, { "barkDark" })
				for j = 0, 3 do
					kit.ball({ 0.5, 0.26, 0.44 }, { 0.2 * math.cos(j * 1.6), 0.7 + j * 0.16, 0.2 * math.sin(j * 1.6) }, if j % 2 == 0 then "vineLeaf" else "leaf")
				end
			end
		end
	end
	for i, at in { { -34, -8 }, { -30, 4 }, { 26, -12 }, { 34, -4 }, { 36, 8 }, { -44, 12 }, { -6, -26 }, { 12, -28 }, { 30, -26 }, { 48, 20 }, { -50, -14 }, { 50, -14 } } do
		start("Trees" .. i % 4, at[1], at[2], 0.1)
		EdenPlants.draw[({ "olive", "fig", "olive", "pomegranate" })[i % 4 + 1]](kit, 1 + 0.2 * kit.uneven(i), i)
	end
	start("Fold", 20, -16)
	Camp.fold(kit, 3.6)
	for i = 1, 130 do
		local x, z = -60 + i * 43 % 120, -50 + i * 29 % 62
		if math.sqrt((x - Land.FLOOR[1]) ^ 2 + (z - Land.FLOOR[2]) ^ 2) > 7 and not (x > 1 and x < 15 and z > -13 and z < 2) then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 3 do
				local b = k * 2 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, if i % 3 == 0 then "straw" else "grass", true)
			end
		end
	end
	-- Hills behind hills, northward, with a village on one: so Timnath-serah, "in
	-- mount Ephraim", may have looked from far off (JOS 24:30).
	kit.start("Ephraim", ox, oz, false, 0)
	kit.mountain(-30, 0, -110, 100, 18, 3, { "grass", "rock" })
	kit.mountain(40, 0, -120, 110, 24, 6, { "rock", "grass" })
	kit.mountain(-40, 0, -180, 160, 44, 9, { "rock", "grass" })
	for k = 0, 11 do
		kit.add("Block", { 3, 2.4 + 0.8 * math.abs(kit.uneven(k)), 3 }, { -30 + math.cos(k * 2.4) * 2.6 * math.sqrt(k), 16.4 - 0.5 * math.sqrt(k), -108 + math.sin(k * 2.4) * 2 * math.sqrt(k) }, if k % 2 == 0 then "plaster" else "stone")
	end
	kit.mountain(130, 0, 0, 110, 30, 12, { "rock", "grass" })
	kit.mountain(-130, 0, 10, 110, 24, 15, { "grass", "rock" })
	kit.mountain(0, 0, 140, 130, 20, 18, { "grass", "rock" })

	start("Return", 30, 30)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -62, 0, 1, 130 }, { 62, 0, 1, 130 }, { 0, 54, 130, 1 }, { 0, -54, 130, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
