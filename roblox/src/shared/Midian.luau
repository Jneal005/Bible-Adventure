--!strict
-- "The land of Midian", with the well where Moses sat down (EXO 2:15-17), the
-- tents of Reuel, also called Jethro, "the priest of Midian" (EXO 2:16, 2:18,
-- 3:1), and across the desert a shelf of "the mountain of God, even Horeb" (EXO
-- 3:1). Where these places were is not known; the land is drawn as dry gravel and
-- granite with acacias (Historical context), and its plan is Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Midian"
Land.ORIGIN = { 600, 3700 }
Land.GROUND = 92
Land.BLOCKS = 16
local LEVEL = 1.6
Land.WELL = { -30, 30 }
Land.CAMP = { -54, 52 }
Land.SHELF = { 42, -38 } -- a level place on Horeb's side
local HIGH = 8

Land.PLACES = {
	midianwell = { at = { -25.4, 38.4 }, face = { -32, 33 } },
	midiancamp = { at = { -46, 46 }, face = { -54, 54 } },
	desertedge = { at = { -24, 10 }, face = { 10, -14 } },
	horebfoot = { at = { 16, -18 }, face = { 40, -38 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local land = LEVEL + 0.5 * math.sin(x * 0.06) * math.cos(z * 0.05 + 1) * smooth((apart(x, z, Land.WELL) - 12) / 14) * smooth((apart(x, z, Land.CAMP) - 16) / 10)
	-- Horeb: an easy slope up from the south-west to the shelf, then steep.
	local up = (x - z) * 0.7071
	land += (HIGH - land) * smooth((up - 28) / 26) * smooth((46 - math.abs(x + z - 4)) / 20)
	land += (14.5 - land) * smooth((up - 66) / 12)
	land += (HIGH - land) * smooth((11 - apart(x, z, Land.SHELF)) / 4)
	return land
end
function Land.kind(x: number, z: number, _: number): string
	local up = (x - z) * 0.7071
	if up > 40 + 2 * math.sin(x * 0.3) and apart(x, z, Land.SHELF) > 8 then
		return "Slate"
	end
	return if apart(x, z, Land.WELL) < 9 and math.sin(x) * math.cos(z) > 0.2 then "LeafyGrass" else "Sand"
end

Land.SPOTS = {} :: { any }
Land.SETS = {
	trough = { at = { -30, 33.4 }, draw = function(kit: any) -- "filled the troughs" (EXO 2:16)
		for _, x in { -3, 1.6 } do
			kit.add("Block", { 3.6, 0.05, 0.62 }, { x, 0.4, 0 }, "water")
		end
	end },
} :: { [string]: any }

-- An acacia: a leaning trunk and a flat top (period guide, Exodus).
function Land.acacia(kit: any, s: number, seed: number)
	local lean = 0.5 * kit.uneven(seed)
	kit.chain({ { 0, -0.2, 0 }, { lean * 0.5 * s, 1.1 * s, 0.1 }, { lean * 1.3 * s, 2.2 * s, 0.2 } }, 0.15 * s, { "barkDark", "bark" })
	kit.add("Cylinder", { 0.5 * s, 2.2 * s, 0.5 * s }, { lean * 0.5 * s, 1 * s, 0 }, "bark", { hidden = true, collide = true })
	for k = 0, 4 do
		local a = k * 1.26 + seed
		local x, z = lean * 1.3 * s + math.cos(a) * 1.5 * s, math.sin(a) * 1.5 * s
		kit.rod({ lean * 1.3 * s, 2.2 * s, 0.2 }, { x, 3 * s, z }, 0.07 * s, "bark", true)
		kit.ball({ 2.3 * s, 0.55 * s, 2 * s }, { x, (3.1 + 0.12 * kit.uneven(seed + k)) * s, z }, if k % 2 == 0 then "leafDark" else "leaf")
	end
	kit.ball({ 2.6 * s, 0.6 * s, 2.4 * s }, { lean * 1.3 * s, 3.4 * s, 0 }, "leaf")
end

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?)
		kit.start(name, ox + x, oz + z, false, y or Land.height(x, z))
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	start("Troughs", -30, 33.4)
	Camp.trough(kit, -3, 0, 4)
	Camp.trough(kit, 1.6, 0, 4)

	-- The priest of Midian's tents.
	for i, at in { { -56, 46 }, { -62, 58 }, { -48, 60 } } do
		start("Tent" .. i, at[1], at[2])
		Camp.tent(kit, i)
	end
	start("Hearth", -53, 53)
	Camp.hearth(kit, true)
	Camp.quern(kit, 3, 1.4)
	for k = 0, 2 do
		Camp.jar(kit, 4 + k * 0.7, -1.6, 0.9)
	end
	start("Fold", -40, 62)
	Camp.fold(kit, 5)

	for i, at in { { -18, 24 }, { -42, 20 }, { -14, 46 }, { -64, 34 }, { 2, 16 }, { 18, 34 }, { 34, 16 }, { -34, -8 }, { -58, -18 }, { 8, 58 }, { 46, 46 }, { 58, 8 }, { -12, -38 }, { -44, -50 }, { 26, -22 } } do
		start("Acacia" .. i % 4, at[1], at[2])
		Land.acacia(kit, 1.1 + 0.3 * kit.uneven(i), i)
	end
	for i, at in { { -27, 26 }, { -34, 27 } } do
		start("Palms" .. i, at[1], at[2])
		EdenPlants.draw.palm(kit, 1.2, i)
	end
	for i = 1, 90 do -- rocks, more of them toward the mountain
		local a, out = i * 2.4, 14 + 66 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		local up = (x - z) * 0.7071
		if apart(x, z, Land.WELL) > 8 and apart(x, z, Land.CAMP) > 14 and apart(x, z, Land.SHELF) > 8 and (i % 3 == 0 or up > 20) then
			start("Rocks" .. i % 4, x, z)
			local s = if up > 34 then 1.6 + 0.8 * kit.uneven(i) else 0.6 + 0.3 * kit.uneven(i)
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rock")
		end
	end
	for i = 1, 120 do -- dry tufts, thorny and grey
		local a, out = i * 2.4 + 1, 8 + 70 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if apart(x, z, Land.WELL) > 4 then
			start(EdenPlants.SOFT, x, z)
			for k = 1, 4 do
				local b = k * 1.6 + i
				kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.3 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 3 == 0 then "thorn" elseif i % 3 == 1 then "straw" else "reed", true)
			end
		end
	end
	local BARE = { "rockRed", "rockRedDark" } -- red desert rock, dry to the top
	-- The mountain itself, and others round about.
	kit.start("Horeb", ox, oz, false, 0)
	kit.mountain(96, 0, -96, 96, 74, 3, BARE)
	kit.mountain(-30, 0, -150, 110, 46, 5, BARE)
	kit.mountain(150, 0, 30, 110, 44, 8, BARE)
	kit.mountain(-150, 0, -50, 100, 34, 11, BARE)
	kit.mountain(-120, 0, 140, 110, 30, 14, BARE)
	kit.mountain(60, 0, 160, 120, 32, 17, BARE)

	start("Return", -18, 34)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -78, 0, 1, 170 }, { 72, 0, 1, 170 }, { 0, 76, 170, 1 }, { 0, -72, 170, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
