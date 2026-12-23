--!strict
-- A place to learn the action skills (Gameplay addition, not a biblical place).
-- It stands apart from every story. Pure, in metres from its own middle.

local Ground = {}

-- Off until J has published and played Genesis 1-3. While it is off, the
-- scripts that build and run it do nothing at all.
Ground.ON = false

Ground.ORIGIN = { 700, -1800 }
Ground.HALF = 38 -- an unseen wall stands here
Ground.SPAWN = { 0, 26 } -- beside the spring, where a spent player wakes
Ground.POSTS = { { -4, 12 }, { 0, 10 }, { 4, 12 } }
Ground.BEASTS = {
	{ kind = "wolf", at = { -24, 10 } },
	{ kind = "boar", at = { -26, -14 } },
	{ kind = "bear", at = { 24, 10 } },
	{ kind = "lion", at = { -4, -25 } },
}
-- Tall grass, deep enough to hide in when crouched: x, z and radius.
Ground.COVER = { { -15, 13, 2.4 }, { -18, 5, 2 }, { -17, -9, 2.4 }, { -20, -18, 2 }, { 15, 8, 2.4 }, { 18, 15, 2 }, { -9, -18, 2.4 }, { 1, -19, 2.2 } }
Ground.POOL = { at = { 26, -8 }, r = 6.5, deep = 2.6 }
-- A rock face to climb: its foot runs along z = "z" from x1 to x2, climbed from
-- the south. "rests" are ledges where strength comes back.
Ground.WALL = { x1 = 12, x2 = 18, z = -26, depth = 5, high = 7, rests = { 2.4, 4.8 } }
Ground.LEDGES = { { at = { 8, 4 }, high = 1 }, { at = { 11, 4 }, high = 2.2 } }
-- Dangers: boxes of x1, z1, x2, z2.
Ground.ZONES = {
	{ kind = "thorns", box = { -11, 2, -7, 6 } },
	{ kind = "mud", box = { -11, -5, -6, -1 } },
	{ kind = "rocks", box = { 2, -15, 18, -11 } }, -- four places in a row along x
	{ kind = "heat", box = { 20, -36, 36, -28 } },
}
Ground.ROCK_PLACES = 4

local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end

-- Flat, but for the pool.
function Ground.height(x: number, z: number): number
	local pool = Ground.POOL
	local inward = math.clamp((pool.r - apart(x, z, pool.at)) / 2.6, 0, 1)
	return 0.4 - (pool.deep + 0.4) * inward * inward * (3 - 2 * inward)
end

function Ground.depth(x: number, z: number): number
	return if apart(x, z, Ground.POOL.at) < Ground.POOL.r then math.max(0, -Ground.height(x, z)) else 0
end

function Ground.inCover(x: number, z: number): boolean
	for _, patch in Ground.COVER do
		if apart(x, z, patch) < patch[3] then
			return true
		end
	end
	return false
end

-- The danger at a point, and which rock place it is.
function Ground.danger(x: number, z: number): (string?, number)
	for _, zone in Ground.ZONES do
		local box = zone.box
		if x >= box[1] and x <= box[3] and z >= box[2] and z <= box[4] then
			local place = math.clamp(math.floor((x - box[1]) / (box[3] - box[1]) * Ground.ROCK_PLACES) + 1, 1, Ground.ROCK_PLACES)
			return zone.kind, place
		end
	end
	return nil, 0
end

-- Whether someone stands at the foot of the rock face.
function Ground.atWall(x: number, z: number): boolean
	local wall = Ground.WALL
	return x > wall.x1 and x < wall.x2 and z > wall.z and z < wall.z + 1.2
end

return Ground
