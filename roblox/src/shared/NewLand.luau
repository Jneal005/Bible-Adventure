--!strict
-- The world of GEN 1, watched by an unseen witness: one sea, land that rises
-- from it, and what comes after. Pure, in metres from its middle; +X is east.
-- Every change follows the verse that tells it. The shape of the land, the kinds
-- chosen and where they stand are Creative reconstruction.

local Shapes = require("./Shapes")
local EdenPlants = require("./EdenPlants")

type At = { number }

local Land = {}

Land.ORIGIN = { -700, 2600 } -- so far off that no other place shows over the sea
Land.GROUND = 92
Land.DEEP = -10 -- the sea floor
Land.FIRST_SEA = 26 -- how high the waters stand before they are gathered (GEN 1:9)
Land.CLOUDS = 39 -- the height of the waters above (GEN 1:7)
Land.REACH = 66 -- how far from the middle the witness can go
Land.START = { 4, 16 } -- where the witness begins, looking north
Land.LOOKOUT = { -14, -36 }

-- What has been made so far, in the order the verses tell it.
Land.STATES = { "deep", "light", "firmament", "land", "green", "lights", "life", "beasts" }
function Land.order(state: string): number
	return table.find(Land.STATES, state) or 0
end

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(a: At, b: At): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end
local function hill(x: number, z: number, at: At, tall: number, wide: number): number
	return tall * math.exp(-((x - at[1]) ^ 2 + (z - at[2]) ^ 2) / wide)
end

-- How far out to sea; below 0 on the land.
function Land.shore(x: number, z: number): number
	local south = z + 6 * math.sin(x * 0.07) + 2.5 * math.sin(x * 0.17 + 1)
	return math.max(south, math.sqrt(x * x + (z + 30) ^ 2) - 56)
end

function Land.height(x: number, z: number): number
	local d = Land.shore(x, z)
	if d >= 0 then
		return Land.DEEP * smooth(d / 26)
	end
	local rise = hill(x, z, Land.LOOKOUT, 6, 170) + hill(x, z, { 24, -34 }, 3.4, 240) + 0.35 * math.sin(x * 0.3) * math.cos(z * 0.26)
	return 1.5 * smooth(-d / 8) + rise * smooth(-d / 14)
end

-- What the goals ask the witness to find: within "r" metres of it.
export type Sight = { event: string, at: At, high: number, r: number, after: string }
Land.OPENINGS = { { -24, 10 }, { 12, -26 }, { 34, 14 } } :: { At } -- where the open sky shows
Land.GRASS, Land.HERB, Land.TREE, Land.SEED = { -4, -13 }, { 6, -16 }, { 15, -19 }, { 17, -16.4 }
Land.CATTLE, Land.CREEPING, Land.BEASTS = { -6, -21 }, { 9, -10.5 }, { 28, -24 }
Land.SIGHTS = {
	{ event = "see:opening1", at = Land.OPENINGS[1], high = Land.CLOUDS, r = 5, after = "firmament" },
	{ event = "see:opening2", at = Land.OPENINGS[2], high = Land.CLOUDS, r = 5, after = "firmament" },
	{ event = "see:opening3", at = Land.OPENINGS[3], high = Land.CLOUDS, r = 5, after = "firmament" },
	{ event = "see:grass", at = Land.GRASS, high = 0, r = 3, after = "green" },
	{ event = "see:herb", at = Land.HERB, high = 0, r = 3, after = "green" },
	{ event = "see:tree", at = Land.TREE, high = 1.5, r = 4.5, after = "green" },
	{ event = "see:seed", at = Land.SEED, high = 0, r = 2, after = "green" },
	{ event = "see:hill", at = Land.LOOKOUT, high = 1.5, r = 5, after = "green" },
	{ event = "see:cattle", at = Land.CATTLE, high = 0.8, r = 5, after = "beasts" },
	{ event = "see:creeping", at = Land.CREEPING, high = 0, r = 3.2, after = "beasts" },
	{ event = "see:beasts", at = Land.BEASTS, high = 0.8, r = 5.5, after = "beasts" },
} :: { Sight }
-- Things in the sky or on the move, which the witness's own screen notices.
Land.MOVING = { "see:sun", "see:moon", "see:stars", "see:flock", "see:whale" }

Land.EVENTS = {} :: { [string]: boolean }
for _, sight in Land.SIGHTS do
	Land.EVENTS[sight.event] = true
end
Land.ABOVE = Land.CLOUDS + 4 -- higher than this is above the clouds (the second day's goal)
Land.EVENTS["see:above"] = true
for _, event in Land.MOVING do
	Land.EVENTS[event] = true
end

-- The creatures of the sixth day, with where they stand. All eat plants
-- (GEN 1:30).
export type Beast = { kind: string, at: At, yaw: number }
Land.HERD = {
	{ kind = "ox", at = { -7.5, -22.5 }, yaw = 0.6 },
	{ kind = "ox", at = { -10.5, -20 }, yaw = 1.9 },
	{ kind = "sheep", at = { -4.5, -20 }, yaw = -0.5 },
	{ kind = "sheep", at = { -3, -22 }, yaw = 0.8 },
	{ kind = "goat", at = { -5.6, -18 }, yaw = 2.5 },
	{ kind = "tortoise", at = { 8.5, -10.8 }, yaw = 0.3 },
	{ kind = "Lizard", at = { 9.6, -10.2 }, yaw = -0.8 },
	{ kind = "Lizard", at = { 9.4, -11.4 }, yaw = 2.2 },
	{ kind = "lion", at = { 29.5, -25 }, yaw = -0.7 },
	{ kind = "gazelle", at = { 26, -23 }, yaw = 0.4 },
	{ kind = "gazelle", at = { 25.4, -26 }, yaw = 1.4 },
	{ kind = "leopard", at = { 31, -21.5 }, yaw = -1.5 },
	{ kind = "fox", at = { 28, -21 }, yaw = 2.8 },
} :: { Beast }

-- Where the flock is at time t: along the coast and back over the sea.
function Land.flock(t: number): (number, number, number, number)
	local a = t * 0.11
	local x, z = math.sin(a) * 40, 3 + math.cos(a) * 15
	local dx, dz = math.cos(a) * 40, -math.sin(a) * 15
	return x, 8 + math.sin(t * 0.3), z, math.atan2(dx, dz)
end
-- And whale number i, under the waves.
function Land.whale(i: number, t: number): (number, number, number, number)
	local a = t * 0.09 + i * 2.6
	local x, z = 4 + math.sin(a) * 17, 40 + math.cos(a) * 9
	return x, -4.2 + 0.7 * math.sin(t * 0.4 + i), z, math.atan2(math.cos(a) * 17, -math.sin(a) * 9)
end
function Land.fish(i: number, t: number): (number, number, number, number)
	local shoal = i % 3
	local a = t * 0.22 + shoal * 2.1 + (i // 3) * 0.07
	local side = 0.6 * math.sin(i * 2.4)
	local x, z = -6 + shoal * 9 + math.sin(a) * (7 + side), 30 + shoal * 3 + math.cos(a) * (5 + side)
	return x, -2.6 - shoal * 0.8 + 0.5 * math.sin(i * 1.7), z, math.atan2(math.cos(a), -math.sin(a))
end

-- GEN 1:20-21, "every living creature that moveth, which the waters brought forth
-- abundantly": sea turtles and crabs that come up out of the waves onto the
-- shore, rest, and go back again. The kinds are Creative reconstruction; the
-- beasts of the land still come only on the sixth day (GEN 1:24-25).
export type Wader = { kind: string, x: number, seed: number }
Land.WADERS = {
	{ kind = "SeaTurtle", x = -14, seed = 0 },
	{ kind = "SeaTurtle", x = 3, seed = 17 },
	{ kind = "SeaTurtle", x = 19, seed = 31 },
	{ kind = "Crab", x = -6, seed = 8 },
	{ kind = "Crab", x = -4.8, seed = 23 },
	{ kind = "Crab", x = 10, seed = 5 },
	{ kind = "Crab", x = 11.3, seed = 36 },
} :: { Wader }
Land.WADE = 40 -- seconds for one trip out of the sea and back
-- Where the water meets the land, going north from the sea at this x.
local coasts: { [number]: number } = {}
function Land.coast(x: number): number
	if coasts[x] then
		return coasts[x]
	end
	local z = 20
	while z > -40 and Land.shore(x, z) > 0 do
		z -= 0.25
	end
	coasts[x] = z
	return z
end
function Land.wade(wader: Wader, t: number): (number, number, number, number)
	local edge = Land.coast(wader.x)
	local phase = ((t + wader.seed) % Land.WADE) / Land.WADE
	local u -- 0 out in the water, 1 up on the shore
	if phase < 0.3 then
		u = smooth(phase / 0.3)
	elseif phase < 0.5 then
		u = 1
	elseif phase < 0.8 then
		u = 1 - smooth((phase - 0.5) / 0.3)
	else
		u = 0
	end
	local wander = if phase > 0.8 then math.sin((phase - 0.8) * math.pi * 10) * 1.2 else 0 -- swims about a little
	local x = wader.x + wander + 0.6 * math.sin(wader.seed)
	local z = edge + 5 - u * 7.5
	local ground = Land.height(x, z)
	local y = if wader.kind == "SeaTurtle" then math.max(ground, -0.35) else ground
	local going = if phase < 0.3 then math.pi elseif phase < 0.8 and phase >= 0.5 then 0 else (if u == 1 then math.pi * 0.85 else 0.4)
	if wader.kind == "Crab" then
		going += math.pi / 2 -- a crab goes sideways
	end
	return x, y, z, going
end
-- More birds: "fowl that may fly above the earth in the open firmament of heaven"
-- (GEN 1:20), in wide rings over the coast and the land.
Land.BIRDS = 6
function Land.bird(i: number, t: number): (number, number, number, number)
	local r = 9 + (i % 3) * 6
	local speed = 0.16 - (i % 3) * 0.03
	local a = t * speed + i * 1.05
	local cx, cz = -10 + (i % 2) * 22, -6 + (i % 3) * 4
	local x, z = cx + math.cos(a) * r, cz + math.sin(a) * r
	return x, 5 + (i % 4) * 1.6 + 0.4 * math.sin(t * 0.5 + i), z, math.atan2(-math.sin(a), math.cos(a))
end

-- Drawing --------------------------------------------------------------------
type Kit = any

local function grass(kit: Kit, seed: number)
	for k = 0, 8 do
		local a = k * 2.4 + seed
		local out, tall = 0.08 + 0.03 * k, 0.5 - 0.02 * k + 0.06 * kit.uneven(seed + k)
		kit.add("Ball", { 0.06, tall, 0.06 }, { math.cos(a) * out, tall * 0.45, math.sin(a) * out }, if k % 3 == 0 then "lawn" elseif k % 3 == 1 then "leaf" else "lawnDeep", { axis = { math.cos(a) * 0.25, 0.94, math.sin(a) * 0.25 } })
	end
end

-- A herb yielding seed: upright stems with heavy heads of seed.
local function herb(kit: Kit, seed: number)
	for k = 0, 5 do
		local a = k * 2.4 + seed
		local x, z, tall = math.cos(a) * 0.16, math.sin(a) * 0.16, 0.72 + 0.1 * kit.uneven(seed + k)
		kit.rod({ x * 0.4, 0, z * 0.4 }, { x, tall, z }, 0.014, "leaf", true)
		kit.ball({ 0.3, 0.04, 0.09 }, { x * 1.3, tall * 0.35, z }, "leaf")
		for j = 0, 3 do
			kit.ball({ 0.07, 0.1, 0.07 }, { x + (if j % 2 == 0 then 0.025 else -0.025), tall + j * 0.06, z }, "straw")
		end
	end
end

-- A pomegranate lying open: "whose seed is in itself" (GEN 1:11).
local function seed(kit: Kit)
	for _, side in { -1, 1 } do
		local x = side * 0.3
		kit.ball({ 0.5, 0.36, 0.5 }, { x, 0.16, 0 }, "pomegranateFruit")
		kit.ball({ 0.42, 0.08, 0.42 }, { x, 0.32, 0 }, "cloth")
		for k = 0, 9 do
			local a = k * 2.4
			local out = 0.045 * math.sqrt(k) * 1.15
			kit.ball({ 0.07, 0.07, 0.07 }, { x + math.cos(a) * out, 0.365, math.sin(a) * out }, "red")
		end
	end
end

-- A great whale, our own design, facing +Z.
function Land.drawWhale(kit: Kit)
	kit.move, kit.pivot = "body", { 0, 0, 0 }
	kit.ball({ 2.1, 1.9, 6.2 }, { 0, 0, 0.4 }, "whale")
	kit.ball({ 1.9, 1.35, 5.4 }, { 0, -0.34, 0.7 }, "whaleLight")
	kit.ball({ 1.3, 1.2, 3.2 }, { 0, 0.05, -2.4 }, "whale")
	kit.ball({ 0.25, 0.5, 0.9 }, { 0, 0.95, -1.1 }, "whale")
	for _, side in { -1, 1 } do
		kit.add("Ball", { 1.9, 0.2, 0.75 }, { side * 1.5, -0.5, 1.2 }, "whale", { axis = { side * 0.35, 0.93, 0 } })
		kit.ball({ 0.16, 0.2, 0.22 }, { side * 0.93, 0.05, 2.1 }, "white")
		kit.ball({ 0.1, 0.14, 0.14 }, { side * 0.99, 0.05, 2.14 }, "hoof")
	end
	kit.move, kit.pivot = "legA", { 0, 0.05, -3.4 }
	kit.ball({ 0.6, 0.55, 2 }, { 0, 0.08, -4 }, "whale")
	for _, side in { -1, 1 } do
		kit.ball({ 1.5, 0.16, 0.8 }, { side * 0.62, 0.1, -5 }, "whale")
	end
	kit.move, kit.pivot = nil, nil
end

function Land.drawFish(kit: Kit)
	kit.move, kit.pivot = "body", { 0, 0, 0 }
	kit.ball({ 0.12, 0.22, 0.46 }, { 0, 0, 0 }, "fish")
	kit.ball({ 0.04, 0.24, 0.14 }, { 0, 0, -0.27 }, "lifeFruit")
	kit.ball({ 0.135, 0.05, 0.05 }, { 0, 0.03, 0.14 }, "hoof")
	kit.move, kit.pivot = nil, nil
end

function Land.drawLizard(kit: Kit)
	kit.move, kit.pivot = "body", { 0, 0, 0 }
	kit.ball({ 0.13, 0.1, 0.34 }, { 0, 0.09, 0 }, "tortoise")
	kit.ball({ 0.09, 0.03, 0.3 }, { 0, 0.14, -0.02 }, "lifeLeaf")
	kit.chain({ { 0, 0.09, -0.14 }, { 0.05, 0.06, -0.3 }, { -0.03, 0.04, -0.46 } }, 0.026, { "tortoise" })
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			kit.rod({ x * 0.05, 0.08, z * 0.1 }, { x * 0.14, 0.015, z * 0.14 }, 0.016, "tortoise")
		end
	end
	kit.move, kit.pivot = "head", { 0, 0.11, 0.15 }
	kit.ball({ 0.1, 0.08, 0.16 }, { 0, 0.12, 0.22 }, "tortoise")
	for _, x in { -1, 1 } do
		kit.ball({ 0.025, 0.03, 0.03 }, { x * 0.045, 0.145, 0.24 }, "hoof")
	end
	kit.move, kit.pivot = nil, nil
end

function Land.drawTurtle(kit: Kit)
	kit.move, kit.pivot = "body", { 0, 0, 0 }
	kit.ball({ 0.5, 0.16, 0.62 }, { 0, 0.1, 0 }, "shell")
	kit.ball({ 0.4, 0.07, 0.5 }, { 0, 0.17, 0 }, "shellLight")
	kit.ball({ 0.44, 0.06, 0.56 }, { 0, 0.04, 0 }, "lifeLeaf")
	for i, z in { 0.18, -0.2 } do
		for _, x in { -1, 1 } do
			kit.move, kit.pivot = if (i == 1) == (x == 1) then "legA" else "legB", { x * 0.2, 0.06, z }
			kit.ball({ if i == 1 then 0.3 else 0.18, 0.035, 0.11 }, { x * 0.32, 0.05, z }, "tortoise")
		end
	end
	kit.move, kit.pivot = "head", { 0, 0.1, 0.3 }
	kit.ball({ 0.13, 0.1, 0.17 }, { 0, 0.11, 0.38 }, "tortoise")
	for _, x in { -1, 1 } do
		kit.ball({ 0.025, 0.03, 0.03 }, { x * 0.05, 0.14, 0.42 }, "hoof")
	end
	kit.move, kit.pivot = nil, nil
end

function Land.drawCrab(kit: Kit)
	kit.move, kit.pivot = "body", { 0, 0, 0 }
	kit.ball({ 0.28, 0.1, 0.2 }, { 0, 0.09, 0 }, "fish")
	kit.ball({ 0.2, 0.05, 0.14 }, { 0, 0.13, 0 }, "redPale")
	for _, x in { -1, 1 } do
		kit.ball({ 0.025, 0.04, 0.025 }, { x * 0.04, 0.16, 0.09 }, "hoof")
		kit.ball({ 0.09, 0.06, 0.08 }, { x * 0.13, 0.1, 0.16 }, "fish") -- the claws
		for n, z in { 0.05, -0.01, -0.07 } do
			kit.move, kit.pivot = if (n % 2 == 1) == (x == 1) then "legA" else "legB", { x * 0.1, 0.08, z }
			kit.rod({ x * 0.1, 0.08, z }, { x * 0.23, 0.01, z * 1.4 }, 0.014, "fish")
		end
		kit.move, kit.pivot = "body", { 0, 0, 0 }
	end
	kit.move, kit.pivot = nil, nil
end

-- Everything that grows on the third day. Each is drawn by itself, about its own
-- foot, so it can spring up.
export type Growth = { kind: string, at: At, draw: (Kit) -> () }
function Land.growth(): { Growth }
	local all: { Growth } = {}
	local taken: { At } = { Land.GRASS, Land.HERB, Land.TREE, Land.SEED, Land.LOOKOUT, Land.CATTLE, Land.CREEPING, Land.BEASTS }
	local function put(kind: string, at: At, draw: (Kit) -> ())
		table.insert(all, { kind = kind, at = at, draw = draw })
	end
	for k = 0, 4 do -- a patch of each kind where it is to be found
		local a = k * 1.257
		put("Grass", { Land.GRASS[1] + math.cos(a) * 0.7, Land.GRASS[2] + math.sin(a) * 0.7 }, function(kit)
			grass(kit, k)
		end)
		put("Herb", { Land.HERB[1] + math.cos(a) * 0.6, Land.HERB[2] + math.sin(a) * 0.6 }, function(kit)
			herb(kit, k)
		end)
	end
	put("Tree", Land.TREE, function(kit)
		EdenPlants.draw.pomegranate(kit, 1.5, 3)
	end)
	put("Seed", Land.SEED, seed)
	local trees, kinds = 0, { "olive", "fig", "palm", "almond", "carob", "pomegranate" }
	for i = 1, 260 do
		local a, out = i * 2.39996, 50 * math.sqrt(i / 260)
		local at = { math.cos(a) * out, -30 + math.sin(a) * out }
		local tree = i % 7 == 0 and trees < 15
		local open = Land.shore(at[1], at[2]) < (if tree then -8 else -5)
		for _, other in taken do
			open = open and apart(at, other) > (if tree then 5.5 else 2)
		end
		if open and (tree or i % 2 == 0) then
			if tree then
				trees += 1
				table.insert(taken, at)
				put("Tree", at, function(kit)
					EdenPlants.draw[kinds[trees % #kinds + 1]](kit, 1.1 + 0.3 * math.abs(kit.uneven(i)), i)
				end)
			elseif i % 6 == 0 then
				put("Herb", at, function(kit)
					herb(kit, i)
				end)
			else
				put("Grass", at, function(kit)
					grass(kit, i)
				end)
			end
		end
	end
	return all
end

-- The waters above: clouds, open in three places.
export type Cloud = { at: At, size: At, high: number }
function Land.clouds(): { Cloud }
	local all: { Cloud } = {}
	local kit = Shapes()
	for ix = -6, 6 do
		for iz = -6, 6 do
			local n = ix * 13 + iz
			local at = { ix * 13 + 3 * kit.uneven(n), iz * 13 + 3 * kit.uneven(n + 400) }
			local open = true
			for _, opening in Land.OPENINGS do
				open = open and apart(at, opening) > 12.5
			end
			if open then
				table.insert(all, { at = at, size = { 17 + 3 * kit.uneven(n + 50), 3.2 + kit.uneven(n + 70), 16 + 3 * kit.uneven(n + 90) }, high = Land.CLOUDS + 1.2 * kit.uneven(n + 30) })
			end
		end
	end
	return all
end

return Land
