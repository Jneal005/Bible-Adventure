-- Plain Luau tests for gentle movement (no Roblox needed).
-- Run from the repo root: luau roblox/tests/motion.test.luau
local Rules = require("../src/shared/MotionRules")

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

test("the wave starts and ends at rest, goes up, and never jumps", function()
	local down, side = Rules.wave(-1)
	assert(down == Rules.ARM_REST and side == 0)
	local lowest, lastDown, lastSide = math.huge, Rules.wave(0), 0
	for t = 0, Rules.WAVE_SECONDS + 0.1, 1 / 60 do
		local d, s = Rules.wave(t)
		assert(math.abs(d - lastDown) < 0.12 and math.abs(s - lastSide) < 0.08, "jump at " .. t)
		lowest, lastDown, lastSide = math.min(lowest, d), d, s
	end
	assert(lowest < 0.01 and lastDown == Rules.ARM_REST)
end)

test("breath and breeze stay small", function()
	for t = 0, 30, 0.1 do
		local b = Rules.breath(t)
		assert(b >= 0 and b <= 0.0081)
		assert(math.abs(Rules.breeze(t, 20, -30)) <= 1)
	end
end)

test("eyes are open most of the time", function()
	local shut, n = 0, 0
	for t = 0, 73, 0.02 do
		n += 1
		shut += if Rules.blinking(t) then 1 else 0
	end
	assert(shut > 0 and shut / n < 0.08)
end)

test("following gets there at any frame rate, without passing the goal", function()
	local slow, fast = 0, 0
	for _ = 1, 30 do
		slow = Rules.follow(slow, 10, 4, 1 / 30)
	end
	for _ = 1, 120 do
		fast = Rules.follow(fast, 10, 4, 1 / 120)
	end
	assert(math.abs(slow - fast) < 1e-6 and slow < 10 and slow > 9.7)
end)

test("outlines soften with distance but never vanish", function()
	assert(Rules.outlineFade(0) < 0.11)
	assert(Rules.outlineFade(30) > Rules.outlineFade(15))
	assert(Rules.outlineFade(500) < 0.85)
end)

test("dust rises when running or landing, never at a walk, and never too much", function()
	assert(Rules.stepDust(0) == 0 and Rules.stepDust(3.2) == 0)
	assert(Rules.landDust(0) == 0 and Rules.landDust(2) == 0)
	local lastStep, lastLand = 0, 0
	for speed = 0, 60, 0.1 do
		local step, land = Rules.stepDust(speed), Rules.landDust(speed)
		assert(step >= lastStep and land >= lastLand and step <= 4 and land <= 14)
		lastStep, lastLand = step, land
	end
	assert(Rules.stepDust(6.44) >= 2 and Rules.landDust(8) >= 5)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
