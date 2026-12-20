--!strict
-- The night raid of GEN 14:15, as plain numbers: the server runs it and the
-- screen shows it. There are two parts. "creep": come near without waking the
-- camp; a watchman who sees you only sends you back to your last hiding place.
-- "free": the fight has begun, and the captives have guards. Drive them off with
-- a staff, or go by in the tall grass; both ways end as the verse says. Nobody
-- is killed on the screen, and there is no blood: a beaten man falls, gets up
-- and runs. All of it is Gameplay addition. Pure, in metres from the land's
-- middle.

local Action = require("./ActionRules")
local Settings = require("./ActionSettings")
local Stealth = require("./StealthRules")
local Wild = require("./WildRules")

export type Place = { x: number, z: number, faceX: number, faceZ: number, speed: number }
export type Event = { kind: string, man: number?, n: number? }
export type Post = { at: { number }, path: { { number } }?, face: { number }? }
export type Plan = {
	cover: { { number } }, -- tall grass: x, z and radius
	walls: { { number } }, -- what cannot be seen through: x, z and radius
	safe: { { number } }, -- places to be drawn back to
	creep: { Post },
	free: { Post },
	toward: { number }, -- where the noise of the fight is
	line: { Post }?, -- those who come at the player in a battle
	rush: boolean?, -- JOS 10:10: from the first they only give way
}
type Man = {
	beast: Wild.Beast,
	x: number,
	z: number,
	home: { number },
	path: { { number } }?,
	leg: number,
	wait: number,
	yaw: number,
	face: number, -- the way he looks when nothing is wrong
	notice: number,
	lure: { x: number, z: number, till: number }?,
}
export type Sim = {
	plan: Plan,
	part: string,
	men: { Man },
	fighter: Action.Fighter,
	level: Settings.Level,
	crouched: boolean,
	caught: number, -- how many times
	stillTill: number, -- a moment to breathe after being drawn back
	t: number, -- how long a battle has gone on
	up: boolean, -- whether Moses' hands are up
	front: number, -- metres the line has been pushed east
	won: boolean,
}

local Raid = {}

Wild.KINDS.raider = { sight = 13, warnAt = 8, home = 15, warn = 1.2, speed = 4.6, reach = 1.7, harm = 15, rest = 1.6, nerve = 5 }
Raid.FALL = 1.2 -- seconds a beaten man is down before he runs
local STROLL, LOOK = 1.1, 3 -- metres a second on watch; seconds he stands at each end
local LURED, HEARS = 7, 16 -- a thrown stone: for how long, and from how far
Wild.KINDS.amalek = { sight = 60, warnAt = 9, home = 26, warn = 1.1, speed = 4.4, reach = 1.7, harm = 13, rest = 1.6, nerve = 4 }

-- The battle of EXO 17:8-13. "When Moses held up his hand, that Israel prevailed:
-- and when he let down his hand, Amalek prevailed" (17:11). Nothing the player does
-- changes his hands. They tire and fall, until Aaron and Hur stay them up, and
-- then they are "steady until the going down of the sun" (17:12). How long each
-- time lasts is Gameplay addition.
Raid.HANDS = { 18, 12, 16, 13, 13, 13 } -- seconds: up, down, up, down, up, down
Raid.STEADY = 85 -- the sum of them
Raid.SUNSET = 125
local PRESS = { up = 0.55, down = -0.5 } -- metres a second the line moves
Raid.FRONT = { -9, 13 }
Raid.RUSH = 70 -- seconds, when they only give way
local AGAIN = 5 -- seconds until another man comes

function Raid.hands(t: number): (boolean, boolean) -- up, and held by Aaron and Hur
	if t >= Raid.STEADY then
		return true, true
	end
	for i, long in Raid.HANDS do
		if t < long then
			return i % 2 == 1, false
		end
		t -= long
	end
	return true, true
end

local KINDER = 0.45 -- after two failures the watchmen grow careless

local function yawTo(fromX: number, fromZ: number, toX: number, toZ: number): number
	return math.atan2(toX - fromX, toZ - fromZ)
end

local function men(posts: { Post }, now: number, kind: string): { Man }
	local list = {}
	for i, post in posts do
		local face = if post.face then yawTo(post.at[1], post.at[2], post.face[1], post.face[2]) else 0
		list[i] = { beast = Wild.new(kind, now), x = post.at[1], z = post.at[2], home = post.at, path = post.path, leg = 1, wait = 0, yaw = face, face = face, notice = 0 }
	end
	return list
end

function Raid.new(plan: Plan, part: string, level: string, now: number): Sim
	local choices = Settings.fresh()
	choices.level = if Settings.LEVELS[level] then level else choices.level
	return {
		plan = plan,
		part = part,
		men = men(if part == "line" then plan.line :: any elseif part == "free" then plan.free else plan.creep, now, if part == "line" then "amalek" else "raider"),
		t = 0,
		up = true,
		front = 0,
		won = false,
		fighter = Action.new(now),
		level = Settings.numbers(choices),
		crouched = false,
		caught = 0,
		stillTill = now,
	}
end

function Raid.inCover(plan: Plan, x: number, z: number): boolean
	for _, it in plan.cover do
		if (x - it[1]) ^ 2 + (z - it[2]) ^ 2 < it[3] ^ 2 then
			return true
		end
	end
	return false
end

-- Whether something solid stands between two places.
function Raid.blocked(plan: Plan, ax: number, az: number, bx: number, bz: number): boolean
	local dx, dz = bx - ax, bz - az
	local long = dx * dx + dz * dz
	if long < 0.01 then
		return false
	end
	for _, it in plan.walls do
		local t = math.clamp(((it[1] - ax) * dx + (it[2] - az) * dz) / long, 0, 1)
		if (ax + dx * t - it[1]) ^ 2 + (az + dz * t - it[2]) ^ 2 < it[3] ^ 2 then
			return true
		end
	end
	return false
end

-- A request from the player. Anything unknown does nothing.
function Raid.ask(sim: Sim, what: any, value: any, now: number): boolean
	if what == "strike" or what == "sweep" or what == "roll" then
		return Action.act(sim.fighter, what, now, sim.level)
	elseif what == "guard" then
		return Action.setGuard(sim.fighter, value == true, now, sim.level)
	elseif what == "crouch" then
		sim.crouched = value == true
		return true
	end
	return false
end

-- A stone clatters somewhere, and those near enough go to look.
function Raid.noise(sim: Sim, x: number, z: number, now: number)
	for _, man in sim.men do
		if (man.x - x) ^ 2 + (man.z - z) ^ 2 < HEARS ^ 2 and man.beast.mood == "calm" then
			man.lure = { x = x, z = z, till = now + LURED }
		end
	end
end

-- Everyone left runs: the raid is won (GEN 14:15).
function Raid.rout(sim: Sim, now: number)
	for _, man in sim.men do
		if man.beast.mood ~= "gone" and man.beast.mood ~= "flee" then
			man.beast.mood, man.beast.since = "flee", now - Raid.FALL
		end
	end
end

function Raid.slow(sim: Sim): number
	if sim.fighter.doing == "stagger" then
		return 0.15
	end
	return (if sim.fighter.guard then 0.45 else 1) * (if sim.crouched then 0.5 else 1)
end

-- The nearest hiding place to be drawn back to.
function Raid.back(sim: Sim, x: number, z: number): { number }
	local best, far = sim.plan.safe[1], math.huge
	for _, at in sim.plan.safe do
		local d = (at[1] - x) ^ 2 + (at[2] - z) ^ 2
		if d < far then
			best, far = at, d
		end
	end
	return best
end

local function look(sim: Sim, man: Man, place: Place, dt: number): number
	local dx, dz = place.x - man.x, place.z - man.z
	local metres = math.sqrt(dx * dx + dz * dz)
	man.notice = Stealth.step(man.notice, {
		metres = metres,
		degrees = Action.angle(math.sin(man.yaw), math.cos(man.yaw), dx, dz),
		sight = Wild.KINDS.raider.sight * (if man.lure then 0.5 else 1),
		blocked = Raid.blocked(sim.plan, man.x, man.z, place.x, place.z),
		crouched = sim.crouched,
		inCover = Raid.inCover(sim.plan, place.x, place.z),
		speed = place.speed,
	}, dt, sim.level.notice * (if sim.caught >= 2 then KINDER else 1))
	return metres
end

local function walk(man: Man, x: number, z: number, pace: number, dt: number, stop: number): boolean
	local dx, dz = x - man.x, z - man.z
	local long = math.sqrt(dx * dx + dz * dz)
	if long <= stop + 0.01 then
		return true
	end
	local go = math.min(pace * dt, long - stop)
	man.x += dx / long * go
	man.z += dz / long * go
	man.yaw = math.atan2(dx, dz)
	return false
end

-- On watch: along his path and back, or standing and looking slowly about.
local function watch(man: Man, now: number, dt: number)
	local lure = man.lure
	if lure then
		if now > lure.till then
			man.lure = nil
		else
			walk(man, lure.x, lure.z, STROLL * 1.5, dt, 1.2)
		end
		return
	end
	local path = man.path
	if path then
		if man.wait > 0 then
			man.wait -= dt
			man.yaw += math.sin(now * 1.3) * 0.5 * dt
		elseif walk(man, path[man.leg][1], path[man.leg][2], STROLL, dt, 0.1) then
			man.leg = man.leg % #path + 1
			man.wait = LOOK
		end
	elseif walk(man, man.home[1], man.home[2], STROLL, dt, 0.3) then
		man.yaw = man.face + math.sin(now * 0.55 + man.home[1]) * 0.9
	end
end

local function stepGuard(sim: Sim, i: number, man: Man, place: Place, metres: number, others: boolean, now: number, dt: number, events: { Event })
	local beast = man.beast
	local kind = Wild.KINDS[beast.kind]
	local line = sim.part == "line"
	local home = man.home[1] + (if line then sim.front else 0)
	local speed = sim.level.beastSpeed * (if line then (if sim.up then 0.8 else 1.15) else 1)
	if beast.mood == "gone" then
		return
	end
	if beast.mood == "warn" and others then
		beast.since += dt -- one at a time: the rest hold back
	end
	local before = beast.mood
	local fromHome = math.sqrt((man.x - home) ^ 2 + (man.z - man.home[2]) ^ 2)
	local noticed = line or man.notice >= Stealth.CERTAIN or (before ~= "calm" and before ~= "home" and man.notice > 0)
	local blow = Wild.step(beast, { metres = metres, fromHome = fromHome, noticed = noticed }, now, speed)
	if beast.mood ~= before then
		table.insert(events, { kind = beast.mood, man = i })
		if beast.mood == "home" then
			man.notice = 0
		end
	end
	if blow then
		local how = Action.take(sim.fighter, kind.harm, Action.angle(place.faceX, place.faceZ, man.x - place.x, man.z - place.z), now, sim.level)
		table.insert(events, { kind = how, man = i })
		if how == "turned" and Wild.shaken(beast, 2, now) then
			table.insert(events, { kind = "driven", man = i })
		end
	end
	if line and (beast.mood == "alert" or beast.mood == "calm") and metres > kind.warnAt * 0.8 then -- he comes looking for you
		walk(man, place.x, place.z, STROLL * 1.8, dt, 2)
		return
	elseif beast.mood == "calm" then
		watch(man, now, dt)
		return
	end
	man.lure = nil
	local pace, way = Wild.pace(beast, now, speed)
	if way == "home" then
		walk(man, home, man.home[2], STROLL * 1.6, dt, 0)
	elseif way == "you" then
		walk(man, place.x, place.z, pace, dt, 0.9)
	elseif way == "face" then
		man.yaw = yawTo(man.x, man.z, place.x, place.z)
	elseif way == "away" and now - beast.since > Raid.FALL then -- northward, the way the verse tells
		if line then -- eastward, behind their own people
			walk(man, man.x + 60, man.z + (man.z - place.z) * 0.4, pace * 1.2, dt, 0)
		else
			walk(man, man.x + (man.x - place.x) * 0.4, man.z - 60, pace * 1.2, dt, 0)
		end
	end
end

function Raid.step(sim: Sim, place: Place, now: number, dt: number): { Event }
	local events: { Event } = {}
	Action.settle(sim.fighter, now, sim.level)
	if now < sim.stillTill then
		return events
	end
	if sim.part == "creep" then
		for i, man in sim.men do
			look(sim, man, place, dt)
			if man.notice >= Stealth.CERTAIN then
				sim.caught += 1
				sim.stillTill = now + 1.5
				for _, each in sim.men do
					each.notice, each.lure = 0, nil
				end
				return { { kind = "caught", man = i } }
			end
			watch(man, now, dt)
		end
		return events
	end
	if sim.part == "line" and not sim.won then
		sim.t += dt
		local up, held = Raid.hands(sim.t)
		if sim.plan.rush then
			up, held = true, false
		end
		if up ~= sim.up or (held and sim.t - dt < Raid.STEADY) then
			sim.up = up
			table.insert(events, { kind = if held then "held" elseif up then "up" else "down" })
		end
		sim.front = math.clamp(sim.front + (if up then PRESS.up else PRESS.down) * dt, Raid.FRONT[1], Raid.FRONT[2])
		if sim.t >= (if sim.plan.rush then Raid.RUSH else Raid.SUNSET) then
			sim.won = true
			Raid.rout(sim, now)
			table.insert(events, { kind = "won" })
			return events
		end
		for _, man in sim.men do -- when one has had enough, another comes
			if man.beast.mood == "gone" and now - man.beast.since > AGAIN * (if up then 2 else 1) then
				man.beast, man.notice = Wild.new("amalek", now), 0
				man.x, man.z = man.home[1] + sim.front, man.home[2]
			end
		end
	end
	local charging = 0
	for i, man in sim.men do
		charging = if man.beast.mood == "charge" then i else charging
	end
	for i, man in sim.men do
		local metres = look(sim, man, place, dt)
		stepGuard(sim, i, man, place, metres, charging ~= 0 and charging ~= i, now, dt, events)
		if man.beast.mood == "charge" then
			charging = i
		end
		local mood = man.beast.mood
		if mood ~= "gone" and mood ~= "flee" then
			local force = Action.meets(sim.fighter, i, metres, Action.angle(place.faceX, place.faceZ, man.x - place.x, man.z - place.z), now)
			if force then
				man.notice = 1
				table.insert(events, { kind = "struck", man = i, n = force })
				if sim.part == "line" then -- when his hands are down, a blow does little
					force *= if sim.up then 1.6 else 0.6
				end
				if Wild.shaken(man.beast, force, now) then
					table.insert(events, { kind = "driven", man = i })
				end
			end
		end
	end
	if Action.spent(sim.fighter) then -- your own people pull you out
		sim.caught += 1
		sim.fighter = Action.new(now)
		sim.stillTill = now + 1.5
		for _, man in sim.men do
			if man.beast.mood ~= "gone" and man.beast.mood ~= "flee" then
				man.beast, man.x, man.z, man.notice, man.lure = Wild.new(man.beast.kind, now), man.home[1] + sim.front, man.home[2], 0, nil
			end
		end
		table.insert(events, { kind = "spent" })
	end
	return events
end

-- How far the player has been noticed, at most: what the eye on the screen shows.
function Raid.notice(sim: Sim): number
	local most = 0
	for _, man in sim.men do
		if man.beast.mood ~= "gone" and man.beast.mood ~= "flee" then
			most = math.max(most, if man.beast.mood == "calm" or man.beast.mood == "home" then man.notice else 1)
		end
	end
	return most
end

return Raid
