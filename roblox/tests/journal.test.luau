--!strict
-- The journal library: books, chapters, and where it opens.

local JournalBook = require("../src/shared/JournalBook")
local StoryRules = require("../src/shared/StoryRules")
local Verses = require("../src/shared/Verses")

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

local MET = Verses.sorted({ ["GEN 1:1"] = true, ["GEN 1:2"] = true, ["GEN 2:7"] = true, ["EXO 3:2"] = true, ["GEN 22:1"] = true })

test("books come in Bible order with their chapters", function()
	local books = JournalBook.books(MET)
	assert(#books == 2, "two books")
	assert(books[1].code == "GEN" and books[1].name == "Genesis", "Genesis first")
	assert(table.concat(books[1].chapters, ",") == "1,2,22", "Genesis chapters")
	assert(books[2].name == "Exodus" and books[2].chapters[1] == 3, "Exodus 3")
end)

test("a chapter holds only its own verses", function()
	local refs = JournalBook.chapter(MET, "GEN", 1)
	assert(#refs == 2 and refs[1] == "GEN 1:1" and refs[2] == "GEN 1:2", "Genesis 1")
	assert(#JournalBook.chapter(MET, "GEN", 3) == 0, "nothing in Genesis 3")
end)

test("the newest verse is the latest one added", function()
	local before = Verses.sorted({ ["GEN 1:1"] = true, ["EXO 3:2"] = true })
	assert(JournalBook.newest(before, MET) == "GEN 22:1", "Genesis 22 is newest")
	assert(JournalBook.newest(MET, MET) == nil, "nothing new")
end)

test("it opens at the latest chapter", function()
	local book, chapter = JournalBook.opening(MET, "GEN 22:1")
	assert(book == "GEN" and chapter == 22, "at the latest verse")
	book, chapter = JournalBook.opening(MET, nil)
	assert(book == "EXO" and chapter == 3, "else the last in Bible order")
	book, chapter = JournalBook.opening({}, nil)
	assert(book == nil and chapter == nil, "empty")
end)

test("a chapter starts the story at its first scene", function()
	local episode, scene = StoryRules.chapterStart("GEN", 1)
	assert(episode == "ep01_let_there_be_light" and scene == "s0_beginning", "Genesis 1")
	episode, scene = StoryRules.chapterStart("GEN", 2)
	assert(episode == "ep01_let_there_be_light" and scene == "s7_day7", "Genesis 2 begins on the seventh day")
	episode, scene = StoryRules.chapterStart("GEN", 3)
	assert(episode == "ep03_the_fall" and scene == "s1_serpent", "Genesis 3")
	assert(StoryRules.chapterStart("GEN", 99) == nil, "no such chapter")
end)

print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then
	error("tests failed")
end
