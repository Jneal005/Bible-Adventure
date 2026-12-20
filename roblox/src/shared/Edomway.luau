--!strict
-- The road "by the way of the Red sea, to compass the land of Edom" (NUM 21:4):
-- red sand, red hills, a worn camp, and the pole Moses set up in it (21:9). The
-- plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Midian = require("./Midian")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Edomway"
Land.ORIGIN = { 2900, 6100 }
Land.GROUND = 100
Land.BLOCKS = 16
local LEVEL = 1.8
Land.POLE = { 0, 0 }
Land.HIGH = 6.4 -- how high the serpent of brass hangs

Land.PLACES = {
	edomroad = { at = { -66, 30 }, face = { -40, 26 } },
	edomcamp = { at = { 12, 16 }, face = { 0, 0 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
function Land.height(x: number, z: number): number
	local dunes = 1.1 * math.sin(x * 0.06 + 1) * math.cos(z * 0.07) + 0.3 * math.sin(x * 0.2 + z * 0.14)
	local open = math.min(smooth((apart(x, z, { 0, 4 }) - 32) / 14), smooth((math.abs(z - 28) - 7) / 8))
	return LEVEL + (dunes + 0.7) * open + 8 * smooth((-z - 44) / 22)
end
function Land.kind(_: number, z: number, height: number): string
	return if z < -46 or height > 5 then "Slate" else "Sand"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
-- The bitten the player can point toward the pole.
Land.BITTEN = { { 9.4, 4 }, { -8.6, 6.4 }, { 5, 11.6 }, { -5, -8 } }
Land.SPOTS = {
	{ id = "serpchild", group = "serphelp", at = { 18.4, 8 }, object = "A small boy, alone on a water jar", action = "Lift him down, and into the cart", hold = 0.8, reach = 3, sound = "rustle", says = line("His arms go round your neck. 'There was one in my bed,' he says."), sends = { cue = "go", id = "smallboy", path = { { 22, 11 } }, pace = 2.4 } },
	{ id = "serpbed", group = "serphelp", at = { -12.6, 16 }, object = "A neighbour's bedding, and something moving in it", action = "Shake it out, at arm's length", hold = 0.8, reach = 3, sound = "rustle", says = line("It drops, and is gone under the tent wall before you can breathe.") },
	{ id = "serpold", group = "serplast", at = { 5, 11.6 }, object = "An old man, down on the sand", action = "Take him under the arms", hold = 1, reach = 3, sound = "groan" },
	{ id = "serpherb", group = "serpbitten", at = { 15.6, 12 }, object = "Herbs, pounded with oil", action = "Put some on the bite", hold = 0.8, reach = 2.4, sound = "rustle", says = line("It smells strong, and it does nothing at all.") },
	{ id = "serpcloth", group = "serpbitten", at = { 9.6, 18.6 }, object = "A strip of clean cloth", action = "Bind the bite", hold = 0.8, reach = 2.4, sound = "rustle", says = line("You tie it tight. The ground goes on moving under you.") },
	{ id = "serpone", group = "serppoint", at = { 9.4, 4 }, object = "A woman, bitten, her eyes shut", action = "Point to the pole: look!", hold = 0.8, reach = 3, says = line("She opens her eyes, and finds it, and breathes in."), sends = { cue = "fall", id = "bitten1", way = 0 } },
	{ id = "serptwo", group = "serppoint", at = { -8.6, 6.4 }, object = "A man, bitten, holding his foot", action = "Point to the pole: look!", hold = 0.8, reach = 3, says = line("He turns his head. Then he is laughing, and crying."), sends = { cue = "fall", id = "bitten2", way = 0 } },
	{ id = "serpthree", group = "serppoint", at = { 5, 11.6 }, object = "The old man you tried to help", action = "Point to the pole: look!", hold = 0.8, reach = 3, says = line("'Where?' he says. You turn his face toward it with your hands."), sends = { cue = "fall", id = "bitten3", way = 0 } },
	{ id = "serpfour", group = "serppoint", at = { -5, -8 }, object = "A girl, bitten, her mother beside her", action = "Point to the pole: look!", hold = 0.8, reach = 3, says = line("She looks. Her mother watches her, and then looks at it too."), sends = { cue = "fall", id = "bitten4", way = 0 } },
} :: { any }

Land.SETS = {
	-- "Make thee a fiery serpent, and set it upon a pole" (NUM 21:8). Brass here is
	-- what we call bronze, or copper.
	pole = { at = Land.POLE, draw = function(kit: any)
		local high = Land.HIGH
		for k = 0, 5 do
			local a = k * 1.05
			kit.ball({ 0.8, 0.5, 0.7 }, { math.cos(a) * 0.5, 0.14, math.sin(a) * 0.5 }, if k % 2 == 0 then "rockRed" else "rock")
		end
		kit.rod({ 0, 0, 0 }, { 0, high + 0.7, 0 }, 0.1, "timber", true)
		kit.add("Cylinder", { 0.6, 4, 0.6 }, { 0, 2, 0 }, "timber", { hidden = true, collide = true })
		local last: { number }? = nil
		for k = 0, 46 do -- wound about it, the head above
			local t = k / 46
			local a = t * math.pi * 6.4
			local r = 0.3 + 0.1 * math.sin(t * math.pi)
			local at = { math.sin(a) * r, high - 2 + t * 2.5, math.cos(a) * r }
			if last then
				kit.rod(last, at, 0.07 + 0.07 * math.sin(math.min(1, t * 1.4) * math.pi / 2), if k % 4 == 0 then "yellow" else "gold", true)
			end
			last = at
		end
		local a = math.pi * 6.4
		kit.rod(last :: { number }, { math.sin(a) * 0.5, high + 0.8, 0.5 }, 0.13, "gold")
		kit.ball({ 0.36, 0.24, 0.5 }, { math.sin(a) * 0.5, high + 0.84, 0.66 }, "gold")
		for _, side in { -1, 1 } do
			kit.ball({ 0.07, 0.08, 0.07 }, { math.sin(a) * 0.5 + side * 0.13, high + 0.9, 0.82 }, "red")
		end
		kit.add("Ball", { 3.6, 4.4, 3.6 }, { 0, high - 0.6, 0 }, "glory", { name = "Halo" }) -- the sun on it
	end },
	remedies = { at = { 15.6, 11.4 }, draw = function(kit: any)
		kit.ball({ 0.6, 0.24, 0.6 }, { 0, 0.12, 0 }, "stone")
		kit.ball({ 0.4, 0.1, 0.4 }, { 0, 0.24, 0 }, "leaf")
		Camp.jar(kit, 0.7, -0.2, 0.7)
		for k = 0, 2 do
			kit.add("Block", { 0.9, 0.05, 0.16 }, { -6.2 + k * 0.1, 0.04 + k * 0.05, 6.8 + k * 0.12 }, "linen")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, y: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, y or Land.height(x, z))
	end
	for i, at in { { 17, 24 }, { 5, 26 }, { -9, 24 }, { -21, 18 }, { 28, 16 }, { 30, 2 }, { -28, 4 }, { 24, -16, true }, { 10, -22, true }, { -6, -22, true }, { -20, -14, true }, { 40, 24 }, { -32, 36 }, { 44, 8 }, { 36, -14, true } } :: { any } do
		start("Tent" .. i, at[1], at[2], nil, at[3])
		Camp.tent(kit, i + 2)
	end
	for i, at in { { 20, 18 }, { -14, 10 }, { 14, -10 } } do
		start("Hearth" .. i, at[1], at[2])
		Camp.hearth(kit, true)
	end
	start("Cart", 23, 9)
	kit.add("Block", { 2.2, 0.14, 1.5 }, { 0, 0.78, 0 }, "timber", { collide = true })
	for _, side in { -1, 1 } do
		kit.add("Block", { 2.2, 0.5, 0.08 }, { 0, 1.06, side * 0.72 }, "timberDark")
		kit.add("Cylinder", { 1.3, 0.14, 1.3 }, { 0.1, 0.65, side * 0.9 }, "timberDark", { axis = { 0, 0, 1 } })
	end
	kit.rod({ 1.1, 0.75, 0 }, { 3, 0.2, 0 }, 0.06, "wood", true)
	start("JarsA", 18.4, 7.2)
	Camp.jar(kit, 0, 0, 1.4)
	Camp.jar(kit, 0.8, 0.2, 1)
	start("Bedding", -12.6, 16.8)
	for k = 0, 2 do
		kit.ball({ 1.6, 0.22, 0.8 }, { 0.1 * k, 0.1 + k * 0.12, 0 }, ({ "redPale", "cloth", "indigoLight" })[k + 1])
	end

	for i, at in { { -50, 14 }, { -30, -20 }, { 52, -20 }, { 60, 34 }, { -72, 10 }, { 30, 50 }, { -10, 52 }, { -58, 48 } } do
		start("Acacia" .. i % 3, at[1], at[2])
		Midian.acacia(kit, 0.8 + 0.35 * kit.uneven(i), i + 3)
	end
	for i = 1, 110 do
		local a, out = i * 2.4, 34 + 48 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out * 0.8
		if math.abs(z - 28) > 6 then
			start("Rocks" .. i % 4, x, z)
			local s = 0.5 + 0.9 * kit.uneven(i) ^ 2
			kit.ball({ 1.4 * s, 1 * s, 1.1 * s }, { 0, 0.2 * s, 0 }, if i % 2 == 0 then "rockRed" else "rockRedDark")
			kit.ball({ 0.8 * s, 0.6 * s, 0.9 * s }, { 0.7 * s, 0.1 * s, 0.4 * s }, "rockRed")
		end
	end
	for i = 1, 110 do
		local a, out = i * 2.4 + 1, 8 + 74 * ((i * 0.618) % 1)
		start(EdenPlants.SOFT, math.cos(a) * out, math.sin(a) * out * 0.75)
		for k = 1, 4 do
			local b = k * 1.6 + i
			kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.24, 0.28 + 0.1 * kit.uneven(i + k), math.sin(b) * 0.24 }, 0.022, if i % 2 == 0 then "straw" else "thorn", true)
		end
	end
	kit.start("Hills", ox, oz, false, 0)
	local BARE = { "rockRed", "rockRedDark" }
	kit.mountain(-70, 0, -125, 100, 46, 5, BARE)
	kit.mountain(20, 0, -135, 120, 60, 8, BARE)
	kit.mountain(110, 0, -110, 100, 48, 11, BARE)
	kit.mountain(160, 0, 30, 90, 36, 14, BARE)
	kit.mountain(20, 0, 160, 130, 26, 17, BARE)
	kit.mountain(-160, 0, 20, 90, 30, 20, BARE)

	start("Return", 24, 22)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -88, 0, 1, 190 }, { 88, 0, 1, 190 }, { 0, 66, 190, 1 }, { 0, -62, 190, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
