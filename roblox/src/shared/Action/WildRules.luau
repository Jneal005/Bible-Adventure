--!strict
-- How a wild animal behaves when you come near: it grazes or rests, notices,
-- warns, and only then charges. It is driven off, never killed, and settles if
-- you back away. Pure, in metres. For episodes after Genesis 3.

export type Kind = { sight: number, warnAt: number, home: number, warn: number, speed: number, reach: number, harm: number, rest: number, nerve: number }
export type Beast = { kind: string, mood: string, since: number, nerve: number, struck: boolean }
export type Sees = { metres: number, fromHome: number, noticed: boolean }

local Wild = {}

-- "home": how far it will follow from its own ground; "nerve": how much it
-- takes before it runs.
Wild.KINDS = {
	target = { sight = 0, warnAt = 0, home = 0, warn = 0, speed = 0, reach = 0, harm = 0, rest = 0, nerve = math.huge }, -- a straw post to practise on
	wolf = { sight = 14, warnAt = 9, home = 20, warn = 1.6, speed = 6.2, reach = 1.4, harm = 14, rest = 1.5, nerve = 3 },
	boar = { sight = 10, warnAt = 7, home = 16, warn = 1.3, speed = 7, reach = 1.5, harm = 20, rest = 2.2, nerve = 4 },
	bear = { sight = 13, warnAt = 8, home = 18, warn = 2.2, speed = 5.4, reach = 2, harm = 30, rest = 2, nerve = 7 },
	lion = { sight = 18, warnAt = 11, home = 24, warn = 1.8, speed = 7.4, reach = 1.8, harm = 28, rest = 1.7, nerve = 7 },
} :: { [string]: Kind }
local CHARGE = 2.2 -- seconds; then it has run past and must gather itself
local GATHER = 0.4 -- a crouch before the leap, so it can always be seen coming

function Wild.new(kind: string, now: number): Beast
	return { kind = kind, mood = "calm", since = now, nerve = Wild.KINDS[kind].nerve, struck = false }
end

local function turn(beast: Beast, mood: string, now: number)
	beast.mood, beast.since = mood, now
	if mood == "charge" then
		beast.struck = false
	end
end

-- One step. Returns "bite" on the moment its charge reaches you.
function Wild.step(beast: Beast, sees: Sees, now: number, speed: number): string?
	local kind = Wild.KINDS[beast.kind]
	local t = now - beast.since
	if beast.kind == "target" or beast.mood == "gone" then
		return nil
	elseif beast.mood == "flee" then
		if t > 5 then
			turn(beast, "gone", now)
		end
		return nil
	end
	if sees.fromHome > kind.home and beast.mood ~= "calm" and beast.mood ~= "home" then
		turn(beast, "home", now)
	elseif beast.mood == "calm" then
		if sees.noticed and sees.metres < kind.sight then
			turn(beast, "alert", now)
		end
	elseif beast.mood == "home" then
		if sees.fromHome < 2 then
			beast.nerve = kind.nerve
			turn(beast, "calm", now)
		end
	elseif beast.mood == "alert" then
		if sees.metres < kind.warnAt then
			turn(beast, "warn", now)
		elseif sees.metres > kind.sight * 1.2 or (not sees.noticed and t > 4) then
			turn(beast, "home", now)
		end
	elseif beast.mood == "warn" then
		if sees.metres > kind.warnAt * 1.25 then
			turn(beast, "alert", now) -- backing away is always enough
		elseif t > kind.warn / speed then
			turn(beast, "charge", now)
		end
	elseif beast.mood == "charge" then
		if t > GATHER and sees.metres < kind.reach and not beast.struck then
			beast.struck = true
			return "bite"
		elseif t > CHARGE or (beast.struck and t > GATHER + 0.5) then
			turn(beast, "rest", now)
		end
	elseif beast.mood == "rest" then
		if t > kind.rest / speed then
			turn(beast, if sees.metres < kind.warnAt then "warn" else "alert", now)
		end
	end
	return nil
end

-- How fast it moves now, in metres a second, and whether toward you, away, or home.
function Wild.pace(beast: Beast, now: number, speed: number): (number, string?)
	local kind = Wild.KINDS[beast.kind]
	if beast.mood == "charge" and now - beast.since > GATHER and not beast.struck then
		return kind.speed * speed, "you"
	elseif beast.mood == "flee" then
		return kind.speed, "away"
	elseif beast.mood == "home" then
		return kind.speed * 0.35, "home"
	end
	return 0, if beast.mood == "calm" or beast.mood == "gone" then nil else "face"
end

-- Struck, or its charge turned aside. Returns true when it has had enough.
function Wild.shaken(beast: Beast, force: number, now: number): boolean
	if beast.mood == "flee" or beast.mood == "gone" or beast.kind == "target" then
		return false
	end
	beast.nerve -= force * (if beast.mood == "rest" then 1.5 else 1)
	if beast.nerve <= 0 then
		turn(beast, "flee", now)
		return true
	end
	if beast.mood == "calm" or beast.mood == "alert" or beast.mood == "home" then
		turn(beast, "warn", now)
	elseif beast.mood == "charge" then
		turn(beast, "rest", now)
	end
	return false
end

return Wild
