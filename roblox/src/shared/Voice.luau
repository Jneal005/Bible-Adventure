--!strict
-- Reading aloud (Gameplay addition): Roblox's own free text-to-speech voice reads
-- the words in the story windows, for anybody who turns it on. Off at first. The
-- Narration menu (client/Voice.client) turns it on or off and picks the voice and
-- the speed. Pure, so tests can check it; the sound is made in client/Narrate.

local Readings = require("./Readings")

local Voice = {}

local function find(list: { any }, id: any): any
	for _, one in list do
		if one.id == id then
			return one
		end
	end
	return nil
end

-- Roblox's voices (AudioTextToSpeech.VoiceId). Only the British woman is kept:
-- J found the others too machine-like. Add one here to offer it in the menu.
Voice.SPOKEN = {
	{ id = "2", name = "British woman", about = "Reads everything" },
}
-- People reading the KJV aloud (Readings, from LibriVox). A reader is offered
-- once at least one of their recordings has been uploaded. Where a reader has
-- not recorded every verse of a passage, the whole passage is read by the
-- FALLBACK reader, so the voice never changes in the middle; failing that, by
-- the British woman. Words added by the game are always read by her.
Voice.READERS = {
	{ id = "michael-armenta", name = "Michael Armenta", about = "Reads Genesis 1-3" },
	{ id = "joy-chan", name = "Joy Chan", about = "Reads Joshua to 1 Chronicles" },
	{ id = "susan-denney", name = "Susan Denney", about = "Reads Luke" },
}
Voice.FALLBACK = "michael-armenta"

local function uploaded(reader: string): boolean
	local verses = Readings.VERSES[reader]
	if not verses then
		return false
	end
	local files = {}
	for _, clip in verses do
		files[clip[1]] = true
	end
	for file in files do
		if (Readings.ASSETS[file] or "") ~= "" then
			return true
		end
	end
	return false
end

-- What can be chosen: readers with recordings first, then Roblox's voice.
-- LIBRARY is every voice the menu lists, those not yet ready marked "Coming soon".
Voice.VOICES = {}
Voice.LIBRARY = {}
for _, reader in Voice.READERS do
	local ready = uploaded(reader.id)
	local entry = { id = reader.id, name = reader.name, about = reader.about, reader = true, ready = ready }
	if ready then
		table.insert(Voice.VOICES, entry)
	end
	table.insert(Voice.LIBRARY, entry)
end
for _, voice in Voice.SPOKEN do
	table.insert(Voice.VOICES, voice)
	table.insert(Voice.LIBRARY, { id = voice.id, name = voice.name, about = voice.about, ready = true })
end

-- Whether an id is one of Roblox's own voices (not a reader).
function Voice.spoken(id: string): boolean
	return find(Voice.SPOKEN, id) ~= nil
end

export type Clip = { asset: string, from: number, to: number }

-- The recordings to play for a passage (its verses in order), or nil when the
-- built-in voice must read it: the chosen reader if they have every verse,
-- else the fallback reader if they do.
function Voice.clips(id: string, refs: { string }): ({ Clip }?, string?)
	if #refs == 0 then
		return nil, nil
	end
	for _, reader in { id, Voice.FALLBACK } do
		local verses = Readings.VERSES[reader]
		if verses then
			local list: { Clip } = {}
			for _, ref in refs do
				local clip = verses[ref]
				local asset = clip and Readings.ASSETS[clip[1]] or ""
				if asset == "" then
					list = {}
					break
				end
				table.insert(list, { asset = "rbxassetid://" .. asset, from = clip[2], to = clip[3] })
			end
			if #list == #refs then
				return list, reader
			end
		end
	end
	return nil, nil
end
Voice.NORMAL = "normal"
Voice.SPEEDS = {
	{ id = "slow", name = "Slow", rate = 0.8 },
	{ id = "normal", name = "Normal", rate = 1 }, -- what everyone starts with
	{ id = "fast", name = "Fast", rate = 1.2 },
	{ id = "faster", name = "Faster", rate = 1.4 },
}
Voice.LIMIT = 300 -- characters Roblox reads at a time

export type Choice = { on: boolean, id: string, speed: string }

function Voice.off(): Choice
	return { on = false, id = Voice.VOICES[1].id, speed = Voice.NORMAL }
end

-- A saved or sent choice, made safe. A voice no longer offered becomes the first
-- one, so someone who had reading on still hears it; anything odd is "off".
function Voice.clean(raw: any): Choice
	if type(raw) ~= "table" then
		return Voice.off()
	end
	return {
		on = raw.on == true,
		id = if find(Voice.VOICES, raw.id) then raw.id else Voice.VOICES[1].id,
		speed = if find(Voice.SPEEDS, raw.speed) then raw.speed else Voice.NORMAL,
	}
end

function Voice.name(choice: Choice): string
	return if choice.on then find(Voice.VOICES, choice.id).name else "Off"
end

function Voice.rate(choice: Choice): number
	return find(Voice.SPEEDS, choice.speed).rate
end

-- Only the start of a new chapter is read aloud, as "Numbers, chapter 22", before
-- its words; a verse from the chapter already being read gets no heading (J asked
-- not to hear the place after every verse). The place still shows on screen.
-- Gives what to say (or nil) and the chapter to remember. Lists of several
-- places, and anything that is not a place in the Bible, are not read.
function Voice.heading(text: string?, last: string?): (string?, string?)
	if not text or string.find(text, ";") or string.find(text, "Read again") then
		return nil, last
	end
	local book, chapter = string.match(text, "^(%d? ?[%a ]-) (%d+):%d+")
	if not book then
		return nil, last
	end
	local here = book .. " " .. chapter
	if here == last then
		return nil, last
	end
	return book .. ", chapter " .. chapter, here
end

-- The words as they are to be heard: no markup, no button names in braces, and
-- in pieces no longer than Roblox reads at once, cut where a sentence ends if it
-- can, else at a comma or a space. Nothing is added to the words or taken out.
function Voice.pieces(text: string): { string }
	local plain = string.gsub(text, "<[^>]->", "")
	plain = string.gsub(plain, "[{}]", "")
	plain = string.gsub(plain, "%s+", " ")
	plain = string.match(plain, "^%s*(.-)%s*$") :: string
	local out = {}
	while #plain > Voice.LIMIT do
		local cut = 0
		for _, marks in { "[%.%?!]", "[;:]", ",", " " } do
			local at = 1
			while true do
				local found = string.find(plain, marks, at)
				if not found or found > Voice.LIMIT then
					break
				end
				cut, at = found, found + 1
			end
			if cut > Voice.LIMIT / 3 then
				break
			end
		end
		if cut == 0 then
			cut = Voice.LIMIT
		end
		table.insert(out, (string.match(string.sub(plain, 1, cut), "^%s*(.-)%s*$")))
		plain = string.match(string.sub(plain, cut + 1), "^%s*(.-)$") :: string
	end
	if plain ~= "" then
		table.insert(out, plain)
	end
	return out
end

return Voice
