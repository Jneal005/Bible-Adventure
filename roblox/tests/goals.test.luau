-- Plain Luau tests for goals (no Roblox needed).
-- Run from the repo root: luau roblox/tests/goals.test.luau
local Goals = require("../src/shared/Goals")
local JarPuzzle = require("../src/shared/JarPuzzle")
local Rules = require("../src/shared/GoalRules")
local Interactions = require("../src/shared/Interactions")
local Dialogues = require("../src/shared/Dialogues")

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

local function knownEvents()
	local known = {}
	for _, it in Interactions do
		known["use:" .. it.id] = true
	end
	for id, dialogue in Dialogues do
		known["talk:" .. id] = true
		for _, node in dialogue.nodes do
			for _, choice in node.choices do
				if choice.event then
					known[choice.event] = true
				end
			end
		end
	end
	known["puzzle:" .. JarPuzzle.id] = true
	return known
end

test("every real goal can be reached", function()
	local problems = Rules.validate(Goals, knownEvents())
	assert(#problems == 0, table.concat(problems, "; "))
end)

test("an event ticks its goal once, in any order", function()
	local done = {}
	assert(Rules.record(Goals, done, "use:well"))
	assert(done.water and not done.talk)
	assert(not Rules.record(Goals, done, "use:well"), "a repeat changes nothing")
	assert(not Rules.record(Goals, done, "use:nothing"))
end)

test("the list shows what is done, and when all are", function()
	local done = {}
	assert(not Rules.view(Goals, done).allDone)
	for _, step in Goals.steps do
		Rules.record(Goals, done, step.event)
	end
	local view = Rules.view(Goals, done)
	assert(view.allDone and #view.steps == #Goals.steps and view.steps[1].done)
end)

test("bad goals are reported", function()
	local known = { ["a:b"] = true }
	local good = { id = "x", text = "X", event = "a:b" }
	assert(#Rules.validate({ steps = { good } }, known) == 0)
	assert(#Rules.validate({ steps = {} }, known) == 1)
	assert(#Rules.validate({ steps = { good, good } }, known) == 1)
	assert(#Rules.validate({ steps = { { id = "y", text = "", event = "no:pe" } } }, known) == 2)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
