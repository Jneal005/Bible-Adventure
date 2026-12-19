--!strict
-- The accuracy rules of BIBLICAL_ACCURACY.md, as checks. The tests run them on
-- everything the game can say, and fail on any line without a label or source.
-- Pure, so it can be tested outside Studio.

local Verses = require("./Verses")

local Rules = {}

Rules.LABELS = {
	["Scripture"] = true,
	["Historical context"] = true,
	["Creative reconstruction"] = true,
	["Gameplay addition"] = true,
}
local REFLECTION = "Reflection" -- the closing words of an episode, and nothing else

-- What is wrong with one line, or nil. A line is either scripture (a ref and no
-- words) or ordinary text with another label.
function Rules.line(line: any): string?
	if line.label == "Scripture" then
		if line.text ~= nil then
			return "scripture must come from the verse data, not be typed"
		elseif not Verses.find(line.ref) then
			return "no such verse " .. tostring(line.ref)
		end
		return nil
	elseif not Rules.LABELS[line.label] then
		return "unknown label " .. tostring(line.label)
	elseif type(line.text) ~= "string" or line.text == "" then
		return "no text"
	elseif line.ref then
		return "only scripture has a ref"
	end
	local quoted = Verses.uncited(line.text)
	return if quoted then "quotes " .. quoted .. " without saying so" else nil
end

-- Checks one episode. Returns a list of problems; empty means it is good.
function Rules.episode(episode: any): { string }
	local problems = {}
	local function check(where: string, problem: string?)
		if problem then
			table.insert(problems, episode.id .. " " .. where .. ": " .. problem)
		end
	end
	check("playerRole", Rules.line(episode.playerRole))
	check("howGodIsShown", Rules.line(episode.howGodIsShown))
	local last: string? = nil
	for _, scene in episode.scenes do
		for i, beat in scene.beats do
			local where = scene.id .. " beat " .. i
			if beat.type == "scripture" then
				for _, ref in beat.verses or { beat.ref or false } do -- one verse, or a passage
					local problem = Rules.line({ label = "Scripture", ref = ref, text = beat.text })
					check(where, problem)
					if not problem then
						if last and not Verses.before(last, ref) then
							check(where, ref .. " is out of order")
						end
						last = ref
					end
				end
			else
				check(where, Rules.line(beat))
				if beat.label == "Scripture" then
					check(where, "only scripture beats may be labelled Scripture")
				end
			end
		end
	end
	local closing = episode.reflection
	if not closing or closing.label ~= REFLECTION or type(closing.text) ~= "string" or closing.text == "" then
		check("reflection", "missing")
	else
		if type(closing.refs) ~= "table" or #closing.refs == 0 then
			check("reflection", "rests on no verse")
		end
		for _, ref in closing.refs or {} do
			if not Verses.find(ref) then
				check("reflection", "no such verse " .. tostring(ref))
			end
		end
		local quoted = Verses.uncited(closing.text, closing.refs)
		check("reflection", if quoted then "quotes " .. quoted .. " without saying so" else nil)
	end
	return problems
end

return Rules
