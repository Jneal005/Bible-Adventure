--!strict
-- The garden's animals: how they look and where they walk. Pure data and maths,
-- in metres. None hunts or harms: GEN 1:30 gives them "every green herb for
-- meat". Which kinds are here is Creative reconstruction, from animals of the
-- Bible lands (see docs/EDEN.md).
--
-- Where an animal is depends only on the time, so every player sees the same.

local Eden = require("./Eden")

local Animals = {}

-- speed in metres a second; room is how far from home it wanders; graze is how
-- far the head goes down, in radians.
type Kind = { speed: number, room: number, graze: number, long: number, stride: number, light: boolean? }
Animals.KINDS = {
	sheep = { speed = 0.5, room = 2.2, graze = 1.0, long = 1.2, stride = 0.5 },
	goat = { speed = 0.6, room = 2.4, graze = 0.95, long = 1.1, stride = 0.5 },
	ox = { speed = 0.6, room = 4, graze = 0.85, long = 2.4, stride = 0.95 },
	gazelle = { speed = 0.9, room = 3.2, graze = 1.25, long = 1.0, stride = 0.75 },
	ibex = { speed = 0.7, room = 3, graze = 1.0, long = 1.3, stride = 0.7 },
	lion = { speed = 0.6, room = 4.5, graze = 0.35, long = 1.9, stride = 0.85 },
	leopard = { speed = 0.7, room = 4, graze = 0.35, long = 1.5, stride = 0.75 },
	fox = { speed = 0.8, room = 3.2, graze = 0.6, long = 0.8, stride = 0.42 },
	hare = { speed = 0.7, room = 1.8, graze = 0.4, long = 0.4, stride = 0.25 },
	tortoise = { speed = 0.07, room = 1.4, graze = 0.3, long = 0.35, stride = 0.1 },
	dove = { speed = 0.3, room = 1.1, graze = 0.9, long = 0.3, stride = 0.1 },
	stork = { speed = 0.5, room = 2.6, graze = 0.9, long = 0.9, stride = 0.4 },
	raven = { speed = 6, room = 26, graze = 0, long = 0.5, stride = 1 }, -- these three only in GEN 8
	dovewing = { speed = 6, room = 26, graze = 0, long = 0.4, stride = 1 },
	doveleaf = { speed = 6, room = 26, graze = 0, long = 0.4, stride = 1 },
	donkey = { speed = 0.6, room = 3, graze = 0.9, long = 1.6, stride = 0.8 }, -- from GEN 12 on
	donkeyload = { speed = 0.6, room = 3, graze = 0.9, long = 1.6, stride = 0.8 },
	-- "Ten camels" (GEN 24:10).
	camel = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	camelload = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	camelkneel = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	camelkneelload = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	camelrebekah = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	cameldamsel = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	camelrachel = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 }, -- "upon camels" (GEN 31:17)
	camelleah = { speed = 0.7, room = 4, graze = 0.35, long = 2.6, stride = 1.5 },
	frog = { speed = 0.5, room = 1.6, graze = 0, long = 0.3, stride = 0.3 }, -- EXO 8:6
	arkborne = { speed = 0.8, room = 3, graze = 0, long = 2, stride = 0.5 }, -- the ark under its blue cloth (NUM 4:6), on four priests' shoulders
	asssaddle = { speed = 0.8, room = 3, graze = 0.5, long = 1.3, stride = 0.6 }, -- Balaam's ass (NUM 22:21)
	assridden = { speed = 0.8, room = 3, graze = 0.5, long = 1.3, stride = 0.6 },
	assdown = { speed = 0.8, room = 3, graze = 0.1, long = 1.3, stride = 0.6 },
	serpentfiery = { speed = 0.5, room = 1, graze = 0, long = 1, stride = 0.5 }, -- NUM 21:6
	serpentrod = { speed = 0.5, room = 1, graze = 0, long = 1.2, stride = 0.5 }, -- EXO 4:3
	donkeyfamily = { speed = 0.6, room = 3, graze = 0.9, long = 1.6, stride = 0.8 }, -- EXO 4:20
	donkeywood = { speed = 0.6, room = 3, graze = 0.9, long = 1.6, stride = 0.8 },
	sheepshorn = { speed = 0.5, room = 2.2, graze = 1.0, long = 1.2, stride = 0.5 }, -- Jacob's and Laban's flocks (GEN 30:32)
	sheepbrown = { speed = 0.5, room = 2.2, graze = 1.0, long = 1.2, stride = 0.5 },
	goatspeck = { speed = 0.6, room = 2.4, graze = 0.95, long = 1.1, stride = 0.5 },
	wolf = { speed = 0.8, room = 3, graze = 0.4, long = 1.4, stride = 0.7 }, -- "that which was torn of beasts" (GEN 31:39); it only runs away
	angel = { speed = 1, room = 1, graze = 0, long = 1, stride = 2, light = true }, -- GEN 28:12, in a dream; not an animal, but moved the same way
	-- The dreams of GEN 37; not animals, but they bow and are moved the same way.
	sheaf = { speed = 1, room = 1, graze = 0, long = 1, stride = 2 },
	dreamsun = { speed = 1, room = 1, graze = 0, long = 1, stride = 2, light = true },
	dreammoon = { speed = 1, room = 1, graze = 0, long = 1, stride = 2, light = true },
	dreamstar = { speed = 1, room = 1, graze = 0, long = 1, stride = 2, light = true },
	-- Pharaoh's dream (GEN 41:2-4), and what Egypt drives.
	oxfat = { speed = 0.6, room = 4, graze = 0.85, long = 2.5, stride = 0.95 },
	oxlean = { speed = 0.6, room = 4, graze = 0.85, long = 2.3, stride = 0.95 },
	horse = { speed = 1, room = 4, graze = 1, long = 2.2, stride = 1.2 },
	chariot = { speed = 2, room = 6, graze = 0, long = 4.6, stride = 1.6 },
	chariotjoseph = { speed = 2, room = 6, graze = 0, long = 4.6, stride = 1.6 }, -- GEN 41:43, 46:29
	wagon = { speed = 0.8, room = 6, graze = 0, long = 5.4, stride = 0.95 }, -- GEN 45:19
	wagonload = { speed = 0.8, room = 6, graze = 0, long = 5.4, stride = 0.95 },
	wagonbones = { speed = 0.8, room = 6, graze = 0, long = 5.4, stride = 0.95 }, -- "the bones of Joseph" (EXO 13:19)
	wagonark = { speed = 0.7, room = 6, graze = 0, long = 5.4, stride = 0.95 }, -- "a new cart" (2SA 6:3)
	wagonkin = { speed = 0.8, room = 6, graze = 0, long = 5.4, stride = 0.95 }, -- "their little ones, and their wives" (GEN 46:5)
	-- Job's land, and the creatures of JOB 38-39 that are not drawn already.
	oxplough = { speed = 0.6, room = 4, graze = 0, long = 4.6, stride = 0.95 }, -- JOB 1:14
	oxwild = { speed = 0.6, room = 4, graze = 0.85, long = 2.7, stride = 1 }, -- for the KJV's "unicorn" (JOB 39:9), as the script asks
	asswild = { speed = 0.9, room = 3, graze = 0.9, long = 1.6, stride = 0.9 },
	ostrich = { speed = 1, room = 3, graze = 0.4, long = 1.2, stride = 1 },
	eagle = { speed = 0.3, room = 2, graze = 0, long = 0.8, stride = 0.2 },
	hawk = { speed = 6, room = 26, graze = 0, long = 0.8, stride = 1 },
	horsewar = { speed = 1, room = 4, graze = 0, long = 2.2, stride = 1.2 },
	camelraider = { speed = 2, room = 4, graze = 0, long = 2.6, stride = 1.6 }, -- JOB 1:15, only far off
	flying = { speed = 6, room = 26, graze = 0, long = 1, stride = 1 },
} :: { [string]: Kind }

-- Who is here, and about where.
local WANTED: { { kind: string, near: { number }, count: number } } = {
	{ kind = "sheep", near = { -26, -6 }, count = 5 },
	{ kind = "goat", near = { -14, -32 }, count = 3 },
	{ kind = "ox", near = { -42, -26 }, count = 2 },
	{ kind = "gazelle", near = { 12, 30 }, count = 4 },
	{ kind = "ibex", near = { 24, -44 }, count = 2 },
	{ kind = "lion", near = { -14, 2 }, count = 2 }, -- near the sheep, and no one is afraid
	{ kind = "leopard", near = { 16, -24 }, count = 1 },
	{ kind = "fox", near = { -20, 32 }, count = 1 },
	{ kind = "hare", near = { -30, 18 }, count = 3 },
	{ kind = "tortoise", near = { 2, 2 }, count = 2 },
	{ kind = "dove", near = { 2, -2 }, count = 5 },
	{ kind = "stork", near = { 8, 18 }, count = 2 },
}

type At = { number }
type Leg = { from: At, to: At, yaw: number, walk: number, rest: number, heights: { number } }
type Animal = { kind: string, home: At, legs: { Leg }, cycle: number, middle: At? }

local function chance(n: number): number
	local v = math.sin(n * 91.7 + 4.3) * 43758.5453
	return v - math.floor(v)
end
local function apart(a: At, b: At): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

local plants = Eden.plants()
-- Dry ground with nothing standing on it.
local function open(at: At, long: number): boolean
	if Eden.shore(at[1], at[2]) < 1.6 + long / 2 or math.max(math.abs(at[1]), math.abs(at[2])) > 58 then
		return false
	end
	local room = 0.9 + long / 2
	if Eden.inPlot(at[1], at[2], long / 2) then
		return false
	end
	for _, tree in { Eden.LIFE, Eden.KNOWLEDGE, Eden.SPAWN, Eden.GATE, Eden.RETURN } do
		if apart(tree, at) < room + 0.8 then
			return false
		end
	end
	for _, lookout in Eden.LOOKOUTS do
		if apart(lookout.at, at) < room + 0.5 then
			return false
		end
	end
	for _, plant in plants do
		if apart(plant.at, at) < room then
			return false
		end
	end
	return true
end
local function openWay(a: At, b: At, long: number): boolean
	local steps = math.ceil(apart(a, b) / 0.5)
	for i = 0, steps do
		local t = i / math.max(steps, 1)
		if not open({ a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t }, long) then
			return false
		end
	end
	return true
end

-- Three places to walk between, round a home, or nil when there is no way.
local function walks(home: At, kind: Kind, seed: number): { At }?
	local spots: { At } = {}
	for try = 1, 40 do
		local angle, out = chance(seed + try) * math.pi * 2, kind.room * (0.45 + 0.55 * chance(seed + try + 0.5))
		local spot = { home[1] + math.cos(angle) * out, home[2] + math.sin(angle) * out }
		local last, first = spots[#spots], spots[1]
		local good = not last or (apart(last, spot) > kind.room * 0.6 and openWay(last, spot, kind.long))
		good = good and open(spot, kind.long)
		if good and #spots == 2 then
			good = apart(first, spot) > kind.room * 0.6 and openWay(spot, first, kind.long)
		end
		if good then
			table.insert(spots, spot)
			if #spots == 3 then
				return spots
			end
		end
	end
	return nil
end

local function makeHerd(): { Animal }
	local herd: { Animal } = {}
	local seed = 0
	for _, want in WANTED do
		local kind = Animals.KINDS[want.kind]
		local made = 0
		for try = 0, 400 do
			if made >= want.count then
				break
			end
			seed += 7
			local out, angle = 0.8 * math.sqrt(try), try * 2.4
			local home = { want.near[1] + math.cos(angle) * out, want.near[2] + math.sin(angle) * out }
			local free = true
			for _, other in herd do -- homes never overlap, so animals never walk into each other
				free = free and apart(other.home, home) > kind.room + Animals.KINDS[other.kind].room + (kind.long + Animals.KINDS[other.kind].long) / 2
			end
			local spots = if free then walks(home, kind, seed) else nil
			if spots then
				local legs: { Leg }, cycle = {}, 0
				for i = 1, 3 do
					local a, b = spots[i], spots[i % 3 + 1]
					local heights = {}
					local steps = math.ceil(apart(a, b) / 0.5)
					for k = 0, steps do
						table.insert(heights, Eden.height(a[1] + (b[1] - a[1]) * k / steps, a[2] + (b[2] - a[2]) * k / steps))
					end
					local leg = { from = a, to = b, yaw = math.atan2(b[1] - a[1], b[2] - a[2]), walk = apart(a, b) / kind.speed, rest = 7 + 9 * chance(seed + i * 3), heights = heights }
					cycle += leg.walk + leg.rest
					table.insert(legs, leg)
				end
				table.insert(herd, { kind = want.kind, home = home, legs = legs, cycle = cycle })
				made += 1
			end
		end
	end
	for i = 1, 4 do -- storks high over the garden
		table.insert(herd, { kind = "flying", home = { 0, 0 }, legs = {}, cycle = 1, middle = { -6 + i * 2, -8 } })
	end
	return herd
end
Animals.HERD = makeHerd()

local function ease(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

export type Pose = { x: number, y: number, z: number, yaw: number, stride: number, swing: number, graze: number }

-- Where animal i is at time t (seconds), and what it is doing. "stride" is how
-- far through a step, in radians; "swing" and "graze" run from 0 to 1.
function Animals.pose(i: number, t: number): Pose
	local animal = Animals.HERD[i]
	local kind = Animals.KINDS[animal.kind]
	if animal.middle then
		local out = kind.room - i % 4 * 2.5
		local turn = t * kind.speed / out + (i % 4) * 0.22
		return {
			x = animal.middle[1] + math.cos(turn) * out,
			y = 21 + i % 4 + 1.5 * math.sin(t * 0.21 + i),
			z = animal.middle[2] + math.sin(turn) * out,
			yaw = -turn,
			stride = t * 3.2 + i,
			swing = ease(math.sin(t * 0.4 + i * 1.7) * 1.5 + 0.5), -- flap a while, then glide
			graze = 0,
		}
	end
	local left = (t + i * 13.7) % animal.cycle
	for k, leg in animal.legs do
		if left < leg.walk then
			local along = left / leg.walk
			local at = along * (#leg.heights - 1)
			local n = math.min(math.floor(at), #leg.heights - 2)
			local y = leg.heights[n + 1] + (leg.heights[n + 2] - leg.heights[n + 1]) * (at - n)
			return {
				x = leg.from[1] + (leg.to[1] - leg.from[1]) * along,
				y = y,
				z = leg.from[2] + (leg.to[2] - leg.from[2]) * along,
				yaw = leg.yaw,
				stride = left * kind.speed / kind.stride * math.pi,
				swing = math.min(ease(left / 0.4), ease((leg.walk - left) / 0.4)),
				graze = 0,
			}
		end
		left -= leg.walk
		if left < leg.rest then
			-- Put the head down, eat, lift it, then turn to the next place.
			local turning = ease((left - leg.rest + 1.8) / 1.8)
			local away = (animal.legs[k % #animal.legs + 1].yaw - leg.yaw + math.pi) % (math.pi * 2) - math.pi
			return {
				x = leg.to[1],
				y = leg.heights[#leg.heights],
				z = leg.to[2],
				yaw = leg.yaw + away * turning,
				stride = turning * math.pi * 3,
				swing = 0.35 * math.sin(turning * math.pi),
				graze = ease((left - 0.6) / 1.2) * ease((leg.rest - 2 - left) / 1.1),
			}
		end
		left -= leg.rest
	end
	error("unreachable")
end

-- Drawing --------------------------------------------------------------------
-- Every animal is drawn at its home, facing +Z.

type Kit = any
local draw: { [string]: (Kit, (string, At?) -> ()) -> () } = {}

-- Beasts of burden and others that only a story brings on; none is in the garden.
Animals.STORY = { "raven", "dovewing", "doveleaf", "donkey", "donkeyload", "donkeywood", "donkeyfamily", "serpentrod", "serpentfiery", "arkborne", "asssaddle", "assridden", "assdown", "frog", "angel", "sheepshorn", "sheepbrown", "goatspeck", "wolf", "camel", "camelload", "camelkneel", "camelkneelload", "camelrebekah", "cameldamsel", "camelrachel", "camelleah", "sheaf", "dreamsun", "dreammoon", "dreamstar", "oxfat", "oxlean", "horse", "chariot", "chariotjoseph", "wagon", "wagonload", "wagonbones", "wagonark", "wagonkin", "oxplough", "oxwild", "asswild", "ostrich", "eagle", "hawk", "horsewar", "camelraider" }

-- Four legs. "o" holds sizes: leg (length), w, h, l (body), r (leg thickness).
local function legs(kit: Kit, part: (string, At?) -> (), o: any)
	local hip = o.leg + o.h * 0.35
	for i, side in { -1, 1 } do
		for j, fore in { -1, 1 } do
			local x, z = side * o.w * 0.3, fore * o.l * 0.34
			part(if i == j then "legA" else "legB", { x, hip, z })
			kit.rod({ x, hip, z }, { x, o.r * 1.1, z }, o.r, o.color, true)
			kit.ball({ o.r * 2.5, o.r * 2, o.r * 3 }, { x, o.r, z + o.r * 0.3 }, o.foot or "hoof")
		end
	end
end
local function eyes(kit: Kit, x: number, y: number, z: number, size: number)
	for _, side in { -1, 1 } do
		kit.ball({ size * 0.6, size, size }, { side * x, y, z }, "hoof")
	end
end
local function ears(kit: Kit, x: number, y: number, z: number, size: At, color: string)
	for _, side in { -1, 1 } do
		kit.ball({ size[1], size[2], size[3] }, { side * x, y, z }, color)
	end
end

local function sheep(kit: Kit, part: (string, At?) -> (), fleece: string, under: string, face: string)
	legs(kit, part, { leg = 0.3, w = 0.5, h = 0.5, l = 0.9, r = 0.045, color = face })
	part("body")
	kit.ball({ 0.58, 0.56, 0.95 }, { 0, 0.6, 0 }, under)
	kit.ball({ 0.52, 0.5, 0.5 }, { 0, 0.66, 0.26 }, fleece)
	kit.ball({ 0.54, 0.5, 0.5 }, { 0, 0.64, -0.26 }, fleece)
	kit.ball({ 0.12, 0.26, 0.12 }, { 0, 0.52, -0.5 }, under)
	part("head", { 0, 0.74, 0.4 })
	kit.ball({ 0.3, 0.34, 0.34 }, { 0, 0.8, 0.46 }, fleece)
	kit.ball({ 0.2, 0.22, 0.34 }, { 0, 0.84, 0.64 }, face)
	kit.ball({ 0.24, 0.14, 0.2 }, { 0, 0.95, 0.54 }, fleece)
	ears(kit, 0.15, 0.86, 0.55, { 0.16, 0.07, 0.09 }, face)
	eyes(kit, 0.085, 0.88, 0.68, 0.04)
end
function draw.sheep(kit, part)
	sheep(kit, part, "white", "cloth", "wool")
end
function draw.sheepbrown(kit, part)
	sheep(kit, part, "ox", "wool", "hoof")
end
function draw.sheepshorn(kit, part) -- the fleece is off
	legs(kit, part, { leg = 0.3, w = 0.38, h = 0.4, l = 0.85, r = 0.045, color = "wool" })
	part("body")
	kit.ball({ 0.4, 0.42, 0.9 }, { 0, 0.58, 0 }, "cloth")
	kit.ball({ 0.08, 0.2, 0.08 }, { 0, 0.5, -0.46 }, "cloth")
	part("head", { 0, 0.7, 0.4 })
	kit.ball({ 0.2, 0.24, 0.3 }, { 0, 0.76, 0.44 }, "cloth")
	kit.ball({ 0.18, 0.2, 0.32 }, { 0, 0.82, 0.62 }, "wool")
	ears(kit, 0.14, 0.86, 0.55, { 0.16, 0.07, 0.09 }, "wool")
	eyes(kit, 0.085, 0.88, 0.68, 0.04)
end

function draw.goat(kit, part)
	legs(kit, part, { leg = 0.38, w = 0.4, h = 0.4, l = 0.85, r = 0.04, color = "woolDark" })
	part("body")
	kit.ball({ 0.42, 0.46, 0.95 }, { 0, 0.64, 0 }, "woolDark")
	kit.ball({ 0.43, 0.3, 0.5 }, { 0, 0.55, 0.05 }, "wool")
	kit.rod({ 0, 0.78, -0.44 }, { 0, 0.92, -0.52 }, 0.035, "woolDark")
	part("head", { 0, 0.74, 0.36 })
	kit.rod({ 0, 0.72, 0.36 }, { 0, 0.98, 0.5 }, 0.1, "woolDark")
	kit.ball({ 0.19, 0.2, 0.34 }, { 0, 1.02, 0.6 }, "woolDark")
	kit.ball({ 0.12, 0.12, 0.14 }, { 0, 0.98, 0.74 }, "wool")
	kit.ball({ 0.07, 0.18, 0.07 }, { 0, 0.86, 0.7 }, "wool") -- beard
	ears(kit, 0.14, 1.0, 0.52, { 0.1, 0.18, 0.06 }, "wool")
	eyes(kit, 0.08, 1.06, 0.62, 0.04)
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.05, 1.1, 0.54 }, { side * 0.08, 1.26, 0.46 }, { side * 0.13, 1.3, 0.32 } }, 0.028, { "horn" })
	end
end
function draw.goatspeck(kit, part)
	draw.goat(kit, part)
	part("body")
	for k, at in { { 0.17, 0.74, 0.22 }, { -0.18, 0.7, -0.05 }, { 0.16, 0.62, -0.28 }, { -0.12, 0.8, 0.28 }, { 0.06, 0.84, -0.12 }, { -0.16, 0.6, -0.34 } } do
		kit.ball({ 0.14, 0.15 + 0.03 * (k % 2), 0.2 }, at, "white")
	end
end

function draw.donkey(kit, part)
	legs(kit, part, { leg = 0.5, w = 0.5, h = 0.5, l = 1.15, r = 0.055, color = "donkey" })
	part("body")
	kit.ball({ 0.56, 0.62, 1.35 }, { 0, 0.92, 0 }, "donkey")
	kit.ball({ 0.5, 0.36, 1.1 }, { 0, 0.76, 0 }, "donkeyLight")
	kit.rod({ 0, 1.2, -0.45 }, { 0, 1.21, 0.4 }, 0.03, "woolDark", true) -- the dark line down its back
	kit.rod({ 0, 1.05, -0.64 }, { 0, 0.55, -0.74 }, 0.03, "donkey", true)
	kit.ball({ 0.1, 0.2, 0.1 }, { 0, 0.48, -0.74 }, "woolDark")
	part("head", { 0, 1.1, 0.5 })
	kit.rod({ 0, 1.05, 0.5 }, { 0, 1.42, 0.76 }, 0.15, "donkey")
	kit.rod({ 0, 1.24, 0.5 }, { 0, 1.56, 0.7 }, 0.05, "woolDark", true)
	kit.ball({ 0.27, 0.3, 0.4 }, { 0, 1.46, 0.84 }, "donkey")
	kit.ball({ 0.2, 0.21, 0.3 }, { 0, 1.36, 1.04 }, "donkeyLight")
	eyes(kit, 0.12, 1.5, 0.94, 0.05)
	for _, side in { -1, 1 } do
		kit.add("Ball", { 0.1, 0.4, 0.07 }, { side * 0.11, 1.74, 0.72 }, "donkey", { axis = { side * 0.25, 0.95, -0.1 } })
		kit.rod({ side * 0.14, 1.36, 0.82 }, { side * 0.12, 1.42, 0.98 }, 0.014, "red", true)
	end
	kit.rod({ -0.13, 1.34, 0.98 }, { 0.13, 1.34, 0.98 }, 0.014, "red", true)
end
function draw.donkeywood(kit, part) -- split wood on both sides, and a water skin (GEN 22:3)
	draw.donkey(kit, part)
	part("body")
	kit.ball({ 0.64, 0.5, 0.8 }, { 0, 1.02, 0 }, "redPale")
	for _, side in { -1, 1 } do
		for k = 0, 4 do
			kit.rod({ side * (0.38 + k % 2 * 0.1), 0.92 + k * 0.1, -0.5 }, { side * (0.38 + k % 2 * 0.1), 0.92 + k * 0.1, 0.5 }, 0.065, if k % 2 == 0 then "timber" else "bark", true)
		end
	end
	for _, z in { -0.28, 0.28 } do
		kit.rod({ -0.5, 1.4, z }, { 0.5, 1.4, z }, 0.03, "straw", true)
	end
	kit.ball({ 0.34, 0.26, 0.5 }, { 0, 1.4, 0 }, "leather")
end
-- "Moses took his wife and his sons, and set them upon an ass" (EXO 4:20).
function draw.donkeyfamily(kit, part)
	draw.donkeyload(kit, part)
	part("body")
	local function rider(x: number, y: number, z: number, s: number, robe: string, shawl: string?)
		kit.ball({ 0.56 * s, 0.34 * s, 0.44 * s }, { x, y, z }, robe)
		kit.ball({ 0.26 * s, 0.5 * s, 0.32 * s }, { x + 0.3 * s, y - 0.2 * s, z }, robe)
		kit.ball({ 0.38 * s, 0.56 * s, 0.28 * s }, { x, y + 0.3 * s, z }, robe)
		kit.ball({ 0.28 * s, 0.32 * s, 0.28 * s }, { x, y + 0.7 * s, z }, if shawl then "skin5" else "skin4")
		kit.ball({ 0.35 * s, 0.38 * s, 0.32 * s }, { x - 0.05, y + 0.75 * s, z - 0.03 }, shawl or "hair")
		if shawl then
			kit.ball({ 0.42 * s, 0.54 * s, 0.2 * s }, { x - 0.06, y + 0.4 * s, z - 0.12 }, shawl)
		end
		for _, side in { -0.06, 0.05 } do
			kit.ball({ 0.03, 0.06, 0.04 }, { x + 0.135 * s, y + 0.71 * s, z + side * s }, "hoof")
		end
	end
	rider(0, 1.36, -0.08, 1, "redPale", "indigo")
	rider(0.02, 1.34, 0.34, 0.56, "woolLight")
	rider(0.02, 1.34, -0.44, 0.66, "bluePale")
end

function draw.frog(kit, part)
	legs(kit, part, { leg = 0.05, w = 0.2, h = 0.05, l = 0.2, r = 0.03, color = "reed", foot = "leafDark" })
	part("body")
	kit.ball({ 0.28, 0.2, 0.32 }, { 0, 0.13, 0 }, "reed")
	kit.ball({ 0.2, 0.12, 0.24 }, { 0, 0.08, 0.04 }, "grassLight")
	part("head", { 0, 0.16, 0.1 })
	for _, side in { -0.07, 0.07 } do
		kit.ball({ 0.09, 0.09, 0.09 }, { side, 0.23, 0.1 }, "yellow")
		kit.ball({ 0.04, 0.05, 0.03 }, { side, 0.235, 0.145 }, "hoof")
	end
end

-- EXO 4:3, "it became a serpent": a long one, lying in bends with its head up.
function draw.serpentrod(kit, part)
	part("body")
	for k = 0, 25 do
		local t = k / 25
		local thick = 0.15 * (1 - 0.75 * t ^ 3)
		kit.ball({ thick, thick, thick * 1.5 }, { 0.16 * math.sin(k * 0.5), thick / 2, 0.32 - k * 0.058 }, if k % 4 == 0 then "serpentLight" else "serpent")
	end
	part("head", { 0, 0.08, 0.32 })
	for k = 0, 5 do
		kit.ball({ 0.14, 0.15, 0.14 }, { 0, 0.08 + k * 0.07, 0.34 + 0.06 * math.sin(k * 0.9) }, if k % 2 == 0 then "serpent" else "serpentLight")
	end
	kit.ball({ 0.15, 0.1, 0.22 }, { 0, 0.5, 0.42 }, "serpent")
	eyes(kit, 0.06, 0.53, 0.46, 0.03)
end

-- "The priests that bare the ark of the covenant" (JOS 3:17). It is covered with
-- "a cloth wholly of blue" (NUM 4:6), with its staves on their shoulders.
function draw.arkborne(kit, part)
	for i, side in { -1, 1 } do
		for j, fore in { -1, 1 } do
			local x, z = side * 0.42, fore * 1.15
			for k, leg in { -0.09, 0.09 } do
				part(if (i + j + k) % 2 == 0 then "legA" else "legB", { x + leg, 0.8, z })
				kit.rod({ x + leg, 0.8, z }, { x + leg, 0.08, z }, 0.05, "skin4", true)
				kit.ball({ 0.1, 0.09, 0.24 }, { x + leg, 0.05, z + 0.05 }, "leather")
			end
			part("body")
			for k = 0, 5 do -- the robe
				kit.add("Cylinder", { 0.52 - k * 0.045, 0.19, 0.5 - k * 0.045 }, { x, 0.43 + k * 0.18, z }, "linen")
			end
			kit.rod({ x + side * 0.16, 1.28, z }, { x - side * 0.05, 1.46, z + 0.14 }, 0.05, "linen", true)
			kit.ball({ 0.3, 0.33, 0.3 }, { x + side * 0.1, 1.62, z }, "skin4")
			kit.ball({ 0.34, 0.24, 0.34 }, { x + side * 0.1, 1.73, z - 0.02 }, "white")
			kit.ball({ 0.26, 0.17, 0.2 }, { x + side * 0.1, 1.5, z + 0.06 }, "hair")
			for _, e in { -1, 1 } do
				kit.ball({ 0.04, 0.06, 0.03 }, { x + side * 0.1 + e * 0.06, 1.64, z + 0.145 }, "hoof")
			end
		end
		kit.rod({ side * 0.3, 1.42, -1.6 }, { side * 0.3, 1.42, 1.6 }, 0.04, "gold")
	end
	part("body")
	kit.add("Block", { 0.5, 0.56, 1.06 }, { 0, 1.44, 0 }, "doorBlue")
	kit.add("Block", { 0.56, 0.3, 1.14 }, { 0, 1.22, 0 }, "doorBlue")
	kit.ball({ 0.46, 0.24, 0.9 }, { 0, 1.74, 0 }, "doorBlue")
end

-- Balaam's ass, "upon which thou hast ridden ever since I was thine" (NUM 22:30):
-- saddled, ridden, and fallen down. Paler than the rest, so that she is known.
local function saddle(kit: Kit)
	kit.ball({ 0.64, 0.36, 0.72 }, { 0, 1.1, -0.04 }, "red")
	kit.ball({ 0.5, 0.2, 0.46 }, { 0, 1.28, -0.06 }, "yellow")
	kit.rod({ -0.3, 0.8, 0 }, { 0.3, 0.8, 0 }, 0.04, "leather", true)
end
function draw.asssaddle(kit, part)
	local first = #kit.specs + 1
	draw.donkey(kit, part)
	for k = first, #kit.specs do
		local spec = kit.specs[k]
		spec.color = if spec.color == "donkey" then "dove" elseif spec.color == "donkeyLight" then "woolLight" else spec.color
	end
	part("body")
	saddle(kit)
end
function draw.assridden(kit, part)
	draw.asssaddle(kit, part)
	part("body") -- Balaam, as Folk draws him, seated
	kit.ball({ 0.5, 0.36, 0.5 }, { 0, 1.42, -0.1 }, "doorBlue")
	for _, side in { -1, 1 } do
		kit.rod({ side * 0.22, 1.36, 0 }, { side * 0.36, 0.86, 0.12 }, 0.1, "doorBlue", true)
		kit.ball({ 0.11, 0.1, 0.24 }, { side * 0.37, 0.76, 0.17 }, "leather")
		kit.rod({ side * 0.22, 1.82, -0.08 }, { side * 0.2, 1.48, 0.28 }, 0.06, "yellow", true)
		kit.ball({ 0.074, 0.09, 0.03 }, { side * 0.065, 2.13, 0.07 }, "white")
		kit.ball({ 0.046, 0.064, 0.026 }, { side * 0.062, 2.127, 0.083 }, "hair")
	end
	kit.ball({ 0.46, 0.66, 0.34 }, { 0, 1.7, -0.12 }, "doorBlue")
	kit.ball({ 0.48, 0.3, 0.36 }, { 0, 1.84, -0.13 }, "yellow")
	kit.ball({ 0.33, 0.36, 0.32 }, { 0, 2.12, -0.08 }, "skin5")
	kit.ball({ 0.39, 0.27, 0.38 }, { 0, 2.24, -0.115 }, "red")
	kit.ball({ 0.34, 0.36, 0.18 }, { 0, 2.08, -0.19 }, "red")
	kit.ball({ 0.28, 0.2, 0.24 }, { 0, 1.985, -0.03 }, "dove")
end
function draw.assdown(kit, part) -- "she fell down under Balaam" (NUM 22:27)
	local first = #kit.specs + 1
	draw.asssaddle(kit, part)
	for k = first, #kit.specs do
		local spec = kit.specs[k]
		if spec.move == "legA" or spec.move == "legB" then -- folded under
			spec.position[2] = math.min(spec.position[2], 0.1)
			spec.size = { 0.14, 0.14, 0.42 }
			spec.axis = nil
			spec.shape = "Ball"
		else
			spec.position[2] -= 0.5
		end
	end
	local moved = {}
	for k = first, #kit.specs do
		local pivot = kit.specs[k].pivot
		if pivot and not moved[pivot] then
			moved[pivot] = true
			pivot[2] = math.max(0.1, pivot[2] - 0.5)
		end
	end
end

-- NUM 21:6, "fiery serpents". The text does not say how they looked; these are
-- low, rust red and quick.
function draw.serpentfiery(kit, part)
	part("body")
	for k = 0, 17 do
		local t = k / 17
		local thick = 0.13 * (1 - 0.7 * t ^ 2.4)
		kit.ball({ thick, thick, thick * 1.5 }, { 0.13 * math.sin(k * 0.62), thick / 2, 0.3 - k * 0.055 }, if k % 3 == 0 then "flameDeep" else "rockRedDark")
	end
	part("head", { 0, 0.08, 0.3 })
	for k = 0, 2 do
		kit.ball({ 0.12, 0.12, 0.12 }, { 0, 0.08 + k * 0.06, 0.32 + 0.03 * k }, if k == 1 then "flameDeep" else "rockRedDark")
	end
	kit.ball({ 0.14, 0.09, 0.2 }, { 0, 0.24, 0.43 }, "rockRedDark")
	eyes(kit, 0.055, 0.27, 0.48, 0.028)
end

function draw.donkeyload(kit, part) -- with a striped pack cloth, rolls and jars
	draw.donkey(kit, part)
	part("body")
	kit.ball({ 0.66, 0.5, 0.8 }, { 0, 1.02, 0 }, "redPale")
	kit.ball({ 0.67, 0.46, 0.3 }, { 0, 1.03, 0 }, "yellow")
	kit.rod({ 0, 1.42, -0.42 }, { 0, 1.42, 0.42 }, 0.2, "tent")
	for _, side in { -1, 1 } do
		kit.ball({ 0.34, 0.5, 0.62 }, { side * 0.42, 1.0, 0 }, "woolTan")
		kit.rod({ side * 0.2, 1.36, -0.5 }, { side * 0.22, 1.36, 0.5 }, 0.04, "wood", true)
	end
	kit.add("Cylinder", { 0.46, 0.06, 0.46 }, { 0, 1.42, 0.2 }, "straw", { axis = { 0, 0, 1 } })
	kit.add("Cylinder", { 0.46, 0.06, 0.46 }, { 0, 1.42, -0.2 }, "straw", { axis = { 0, 0, 1 } })
end

-- A camel with one hump, standing or kneeling, bare, loaded, or with a rider
-- (GEN 24:61) whose mantle is "rider".
local function camel(kit: Kit, part: (string, At?) -> (), kneel: boolean, load: boolean, rider: { string }?)
	local up = if kneel then -0.92 else 0
	if kneel then
		for i, side in { -1, 1 } do
			for j, fore in { -1, 1 } do
				part(if i == j then "legA" else "legB", { side * 0.2, 0.3, fore * 0.55 })
				kit.rod({ side * 0.27, 0.12, fore * 0.55 - 0.28 }, { side * 0.27, 0.12, fore * 0.55 + 0.28 }, 0.085, "camelDark")
			end
		end
	else
		legs(kit, part, { leg = 1.05, w = 0.62, h = 0.62, l = 1.5, r = 0.075, color = "camel", foot = "camelDark" })
	end
	part("body")
	kit.ball({ 0.74, 0.82, 1.8 }, { 0, 1.36 + up, 0 }, "camel")
	kit.ball({ 0.6, 0.5, 1.2 }, { 0, 1.14 + up, 0.1 }, "camelDark")
	kit.ball({ 0.46, 0.72, 0.74 }, { 0, 1.86 + up, -0.08 }, "camelDark")
	kit.rod({ 0, 1.4 + up, -0.86 }, { 0, 0.98 + up, -0.98 }, 0.03, "camel", true)
	kit.ball({ 0.1, 0.18, 0.1 }, { 0, 0.92 + up, -0.99 }, "camelDark")
	if load or rider then
		kit.ball({ 0.82, 0.36, 1.06 }, { 0, 1.62 + up, -0.06 }, "redPale")
		kit.ball({ 0.83, 0.3, 0.3 }, { 0, 1.62 + up, -0.06 }, "yellow")
		for _, z in { -0.5, 0.4 } do
			kit.rod({ -0.3, 1.74 + up, z }, { 0.3, 1.74 + up, z }, 0.04, "wood", true)
		end
	end
	if load then
		for _, side in { -1, 1 } do
			kit.ball({ 0.42, 0.66, 0.9 }, { side * 0.54, 1.46 + up, -0.06 }, if side > 0 then "indigo" else "woolTan")
			kit.rod({ side * 0.62, 1.2 + up, -0.06 }, { side * 0.66, 1.72 + up, -0.06 }, 0.05, "cloth", true)
		end
		kit.ball({ 0.5, 0.3, 0.32 }, { 0, 2.26 + up, -0.06 }, "leather")
	end
	part("head", { 0, 1.5 + up, 0.75 })
	kit.chain({ { 0, 1.42 + up, 0.72 }, { 0, 1.36 + up, 1.12 }, { 0, 1.72 + up, 1.38 }, { 0, 2.12 + up, 1.4 } }, 0.13, { "camel" })
	kit.ball({ 0.28, 0.3, 0.46 }, { 0, 2.2 + up, 1.52 }, "camel")
	kit.ball({ 0.22, 0.2, 0.3 }, { 0, 2.12 + up, 1.76 }, "cloth")
	ears(kit, 0.12, 2.36 + up, 1.36, { 0.07, 0.13, 0.06 }, "camelDark")
	eyes(kit, 0.125, 2.25 + up, 1.6, 0.06)
	for _, side in { -1, 1 } do
		kit.rod({ side * 0.12, 2.3 + up, 1.42 }, { side * 0.1, 2.06 + up, 1.72 }, 0.014, "red", true)
	end
	if rider then -- sitting sideways on the saddle, as she travels
		part("body")
		kit.ball({ 0.62, 0.36, 0.5 }, { 0.1, 2.3 + up, -0.06 }, rider[1])
		kit.ball({ 0.3, 0.6, 0.36 }, { 0.36, 2.06 + up, -0.02 }, rider[1])
		kit.ball({ 0.42, 0.6, 0.3 }, { 0, 2.62 + up, -0.06 }, rider[1])
		kit.ball({ 0.3, 0.34, 0.3 }, { 0.02, 3.06 + up, -0.04 }, "skin3")
		kit.ball({ 0.38, 0.42, 0.34 }, { -0.03, 3.1 + up, -0.1 }, rider[2])
		kit.ball({ 0.46, 0.6, 0.2 }, { -0.04, 2.74 + up, -0.2 }, rider[2])
		for _, z in { -0.07, 0.05 } do
			kit.ball({ 0.03, 0.07, 0.05 }, { 0.165, 3.07 + up, z }, "hoof")
		end
	end
end
function draw.camel(kit, part)
	camel(kit, part, false, false)
end
function draw.camelload(kit, part)
	camel(kit, part, false, true)
end
function draw.camelkneel(kit, part)
	camel(kit, part, true, false)
end
function draw.camelkneelload(kit, part)
	camel(kit, part, true, true)
end
function draw.camelrebekah(kit, part)
	camel(kit, part, false, false, { "yellow", "doorBlue" })
end
function draw.camelrachel(kit, part)
	camel(kit, part, false, false, { "bluePale", "red" })
end
function draw.camelleah(kit, part)
	camel(kit, part, false, false, { "woolTan", "indigo" })
end
function draw.cameldamsel(kit, part)
	camel(kit, part, false, false, { "redPale", "cloth" })
end

-- A tall shape of light, with no face and no wings: GEN 28:12 does not say what
-- the angels looked like.
function draw.angel(kit, part)
	part("body")
	local first = #kit.specs + 1
	kit.ball({ 0.86, 2.9, 0.6 }, { 0, 1.45, 0 }, "glory")
	kit.ball({ 0.66, 1.5, 0.46 }, { 0, 2.2, 0 }, "glory")
	kit.ball({ 0.34, 0.44, 0.34 }, { 0, 3.08, 0 }, "glory")
	for k = first, #kit.specs do
		kit.specs[k].name = "Glory"
	end
end

-- A sheaf of barley, bound in the middle (GEN 37:7).
function draw.sheaf(kit, part)
	part("body")
	for k = 0, 11 do
		local a = k * math.pi / 6
		local x, z = math.cos(a), math.sin(a)
		kit.rod({ x * 0.3, 0, z * 0.3 }, { x * 0.1, 0.62, z * 0.1 }, 0.06, if k % 2 == 0 then "straw" else "barley", true)
		kit.rod({ x * 0.1, 0.6, z * 0.1 }, { x * 0.36, 1.35, z * 0.36 }, 0.05, if k % 2 == 0 then "barley" else "straw", true)
		kit.ball({ 0.13, 0.3, 0.13 }, { x * 0.4, 1.45, z * 0.4 }, "barley")
	end
	kit.ball({ 0.6, 0.6, 0.6 }, { 0, 1.2, 0 }, "barley")
	kit.add("Cylinder", { 0.34, 0.12, 0.34 }, { 0, 0.62, 0 }, "bark")
end
-- GEN 37:9, "the sun and the moon and the eleven stars". Each stands well above
-- the point it bows about, so that its whole light comes down.
local function shine(kit: any, part: any, size: number, high: number, rays: number)
	part("body")
	kit.add("Ball", { size, size, size }, { 0, high, 0 }, "glory", { name = "Glory" })
	for k = 1, rays do
		local a = k * math.pi * 2 / rays
		kit.add("Ball", { size * 0.12, size * 0.62, size * 0.12 }, { math.sin(a) * size * 0.75, high + math.cos(a) * size * 0.75, 0 }, "flameLight", { axis = { math.sin(a), math.cos(a), 0 }, name = "Glory" })
	end
end
function draw.dreamsun(kit, part)
	shine(kit, part, 5, 7, 12)
	kit.add("Ball", { 5.3, 5.3, 4 }, { 0, 7, 0 }, "gold", { name = "Glory" })
end
function draw.dreammoon(kit, part)
	part("body")
	kit.add("Ball", { 3.6, 3.6, 3.2 }, { 0, 6, 0 }, "snow", { name = "Glory" })
	kit.add("Ball", { 3.1, 3.1, 0.6 }, { 0.5, 6.1, 1.4 }, "snowShade", { name = "Glory" })
end
function draw.dreamstar(kit, part)
	shine(kit, part, 0.9, 4, 5)
end

function draw.ox(kit, part)
	legs(kit, part, { leg = 0.62, w = 0.8, h = 0.8, l = 1.75, r = 0.095, color = "oxDark" })
	part("body")
	kit.ball({ 0.84, 0.95, 1.9 }, { 0, 1.15, 0 }, "ox")
	kit.ball({ 0.8, 0.95, 0.9 }, { 0, 1.28, 0.5 }, "oxDark") -- heavy shoulders
	kit.ball({ 0.1, 0.8, 0.1 }, { 0, 1.0, -0.94 }, "ox")
	kit.ball({ 0.15, 0.26, 0.15 }, { 0, 0.6, -0.95 }, "oxDark")
	part("head", { 0, 1.35, 0.75 })
	kit.ball({ 0.52, 0.62, 0.75 }, { 0, 1.35, 0.98 }, "oxDark")
	kit.ball({ 0.4, 0.44, 0.66 }, { 0, 1.4, 1.36 }, "ox")
	kit.ball({ 0.32, 0.28, 0.24 }, { 0, 1.3, 1.64 }, "horn")
	ears(kit, 0.28, 1.46, 1.18, { 0.24, 0.1, 0.12 }, "ox")
	eyes(kit, 0.18, 1.48, 1.44, 0.07)
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.14, 1.58, 1.24 }, { side * 0.42, 1.66, 1.28 }, { side * 0.5, 1.82, 1.46 }, { side * 0.42, 1.98, 1.56 } }, 0.05, { "horn" })
	end
end

-- "kine, well favoured and fatfleshed", and "ill favoured and leanfleshed".
function draw.oxfat(kit, part)
	legs(kit, part, { leg = 0.58, w = 0.95, h = 0.9, l = 1.75, r = 0.11, color = "cloth" })
	part("body")
	kit.ball({ 1.12, 1.14, 2.0 }, { 0, 1.18, 0 }, "ox")
	kit.ball({ 1.02, 0.9, 1.0 }, { 0, 1.32, 0.45 }, "ox")
	kit.ball({ 0.9, 0.7, 1.3 }, { 0, 0.98, -0.05 }, "cloth")
	kit.ball({ 0.15, 0.26, 0.15 }, { 0, 0.6, -0.98 }, "oxDark")
	part("head", { 0, 1.35, 0.75 })
	kit.ball({ 0.56, 0.64, 0.7 }, { 0, 1.38, 1.0 }, "ox")
	kit.ball({ 0.42, 0.44, 0.6 }, { 0, 1.42, 1.36 }, "ox")
	kit.ball({ 0.34, 0.28, 0.24 }, { 0, 1.32, 1.62 }, "cloth")
	ears(kit, 0.28, 1.46, 1.18, { 0.24, 0.1, 0.12 }, "ox")
	eyes(kit, 0.18, 1.5, 1.44, 0.08)
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.14, 1.6, 1.24 }, { side * 0.4, 1.74, 1.26 }, { side * 0.42, 2.02, 1.34 } }, 0.05, { "horn" })
	end
end
function draw.oxlean(kit, part)
	legs(kit, part, { leg = 0.68, w = 0.5, h = 0.55, l = 1.6, r = 0.055, color = "camelDark" })
	part("body")
	kit.ball({ 0.4, 0.6, 1.7 }, { 0, 1.16, 0 }, "camelDark")
	for k = -2, 2 do -- ribs
		kit.rod({ -0.21, 1.3, k * 0.17 }, { -0.19, 0.98, k * 0.17 + 0.03 }, 0.022, "wool", true)
		kit.rod({ 0.21, 1.3, k * 0.17 }, { 0.19, 0.98, k * 0.17 + 0.03 }, 0.022, "wool", true)
	end
	kit.ball({ 0.46, 0.26, 0.26 }, { 0, 1.36, -0.6 }, "camelDark") -- hip bones
	kit.rod({ 0, 1.3, -0.8 }, { 0, 0.8, -0.9 }, 0.025, "oxDark")
	part("head", { 0, 1.25, 0.7 })
	kit.rod({ 0, 1.2, 0.7 }, { 0, 1.2, 1.1 }, 0.13, "camelDark")
	kit.ball({ 0.28, 0.32, 0.62 }, { 0, 1.2, 1.34 }, "camelDark")
	ears(kit, 0.2, 1.28, 1.12, { 0.22, 0.08, 0.1 }, "camelDark")
	eyes(kit, 0.13, 1.28, 1.36, 0.06)
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.1, 1.36, 1.16 }, { side * 0.3, 1.44, 1.16 }, { side * 0.3, 1.66, 1.26 } }, 0.032, { "horn" })
	end
end

function draw.horse(kit, part)
	legs(kit, part, { leg = 0.8, w = 0.5, h = 0.6, l = 1.4, r = 0.06, color = "ox" })
	part("body")
	kit.ball({ 0.56, 0.66, 1.55 }, { 0, 1.2, 0 }, "ox")
	kit.ball({ 0.54, 0.7, 0.6 }, { 0, 1.24, 0.46 }, "ox")
	kit.chain({ { 0, 1.36, -0.72 }, { 0, 1.1, -0.92 }, { 0, 0.66, -0.94 } }, 0.07, { "hoof" })
	kit.ball({ 0.6, 0.2, 0.7 }, { 0, 1.46, 0.1 }, "red") -- a cloth on its back
	part("head", { 0, 1.4, 0.6 })
	kit.chain({ { 0, 1.36, 0.6 }, { 0, 1.72, 0.92 }, { 0, 1.92, 1.02 } }, 0.15, { "ox" })
	kit.ball({ 0.24, 0.28, 0.34 }, { 0, 1.96, 1.08 }, "ox")
	kit.ball({ 0.18, 0.2, 0.44 }, { 0, 1.84, 1.32 }, "ox")
	kit.chain({ { 0, 1.6, 0.6 }, { 0, 1.92, 0.82 }, { 0, 2.12, 0.98 } }, 0.06, { "hoof" })
	ears(kit, 0.08, 2.14, 1.02, { 0.06, 0.14, 0.05 }, "ox")
	eyes(kit, 0.11, 1.98, 1.16, 0.06)
	for k = 0, 2 do -- plumes
		kit.ball({ 0.07, 0.24, 0.07 }, { (k - 1) * 0.06, 2.28, 1.04 }, if k == 1 then "turquoise" else "red")
	end
end

-- What draws a car, side by side, moved to its place in front.
local function team(kit: Kit, part: (string, At?) -> (), who: string, apart: number, ahead: number)
	for _, side in { -1, 1 } do
		local first = #kit.specs + 1
		draw[who](kit, part)
		local moved = {}
		for i = first, #kit.specs do
			local spec = kit.specs[i]
			spec.position[1] += side * apart
			spec.position[3] += ahead
			local pivot = spec.pivot
			if pivot and not moved[pivot] then
				moved[pivot] = true
				pivot[1] += side * apart
				pivot[3] += ahead
			end
		end
	end
end
local function wheels(kit: Kit, wide: number, r: number, z: number, spokes: number, color: string)
	for _, side in { -1, 1 } do
		local x = side * wide
		kit.add("Cylinder", { r * 2, 0.07, r * 2 }, { x, r, z }, color, { axis = { 1, 0, 0 } })
		kit.add("Cylinder", { r * 1.72, 0.08, r * 1.72 }, { x, r, z }, "timberDark", { axis = { 1, 0, 0 } })
		for k = 0, spokes - 1 do
			local a = math.pi * k / spokes
			local dy, dz = math.cos(a) * r * 0.9, math.sin(a) * r * 0.9
			kit.rod({ x + side * 0.05, r - dy, z - dz }, { x + side * 0.05, r + dy, z + dz }, 0.03, color, true)
		end
		kit.ball({ 0.16, 0.2, 0.2 }, { x + side * 0.05, r, z }, color)
	end
end
-- Somebody standing in it, from the knees up.
local function rider(kit: Kit, x: number, y: number, z: number, robe: string, skin: string, beads: string)
	kit.ball({ 0.44, 0.9, 0.36 }, { x, y + 0.75, z }, robe)
	kit.ball({ 0.5, 0.3, 0.32 }, { x, y + 1.12, z }, robe)
	kit.add("Cylinder", { 0.34, 0.06, 0.34 }, { x, y + 1.28, z }, beads)
	kit.ball({ 0.32, 0.35, 0.31 }, { x, y + 1.5, z }, skin)
	kit.ball({ 0.39, 0.28, 0.38 }, { x, y + 1.62, z - 0.03 }, "wig")
	kit.ball({ 0.36, 0.36, 0.2 }, { x, y + 1.46, z - 0.1 }, "wig")
	for _, side in { -1, 1 } do
		kit.rod({ x + side * 0.24, y + 1.12, z }, { x + side * 0.2, y + 0.86, z + 0.3 }, 0.045, skin)
		kit.ball({ 0.04, 0.06, 0.03 }, { x + side * 0.062, y + 1.51, z + 0.155 }, "hair")
	end
end
local function car(kit: Kit, part: (string, At?) -> (), lord: boolean)
	team(kit, part, "horse", 0.42, 1.2)
	part("body")
	local z = -1.2
	wheels(kit, 0.78, 0.5, z - 0.2, 3, "gold")
	kit.rod({ -0.75, 0.5, z - 0.2 }, { 0.75, 0.5, z - 0.2 }, 0.05, "timber", true)
	kit.add("Block", { 1.3, 0.08, 1.0 }, { 0, 0.6, z }, "timber")
	kit.add("Block", { 1.3, 0.7, 0.08 }, { 0, 0.98, z + 0.48 }, "red")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.07, 0.6, 0.9 }, { side * 0.63, 0.92, z + 0.04 }, "red")
		kit.add("Block", { 0.09, 0.07, 0.96 }, { side * 0.63, 1.25, z + 0.04 }, "gold")
		kit.ball({ 0.04, 0.3, 0.3 }, { side * 0.67, 0.95, z + 0.1 }, "turquoise")
	end
	kit.add("Block", { 1.34, 0.08, 0.1 }, { 0, 1.35, z + 0.48 }, "gold")
	kit.ball({ 0.4, 0.4, 0.05 }, { 0, 1.0, z + 0.53 }, "turquoise")
	kit.rod({ 0, 0.62, z + 0.4 }, { 0, 1.1, 1.5 }, 0.045, "timber", true)
	kit.rod({ -0.6, 1.42, 1.62 }, { 0.6, 1.42, 1.62 }, 0.045, "gold", true)
	rider(kit, -0.3, 0.6, z + 0.14, "linenShade", "skin6", "leather")
	for _, side in { -1, 1 } do
		kit.rod({ -0.3 + side * 0.18, 1.46, z + 0.44 }, { side * 0.42, 1.7, 2.1 }, 0.014, "leather", true)
	end
	if lord then
		rider(kit, 0.3, 0.66, z + 0.1, "linen", "skin3", "gold")
		kit.add("Cylinder", { 0.42, 0.05, 0.42 }, { 0.3, 1.87, z + 0.1 }, "gold")
	end
end
function draw.chariot(kit, part)
	car(kit, part, false)
end
function draw.chariotjoseph(kit, part)
	car(kit, part, true)
end

-- A cart with two solid wheels and a pair of oxen.
local function cart(kit: Kit, part: (string, At?) -> (), carries: string?)
	team(kit, part, "ox", 0.52, 1.5)
	part("body")
	local z = -1.4
	wheels(kit, 0.98, 0.56, z, 2, "timber")
	kit.rod({ -0.95, 0.56, z }, { 0.95, 0.56, z }, 0.07, "timberDark", true)
	kit.add("Block", { 1.6, 0.12, 2.5 }, { 0, 0.78, z }, "timber")
	for _, side in { -1, 1 } do
		kit.add("Block", { 0.08, 0.5, 2.5 }, { side * 0.78, 1.08, z }, "timberDark")
	end
	kit.add("Block", { 1.6, 0.5, 0.08 }, { 0, 1.08, z - 1.22 }, "timberDark")
	kit.rod({ 0, 0.8, z + 1.2 }, { 0, 1.2, 1.7 }, 0.06, "timber", true)
	kit.rod({ -0.8, 1.66, 2.1 }, { 0.8, 1.66, 2.1 }, 0.07, "timberDark", true)
	if carries == "load" then
		for k = 0, 5 do
			kit.ball({ 0.62, 0.6, 0.62 }, { (k % 2 - 0.5) * 0.7, 1.1 + 0.1 * (k % 3), z - 0.8 + k // 2 * 0.8 }, if k % 2 == 0 then "woolTan" else "cloth")
		end
		kit.ball({ 0.7, 0.4, 0.8 }, { 0, 1.6, z }, "redPale")
	elseif carries == "bones" then -- "he was put in a coffin in Egypt" (GEN 50:26)
		kit.add("Block", { 0.8, 0.5, 2 }, { 0, 1.12, z }, "straw")
		kit.add("Block", { 0.88, 0.12, 2.1 }, { 0, 1.42, z }, "timberDark")
		for k = 0, 3 do
			kit.add("Block", { 0.83, 0.52, 0.1 }, { 0, 1.12, z - 0.78 + k * 0.52 }, if k % 2 == 0 then "turquoise" else "red")
		end
	elseif carries == "ark" then -- "they set the ark of God upon a new cart" (2SA 6:3), under "a cloth wholly of blue" (NUM 4:6)
		kit.add("Block", { 0.8, 0.12, 1.8 }, { 0, 0.92, z }, "timber")
		kit.add("Block", { 0.66, 0.6, 1.3 }, { 0, 1.3, z }, "doorBlue")
		kit.ball({ 0.6, 0.24, 1.2 }, { 0, 1.62, z }, "doorBlue")
		for _, side in { -1, 1 } do
			kit.rod({ side * 0.3, 1.2, z - 0.9 }, { side * 0.3, 1.2, z + 0.9 }, 0.035, "gold")
		end
	elseif carries == "kin" then
		for k, it in { { -0.36, -0.6, "yellow", "redPale", 1 }, { 0.36, -0.3, "bluePale", "cloth", 1 }, { -0.3, 0.3, "redPale", "hair", 0.7 }, { 0.34, 0.5, "yellow", "hair", 0.62 } } do
			local x, dz, robe, shawl, size = it[1] :: number, z + (it[2] :: number), it[3] :: string, it[4] :: string, it[5] :: number
			kit.ball({ 0.5 * size, 0.66 * size, 0.46 * size }, { x, 0.86 + 0.34 * size, dz }, robe)
			kit.ball({ 0.31 * size, 0.34 * size, 0.3 * size }, { x, 0.86 + 0.84 * size, dz + 0.02 }, if k % 2 == 0 then "skin4" else "skin3")
			kit.ball({ 0.4 * size, 0.4 * size, 0.34 * size }, { x, 0.86 + 0.9 * size, dz - 0.06 }, shawl)
		end
	end
end
function draw.wagon(kit, part)
	cart(kit, part, nil)
end
function draw.wagonload(kit, part)
	cart(kit, part, "load")
end
function draw.wagonbones(kit, part)
	cart(kit, part, "bones")
end
function draw.wagonark(kit, part)
	cart(kit, part, "ark")
end
function draw.wagonkin(kit, part)
	cart(kit, part, "kin")
end

function draw.gazelle(kit, part)
	legs(kit, part, { leg = 0.5, w = 0.3, h = 0.3, l = 0.8, r = 0.028, color = "gazelle" })
	part("body")
	kit.ball({ 0.3, 0.36, 0.88 }, { 0, 0.72, 0 }, "gazelle")
	kit.ball({ 0.28, 0.24, 0.72 }, { 0, 0.63, 0 }, "white")
	kit.ball({ 0.16, 0.2, 0.1 }, { 0, 0.74, -0.42 }, "white")
	kit.ball({ 0.05, 0.16, 0.05 }, { 0, 0.76, -0.47 }, "hoof")
	part("head", { 0, 0.8, 0.34 })
	kit.rod({ 0, 0.78, 0.34 }, { 0, 1.12, 0.48 }, 0.07, "gazelle")
	kit.ball({ 0.15, 0.17, 0.28 }, { 0, 1.18, 0.56 }, "gazelle")
	kit.ball({ 0.1, 0.1, 0.12 }, { 0, 1.14, 0.68 }, "white")
	ears(kit, 0.1, 1.24, 0.46, { 0.07, 0.18, 0.05 }, "gazelle")
	eyes(kit, 0.065, 1.21, 0.6, 0.04)
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.035, 1.25, 0.52 }, { side * 0.07, 1.4, 0.46 }, { side * 0.06, 1.54, 0.46 } }, 0.016, { "hoof" })
	end
end

function draw.ibex(kit, part)
	legs(kit, part, { leg = 0.46, w = 0.46, h = 0.46, l = 1.0, r = 0.045, color = "woolDark" })
	part("body")
	kit.ball({ 0.46, 0.5, 1.1 }, { 0, 0.76, 0 }, "woolLight")
	kit.ball({ 0.42, 0.3, 0.8 }, { 0, 0.64, 0 }, "cloth")
	kit.ball({ 0.06, 0.16, 0.06 }, { 0, 0.88, -0.54 }, "woolDark")
	part("head", { 0, 0.86, 0.42 })
	kit.rod({ 0, 0.84, 0.42 }, { 0, 1.12, 0.58 }, 0.11, "woolLight")
	kit.ball({ 0.2, 0.22, 0.36 }, { 0, 1.18, 0.68 }, "woolLight")
	kit.ball({ 0.08, 0.2, 0.08 }, { 0, 1.0, 0.78 }, "woolDark")
	ears(kit, 0.14, 1.2, 0.58, { 0.12, 0.07, 0.07 }, "woolLight")
	eyes(kit, 0.085, 1.22, 0.72, 0.04)
	for _, side in { -1, 1 } do -- long ridged horns, sweeping back
		kit.chain({ { side * 0.06, 1.28, 0.62 }, { side * 0.09, 1.56, 0.54 }, { side * 0.13, 1.72, 0.32 }, { side * 0.17, 1.7, 0.08 }, { side * 0.19, 1.56, -0.06 } }, 0.04, { "wool", "woolDark" })
	end
end

local function cat(kit: Kit, part: (string, At?) -> (), color: string, size: number)
	local s = size
	legs(kit, part, { leg = 0.42 * s, w = 0.5 * s, h = 0.46 * s, l = 1.3 * s, r = 0.075 * s, color = color, foot = color })
	part("body")
	kit.ball({ 0.5 * s, 0.52 * s, 1.45 * s }, { 0, 0.72 * s, 0 }, color)
	kit.chain({ { 0, 0.8 * s, -0.66 * s }, { 0, 0.6 * s, -0.92 * s }, { 0, 0.5 * s, -1.2 * s }, { 0, 0.62 * s, -1.42 * s } }, 0.04 * s, { color })
end
local function catHead(kit: Kit, color: string, s: number)
	kit.ball({ 0.36 * s, 0.36 * s, 0.38 * s }, { 0, 1.02 * s, 0.86 * s }, color)
	kit.ball({ 0.22 * s, 0.18 * s, 0.2 * s }, { 0, 0.95 * s, 1.03 * s }, "cloth")
	kit.ball({ 0.09 * s, 0.06 * s, 0.06 * s }, { 0, 1.01 * s, 1.12 * s }, "hoof")
	ears(kit, 0.14 * s, 1.19 * s, 0.8 * s, { 0.12 * s, 0.13 * s, 0.07 * s }, color)
	for _, side in { -1, 1 } do
		kit.ball({ 0.05 * s, 0.06 * s, 0.03 * s }, { side * 0.085 * s, 1.07 * s, 1.03 * s }, "hoof")
	end
end

function draw.lion(kit, part)
	cat(kit, part, "lion", 1.15)
	kit.ball({ 0.16, 0.2, 0.18 }, { 0, 0.74, -1.66 }, "mane")
	part("head", { 0, 0.95, 0.7 })
	kit.ball({ 0.72, 0.78, 0.5 }, { 0, 1.08, 0.78 }, "mane")
	kit.ball({ 0.56, 0.6, 0.6 }, { 0, 0.9, 0.62 }, "mane")
	catHead(kit, "lion", 1.15)
end

function draw.leopard(kit, part)
	cat(kit, part, "leopard", 0.9)
	for k = 0, 13 do -- rosettes, drawn as soft dark spots
		local side, z = if k % 2 == 0 then 1 else -1, (k // 2 - 3) * 0.16 + 0.05 * kit.uneven(k)
		local up = 0.3 + 0.75 * math.abs(kit.uneven(k * 3 + 1))
		local around = math.sqrt(math.max(0, 1 - (z / 0.66) ^ 2))
		kit.ball({ 0.06, 0.09, 0.11 }, { side * math.cos(up) * 0.215 * around, 0.65 + math.sin(up) * 0.225 * around, z }, "oxDark")
	end
	part("head", { 0, 0.75, 0.55 })
	kit.ball({ 0.3, 0.34, 0.44 }, { 0, 0.8, 0.6 }, "leopard")
	catHead(kit, "leopard", 0.9)
end

function draw.wolf(kit, part)
	legs(kit, part, { leg = 0.44, w = 0.34, h = 0.36, l = 0.95, r = 0.045, color = "wolf" })
	part("body")
	kit.ball({ 0.36, 0.42, 1.0 }, { 0, 0.66, 0 }, "wolf")
	kit.ball({ 0.4, 0.44, 0.4 }, { 0, 0.72, 0.3 }, "woolDark")
	kit.ball({ 0.16, 0.17, 0.56 }, { 0, 0.56, -0.66 }, "woolDark")
	part("head", { 0, 0.8, 0.42 })
	kit.ball({ 0.28, 0.28, 0.32 }, { 0, 0.9, 0.56 }, "wolf")
	kit.ball({ 0.14, 0.13, 0.28 }, { 0, 0.85, 0.76 }, "wool")
	kit.ball({ 0.05, 0.05, 0.05 }, { 0, 0.88, 0.9 }, "hoof")
	ears(kit, 0.09, 1.08, 0.52, { 0.08, 0.18, 0.05 }, "wolf")
	eyes(kit, 0.08, 0.95, 0.68, 0.04)
end

function draw.fox(kit, part)
	legs(kit, part, { leg = 0.2, w = 0.24, h = 0.24, l = 0.55, r = 0.025, color = "hoof" })
	part("body")
	kit.ball({ 0.24, 0.25, 0.62 }, { 0, 0.36, 0 }, "fox")
	kit.ball({ 0.15, 0.16, 0.42 }, { 0, 0.34, -0.46 }, "fox")
	kit.ball({ 0.1, 0.1, 0.16 }, { 0, 0.34, -0.66 }, "white")
	part("head", { 0, 0.42, 0.24 })
	kit.ball({ 0.21, 0.2, 0.22 }, { 0, 0.5, 0.34 }, "fox")
	kit.ball({ 0.09, 0.08, 0.2 }, { 0, 0.47, 0.46 }, "white")
	kit.ball({ 0.035, 0.035, 0.035 }, { 0, 0.49, 0.56 }, "hoof")
	ears(kit, 0.07, 0.62, 0.32, { 0.07, 0.15, 0.04 }, "fox")
	eyes(kit, 0.07, 0.53, 0.42, 0.03)
end

function draw.hare(kit, part)
	legs(kit, part, { leg = 0.06, w = 0.15, h = 0.14, l = 0.26, r = 0.02, color = "hare", foot = "hare" })
	part("body")
	kit.ball({ 0.17, 0.2, 0.34 }, { 0, 0.16, -0.02 }, "hare")
	kit.ball({ 0.08, 0.08, 0.08 }, { 0, 0.18, -0.19 }, "white")
	part("head", { 0, 0.22, 0.12 })
	kit.ball({ 0.12, 0.12, 0.16 }, { 0, 0.28, 0.16 }, "hare")
	ears(kit, 0.035, 0.41, 0.11, { 0.04, 0.2, 0.03 }, "hare")
	eyes(kit, 0.05, 0.3, 0.19, 0.025)
end

function draw.tortoise(kit, part)
	legs(kit, part, { leg = 0.05, w = 0.28, h = 0.06, l = 0.3, r = 0.028, color = "tortoise", foot = "tortoise" })
	part("body")
	kit.ball({ 0.3, 0.1, 0.38 }, { 0, 0.09, 0 }, "shellLight")
	kit.ball({ 0.28, 0.26, 0.36 }, { 0, 0.12, 0 }, "shell")
	for k = 0, 4 do
		local a = k * 1.257
		kit.ball({ 0.1, 0.05, 0.1 }, { math.sin(a) * 0.075, 0.222, math.cos(a) * 0.1 }, "shellLight")
	end
	part("head", { 0, 0.1, 0.16 })
	kit.ball({ 0.08, 0.08, 0.14 }, { 0, 0.12, 0.22 }, "tortoise")
	eyes(kit, 0.032, 0.14, 0.26, 0.016)
end

local function twoLegs(kit: Kit, part: (string, At?) -> (), hip: number, x: number, r: number, color: string)
	for i, side in { -1, 1 } do
		part(if i == 1 then "legA" else "legB", { side * x, hip, 0 })
		kit.rod({ side * x, hip, 0 }, { side * x, r, 0 }, r, color, true)
		kit.ball({ r * 4, r * 2, r * 7 }, { side * x, r, r * 2 }, color)
	end
end

function draw.dove(kit, part)
	twoLegs(kit, part, 0.09, 0.025, 0.008, "beak")
	part("body")
	kit.ball({ 0.13, 0.13, 0.24 }, { 0, 0.14, 0 }, "dove")
	kit.ball({ 0.15, 0.09, 0.2 }, { 0, 0.155, -0.02 }, "doveDark")
	kit.ball({ 0.07, 0.03, 0.16 }, { 0, 0.14, -0.16 }, "doveDark")
	part("head", { 0, 0.17, 0.08 })
	kit.ball({ 0.08, 0.14, 0.09 }, { 0, 0.21, 0.1 }, "dove")
	kit.ball({ 0.08, 0.08, 0.08 }, { 0, 0.26, 0.11 }, "dove")
	kit.ball({ 0.018, 0.018, 0.05 }, { 0, 0.255, 0.16 }, "hoof")
	eyes(kit, 0.035, 0.27, 0.125, 0.014)
end

function draw.stork(kit, part)
	twoLegs(kit, part, 0.5, 0.06, 0.014, "beak")
	part("body")
	kit.ball({ 0.26, 0.28, 0.6 }, { 0, 0.62, 0 }, "white")
	kit.ball({ 0.28, 0.16, 0.4 }, { 0, 0.62, -0.2 }, "hoof")
	part("head", { 0, 0.68, 0.22 })
	kit.rod({ 0, 0.68, 0.22 }, { 0, 1.0, 0.34 }, 0.045, "white")
	kit.ball({ 0.12, 0.12, 0.15 }, { 0, 1.04, 0.37 }, "white")
	kit.ball({ 0.035, 0.04, 0.3 }, { 0, 1.02, 0.56 }, "beak")
	eyes(kit, 0.05, 1.06, 0.4, 0.02)
end

-- A stork on the wing. Its middle is at height 0.
function draw.flying(kit, part)
	part("body")
	kit.ball({ 0.26, 0.24, 0.7 }, { 0, 0, 0 }, "white")
	kit.rod({ 0, 0, 0.25 }, { 0, 0.03, 0.62 }, 0.045, "white")
	kit.ball({ 0.04, 0.04, 0.3 }, { 0, 0.03, 0.78 }, "beak")
	kit.rod({ 0, -0.02, -0.3 }, { 0, -0.03, -0.75 }, 0.018, "beak")
	for _, side in { -1, 1 } do
		part(if side < 0 then "wingL" else "wingR", { side * 0.08, 0.05, 0 })
		kit.ball({ 0.85, 0.06, 0.42 }, { side * 0.48, 0.05, 0.04 }, "white")
		kit.ball({ 0.8, 0.05, 0.3 }, { side * 0.95, 0.05, -0.06 }, "hoof")
	end
end

-- A small bird on the wing. Its middle is at height 0.
local function small(kit: Kit, part: any, size: number, body: string, wing: string, beak: string)
	part("body")
	kit.ball({ 0.16 * size, 0.15 * size, 0.36 * size }, { 0, 0, 0 }, body)
	kit.ball({ 0.11 * size, 0.11 * size, 0.12 * size }, { 0, 0.05 * size, 0.2 * size }, body)
	kit.ball({ 0.03 * size, 0.03 * size, 0.1 * size }, { 0, 0.04 * size, 0.28 * size }, beak)
	kit.ball({ 0.15 * size, 0.03 * size, 0.24 * size }, { 0, 0, -0.24 * size }, wing)
	for _, side in { -1, 1 } do
		part(if side < 0 then "wingL" else "wingR", { side * 0.05 * size, 0.03 * size, 0 })
		kit.ball({ 0.44 * size, 0.04 * size, 0.22 * size }, { side * 0.26 * size, 0.03 * size, 0.02 * size }, wing)
		kit.ball({ 0.3 * size, 0.03 * size, 0.15 * size }, { side * 0.48 * size, 0.03 * size, -0.04 * size }, body)
	end
end
function draw.raven(kit, part)
	small(kit, part, 1.5, "hoof", "horn", "hoof")
end
function draw.dovewing(kit, part)
	small(kit, part, 1.1, "white", "dove", "beak")
end
function draw.doveleaf(kit, part) -- "in her mouth was an olive leaf pluckt off" (GEN 8:11)
	part("body")
	kit.rod({ -0.14, 0.03, 0.36 }, { 0.14, 0.05, 0.36 }, 0.01, "bark", true)
	for k = 0, 4 do
		kit.ball({ 0.05, 0.12, 0.03 }, { -0.12 + k * 0.06, 0.04 + (if k % 2 == 0 then 0.06 else -0.06), 0.37 }, if k % 2 == 0 then "leaf" else "leafLight")
	end
	small(kit, part, 1.1, "white", "dove", "beak")
end

-- "The oxen were plowing" (JOB 1:14): two under one yoke, and a wooden plough.
function draw.oxplough(kit, part)
	team(kit, part, "ox", 0.72, 1)
	part("body")
	kit.rod({ -1.25, 1.5, 1.7 }, { 1.25, 1.5, 1.7 }, 0.08, "timber")
	for _, x in { -1, -0.44, 0.44, 1 } do
		kit.rod({ x, 1.5, 1.7 }, { x, 1.02, 1.74 }, 0.04, "timberDark", true)
	end
	kit.rod({ 0, 1.46, 1.7 }, { 0, 0.5, -1.5 }, 0.06, "timber")
	kit.rod({ 0, 0.52, -1.4 }, { 0, 0.04, -1.05 }, 0.07, "timberDark")
	kit.rod({ 0, 0.5, -1.45 }, { 0, 1.05, -2 }, 0.05, "timber")
	kit.rod({ -0.2, 1.05, -2 }, { 0.2, 1.05, -2 }, 0.04, "timber", true)
end
function draw.oxwild(kit, part)
	local first = #kit.specs + 1
	draw.oxfat(kit, part)
	for k = first, #kit.specs do
		local spec = kit.specs[k]
		spec.color = if spec.color == "ox" then "barkDark" elseif spec.color == "cloth" then "oxDark" else spec.color
	end
	part("body")
	kit.ball({ 0.94, 0.8, 0.9 }, { 0, 1.62, 0.5 }, "barkDark")
	part("head", { 0, 1.35, 0.75 })
	for _, side in { -1, 1 } do
		kit.chain({ { side * 0.18, 1.66, 1.26 }, { side * 0.62, 1.8, 1.4 }, { side * 0.72, 2.1, 1.72 }, { side * 0.5, 2.34, 1.86 } }, 0.075, { "cloth" })
	end
end
function draw.asswild(kit, part)
	local first = #kit.specs + 1
	draw.donkey(kit, part)
	for k = first, #kit.specs do
		local spec = kit.specs[k]
		spec.color = if spec.color == "donkey" then "sand" elseif spec.color == "donkeyLight" then "cloth" else spec.color
	end
end
function draw.ostrich(kit, part)
	twoLegs(kit, part, 1.1, 0.14, 0.045, "redPale")
	part("body")
	kit.ball({ 0.8, 0.76, 1.15 }, { 0, 1.42, 0 }, "hoof")
	for _, side in { -1, 1 } do
		kit.ball({ 0.2, 0.5, 0.8 }, { side * 0.4, 1.44, -0.1 }, "horn")
		kit.ball({ 0.22, 0.26, 0.4 }, { side * 0.4, 1.32, -0.42 }, "white")
	end
	kit.ball({ 0.4, 0.4, 0.34 }, { 0, 1.46, -0.64 }, "white")
	part("head", { 0, 1.6, 0.46 })
	kit.chain({ { 0, 1.55, 0.44 }, { 0, 1.9, 0.62 }, { 0, 2.3, 0.6 } }, 0.07, { "redPale" })
	kit.ball({ 0.2, 0.19, 0.26 }, { 0, 2.36, 0.66 }, "redPale")
	kit.ball({ 0.12, 0.05, 0.18 }, { 0, 2.33, 0.82 }, "beak")
	eyes(kit, 0.09, 2.4, 0.7, 0.06)
end
function draw.eagle(kit, part)
	twoLegs(kit, part, 0.2, 0.08, 0.03, "beak")
	part("body")
	kit.ball({ 0.4, 0.62, 0.46 }, { 0, 0.5, 0 }, "barkDark")
	for _, side in { -1, 1 } do
		kit.ball({ 0.16, 0.66, 0.42 }, { side * 0.2, 0.46, -0.06 }, "bark")
	end
	kit.ball({ 0.24, 0.12, 0.4 }, { 0, 0.2, -0.26 }, "bark")
	part("head", { 0, 0.78, 0.06 })
	kit.ball({ 0.26, 0.28, 0.3 }, { 0, 0.88, 0.08 }, "woolTan")
	kit.ball({ 0.08, 0.12, 0.16 }, { 0, 0.84, 0.26 }, "beak")
	eyes(kit, 0.11, 0.92, 0.18, 0.05)
end
function draw.hawk(kit, part)
	small(kit, part, 2, "woolTan", "bark", "beak")
end
function draw.horsewar(kit, part) -- "hast thou clothed his neck with thunder?" (JOB 39:19)
	local first = #kit.specs + 1
	draw.horse(kit, part)
	for k = #kit.specs, first, -1 do
		local spec = kit.specs[k]
		if spec.color == "red" or spec.color == "turquoise" then
			table.remove(kit.specs, k) -- no cloth, no plumes: nobody rides it
		elseif spec.color == "ox" then
			spec.color = "bark"
		end
	end
	part("head", { 0, 1.4, 0.6 })
	for k = 0, 5 do
		kit.ball({ 0.14, 0.4, 0.3 }, { 0, 1.5 + k * 0.13, 0.5 + k * 0.09 }, "hoof")
	end
end
function draw.camelraider(kit, part)
	camel(kit, part, false, false, { "woolDark", "flameDeep" })
end

-- Draws one animal at a place; "index" ties its parts together.
function Animals.drawOne(kit: Kit, kind: string, x: number, y: number, z: number, index: number)
	kit.start("EdenAnimals", x, z, false, y)
	kit.animal = index
	draw[kind](kit, function(move: string, pivot: At?)
		kit.move = move
		kit.pivot = if pivot then { x + pivot[1], y + pivot[2], z + pivot[3] } else { x, y, z }
	end)
	kit.animal, kit.move, kit.pivot = nil, nil, nil
end

-- Where each is drawn before it starts to move, in world metres.
function Animals.root(i: number): (number, number, number)
	local pose = Animals.pose(i, 0)
	return Eden.ORIGIN[1] + pose.x, pose.y, Eden.ORIGIN[2] + pose.z
end

function Animals.draw(kit: Kit)
	for i, animal in Animals.HERD do
		local x, y, z = Animals.root(i)
		Animals.drawOne(kit, animal.kind, x, y, z, i)
	end
end

return Animals
