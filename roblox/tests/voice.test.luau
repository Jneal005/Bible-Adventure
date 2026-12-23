--!strict
-- Reading aloud: the menu's choices are kept, odd choices are made safe, and long
-- words are cut where Roblox can read them, losing nothing.

local Voice = require("../src/shared/Voice")
local Keys = require("../src/shared/Keys")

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

test("the menu's choices are kept, and only offered voices and speeds", function()
	local choice = Voice.off()
	assert(Voice.name(choice) == "Off" and choice.speed == "normal")
	assert(Voice.name({ on = true, id = "2", speed = "normal" }) == "British woman")
	local slow = Voice.clean({ on = true, id = "2", speed = "slow" })
	assert(slow.on and slow.speed == "slow" and Voice.rate(slow) < 1)
	assert(Voice.rate(Voice.clean({ on = true, id = "2" })) == 1, "normal at first")
end)

test("anything odd is off, and a voice no longer offered becomes the British woman", function()
	for _, raw in { nil, "x", 5, { on = "yes", id = "2" } } :: { any } do
		assert(not Voice.clean(raw).on)
	end
	assert(Voice.rate(Voice.clean({ on = true, id = "2", speed = "faster" })) > Voice.rate(Voice.clean({ on = true, id = "2", speed = "fast" })), "four speeds, in order")
	local old = Voice.clean({ on = true, id = "4", speed = "racing" })
	assert(old.on and old.id == "2" and old.speed == "normal")
end)

test("long words are cut at sentence ends, under the limit, with nothing lost", function()
	local verse = string.rep("And God said, Let there be light: and there was light. ", 12)
	local pieces = Voice.pieces(verse)
	assert(#pieces > 1)
	for _, piece in pieces do
		assert(#piece <= Voice.LIMIT and #piece > 0, #piece)
	end
	local whole = string.gsub(table.concat(pieces, " "), "%s+", "")
	assert(whole == string.gsub(verse, "%s+", ""), "nothing lost or added")
	local one = Voice.pieces("In the beginning God created the heaven and the earth.")
	assert(#one == 1 and one[1] == "In the beginning God created the heaven and the earth.")
	assert(Voice.pieces("<b>Hold</b> {Journal} now")[1] == "Hold Journal now")
	local long = Voice.pieces(string.rep("a", 700))
	assert(#long == 3 and #long[1] == 300)
end)

test("only the start of a new chapter is read aloud, never the verse", function()
	local said, last = Voice.heading("Genesis 2:3, King James Version", nil)
	assert(said == "Genesis, chapter 2" and last == "Genesis 2", "a new chapter is named, book and chapter only")
	said, last = Voice.heading("Genesis 2:4-5, King James Version", last)
	assert(said == nil and last == "Genesis 2", "the same chapter again: no place read")
	said, last = Voice.heading("Genesis 3:1, King James Version", last)
	assert(said == "Genesis, chapter 3")
	assert(Voice.heading("1 Samuel 3:10, King James Version", nil) == "1 Samuel, chapter 3")
	assert(Voice.heading("Read again: Genesis 1:1, John 1:1", "Genesis 3") == nil)
	assert(Voice.heading(nil, nil) == nil and Voice.heading("A great household", nil) == nil)
end)

test("the voice button has a key, a pad button and a help row", function()
	assert(Keys.ACTIONS.voice and Keys.ACTIONS.voice.pad == "ButtonL3")
	local found = false
	for _, row in Keys.HELP do
		found = found or row[1] == "Narration menu"
	end
	assert(found)
end)

test("the menu lists every voice, and only ready ones can be chosen", function()
	local seen = {}
	for _, voice in Voice.LIBRARY do
		seen[voice.id] = true
		assert(type(voice.about) == "string" and voice.about ~= "", voice.id)
		local offered = false
		for _, one in Voice.VOICES do
			offered = offered or one.id == voice.id
		end
		assert(offered == voice.ready, voice.id)
	end
	for _, reader in Voice.READERS do
		assert(seen[reader.id], reader.id)
	end
	for _, spoken in Voice.SPOKEN do
		assert(seen[spoken.id], spoken.id)
	end
end)

print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("tests failed")
end
