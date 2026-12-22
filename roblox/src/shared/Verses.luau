--!strict
-- The one way the game reads scripture. Everything else holds only a reference
-- such as "GEN 1:1"; the words always come from the verse data, whole and
-- unchanged. To use another translation, change the two lines marked below.
-- Pure, so it can be tested outside Studio.

local KJV = require("./Scripture/KJV") -- the translation in use
local NAME = "King James Version" -- and its name

export type Place = { book: string, chapter: number, verse: number }

-- The books of the Bible, in order.
local BOOKS: { [string]: { name: string, order: number } } = {
	GEN = { name = "Genesis", order = 1 },
	EXO = { name = "Exodus", order = 2 },
	LEV = { name = "Leviticus", order = 3 },
	NUM = { name = "Numbers", order = 4 },
	DEU = { name = "Deuteronomy", order = 5 },
	JOS = { name = "Joshua", order = 6 },
	JDG = { name = "Judges", order = 7 },
	RUT = { name = "Ruth", order = 8 },
	["1SA"] = { name = "1 Samuel", order = 9 },
	["2SA"] = { name = "2 Samuel", order = 10 },
	["1KI"] = { name = "1 Kings", order = 11 },
	["2KI"] = { name = "2 Kings", order = 12 },
	["1CH"] = { name = "1 Chronicles", order = 13 },
	["2CH"] = { name = "2 Chronicles", order = 14 },
	EZR = { name = "Ezra", order = 15 },
	NEH = { name = "Nehemiah", order = 16 },
	EST = { name = "Esther", order = 17 },
	JOB = { name = "Job", order = 18 },
	PSA = { name = "Psalms", order = 19 },
	PRO = { name = "Proverbs", order = 20 },
	ECC = { name = "Ecclesiastes", order = 21 },
	SNG = { name = "Song of Solomon", order = 22 },
	ISA = { name = "Isaiah", order = 23 },
	JER = { name = "Jeremiah", order = 24 },
	LAM = { name = "Lamentations", order = 25 },
	EZK = { name = "Ezekiel", order = 26 },
	DAN = { name = "Daniel", order = 27 },
	HOS = { name = "Hosea", order = 28 },
	JOL = { name = "Joel", order = 29 },
	AMO = { name = "Amos", order = 30 },
	OBA = { name = "Obadiah", order = 31 },
	JON = { name = "Jonah", order = 32 },
	MIC = { name = "Micah", order = 33 },
	NAM = { name = "Nahum", order = 34 },
	HAB = { name = "Habakkuk", order = 35 },
	ZEP = { name = "Zephaniah", order = 36 },
	HAG = { name = "Haggai", order = 37 },
	ZEC = { name = "Zechariah", order = 38 },
	MAL = { name = "Malachi", order = 39 },
	MAT = { name = "Matthew", order = 40 },
	MRK = { name = "Mark", order = 41 },
	LUK = { name = "Luke", order = 42 },
	JHN = { name = "John", order = 43 },
	ACT = { name = "Acts", order = 44 },
	ROM = { name = "Romans", order = 45 },
	["1CO"] = { name = "1 Corinthians", order = 46 },
	["2CO"] = { name = "2 Corinthians", order = 47 },
	GAL = { name = "Galatians", order = 48 },
	EPH = { name = "Ephesians", order = 49 },
	PHP = { name = "Philippians", order = 50 },
	COL = { name = "Colossians", order = 51 },
	["1TH"] = { name = "1 Thessalonians", order = 52 },
	["2TH"] = { name = "2 Thessalonians", order = 53 },
	["1TI"] = { name = "1 Timothy", order = 54 },
	["2TI"] = { name = "2 Timothy", order = 55 },
	TIT = { name = "Titus", order = 56 },
	PHM = { name = "Philemon", order = 57 },
	HEB = { name = "Hebrews", order = 58 },
	JAS = { name = "James", order = 59 },
	["1PE"] = { name = "1 Peter", order = 60 },
	["2PE"] = { name = "2 Peter", order = 61 },
	["1JN"] = { name = "1 John", order = 62 },
	["2JN"] = { name = "2 John", order = 63 },
	["3JN"] = { name = "3 John", order = 64 },
	JUD = { name = "Jude", order = 65 },
	REV = { name = "Revelation", order = 66 },
}

local Verses = {}
Verses.translation = NAME

local function parse(ref: any): Place?
	if type(ref) ~= "string" then
		return nil
	end
	local book, chapter, verse = string.match(ref, "^(%w+) ([1-9]%d*):([1-9]%d*)$")
	if not book or not BOOKS[book] then
		return nil
	end
	return { book = book, chapter = tonumber(chapter) :: number, verse = tonumber(verse) :: number }
end
Verses.parse = parse

-- A verse's words, or nil when the data does not have it.
function Verses.find(ref: any): string?
	return if type(ref) == "string" then KJV[ref] else nil
end

-- Verses cut into their phrases, at each comma, colon and semicolon, so that they
-- can be put back in order (DEU 6:7, "thou shalt teach them diligently"). Joined
-- again with spaces they are the verses, unchanged. A very short phrase stays with
-- the next one.
function Verses.phrases(refs: { string }): { string }
	local list = {}
	for _, ref in refs do
		local start = ""
		for word in string.gmatch(assert(Verses.find(ref), ref), "%S+") do
			start = if start == "" then word else start .. " " .. word
			if string.find(word, "[,:;%.]$") and string.find(start, " ") then
				table.insert(list, start)
				start = ""
			end
		end
		if start ~= "" then
			table.insert(list, start)
		end
	end
	return list
end
-- The same mixed order every time, never the right one.
function Verses.mixed(count: number): { number }
	local list = {}
	for k = 1, count do
		table.insert(list, if k % 2 == 0 then 1 else #list + 1, k)
	end
	return list
end

-- How a reference is shown to players: "Genesis 1:1".
function Verses.cite(ref: string): string
	local at = assert(parse(ref), "bad reference " .. tostring(ref))
	return BOOKS[at.book].name .. " " .. at.chapter .. ":" .. at.verse
end

function Verses.before(a: string, b: string): boolean
	local x, y = parse(a) :: Place, parse(b) :: Place
	if x.book ~= y.book then
		return BOOKS[x.book].order < BOOKS[y.book].order
	elseif x.chapter ~= y.chapter then
		return x.chapter < y.chapter
	end
	return x.verse < y.verse
end

-- The references in a set, in Bible order.
-- Each reference is read once into a number, so a long list sorts quickly.
function Verses.sorted(set: { [string]: any }): { string }
	local refs, keys = {}, {}
	for ref in set do
		local at = parse(ref) :: Place
		table.insert(refs, ref)
		keys[ref] = (BOOKS[at.book].order * 1000 + at.chapter) * 1000 + at.verse
	end
	table.sort(refs, function(a: string, b: string): boolean
		return keys[a] < keys[b]
	end)
	return refs
end

local all = Verses.sorted(KJV)

-- Every reference from one verse to another. An error if either is missing.
function Verses.passage(from: string, to: string): { string }
	local first, last = table.find(all, from), table.find(all, to)
	assert(first and last and first <= last, "no such passage " .. from .. " to " .. to)
	return table.move(all, first, last, 1, {})
end

-- Checks verse data: real references, no gaps between the first and last verse
-- of a chapter that is here, and clean text. (The data holds only what the
-- episodes use, so a chapter may begin late. "leftOut" names verses left out on
-- purpose.) Returns a list of problems.
function Verses.problems(texts: { [string]: string }, leftOut: { [string]: boolean }?): { string }
	local problems, lowest, highest = {}, {}, {}
	for ref, text in texts do
		local at = parse(ref)
		if not at then
			table.insert(problems, "bad reference " .. tostring(ref))
			continue
		end
		local chapter = at.book .. " " .. at.chapter
		highest[chapter] = math.max(highest[chapter] or 0, at.verse)
		lowest[chapter] = math.min(lowest[chapter] or math.huge, at.verse)
		if text == "" or string.find(text, "^%s") or string.find(text, "%s$") or string.find(text, "%s%s") or string.find(text, "[<>%[%]{}\n]") then
			table.insert(problems, ref .. ": stray spaces or marks")
		end
	end
	for chapter, last in highest do
		for verse = lowest[chapter], last do
			if not texts[chapter .. ":" .. verse] and not (leftOut and leftOut[chapter .. ":" .. verse]) then
				table.insert(problems, "missing " .. chapter .. ":" .. verse)
			end
		end
	end
	return problems
end

-- Scripture typed into ordinary text --------------------------------------
-- Any run of this many words that matches a verse counts as quoting it.
local RUN = 6
-- Long names are not quotations.
local LONG_NAMES = { "tree of knowledge of good and evil", "tree of the knowledge of good and evil" }

local function wordsOf(text: string): { string }
	local words = {}
	local plain = string.gsub(string.gsub(string.lower(text), "’", ""), "'", "")
	for i, name in LONG_NAMES do
		plain = string.gsub(plain, name, "longname" .. i)
	end
	for word in string.gmatch(plain, "%w+") do
		table.insert(words, word)
	end
	return words
end

local runs: { [string]: { string } }? = nil
local function index(): { [string]: { string } }
	local made = {}
	for _, ref in all do
		local words = wordsOf(KJV[ref])
		for i = 1, #words - RUN + 1 do
			local run = table.concat(words, " ", i, i + RUN - 1)
			made[run] = made[run] or {}
			table.insert(made[run], ref)
		end
	end
	return made
end

-- The references a text gives, such as "GEN 3:8" or "Genesis 1:26-30".
local function cited(text: string): { [string]: boolean }
	local found = {}
	for book, chapter, first, rest in string.gmatch(text, "(%d? ?%a+) (%d+):(%d+)(%-?%d*)") do
		local said = string.upper((string.gsub(book, " ", "")))
		for id, info in BOOKS do
			local name = string.upper((string.gsub(info.name, " ", "")))
			-- "RUT 1:16", "Ruth 1:16", "1 Samuel 17:45", "1SA 17:45", or "Gen 1:1"
			if said == id or said == name or (#said >= 3 and string.find(name, "^%a") ~= nil and string.sub(said, 1, 3) == string.sub(name, 1, 3) and string.sub(name, 1, #said) == said) then
				local last = tonumber((string.gsub(rest, "%-", ""))) or tonumber(first) :: number
				for verse = tonumber(first) :: number, math.min(last, 200) do
					found[id .. " " .. chapter .. ":" .. verse] = true
				end
			end
		end
	end
	return found
end

-- The verse a text quotes without giving its reference, or nil when all is well.
-- "also" holds references given beside the text rather than in it.
function Verses.uncited(text: string, also: { string }?): string?
	runs = runs or index()
	local given, words = cited(text), wordsOf(text)
	for _, ref in also or {} do
		given[ref] = true
	end
	for i = 1, #words - RUN + 1 do
		local from = (runs :: any)[table.concat(words, " ", i, i + RUN - 1)]
		if from then
			local ok = false
			for _, ref in from do
				ok = ok or given[ref] == true
			end
			if not ok then
				return from[1]
			end
		end
	end
	return nil
end

-- Some of a verse's own words, counted from 1, without the stop at their end.
function Verses.words(ref: string, from: number, to: number): string
	local picked, n = {}, 0
	for word in string.gmatch(Verses.find(ref) :: string, "%S+") do
		n += 1
		if n >= from and n <= to then
			table.insert(picked, word)
		end
	end
	return (string.gsub(table.concat(picked, " "), "%p$", ""))
end

return Verses
