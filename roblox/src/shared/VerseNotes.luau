--!strict
-- What the journal can show under a verse: links to verses that share the same
-- words, and short notes on history or nature. Notes are never scripture, each
-- has a source, and none takes a side where Christians disagree.

export type Link = { a: string, b: string, words: string } -- both verses hold these words
export type Note = { ref: string, label: string, text: string, source: string }

local Notes = {}

-- The ten commandments are shown on stone-coloured pages. They are not numbered,
-- and it is not said which stood on which table: Christians divide them differently,
-- and the verses do not tell.
function Notes.stone(ref: string): boolean
	local verse = tonumber(string.match(ref, "^EXO 20:(%d+)$"))
	return verse ~= nil and verse >= 2 and verse <= 17
end

Notes.LINKS = {
	{ a = "GEN 2:7", b = "GEN 3:19", words = "dust" },
	{ a = "GEN 2:9", b = "GEN 3:22", words = "tree of life" },
	{ a = "GEN 2:17", b = "GEN 3:3", words = "eat of it" },
	{ a = "GEN 2:17", b = "GEN 3:17", words = "eat of it" },
} :: { Link }

Notes.NOTES = {
	{
		ref = "GEN 3:7",
		label = "Historical context",
		text = "The common fig has broad, rough leaves, about the size of a hand.",
		source = "L. J. Musselman, Old Dominion University Bible plants pages",
	},
	{
		ref = "GEN 3:18",
		label = "Historical context",
		text = "Thorny burnet and spiny thistles are common in the hill country of the Near East.",
		source = "M. Zohary, Plants of the Bible (Cambridge University Press, 1982)",
	},
} :: { Note }

-- The verses linked to this one.
function Notes.linked(ref: string): { string }
	local refs = {}
	for _, link in Notes.LINKS do
		if link.a == ref then
			table.insert(refs, link.b)
		elseif link.b == ref then
			table.insert(refs, link.a)
		end
	end
	return refs
end

function Notes.about(ref: string): { Note }
	local notes = {}
	for _, note in Notes.NOTES do
		if note.ref == ref then
			table.insert(notes, note)
		end
	end
	return notes
end

return Notes
