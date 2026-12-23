--!strict
-- What is heard, and where. All are free recordings by Pro Sound Effects in
-- Roblox's Creator Store (ASSET_LICENSES.md). Pure, so tests can check that no
-- living thing is heard in GEN 1 before the verse that makes it.

local NewLand = require("./NewLand")

local Sounds = {}

-- "level" is how loud the recording itself is (the average of PlaybackLoudness,
-- measured in Studio across its whole length). Some are fifty times louder than
-- others, so it is taken out again before a volume is set.
export type Heard = { id: number, level: number, alive: boolean? }
Sounds.LOOPS = {
	birds = { id = 9112832297, level = 4.2, alive = true },
	seabirds = { id = 9112870701, level = 2.5, alive = true },
	dusk = { id = 9125485532, level = 9.7, alive = true }, -- crickets and doves at desert dusk
	leaves = { id = 9116258071, level = 2.4, alive = true }, -- wind in trees, with a few birds
	deep = { id = 9112777364, level = 83 },
	waves = { id = 9119677305, level = 59 },
	under = { id = 9112889917, level = 8 },
	dry = { id = 9114057128, level = 3.4 }, -- desert wind
	flock = { id = 9112859961, level = 73, alive = true }, -- many sheep
	rain = { id = 9112853287, level = 10 }, -- heavy rain, heard from inside
	frogs = { id = 9112809252, level = 6, alive = true }, -- EXO 8:6
	flies = { id = 9114871370, level = 1.2, alive = true }, -- EXO 8:24
	surge = { id = 9117143192, level = 145 }, -- great surf
	rush = { id = 9114492638, level = 88 }, -- a flood of water
	fire = { id = 9112780193, level = 5.6 },
	wheels = { id = 9112892135, level = 9.5 }, -- a wagon
	fray = { id = 9114360656, level = 38, alive = true }, -- many men shouting
	spring = { id = 9120552418, level = 13 },
	quake = { id = 9112775165, level = 146 },
	brook = { id = 9119646118, level = 11.6 },
	crowd = { id = 9114012278, level = 1.7, alive = true }, -- many voices, no words
} :: { [string]: Heard }
-- Heard once at a time. "tops" are the loudest moments of each recording.
Sounds.ONCE = {
	dig = { ids = { 9114109300, 9114109952 }, tops = { 385, 63 }, volume = 0.4 }, -- wood striking earth
	breath = { ids = { 9113586144 }, tops = { 9 }, volume = 0.3 },
	tap = { ids = { 9126267639, 9126267413, 9126267607 }, tops = { 166, 71, 222 }, volume = 0.4 }, -- wood against a wooden beam
	hammer = { ids = { 9114753510 }, tops = { 359 }, volume = 0.45 },
	rustle = { ids = { 9113837381, 9113837692, 9113837728 }, tops = { 7, 13, 9 }, volume = 0.3 },
	bleat = { ids = { 9119065374, 9119066777, 9119066036 }, tops = { 157, 119, 200 }, volume = 0.35 },
	shut = { ids = { 9120885468 }, tops = { 213 }, volume = 0.9 }, -- a great door
	groan = { ids = { 9126282474 }, tops = { 214 }, volume = 0.5 }, -- heavy timber under strain
	thunder = { ids = { 9120018411 }, tops = { 44 }, volume = 0.6 },
	wings = { ids = { 9112907273 }, tops = { 21 }, volume = 0.35 },
	clap = { ids = { 9114771792, 9114771714, 9114771834 }, tops = { 194, 129, 189 }, volume = 0.4 },
	timbrel = { ids = { 9119034605, 9119034593, 9119034592 }, tops = { 118, 99, 88 }, volume = 0.5 }, -- a shaker of seeds
	shout = { ids = { 9114360486, 9114360647 }, tops = { 61, 103 }, volume = 0.4 }, -- a great many voices, glad
	sigh = { ids = { 9114010279 }, tops = { 83 }, volume = 0.4 }, -- and sorry
	-- The trumpet of EXO 19:16-19, which "waxed louder and louder".
	trumpetlow = { ids = { 9114820711 }, tops = { 192 }, volume = 0.16 },
	trumpetmid = { ids = { 9114820996 }, tops = { 234 }, volume = 0.32 },
	trumpetloud = { ids = { 9114819734 }, tops = { 183 }, volume = 0.55 },
	quake = { ids = { 9112775165 }, tops = { 310 }, volume = 0.5 },
	whale = { ids = { 9113906939, 9113907420, 9113907180 }, tops = { 79, 73, 211 }, volume = 0.35 },
} :: { [string]: { ids: { number }, tops: { number }, volume: number } }

-- The volumes to play at, so that the same share always sounds about as loud.
function Sounds.loopVolume(name: string, share: number): number
	return math.min(10, share * 34 / Sounds.LOOPS[name].level)
end
function Sounds.onceVolume(name: string, n: number): number
	return math.min(10, Sounds.ONCE[name].volume * 150 / Sounds.ONCE[name].tops[n])
end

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
	camp = { dusk = 0.2, dry = 0.06 }, -- night among the tents
	frogs = { frogs = 0.26, dry = 0.06 },
	swarm = { flies = 0.2, dry = 0.08 },
	locusts = { flies = 0.16, rush = 0.06, dry = 0.2 },
	hail = { rain = 0.3, rush = 0.14, fire = 0.06 },
	bush = { fire = 0.22, dry = 0.08 },
	wayside = { crowd = 0.14, flock = 0.05, wheels = 0.06, dry = 0.08 }, -- a great people on the move
	chase = { wheels = 0.3, crowd = 0.14, dry = 0.08 },
	shore = { waves = 0.18, dry = 0.06, crowd = 0.06 },
	gale = { dry = 0.34, surge = 0.16, rush = 0.2 }, -- EXO 14:21
	between = { rush = 0.1, under = 0.12, crowd = 0.1 }, -- the waters on either hand
	song = { crowd = 0.24, waves = 0.1 },
	battle = { fray = 0.22, dry = 0.08 },
	oasis = { birds = 0.2, dry = 0.06, crowd = 0.05 },
	spring = { spring = 0.2, crowd = 0.1, dry = 0.06 },
	stream = { brook = 0.12, birds = 0.1, crowd = 0.08, dry = 0.06 },
	storming = { dry = 0.3, quake = 0.08 },
	mount = { dry = 0.2, quake = 0.16, fire = 0.2 },
	words = { dry = 0.08, fire = 0.06 }, -- quiet, so that the words are first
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
