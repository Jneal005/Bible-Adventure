--!strict
-- Shiloh in mount Ephraim (1SA 1:3): a hilltop town, and "the temple of the LORD"
-- with "a post" where Eli sat (1:9) and "doors" that were opened in the morning
-- (3:15). It is drawn as a walled court round a long house of stone and curtains,
-- its door toward the east. Nothing is drawn inside it; the player, a Levite
-- child, never goes in. Families camp on the slopes for the yearly feast (1:3).
-- The plan is Creative reconstruction. Pure, in metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Houses = require("./Houses")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Shiloh"
Land.ORIGIN = { 2900, 9300 }
Land.GROUND = 92
Land.BLOCKS = 14
Land.HOUSE = { -6, 0 } -- the middle of the house of the LORD
Land.DOOR = { 6, 0 } -- its doors, toward the east
Land.POST = { 7.4, -2.6 } -- "a seat by a post" (1:9)
Land.COURT = { 12, 0 } -- the open court before the doors
Land.SLEEP = { 14, 6 } -- where the boys lie down (3:3)
Land.WELL = { 30, 18 }
Land.CAMPS = { 36, -16 } -- where the families pitch for the feast

Land.PLACES = {
	shicourt = { at = { 20, 2 }, face = Land.DOOR },
	shiwell = { at = { 26, 22 }, face = Land.WELL },
	shicamps = { at = { 28, -8 }, face = Land.CAMPS },
	shinight = { at = { 18, 8 }, face = Land.SLEEP },
	shifar = { at = { 52, 20 }, face = Land.HOUSE },
	shidoor = { at = { 14, -3 }, face = Land.POST },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
function Land.height(x: number, z: number): number
	local d = math.sqrt(x * x + z * z)
	local hill = 8 * (1 - smooth((d - 24) / 50))
	local level = -1.2 * (1 - smooth((d - 20) / 6)) -- the top is levelled for the court
	local rough = 0.4 * math.sin(x * 0.1) * math.cos(z * 0.13)
	return math.max(0.6, 2 + hill + level + rough * smooth(d / 30))
end
function Land.kind(x: number, z: number, height: number): string
	if x > -22 and x < 22 and math.abs(z) < 12 then
		return "Ground"
	end
	return if height > 8 then "Slate" else "Grass"
end

local ADDED = "Gameplay addition"
local function line(text: string): any
	return { text = text, label = ADDED }
end
Land.SPOTS = {
	{ id = "shifill", group = "chores", at = { Land.WELL[1] - 1.4, Land.WELL[2] }, object = "The well", action = "Fill the water jar", hold = 0.8, reach = 3, sound = "rustle", gives = "water" },
	{ id = "shijars", group = "chores", takes = "water", at = { Land.COURT[1] + 2, Land.COURT[2] + 6 }, object = "The big jars by the court", action = "Pour the water in", hold = 0.8, reach = 3, sound = "rustle" },
	{ id = "shiwood", group = "chores", at = { 24, -4 }, object = "Firewood, stacked", action = "Carry an armful to the court", hold = 1, reach = 3, sound = "tap" },
	{ id = "shiguide", group = "chores", at = { 30, -10 }, object = "A family just arrived, looking about", action = "Show them where to camp", hold = 1, reach = 3.4, sound = "rustle", says = line("They have come from the far side of the hills. The children are asleep on the donkey.") },
	{ id = "shishow1", group = "show", at = { Land.WELL[1] - 2, Land.WELL[2] - 2 }, object = "The well", action = "Show Samuel where the water is", hold = 0.8, reach = 3.4, sound = "rustle" },
	{ id = "shishow2", group = "show", at = { Land.COURT[1] - 2, Land.COURT[2] - 6 }, object = "The oil jars and the lamp things", action = "Show him where they are kept", hold = 0.8, reach = 3.4, sound = "tap" },
	{ id = "shishow3", group = "show", at = { Land.SLEEP[1], Land.SLEEP[2] }, object = "The sleeping mats", action = "Show him where he will sleep", hold = 0.8, reach = 3.4, sound = "rustle", says = line("He is very small, and very quiet, and he keeps looking back down the road.") },
	{ id = "shicoat", group = "coat", at = { Land.COURT[1] + 6, Land.COURT[2] - 4 }, object = "The new coat his mother brought", action = "Help him try it on", hold = 1, reach = 3, sound = "rustle", says = line("A little too long. It will fit by next year, and then there will be a new one.") },
	{ id = "shioil", group = "lamp", at = { Land.COURT[1] - 2, Land.COURT[2] - 6 }, object = "The oil jar", action = "Fill the small jar with oil", hold = 1, reach = 3, sound = "rustle", gives = "oil" },
	{ id = "shihand", group = "lamp", takes = "oil", at = { Land.DOOR[1] + 2, Land.DOOR[2] + 1.6 }, object = "Samuel, at the door", action = "Hand him the oil for the lamp", hold = 0.8, reach = 3, sound = "tap", says = line("He goes in with it. You stay outside; you are not to go in.") },
	{ id = "shimat", group = "lamp", at = { Land.SLEEP[1] + 2, Land.SLEEP[2] + 1 }, after = "shihand", object = "Your mat", action = "Lie down", hold = 1.2, reach = 3, sound = "breath" },
	{ id = "shidoors", group = "doors", at = { Land.DOOR[1] + 1, Land.DOOR[2] - 1.6 }, object = "The doors", action = "Help Samuel open the doors", strokes = 3, reach = 3, sound = "groan" },
} :: { any }

Land.SETS = {
	-- Smoke of the offerings, seen from far off (1:25, 2:13-17). No animal is shown.
	smoke = { at = { 16, 0 }, draw = function(kit: any)
		for k = 0, 4 do
			kit.ball({ 1.4 + k * 0.5, 1.2, 1.4 + k * 0.5 }, { 0.3 * k, 1.6 + k * 1.5, 0.2 * k }, "smoke")
		end
	end },
	open = { at = Land.DOOR, draw = function(kit: any) -- the doors, opened in the morning (3:15)
		for _, s in { -1, 1 } do
			kit.add("Block", { 2.2, 3.2, 0.2 }, { 1.2, 1.6, s * 2.4 }, "timber", { axis = { 0, 0, 1 } })
		end
	end },
	shut = { at = Land.DOOR, draw = function(kit: any)
		kit.add("Block", { 0.3, 3.2, 4.4 }, { 0.1, 1.6, 0 }, "timber")
		kit.add("Block", { 0.34, 3.2, 0.12 }, { 0.12, 1.6, 0 }, "timberDark")
	end },
	sleepers = { at = Land.SLEEP, draw = function(kit: any) -- mats in the court
		for k = 0, 2 do
			kit.add("Block", { 0.9, 0.08, 2 }, { k * 1.4 - 1.4, 0.04, 0 }, if k == 1 then "woolTan" else "reed")
		end
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(name: string, x: number, z: number, sink: number?, turned: boolean?)
		kit.start(name, ox + x, oz + z, turned, Land.height(x, z) - (sink or 0))
	end
	start("House", Land.HOUSE[1], Land.HOUSE[2], 0.1) -- stone below, curtains above
	kit.add("Block", { 24, 1.4, 9 }, { 0, 0.7, 0 }, "stone")
	kit.add("Block", { 24, 2.4, 9 }, { 0, 2.6, 0 }, "linen")
	kit.add("Block", { 25, 0.4, 10 }, { 0, 4, 0 }, "tent")
	for k = 0, 5 do
		kit.add("Block", { 24.2, 0.12, 0.3 }, { 0, 2.2 + k * 0.3, 4.55 }, if k % 2 == 0 then "indigo" else "red")
	end
	start("Doorposts", Land.DOOR[1], Land.DOOR[2])
	for _, s in { -1, 1 } do
		kit.add("Block", { 0.6, 3.6, 0.6 }, { 0, 1.8, s * 2.6 }, "timberDark")
	end
	kit.add("Block", { 0.7, 0.5, 6 }, { 0, 3.8, 0 }, "timberDark")
	start("Seat", Land.POST[1], Land.POST[2]) -- Eli's seat by the post
	kit.add("Block", { 1, 0.5, 0.8 }, { 0, 0.25, 0 }, "timber")
	kit.add("Block", { 1, 0.7, 0.12 }, { 0, 0.75, -0.36 }, "timber")
	for k = 0, 39 do -- the court wall, low stone, open at the east
		local a = k / 40 * math.pi * 2
		local x, z = math.cos(a) * 21 - 2, math.sin(a) * 12
		if not (x > 16 and math.abs(z) < 4) then
			start("CourtWall" .. k % 4, x, z, 0.2)
			kit.ball({ 3.4, 1.1, 1.2 }, { 0, 0.4, 0 }, if k % 2 == 0 then "stone" else "stoneDark")
		end
	end
	start("Altar", 16, 0)
	Camp.altar(kit, 4, 3)
	start("Jars", Land.COURT[1] + 2, Land.COURT[2] + 6)
	for k = 0, 2 do
		Camp.jar(kit, k * 0.8, 0, 1.2)
	end
	start("OilJars", Land.COURT[1] - 2, Land.COURT[2] - 6)
	Camp.jar(kit, 0, 0, 0.8)
	Camp.jar(kit, 0.7, 0.3, 0.6)
	start("Woodpile", 24, -4)
	for k = 0, 5 do
		kit.rod({ -0.8, 0.12 + (k // 3) * 0.2, (k % 3) * 0.24 - 0.24 }, { 0.8, 0.12 + (k // 3) * 0.2, (k % 3) * 0.24 - 0.24 }, 0.08, "barkDark")
	end
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	for i, at in { { -30, 20 }, { -36, 8 }, { -28, -18 }, { -40, -10 }, { 10, 30 }, { -14, 30 } } do -- the town
		start("Town" .. i, at[1], at[2], 0.2, i % 2 == 0)
		Houses.house(kit, 4.4, 3.6, 2.6, if i % 3 == 0 then "doorBlue" else "bark", i * 11)
	end
	for i = 1, 10 do -- the families' tents for the feast
		local a = i * 0.62
		start("FeastTents" .. i % 3, Land.CAMPS[1] + math.cos(a) * 12, Land.CAMPS[2] + math.sin(a) * 8, 0, i % 2 == 0)
		Camp.tent(kit, i + 70, true)
	end
	for i = 0, 40 do
		local x, z = -60 + (i * 41) % 120, -60 + (i * 29) % 120
		if x * x + z * z > 1300 then
			start("Olives" .. i % 3, x, z, 0.1)
			EdenPlants.draw[({ "olive", "fig", "olive", "almond" })[i % 4 + 1]](kit, 0.9 + 0.2 * kit.uneven(i), i)
		end
	end
	kit.start("Mountains", ox, oz, false, 0)
	kit.mountain(-220, 0, 0, 140, 26, 3, { "grass", "rock" })
	kit.mountain(220, 0, 30, 140, 22, 8, { "grass", "rock" })
	kit.mountain(0, 0, 230, 160, 20, 12, { "grass", "rock" })

	start("Return", 24, 10)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, side in { { -75, 0, 1, 160 }, { 75, 0, 1, 160 }, { 0, 70, 160, 1 }, { 0, -70, 160, 1 } } do
		kit.start("Wall", ox + side[1], oz + side[2], false, 0)
		kit.add("Block", { side[3], 80, side[4] }, { 0, 24, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
