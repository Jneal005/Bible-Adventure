--!strict
-- A player's own notes on verses, kept in their journal. Only they see them, and
-- Roblox's text filter checks every one (see Notes.server). Pure.

local Rules = {}

Rules.MAX = 200 -- letters in one note

-- A tidy note, or nil when it is not text at all. An empty note removes it.
function Rules.clean(raw: any): string?
	if type(raw) ~= "string" or #raw > Rules.MAX * 8 or not utf8.len(raw) then
		return nil
	end
	local text = string.gsub(raw, "%c+", " ")
	text = string.gsub(string.gsub(text, "^%s+", ""), "%s+$", "")
	local length = utf8.len(text) :: number
	if length > Rules.MAX then
		text = string.sub(text, 1, (utf8.offset(text, Rules.MAX + 1) :: number) - 1)
	end
	return text
end

return Rules
