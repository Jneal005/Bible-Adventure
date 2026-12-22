--!strict
-- Reading aloud (Gameplay addition): Roblox's own free text-to-speech voice reads
-- the words in the story windows, for anybody who turns it on. Off at first. The
-- Narration menu (client/Voice.client) turns it on or off and picks the voice and
-- the speed. Pure, so tests can check it; the sound is made in client/Narrate.

local Voice = {}

-- Roblox's voices (AudioTextToSpeech.VoiceId). Only the British woman is kept:
-- J found the others too machine-like. Add one here to offer it in the menu.
Voice.VOICES = {
	{ id = "2", name = "British woman" },
}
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

local function find(list: { any }, id: any): any
	for _, one in list do
		if one.id == id then
			return one
		end
	end
	return nil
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
