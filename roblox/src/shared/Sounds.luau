--!strict
-- What is heard, and where. All are free recordings by Pro Sound Effects in
-- Roblox's Creator Store (ASSET_LICENSES.md). Pure, so tests can check that no
-- living thing is heard in GEN 1 before the verse that makes it.

local NewLand = require("./NewLand")

local Sounds = {}

export type Heard = { id: number, alive: boolean? }
Sounds.LOOPS = {
	birds = { id = 9112832297, alive = true },
	seabirds = { id = 9112870701, alive = true },
	dusk = { id = 9125485532, alive = true }, -- crickets and doves at desert dusk
	leaves = { id = 9116258071, alive = true }, -- wind in trees, with a few birds
	deep = { id = 9112777364 },
	waves = { id = 9119677305 },
	under = { id = 9112889917 },
	dry = { id = 9114057128 }, -- desert wind
	flock = { id = 9112859961, alive = true }, -- many sheep
	rain = { id = 9112853287 }, -- heavy rain, heard from inside
	crowd = { id = 9114012278, alive = true }, -- many voices, no words
} :: { [string]: Heard }
-- Heard once at a time.
Sounds.ONCE = {
	dig = { ids = { 9114109300, 9114109952 }, volume = 0.45 }, -- wood striking earth
	breath = { ids = { 9113586144 }, volume = 0.35 },
	tap = { ids = { 9126267639, 9126267413, 9126267607 }, volume = 0.4 }, -- wood against a wooden beam
	hammer = { ids = { 9114753510 }, volume = 0.4 },
	rustle = { ids = { 9113837381, 9113837692, 9113837728 }, volume = 0.4 },
	bleat = { ids = { 9119065374, 9119066777, 9119066036 }, volume = 0.35 },
	shut = { ids = { 9120885468 }, volume = 0.9 }, -- a great door
	groan = { ids = { 9126282474 }, volume = 0.5 }, -- heavy timber under strain
	thunder = { ids = { 9120018411 }, volume = 0.5 },
	wings = { ids = { 9112907273 }, volume = 0.3 },
	whale = { ids = { 9113906939, 9113907420, 9113907180 }, volume = 0.3 },
} :: { [string]: { ids: { number }, volume: number } }

-- world: how far GEN 1 has come, if it is being watched; high: metres above the
-- sea; mood: the colour of the day (Mood); field: on the ground outside Eden;
-- around: what a newer land sounds like (a scene's "around").
export type Where = { world: string?, high: number?, mood: string?, field: boolean?, around: string? }
Sounds.AROUND = {
	flock = { dry = 0.14, flock = 0.1, birds = 0.1 },
	work = { dry = 0.16, birds = 0.16 },
	rain = { rain = 0.5 },
	inside = { rain = 0.34, under = 0.06 },
	afloat = { waves = 0.16, under = 0.14 },
	after = { dry = 0.2, waves = 0.05 },
	far = { crowd = 0.07, dry = 0.14 }, -- the towns of GEN 6:11, with no words
	city = { crowd = 0.22, dry = 0.08 },
	hush = { dry = 0.1 },
	none = {},
} :: { [string]: { [string]: number } }

function Sounds.mix(at: Where): { [string]: number }
	if at.around then
		return Sounds.AROUND[at.around]
	elseif at.world then
		local made, high = NewLand.order(at.world), at.high or 0
		if high < 0 then
			return { under = 0.35 }
		elseif made < NewLand.order("light") then
			return { deep = 0.4, waves = 0.06 }
		end
		local close = 1 - math.clamp(high / 34, 0, 1) -- the sea fades as you rise
		local mix: { [string]: number } = { waves = 0.06 + 0.24 * close, dry = if made >= NewLand.order("firmament") then 0.05 + 0.1 * (1 - close) else 0 }
		if made >= NewLand.order("life") then
			mix.seabirds, mix.birds = 0.1, 0.15
		end
		return mix
	elseif at.mood == "sunset" then
		return { dusk = 0.3, dry = 0.08 }
	elseif at.field then
		return { dry = 0.28 }
	elseif at.mood == "evening" then
		return { leaves = 0.45, birds = 0.08 }
	elseif at.mood == "cool" then
		return { leaves = 0.22, birds = 0.2 }
	end
	return { birds = 0.35 }
end

return Sounds
