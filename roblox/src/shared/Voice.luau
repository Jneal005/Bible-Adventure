--!strict
-- Reading aloud (Gameplay addition): Roblox's own free text-to-speech voices read
-- the words in the story windows, for anybody who turns it on. Off at first. One
-- button goes round: off, then each voice, then off again. Pure, so tests can
-- check it; the sound itself is made in client/Narrate.

local Voice = {}

-- Roblox's English voices (AudioTextToSpeech.VoiceId). A woman's voice first.
Voice.VOICES = {
	{ id = "2", name = "British woman" },
	{ id = "1", name = "British man" },
	{ id = "4", name = "American woman" },
	{ id = "3", name = "American man" },
	{ id = "8", name = "Australian woman" },
	{ id = "7", name = "Australian man" },
}
Voice.LIMIT = 300 -- characters Roblox reads at a time

export type Choice = { on: boolean, id: string }

function Voice.off(): Choice
	return { on = false, id = Voice.VOICES[1].id }
end

local function known(id: any): boolean
	for _, voice in Voice.VOICES do
		if voice.id == id then
			return true
		end
	end
	return false
end

-- A saved or sent choice, made safe: anything odd is "off".
function Voice.clean(raw: any): Choice
	if type(raw) ~= "table" or not known(raw.id) then
		return Voice.off()
	end
	return { on = raw.on == true, id = raw.id }
end

-- What one press of the voice button gives: off, each voice in turn, off.
function Voice.next(choice: Choice): Choice
	if not choice.on then
		return { on = true, id = Voice.VOICES[1].id }
	end
	for i, voice in Voice.VOICES do
		if voice.id == choice.id then
			local after = Voice.VOICES[i + 1]
			return if after then { on = true, id = after.id } else { on = false, id = Voice.VOICES[1].id }
		end
	end
	return Voice.off()
end

function Voice.name(choice: Choice): string
	if choice.on then
		for _, voice in Voice.VOICES do
			if voice.id == choice.id then
				return voice.name
			end
		end
	end
	return "Off"
end

-- "Numbers 22:31, King James Version" is read "Numbers 22, verse 31"; lists of
-- several places, and anything that is not a place in the Bible, are not read.
function Voice.citation(text: string?): string?
	if not text then
		return nil
	end
	local book, chapter, verse = string.match(text, "^(%d? ?[%a ]-) (%d+):(%d+)")
	if not book or string.find(text, ";") or string.find(text, "Read again") then
		return nil
	end
	local last = string.match(text, "^[^,]-%d+:%d+%-(%d+)")
	return book .. " " .. chapter .. (if last then ", verses " .. verse .. " to " .. last else ", verse " .. verse)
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
