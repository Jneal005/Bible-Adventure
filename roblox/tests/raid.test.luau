--!strict
-- The night raid of GEN 14:15: it can be won by stealth, it can be won by
-- fighting, and nobody who fails is sent away.

local Dan = require("../src/shared/Dan")
local Raid = require("../src/shared/Action/RaidSim")

local passed, failed = 0, 0
local function test(name: string, run: () -> ())
	local ok, problem = pcall(run)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(problem))
	end
end
local PLAN = Dan.RAID
local DT = 1 / 20

-- Walks a route and counts how often the player is seen. "waits" looks before
-- leaving each patch of grass, as a careful player would.
local function route(sim: any, way: { { number } }, pace: number, waits: boolean, limit: number): (number, number, any)
	local now, caught, at, to = 0, 0, { way[1][1], way[1][2] }, 2
	local log = {}
	while to <= #way and now < limit do
		now += DT
		local dx, dz = way[to][1] - at[1], way[to][2] - at[2]
		local long = math.sqrt(dx * dx + dz * dz)
		local speed = pace
		if waits and Raid.inCover(PLAN, at[1], at[2]) then
			for _, man in sim.men do
				local mood = man.beast.mood
				local away = math.sqrt((man.x - at[1]) ^ 2 + (man.z - at[2]) ^ 2)
				local toward = math.sin(man.yaw) * (at[1] - man.x) + math.cos(man.yaw) * (at[2] - man.z)
				if mood == "calm" and away < 10 and (toward > 0 or away < 4) then
					speed = 0
				end
			end
		end
		if long < 0.3 then
			to += 1
		elseif speed > 0 then
			at[1] += dx / long * speed * DT
			at[2] += dz / long * speed * DT
		end
		for _, event in Raid.step(sim, { x = at[1], z = at[2], faceX = 0, faceZ = -1, speed = speed }, now, DT) do
			log[event.kind] = (log[event.kind] or 0) + 1
			if event.kind == "caught" then
				caught += 1
				at = table.clone(Raid.back(sim, at[1], at[2]))
			end
		end
	end
	if now >= limit then
		print(string.format("   stopped on the way to %d, at %.0f %.0f", to, at[1], at[2]))
	end
	return now, caught, log
end
local CREEP = { { -20, 56 }, { -20, 50 }, { -28, 43 }, { -34, 35 }, { -29, 26 }, { -37, 18 }, { -31, 9 }, { -37, 1 }, { -35, -6 } }
local FREE = { { -36, -5 }, { -39, -16 }, { -36, -25 }, { -31, -34 }, { -24, -39 }, { -15, -45 }, { -5, -46 }, { 5, -48 } }

test("hiding places are in the grass or far off, and posts are not inside anything", function()
	for i, at in PLAN.safe do
		for _, post in PLAN.creep do
			for _, leg in post.path or { post.at } do
				local d = math.sqrt((leg[1] - at[1]) ^ 2 + (leg[2] - at[2]) ^ 2)
				assert(d > 3, "safe " .. i .. " is " .. d .. " from a watchman")
			end
		end
	end
	for _, posts in { PLAN.creep, PLAN.free } do
		for i, post in posts do
			for _, it in PLAN.walls do
				assert((post.at[1] - it[1]) ^ 2 + (post.at[2] - it[2]) ^ 2 > it[3] ^ 2, "post " .. i)
			end
		end
	end
end)
test("crouched and patient, the player comes to the rock unseen at every level", function()
	for _, level in { "story", "gentle", "steady", "bold" } do
		local sim = Raid.new(PLAN, "creep", level, 0)
		Raid.ask(sim, "crouch", true, 0)
		local took, caught = route(sim, CREEP, 1.6, true, 400)
		print("   " .. table.concat({ tostring(level), tostring(took), tostring(caught) }, " "))
		assert(took < 400 and caught <= 1, level .. " took " .. took .. " and was caught " .. caught)
	end
end)
test("running upright over the open ground is seen, and only sends the player back", function()
	local sim = Raid.new(PLAN, "creep", "steady", 0)
	local _, caught = route(sim, { { -20, 56 }, { -22, 40 }, { -28, 14 }, { -28, 0 }, { -35, -6 } }, 6.5, false, 60)
	print("   " .. table.concat({ tostring("ran"), tostring(caught) }, " "))
	assert(caught >= 1)
end)
test("the captives can be reached by the grass without a fight", function()
	for _, level in { "gentle", "steady" } do
		local sim = Raid.new(PLAN, "free", level, 0)
		Raid.ask(sim, "crouch", true, 0)
		local took, _, log = route(sim, FREE, 1.6, true, 300)
		print("   " .. table.concat({ tostring(level), tostring(took), tostring(log.warn), tostring(log.hurt) }, " "))
		assert(took < 300 and (log.spent or 0) == 0 and (log.hurt or 0) <= 1, level)
	end
end)
test("a watchman keeps walking his rounds, whatever the length of a step", function()
	for _, dt in { 1 / 20, 1 / 30, 0.034, 0.1 } do
		local sim = Raid.new(PLAN, "creep", "steady", 0)
		local ends = { {}, {}, {} } :: { { [number]: boolean } }
		for i = 1, math.floor(60 / dt) do
			Raid.step(sim, { x = 0, z = 900, faceX = 0, faceZ = 1, speed = 0 }, i * dt, dt)
			for n, man in sim.men do
				ends[n][man.leg] = true
			end
			if i * dt > 30 and i * dt < 30 + dt then
				ends = { {}, {}, {} }
			end
		end
		for n, seen in ends do
			assert(seen[1] and seen[2], n .. " stopped, with steps of " .. dt)
		end
	end
end)
test("a thrown stone draws a watchman away", function()
	local sim = Raid.new(PLAN, "creep", "steady", 0)
	local at = Dan.STONES["do:pebble1"]
	Raid.noise(sim, at[1], at[2], 0)
	local man = sim.men[1]
	local before = math.abs(man.x - at[1])
	for i = 1, 100 do
		Raid.step(sim, { x = 0, z = 900, faceX = 0, faceZ = 1, speed = 0 }, i * DT, DT)
	end
	assert(math.abs(man.x - at[1]) < before - 4, "he stayed")
end)
test("a fighter who strikes and guards drives all four off, one at a time", function()
	for _, level in { "story", "gentle", "steady" } do
		local sim = Raid.new(PLAN, "free", level, 0)
		local x, z, now, spent, driven = -14, -24, 0, 0, 0
		while driven < 4 and now < 300 do
			now += DT
			local near, far = nil, 99
			local charging = 0
			for _, man in sim.men do
				if man.beast.mood ~= "gone" and man.beast.mood ~= "flee" then
					local d = math.sqrt((man.x - x) ^ 2 + (man.z - z) ^ 2)
					if d < far then
						near, far = man, d
					end
					charging += if man.beast.mood == "charge" then 1 else 0
				end
			end
			assert(charging <= 1, "two at once")
			local fx, fz = 0, -1
			if near then
				fx, fz = (near.x - x) / far, (near.z - z) / far
				local coming = near.beast.mood == "charge"
				Raid.ask(sim, "guard", coming, now)
				if not coming and far < 2 then
					Raid.ask(sim, "strike", nil, now)
				elseif far > 1.7 and not coming then
					x += fx * 3 * DT
					z += fz * 3 * DT
				end
			end
			for _, event in Raid.step(sim, { x = x, z = z, faceX = fx, faceZ = fz, speed = 3 }, now, DT) do
				spent += if event.kind == "spent" then 1 else 0
				driven += if event.kind == "driven" then 1 else 0
			end
		end
		print("   " .. table.concat({ tostring(level), tostring(now), tostring(spent), tostring(driven) }, " "))
		assert(driven == 4 and spent == 0, level .. " drove " .. driven .. ", spent " .. spent)
	end
end)
test("at the end everyone runs north and is gone", function()
	local sim = Raid.new(PLAN, "free", "gentle", 0)
	Raid.rout(sim, 0)
	for i = 1, 400 do
		Raid.step(sim, { x = -20, z = 0, faceX = 0, faceZ = -1, speed = 0 }, i * DT, DT)
	end
	for _, man in sim.men do
		assert(man.beast.mood == "gone", man.beast.mood)
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
