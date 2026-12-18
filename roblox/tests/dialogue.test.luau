-- Plain Luau tests for conversations (no Roblox needed).
-- Run from the repo root: luau roblox/tests/dialogue.test.luau
local Dialogues = require("../src/shared/Dialogues")
local Rules = require("../src/shared/DialogueRules")
local Layout = require("../src/shared/TestAreaLayout")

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

local function node(changes)
	local n = { text = "Hello", label = "Gameplay addition", choices = { { text = "Bye" } } }
	for k, v in changes or {} do
		n[k] = v
	end
	return n
end

local function talk(nodes)
	return { speaker = "Test", start = "a", nodes = nodes }
end

test("every real dialogue is valid and has a person in the area", function()
	for id, dialogue in Dialogues do
		local problems = Rules.validate(dialogue)
		assert(#problems == 0, id .. ": " .. table.concat(problems, "; "))
		local found = false
		for _, s in Layout.build() do
			found = found or string.find(s.name, dialogue.part) ~= nil
		end
		assert(found, id .. " has no part")
	end
end)

test("choices branch, and a choice with no next ends the talk", function()
	local v = Dialogues.villager
	assert(Rules.choose(v, "greeting", 1) == "water")
	assert(Rules.choose(v, "greeting", 2) == "place")
	local nextNode, valid = Rules.choose(v, "greeting", 3)
	assert(nextNode == nil and valid)
end)

test("choices that do not exist are refused", function()
	for _, bad in { 0, 9, 1.5, -1, "1", {}, true, 0 / 0 } do
		local nextNode, valid = Rules.choose(Dialogues.villager, "greeting", bad)
		assert(nextNode == "greeting" and not valid, tostring(bad))
	end
	local _, valid = Rules.choose(Dialogues.villager, "greeting", nil)
	assert(not valid)
end)

test("scripture text comes from the verse data, with its reference", function()
	local d = talk({ a = { ref = "TEST 1:1", label = "Scripture", choices = { { text = "Go on" } } } })
	assert(#Rules.validate(d) == 0)
	local view = Rules.view(d, "a", function(ref)
		return if ref == "TEST 1:1" then "verse words" else nil
	end)
	assert(view.text == "verse words" and view.ref == "TEST 1:1")
	assert(not pcall(Rules.view, d, "a"), "a missing verse must be an error, never blank")
end)

test("typed scripture is refused", function()
	assert(#Rules.validate(talk({ a = node({ label = "Scripture" }) })) == 1)
	assert(#Rules.validate(talk({ a = node({ label = "Scripture", ref = "TEST 1:1" }) })) == 1)
end)

test("bad data is reported", function()
	assert(#Rules.validate({ speaker = "T", start = "zzz", nodes = {} }) == 1, "start")
	assert(#Rules.validate(talk({ a = node({ label = "Made up" }) })) == 1, "label")
	assert(#Rules.validate(talk({ a = node({ text = "" }) })) == 1, "text")
	assert(#Rules.validate(talk({ a = node(), b = node() })) == 1, "unreachable")
	assert(#Rules.validate(talk({ a = node({ choices = { { text = "Again", next = "a" } } }) })) == 1, "never ends")
	assert(#Rules.validate(talk({ a = node({ choices = { { text = "x", next = "gone" }, { text = "Bye" } } }) })) == 1, "missing next")
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
