-- Plain Luau tests for looking at and using things (no Roblox needed).
-- Run from the repo root: luau roblox/tests/interaction.test.luau
local Interactions = require("../src/shared/Interactions")
local Rules = require("../src/shared/InteractionRules")
local Layout = require("../src/shared/TestAreaLayout")
local EdenPlants = require("../src/shared/EdenPlants")
local Field = require("../src/shared/Field")
local Items = require("../src/shared/Items")
local Scrolls = require("../src/shared/Scrolls")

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

local function partNames()
	local names = {}
	for _, s in Layout.build() do
		table.insert(names, s.name)
	end
	for _, s in EdenPlants.build() do
		table.insert(names, s.name)
	end
	for _, s in Field.build() do
		table.insert(names, s.name)
	end
	return names
end

local function sample(changes)
	local it = { id = "a", part = "^Well$", object = "A", action = "Look", range = 1, lines = { { text = "one", label = "Gameplay addition" }, { text = "two", label = "Gameplay addition" } } }
	for k, v in changes or {} do
		it[k] = v
	end
	return it
end

test("the real interactions are valid and match parts in the area", function()
	local problems = Rules.validate(Interactions, partNames(), Items, Scrolls)
	assert(#problems == 0, table.concat(problems, "; "))
end)

test("lines show in order and the last one repeats", function()
	local it = sample()
	assert(Rules.lineFor(it, 0).text == "one")
	assert(Rules.lineFor(it, 1).text == "two")
	assert(Rules.lineFor(it, 9).text == "two")
end)

test("uses are limited by the cooldown", function()
	assert(Rules.ready(nil, 0))
	assert(not Rules.ready(10, 10.2))
	assert(Rules.ready(10, 10 + Rules.COOLDOWN))
end)

test("bad data is reported", function()
	local names = partNames()
	assert(#Rules.validate({ sample(), sample() }, names) == 1, "duplicate id")
	assert(#Rules.validate({ sample({ part = "^Nothing$" }) }, names) == 1, "missing part")
	assert(#Rules.validate({ sample({ gives = "gold" }) }, names, Items) == 1, "unknown item")
	assert(#Rules.validate({ sample({ goes = "nowhere" }) }, names) == 1, "unknown place")
	assert(#Rules.validate({ sample({ reads = "nothing" }) }, names, Items, Scrolls) == 1, "unknown scroll")
	assert(#Rules.validate({ sample({ range = 0 }) }, names) == 1, "range")
	assert(#Rules.validate({ sample({ lines = {} }) }, names) == 1, "no lines")
	assert(#Rules.validate({ sample({ lines = { { text = "x", label = "Made up" } } }) }, names) == 1, "label")
end)

test("scripture cannot be typed into an interaction", function()
	assert(#Rules.validate({ sample({ lines = { { text = "x", label = "Scripture" } } }) }, partNames()) == 1)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
