--!strict
-- Speech nobody else can follow (GEN 11:7). It is made of plain shapes, not
-- letters, so it imitates no real language or people. Each family has a few
-- shapes of its own. Pure. Gameplay addition.

local Babel = {}

local SHAPES = { "▲", "▼", "◆", "◇", "●", "○", "■", "□", "△", "▽", "◎", "★", "☆", "▶", "◀" }
Babel.SHAPES = SHAPES

function Babel.say(text: string, tongue: number): string
	local words, n = {}, math.floor(tongue * 7)
	for word in string.gmatch(text, "%S+") do
		local made = ""
		for i = 1, math.clamp(math.ceil(#word * 0.6), 1, 5) do
			n = (n * 31 + #word * 7 + i) % 9973
			made ..= SHAPES[(math.floor(tongue) * 3 + n % 5) % #SHAPES + 1]
		end
		table.insert(words, made)
	end
	return table.concat(words, " ")
end

return Babel
