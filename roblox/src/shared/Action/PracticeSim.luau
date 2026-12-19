--!strict
-- Everything that happens in the practice ground, as plain numbers: the server
-- runs it and the screens show it. Players only ask; this decides. Pure, in
-- metres from the ground's middle, so whole encounters can be tested.

local Action = require("./ActionRules")
local Companion = require("./CompanionRules")
local Ground = require("./PracticeGround")
local Hazard = require("./HazardRules")
local Settings = require("./ActionSettings")
local Stealth = require("./StealthRules")
local Travel = require("./TravelRules")
local Wild = require("./WildRules")

-- Where a player is and how they move, as the server sees their character.
export type Place = { x: number, z: number, faceX: number, faceZ: number, speed: number }
export type Event = { kind: string, who: any?, beast: number?, text: string?, n: number? }
type Player = {
	fighter: Action.Fighter,
	choices: Settings.Choices,
	level: Settings.Level,
	crouched: boolean,
	danger: string?,
	inside: number, -- seconds spent in that danger
	climb: number?, -- height on the rock face
	climbing: number, -- -1, 0 or 1: the way they ask to go
	fast: boolean,
	fell: string?, -- the last rock fall already counted
}
type Creature = { beast: Wild.Beast, x: number, z: number, home: { number }, yaw: number, notice: { [any]: number }, after: any? }
type Friend = { mind: Companion.Mind, x: number, z: number, yaw: number }
export type Sim = { players: { [any]: Player }, beasts: { Creature }, friends: { [any]: Friend } }

local Sim = {}

local BACK = 20 -- seconds before an animal that ran off returns
local FRIEND = { walk = 2.6, hurry = 6, shelter = 3.4 } :: { [string]: number }

function Sim.new(now: number): Sim
	local sim: Sim = { players = {}, beasts = {}, friends = {} }
	local function add(kind: string, at: { number })
		table.insert(sim.beasts, { beast = Wild.new(kind, now), x = at[1], z = at[2], home = at, yaw = 0, notice = {} })
	end
	for _, at in Ground.POSTS do
		add("target", at)
	end
	for _, it in Ground.BEASTS do
		add(it.kind, it.at)
	end
	return sim
end

function Sim.join(sim: Sim, who: any, choices: any, now: number)
	local clean = Settings.clean(choices)
	sim.players[who] = {
		fighter = Action.new(now),
		choices = clean,
		level = Settings.numbers(clean),
		crouched = false,
		inside = 0,
		climbing = 0,
		fast = false,
	}
	sim.friends[who] = { mind = Companion.new(now), x = Ground.SPAWN[1] + 1.5, z = Ground.SPAWN[2] + 1.4, yaw = 0 }
end

function Sim.leave(sim: Sim, who: any)
	sim.players[who], sim.friends[who] = nil, nil
	for _, creature in sim.beasts do
		creature.notice[who] = nil
		if creature.after == who then
			creature.after = nil
		end
	end
end

-- A request from a player. Anything unknown, or not allowed now, does nothing.
function Sim.ask(sim: Sim, who: any, what: any, value: any, place: Place, now: number): boolean
	local p = sim.players[who]
	if not p or type(what) ~= "string" then
		return false
	end
	local swimming = Travel.swims(Ground.depth(place.x, place.z))
	if what == "strike" or what == "sweep" or what == "roll" then
		return not p.climb and not swimming and Action.act(p.fighter, what, now, p.level)
	elseif what == "guard" then
		return not p.climb and not swimming and Action.setGuard(p.fighter, value == true, now, p.level)
	elseif what == "crouch" then
		p.crouched = value == true
		return true
	elseif what == "fast" then
		p.fast = value == true
		return true
	elseif what == "settings" then
		p.choices = Settings.clean(value)
		p.level = Settings.numbers(p.choices)
		return true
	elseif what == "friend" then
		return type(value) == "string" and Companion.order(sim.friends[who].mind, value, now)
	elseif what == "climb" then
		if p.climb then
			p.climbing = if value == 1 then 1 elseif value == -1 then -1 else 0
			return true
		elseif value == true and not p.fighter.doing and Ground.atWall(place.x, place.z) and p.fighter.strength > 10 then
			p.climb, p.climbing, p.fighter.guard = 0.1, 0, false
			return true
		end
	elseif what == "let go" and p.climb then
		p.climb = nil
		return true
	end
	return false
end

-- How much of their usual speed a player has now.
function Sim.slow(sim: Sim, who: any): number
	local p = sim.players[who]
	if p.fighter.doing == "stagger" then
		return 0.15
	end
	local slow = if p.danger then Hazard.KINDS[p.danger].slow else 1
	return slow * (if p.fighter.guard then 0.45 else 1) * (if p.crouched then 0.5 else 1)
end

local function stepClimb(p: Player, who: any, now: number, dt: number, events: { Event })
	local f, high = p.fighter, p.climb :: number
	local resting = false
	for _, rest in Ground.WALL.rests do
		resting = resting or (p.climbing == 0 and math.abs(high - rest) < 0.25)
	end
	local left, holds = Travel.climb(f.strength, p.climbing ~= 0, resting, dt)
	f.strength, f.spentAt, f.seenAt = left, now, now
	high += p.climbing * Travel.CLIMB.speed * dt
	p.climb = high
	if high >= Ground.WALL.high then
		p.climb = nil
		table.insert(events, { kind = "top", who = who })
	elseif not holds or high <= 0 then
		p.climb = nil -- a slip slides you down; the fall itself does no harm
		table.insert(events, { kind = if holds then "down" else "slip", who = who, n = math.max(0, high) })
	end
end

local function stepPlayer(p: Player, who: any, place: Place, now: number, dt: number, events: { Event })
	local f = p.fighter
	if p.climb then
		stepClimb(p, who, now, dt, events)
		return
	end
	Action.settle(f, now, p.level)
	if Travel.swims(Ground.depth(place.x, place.z)) then
		local left, _, carried = Travel.swim(f.strength, place.speed > 0.3, p.fast, dt)
		if place.speed > 0.3 then
			f.spentAt = now
		end
		f.strength, f.guard = left, false
		if carried then
			f.strength = 25
			table.insert(events, { kind = "carried", who = who })
		end
	end
	local kind, rock = Ground.danger(place.x, place.z)
	if kind ~= p.danger then
		p.danger, p.inside = kind, 0
		if kind then
			table.insert(events, { kind = "danger", who = who, text = kind })
		end
	end
	local harm = 0
	if kind == "rocks" then
		local round = string.format("%d:%d", rock, math.floor((now - (rock - 1) * 1.1) / (1.1 * Ground.ROCK_PLACES)))
		if Hazard.rock(rock, Ground.ROCK_PLACES, now) == "fall" and p.fell ~= round then
			p.fell = round
			harm = Hazard.KINDS.rocks.harm
		end
	elseif kind then
		harm = Hazard.between(kind, p.inside, p.inside + dt)
		p.inside += dt
	end
	if harm > 0 then
		f.health = math.max(0, f.health - harm * p.level.hurt)
		table.insert(events, { kind = "hurt", who = who, text = kind })
	end
end

-- Who an animal has noticed, and how far the nearest of those is.
local function looks(sim: Sim, c: Creature, places: { [any]: Place }, dt: number): (any?, number)
	local best, bestMetres = nil, math.huge
	for who, place in places do
		local p = sim.players[who]
		if p and not p.climb then
			local dx, dz = place.x - c.x, place.z - c.z
			local metres = math.sqrt(dx * dx + dz * dz)
			local notice = Stealth.step(c.notice[who] or 0, {
				metres = metres,
				degrees = Action.angle(math.sin(c.yaw), math.cos(c.yaw), dx, dz),
				sight = Wild.KINDS[c.beast.kind].sight,
				blocked = false,
				crouched = p.crouched,
				inCover = Ground.inCover(place.x, place.z),
				speed = place.speed,
			}, dt, p.level.notice)
			c.notice[who] = notice
			if (notice >= Stealth.CERTAIN or (c.after == who and notice > 0)) and metres < bestMetres then
				best, bestMetres = who, metres
			end
		end
	end
	return best, bestMetres
end

local function stepBeast(sim: Sim, i: number, c: Creature, places: { [any]: Place }, now: number, dt: number, events: { Event })
	local beast, kind = c.beast, Wild.KINDS[c.beast.kind]
	if beast.kind == "target" then
		return
	elseif beast.mood == "gone" then
		if now - beast.since > BACK then
			c.beast, c.x, c.z, c.after = Wild.new(beast.kind, now), c.home[1], c.home[2], nil
			table.clear(c.notice)
		end
		return
	end
	local best, metres = looks(sim, c, places, dt)
	c.after = best
	local p, place = best and sim.players[best], best and places[best]
	local speed = if p then p.level.beastSpeed else 1
	local fromHome = math.sqrt((c.x - c.home[1]) ^ 2 + (c.z - c.home[2]) ^ 2)
	local mood = beast.mood
	local bite = Wild.step(beast, { metres = metres, fromHome = fromHome, noticed = best ~= nil }, now, speed)
	if beast.mood ~= mood then
		table.insert(events, { kind = "mood", beast = i, text = beast.mood, who = best })
	end
	if bite and p and place then
		local degrees = Action.angle(place.faceX, place.faceZ, c.x - place.x, c.z - place.z)
		local how = Action.take(p.fighter, kind.harm, degrees, now, p.level)
		table.insert(events, { kind = how, who = best, beast = i })
		if how == "turned" and Wild.shaken(beast, 2, now) then
			table.insert(events, { kind = "driven off", who = best, beast = i })
		end
	end
	local pace, way = Wild.pace(beast, now, speed)
	local tx, tz = 0, 0
	if way == "home" then
		tx, tz = c.home[1] - c.x, c.home[2] - c.z
	elseif place and way then
		tx, tz = place.x - c.x, place.z - c.z
		if way == "away" then
			tx, tz = -tx, -tz
		end
	elseif way == "away" then
		tx, tz = c.x - Ground.SPAWN[1], c.z - Ground.SPAWN[2]
	end
	local long = math.sqrt(tx * tx + tz * tz)
	if long > 0.05 then
		c.yaw = math.atan2(tx, tz)
		local go = pace * dt
		if way == "you" then
			go = math.min(go, math.max(0, long - 0.8))
		elseif way == "home" then
			go = math.min(go, long)
		end
		local edge = Ground.HALF - 1
		c.x = math.clamp(c.x + tx / long * go, -edge, edge)
		c.z = math.clamp(c.z + tz / long * go, -edge, edge)
	end
end

-- The staff's blows.
local function stepBlows(sim: Sim, who: any, p: Player, place: Place, now: number, events: { Event })
	for i, c in sim.beasts do
		if c.beast.mood ~= "gone" and c.beast.mood ~= "flee" then
			local dx, dz = c.x - place.x, c.z - place.z
			local force = Action.meets(p.fighter, i, math.sqrt(dx * dx + dz * dz), Action.angle(place.faceX, place.faceZ, dx, dz), now)
			if force then
				table.insert(events, { kind = "struck", who = who, beast = i, n = force })
				if Wild.shaken(c.beast, force, now) then
					table.insert(events, { kind = "driven off", who = who, beast = i })
				end
			end
		end
	end
end

local function stepFriend(sim: Sim, friend: Friend, place: Place, now: number, dt: number)
	local danger: number? = nil
	for _, c in sim.beasts do
		if c.beast.mood == "warn" or c.beast.mood == "charge" then
			danger = math.min(danger or math.huge, math.sqrt((c.x - friend.x) ^ 2 + (c.z - friend.z) ^ 2))
		end
	end
	local dx, dz = place.x - friend.x, place.z - friend.z
	local ahead = Action.angle(place.faceX, place.faceZ, -dx, -dz) < 70
	local mood = Companion.step(friend.mind, math.sqrt(dx * dx + dz * dz), danger, ahead, now)
	local wantX, wantZ = Companion.place(place.x, place.z, place.faceX, place.faceZ, friend.x, friend.z)
	if mood == "rejoin" then
		friend.x, friend.z = wantX, wantZ
		return
	elseif mood == "shelter" then -- toward the spring, away from trouble
		wantX, wantZ = Ground.SPAWN[1] + 1.5, Ground.SPAWN[2] + 1.4
	elseif not FRIEND[mood] then
		friend.yaw = math.atan2(dx, dz)
		return
	end
	local tx, tz = wantX - friend.x, wantZ - friend.z
	local long = math.sqrt(tx * tx + tz * tz)
	if long > 0.1 then
		local go = math.min(long, FRIEND[mood] * dt)
		friend.x += tx / long * go
		friend.z += tz / long * go
		friend.yaw = math.atan2(tx, tz)
	end
end

-- Moves everything on by dt and says what happened.
function Sim.step(sim: Sim, places: { [any]: Place }, now: number, dt: number): { Event }
	local events: { Event } = {}
	for who, p in sim.players do
		local place = places[who]
		if place then
			stepPlayer(p, who, place, now, dt, events)
			stepBlows(sim, who, p, place, now, events)
		end
	end
	for i, creature in sim.beasts do
		stepBeast(sim, i, creature, places, now, dt, events)
	end
	for who, p in sim.players do
		local place = places[who]
		if place then
			stepFriend(sim, sim.friends[who], place, now, dt)
		end
		if Action.spent(p.fighter) then -- wakes by the spring, whole again
			p.fighter, p.climb, p.danger, p.inside = Action.new(now), nil, nil, 0
			for _, creature in sim.beasts do
				creature.notice[who] = nil
				if creature.after == who then
					creature.after = nil
				end
			end
			table.insert(events, { kind = "spent", who = who })
		end
	end
	return events
end

return Sim
