--!strict
-- What a player may choose about their own character, and what each choice
-- looks like. Clothing follows the carvings of Lachish (701 BC) and cloth found
-- at Timna; sources and labels are in STYLE_SAMPLE.md. Pure data and rules.

local Looks = {}

export type Look = { figure: string, beard: string, skin: string, tunic: string, mantle: string, band: string }
export type Option = { id: string, name: string, color: string? } -- color is a palette key
export type Row = { id: string, name: string, options: { Option }, only: string? }

local SKIN: { Option } = {}
for i = 1, 8 do
	SKIN[i] = { id = "tone" .. i, name = "Tone " .. i, color = "skin" .. i }
end

-- Colours of sheep's wool, and of wool dyed with plants. True purple is left
-- out: it came from sea snails and was a rare luxury, not a villager's cloth.
local CLOTH: { Option } = {
	{ id = "undyed", name = "Undyed wool", color = "cloth" },
	{ id = "tan", name = "Tan wool", color = "woolTan" },
	{ id = "brown", name = "Brown wool", color = "wool" },
	{ id = "dark", name = "Dark wool", color = "woolDark" },
	{ id = "red", name = "Madder red", color = "red" },
	{ id = "paleRed", name = "Pale madder", color = "redPale" },
	{ id = "blue", name = "Plant blue", color = "indigo" },
	{ id = "paleBlue", name = "Pale blue", color = "bluePale" },
	{ id = "yellow", name = "Yellow", color = "yellow" },
}

-- "only" shows a row for one figure.
Looks.ROWS = {
	{ id = "figure", name = "You are", options = { { id = "man", name = "Man" }, { id = "woman", name = "Woman" } } },
	{ id = "beard", name = "Beard", only = "man", options = { { id = "short", name = "Short" }, { id = "none", name = "None" } } },
	{ id = "skin", name = "Skin", options = SKIN },
	{ id = "tunic", name = "Tunic", options = CLOTH },
	{ id = "mantle", name = "Mantle", options = CLOTH },
	{ id = "band", name = "Woven bands", options = CLOTH },
} :: { Row }

Looks.DEFAULT = { figure = "man", beard = "short", skin = "tone4", tunic = "undyed", mantle = "red", band = "blue" } :: Look

function Looks.option(rowId: string, id: any): Option?
	for _, row in Looks.ROWS do
		if row.id == rowId then
			for _, option in row.options do
				if option.id == id then
					return option
				end
			end
		end
	end
	return nil
end

-- A look with only known choices: anything missing or unknown becomes the
-- usual one. Nil when it is not a look at all. Used on saves and on what a
-- player's computer sends, which may be anything.
function Looks.clean(raw: any): Look?
	if type(raw) ~= "table" then
		return nil
	end
	local look: any = {}
	for _, row in Looks.ROWS do
		look[row.id] = if Looks.option(row.id, raw[row.id]) then raw[row.id] else (Looks.DEFAULT :: any)[row.id]
	end
	return look
end

-- The palette key for one part of a look, such as "mantle".
function Looks.color(look: Look, rowId: string): string
	local option = Looks.option(rowId, (look :: any)[rowId])
	return assert(option and option.color, rowId .. " has no colour")
end

return Looks
