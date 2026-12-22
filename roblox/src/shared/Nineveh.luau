--!strict
-- "Nineveh, that great city" (JON 1:2, 3:3) by the Tigris: a walled city with a
-- great gate, a palace with carved stone panels, a market street and houses with
-- their beasts (3:7-8), and the hillside "on the east side of the city" (4:5) where
-- Jonah made a booth. Only a corner of the city is drawn. Creative
-- reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Nineveh"
Land.ORIGIN = { 600, 11700 }
Land.GROUND = 116
Land.BLOCKS = 10
Land.GATE = { -40, 0 } -- the west gate
Land.STREET = { { -36, 0 }, { -20, 2 }, { -6, -4 }, { 8, -2 }, { 20, 6 } }
Land.PALACE = { 10, -16 }
Land.HOME = { -8, 10 } -- the player's family's house, with its beasts
Land.EASTGATE = { 32, 4 }
Land.BOOTH = { 56, -6 } -- Jonah's booth on the hillside

Land.PLACES = {
	ningate = { at = { -48, 2 }, face = Land.GATE },
	ninstreet = { at = { -20, 6 }, face = { -6, -4 } },
	ninhome = { at = { -8, 4 }, face = Land.HOME },
	ninhill = { at = { 48, 2 }, face = Land.BOOTH },
	ninover = { at = { 44, -12 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local hill = 5 * smooth((x - 38) / 18)
	local rough = 0.3 * math.sin(x * 0.1) * math.cos(z * 0.12)
	return math.clamp(2 + hill + rough * smooth((x - 30) / 6 + 1), 0.6, 8)
end
function Land.kind(x: number, z: number, height: number): string
	if x > 34 then
		return if height > 5 then "Ground" else "Grass"
	end
	return if math.abs(z) < 4 then "Brick" else "Ground"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
local H = Land.HOME
local function sack(i: number, at: { number }, beast: string): any
	return { id = "ninsack" .. i, group = "sackcloth", at = at, object = beast, action = "Put sackcloth on it", hold = 1, reach = 2.6, sound = "rustle" }
end
Land.SPOTS = {
	sack(1, { H[1] + 4, H[2] + 4.4 }, "The ox"),
	sack(2, { H[1] + 1, H[2] + 6 }, "The sheep"),
	sack(3, { H[1] - 2, H[2] + 4.6 }, "The ass"),
	{ id = "ninsit", group = "fast", at = { H[1], H[2] - 5 }, object = "The street, gone quiet", action = "Sit down with everyone, fasting", hold = 3, reach = 3, sound = "sigh", says = line("No cooking smoke anywhere. Even the beasts are quiet.") },
} :: { any }

Land.SETS = {
	booth = { at = Land.BOOTH, draw = function(kit: any) -- "made him a booth" (4:5)
		for _, c in { { -1.2, -1 }, { 1.2, -1 }, { -1.2, 1 }, { 1.2, 1 } } do
			kit.rod({ c[1], 0, c[2] }, { c[1], 1.8, c[2] }, 0.05, "barkDark")
		end
		kit.add("Block", { 2.8, 0.2, 2.4 }, { 0, 1.9, 0 }, "straw")
	end },
	gourd = { at = Land.BOOTH, draw = function(kit: any) -- the gourd, grown over the booth (4:6)
		for k = 0, 8 do
			local a = k * 0.8
			kit.ball({ 1.4, 0.5, 1.2 }, { math.cos(a) * 1, 2.2 + (k % 3) * 0.2, math.sin(a) * 0.9 }, if k % 2 == 0 then "leaf" else "leafLight")
		end
		kit.rod({ 1.4, 0, 1.2 }, { 1, 2.2, 0.8 }, 0.06, "leaf")
	end },
	withered = { at = Land.BOOTH, draw = function(kit: any) -- "it withered" (4:7)
		for k = 0, 5 do
			local a = k * 1.1
			kit.ball({ 0.8, 0.2, 0.6 }, { math.cos(a) * 1.1, 2.05, math.sin(a) * 0.9 }, "straw")
		end
		kit.rod({ 1.4, 0, 1.2 }, { 1, 2, 0.8 }, 0.05, "barkDark")
	end },
	sackcloth = { at = { 0, 0 }, draw = function(kit: any) -- the city in sackcloth (3:5-6): dark cloths hung at the doors
		for k = 0, 9 do
			kit.add("Block", { 1.4, 1.6, 0.1 }, { -30 + k * 6, 1.8, if k % 2 == 0 then 4.2 else -4.2 }, "woolDark")
		end
	end },
}

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	for k = 0, 17 do -- the great west wall, with its gate
		local z = -50 + k * 6
		if math.abs(z - Land.GATE[2]) > 4 then
			start("WestWall", Land.GATE[1], z, 0.4)
			kit.add("Block", { 4, 9, 6.2 }, { 0, 4.5, 0 }, if k % 2 == 0 then "brickFired" else "clod", { collide = true })
		end
	end
	for _, s in { -1, 1 } do
		start("GateTower", Land.GATE[1], Land.GATE[2] + s * 5, 0.4)
		kit.add("Block", { 6, 12, 3 }, { 0, 6, 0 }, "brickFired", { collide = true })
	end
	for k = 0, 17 do -- the east wall, lower, toward the hill
		local z = -50 + k * 6
		if math.abs(z - Land.EASTGATE[2]) > 4 then
			start("EastWall", Land.EASTGATE[1], z, 0.4)
			kit.add("Block", { 3, 6, 6.2 }, { 0, 3, 0 }, "brickFired", { collide = true })
		end
	end
	start("Palace", Land.PALACE[1], Land.PALACE[2], 0.3)
	kit.add("Block", { 16, 7, 9 }, { 0, 3.5, 0 }, "plaster", { collide = true })
	for k = 0, 4 do -- carved stone panels along its front
		kit.add("Block", { 2.4, 2.2, 0.2 }, { -6 + k * 3, 1.6, 4.6 }, "stone")
		kit.ball({ 0.8, 0.9, 0.12 }, { -6 + k * 3, 1.8, 4.72 }, "stoneDark")
	end
	for _, s in { -1, 1 } do -- great carved beasts at its door, plain shapes only
		kit.add("Block", { 1, 2.4, 2.4 }, { s * 1.8, 1.2, 5.6 }, "stone", { collide = true })
	end
	for k = 0, 13 do -- houses and stalls along the street
		local x, z = -32 + (k % 7) * 8, if k < 7 then 10 else -10
		if math.abs(x - Land.PALACE[1]) > 9 or z > 0 then
			start("Homes" .. k % 3, x, z, 0.2)
			Houses.house(kit, 5, 4, 2.8, if k % 3 == 0 then "red" elseif k % 3 == 1 then "doorBlue" else "bark", 150 + k)
		end
	end
	for k = 0, 5 do -- market awnings
		start("Market", -28 + k * 6, 4.6, 0.1)
		kit.add("Block", { 3.4, 0.1, 2 }, { 0, 2.4, 0 }, if k % 2 == 0 then "red" else "yellow")
		kit.rod({ -1.6, 0, 0.9 }, { -1.6, 2.4, 0.9 }, 0.05, "timberDark")
		kit.rod({ 1.6, 0, 0.9 }, { 1.6, 2.4, 0.9 }, 0.05, "timberDark")
	end
	for i = 0, 11 do -- palms by the river side
		start("Palms" .. i % 3, -60 + (i % 2) * 6, -48 + i * 9, 0.2)
		EdenPlants.draw.palm(kit, 1.1, i + 5)
	end
	for i = 1, 30 do
		local x, z = 36 + i * 7 % 36, -40 + i * 23 % 80
		start(EdenPlants.SOFT, x, z)
		for k = 1, 2 do
			local b = k * 2 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.3, math.sin(b) * 0.2 }, 0.022, "straw", true)
		end
	end
	start("Tigris", -70, 0, 0.6) -- the river, to the west
	kit.add("Block", { 12, 0.2, 120 }, { 0, 0.1, 0 }, "water")
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(250, 0, 0, 150, 18, 4, { "rock", "grass" })

	start("Return", -46, 6)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -78, 0, 1, 120 }, { 76, 0, 1, 120 }, { 0, 56, 156, 1 }, { 0, -56, 156, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
