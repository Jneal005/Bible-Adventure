--!strict
-- Reading aloud: the voice button goes round, odd choices are off, and long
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

test("the button goes off, each voice, and off again", function()
	local choice = Voice.off()
	assert(Voice.name(choice) == "Off")
	local seen = {}
	for _ = 1, #Voice.VOICES do
		choice = Voice.next(choice)
		assert(choice.on, "on")
		assert(not seen[choice.id], "each voice once")
		seen[choice.id] = true
	end
	assert(not Voice.next(choice).on, "then off")
	assert(Voice.name({ on = true, id = "2" }) == "British woman")
end)

test("anything odd is off", function()
	for _, raw in { nil, "x", 5, { on = true }, { on = true, id = 2 }, { on = true, id = "99" } } :: { any } do
		assert(not Voice.clean(raw).on)
	end
	assert(Voice.clean({ on = true, id = "4" }).on)
	assert(not Voice.clean({ on = "yes", id = "4" }).on)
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

test("places in the Bible are read as words", function()
	assert(Voice.citation("Numbers 22:31, King James Version") == "Numbers 22, verse 31")
	assert(Voice.citation("1 Samuel 3:10, King James Version") == "1 Samuel 3, verse 10")
	assert(Voice.citation("Deuteronomy 6:4-5, King James Version") == "Deuteronomy 6, verses 4 to 5")
	assert(Voice.citation("Read again: Genesis 1:1, John 1:1") == nil)
	assert(Voice.citation(nil) == nil and Voice.citation("A great household") == nil)
end)

test("the voice button has a key, a pad button and a help row", function()
	assert(Keys.ACTIONS.voice and Keys.ACTIONS.voice.pad == "ButtonL3")
	local found = false
	for _, row in Keys.HELP do
		found = found or row[1] == "Reading aloud"
	end
	assert(found)
end)

print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("tests failed")
end
