--!strict
-- The same flat colour palette as the browser build (src/world/palette.ts),
-- so the Roblox pilot keeps the clean look J approved (ART_DIRECTION.md).

local Palette = {
	sky = "#9fd3f5",
	ground = "#efd9a7", -- warm sand
	stone = "#d9cbb3", -- pale limestone
	brick = "#c98a5b", -- sun-dried mud brick
	wood = "#8a5a36",
	leaf = "#8fb35a", -- olive green
	outline = "#4a3424", -- warm dark brown, never pure black
	cloth = "#f3ead6", -- undyed wool
	red = "#b9473a", -- madder
	indigo = "#3f5f9a",
	skin = "#b07a52",
	leather = "#6e4a2e",
}

export type PaletteKey = string

-- Hex "#rrggbb" to 0-255 channels. Pure, so it can be tested outside Studio.
function Palette.rgb(key: string): (number, number, number)
	local hex = (Palette :: any)[key]
	assert(type(hex) == "string", "unknown palette key: " .. tostring(key))
	local r = tonumber(string.sub(hex, 2, 3), 16)
	local g = tonumber(string.sub(hex, 4, 5), 16)
	local b = tonumber(string.sub(hex, 6, 7), 16)
	assert(r and g and b, "bad hex: " .. hex)
	return r :: number, g :: number, b :: number
end

return Palette
