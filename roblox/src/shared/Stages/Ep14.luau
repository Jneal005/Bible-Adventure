--!strict
-- How episode 14 (GEN 41-50) is acted out. The player is an added scribe, who
-- sees Joseph from outside and is never spoken to by God. What happens in Canaan
-- and at Beer-sheba is shown as short cutaways in which the player only watches.
-- Where a verse tells the end of something the player does, the work comes just
-- before that verse. Pharaoh's dreams are seen as he told them.

local Kit = require("../StageKit")
local City = require("../City")
local Goshen = require("../Goshen")

local ADDED = Kit.ADDED
local says, one, with, flock, goal, part, walkTo, all, message = Kit.says, Kit.one, Kit.with, Kit.flock, Kit.goal, Kit.part, Kit.walkTo, Kit.all, Kit.message
local cue, pause, steps, scene = Kit.cue, Kit.pause, Kit.steps, Kit.scene
local SCRIBE = "the scribe"
local P, T, G, N, C, B = "palace", "city", "goshen", "dream", "canaan", "beersheba"

local function look(land: string, x: number, z: number, high: number?, aside: number?, seconds: number?): any
	return cue("look", { aside = aside or 12, at = { x, z }, high = high or 1.2, land = land, seconds = seconds or 2 })
end
local function go(id: string, path: { { number } }, pace: number?, more: any?): any
	local made = cue("go", { id = id, path = path, pace = pace or 1.4 })
	for key, value in more or {} do
		made[key] = value
	end
	return made
end
-- Somebody comes in.
local function come(land: string, who: string, id: string, from: { number }, path: { { number } }, face: { number }, pace: number?): any
	return one(land, who, id, from, { kind = "cue", cue = "walk", path = path, pace = pace or 1.3, face = face, seconds = 0 })
end
local function show(set: string, fade: number?): any
	return cue("show", { set = set, fade = fade or 0.5 })
end
local function hide(set: string, fade: number?): any
	return cue("hide", { set = set, fade = fade })
end
local function light(what: string?, fade: number, seconds: number?): any
	return cue("light", { light = what, fade = fade, seconds = seconds or 0 })
end
local function sleep(seconds: number): any
	return cue("sleep", { seconds = seconds })
end
local function wake(seconds: number): any
	return cue("wake", { seconds = seconds })
end
local function wear(what: string?): any
	return { kind = "wear", wear = what }
end
local function people(cast: { any }, afresh: boolean?): any
	return cue("people", { cast = cast, afresh = afresh })
end
-- Elsewhere, with nothing to do but watch; and back to the scribe's own place.
local function away(cast: { any }, place: string, mood: string?, around: string): { any }
	return steps(sleep(2), wear(nil), { kind = "hold", on = true }, scene(cast, place, mood, around))
end
local function back(cast: { any }, place: string, mood: string?, around: string): { any }
	return steps(sleep(2), { kind = "hold", on = false }, wear("scribe"), scene(cast, place, mood, around))
end

-- The brothers, from the eldest to the youngest, always under the same ids. The
-- first time Benjamin is not with them, and the second time Simeon is not.
local WHO = { "Reuben", "Brother1", "Brother2", "Judah", "Brother3", "Brother4", "Brother5", "Brother6", "Brother7", "Brother8", "BenjaminLad" }
local function brothers(land: string, without: { [number]: boolean }, at: (number) -> { number }, more: (number) -> any): { any }
	local list, k = {}, 0
	for n, who in WHO do
		if not without[n] then
			k += 1
			table.insert(list, one(land, who, "eb" .. n, at(k), more(k)))
		end
	end
	return list
end
local NOBODY: { [number]: boolean } = {}
local NO_BENJAMIN: { [number]: boolean } = { [11] = true }
local NO_SIMEON: { [number]: boolean } = { [2] = true }
local NEITHER: { [number]: boolean } = { [2] = true, [11] = true }
local function rows(x: number, z: number, wide: number, apart: number, deep: number): (number) -> { number }
	return function(k: number): { number }
		return { x + (k - 1) % wide * apart + (if (k - 1) // wide % 2 == 1 then apart * 0.4 else 0), z + (k - 1) // wide * deep }
	end
end
local function facing(at: { number }): (number) -> any
	return function(_: number): any
		return { face = at }
	end
end
local function asses(land: string, count: number, x: number, z: number, along: number, face: { number }, who: string?): { any }
	local list = {}
	for k = 1, count do
		list[k] = one(land, who or "donkeyload", "ass" .. k, { x + (k - 1) * along, z + (if along == 0 then (k - 1) * 2 else k % 2 * 1.2) }, { face = face })
	end
	return list
end

-- One: Pharaoh's hall.
local PHARAOH = one(P, "Pharaoh", "pharaoh", { 25.6, 0, 2.5 }, { face = { 12, 0 } })
local KEPT = with(PHARAOH, one(P, "EgGuard", "guard1", { 22, -6.4 }, { face = { 12, -4 } }), one(P, "EgGuard2", "guard2", { 22, 6 }, { face = { 12, 4 } }))
local COURT = with(
	KEPT,
	one(P, "Magician1", "wise1", { 17.4, -7.6 }, { face = { 24, -1 } }),
	one(P, "Magician2", "wise2", { 19.4, 9.2 }, { face = { 24, 1 } }),
	one(P, "Magician2", "wise3", { 15, -9 }, { face = { 24, -1 } }),
	one(P, "Magician1", "wise4", { 16.4, 10.6 }, { face = { 24, 1 } }),
	one(P, "Butler", "butler", { 22, -3.4 }, { face = { 14, -2 } }),
	one(P, "EgScribe", "pen1", { 11.4, 3.8 }, { face = { 20, 2 }, says = says("Write what he says, and only what he says. Not what you think of it.") }),
	one(P, "EgScribe", "pen2", { 11.4, -2.8 }, { face = { 20, -1 }, says = says("He has not slept. Look at him. Keep your pen wet.") })
)
-- Years afterwards: "the fame thereof was heard in Pharaoh's house" (GEN 45:16).
local GLAD = with(
	KEPT,
	one(P, "Butler", "butler", { 22, -3.4 }, { face = { 14, -2 } }),
	one(P, "EgServant2", "heard1", { 16.4, -2.6 }, { face = { 19, -3.4 }, says = says("Have you heard? They came for corn, and he is their brother!") }),
	one(P, "EgMaid1", "heard2", { 18.4, -3.6 }, { face = { 16, -2.4 } }),
	one(P, "EgScribe", "pen1", { 11.4, 3.8 }, { face = { 20, 2 } })
)
local function cattle(who: string, id: string, shift: number, near: number): { any }
	local list = {}
	for k = 1, 7 do
		local x = (k - 4) * 3.1 + shift
		list[k] = one(N, who, id .. k, { x * 0.6, -121 - k % 2 * 2 }, { cue = "walk", path = { { x * 0.8, -114 }, { x, near + k % 2 * 2.4 } }, pace = 1, wait = k * 0.5, face = { x * 0.5, -90 } })
	end
	return list
end
local LEFT = {}
for k = 1, 7 do
	LEFT[k] = one(N, "oxlean", "lean" .. k, { (k - 4) * 3.1, -109 + k % 2 * 2 }, { face = { (k - 4) * 1.4, -90 } })
end
local STREET = with(
	one(P, "chariot", "car0", { -34, 58 }, { cue = "walk", path = { { -34, -56 } }, pace = 3.4 }),
	one(P, "chariotjoseph", "car1", { -34, 69 }, { cue = "walk", path = { { -34, -56 } }, pace = 3.4 })
)
for k = 0, 11 do
	local x, z = if k % 2 == 0 then -39.4 else -30, -15 + k * 2.7
	table.insert(STREET, one(P, ({ "EgFarmer1", "EgMaid1", "EgFarmer2", "EgServant2", "EgBoy", "EgMaid2", "EgFarmer3" })[k % 7 + 1], "crowd" .. k, { x, z }, { face = { -34, z + 5 } }))
end

-- Two: the yard.
local OFFICERS = with(
	one(T, "JosephLord", "joseph", { -18, -16.6 }, { face = { -18, -6 } }),
	one(T, "EgScribe", "pen1", { -10.4, -9.6 }, { face = { -14, -4 }, says = says("Ten strokes, and then a ring for the ten. Anybody can read it after you.") }),
	one(T, "EgGuard", "guard1", { -25.6, 1.8 }, { face = { -22, 12 } })
)
local HARVEST = with(
	OFFICERS,
	one(T, "EgServant1", "carry1", { -30, -6 }, { cue = "walk", path = { { -14, -7 }, { -21, 6 }, { -32, -10 } }, loop = true, pace = 1.1 }),
	one(T, "EgServant3", "carry2", { -20, 6 }, { cue = "walk", path = { { -22, -6 }, { -35, -16 }, { -21, 6 } }, loop = true, pace = 1 }),
	one(T, "EgFarmer1", "farm1", { -29.6, 4 }, { face = { -24, 4 }, says = says("Have you ever seen it stand so thick? My father never did.") }),
	one(T, "EgFarmer2", "farm2", { -23.6, 8 }, { face = { -24, 2 }, says = says("One in five to the king. I would grumble, if I had anywhere to put the rest.") }),
	one(T, "EgFarmer3", "farm3", { -17, 8 }, { face = { -22, 2 } })
)
local HOME = with(
	one(T, "JosephLord", "joseph", { 14.4, 12.8 }, { face = { 13, 15.6 } }),
	one(T, "Asenath", "asenath", { 16, 15.2 }, { face = { 13, 15 } }),
	one(T, "JosephsSon1", "son1", { 13, 14.6 }, { face = { 14.4, 12.8 } }),
	one(T, "JosephsSon2", "son2", { 14.6, 15.4 }, { face = { 14.4, 12.8 } })
)
local function line(count: number, from: number): { any }
	local list = {}
	for k = 1, count do
		local far = k * 1.35
		local x, z = -28 + math.min(far, 10.5) * 0.65, -10 + far
		list[k] = one(T, ({ "EgFarmer1", "EgMaid2", "EgFarmer3", "Ishmeelite1", "EgFarmer2", "EgMaid1", "Midianite1", "EgBoy", "Ishmeelite2" })[(k + from) % 9 + 1], "queue" .. k, { x, z }, { face = { x - 1, z - 6 } })
	end
	return list
end
local FAMINE = with(OFFICERS, one(T, "Prisoner3", "buyer1", { -30.6, -11 }, { face = { -30, -20 } }), one(T, "EgMaid1", "buyer2", { -26.4, -11 }, { face = { -27, -20 } }), line(6, 0))
local FOREIGN = with(OFFICERS, one(T, "Midianite2", "buyer1", { -30.6, -11 }, { face = { -30, -20 } }), one(T, "Ishmeelite1", "buyer2", { -26.4, -11 }, { face = { -27, -20 } }), line(20, 3))

-- Three: Canaan, and the brothers before him.
local JACOB = one(C, "JacobOld", "jacob", { -45, 55 }, { face = { -38, 57 } })
local YOUNGEST = one(C, "BenjaminLad", "eb11", { -46.4, 56 }, { face = { -40, 58 } })
local CAMP = rows(-42.6, 58.6, 5, 1.5, 1.7)
local TENCAMP = with(JACOB, YOUNGEST, brothers(C, NO_BENJAMIN, CAMP, facing({ -45, 55 })))
local NINECAMP = with(JACOB, YOUNGEST, brothers(C, NEITHER, CAMP, facing({ -45, 55 })))
local SADCAMP = with(NINECAMP, asses(C, 5, -36, 64, 2, { -40, 56 }))
local SEAT = one(T, "JosephLord", "joseph", { -18, -16.6 }, { face = { -22.5, -10 } })
local SPEAKER = one(T, "Interpreter", "speaker", { -20.4, -15.4 }, { face = { -23, -10 } })
local YARDGUARDS = with(one(T, "EgGuard", "guard1", { -29.6, -13 }, { face = { -24, -11 } }), one(T, "EgGuard2", "guard2", { -12.4, -17 }, { face = { -22, -10 } }))
local BEFORE = rows(-27.4, -10.6, 5, 1.7, 1.8)
local STANDING = with(SEAT, SPEAKER, YARDGUARDS, brothers(T, NO_BENJAMIN, BEFORE, facing({ -19, -16 })))
local ARRIVING = with(
	SEAT,
	SPEAKER,
	YARDGUARDS,
	brothers(T, NO_BENJAMIN, function(k: number): { number }
		return { -22 + k % 2 * 1.4, 2 + k * 1.2 }
	end, function(k: number): any
		return { cue = "walk", path = { { -21.4, 0.6 }, BEFORE(k) }, pace = 1.7, wait = k * 0.2, face = { -19, -16 } }
	end)
)
local WAITING = with(SEAT, YARDGUARDS, brothers(T, NEITHER, rows(-32, 3.6, 5, 1.8, 1.8), facing({ -24, -8 })), asses(T, 5, -18, 5, 2.2, { -16, 12 }, "donkey"))
local INN = with(
	brothers(B, NEITHER, function(k: number): { number }
		local a = k * 0.7
		return { 35 + math.cos(a) * 2.6, 26.6 + math.sin(a) * 2.6 }
	end, facing({ 35, 26.6 })),
	asses(B, 5, 24, 21, 2.2, { 28, 10 })
)

-- Four: the noon meal.
local ELEVENBACK = with(SEAT, one(T, "Steward", "steward", { -15.4, -15.4 }, { face = { -22, -10 } }), YARDGUARDS, brothers(T, NO_SIMEON, BEFORE, facing({ -19, -16 })))
local GUESTS = with(
	one(T, "Steward", "steward", { 15.6, 14 }, { face = { 12, 16 } }),
	brothers(T, NO_SIMEON, function(k: number): { number }
		return { 11.4 + (k - 1) % 4 * 1.25, 16.8 + (k - 1) // 4 * 1.5 }
	end, facing({ 16, 14 })),
	asses(T, 5, 4.2, 24.6, 0, { 8, 26 }, "donkey")
)
local SERVING = with(
	one(T, "EgServant2", "serv1", { 29, 24.4 }, { face = { 30, 16 } }),
	one(T, "EgMaid1", "maid1", { 33, 24.4 }, { face = { 32, 16 } }),
	one(T, "EgServant1", "serv2", { 37, 24.4 }, { face = { 36, 16 } })
)
local HOUSEHOLD = with(SERVING, one(T, "Steward", "steward", { 27, 18.4 }, { face = { 33, 13 } }))
local HALL = with(HOUSEHOLD, brothers(T, NOBODY, City.waits, facing({ 41, 14 })), come(T, "JosephLord", "joseph", { 20, 15.8 }, { { 30, 17.4 }, { 40.4, 15.4 } }, { 32, 12 }, 1.8))

-- Five: the road, and the house again.
local NIGHTWORK = with(one(T, "JosephLord", "joseph", { 15.6, 18 }, { face = { 13, 22 } }), one(T, "Steward", "steward", { 12.4, 22.6 }, { face = { 15, 18 } }))
local LEAVING = with(
	one(T, "Steward", "steward", { 16, 16 }, { face = { 6, 10 } }),
	brothers(T, NOBODY, function(k: number): { number }
		return { 3 + k % 2 * 1.6, 25 - k * 1.5 }
	end, function(k: number): any
		return { cue = "walk", path = { { 2 + k % 2 * 1.4, -20 - k * 1.5 }, { 2 + k % 2 * 1.4, -62 } }, pace = 1.3 }
	end)
)
local HURRY = with(
	brothers(T, NOBODY, function(n: number): { number }
		return { 4.2, City.sack(n)[2] }
	end, facing({ 0, -48 })),
	asses(T, 11, 9, -60, 0, { 20, -50 }),
	come(T, "Steward", "steward", { 1, -18 }, { { 1, -30 }, { 1.4, -44 } }, { 4, -50 }, 2.6),
	one(T, "chariot", "car0", { -1.4, -16 }, { cue = "walk", path = { { -1.6, -38 } }, pace = 2.6, face = { -1.6, -60 } })
)
local FALLEN = rows(26, 12, 6, 1.7, 1.9)
local LORD = one(T, "JosephLord", "joseph", { 40.2, 14 }, { face = { 30, 13 } })
local ALONE = with(LORD, brothers(T, NOBODY, FALLEN, facing({ 41, 14 })))
local JUDGED = with(HOUSEHOLD, ALONE)

-- Six.
local DRIVEN_OUT = with(
	one(T, "Steward", "steward", { 14, 11.4 }, { face = { 18, 14 } }),
	one(T, "EgServant2", "serv1", { 12.6, 16.4 }, { face = { 18, 14 } }),
	one(T, "EgMaid1", "maid1", { 11.6, 12.6 }, { face = { 18, 14 } }),
	one(T, "EgServant1", "serv2", { 14.4, 18.4 }, { face = { 18, 14 } })
)
local EMBRACE = with(
	one(T, "JosephLord", "joseph", { 36.1, 14 }, { face = { 36.9, 14 } }),
	brothers(T, NO_BENJAMIN, rows(28, 11.4, 5, 1.5, 1.8), facing({ 36, 14 })),
	one(T, "BenjaminLad", "eb11", { 36.8, 14 }, { face = { 36, 14 } })
)
local WAGONS = with(
	one(T, "JosephLord", "joseph", { 16, 13 }, { face = { 10, 15 } }),
	one(T, "Steward", "steward", { 14.6, 20.6 }, { face = { 8, 24 } }),
	one(T, "wagon", "wag1", { 3, 20 }, { face = { 3, -20 } }),
	one(T, "wagon", "wag2", { 3, 29 }, { face = { 3, -20 } }),
	brothers(T, NO_BENJAMIN, rows(7.6, 12.6, 5, 1.2, 1.5), facing({ 16, 13 })),
	one(T, "BenjaminLad", "eb11", { 10, 17.2 }, { face = { 16, 13 } })
)
local TIDINGS = with(
	JACOB,
	brothers(C, NO_BENJAMIN, CAMP, facing({ -45, 55 })),
	one(C, "BenjaminRaiment", "eb11", { -43, 56.6 }, { face = { -45, 55 } }),
	one(C, "wagonload", "wag1", { -37, 50.6 }, { face = { -44, 55 } }),
	one(C, "wagon", "wag2", { -20, 56 }, { face = { -44, 54 } })
)

-- Seven.
local SLEEPING = with(
	one(B, "JacobOld", "jacob", { -20, 15 }, { face = { -34, 22 } }),
	flock(B, "sheep", "sheepa", { -2, 14 }, 6),
	one(B, "wagon", "wag1", { 14, 10 }, { face = { 20, 30 } }),
	one(B, "wagon", "wag2", { 20, 12 }, { face = { 26, 30 } })
)
local RISING = with(
	one(B, "wagonkin", "wag1", { -2, 18 }, { cue = "walk", path = { { -24, 34 }, { -40, 50 } }, pace = 0.8 }),
	one(B, "wagonkin", "wag2", { 8, 16 }, { cue = "walk", path = { { -20, 33 }, { -38, 49 } }, pace = 0.8 }),
	one(B, "wagonload", "wag3", { 18, 15 }, { cue = "walk", path = { { -16, 32 }, { -36, 48 } }, pace = 0.8 }),
	one(B, "Judah", "eb4", { -10, 18 }, { cue = "walk", path = { { -27, 34 }, { -42, 50 } }, pace = 0.8 }),
	one(B, "Reuben", "eb1", { -8, 21 }, { cue = "walk", path = { { -25, 36 }, { -41, 52 } }, pace = 0.8 }),
	Kit.drove(B, "sheep", "sheepa", { 4, 22 }, 8, { { -18, 38 }, { -36, 54 } }, { cue = "walk", pace = 0.8 }),
	Kit.drove(B, "ox", "herd", { 16, 22 }, 3, { { -12, 38 }, { -32, 54 } }, { cue = "walk", pace = 0.8 })
)
local M = Goshen.MEET
local HIGHROAD = with(
	one(G, "chariotjoseph", "car1", { -50, 1 }, { face = { 0, 2 } }),
	one(G, "EgGuard", "guard1", { -54, -1.6 }, { face = { -20, 2 } }),
	one(G, "EgGuard2", "guard2", { -47, -2 }, { face = { -20, 2 } })
)
local COMPANY = with(
	one(G, "wagonkin", "wag1", { M[1] + 9, 2 }, { face = M }),
	one(G, "wagonkin", "wag2", { M[1] + 18, 2 }, { face = M }),
	one(G, "wagonload", "wag3", { M[1] + 27, 3 }, { face = M }),
	brothers(G, NOBODY, rows(M[1] + 3, 7, 6, 1.8, 1.8), facing(M)),
	flock(G, "sheep", "sheepa", { 8, 14 }, 8),
	flock(G, "goat", "goata", { 10, -12 }, 5),
	one(G, "ox", "herd1", { 18, 10 }, { graze = true }),
	one(G, "ox", "herd2", { 22, 13 }, { graze = true })
)
local FOLLOWING = with(
	COMPANY,
	one(G, "JacobOld", "jacob", { M[1] + 3.6, M[2] }, { face = { M[1] - 12, M[2] } }),
	one(G, "chariotjoseph", "car1", { -50, 1 }, { cue = "walk", path = { { M[1] - 10, 1 } }, pace = 2.4, face = { 0, 2 } })
)
local MET = with(
	COMPANY,
	one(G, "chariot", "car1", { M[1] - 10, 1 }, { face = { 0, 2 } }),
	one(G, "JosephLord", "joseph", { M[1] - 0.36, M[2] }, { face = { M[1] + 0.4, M[2] } }),
	one(G, "JacobOld", "jacob", { M[1] + 0.36, M[2] }, { face = { M[1] - 0.4, M[2] } })
)
local PRESENTED = with(
	KEPT,
	one(P, "EgScribe", "pen1", { 11.4, 3.8 }, { face = { 20, 2 } }),
	one(P, "JosephLord", "joseph", { 19.6, 2.4 }, { face = { 24, 0 } }),
	one(P, "Reuben", "eb1", { 15, -2.4 }, { face = { 25, 0 } }),
	one(P, "Brother2", "eb3", { 15, -0.9 }, { face = { 25, 0 } }),
	one(P, "Judah", "eb4", { 15, 0.6 }, { face = { 25, 0 } }),
	one(P, "Brother5", "eb7", { 13.4, -1.8 }, { face = { 25, 0 } }),
	one(P, "Brother7", "eb9", { 13.4, 0 }, { face = { 25, 0 } })
)
local F = Goshen.FAMILIES
local BOARD = { 4, 6 }
local SETTLED = with(
	one(G, "JacobOld", "jacob", { F[1][1] + 3, F[1][2] + 3.6 }, { face = BOARD }),
	one(G, "Reuben", "eb1", { F[2][1] + 1, F[2][2] + 4 }, { face = BOARD }),
	one(G, "Judah", "eb4", { F[3][1] - 4, F[3][2] }, { face = BOARD }),
	one(G, "BenjaminRaiment", "eb11", { F[4][1] - 4.6, F[4][2] - 2.8 }, { face = BOARD }),
	one(G, "Brother1", "eb2", { F[5][1] + 3, F[5][2] - 4 }, { face = BOARD }),
	one(G, "Brother3", "eb5", { 12, 4 }, { cue = "walk", path = { { 24, 8 }, { 12, 12 }, { 12, 3 } }, loop = true, pace = 0.9 }),
	flock(G, "sheep", "sheepa", { -28, -14 }, 9),
	flock(G, "goat", "goata", { -26, 18 }, 5),
	one(G, "ox", "herd1", { 40, -14 }, { graze = true }),
	one(G, "ox", "herd2", { 43, -10 }, { graze = true }),
	one(G, "ox", "herd3", { 38, -8 }, { graze = true })
)

-- Eight.
local LATER = with(LORD, one(T, "Steward", "steward", { 27, 18.4 }, { face = { 33, 13 } }), one(T, "EgServant3", "sent", { 34, 14.6 }, { face = { 40, 14 } }))
local COMING = with(
	LORD,
	one(T, "Steward", "steward", { 27, 18.4 }, { face = { 33, 13 } }),
	brothers(T, NO_BENJAMIN, function(k: number): { number }
		return { 14 - k * 0.8, 14 }
	end, function(k: number): any
		return { cue = "walk", path = { { 20, 14 }, FALLEN(k) }, pace = 1.7, wait = k * 0.25, face = { 41, 14 } }
	end),
	come(T, "BenjaminRaiment", "eb11", { 5, 14 }, { { 20, 14 }, FALLEN(11) }, { 41, 14 }, 1.7)
)

return {
	s1_pharaoh = {
		place = "court",
		as = SCRIBE,
		wear = "scribe",
		land = P,
		dark = true,
		rise = true,
		around = "hush",
		cast = COURT,
		when = {
			["GEN 41:1"] = { look(P, 25.6, 0, 2.6, 12, 3) },
			["GEN 41:8"] = { look(P, 17.4, -7.6, 1.4, 14, 3) },
			["GEN 41:9"] = { look(P, 22, -3.4, 1.4, 12, 2) },
			["GEN 41:14"] = { look(P, -6, 0, 1.6, 10, 2), come(P, "JosephCalled", "joseph", { -12, 0 }, { { 4, 0.4 }, { 17, 0 } }, { 25, 0 }, 1.9) },
			["GEN 41:15"] = { look(P, 25.6, 0, 2.6, 12, 2) },
			["GEN 41:16"] = { look(P, 17, 0, 1.4, 14, 2) },
			["GEN 41:17"] = { look(P, 25.6, 0, 2.6, 14, 2) },
			["GEN 41:25"] = { look(P, 17, 0, 1.4, 14, 2) },
			["GEN 41:37"] = { look(P, 25.6, 0, 2.6, 12, 2) },
			["GEN 41:42"] = { cue("change", { id = "joseph", who = "JosephLord" }), look(P, 17, 0, 1.4, 16, 2) },
			["GEN 41:45"] = { go("joseph", { { 6, 0 }, { -12, 0 } }, 1.4, { gone = true }), look(P, 4, 0, 1.4, 12, 3) },
		},
		beats = {
			[1] = steps(
				message("You are a scribe", "A young one, and new, with a place at the back of Pharaoh's hall. You write down what is said here. This person is added to the story; the Bible does not speak of you."),
				pause(5),
				goal("Your place", nil, { walkTo("Go to the mats where the scribes sit", "courtmat", P, { 5, 3.8 }, 2.4) })
			),
			[3] = steps(
				sleep(1.5),
				show("dream_river"),
				scene(cattle("oxfat", "fat", 0, -111), "riverplain", "dream", "none"),
				message("What Pharaoh dreamed", "It is his dream and not yours. You see it as he told it to the court."),
				look(N, 0, -112, 1.4, 10, 3),
				goal("By the river", nil, { walkTo("Walk down toward the cattle", "kinenear", N, { 0, -101 }, 5) }),
				people(with(cattle("oxfat", "fat", 0, -111), cattle("oxlean", "lean", 1.5, -108))),
				look(N, 0, -112, 1.4, 10, 3),
				pause(10),
				sleep(2),
				people(LEFT, true),
				wake(2),
				message("Seven", "There were fourteen, and now there are seven, and nobody could tell that they had eaten (GEN 41:21)."),
				pause(5),
				sleep(2),
				hide("dream_river"),
				show("dream_earsgood"),
				scene({}, "earplain", "dream", "none"),
				goal("The second time", nil, { walkTo("Walk up to the stalk", "earsnear", N, { 110, 97 }, 3.6) }),
				look(N, 110, 92, 3, 12, 2),
				pause(2),
				show("dream_earsthin", 2),
				look(N, 112, 92, 2.6, 12, 3),
				pause(5),
				cue("swap", { from = "dream_earsgood", set = "dream_earsgone", sound = "rustle" }),
				pause(4),
				sleep(2),
				hide("dream_earsthin"),
				hide("dream_earsgone"),
				scene(COURT, "court", nil, "hush"),
				goal("The wise men", { "wisemen" }, {
					part("Bring a roll about dreams to the old magician", "do:pawise1"),
					part("Bring another to the wise man across the hall", "do:pawise2"),
				}),
				message("No answer", "They have read every roll on the shelf. Nobody will look at the king."),
				pause(4)
			),
			[8] = steps(
				scene(STREET, "street", nil, "city"),
				message("Over all Egypt", "Two chariots are coming up the great street, and the second is his (GEN 41:43)."),
				look(P, -34, 30, 1.4, 10, 2),
				goal("Bow the knee", { "bowing" }, { part("Kneel with the crowd as he goes by", "do:pabow") }),
				cue("bow", { id = "crowd", times = 1 }),
				look(P, -34, 6, 1.6, 12, 3),
				pause(8),
				message("New work", "They want scribes for the corn: quick ones, who can count. Tomorrow you go to Joseph's officers."),
				pause(5)
			),
		},
	},

	s2_plenty = {
		place = "granary",
		as = SCRIBE,
		wear = "scribe",
		land = T,
		dark = true,
		rise = true,
		around = "work",
		show = { "city_sacks5" },
		cast = HARVEST,
		when = {
			["GEN 41:46"] = { look(T, -18, -16.6, 1.4, 14, 3) },
			["GEN 41:47"] = { look(T, -22, 3, 1.4, 14, 2) },
			["GEN 41:49"] = { look(T, -28, -22, 3, 12, 2) },
			["GEN 41:51"] = { look(T, 13, 14.6, 0.9, 14, 2) },
			["GEN 41:52"] = { look(T, 14.6, 15.4, 0.8, 14, 2) },
			["GEN 41:55"] = { look(T, -26, -8, 1.3, 14, 3) },
			["GEN 41:56"] = { look(T, -35, -22, 1, 12, 2) },
		},
		before = {
			["GEN 41:50"] = steps(sleep(2), hide("city_plenty"), hide("city_yardplenty"), scene(HOME, "forecourt", "evening", "hush"), look(T, 14.4, 14, 1.2, 14, 2)),
			["GEN 41:53"] = steps(sleep(2), show("city_queue"), scene(FAMINE, "granary", "bright", "far")),
		},
		beats = {
			[2] = steps(
				message("The first good year", "Five sacks stand at the gate. Four stay with the farmer, and the fifth is laid up (GEN 41:34)."),
				goal("The fifth part", { "firstyear" }, { part("Carry one sack up the stair, and empty it through the roof", "do:cibin1") }),
				goal("The tally", { "firsttally" }, { part("Write it on your board", "do:citally1") }),
				sleep(2),
				hide("city_sacks5"),
				show("city_sacks10"),
				wake(2),
				message("The fourth good year", "Now there are ten sacks for every field. How many make the fifth part?"),
				goal("The fifth part of ten", { "fourthyear" }, {
					part("Empty a sack into the second storeroom", "do:cibin2"),
					part("And another", "do:cibin2b"),
				}),
				goal("The tally", { "fourthtally" }, { part("Write it on your board", "do:citally2") }),
				sleep(2),
				hide("city_sacks10"),
				show("city_plenty"),
				show("city_yardplenty"),
				wake(2),
				look(T, -27, -3, 1.2, 12, 3),
				message("The seventh good year", "The storerooms are full, and it is heaped in the yard, and it is heaped outside the gate."),
				goal("Count it", { "lasttally" }, { part("Go on writing", "do:citally3") }),
				goal("Without number", { "laydown" }, { part("Stop counting (GEN 41:49)", "do:cistop") }),
				look(T, -27, -3, 1.2, 12, 3),
				pause(4)
			),
			[5] = steps(
				goal("Open the storehouses", { "opening" }, {
					part("Break the seal on the first door", "do:ciopen1"),
					part("Break the seal on the second", "do:ciopen2"),
				}),
				message("Fair shares", "There are years of this to come. A sack for one who lives alone, and two for a great household."),
				goal("Sell them corn", { "selling" }, {
					part("Serve the old man", "do:cibuy1"),
					all("Serve the mother of eight", { "do:cibuy2", "do:cibuy2b" }),
				}),
				sleep(2),
				people(FOREIGN, true),
				wake(2),
				look(T, -21, 6, 1.3, 14, 3),
				message("Another year", "The line goes out of the gate, and you cannot see the end of it. Some have come from other countries (GEN 41:57)."),
				goal("From all countries", { "selling2" }, {
					part("Serve the man from the south", "do:ciforeign1"),
					part("Serve the trader", "do:ciforeign2"),
				}),
				light("evening", 4, 4),
				pause(3)
			),
		},
	},

	s3_brothers = {
		place = "mamre",
		hold = true,
		as = SCRIBE,
		land = C,
		dark = true,
		rise = true,
		light = "bright",
		around = "hush",
		show = { "canaan_mamre", "canaan_mamrefire", "city_money" },
		done = { "opening", "firstyear", "fourthyear" },
		cast = TENCAMP,
		when = {
			["GEN 42:1"] = { look(C, -45, 55, 1.2, 12, 3) },
			["GEN 42:3"] = { go("eb", { { -34, 66 }, { -22, 74 } }, 1.2, { group = true, apart = 0.5, gone = true }), one(C, "BenjaminLad", "eb11", { -46.4, 56 }, { cue = "walk", face = { -40, 58 } }) },
			["GEN 42:4"] = { look(C, -46.4, 56, 1.2, 12, 2) },
			["GEN 42:6"] = { cue("bow", { id = "eb", times = 1 }), look(T, -23, -10, 1, 14, 3) },
			["GEN 42:7"] = { look(T, -18, -16.6, 1.4, 14, 2) },
			["GEN 42:10"] = { look(T, -23, -10, 1.3, 14, 2) },
			["GEN 42:14"] = { look(T, -18, -16.6, 1.4, 14, 2) },
			["GEN 42:17"] = {
				go("eb", { { -21, 0 }, { -10, 8 } }, 1.5, { group = true, apart = 0.3, gone = true }),
				light("night", 5),
			},
			["GEN 42:21"] = { look(T, -23, -10, 1.3, 14, 2) },
			["GEN 42:23"] = { look(T, -20.4, -15.4, 1.4, 12, 2) },
			["GEN 42:24"] = { go("joseph", { { -13, -17.4 }, { -11.6, -19.6 } }, 1.5), look(T, -12, -19, 1.4, 12, 3) },
			["GEN 42:26"] = {
				go("eb", { { -20, 12 }, { -8, 20 } }, 1.3, { group = true, apart = 0.4, gone = true }),
				go("ass", { { -16, 14 }, { -6, 20 } }, 1.2, { group = true, apart = 0.5, gone = true }),
				look(T, -22, 6, 1.2, 12, 3),
			},
			["GEN 42:27"] = { look(B, 35, 26.6, 0.8, 12, 2) },
			["GEN 42:29"] = { look(C, -42, 57, 1.2, 12, 3) },
			["GEN 42:35"] = { look(C, -41, 60, 0.9, 12, 2) },
			["GEN 42:36"] = { look(C, -45, 55, 1.2, 12, 2) },
			["GEN 42:38"] = { look(C, -46, 55.6, 1.2, 14, 3), light("evening", 5) },
		},
		before = {
			["GEN 42:1"] = steps(message("Far from Egypt", "The famine has reached Canaan too. You are not there. This is what was told afterward."), pause(4)),
			["GEN 42:6"] = steps(
				back(ARRIVING, "granary", "bright", "far"),
				message("The line moves up", "Ten men in wool, from Canaan by the look of them. You wet your pen to write their names."),
				pause(7)
			),
			["GEN 42:18"] = steps(sleep(2), people(STANDING, true), light("bright", 0.5, 0.6), wake(2.5)),
			["GEN 42:27"] = away(INN, "beereast", "evening", "camp"),
			["GEN 42:29"] = away(SADCAMP, "mamre", "bright", "hush"),
		},
		beats = {
			[5] = steps(
				message("He has turned his back", "The men did not see his face. You did."),
				pause(4),
				go("joseph", { { -14, -17 }, { -18, -16.6 } }, 1.2, { face = { -22.5, -10 } }),
				pause(5)
			),
			[6] = steps(
				look(T, -25.7, -10.6, 1.2, 14, 2),
				go("guard1", { { -26.4, -9.4 }, { -31, -8 }, { -37, -10 } }, 1.2),
				go("eb2", { { -30, -9 }, { -36, -10.4 } }, 1.2),
				message("Simeon", "He is bound while the others look on, and led away (GEN 42:24)."),
				pause(6),
				sleep(2),
				show("city_brothersacks"),
				people(WAITING, true),
				wake(2),
				goal("Fill their sacks", { "brosacks" }, {
					part("Fill the first sacks with corn", "do:cibrofill1"),
					part("Fill the others", "do:cibrofill2"),
				}),
				cue("swap", { from = "city_brothersacks", set = "city_brotherfull" }),
				message("One thing more", "An order from Joseph himself, and said quietly: the money goes back. All of it, each man's in his own sack."),
				goal("Every man's money", { "bromoney" }, {
					part("Put the money back in the first sacks", "do:cibroback1"),
					part("Put it back in the others", "do:cibroback2"),
					part("Pack bread for the journey", "do:cibroway"),
				}),
				hide("city_money"),
				pause(2)
			),
		},
	},

	s4_benjamin = {
		place = "mamre",
		hold = true,
		as = SCRIBE,
		land = C,
		dark = true,
		rise = true,
		light = "bright",
		around = "hush",
		show = { "canaan_mamre", "canaan_mamrefire", "city_tableown" },
		done = { "opening", "firstyear", "fourthyear" },
		cast = NINECAMP,
		when = {
			["GEN 43:1"] = { look(C, -45, 55, 1.2, 12, 3) },
			["GEN 43:3"] = { go("eb4", { { -43.4, 56.2 } }, 1.2, { face = { -45, 55 } }), look(C, -43.6, 56.4, 1.3, 12, 3) },
			["GEN 43:6"] = { look(C, -45, 55, 1.2, 12, 2) },
			["GEN 43:8"] = { look(C, -43.6, 56.4, 1.3, 12, 2) },
			["GEN 43:11"] = { look(C, -45, 55, 1.2, 12, 2) },
			["GEN 43:16"] = { look(T, -18, -16.6, 1.4, 14, 2) },
			["GEN 43:19"] = { go("eb1", { { 14, 15 } }, 1.2, { face = { 15.6, 14 } }), look(T, 15.2, 14.4, 1.4, 14, 2) },
			["GEN 43:23"] = { come(T, "Brother1", "eb2", { 21, 14 }, { { 17, 14.2 }, { 14.2, 18.6 } }, { 12, 18 }), look(T, 17.6, 14, 1.4, 12, 3) },
			["GEN 43:26"] = { cue("bow", { id = "eb", times = 1 }), look(T, 40, 15, 1.4, 14, 3) },
			["GEN 43:29"] = { look(T, City.waits(11)[1], City.waits(11)[2], 1.2, 14, 2) },
			["GEN 43:30"] = { go("joseph", { { 41, 15.6 }, { 44.4, 15.1 }, { 46.4, 11 } }, 2.2), look(T, 44, 15, 1.4, 12, 3) },
			["GEN 43:31"] = { go("joseph", { { 44.4, 15.1 }, { 40.6, 15.6 } }, 1.4, { face = { 32, 12 } }), show("city_food", 1.5) },
			["GEN 43:32"] = { look(T, 32, 22, 1, 14, 2) },
			["GEN 43:33"] = { look(T, 32, 8, 1.2, 14, 3) },
			["GEN 43:34"] = { show("city_five", 1), look(T, 40, 7, 1, 14, 3) },
		},
		before = {
			["GEN 43:15"] = steps(back(ELEVENBACK, "granary", "bright", "far"), message("They have come back", "The same men, and one more with them, who is younger."), pause(3)),
			["GEN 43:18"] = scene(GUESTS, "forecourt", "bright", "hush"),
			["GEN 43:26"] = scene(HALL, "househall2", nil, "hush"),
			["GEN 43:33"] = steps(
				message("The ledger", "Their names are in your roll, in the order they were born: Reuben, Simeon, Levi, Judah, Dan, Naphtali, Gad, Asher, Issachar, Zebulun, and Benjamin the youngest."),
				goal("Seat them by age", { "seating" }, {
					all("Reuben, Simeon, Levi, Judah", { "do:ciseat1", "do:ciseat2", "do:ciseat3", "do:ciseat4" }),
					all("Then Dan, Naphtali, Gad, Asher", { "do:ciseat5", "do:ciseat6", "do:ciseat7", "do:ciseat8" }),
					all("Then Issachar, Zebulun, Benjamin", { "do:ciseat9", "do:ciseat10", "do:ciseat11" }),
				}),
				pause(4)
			),
		},
		beats = {
			[4] = steps(
				goal("Dinner at noon", { "meal" }, {
					part("Bring the guests water for their feet", "do:cimealfeet"),
					part("Give their asses provender", "do:cimealasses"),
				}),
				people(with(GUESTS, one(T, "Brother1", "eb2", { 14.2, 18.6 }, { face = { 12, 18 } }), SERVING)),
				goal("Three tables", { "tables" }, {
					part("Set Joseph's table, apart", "do:citab1"),
					part("Set the long table for the brothers", "do:citab2"),
					part("Set the Egyptians' table", "do:citab3"),
				}),
				pause(2)
			),
			[6] = steps(message("They look at one another", "Who told this man how old they are?"), pause(4), light("evening", 4, 4), pause(3)),
		},
	},

	s5_cup = {
		place = "forecourt",
		as = SCRIBE,
		wear = "scribe",
		land = T,
		dark = true,
		rise = true,
		light = "night",
		around = "camp",
		show = { "city_cupgoing", "city_tableown" },
		cast = NIGHTWORK,
		when = {
			["GEN 44:1"] = { look(T, 14, 20, 1.2, 12, 3) },
			["GEN 44:2"] = { look(T, 12, 21, 0.8, 16, 2) },
			["GEN 44:3"] = { look(T, 3, 0, 1.2, 12, 3) },
			["GEN 44:4"] = { look(T, 16, 16, 1.4, 14, 2) },
			["GEN 44:6"] = { look(T, 1.4, -44, 1.4, 14, 2) },
			["GEN 44:7"] = { look(T, 4.2, -50, 1.3, 14, 2) },
			["GEN 44:11"] = { cue("show", { set = "city_roadsacks", fade = 1, sound = "rustle" }), look(T, 6.2, -50, 0.6, 12, 2) },
			["GEN 44:12"] = { show("city_cup"), look(T, City.sack(11)[1] - 0.5, City.sack(11)[2], 0.8, 18, 3) },
			["GEN 44:13"] = { cue("bow", { id = "eb", times = 1 }), look(T, 4.2, -50, 1.1, 14, 3) },
			["GEN 44:14"] = { cue("bow", { id = "eb", times = 1 }), look(T, 32, 13, 1, 14, 3) },
			["GEN 44:15"] = { look(T, 40.2, 14, 1.4, 14, 2) },
			["GEN 44:16"] = { look(T, FALLEN(4)[1], FALLEN(4)[2], 1.3, 14, 2) },
			["GEN 44:17"] = { look(T, 40.2, 14, 1.4, 14, 2) },
			["GEN 44:18"] = { go("eb4", { { 34, 14.8 }, { 37.8, 14.6 } }, 1.2, { face = { 40.2, 14 } }), look(T, 36, 14.6, 1.4, 16, 3) },
			["GEN 44:20"] = { look(T, FALLEN(11)[1], FALLEN(11)[2], 1.2, 14, 3) },
			["GEN 44:22"] = { look(T, 38, 14.4, 1.4, 16, 2) },
			["GEN 44:30"] = { look(T, FALLEN(11)[1], FALLEN(11)[2], 1.2, 14, 3) },
			["GEN 44:32"] = { look(T, 38, 14.4, 1.4, 18, 2) },
			["GEN 44:34"] = { look(T, 40.2, 14, 1.5, 18, 3) },
		},
		before = {
			["GEN 44:3"] = steps(sleep(1.5), hide("city_cupgoing"), people(LEAVING, true), light("dawn", 0.5, 0.6), wake(2)),
			["GEN 44:12"] = steps(
				message("From the eldest", "The steward will have it done in order. You have the order in your roll: Reuben, Simeon, Levi, Judah, Dan, Naphtali, Gad, Asher, Issachar, Zebulun, Benjamin."),
				goal("Search the sacks", { "search" }, {
					all("Open the sacks, from the eldest on", { "do:cisack1", "do:cisack2", "do:cisack3", "do:cisack4", "do:cisack5", "do:cisack6", "do:cisack7", "do:cisack8", "do:cisack9", "do:cisack10" }),
					part("Open the youngest brother's sack", "do:cisack11"),
				})
			),
			["GEN 44:14"] = steps(sleep(2), hide("city_roadsacks"), hide("city_cup"), scene(JUDGED, "househall2", nil, "hush")),
		},
		beats = {
			[2] = steps(
				scene(HURRY, "cityroad", "dawn", "hush"),
				goal("Up, after the men", nil, { walkTo("Keep up with the steward, north along the road", "overtake", T, { 1, -42 }, 6) }),
				pause(2)
			),
			[4] = steps(light("dim", 4), message("Nobody speaks", "You saw it put there by lamplight. You look at your board, and write nothing."), pause(6)),
		},
	},

	s6_reveal = {
		place = "househall2",
		as = SCRIBE,
		wear = "scribe",
		land = T,
		dark = true,
		rise = true,
		around = "hush",
		show = { "city_tableown", "canaan_mamre", "canaan_mamrefire" },
		cast = JUDGED,
		when = {
			["GEN 45:1"] = { look(T, 40.2, 14, 1.5, 16, 3) },
			["GEN 45:3"] = { look(T, 40.2, 14, 1.5, 14, 3) },
			["GEN 45:4"] = { go("joseph", { { 37.6, 13.4 } }, 0.9, { face = { 30, 13 } }), look(T, 37.6, 13.4, 1.4, 16, 3) },
			["GEN 45:5"] = { light(nil, 4) },
			["GEN 45:14"] = { look(T, 36.4, 14, 1.4, 22, 3) },
			["GEN 45:15"] = { look(T, 34, 13, 1.3, 14, 3) },
			["GEN 45:16"] = { look(P, 25.6, 0, 2.6, 12, 3) },
			["GEN 45:21"] = { look(T, 3, 24, 1.2, 12, 3) },
			["GEN 45:24"] = { look(T, 16, 13, 1.4, 14, 2) },
			["GEN 45:25"] = { look(C, -42, 57, 1.2, 12, 3) },
			["GEN 45:26"] = { look(C, -45, 55, 1.2, 14, 2) },
			["GEN 45:27"] = { look(C, -38, 51, 1.4, 12, 3) },
			["GEN 45:28"] = { look(C, -45, 55, 1.2, 16, 3) },
		},
		before = {
			["GEN 45:3"] = steps(sleep(2), hide("city_doorshut"), away(ALONE, "housewatch", "dim", "none"), message("Behind the door", "No Egyptian was there. This is what was told afterward."), pause(3)),
			["GEN 45:14"] = steps(sleep(1), people(EMBRACE, true), wake(2)),
			["GEN 45:16"] = back(GLAD, "courtnear", nil, "hush"),
			["GEN 45:21"] = steps(sleep(1.5), show("city_travelfood"), show("city_robes"), scene(WAGONS, "forecourt", nil, "work")),
			["GEN 45:24"] = steps(
				goal("Load the wagons", { "wagons" }, {
					part("Put corn on the first wagon", "do:ciwag1"),
					part("Put bread on the second", "do:ciwag2"),
					part("And meat for the journey", "do:ciwag3"),
				}),
				cue("change", { id = "wag1", who = "wagonload" }),
				cue("change", { id = "wag2", who = "wagonload" }),
				goal("Changes of raiment", { "raiment" }, {
					part("Give each of the ten his own", "do:cirobe1"),
					part("Give Benjamin five (GEN 45:22)", "do:cirobe2"),
				}),
				pause(3)
			),
			["GEN 45:25"] = away(TIDINGS, "mamre", "evening", "hush"),
		},
		beats = {
			[2] = steps(
				go("steward", { { 22, 15.4 }, { 12, 12 } }, 2.4, { gone = true }),
				go("serv", { { 23, 16 }, { 12, 16 } }, 2.2, { group = true, apart = 0.5, gone = true }),
				go("maid", { { 23, 16 }, { 12, 15 } }, 2.2, { group = true, gone = true }),
				goal("Every man out", nil, { walkTo("Leave the room with the others, by the door to the west", "roomleft", T, { 13.6, 14 }, 2.6) }),
				show("city_doorshut"),
				people(DRIVEN_OUT),
				goal("Outside", { "outside" }, { part("Stand by the closed door", "do:cilisten") }),
				light("dim", 4),
				message("Weeping", "It is a man's voice, and it is his. The servants look at the ground."),
				pause(5)
			),
			[6] = steps(
				go("wag", { { 2.4, -20 }, { 2.4, -62 } }, 1.2, { group = true, apart = 2, gone = true }),
				go("eb", { { 4.4, -20 }, { 4.4, -62 } }, 1.3, { group = true, apart = 0.6, gone = true }),
				look(T, 3, 4, 1.4, 12, 3),
				goal("See them off", nil, { walkTo("Walk out to the road", "seeoff", T, { 5, 8 }, 5) }),
				pause(5)
			),
		},
	},

	s7_jacob = {
		place = "beernight",
		hold = true,
		plain = true,
		as = SCRIBE,
		land = B,
		dark = true,
		rise = true,
		light = "evening",
		around = "camp",
		show = { "beersheba_tents", "beersheba_fire" },
		cast = SLEEPING,
		when = {
			["GEN 46:1"] = { look(B, -20, 15, 1.2, 12, 3), light("night", 6) },
			["GEN 46:2"] = { look(B, -8, -6, 2, 8, 4) },
			["GEN 46:5"] = { look(B, -14, 26, 1.2, 10, 4) },
			["GEN 46:29"] = { look(G, M[1], M[2], 1.4, 22, 3) },
			["GEN 46:30"] = { look(G, M[1] + 0.4, M[2], 1.4, 20, 2) },
			["GEN 46:31"] = { look(G, M[1] + 6, 8, 1.3, 12, 2) },
			["GEN 47:1"] = { look(P, 19.6, 2.4, 1.4, 14, 3) },
			["GEN 47:3"] = { look(P, 14.6, -1, 1.4, 14, 2) },
			["GEN 47:5"] = { look(P, 25.6, 0, 2.6, 14, 2) },
			["GEN 47:7"] = { look(P, 18, -1, 1.4, 14, 3) },
			["GEN 47:9"] = { look(P, 20.6, -1.4, 1.3, 18, 2) },
			["GEN 47:10"] = { go("jacob", { { 8, 0 }, { -12, 0 } }, 0.8, { gone = true }) },
			["GEN 47:11"] = { look(G, 18, -8, 1.2, 8, 4) },
			["GEN 47:12"] = { look(G, 3.4, 8, 0.8, 12, 3) },
		},
		before = {
			["GEN 46:5"] = steps(sleep(2), people(RISING, true), light("dawn", 0.5, 0.6), wake(2.5)),
			["GEN 46:28"] = steps(
				back(HIGHROAD, "goshenroad", nil, "work"),
				message("To Goshen", "He has made ready his chariot, and you are to go with it, with your board."),
				come(G, "Judah", "eb4", { -22, 4 }, { { -44, 4 } }, { -50, 1 }, 1.8),
				look(G, -30, 4, 1.4, 12, 2),
				pause(5)
			),
			["GEN 46:29"] = steps(
				people(FOLLOWING),
				goal("Behind the chariot", nil, { walkTo("Follow it along the road, to where the wagons are", "goshenmet", G, { M[1] - 9, 7 }, 6) }),
				sleep(1),
				people(MET, true),
				{ kind = "travel", place = "goshenmeet" },
				wake(2)
			),
			["GEN 47:1"] = scene(PRESENTED, "courtnear", nil, "hush"),
			["GEN 47:7"] = steps(
				go("eb", { { 8, -3 }, { 2, -6 } }, 1.4, { group = true, apart = 0.3, gone = true }),
				come(P, "JacobOld", "jacob", { 0, 0 }, { { 14, -0.6 }, { 20.6, -1.4 } }, { 25, 0 }, 1.5),
				look(P, 8, 0, 1.4, 12, 2),
				pause(7)
			),
			["GEN 47:11"] = steps(sleep(2), show("goshen_tents"), show("goshen_fires"), show("goshen_bread"), scene(SETTLED, "goshencamp", nil, "flock")),
		},
		beats = {
			[4] = steps(
				message("A good while", "Nobody counts how long they stand there. Every man looks somewhere else."),
				pause(6),
				goal("To Pharaoh", nil, { walkTo("Go back to the chariot", "carback", G, { M[1] - 12, 4 }, 4.5) })
			),
			[6] = steps(
				goal("Bread, family by family", { "families" }, {
					part("Bring bread to Jacob's tent", "do:gofam1"),
					part("Bring bread to Reuben's household", "do:gofam2"),
					part("Bring bread to Judah's household", "do:gofam3"),
					part("Bring bread to Benjamin's household", "do:gofam4"),
				}),
				goal("The ledger", { "ledger" }, { part("Write where each family lives", "do:gowrite") }),
				light("evening", 5, 5),
				look(G, 18, -10, 1.4, 6, 4),
				pause(5)
			),
		},
	},

	s8_good = {
		place = "househall2",
		as = SCRIBE,
		wear = "scribeold",
		land = T,
		dark = true,
		rise = true,
		light = "evening",
		around = "hush",
		show = { "city_tableown" },
		cast = LATER,
		when = {
			["GEN 50:16"] = { look(T, 35, 14.4, 1.4, 14, 2) },
			["GEN 50:17"] = { look(T, 40.2, 14, 1.4, 18, 3) },
			["GEN 50:18"] = { cue("bow", { id = "eb", times = 2 }), look(T, 31, 13, 1, 14, 3) },
			["GEN 50:19"] = { look(T, 40.2, 14, 1.5, 14, 2) },
			["GEN 50:20"] = { light(nil, 5), go("joseph", { { 37, 13.6 } }, 0.9, { face = { 30, 13 } }), look(T, 38, 13.8, 1.5, 18, 3) },
			["GEN 50:21"] = { look(T, 36, 13.4, 1.4, 14, 3) },
		},
		before = {
			["GEN 50:18"] = steps(go("sent", { { 28, 18 }, { 12, 14 } }, 1.4, { gone = true }), people(COMING), look(T, 22, 14, 1.4, 12, 3), pause(11)),
		},
		beats = {
			[1] = steps(message("Many years later", "Your own hair is grey, and you still keep his books. Jacob has died, and been carried home and buried in Canaan (GEN 49:33, 50:13)."), pause(6)),
		},
	},
} :: { [string]: any }
