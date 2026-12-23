-- Plain Luau tests for the practice ground: whole encounters, as the server
-- would run them (no Roblox needed).
-- Run from the repo root: luau roblox/tests/practice.test.luau
local Ground = require("../src/shared/Action/PracticeGround")
local Sim = require("../src/shared/Action/PracticeSim")
local Scene = require("../src/shared/Action/PracticeScene")
local Beasts = require("../src/shared/Action/Beasts")
local Hazard = require("../src/shared/Action/HazardRules")
local Shapes = require("../src/shared/Shapes")
local Palette = require("../src/shared/Palette")
local Eden = require("../src/shared/Eden")
local Field = require("../src/shared/Field")
local NewLand = require("../src/shared/NewLand")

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

local DT = 1 / 30
local function at(x: number, z: number, faceX: number?, faceZ: number?, speed: number?): any
	return { x = x, z = z, faceX = faceX or 0, faceZ = faceZ or -1, speed = speed or 0 }
end
-- Runs for some seconds; "act" may move the player and ask for things.
local function run(sim: any, place: any, from: number, seconds: number, act: ((number) -> ())?): { [string]: number }
	local count: { [string]: number } = {}
	for i = 1, math.floor(seconds / DT) do
		local now = from + i * DT
		if act then
			act(now)
		end
		for _, event in Sim.step(sim, { me = place }, now, DT) do
			local name = event.kind .. (if event.kind == "mood" then ":" .. event.text else "")
			count[name] = (count[name] or 0) + 1
		end
	end
	return count
end
local function begin(level: string?): any
	local sim = Sim.new(0)
	Sim.join(sim, "me", { level = level or "steady" }, 0)
	return sim
end
local function find(sim: any, kind: string): any
	for _, creature in sim.beasts do
		if creature.beast.kind == kind then
			return creature
		end
	end
	error(kind)
end

test("it is switched off, and far from every story", function()
	assert(Ground.ON == false, "stays off until J has published Genesis 1-3")
	for _, origin in { { 0, 0 }, Eden.ORIGIN, Field.ORIGIN, NewLand.ORIGIN } do
		assert(math.sqrt((origin[1] - Ground.ORIGIN[1]) ^ 2 + (origin[2] - Ground.ORIGIN[2]) ^ 2) > 900)
	end
end)

test("the ground is laid out sensibly", function()
	assert(not Ground.danger(Ground.SPAWN[1], Ground.SPAWN[2]) and not Ground.inCover(Ground.SPAWN[1], Ground.SPAWN[2]))
	assert(Ground.depth(Ground.POOL.at[1], Ground.POOL.at[2]) > 2 and Ground.depth(0, 0) == 0)
	for _, it in Ground.BEASTS do
		local x, z = it.at[1], it.at[2]
		assert(math.max(math.abs(x), math.abs(z)) < Ground.HALF - 5 and Ground.depth(x, z) == 0 and not Ground.danger(x, z), it.kind)
		assert(math.sqrt((x - Ground.SPAWN[1]) ^ 2 + (z - Ground.SPAWN[2]) ^ 2) > 22, it.kind .. " is too near the spring")
	end
	for _, zone in Ground.ZONES do
		assert(Hazard.KINDS[zone.kind])
	end
	assert(Ground.atWall(15, -25.4) and not Ground.atWall(15, -22) and not Ground.atWall(0, -25.4))
end)

test("waking by the spring is safe for as long as you like", function()
	local count = run(begin("bold"), at(Ground.SPAWN[1], Ground.SPAWN[2]), 0, 60)
	assert(next(count) == nil, "something happened: " .. tostring(next(count)))
end)

test("only sensible requests are granted", function()
	local sim = begin()
	local place = at(0, 20)
	assert(not Sim.ask(sim, "stranger", "strike", nil, place, 1) and not Sim.ask(sim, "me", "win", nil, place, 1))
	assert(not Sim.ask(sim, "me", {}, nil, place, 1) and not Sim.ask(sim, "me", "friend", "fight", place, 1))
	assert(not Sim.ask(sim, "me", "climb", true, place, 1), "no rock here")
	assert(not Sim.ask(sim, "me", "strike", nil, at(Ground.POOL.at[1], Ground.POOL.at[2]), 1), "not while swimming")
	assert(Sim.ask(sim, "me", "strike", nil, place, 1) and not Sim.ask(sim, "me", "strike", nil, place, 1.1))
	assert(Sim.ask(sim, "me", "settings", { level = "story" }, place, 2) and sim.players.me.level.hurt == 0)
end)

test("the staff meets a straw post in front, once for each blow", function()
	local sim = begin()
	local post = Ground.POSTS[2]
	local place = at(post[1], post[2] + 1.5)
	Sim.ask(sim, "me", "strike", nil, place, 0)
	assert(run(sim, place, 0, 1).struck == 1)
	place.faceZ = 1
	Sim.ask(sim, "me", "strike", nil, place, 2)
	assert(run(sim, place, 2, 1).struck == nil, "facing away")
end)

test("every animal can be met, beaten back and driven off", function()
	for _, it in Ground.BEASTS do
		for _, level in { "gentle", "steady", "bold" } do
			local sim = begin(level)
			local c = find(sim, it.kind)
			local place = at(it.at[1], it.at[2] + 6)
			local count = run(sim, place, 0, 60, function(now)
				if c.beast.mood == "gone" or c.beast.mood == "flee" then
					return
				end
				local dx, dz = c.x - place.x, c.z - place.z
				local metres = math.sqrt(dx * dx + dz * dz)
				place.faceX, place.faceZ, place.speed = dx, dz, 0
				local me = sim.players.me
				if c.beast.mood == "charge" then
					if not me.fighter.guard then
						Sim.ask(sim, "me", "guard", true, place, now)
					end
				elseif c.beast.mood == "rest" then
					Sim.ask(sim, "me", "guard", false, place, now)
					if metres > 1.5 then
						place.x += dx / metres * 5 * DT
						place.z += dz / metres * 5 * DT
					else
						Sim.ask(sim, "me", "strike", nil, place, now)
					end
				end
			end)
			assert((count["driven off"] or 0) >= 1, it.kind .. " on " .. level)
			assert(not count.spent, it.kind .. " on " .. level .. " was too much")
		end
	end
end)

test("careless players are spent and wake whole; the story level is safe", function()
	local sim = begin("bold")
	local lion = find(sim, "lion")
	local place = at(lion.home[1], lion.home[2] + 4)
	local count = run(sim, place, 0, 40)
	assert((count.spent or 0) >= 1 and sim.players.me.fighter.health > 0)
	sim = begin("story")
	count = run(sim, place, 0, 40)
	assert(not count.spent and sim.players.me.fighter.health == 100)
end)

test("a crouched player in tall grass is not noticed; a running one is", function()
	for _, patch in Ground.COVER do
		local sim = begin("bold")
		local place = at(patch[1], patch[2])
		Sim.ask(sim, "me", "crouch", true, place, 0)
		assert(next(run(sim, place, 0, 12)) == nil)
	end
	local sim = begin()
	local wolf = find(sim, "wolf")
	local count = run(sim, at(wolf.home[1] + 6, wolf.home[2], -1, 0, 6), 0, 4)
	assert(count["mood:alert"] == 1, "heard")
end)

test("an animal lets you go and walks home", function()
	local sim = begin()
	local wolf = find(sim, "wolf")
	local place = at(wolf.home[1], wolf.home[2] + 6, 0, -1, 5)
	run(sim, place, 0, 2.6)
	assert(wolf.beast.mood ~= "calm")
	place.x, place.z, place.speed = Ground.SPAWN[1], Ground.SPAWN[2], 0
	run(sim, place, 2.6, 40)
	assert(wolf.beast.mood == "calm", wolf.beast.mood)
	assert(math.abs(wolf.x - wolf.home[1]) + math.abs(wolf.z - wolf.home[2]) < 3)
end)

test("the rock can be climbed, with rests, and a slip does no harm", function()
	local place = at(15, -25.4)
	local sim = begin()
	assert(Sim.ask(sim, "me", "climb", true, place, 0) and not Sim.ask(sim, "me", "strike", nil, place, 0))
	Sim.ask(sim, "me", "climb", 1, place, 0)
	local count = run(sim, place, 0, 8)
	assert(count.top == 1 and not sim.players.me.climb)
	sim = begin()
	Sim.ask(sim, "me", "climb", true, place, 0)
	Sim.ask(sim, "me", "climb", 1, place, 0)
	run(sim, place, 0, 0.6) -- partway, not on a ledge
	Sim.ask(sim, "me", "climb", 0, place, 1)
	count = run(sim, place, 1, 60)
	assert(count.slip == 1 and sim.players.me.fighter.health == 100)
	sim = begin()
	Sim.ask(sim, "me", "climb", true, place, 0)
	sim.players.me.climb, sim.players.me.fighter.strength = Ground.WALL.rests[1], 30
	run(sim, place, 0, 5)
	assert(sim.players.me.climb and sim.players.me.fighter.strength == 100, "a ledge gives rest")
end)

test("a tired swimmer is carried ashore, never drowned", function()
	local sim = begin()
	local place = at(Ground.POOL.at[1], Ground.POOL.at[2], 0, -1, 4)
	Sim.ask(sim, "me", "fast", true, place, 0)
	local count = run(sim, place, 0, 12)
	assert(count.carried and not count.spent and sim.players.me.fighter.health == 100)
end)

test("dangers are told, slow you, and can be passed", function()
	local sim = begin()
	local count = run(sim, at(-9, 4), 0, 2.9)
	assert(count.danger == 1 and count.hurt == 3 and Sim.slow(sim, "me") == 0.5, "thorns " .. tostring(count.hurt))
	sim = begin()
	count = run(sim, at(-8, -3), 0, 10)
	assert(count.danger == 1 and not count.hurt and Sim.slow(sim, "me") < 0.5, "mud")
	count = run(begin("bold"), at(4, -13), 0, 20)
	assert((count.hurt or 0) >= 3, "standing under falling rocks is not safe")
	-- Along the row, going on only when the next place is still.
	local place = at(1, -13, 1, 0)
	count = run(begin("bold"), place, 0, 60, function(now)
		local function still(x: number): boolean
			local kind, rock = Ground.danger(x, place.z)
			return kind ~= "rocks" or Hazard.rock(rock, Ground.ROCK_PLACES, now) == "still"
		end
		if place.x < 20 and (still(place.x + 1) or not still(place.x)) then
			place.x += 6.5 * DT
		end
	end)
	assert(place.x >= 20 and not count.hurt, "rocks hurt " .. tostring(count.hurt))
end)

test("the companion keeps near, waits, and stays out of fights", function()
	local sim = begin()
	local friend = sim.friends.me
	local place = at(0, 24, 0, -1, 3)
	run(sim, place, 0, 12, function()
		place.z = math.max(0, place.z - 3 * DT)
	end)
	assert(math.sqrt((friend.x - place.x) ^ 2 + (friend.z - place.z) ^ 2) < 6, "kept up")
	Sim.ask(sim, "me", "friend", "wait", place, 12)
	run(sim, place, 12, 1)
	local x, z = friend.x, friend.z
	place.z = 20
	run(sim, place, 13, 5)
	assert(friend.x == x and friend.z == z)
	sim = begin()
	friend = sim.friends.me
	local wolf = find(sim, "wolf")
	friend.x, friend.z = wolf.home[1] + 7, wolf.home[2]
	local sheltered = false
	run(sim, at(wolf.home[1] + 6, wolf.home[2], -1, 0, 5), 0, 12, function()
		sheltered = sheltered or friend.mind.mood == "shelter"
	end)
	assert(sheltered)
end)

test("leaving is clean, and an animal that ran off comes back", function()
	local sim = begin()
	local wolf = find(sim, "wolf")
	wolf.beast.mood, wolf.beast.since = "gone", 0
	run(sim, at(0, 26), 0, 22)
	assert(find(sim, "wolf").beast.mood == "calm")
	Sim.leave(sim, "me")
	assert(next(sim.players) == nil and next(sim.friends) == nil)
	Sim.step(sim, {}, 23, DT)
end)

test("each animal can be drawn, light enough and on the ground", function()
	for _, kind in Beasts.KINDS do
		local kit = Shapes()
		kit.start("X", 0, 0)
		Beasts.draw(kit, kind)
		assert(#kit.specs >= 5 and #kit.specs < 40, kind)
		for _, s in kit.specs do
			Palette.rgb(s.color)
			assert(s.move and s.pivot, kind)
			assert(s.position[2] > -0.05 and s.position[2] < 2, kind)
		end
	end
end)

test("the scene is light enough, inside its edge, and leaves the ways clear", function()
	local specs = Scene.build(Ground.ORIGIN[1], Ground.ORIGIN[2])
	assert(#specs > 300 and #specs < 2600, "parts: " .. #specs)
	local outlined, count, prompt = {}, 0, false
	for _, s in specs do
		Palette.rgb(s.color)
		local x, z = s.position[1] - Ground.ORIGIN[1], s.position[3] - Ground.ORIGIN[2]
		assert(math.max(math.abs(x), math.abs(z)) < Ground.HALF + 8, s.name)
		prompt = prompt or s.name == "SpringPrompt"
		if not outlined[s.group] and s.group ~= "Grass" and not s.hidden then
			outlined[s.group] = true
			count += 1
		end
		if s.collide then -- nothing solid where a player wakes or an animal lives
			local function clear(at: { number }, room: number)
				local dx = math.max(0, math.abs(x - at[1]) - s.size[1] / 2)
				local dz = math.max(0, math.abs(z - at[2]) - s.size[3] / 2)
				assert(math.max(dx, dz) >= room, s.name)
			end
			clear(Ground.SPAWN, 1)
			for _, it in Ground.BEASTS do
				clear(it.at, 2)
			end
		end
	end
	assert(prompt and count <= 8, "outlines " .. count)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
