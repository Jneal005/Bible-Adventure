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
	-- Phase 3 style sample
	plaster = "#e8cf9f", -- mud plaster
	straw = "#c9a75c", -- branches and reeds under the roof mud
	shade = "#4d3628", -- inside a doorway
	stoneDark = "#bfae93",
	bark = "#9c7b5a",
	barkDark = "#7f6146",
	leafLight = "#b3c77b",
	leafDark = "#6f9149",
	grass = "#a9b865", -- half-dry grass
	grassLight = "#c6cc82",
	fruit = "#4c4a3c", -- ripe olives
	hair = "#4a3226",
	hairLight = "#5d4030",
	lip = "#9a5a48",
	white = "#fffaf0",
	wool = "#8a6a4c", -- undyed wool from a dark sheep
	woolLight = "#a3825f",
	-- Players' own choices (Looks)
	skin1 = "#f0cfae",
	skin2 = "#e0b48c",
	skin3 = "#c99669",
	skin4 = "#b07a52",
	skin5 = "#96633f",
	skin6 = "#7a4c2e",
	skin7 = "#5c3822",
	skin8 = "#43291b",
	woolTan = "#cdb084",
	woolDark = "#574438",
	redPale = "#cf8a72",
	bluePale = "#8ba6c9",
	yellow = "#d8ab4e",
	indigoLight = "#5577b5",
	-- The Garden of Eden
	lawn = "#86b24c",
	lawnDeep = "#7fae4e", -- under the trees and on the hills
	river = "#5fb3c9",
	riverBed = "#cdb787",
	figLeaf = "#6f9f4a",
	palmLeaf = "#86b04a",
	carobLeaf = "#4f7f45",
	vineLeaf = "#93b94f",
	almondLeaf = "#a6c76b",
	figFruit = "#6b4a78",
	pomegranateFruit = "#cc4a3c",
	dateFruit = "#b5682e",
	almondFruit = "#c7b377",
	carobFruit = "#5f3d2a",
	grapeFruit = "#7a4f94",
	lifeLeaf = "#a9cf5a", -- the two trees in the midst
	lifeLeafLight = "#d3e58a",
	lifeFruit = "#f0c04f",
	knowLeaf = "#4e9a86",
	knowLeafLight = "#86c4ac",
	knowFruit = "#e79a8c",
	reed = "#8fa552",
	ox = "#7a4a30",
	soil = "#a87d50",
	soilWet = "#74503a",
	willowLeaf = "#a9c069",
	poplarLeaf = "#8fb08a",
	oxDark = "#553322",
	horn = "#d8c9a6",
	hoof = "#3d2f27",
	gazelle = "#cf9f66",
	lion = "#dba651",
	mane = "#9a5d2c",
	leopard = "#e3b565",
	fox = "#cc7740",
	hare = "#b79a78",
	shell = "#8c7442",
	shellLight = "#b49a5c",
	tortoise = "#a3a05e",
	dove = "#c9c3c6",
	doveDark = "#a39aa6",
	beak = "#d9683f",
	-- Genesis 3
	serpent = "#5d7a45",
	serpentLight = "#cdb862",
	coat = "#94694a", -- skins with the wool on
	coatLight = "#c9a57c",
	dry = "#c9ab78", -- the ground outside the garden
	clod = "#b08d60",
	clodDark = "#9d7c53",
	thorn = "#84864f",
	thornLight = "#a9a566",
	thistle = "#9468a8",
	-- Genesis 1
	abyss = "#0d1622", -- "darkness was upon the face of the deep"
	sea = "#3f93b5",
	-- Practice ground
	water = "#6fa9b8",
	wolf = "#7d7a78",
	wolfLight = "#b9b2a8",
	boar = "#6b4f3f",
	bear = "#7a5236",
	nightCloud = "#5a6a8c",
	nightAir = "#2c3858",
	whale = "#4d6f8f",
	whaleLight = "#c3d3dc",
	fish = "#e08a4f",
	glory = "#fff1c4", -- light too bright to see into
	flame = "#ff9b3c",
	flameLight = "#ffd772",
	pitch = "#040406",
	sand = "#dcbf8c",
	bloodRed = "#8e2a22",
	flameDeep = "#e8560f", -- for fire that shines by itself, which looks paler on the screen
	flameGlow = "#f08a1c",
	-- Genesis 4-11
	timber = "#b58353",
	timberDark = "#93663c",
	gold = "#e6b53c",
	brass = "#b8823a", -- "the brasen altar", "two pillars of brass" (1KI 7:15, 8:64)
	hairRed = "#8f4526", -- Esau, "red, all over like an hairy garment" (GEN 25:25)
	camel = "#c99a62",
	camelDark = "#a87a48",
	tent = "#463c35", -- black goat hair, as it looks in the sun
	tentLight = "#5b4d42",
	donkey = "#8f8580",
	donkeyLight = "#d3c9bd",
	pitch = "#3a3231", -- natural tar
	snow = "#f3f7fa",
	snowShade = "#cfdbe8",
	rock = "#a39a8d",
	rockDark = "#857c71",
	rockRed = "#bd8a68", -- the bare mountains of the desert
	rockRedDark = "#9c6d52",
	smoke = "#b3aca3",
	barley = "#d3b457",
	barleyGreen = "#9db552",
	withered = "#a38d62",
	brickWet = "#94704f",
	brickFired = "#bd6a45",
	lurk = "#1d171f", -- the dark shape of GEN 4:7
	storm = "#66727e",
	hull = "#4a3527",
	brickDark = "#a8835b",
	roofTan = "#cfb07f",
	doorBlue = "#3f7fa6",
	riverMud = "#8d7a55", -- the Jordan in flood (JOS 3:15)
	riverMudLight = "#a08c63",
	riverFoam = "#d9cfb4",
	-- Egypt, Genesis 37 onward
	linen = "#f7f1e1",
	linenShade = "#e2d8c0",
	lime = "#f3ead3", -- whitewashed mud brick
	limeShade = "#ddd0b2",
	wig = "#2f2624",
	silver = "#d3d8dc",
	turquoise = "#4aa79b",
	bow1 = "#e0574b",
	bow2 = "#ef9a45",
	bow3 = "#f4d75a",
	bow4 = "#7fbf63",
	bow5 = "#5aa6d6",
	bow6 = "#8a74c4",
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
