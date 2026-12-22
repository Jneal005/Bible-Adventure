-- Plain Luau tests for the Scripture engine (no Roblox needed).
-- Run from the repo root: luau roblox/tests/scripture.test.luau
local KJV = require("../src/shared/Scripture/KJV")
local Verses = require("../src/shared/Verses")
local Content = require("../src/shared/ContentRules")
local Scrolls = require("../src/shared/Scrolls")
local Notes = require("../src/shared/VerseNotes")
local Dialogues = require("../src/shared/Dialogues")
local Interactions = require("../src/shared/Interactions")
local JarPuzzle = require("../src/shared/JarPuzzle")
local Goals = require("../src/shared/Goals")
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
}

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

-- Left out on purpose; each episode's file says why ("omitted" and its notes).
local LEFT_OUT = { ["GEN 14:13"] = true }
for verse = 4, 11 do
	LEFT_OUT["GEN 19:" .. verse] = true
end
for verse = 8, 27 do
	LEFT_OUT["GEN 46:" .. verse] = true
end
for verse = 24, 26 do
	LEFT_OUT["EXO 4:" .. verse] = true
end
for verse = 11, 26 do
	LEFT_OUT["EXO 34:" .. verse] = true
end
-- And whatever an episode leaves out on purpose, with its reason (its "omitted" list).
local EPISODES = {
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
local function leave(refs: string)
	local book, c1, v1, rest = string.match(refs, "^(%w+) (%d+):(%d+)(.*)$")
	if not book then
		return
	end
	local c2, v2 = string.match(rest, "^%-(%d+):(%d+)$")
	if not c2 then
		c2, v2 = c1, string.match(rest, "^%-(%d+)$") or v1
	end
	for chapter = tonumber(c1) :: number, tonumber(c2) :: number do
		local first = if chapter == tonumber(c1) then tonumber(v1) :: number else 1
		local last = if chapter == tonumber(c2) then tonumber(v2) :: number else 200
		for verse = first, last do
			LEFT_OUT[book .. " " .. chapter .. ":" .. verse] = true
		end
	end
end
for _, episode in EPISODES do
	for _, item in (episode :: any).omitted or {} do
		for piece in string.gmatch(item.refs, "[^;,]+") do
			leave((string.gsub(piece, "^%s+", "")))
		end
	end
end

test("the verse data is whole: every verse the episodes cover, no gaps, clean text", function()
	-- From Samuel on, episodes tell chosen passages, and a chapter's other verses are
	-- not shipped; tools/content/build.py checks each episode's own ranges there.
	local WHOLE = { GEN = true, EXO = true, LEV = true, NUM = true, DEU = true, JOS = true, JDG = true, RUT = true, JOB = true }
	local problems = {}
	for _, problem in Verses.problems(KJV, LEFT_OUT) do
		local book = string.match(problem, "^missing (%w+) ")
		if not book or WHOLE[book] then
			table.insert(problems, problem)
		end
	end
	assert(#problems == 0, table.concat(problems, "; "))
	local count = {}
	for ref in KJV do
		local at: any = Verses.parse(ref)
		if at.book == "GEN" then
			count[at.chapter] = (count[at.chapter] or 0) + 1
		end
	end
	-- Genesis 1:1-3:24, 4:1-16, 6:5-9:17 and 11:1-9.
	local want = { 31, 25, 24, 16, nil, 18, 24, 22, 17, nil, 9 }
	for ref in LEFT_OUT do
		assert(not KJV[ref], ref .. " is here after all")
	end
	for chapter = 1, 11 do
		assert(count[chapter] == want[chapter], "chapter " .. chapter .. ": " .. tostring(count[chapter]))
	end
	assert(KJV["GEN 1:1"] and KJV["GEN 4:1"] and KJV["GEN 6:5"] and KJV["GEN 11:1"])
end)

test("damaged verse data is noticed", function()
	local function broken(ref, text)
		local copy = table.clone(KJV)
		copy[ref] = text
		return #Verses.problems(copy, LEFT_OUT) - #Verses.problems(KJV, LEFT_OUT) -- only what this damage adds
	end
	assert(broken("GEN 1:7", nil) == 1, "gap")
	assert(broken("GEN 1:7", "") == 1, "blank")
	assert(broken("GEN 1:7", "And  God") == 1, "double space")
	assert(broken("GEN 1:7", "And [God]") == 1, "marks")
	assert(broken("XYZ 1:1", "Words") == 1, "unknown book")
end)

test("lookup gives the exact verse, and never a near one", function()
	for ref, text in KJV do
		assert(Verses.find(ref) == text)
	end
	for _, bad in { "GEN 1:32", "gen 1:1", "GEN 1:01", "GEN 1", "", 5, {}, true } :: { any } do
		assert(Verses.find(bad) == nil, tostring(bad))
	end
	assert(Verses.find(nil) == nil)
	assert(Verses.cite("GEN 2:10") == "Genesis 2:10")
	assert(Verses.words("EXO 3:14", 6, 10) == "I AM THAT I AM")
	assert(Verses.cite("EXO 3:14") == "Exodus 3:14" and Verses.cite("LEV 16:30") == "Leviticus 16:30")
	assert(Verses.before("GEN 50:26", "EXO 1:1") and Verses.before("EXO 40:38", "LEV 16:1"))
	assert(not pcall(Verses.cite, "GEN 0:1"))
end)

test("passages and lists are in Bible order", function()
	local refs = Verses.passage("GEN 1:30", "GEN 2:2")
	assert(table.concat(refs, ",") == "GEN 1:30,GEN 1:31,GEN 2:1,GEN 2:2")
	assert(not pcall(Verses.passage, "GEN 2:2", "GEN 1:30"))
	assert(not pcall(Verses.passage, "GEN 1:1", "GEN 9:99"))
	local sorted = Verses.sorted({ ["GEN 1:10"] = true, ["GEN 3:1"] = true, ["GEN 1:9"] = true })
	assert(table.concat(sorted, ",") == "GEN 1:9,GEN 1:10,GEN 3:1")
end)

test("scripture typed into ordinary text is caught unless it is cited", function()
	local words = "in the beginning, God created the Heaven"
	assert(Verses.uncited("He said " .. words .. ".") == "GEN 1:1")
	assert(Verses.uncited(words .. " (Genesis 1:1)") == nil)
	assert(Verses.uncited(words .. " (Gen 1:1-5)") == nil)
	assert(Verses.uncited(words .. " (GEN 1:2)") == "GEN 1:1", "the wrong verse")
	assert(Verses.uncited(words, { "GEN 1:1" }) == nil, "cited beside the text")
	assert(Verses.uncited("Walk to the tree of knowledge of good and evil.") == nil, "a name")
	assert(Verses.uncited("Peace to you, traveller. You look as though you have walked far.") == nil)
end)

test("a line without a label or a source is refused", function()
	assert(Content.line({ label = "Scripture", ref = "GEN 1:1" }) == nil)
	assert(Content.line({ label = "Creative reconstruction", text = "Hello." }) == nil)
	for _, bad in {
		{ text = "Hello." },
		{ text = "Hello.", label = "Made up" },
		{ text = "", label = "Gameplay addition" },
		{ label = "Scripture" },
		{ label = "Scripture", ref = "GEN 1:99" },
		{ label = "Scripture", ref = "GEN 1:1", text = "In the beginning" },
		{ label = "Gameplay addition", text = "Hello.", ref = "GEN 1:1" },
		{ label = "Gameplay addition", text = KJV["GEN 1:4"] },
	} :: { any } do
		assert(Content.line(bad) ~= nil)
	end
end)

test("every line the game can say has a label and, for scripture, a source", function()
	local problems = {}
	local function check(where: string, line: any)
		local problem = Content.line(line)
		if problem then
			table.insert(problems, where .. ": " .. problem)
		end
	end
	for id, dialogue in Dialogues do
		for name, node in dialogue.nodes do
			check(id .. "." .. name, node)
			for _, choice in node.choices do
				check(id .. "." .. name .. " choice", { text = choice.text, label = "Gameplay addition" })
			end
		end
	end
	for _, interaction in Interactions do
		for _, line in interaction.lines do
			check(interaction.id, line)
		end
	end
	for name, line in JarPuzzle.lines do
		check("jars." .. name, line)
	end
	for _, step in Goals.steps do
		check("goal " .. step.id, { text = step.text, label = Goals.label })
	end
	for _, note in Notes.NOTES do
		check("note " .. note.ref, { text = note.text, label = note.label })
	end
	assert(#problems == 0, table.concat(problems, "; "))
end)

test("every episode keeps the accuracy rules", function()
	local problems = {}
	for _, episode in episodes do
		for _, problem in Content.episode(episode) do
			table.insert(problems, problem)
		end
	end
	assert(#problems == 0, table.concat(problems, "; "))
end)

test("a broken episode is refused", function()
	local function episode(beats, reflection)
		local role = { text = "Walks.", label = "Gameplay addition" }
		return {
			id = "test",
			playerRole = role,
			howGodIsShown = role,
			scenes = { { id = "s", beats = beats } },
			reflection = reflection or { label = "Reflection", text = "Think.", refs = { "GEN 1:1" } },
		}
	end
	local one, two = { type = "scripture", ref = "GEN 1:1" }, { type = "scripture", ref = "GEN 1:2" }
	assert(#Content.episode(episode({ one, two })) == 0)
	local passage = { type = "scripture", refs = "GEN 1:1-2", verses = { "GEN 1:1", "GEN 1:2" } }
	assert(#Content.episode(episode({ passage, { type = "scripture", ref = "GEN 1:3" } })) == 0, "a passage")
	assert(#Content.episode(episode({ passage, two })) == 1, "a verse read twice")
	assert(#Content.episode(episode({ { type = "scripture", verses = { "GEN 1:1", "GEN 1:99" } } })) == 1, "no such verse")
	assert(#Content.episode(episode({ two, one })) == 1, "order")
	assert(#Content.episode(episode({ { type = "scripture", ref = "GEN 1:1", text = "x" } })) == 1, "typed")
	assert(#Content.episode(episode({ { type = "action", text = "Walk." } })) == 1, "label")
	assert(#Content.episode(episode({ { type = "action", label = "Scripture", ref = "GEN 1:1" } })) == 1, "wrong kind")
	assert(#Content.episode(episode({ one }, { label = "Reflection", text = "Think.", refs = {} })) == 1, "no verse")
	assert(#Content.episode(episode({ one }, { text = "Think." })) == 1, "reflection")
end)

test("scrolls hold real passages, short enough to read", function()
	for id, scroll in Scrolls do
		local refs = Verses.passage(scroll.from, scroll.to)
		assert(#refs >= 1 and #refs <= 12 and scroll.title ~= "", id)
	end
end)

test("linked verses really share those words, and notes have a source", function()
	for _, link in Notes.LINKS do
		for _, ref in { link.a, link.b } do
			local text = assert(Verses.find(ref), ref)
			assert(string.find(string.lower(text), link.words, 1, true), ref .. " lacks " .. link.words)
		end
		assert(table.find(Notes.linked(link.a), link.b) and table.find(Notes.linked(link.b), link.a))
	end
	for _, note in Notes.NOTES do
		assert(Verses.find(note.ref) and note.source ~= "" and note.label ~= "Scripture", note.ref)
		assert(#Notes.about(note.ref) >= 1)
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
