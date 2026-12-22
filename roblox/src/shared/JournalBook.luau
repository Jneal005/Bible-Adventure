--!strict
-- The journal as a library: the books a player has reached, each book's
-- chapters, and one chapter's verses. Everything is worked out from the list of
-- verses they have met, which is already in Bible order.

local Verses = require("./Verses")

local JournalBook = {}

export type Book = { code: string, name: string, chapters: { number } }

-- "Genesis 1:1" -> "Genesis"; the name players see.
local function bookName(ref: string): string
	return string.match(Verses.cite(ref), "^(.-) %d+:%d+$") :: string
end

-- The books, in Bible order, with the chapters reached in each.
function JournalBook.books(met: { string }): { Book }
	local books: { Book } = {}
	local last: Book? = nil
	for _, ref in met do
		local at = Verses.parse(ref)
		if at then
			if not last or last.code ~= at.book then
				last = { code = at.book, name = bookName(ref), chapters = {} }
				table.insert(books, last :: Book)
			end
			local chapters = (last :: Book).chapters
			if chapters[#chapters] ~= at.chapter then
				table.insert(chapters, at.chapter)
			end
		end
	end
	return books
end

-- The verses met in one chapter, in order.
function JournalBook.chapter(met: { string }, book: string, chapter: number): { string }
	local refs = {}
	for _, ref in met do
		local at = Verses.parse(ref)
		if at and at.book == book and at.chapter == chapter then
			table.insert(refs, ref)
		end
	end
	return refs
end

-- The verses newly met: those in "now" that were not in "before". The newest
-- is the last of them in Bible order, which is where the story has reached.
function JournalBook.newest(before: { string }, now: { string }): string?
	local had = {}
	for _, ref in before do
		had[ref] = true
	end
	local found = nil
	for _, ref in now do
		if not had[ref] then
			found = ref
		end
	end
	return found
end

-- Where to open: the chapter of the latest verse, or of the last one in Bible
-- order when nothing newer is known.
function JournalBook.opening(met: { string }, latest: string?): (string?, number?)
	local ref = if latest and table.find(met, latest) then latest else met[#met]
	local at = ref and Verses.parse(ref)
	if not at then
		return nil, nil
	end
	return at.book, at.chapter
end

return JournalBook
