-- Plain Luau tests for carrying things and the jar puzzle (no Roblox needed).
-- Run from the repo root: luau roblox/tests/carry.test.luau
local Rules = require("../src/shared/CarryRules")
local JarPuzzle = require("../src/shared/JarPuzzle")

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

local WANTED = { a = "s1", b = "s2" }
local function fresh()
	return Rules.new({ a = "h1", b = "h2" }, { "h1", "h2", "s1", "s2" })
end

test("lift and set down", function()
	local s = fresh()
	assert(Rules.lift(s, "p", "a") and s.at.a == nil and s.held.p == "a")
	assert(Rules.place(s, "p", "s1") == "a" and s.at.a == "s1" and s.held.p == nil)
	assert(Rules.place(s, "p", "s2") == nil, "nothing to set down")
end)

test("a full or unknown spot is refused, and a carried thing cannot be taken", function()
	local s = fresh()
	Rules.lift(s, "p", "a")
	assert(Rules.place(s, "p", "h2") == nil and Rules.place(s, "p", "moon") == nil)
	assert(s.held.p == "a")
	assert(not Rules.lift(s, "q", "a") and s.held.q == nil)
end)

test("lifting with full arms swaps, so a wrong order can always be fixed", function()
	local s = fresh()
	Rules.lift(s, "p", "a")
	Rules.place(s, "p", "s2")
	Rules.lift(s, "p", "b")
	Rules.place(s, "p", "s1")
	assert(not Rules.solved(s, WANTED))
	Rules.lift(s, "p", "a") -- from s2
	local ok, other = Rules.lift(s, "p", "b") -- from s1; a goes there
	assert(ok and other == "a" and s.at.a == "s1" and s.held.p == "b")
	Rules.place(s, "p", "s2")
	assert(Rules.solved(s, WANTED))
end)

test("a thing goes back where it came from, or to a free spot if that is taken", function()
	local s = fresh()
	Rules.lift(s, "p", "a")
	assert(Rules.putBack(s, "p") == "a" and s.at.a == "h1")
	Rules.lift(s, "p", "a")
	Rules.lift(s, "q", "b")
	assert(Rules.place(s, "q", "h1") == "b")
	assert(Rules.putBack(s, "p") == "a" and s.at.a == "h2")
	assert(Rules.putBack(s, "p") == nil)
end)

test("half solved or carried is not solved", function()
	local s = fresh()
	assert(not Rules.solved(s, WANTED))
	Rules.lift(s, "p", "a")
	Rules.place(s, "p", "s1")
	Rules.lift(s, "p", "b")
	assert(not Rules.solved(s, WANTED))
end)

test("every line has words and a label", function()
	for _, id in { "lift", "look", "wrong", "right", "solved" } do
		local line = JarPuzzle.lines[id]
		assert(line and line.text ~= "" and line.label ~= "", id)
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
