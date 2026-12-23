--!strict
-- The land as it was shown from the top of Pisgah (DEU 34:1-3), small with
-- distance: the valley of the Jordan and the salt sea below, Jericho with its
-- palms, the hills of Judah and Ephraim beyond, and a line of light where the
-- utmost sea would be. Only looked at, never walked in. The text names the parts;
-- how they lie here follows the map, drawn together (Creative reconstruction).
-- Pure, in metres; +X is east, +Z south.

local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Nebo"
Land.ORIGIN = { 2900, 6900 }
Land.GROUND = 100
Land.BLOCKS = 16
Land.WATER = true
Land.VIEW = { 78, 10 }
-- Where the eyes go, by the names in the verses: x, z, how high.
Land.SEEN = {
	gilead = { 40, -80, 5 },
	dan = { -16, -96, 8 },
	naphtali = { -34, -80, 8 },
	ephraim = { -60, -40, 8 },
	judah = { -64, 24, 8 },
	sea = { -99, 0, 10 },
	south = { -40, 80, 5 },
	jericho = { -6, -2, 2 },
	zoar = { 30, 84, 2 },
}
Land.PLACES = {
	nebotop = { at = Land.VIEW, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function river(z: number): number
	return 16 + 3 * math.sin(z * 0.16) + 1.4 * math.sin(z * 0.41)
end
function Land.height(x: number, z: number): number
	local land = 1 + 0.12 * math.sin(x * 0.3) * math.cos(z * 0.27)
	local hills = 4.6 + 1.7 * math.sin(x * 0.17 + 1) * math.cos(z * 0.15) + 1.1 * math.sin(x * 0.37 + z * 0.31)
	land += hills * smooth((-18 - x) / 16) * smooth((x + 96) / 12) -- the hill country in the west
	land += (hills + 0.6) * smooth((-z - 30) / 20) * smooth((x - 26) / 12) -- Gilead
	land += 13.4 * smooth((x - 56) / 18) * smooth((40 - math.abs(z - 10)) / 22) -- where you stand
	local salt = smooth((z - 24) / 8) * smooth((13 - math.abs(x - 20)) / 5) -- the salt sea
	land += (-1.4 - land) * salt
	land += (-0.5 - land) * smooth((1.7 - math.abs(x - river(z))) / 0.9) * smooth((34 - z) / 4)
	land += (-1 - land) * smooth((-92 - x) / 5) -- "unto the utmost sea"
	return math.min(land, 15.4)
end
function Land.kind(x: number, z: number, height: number): string
	if x > 50 and height > 5 then
		return "Slate"
	elseif math.abs(x - river(z)) < 4 and z < 26 then
		return "LeafyGrass"
	elseif z > 24 and math.abs(x - 20) < 16 then
		return "Sand"
	end
	return if height > 3 and z < 40 then "Grass" else "Ground"
end
Land.SPOTS = {} :: { any }
Land.SETS = {} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	for i = 1, 420 do -- woods, small as moss
		local x, z = -94 + i * 37.3 % 190, -96 + i * 61.7 % 170
		local h = Land.height(x, z)
		if h > 2.6 and h < 9 and x < 54 then
			start("Soft", x, z)
			local s = 0.5 + 0.2 * kit.uneven(i)
			kit.ball({ s * 1.5, s, s * 1.4 }, { 0, s * 0.3, 0 }, ({ "leafDark", "leaf", "carobLeaf", "olive" })[i % 3 + 1])
		end
	end
	for i = 0, 60 do -- the green line of the river
		local z = -98 + i * 2.1
		if z < 28 then
			for _, side in { -1, 1 } do
				start("Soft", river(z) + side * 2.6, z)
				kit.ball({ 1, 0.7, 1.3 }, { 0, 0.2, 0 }, if i % 2 == 0 then "leafDark" else "willowLeaf")
			end
		end
	end
	start("SmallJericho", Land.SEEN.jericho[1], Land.SEEN.jericho[2])
	kit.add("Cylinder", { 4.6, 0.9, 4.6 }, { 0, 0.45, 0 }, "brickDark")
	kit.add("Cylinder", { 3.8, 0.5, 3.8 }, { 0, 1.1, 0 }, "brick")
	for k = 0, 7 do
		kit.add("Block", { 0.6, 0.5, 0.6 }, { math.cos(k * 2.4) * 0.5 * math.sqrt(k), 1.5, math.sin(k * 2.4) * 0.5 * math.sqrt(k) }, if k % 2 == 0 then "plaster" else "brick")
	end
	for k = 0, 33 do
		local a, out = k * 2.4, 3.4 + 0.55 * math.sqrt(k) * 1.3
		start("SmallPalms", Land.SEEN.jericho[1] + math.cos(a) * out, Land.SEEN.jericho[2] + math.sin(a) * out)
		kit.rod({ 0, 0, 0 }, { 0, 1, 0 }, 0.05, "bark", true)
		kit.ball({ 0.9, 0.22, 0.9 }, { 0, 1.05, 0 }, "palmLeaf")
	end
	for i, at in { { -52, -44 }, { -44, -22 }, { -56, 8 }, { -48, 26 }, { -62, 40 }, { -30, -72 }, { 44, -60 }, { 30, 80 } } do -- towns on the hills
		start("SmallTown" .. i, at[1], at[2])
		for k = 0, 4 do
			kit.add("Block", { 0.7, 0.6 + 0.2 * (k % 2), 0.7 }, { math.cos(k * 2.4) * 0.5 * math.sqrt(k), 0.3, math.sin(k * 2.4) * 0.5 * math.sqrt(k) }, if k % 2 == 0 then "plaster" else "brick")
		end
	end
	for i = 0, 9 do -- rock underfoot
		start("Summit", Land.VIEW[1] + 2 + math.cos(i * 2.4) * (2 + i * 0.5), Land.VIEW[2] + math.sin(i * 2.4) * (3 + i * 0.6))
		kit.ball({ 1.4, 0.7, 1.1 }, { 0, 0.1, 0 }, if i % 2 == 0 then "rock" else "rockRed")
	end
	kit.start("Far", ox, oz, false, 0)
	local SNOWY, FAR = nil, { "grass", "rock" }
	kit.mountain(0, 0, -190, 130, 40, 3, SNOWY) -- toward Dan, the snow of the north
	kit.mountain(110, 0, -150, 110, 24, 6, FAR)
	kit.mountain(-110, 0, -140, 70, 14, 9, FAR)
	kit.mountain(-40, 0, 165, 120, 14, 12, { "sand", "rock" })
	kit.mountain(80, 0, 150, 100, 22, 15, { "rockRed", "rock" })
	for k = 0, 11 do -- the utmost sea, as light along the edge of the sky
		kit.add("Block", { 60, 0.3, 40 }, { -130, 0.1, -160 + k * 30 }, "sea", { name = "FarSea" })
	end

	start("Return", 84, 16)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { 66, 10, 1, 60 }, { 96, 10, 1, 60 }, { 80, -12, 60, 1 }, { 80, 32, 60, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
