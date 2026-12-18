--!strict
-- Which of Roblox's own built-in surfaces each palette colour uses in the style
-- sample. Anything not listed stays smooth, such as skin and eyes.

local Materials: { [string]: string } = {
	ground = "Sand",
	plaster = "Plaster",
	brick = "Sandstone",
	stone = "Limestone",
	stoneDark = "Limestone",
	wood = "Wood",
	bark = "Wood",
	barkDark = "Wood",
	straw = "Grass",
	olive = "Grass",
	oliveLight = "Grass",
	oliveShade = "Grass",
	cloth = "Fabric",
	red = "Fabric",
	indigo = "Fabric",
	indigoLight = "Fabric",
	leather = "Leather",
}

return Materials
