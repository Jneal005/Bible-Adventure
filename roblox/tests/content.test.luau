-- Plain Luau test (no Roblox needed): luau roblox/tests/content.test.luau
-- Checks that the generated scripture and episode data load and fit together.
local KJV = require("../src/shared/Scripture/KJV")
local episodes = {
	require("../src/shared/Episodes/Ep01"),
	require("../src/shared/Episodes/Ep02"),
	require("../src/shared/Episodes/Ep03"),
	require("../src/shared/Episodes/Ep04"),
	require("../src/shared/Episodes/Ep05"),
	require("../src/shared/Episodes/Ep06"),
	require("../src/shared/Episodes/Ep07"),
	require("../src/shared/Episodes/Ep08"),
	require("../src/shared/Episodes/Ep09"),
	require("../src/shared/Episodes/Ep10"),
	require("../src/shared/Episodes/Ep11"),
	require("../src/shared/Episodes/Ep12"),
	require("../src/shared/Episodes/Ep13"),
	require("../src/shared/Episodes/Ep14"),
	require("../src/shared/Episodes/Ep15"),
	require("../src/shared/Episodes/Ep16"),
	require("../src/shared/Episodes/Ep17"),
	require("../src/shared/Episodes/Ep18"),
	require("../src/shared/Episodes/Ep19"),
	require("../src/shared/Episodes/Ep20"),
	require("../src/shared/Episodes/Ep21"),
	require("../src/shared/Episodes/Ep22"),
	require("../src/shared/Episodes/Ep23"),
	require("../src/shared/Episodes/Ep24"),
	require("../src/shared/Episodes/Ep25"),
	require("../src/shared/Episodes/Ep26"),
	require("../src/shared/Episodes/Ep27"),
	require("../src/shared/Episodes/Ep28"),
	require("../src/shared/Episodes/Ep29"),
	require("../src/shared/Episodes/Ep30"),
	require("../src/shared/Episodes/Ep31"),
	require("../src/shared/Episodes/Ep32"),
	require("../src/shared/Episodes/Ep33"),
	require("../src/shared/Episodes/Ep34"),
	require("../src/shared/Episodes/Ep35"),
	require("../src/shared/Episodes/Ep36"),
	require("../src/shared/Episodes/Ep37"),
	require("../src/shared/Episodes/Ep38"),
	require("../src/shared/Episodes/Ep39"),
	require("../src/shared/Episodes/Ep40"),
	require("../src/shared/Episodes/Ep41"),
	require("../src/shared/Episodes/Ep42"),
	require("../src/shared/Episodes/Ep43"),
	require("../src/shared/Episodes/Ep44"),
	require("../src/shared/Episodes/Ep45"),
	require("../src/shared/Episodes/Ep46"),
	require("../src/shared/Episodes/Ep47"),
	require("../src/shared/Episodes/Ep48"),
	require("../src/shared/Episodes/Ep49"),
	require("../src/shared/Episodes/Ep50"),
	require("../src/shared/Episodes/Ep51"),
	require("../src/shared/Episodes/Ep52"),
	require("../src/shared/Episodes/Ep53"),
	require("../src/shared/Episodes/Ep54"),
	require("../src/shared/Episodes/Ep55"),
	require("../src/shared/Episodes/Ep56"),
	require("../src/shared/Episodes/Ep57"),
	require("../src/shared/Episodes/Ep58"),
	require("../src/shared/Episodes/Ep59"),
	require("../src/shared/Episodes/Ep60"),
	require("../src/shared/Episodes/Ep61"),
	require("../src/shared/Episodes/Ep62"),
	require("../src/shared/Episodes/Ep63"),
	require("../src/shared/Episodes/Ep64"),
	require("../src/shared/Episodes/Ep65"),
	require("../src/shared/Episodes/Ep66"),
	require("../src/shared/Episodes/Ep67"),
}

local count = 0
for _ in KJV do
	count += 1
end
assert(count == 4878, "expected the 4878 verses episodes 1-67 use, got " .. count)
assert(KJV["NEH 8:10"] and string.find(KJV["NEH 8:10"], "the joy of the LORD is your strength", 1, true), "NEH 8:10 text")
assert(KJV["LUK 2:11"] and string.find(KJV["LUK 2:11"], "a Saviour, which is Christ the Lord", 1, true), "LUK 2:11 text")
assert(KJV["JHN 11:35"] == "Jesus wept.", "JHN 11:35 text")
assert(KJV["JHN 3:16"] and string.find(KJV["JHN 3:16"], "God so loved the world", 1, true), "JHN 3:16 text")
assert(KJV["MAT 28:6"] and string.find(KJV["MAT 28:6"], "for he is risen", 1, true), "MAT 28:6 text")
assert(KJV["ACT 16:31"] and string.find(KJV["ACT 16:31"], "Believe on the Lord Jesus Christ", 1, true), "ACT 16:31 text")
assert(KJV["ROM 16:5"] == nil, "unresolved ROM 16:5 must not ship")
assert(KJV["REV 21:4"] and string.find(KJV["REV 21:4"], "wipe away all tears", 1, true), "REV 21:4 text")
assert(KJV["REV 22:21"] and string.find(KJV["REV 22:21"], "Amen", 1, true), "REV 22:21 text")
assert(KJV["1KI 18:39"] and string.find(KJV["1KI 18:39"], "The LORD, he is the God", 1, true), "1KI 18:39 text")
assert(KJV["LAM 3:23"] == "They are new every morning: great is thy faithfulness.", "LAM 3:23 text")
assert(KJV["1SA 3:10"] and string.find(KJV["1SA 3:10"], "Speak; for thy servant heareth", 1, true), "1SA 3:10 text")
assert(KJV["PSA 51:10"] == "Create in me a clean heart, O God; and renew a right spirit within me.", "PSA 51:10 text")
assert(KJV["RUT 4:22"] == "And Obed begat Jesse, and Jesse begat David.", "RUT 4:22 text")
assert(KJV["DEU 6:4"] == "Hear, O Israel: The LORD our God is one LORD:", "DEU 6:4 text")
assert(KJV["JOB 19:25"] and string.find(KJV["JOB 19:25"], "my redeemer liveth", 1, true), "JOB 19:25 text")
assert(KJV["JOS 19:2"] == nil, "unresolved JOS 19:2 is never shipped")
assert(KJV["EXO 3:14"] and string.find(KJV["EXO 3:14"], "I AM THAT I AM", 1, true), "EXO 3:14 text")
assert(KJV["LEV 16:30"], "Leviticus loads")
assert(KJV["GEN 1:1"] == "In the beginning God created the heaven and the earth.", "GEN 1:1 text")
assert(KJV["GEN 11:3"] == "And they said one to another, Go to, let us make brick, and burn them throughly. And they had brick for stone, and slime had they for morter.", "GEN 11:3 keeps the KJV spelling throughly")
assert(KJV["GEN 3:9"] == "And the LORD God called unto Adam, and said unto him, Where art thou?", "GEN 3:9 text")

local used = {}
for _, ep in episodes do
	assert(ep.reflection and ep.reflection.text, ep.id .. " has no reflection")
	for _, scene in ep.scenes do
		for _, beat in scene.beats do
			if beat.type == "scripture" then
				assert(beat.text == nil, ep.id .. ": scripture beat carries its own text")
				local keys = if beat.ref then { beat.ref } else beat.verses
				assert(keys and #keys > 0, ep.id .. ": scripture beat with no verses")
				for _, key in keys do
					assert(KJV[key], ep.id .. ": unknown ref " .. tostring(key))
					used[key] = true
				end
			else
				assert(beat.label, ep.id .. "/" .. scene.id .. ": beat without a label")
			end
		end
	end
end
for ref in KJV do
	assert(used[ref], "verse not used by any episode: " .. ref)
end
print("content tests passed: " .. count .. " verses, " .. #episodes .. " episodes")
