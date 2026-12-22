--!strict
-- The way Balaam rode (NUM 22:22-35): a road through open fields, then "a path of
-- the vineyards, a wall being on this side, and a wall on that side", then "a
-- narrow place, where was no way to turn either to the right hand or to the
-- left". Drawn as one road running east; the plan is Creative reconstruction.
-- Pure, in metres; +X is east, +Z south.

local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Moabroad"
Land.ORIGIN = { 600, 6900 }
Land.GROUND = 100
Land.BLOCKS = 12
-- Where the ass stopped, three times.
Land.STOPS = { { -22, 0 }, { 14, 0 }, { 51, 0 } }
Land.PATH = { 2, 27, 1.9 } -- the walled path: from x, to x, half its width
Land.NARROW = { 44, 58, 1.7 }

Land.PLACES = {
	roadstart = { at = { -68, 1 }, face = { -40, 0 } },
	roadwalls = { at = { -5, 0.6 }, face = { 14, 0 } },
	roadnarrow = { at = { 39.4, 0.4 }, face = { 51, 0 } },
	-- Ruth 1, years later: Naomi's home in Moab, and the road west to Judah.
	moabmark = { at = { -52, 12 }, face = { -60, 9 } },
	moabway = { at = { -30, 3.4 }, face = { -40, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local off = smooth((math.abs(z) - 5) / 10)
	local land = 2 + (0.5 + 0.6 * math.sin(x * 0.07 + 1) * math.cos(z * 0.08)) * off
	land += 2.6 * smooth((math.abs(z) - 24) / 26)
	local gorge = smooth((x - 41) / 6) * smooth((66 - x) / 8) -- the rocks close in
	land += 7 * gorge * smooth((math.abs(z) - 3.6) / 7)
	return land
end
function Land.kind(x: number, z: number, height: number): string
	if math.abs(z) < 2.4 then
		return "Sand"
	elseif x > 38 and x < 70 and height > 3 then
		return "Slate"
	elseif x > -2 and x < 32 then
		return "Ground"
	end
	return if x < 0 then "Grass" else "LeafyGrass"
end

local ADDED = "Gameplay addition"
Land.SPOTS = {
	{ id = "roadpackone", group = "roadlead", at = { -7, 2.4 }, object = "The first baggage ass, ears flat", action = "Take its halter", hold = 0.6, reach = 2.8, sound = "rustle", sends = { cue = "follow", id = "pack1" } },
	{ id = "roadpacktwo", group = "roadlead", after = "roadpackone", at = { -9.6, -1.8 }, object = "The second, pulling backward", action = "Tie it behind the first", hold = 0.8, reach = 2.8, sound = "rustle", says = { text = "You speak to them in a low voice, the way you would to a child at night. It is yourself you are talking to.", label = ADDED }, sends = { cue = "follow", id = "pack2" } },
} :: { any }

-- What only the ass sees whole (NUM 22:23, 31): for the player, a glint in the air.
local function glint(at: { number }): any
	return { at = at, draw = function(kit: any)
		for k = 0, 2 do
			kit.add("Ball", { 0.05, 1.1 - k * 0.3, 0.05 }, { 0.14 * (k - 1), 1.7 + 0.2 * k, 0.1 * (k % 2) }, "glory", { name = "Glory" })
		end
		kit.add("Ball", { 0.9, 2, 0.9 }, { 0, 1.7, 0 }, "glory", { name = "Halo" })
	end }
end
-- RUT 1:3-5: three small stone markers. Nobody's death is shown.
local function markers(count: number): any
	return { at = { -60, 9 }, draw = function(kit: any)
		for k = 0, count - 1 do
			local x = (k - 1) * 1.6 + (if count == 1 then 1.6 else 0)
			kit.ball({ 0.7, 0.9 - k * 0.08, 0.45 }, { x, 0.35, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
			kit.ball({ 0.9, 0.22, 0.6 }, { x, 0.05, 0.1 }, "rock")
		end
	end }
end
Land.SETS = {
	markerone = markers(1),
	markerthree = markers(3),
	glintone = glint({ -17.6, 0 }),
	glinttwo = glint({ 19, 0 }),
	glintthree = glint({ 56, 0 }),
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?)
		kit.start(name, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end
	-- Fields on both sides, some cut and some standing.
	for _, side in { -1, 1 } do
		for row = 0, 7 do
			for k = 0, 11 do
				local x, z = -74 + k * 5.6 + 0.8 * kit.uneven(row * 5 + k), side * (6.4 + row * 2)
				if not (side > 0 and x > -30 and x < -10) then -- left open where the ass goes aside
					start(EdenPlants.SOFT, x, z)
					for j = 0, 3 do
						kit.rod({ j * 0.5 - 0.8, 0, 0 }, { j * 0.52 - 0.76, 0.7, 0.06 }, 0.022, "straw", true)
						kit.ball({ 0.12, 0.3, 0.12 }, { j * 0.52 - 0.76, 0.82, 0.07 }, if (row + k) % 3 == 0 then "barleyGreen" else "barley")
					end
				end
			end
		end
	end
	for k = 0, 8 do -- sheaves standing in the cut field
		start("Sheaves", -29 + k % 3 * 6, 8 + k // 3 * 4)
		for j = 0, 4 do
			local a = j * 1.26
			kit.rod({ math.cos(a) * 0.34, 0, math.sin(a) * 0.34 }, { math.cos(a) * 0.1, 1, math.sin(a) * 0.1 }, 0.1, "straw")
		end
		kit.ball({ 0.6, 0.4, 0.6 }, { 0, 1.1, 0 }, "barley")
	end

	for _, side in { -1, 1 } do -- "a wall on that side"
		for k = 0, 16 do
			local x = Land.PATH[1] + (k + 0.5) * (Land.PATH[2] - Land.PATH[1]) / 17
			start("VineWall", x, side * (Land.PATH[3] + 0.4))
			for row = 0, 2 do
				kit.ball({ 1.7, 0.6, 0.9 }, { 0.3 * (row % 2), 0.24 + row * 0.4, 0 }, ({ "stone", "rock", "stoneDark" })[(k + row) % 3 + 1])
			end
			kit.add("Block", { 1.6, 1.5, 0.7 }, { 0, 0.7, 0 }, "stone", { hidden = true, collide = true })
		end
		for row = 0, 2 do
			for k = 0, 5 do
				local x, z = 4 + k * 4.4, side * (5.4 + row * 4)
				start("Vines" .. k % 3, x, z)
				kit.chain({ { 0, 0, 0 }, { 0.12, 0.5, 0.1 }, { -0.05, 1.1, 0 } }, 0.07, { "barkDark" })
				for _, s in { -1, 1 } do
					kit.rod({ s * 1.1, 0, 0 }, { s, 1.3, 0 }, 0.035, "wood", true)
				end
				for j = 0, 5 do
					kit.ball({ 0.9, 0.42, 0.8 }, { (j - 2.5) * 0.44, 1.24 + 0.1 * kit.uneven(j + k), 0 }, if j % 2 == 0 then "vineLeaf" else "leaf")
				end
				kit.ball({ 0.26, 0.4, 0.24 }, { 0.4, 0.9, 0.2 }, "grapeFruit")
			end
		end
	end

	for _, side in { -1, 1 } do -- the narrow place: rock on either hand
		for k = 0, 9 do
			local x = 42 + k * 1.9
			local near = Land.NARROW[3] + (if k < 1 or k > 8 then 1.2 else 0)
			start("Narrow", x, side * (near + 1.3))
			local tall = 3.4 + 1.6 * math.abs(kit.uneven(k + side * 3))
			kit.ball({ 3, tall, 2.8 }, { 0, tall * 0.36, side * 0.2 }, if k % 2 == 0 then "rock" else "rockDark")
			kit.ball({ 2.6, tall * 0.9, 2.8 }, { 0.6, tall * 0.8, side * 1.4 }, if k % 2 == 0 then "stoneDark" else "rock")
			kit.add("Block", { 2.2, 6, 1.6 }, { 0, 2.6, side * 0.1 }, "rock", { hidden = true, collide = true })
		end
	end
	for k = 0, 34 do -- the road itself
		start("Road", -80 + k * 4.8, 0.3 * math.sin(k))
		kit.ball({ 0.5, 0.2, 0.4 }, { kit.uneven(k) * 2, 0.02, 2.6 * (if k % 2 == 0 then 1 else -1) }, if k % 3 == 0 then "stone" else "rock")
	end
	for i, it in { { -60, 26, "olive" }, { -44, -24, "olive" }, { -30, -28, "fig" }, { -12, 28, "almond" }, { -8, -26, "olive" }, { 14, 24, "fig" }, { 24, -24, "olive" }, { 34, 18, "almond" }, { 36, -16, "olive" }, { 74, 16, "olive" }, { 76, -14, "carob" }, { -74, -22, "carob" } } :: { any } do
		start("Trees" .. i % 4, it[1], it[2], 0.1)
		EdenPlants.draw[it[3]](kit, 1.2 + 0.15 * kit.uneven(i), i)
	end
	for i = 1, 140 do
		local a, out = i * 2.4, 8 + 78 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out * 0.62
		if math.abs(z) > 4 and not (x > 0 and x < 28 and math.abs(z) < 16) then
			start(EdenPlants.SOFT, x, z)
			if i % 8 == 0 then
				kit.ball({ 0.9, 0.5, 0.7 }, { 0, 0.1, 0 }, "rock")
			else
				for k = 1, 3 do
					local b = k * 2 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.18, 0.28, math.sin(b) * 0.18 }, 0.021, if i % 3 == 0 then "straw" else "grass", true)
				end
				if i % 5 == 0 then
					kit.ball({ 0.13, 0.1, 0.13 }, { 0.1, 0.3, 0.08 }, ({ "red", "yellow", "white" })[i % 3 + 1])
				end
			end
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local HILLS = { "rock", "grass" }
	kit.mountain(-40, 0, -130, 120, 26, 2, HILLS)
	kit.mountain(60, 0, -130, 110, 36, 5, HILLS)
	kit.mountain(160, 0, 10, 90, 34, 8, HILLS)
	kit.mountain(30, 0, 130, 130, 26, 11, HILLS)
	kit.mountain(-160, 0, 20, 90, 18, 14, HILLS)

	start("Return", -72, 5)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -86, 0, 1, 130 }, { 86, 0, 1, 130 }, { 0, 46, 190, 1 }, { 0, -46, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 60, side[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
