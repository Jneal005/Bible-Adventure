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
} :: { [string]: Heard }
-- Heard once at a time.
Sounds.ONCE = {
	dig = { ids = { 9114109300, 9114109952 }, volume = 0.45 }, -- wood striking earth
	breath = { ids = { 9113586144 }, volume = 0.35 },
	whale = { ids = { 9113906939, 9113907420, 9113907180 }, volume = 0.3 },
} :: { [string]: { ids: { number }, volume: number } }

-- world: how far GEN 1 has come, if it is being watched; high: metres above the
-- sea; mood: the colour of the day (Mood); field: on the ground outside Eden.
export type Where = { world: string?, high: number?, mood: string?, field: boolean? }
function Sounds.mix(at: Where): { [string]: number }
	if at.world then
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
