-- Plain Luau tests for saving (no Roblox needed).
-- Run from the repo root: luau roblox/tests/save.test.luau
local Voice = require("../src/shared/Voice")
local Rules = require("../src/shared/SaveRules")
local Goals = require("../src/shared/Goals")
local Items = require("../src/shared/Items")
local Looks = require("../src/shared/Looks")
local Verses = require("../src/shared/Verses")
local NoteRules = require("../src/shared/NoteRules")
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

local KNOWN = { goals = Goals, items = Items, used = { well = true, olive = true }, checkpoints = Layout.CHECKPOINTS, look = Looks.clean, verse = Verses.find, voice = Voice.clean }

local function progress()
	return { goals = { talk = true, water = true }, used = { well = 3 }, items = { water = 1, staff = 1 }, equipped = { hand = "staff" }, checkpoint = "platform", verses = {}, notes = {}, names = {}, finished = {} }
end

local function fakeStore()
	local kept = {}
	return {
		kept = kept,
		load = function(key)
			return kept[key]
		end,
		save = function(key, value)
			kept[key] = value
		end,
	}
end

test("progress comes back the same after saving and loading", function()
	local store = fakeStore()
	assert(Rules.save(store, "p", progress()))
	local data, canSave = Rules.load(store, "p", KNOWN)
	assert(canSave and data.goals.talk and data.goals.water and not data.goals.olive)
	assert(data.equipped.hand == "staff")
	assert(data.used.well == 3 and data.items.water == 1 and data.checkpoint == "platform")
end)

test("a saved copy does not change with later play", function()
	local store, data = fakeStore(), progress()
	Rules.save(store, "p", data)
	data.goals.olive = true
	assert(store.kept.p.goals.olive == nil)
end)

test("a new player starts fresh and can save", function()
	local data, canSave, problem = Rules.load(fakeStore(), "p", KNOWN)
	assert(next(data.goals) == nil and data.checkpoint == nil and canSave and not problem)
end)

test("when loading fails, nothing may be saved over the old progress", function()
	local broken = { load = function()
		error("offline")
	end, save = function() end }
	local data, canSave, problem = Rules.load(broken, "p", KNOWN)
	assert(data and not canSave and problem)
end)

test("damaged or newer saves are left alone", function()
	for _, raw in { "text", 5, {}, { version = "1" }, { version = Rules.VERSION + 1 } } do
		local store = fakeStore()
		store.kept.p = raw
		local data, canSave = Rules.load(store, "p", KNOWN)
		assert(data and not canSave)
	end
end)

test("unknown and impossible values are left out", function()
	local data = Rules.decode({
		version = 1,
		goals = { talk = "yes", gone = true, water = true },
		used = { well = -4, olive = 2.7, gone = 1 },
		items = { water = 99, gold = 5 },
		checkpoint = "nowhere",
	}, KNOWN)
	assert(not data.goals.talk and not data.goals.gone and data.goals.water)
	assert(data.used.well == nil and data.used.olive == 2 and data.used.gone == nil)
	assert(data.items.water == Items.water.max and data.items.gold == nil)
	assert(data.checkpoint == nil)
	local odd = Rules.decode({ version = 1, goals = 7, items = { water = 0 / 0 } }, KNOWN)
	assert(next(odd.goals) == nil and next(odd.items) == nil)
end)

test("a try that fails is repeated, and gives up in the end", function()
	local tries, pauses = 0, 0
	local function pause()
		pauses += 1
	end
	local result = Rules.retry(3, function()
		tries += 1
		if tries < 3 then
			error("busy")
		end
		return "done"
	end, pause)
	assert(result == "done" and tries == 3 and pauses == 2)
	tries, pauses = 0, 0
	local ok, problem = pcall(Rules.retry, 3, function()
		tries += 1
		error("offline", 0)
	end, pause)
	assert(not ok and problem == "offline" and tries == 3 and pauses == 2)
end)

test("only a carried item that fits its slot can be in use", function()
	local function hand(items, equipped)
		return Rules.decode({ version = 1, items = items, equipped = equipped }, KNOWN).equipped.hand
	end
	assert(hand({ staff = 1 }, { hand = "staff" }) == "staff")
	assert(hand({}, { hand = "staff" }) == nil, "not carried")
	assert(hand({ water = 1 }, { hand = "water" }) == nil, "wrong kind")
	assert(hand({ staff = 1 }, { hand = 5 }) == nil and hand({ staff = 1 }, "x") == nil)
	assert(hand({ staff = 1 }, nil) == nil, "a save from before equipment")
end)

test("a chosen look is kept, and an older save without one still loads", function()
	local store, data = fakeStore(), progress()
	data.look = Looks.clean({ figure = "woman", skin = "tone7", mantle = "yellow" })
	Rules.save(store, "p", data)
	local back = Rules.load(store, "p", KNOWN)
	assert(back.look.figure == "woman" and back.look.skin == "tone7" and back.look.mantle == "yellow")
	assert(Rules.decode({ version = 1 }, KNOWN).look == nil)
	assert(Rules.decode({ version = 1, look = "x" }, KNOWN).look == nil)
end)

test("the reading-aloud choice is kept, and an older save without one still loads", function()
	local store, data = fakeStore(), progress()
	data.voice = { on = true, id = "2", speed = "slow" }
	Rules.save(store, "p", data)
	local back = Rules.load(store, "p", KNOWN)
	assert(back.voice.on == true and back.voice.id == "2" and back.voice.speed == "slow")
	assert(Rules.decode({ version = 1 }, KNOWN).voice == nil)
	local odd = Rules.decode({ version = 1, voice = { on = 5, id = "999" } }, KNOWN).voice
	assert(odd.on == false and odd.id == "2", "odd choices are made safe")
end)

test("verses in the journal are kept, and made-up ones are not", function()
	local store, data = fakeStore(), progress()
	data.verses = { ["GEN 1:1"] = true, ["GEN 3:15"] = true }
	Rules.save(store, "p", data)
	local back = Rules.load(store, "p", KNOWN)
	assert(back.verses["GEN 1:1"] and back.verses["GEN 3:15"])
	local odd = Rules.decode({ version = 1, verses = { ["GEN 1:99"] = true, ["GEN 1:2"] = "yes", [5] = true } }, KNOWN)
	assert(next(odd.verses) == nil)
	assert(next(Rules.decode({ version = 1 }, KNOWN).verses) == nil, "an older save")
end)

test("own notes are tidied, kept with their verse, and never break a save", function()
	assert(NoteRules.clean("  Light\nfirst!  ") == "Light first!")
	assert(NoteRules.clean("   ") == "" and NoteRules.clean(5) == nil and NoteRules.clean("\255") == nil)
	assert(utf8.len(NoteRules.clean(string.rep("é", 300)) :: string) == NoteRules.MAX)
	assert(NoteRules.clean(string.rep("a", 5000)) == nil)
	local store, data = fakeStore(), progress()
	data.verses, data.notes = { ["GEN 1:3"] = true }, { ["GEN 1:3"] = "Light first!" }
	Rules.save(store, "p", data)
	assert(Rules.load(store, "p", KNOWN).notes["GEN 1:3"] == "Light first!")
	local odd = Rules.decode({ version = 1, verses = { ["GEN 1:3"] = true }, notes = { ["GEN 1:3"] = 7, ["GEN 1:4"] = "not met" } }, KNOWN)
	assert(next(odd.notes) == nil)
end)

test("a failed save is reported", function()
	local ok, problem = Rules.save({ save = function()
		error("full")
	end }, "p", progress())
	assert(not ok and problem)
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
