--!strict
-- Outside Haran, "in the land of Canaan" still far ahead (GEN 11:31, 12:4-5): a
-- river plain, a walled town nobody enters, the household's tents, and a ford.
-- What it looked like is Creative reconstruction from the period guide. Pure, in
-- metres; +X is east, +Z south.

local Camp = require("./Camp")
local EdenPlants = require("./EdenPlants")
local Shapes = require("./Shapes")

local Land = {}

Land.NAME = "Haran"
Land.ORIGIN = { 2900, 1700 }
Land.GROUND = 92
Land.WATER = true
Land.TENT = { -14, 8 } -- the one the player takes down
Land.CAMP = { -16, 4 }
Land.GATE = { -66, -16 }
Land.WELL = { -36, -30 }
Land.FORD = { 42, 0 }
Land.LANDING = { 54, 1 } -- the far bank
Land.NIGHT = { 72, 12 } -- where the first camp on the road is pitched
Land.CALL = { -30, 34 } -- where Abram stands alone, far from the tents
Land.PASTURE = { 10, -24 }

Land.PLACES = {
	harancamp = { at = { -6, 14 }, face = { -20, 4 } },
	haranroad = { at = { 6, 2 }, face = { 40, 0 } },
	harantalk = { at = { -9.4, 9.6 }, face = { -15, 3.6 } },
	haranacross = { at = { 56, 3 }, face = { 66, 3 } },
	haranfield = { at = { -14, -42 }, face = { -36, -30 } },
	haranpasture = { at = { 4, -14 }, face = { 12, -24 } },
	haranfold = { at = { 12, 11 }, face = { 14, 22 } },
	haranwell = { at = { -26, -24 }, face = { -34, -30 } },
	harannight = { at = { 66, 14 }, face = { 72, 10 } },
}

local function smooth(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end
local function apart(x: number, z: number, at: { number }): number
	return math.sqrt((x - at[1]) ^ 2 + (z - at[2]) ^ 2)
end
local function bank(z: number): number -- the middle of the river
	return Land.FORD[1] + 4 * math.sin(z * 0.06)
end
Land.bank = bank

function Land.height(x: number, z: number): number
	local land = 1.7 + 0.25 * math.sin(x * 0.11) * math.cos(z * 0.09) + 0.1 * math.sin(x * 0.33 + z * 0.27)
	for _, flat in { { Land.CAMP, 20 }, { Land.NIGHT, 9 }, { Land.WELL, 8 } } do
		local at, r = flat[1] :: any, flat[2] :: any
		land += (1.7 - land) * smooth((r + 5 - apart(x, z, at)) / 5)
	end
	land += (2.6 - land) * smooth((9 - apart(x, z, Land.CALL)) / 8) -- a low rise
	land += smooth((math.abs(z) - 58) / 26) * (4.5 + 1.5 * math.sin(x * 0.08))
	land += smooth((x - 80) / 12) * 3
	local bed = -1.6 + 1.25 * smooth((8 - math.abs(z)) / 4) -- shallow only at the ford
	return math.min(land + (bed - land) * smooth((7.5 - math.abs(x - bank(z))) / 4), 12)
end
function Land.kind(x: number, z: number, _: number): string
	local river = math.abs(x - bank(z))
	if river < 4 then
		return "Sand"
	elseif river < 12 + 2 * math.sin(z * 0.3) or apart(x, z, Land.PASTURE) < 15 + 2 * math.sin(x * 0.5) then
		return "LeafyGrass"
	end
	return "Mud"
end

-- Breaking camp, gathering the flock, and pitching again.
local PERIOD = "Historical context"
local ADDED = "Gameplay addition"
local function peg(n: number): { number }
	return { Land.TENT[1] + Camp.PEGS[n][1], Land.TENT[2] + Camp.PEGS[n][2] }
end
Land.SPOTS = {
	{ id = "poles", group = "lower", at = { -14, 10.2 }, object = "Tent poles", action = "Lift them out", hold = 0.6, strokes = 3, reach = 3.2, sound = "tap", sends = { cue = "swap", from = "haran_tent", set = "haran_flat" } },
	{ id = "roll", group = "lower", at = { -14, 9.6 }, object = "Tent cloth", action = "Roll it up", hold = 0.6, strokes = 3, after = "poles", reach = 3.2, sound = "rustle", sends = { cue = "swap", from = "haran_flat", set = "haran_rolls" }, says = { text = "Woven goat hair, strip sewn to strip. In the rain it swells, and keeps the water out.", label = PERIOD } },
	{ id = "takecloth", group = "load", at = { -14.4, 8 }, object = "Rolled tent", action = "Take it up", gives = "tent" },
	{ id = "takepoles", group = "load", at = { -14, 10.8 }, object = "Tent poles", action = "Take them up", gives = "pole" },
	{ id = "takegrain", group = "load", at = { -18.5, 12 }, object = "Grain sacks", action = "Take one up", gives = "grain" },
	{ id = "load1", group = "load", at = { -8, 2 }, object = "Donkey", action = "Load the tent", takes = "tent", sends = { cue = "change", id = "donkey1", who = "donkeyload" } },
	{ id = "load2", group = "load", at = { -5, 2 }, object = "Donkey", action = "Load the poles", takes = "pole", sends = { cue = "change", id = "donkey2", who = "donkeyload" } },
	{ id = "load3", group = "load", at = { -2, 2 }, object = "Donkey", action = "Load the grain", takes = "grain", sends = { cue = "change", id = "donkey3", who = "donkeyload" } },
	{ id = "gather1", group = "gather", at = { 10, -22 }, object = "Sheep", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "sheepa", group = true } },
	{ id = "gather2", group = "gather", at = { 22, 16 }, object = "Goats", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "goata", group = true } },
	{ id = "gather3", group = "gather", at = { -30, -20 }, object = "Sheep", action = "Call them", reach = 4, sound = "bleat", sends = { cue = "follow", id = "sheepb", group = true } },
	{ id = "stray1", group = "road", at = { 24, -26 }, object = "Stray lamb", action = "Call it", reach = 3.4, sound = "bleat", sends = { cue = "follow", id = "lamb1" }, says = { text = "It had found a patch of clover, and did not want to leave it.", label = ADDED } },
	{ id = "stray2", group = "road", at = { 27, 28 }, object = "Stray lamb", action = "Call it", reach = 3.4, sound = "bleat", sends = { cue = "follow", id = "lamb2" }, says = { text = "It comes running, all legs.", label = ADDED } },
	{ id = "raise", group = "pitch", at = { Land.NIGHT[1], Land.NIGHT[2] + 2.2 }, object = "Tent", action = "Raise the poles", hold = 0.6, strokes = 3, reach = 3.2, sound = "tap", sends = { cue = "swap", from = "haran_flat2", set = "haran_tent2" } },
	{ id = "light", group = "pitch", at = { Land.NIGHT[1] - 5, Land.NIGHT[2] + 4 }, object = "Hearth", action = "Light the fire", hold = 1, after = "raise", sends = { cue = "show", set = "haran_fire2", fade = 1 } },
	-- Genesis 29 to 31: at the well, and the years in Laban's service.
	{ id = "welldraw", group = "wellwork", at = { -34.8, -28.8 }, object = "Well", action = "Draw water", hold = 1, gives = "water", reach = 3 },
	{ id = "wellpour", group = "wellwork", at = { -32.6, -29 }, object = "Trough", action = "Pour it in", takes = "water", reach = 3 },
	{ id = "wellshut", group = "wellwork", at = { -37.8, -28.2 }, object = "Great stone", action = "Roll it back, all together", hold = 1.2, strokes = 2, after = "wellpour", reach = 3.4, sound = "dig", sends = { cue = "swap", from = "haran_stoneoff", set = "haran_bigstone" }, says = { text = "It takes four of you, and all your breath.", label = ADDED } },
	{ id = "farlamb", group = "lambing", at = { 24, -38 }, object = "Lost lamb", action = "Call it", reach = 3.4, sound = "bleat", sends = { cue = "follow", id = "lostlamb" }, says = { text = "Two days old, and already it thinks it knows the way.", label = ADDED } },
	{ id = "shear1", group = "shearing", at = { 7, -20 }, object = "Sheep", action = "Shear it", hold = 1.2, reach = 3, sound = "rustle", sends = { cue = "change", id = "woolly1", who = "sheepshorn" } },
	{ id = "shear2", group = "shearing", at = { 11, -22.4 }, object = "Sheep", action = "Shear it", hold = 1.2, reach = 3, sound = "rustle", sends = { cue = "change", id = "woolly2", who = "sheepshorn" }, says = { text = "The fleece comes away almost in one piece, heavy with grease.", label = PERIOD } },
	{ id = "shear3", group = "shearing", at = { 15, -20 }, object = "Sheep", action = "Shear it", hold = 1.2, reach = 3, sound = "rustle", sends = { cue = "change", id = "woolly3", who = "sheepshorn" } },
	{ id = "taketorch", group = "beasts", at = { 8, -17 }, object = "Watch fire", action = "Take a burning branch", gives = "torch", reach = 3 },
	{ id = "wolf1", group = "beasts", at = { 21, -27 }, object = "Wolf", action = "Wave the fire at it", takes = "torch", reach = 5, sends = { cue = "go", id = "wolfa", path = { { 34, -46 }, { 36, -66 } }, pace = 6, gone = true }, says = { text = "It is gone before the sparks come down.", label = ADDED } },
	{ id = "wolf2", group = "beasts", at = { -3, -32 }, object = "Wolf", action = "Wave the fire at it", takes = "torch", reach = 5, sends = { cue = "go", id = "wolfb", path = { { -14, -52 }, { -20, -66 } }, pace = 6, gone = true } },
	{ id = "mark1", group = "newborn", at = { 1, -30 }, object = "Kid", action = "Look, and call it", reach = 3, sound = "bleat", sends = { cue = "follow", id = "newa" }, says = { text = "Spotted white all down its sides. It goes to Jacob's flock.", label = ADDED } },
	{ id = "mark2", group = "newborn", at = { 20, -31 }, object = "Lamb", action = "Look, and call it", reach = 3, sound = "bleat", sends = { cue = "follow", id = "newb" }, says = { text = "A brown lamb, from a white mother. It goes to Jacob's flock.", label = ADDED } },
	{ id = "mark3", group = "newborn", at = { 25, -17 }, object = "Kid", action = "Look, and call it", reach = 3, sound = "bleat", sends = { cue = "follow", id = "newc" }, says = { text = "Speckled, even on its back.", label = ADDED } },
	{ id = "mark4", group = "newborn", at = { 7, -39 }, object = "Lamb", action = "Look, and call it", reach = 3, sound = "bleat", sends = { cue = "follow", id = "newd" }, says = { text = "Brown as bread.", label = ADDED } },
	{ id = "plain1", group = "newborn", at = { 13, -35 }, object = "Lamb", action = "Look at it", reach = 2.6, says = { text = "White all over. It stays with Laban's flock.", label = ADDED } },
	{ id = "plain2", group = "newborn", at = { -3, -22 }, object = "Kid", action = "Look at it", reach = 2.6, says = { text = "Dark all over, not one spot. It stays with Laban's flock.", label = ADDED } },
	{ id = "leavebags", group = "leaving", at = { -18.5, 12 }, object = "Saddle bags", action = "Take a pair", gives = "bags", reach = 3 },
	{ id = "leaveload1", group = "leaving", at = { -8, 9 }, object = "Camel", action = "Tie them on", takes = "bags", hold = 0.6, reach = 3.4, sends = { cue = "change", id = "pack1", who = "camelkneelload" } },
	{ id = "leaveload2", group = "leaving", at = { -2, 11 }, object = "Camel", action = "Tie them on", takes = "bags", hold = 0.6, reach = 3.4, sends = { cue = "change", id = "pack2", who = "camelkneelload" } },
	{ id = "leavesheep", group = "leaving", at = { 14, 12 }, object = "Sheep", action = "Call them softly", reach = 4, sends = { cue = "follow", id = "sheepa", group = true } },
	{ id = "leavegoats", group = "leaving", at = { 5, -6 }, object = "Goats", action = "Call them softly", reach = 4, sends = { cue = "follow", id = "goata", group = true } },
} :: { any }
for n = 1, 4 do
	table.insert(Land.SPOTS, { id = "rope" .. n, group = "ropes", at = peg(n), object = "Tent rope", action = "Untie it", hold = 0.5, sound = "rustle" })
	table.insert(Land.SPOTS, { id = "tentpeg" .. n, group = "pitch", at = { Land.NIGHT[1] + Camp.PEGS[n][1], Land.NIGHT[2] + Camp.PEGS[n][2] }, object = "Tent peg", action = "Drive it in", hold = 0.4, strokes = 2, after = "raise", sound = "hammer" })
end

local function named(kit: any, name: string, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	for i = first, #kit.specs do
		kit.specs[i].name = name
	end
end
-- Draws something of the camp at a place of its own within a set.
local function moved(kit: any, x: number, z: number, turned: boolean, draw: () -> ())
	local first = #kit.specs + 1
	draw()
	local flip = if turned then -1 else 1
	for i = first, #kit.specs do
		local spec = kit.specs[i]
		spec.position[1] = spec.position[1] * flip + x
		spec.position[3] = spec.position[3] * flip + z
		if spec.axis and turned then
			spec.axis[1], spec.axis[3] = -spec.axis[1], -spec.axis[3]
		end
	end
end
local OTHERS = { { -26, 2, 3 }, { -23, -9, 4 }, { -12, -8, 5 }, { -28, 14, 6 } }

Land.SETS = {
	tent = { at = Land.TENT, draw = function(kit: any)
		Camp.tent(kit, 1, true)
		for n in Camp.PEGS do
			named(kit, "Before_rope" .. n, function()
				Camp.rope(kit, n)
			end)
		end
	end },
	flat = { at = Land.TENT, draw = Camp.flat },
	rolls = { at = Land.TENT, draw = function(kit: any)
		Camp.roll(kit, -0.4, 0)
		Camp.poles(kit, 0, 2.8)
	end },
	-- The rest of the household's tents, and what is left when they are down.
	camp = { at = { 0, 0 }, draw = function(kit: any)
		for _, at in OTHERS do
			moved(kit, at[1], at[2], at[2] > 10, function()
				Camp.tent(kit, at[3])
			end)
		end
		moved(kit, -18, 1, false, function()
			Camp.hearth(kit, true)
			Camp.quern(kit, 1.8, 0.6)
		end)
	end },
	packed = { at = { 0, 0 }, draw = function(kit: any)
		for i, at in OTHERS do
			moved(kit, at[1], at[2], false, function()
				Camp.roll(kit, 0, 0)
				Camp.poles(kit, 0.2, 1)
				Camp.sack(kit, 1.8, 0.2, if i % 2 == 0 then "woolTan" else "redPale")
				Camp.jar(kit, 2.5, 0.3, 0.9)
			end)
		end
		moved(kit, -18, 1, false, function()
			Camp.hearth(kit, false)
		end)
	end },
	flat2 = { at = Land.NIGHT, draw = Camp.flat },
	tent2 = { at = Land.NIGHT, draw = function(kit: any)
		Camp.tent(kit, 1, true)
		for n in Camp.PEGS do
			named(kit, "After_tentpeg" .. n, function()
				Camp.rope(kit, n)
			end)
		end
	end },
	camp2 = { at = { 0, 0 }, draw = function(kit: any)
		for i, at in { { 80, 2, 4 }, { 64, -2, 3 }, { 78, 24, 5 } } do
			moved(kit, at[1], at[2], i == 3, function()
				Camp.tent(kit, at[3])
			end)
		end
	end },
	-- "A great stone was upon the well's mouth" (GEN 29:2).
	bigstone = { at = Land.WELL, draw = function(kit: any)
		kit.add("Cylinder", { 2.5, 0.55, 2.5 }, { 0, 0.92, 0 }, "stoneDark")
		kit.ball({ 2.3, 0.5, 2.3 }, { 0, 1.14, 0 }, "stone")
	end },
	stoneoff = { at = Land.WELL, draw = function(kit: any)
		kit.add("Cylinder", { 2.5, 0.55, 2.5 }, { -2, 1.2, 1.3 }, "stoneDark", { axis = { 0.9, 0.35, -0.25 } })
	end },
	rods = { at = { Land.WELL[1] + 3.4, Land.WELL[2] + 0.4 }, draw = function(kit: any) -- GEN 30:37-38
		for k = 0, 7 do
			local x = k * 0.32 - 1.1
			for j = 0, 4 do
				kit.rod({ x + 0.04 * j, 0.2 + j * 0.2, 0.5 - j * 0.09 }, { x + 0.04 * (j + 1), 0.4 + j * 0.2, 0.41 - j * 0.09 }, 0.03, if (j + k) % 2 == 0 then "white" else "poplarLeaf")
			end
		end
	end },
	folds = { at = { 0, 0 }, draw = function(kit: any) -- Laban's, and Jacob's
		moved(kit, 6, 30, false, function()
			Camp.fold(kit, 5)
		end)
		moved(kit, 26, 28, false, function()
			Camp.fold(kit, 5)
		end)
	end },
	watch = { at = { 8, -17 }, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
	wedding = { at = { -18, 4.6 }, draw = function(kit: any) -- GEN 29:22
		for i, x in { -3, 0, 3 } do
			kit.add("Block", { 2.4, 0.04, 1.6 }, { x, 0.03, 0 }, ({ "red", "indigo", "yellow" })[i])
			kit.add("Cylinder", { 0.7, 0.12, 0.7 }, { x - 0.5, 0.1, 0 }, "brick")
			kit.ball({ 0.5, 0.2, 0.5 }, { x - 0.5, 0.17, 0 }, "barley")
			kit.ball({ 0.34, 0.44, 0.34 }, { x + 0.5, 0.24, 0.2 }, "brickDark")
		end
		for _, at in { { -5.4, -1.4 }, { 5.4, -1.4 }, { -5.4, 2.6 }, { 5.4, 2.6 } } do
			kit.rod({ at[1], 0, at[2] }, { at[1], 1.9, at[2] }, 0.05, "barkDark")
			kit.add("Ball", { 0.26, 0.4, 0.26 }, { at[1], 2.1, at[2] }, "flame", { name = "Fire" })
		end
	end },
	fire2 = { at = { Land.NIGHT[1] - 5, Land.NIGHT[2] + 4 }, draw = function(kit: any)
		Camp.hearth(kit, true)
	end },
} :: { [string]: any }

function Land.build(): { any }
	local kit = Shapes()
	local ox, oz = Land.ORIGIN[1], Land.ORIGIN[2]
	local function start(group: string, x: number, z: number, sink: number?)
		kit.start(group, ox + x, oz + z, false, Land.height(x, z) - (sink or 0))
	end

	start("Town", Land.GATE[1], Land.GATE[2], 0.1)
	Camp.town(kit, 68, 6, 3)
	start("Well", Land.WELL[1], Land.WELL[2])
	Camp.well(kit)
	Camp.trough(kit, 3.4, 0.4, 2.6)
	start("Sacks", -18.5, 12)
	for k = 0, 2 do
		Camp.sack(kit, k * 0.6 - 0.6, k % 2 * 0.3, if k == 1 then "redPale" else "woolTan")
	end
	start("Cold", Land.NIGHT[1] - 5, Land.NIGHT[2] + 4)
	Camp.hearth(kit, false)

	-- The ford: marker stones on both sides of the shallow way.
	for i, at in { { 33, -7 }, { 33, 7.4 }, { 39, -6 }, { 39, 6.6 }, { 46, -6 }, { 46, 6.6 }, { 52, -7 }, { 52, 7.4 } } do
		start("Markers", at[1], at[2], 0.2)
		for k = 0, 2 do
			kit.ball({ 0.9 - k * 0.2, 0.6, 0.8 - k * 0.2 }, { 0.05 * k, 0.3 + k * 0.5, 0 }, if (i + k) % 2 == 0 then "stone" else "stoneDark")
		end
	end
	-- Reeds, willows and poplars along the water.
	for i = 0, 44 do
		local z = -80 + i * 3.6
		local side = if i % 2 == 0 then -1 else 1
		if math.abs(z) > 10 then
			start(EdenPlants.SOFT, bank(z) + side * (6.3 + 0.8 * kit.uneven(i)), z, 0.1)
			for k = 1, 5 do
				kit.rod({ k * 0.1 - 0.3, 0, 0.05 * k }, { k * 0.14 - 0.4, 1.1 + 0.15 * kit.uneven(i + k), 0.08 * k }, 0.02, "reed", true)
			end
		end
	end
	for i, at in { { 30, -20 }, { 54, -24 }, { 31, 42 }, { 56, 34 }, { 28, -50 }, { 56, -54 } } do
		start("RiverTrees", at[1], at[2], 0.1)
		EdenPlants.draw[if i % 2 == 0 then "poplar" else "willow"](kit, 1.15 + 0.1 * kit.uneven(i), i)
	end
	for i, at in { { -44, 18 }, { 4, 40 }, { -10, -46 }, { -48, 46 }, { 70, -30 } } do
		start("HaranTrees", at[1], at[2], 0.1)
		EdenPlants.draw[({ "almond", "olive", "fig" })[i % 3 + 1]](kit, 1.1, i)
	end
	for i = 1, 150 do
		local a, out = i * 2.4, 10 + 72 * ((i * 0.618) % 1)
		local x, z = math.cos(a) * out, math.sin(a) * out
		if x > -60 and math.abs(x - bank(z)) > 8 and apart(x, z, Land.CAMP) > 17 and apart(x, z, Land.NIGHT) > 9 and apart(x, z, Land.WELL) > 5 then
			start(EdenPlants.SOFT, x, z)
			if i % 7 == 0 then
				kit.ball({ 0.8, 0.45, 0.6 }, { 0, 0.05, 0 }, if i % 2 == 0 then "rock" else "rockDark")
			else
				local green = apart(x, z, Land.PASTURE) < 16
				for k = 1, 4 do
					local b = k * 1.6 + i
					kit.rod({ 0, 0, 0 }, { math.cos(b) * 0.2, 0.32 + 0.08 * kit.uneven(i + k), math.sin(b) * 0.2 }, 0.021, if green then "grass" elseif i % 3 == 0 then "thornLight" else "straw", true)
				end
			end
		end
	end
	start("Return", 2, 14)
	kit.add("Block", { 0.9, 1.0, 0.5 }, { 0, 0.45, 0 }, "stoneDark", { name = "LandReturn", collide = true })
	for i, wall in { { -62, 0, 1, 184 }, { 88, 0, 1, 184 }, { 12, 70, 160, 1 }, { 12, -70, 160, 1 } } do
		kit.start("Wall", ox + wall[1], oz + wall[2], false, 0)
		kit.add("Block", { wall[3], 60, wall[4] }, { 0, 20, 0 }, "stone", { name = "LandWall" .. i, collide = true, hidden = true })
	end
	return kit.specs
end

return Land
