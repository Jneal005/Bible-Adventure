--!strict
-- Which of Roblox's own built-in surfaces each palette colour uses. Anything not listed stays smooth, such as skin and eyes.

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
	cloth = "Fabric",
	red = "Fabric",
	indigo = "Fabric",
	indigoLight = "Fabric",
	wool = "Fabric",
	woolTan = "Fabric",
	woolDark = "Fabric",
	redPale = "Fabric",
	bluePale = "Fabric",
	yellow = "Fabric",
	woolLight = "Fabric",
	leather = "Leather",
	soil = "Ground",
	soilWet = "Ground",
	coat = "Fabric",
	coatLight = "Fabric",
	timber = "Wood",
	timberDark = "Wood",
	hull = "Wood",
	brickWet = "Ground",
	brickFired = "Sandstone",
	brickDark = "Sandstone",
	roofTan = "Ground",
}

return Materials
