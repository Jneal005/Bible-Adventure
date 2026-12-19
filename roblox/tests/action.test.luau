-- Plain Luau tests for the Phase 7 action rules (no Roblox needed).
-- Run from the repo root: luau roblox/tests/action.test.luau
local Action = require("../src/shared/Action/ActionRules")
local Settings = require("../src/shared/Action/ActionSettings")
local Wild = require("../src/shared/Action/WildRules")
local Stealth = require("../src/shared/Action/StealthRules")
local Travel = require("../src/shared/Action/TravelRules")
local Hazard = require("../src/shared/Action/HazardRules")
local Companion = require("../src/shared/Action/CompanionRules")
local StoryRules = require("../src/shared/StoryRules")

local passed, failed = 0, 0
local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

local steady = Settings.LEVELS.steady

test("settings sent by a player are cleaned", function()
	local odd = Settings.clean({ level = "god", toggleGuard = "yes", signs = false, extra = 1 })
	assert(odd.level == "gentle" and odd.toggleGuard == false and odd.signs == false and (odd :: any).extra == nil)
	assert(Settings.clean(nil).level == "gentle" and Settings.clean({ level = "bold" }).level == "bold")
	for _, name in Settings.ORDER do
		assert(Settings.LEVELS[name])
	end
	local wide = Settings.clean({ level = "steady", wideTiming = true })
	assert(Settings.numbers(wide).window == 1.5 and Settings.LEVELS.steady.window == 1, "the shared level is not changed")
end)

test("a move takes its time, costs strength and cannot be rushed", function()
	local f = Action.new(0)
	assert(Action.act(f, "strike", 0, steady) and f.strength == 86)
	assert(not Action.act(f, "strike", 0.3, steady) and not Action.act(f, "roll", 0.3, steady))
	assert(not Action.act(f, "fly", 5, steady))
	assert(Action.act(f, "strike", 0.6, steady))
end)

test("strength runs out, then comes back with rest", function()
	local f, t, blows = Action.new(0), 0, 0
	while Action.act(f, "sweep", t, steady) do
		blows += 1
		t += 1.11
		assert(blows < 20)
	end
	assert(blows >= 3 and blows <= 6, tostring(blows))
	Action.settle(f, t + 6, steady)
	assert(f.strength == 100)
end)

test("a blow meets each thing once, only in front and in reach", function()
	local f = Action.new(0)
	Action.act(f, "strike", 0, steady)
	assert(not Action.meets(f, "a", 1, 0, 0.05), "still winding up")
	assert(not Action.meets(f, "a", 3, 0, 0.2) and not Action.meets(f, "a", 1, 90, 0.2))
	assert(Action.meets(f, "a", 1, 20, 0.2) == 1 and not Action.meets(f, "a", 1, 20, 0.22))
	assert(Action.meets(f, "b", 1, 20, 0.25) == 1)
	assert(math.abs(Action.angle(0, -1, 1, 0) - 90) < 0.01 and Action.angle(0, -1, 0, -3) < 0.01)
end)

test("rolling, turning and guarding", function()
	local f = Action.new(0)
	Action.act(f, "roll", 0, steady)
	assert(Action.take(f, 20, 0, 0.2, steady) == "rolled" and f.health == 100)
	assert(Action.take(f, 20, 0, 0.55, steady) == "hurt" and f.health == 80, "the end of a roll is open")
	f = Action.new(0)
	Action.setGuard(f, true, 1, steady)
	assert(Action.take(f, 20, 10, 1.1, steady) == "turned" and f.health == 100 and f.strength == 100)
	assert(Action.take(f, 20, 10, 2, steady) == "guarded" and f.health > 95 and f.strength < 100)
	assert(Action.take(f, 20, 170, 2.2, steady) == "hurt", "from behind")
	assert(not f.guard and not Action.setGuard(f, true, 2.3, steady), "staggered")
	f = Action.new(0)
	Action.setGuard(f, true, 0, steady)
	local t, beaten = 1, false
	for _ = 1, 12 do
		Action.take(f, 20, 0, t, steady)
		beaten = beaten or f.doing == "stagger"
		t += 0.3
	end
	assert(beaten, "a guard cannot be held for ever")
end)

test("the story level never hurts, and nothing falls below nought", function()
	local f = Action.new(0)
	for t = 1, 40 do
		Action.take(f, 90, 180, t, Settings.LEVELS.story)
	end
	assert(f.health == 100 and not Action.spent(f))
	Action.take(f, 500, 180, 50, steady)
	assert(f.health == 0 and Action.spent(f) and not Action.act(f, "strike", 60, steady))
end)

-- Plays one meeting with an animal. "plan" decides what the player does.
local function meeting(kind: string, level: any, plan: (any, any, number, number) -> number): (any, any, number)
	local beast, f, metres, t, dt = Wild.new(kind, 0), Action.new(0), Wild.KINDS[kind].warnAt * 0.9, 0, 1 / 30
	while t < 180 and beast.mood ~= "gone" and not Action.spent(f) do
		t += dt
		Action.settle(f, t, level)
		local bite = Wild.step(beast, { metres = metres, fromHome = 5, noticed = true }, t, level.beastSpeed)
		if bite then
			local how = Action.take(f, Wild.KINDS[kind].harm, 0, t, level)
			if how == "turned" then
				Wild.shaken(beast, 2, t)
			end
		end
		metres += plan(beast, f, t, metres) * dt
		local speed, way = Wild.pace(beast, t, level.beastSpeed)
		if way == "you" then
			metres = math.max(0.8, metres - speed * dt)
		elseif way == "away" then
			metres += speed * dt
		end
		local force = Action.meets(f, beast, metres, 0, t)
		if force then
			Wild.shaken(beast, force, t)
		end
	end
	return beast, f, t
end

test("each animal can be driven off with guard and staff", function()
	for kind in Wild.KINDS do
		if kind ~= "target" then
			for _, name in Settings.ORDER do
				local level = Settings.LEVELS[name]
				local beast, f, t = meeting(kind, level, function(beast, f, t, metres)
					if beast.mood == "charge" then
						if not f.guard then
							Action.setGuard(f, true, t, level)
						end
						return 0
					elseif beast.mood == "rest" then
						Action.setGuard(f, false, t, level)
						if metres > 1.5 then
							return -4
						end
						Action.act(f, "strike", t, level)
					end
					return 0
				end)
				assert(beast.mood == "gone", kind .. " on " .. name .. " ended " .. beast.mood)
				assert(f.health > 0 and t < 120, kind .. " on " .. name)
			end
		end
	end
end)

test("standing still is not safe, except in the story level", function()
	for kind in Wild.KINDS do
		if kind ~= "target" then
			local _, f = meeting(kind, steady, function()
				return 0
			end)
			assert(Action.spent(f), kind)
			local _, safe = meeting(kind, Settings.LEVELS.story, function()
				return 0
			end)
			assert(safe.health == 100, kind)
		end
	end
end)

test("every animal warns first, and backing away is always enough", function()
	for kind, about in Wild.KINDS do
		if kind ~= "target" then
			for _, name in Settings.ORDER do
				local level = Settings.LEVELS[name]
				local beast, t, warned = Wild.new(kind, 0), 0, false
				while t < 20 do
					t += 0.05
					local metres = if beast.mood == "warn" then about.warnAt * 1.3 else about.warnAt * 0.9
					assert(not Wild.step(beast, { metres = metres, fromHome = 3, noticed = true }, t, level.beastSpeed))
					warned = warned or beast.mood == "warn"
					assert(beast.mood ~= "charge", kind .. " charged someone backing away")
				end
				assert(warned, kind)
				assert(about.warn / level.beastSpeed > 1, kind .. " gives too little warning")
			end
		end
	end
end)

test("an animal goes home when you leave, and a straw post stays put", function()
	local beast = Wild.new("lion", 0)
	beast.mood, beast.nerve = "charge", 2
	Wild.step(beast, { metres = 6, fromHome = 30, noticed = true }, 1, 1)
	assert(beast.mood == "home" and select(2, Wild.pace(beast, 1, 1)) == "home")
	Wild.step(beast, { metres = 40, fromHome = 1, noticed = false }, 9, 1)
	assert(beast.mood == "calm" and beast.nerve == Wild.KINDS.lion.nerve)
	local post = Wild.new("target", 0)
	assert(not Wild.shaken(post, 99, 1) and post.mood == "calm")
end)

local function seen(over: { [string]: any }): any
	local it = { metres = 6, degrees = 0, sight = 14, blocked = false, crouched = false, inCover = false, speed = 0 }
	for key, value in over do
		(it :: any)[key] = value
	end
	return it
end
test("hiding works as it looks", function()
	assert(Stealth.rate(seen({ crouched = true, inCover = true })) == 0)
	assert(Stealth.rate(seen({ blocked = true })) == 0 and Stealth.rate(seen({ degrees = 120 })) == 0)
	assert(Stealth.rate(seen({})) > Stealth.rate(seen({ crouched = true })))
	assert(Stealth.rate(seen({ metres = 2 })) > Stealth.rate(seen({ metres = 12 })))
	assert(Stealth.rate(seen({ degrees = 180, speed = 6 })) > 0, "running is heard from behind")
	assert(Stealth.rate(seen({ degrees = 180, speed = 1.5, crouched = true })) == 0)
	assert(Stealth.rate(seen({ metres = 0.5, crouched = true, inCover = true })) > 0)
	local notice = 0
	for _ = 1, 100 do
		notice = Stealth.step(notice, seen({}), 0.1, 1)
	end
	assert(notice == 1 and Stealth.mood(notice) == "seen")
	for _ = 1, 100 do
		notice = Stealth.step(notice, seen({ blocked = true }), 0.1, 1)
	end
	assert(notice == 0 and Stealth.mood(notice) == "hidden")
end)

test("ledges, climbing and swimming", function()
	assert(Travel.ledge(0.3, 3) == nil and Travel.ledge(1, 3) == "vault" and Travel.ledge(2.2, 3) == "grab")
	assert(Travel.ledge(4, 3) == nil and Travel.ledge(2, 0.2) == nil)
	local left, on, t = 100, true, 0
	while on do
		left, on = Travel.climb(left, true, false, 0.1)
		t += 0.1
	end
	assert(t * Travel.CLIMB.speed > 12, "a full strength reaches twelve metres")
	left, on = Travel.climb(0, false, true, 1)
	assert(on and left > 20)
	assert(Travel.swims(2) and not Travel.swims(0.6))
	local strength, speed, carried = Travel.swim(50, true, true, 0.1)
	assert(speed == Travel.SWIM.fast and strength < 50 and not carried)
	strength, speed, carried = Travel.swim(0.1, true, true, 1)
	assert(strength == 0 and carried)
	assert(select(3, Travel.swim(60, false, false, 99)) == false, "resting in water is safe")
end)

test("dangers warn first, and harm the same however time is cut up", function()
	for kind, it in Hazard.KINDS do
		assert(it.sign ~= "" and it.safe ~= "" and it.slow > 0)
		local whole, parts = Hazard.between(kind, 0, 12), 0
		for i = 0, 119 do
			parts += Hazard.between(kind, i / 10, (i + 1) / 10)
		end
		assert(math.abs(whole - parts) < 1e-6, kind .. " " .. whole .. " " .. parts)
		if it.harm >= 10 then
			assert(it.warn > 1 and Hazard.between(kind, 0, it.warn) == 0, kind)
		end
	end
	for t = 0, 30, 0.05 do -- some way through the rocks is always open
		local open = false
		for place = 1, 4 do
			open = open or Hazard.rock(place, 4, t) == "still"
		end
		assert(open, tostring(t))
	end
end)

test("the companion follows, waits, shelters and is never lost", function()
	local mind = Companion.new(0)
	assert(Companion.step(mind, 1, nil, true, 1) == "stand" and Companion.step(mind, 6, nil, true, 2) == "walk")
	assert(Companion.step(mind, 3, nil, true, 3) == "walk", "keeps walking until near")
	assert(Companion.step(mind, 2, nil, true, 4) == "stand" and Companion.step(mind, 12, nil, true, 5) == "hurry")
	assert(Companion.step(mind, 40, nil, true, 6) == "hurry" and Companion.step(mind, 40, nil, false, 7) == "rejoin")
	assert(Companion.step(mind, 3, 5, true, 8) == "shelter" and Companion.step(mind, 3, nil, true, 9) == "stand")
	assert(Companion.order(mind, "wait", 10) and Companion.step(mind, 40, nil, false, 11) == "wait")
	assert(not Companion.order(mind, "fight", 12) and mind.order == "wait")
	local x, z = Companion.place(0, 0, 0, -1, 5, 0)
	assert(z > 1 and x > 1, "behind, on the nearer side")
	x = Companion.place(0, 0, 0, -1, -5, 0)
	assert(x < -1)
end)

test("no step of Genesis 1-3 uses any of this", function()
	local words = { "strike", "sweep", "roll", "guard", "health", "beast", "fight", "enemy" }
	for _, episode in StoryRules.playable() do
		for _, step in StoryRules.start(episode, nil).steps do
			for key, value in step do
				if key == "cue" or key == "kind" or key == "tool" then
					assert(not table.find(words, value), episode.id .. " " .. tostring(value))
				end
			end
		end
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
